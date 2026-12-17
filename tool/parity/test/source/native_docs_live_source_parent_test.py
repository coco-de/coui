"""Real filesystem and Darwin peer contracts for the Native Root parent.

These are operator unit tests, not a Flutter producer or external live-source
qualification. Darwin cases use real separate processes and public LOCAL_PEERPID;
there is no mocked getsockopt/PID/PGID/SID or alternative production launcher.
Root must reconcile every emitted exact resource claim after an interrupted run.
"""

import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import sys
import time
import textwrap
from types import SimpleNamespace
import unittest
from unittest import mock
import uuid

from tool.parity.src.source import native_docs_live_source_parent as native_parent
from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Failure, Journal, NAMESPACE, ROLE_NAMESPACE, PinnedFile, Scope, Wire, admit_peer,
    decode, encoded, framework_eof, process_identity, retain_pending, roster,
    require_disjoint_output,
)


class OwnedResources(unittest.TestCase):
    def setUp(self):
        self.root = Path("/tmp") / f"cns-test-{os.getpid()}-{uuid.uuid4().hex[:12]}"
        print(json.dumps(dict(kind="Native-parent-unit-resource-claim",
                              path=str(self.root), ownerPID=os.getpid(),
                              soleReclaimOwner="Root")), flush=True)
        self.root.mkdir(mode=0o700)
        self.identity = self.root.stat()
        self.journals = []
        self._next_journal_id = 0
        self.sockets = []
        self.children = []

    def tearDown(self):
        for child in self.children:
            if child.poll() is None:
                child.terminate()
            child.wait(timeout=5)
        for selected in self.sockets:
            selected.close()
        for selected in self.journals:
            selected.close()
        current = self.root.lstat()
        self.assertEqual((current.st_dev, current.st_ino),
                         (self.identity.st_dev, self.identity.st_ino))
        self.assertFalse(self.root.is_symlink())
        shutil.rmtree(self.root)  # Exact owned unit root only, no prefix sweep.
        print(json.dumps(dict(kind="Native-parent-unit-resource-closed",
                              path=str(self.root), directoryAbsent=not self.root.exists(),
                              ownerPID=os.getpid())), flush=True)

    def journal(self):
        selected = Journal(self.root / f"journal-{self._next_journal_id}")
        self._next_journal_id += 1
        self.journals.append(selected)
        return selected

    def wire(self, maximum=65536, namespace=NAMESPACE):
        left, right = socket.socketpair()
        self.sockets += [left, right]
        deadline = Deadline(int(time.time() * 1000) + 10000, 5000)
        return Wire(left, self.journal(), deadline, "unit-data-not-authority", maximum,
                    namespace=namespace), right


class FileAndWireTests(OwnedResources):
    def test_fixed_role_wire_has_distinct_closed_operations(self):
        wire, peer = self.wire(namespace=ROLE_NAMESPACE)
        row = dict(originalKey="synthetic-role-group", slot=0)
        for operation in ["start-group", "accept-group", "query-origin",
                          "require-current", "finish-group", "abort-group"]:
            wire.send(operation, row)
            value = json.loads(peer.recv(65536))
            self.assertEqual(value, dict(namespace=ROLE_NAMESPACE, operation=operation,
                runId=wire.run_id, originalKey=row["originalKey"], slot=0))
        with self.assertRaises(Failure):
            wire.send("start-case", row)
        old, _ = self.wire()
        with self.assertRaises(Failure):
            old.send("start-group", row)

    def test_role_wire_rejects_foreign_namespace_before_decoded_event_use(self):
        wire, peer = self.wire(namespace=ROLE_NAMESPACE)
        peer.sendall(encoded(dict(namespace=NAMESPACE, event="opened", runId=wire.run_id,
            originalKey=None, slot=None, payload={})))
        with self.assertRaises(Failure):
            wire.receive()
        self.assertTrue((wire.journal.path / "wire-000000.bin").is_file())

    def test_real_config_parent_guard_requires_control_as_disjoint_sibling(self):
        journal = self.journal()
        controls = Journal(journal.path / "control")
        self.journals.append(controls)
        old_ref = journal.publish("old-root-config.json", b"old overlapping layout")
        new_ref = controls.publish("root-config.json", b"new disjoint layout")
        producer = journal.path / "producer"
        source = self.root / "source"
        source.mkdir()
        with self.assertRaises(Failure):
            require_disjoint_output(producer, [Path(old_ref["path"]).parent, source])
        self.assertFalse(producer.exists())
        require_disjoint_output(producer, [Path(new_ref["path"]).parent, source])
        self.assertEqual(Path(new_ref["path"]).parent, controls.path)
        alias = self.root / "root-output-alias"
        alias.symlink_to(journal.path, target_is_directory=True)
        with self.assertRaises(Failure):
            require_disjoint_output(producer, [alias, source])

    def test_real_exclusive_publication_preserves_existing_bytes(self):
        journal = self.journal()
        selected = journal.publish("accepted.json", b"keep accepted history")
        with self.assertRaises(FileExistsError):
            journal.publish("accepted.json", b"replacement forbidden")
        self.assertEqual(PinnedFile.read(Path(selected["path"])).raw,
                         b"keep accepted history")

    def test_real_pinned_file_restore_cannot_restore_acquisition_identity(self):
        path = self.root / "input.json"
        path.write_bytes(b"original")
        selected = PinnedFile.read(path)
        time.sleep(0.002)
        path.write_bytes(b"changed")
        path.write_bytes(b"original")
        with self.assertRaises(Failure):
            selected.require_current()

    def test_real_symlink_cannot_replace_pinned_leaf(self):
        source = self.root / "real.json"
        source.write_bytes(b"original")
        alias = self.root / "alias.json"
        alias.symlink_to(source)
        with self.assertRaises(Failure):
            PinnedFile.read(alias)

    def test_real_output_directory_replacement_is_rejected(self):
        journal = self.journal()
        journal.path.rename(self.root / "retained-original-directory")
        journal.path.mkdir()
        with self.assertRaises(Failure):
            journal.publish("next.json", b"must not enter replacement")

    def test_source_literal_survives_a_later_context_failure(self):
        journal = self.journal()
        literal = '{"historical":"SYNTHETIC unit source, not a live read"}'
        event = dict(event="pending", originalKey="unit-original", slot=37,
                     payload=dict(sourceLiteral=literal, sourceAuthenticated=False,
                                  pairEligible=False, contextFailure="actual later failure"))
        with self.assertRaises(Failure):
            retain_pending(journal, event,
                           dict(originalKey="unit-original", slot=37))
        self.assertEqual((journal.path / "source-037.json").read_bytes(),
                         literal.encode("utf-8"))

    def test_duplicate_fields_fail_after_exact_wire_retention(self):
        wire, peer = self.wire()
        raw = b'{"namespace":"first","namespace":"second"}\n'
        peer.sendall(raw)
        with self.assertRaises(Failure):
            wire.receive()
        self.assertEqual((wire.journal.path / "wire-000000.bin").read_bytes(), raw)
        self.assertEqual(wire.last_raw, raw)

    def test_complete_frame_bound_does_not_discard_following_frame(self):
        event = dict(namespace=NAMESPACE, event="opened", runId="unit-data-not-authority",
                     originalKey=None, slot=None, payload={})
        raw = encoded(event)
        wire, peer = self.wire(maximum=len(raw))
        peer.sendall(raw + raw)
        self.assertEqual(wire.receive()[0], event)
        self.assertEqual(wire.receive()[0], event)
        self.assertEqual((wire.journal.path / "wire-000001.bin").read_bytes(), raw)

    def test_accept_is_not_sent_after_real_intent_storage_failure(self):
        wire, peer = self.wire()
        wire.journal.publish("command-000000.json", b"existing journal")
        with self.assertRaises(FileExistsError):
            wire.send("accept", dict(originalKey="unit", slot=37))
        peer.settimeout(0.05)
        with self.assertRaises(socket.timeout):
            peer.recv(1)

    def test_close_reaches_actual_socket_when_its_journal_fails(self):
        wire, peer = self.wire()
        wire.journal.publish("command-000000.json", b"existing journal")
        with self.assertRaises(FileExistsError):
            wire.send("close")
        value = decode(peer.recv(65536))
        self.assertEqual(value, dict(namespace=NAMESPACE, operation="close",
                                    runId="unit-data-not-authority",
                                    originalKey=None, slot=None))
        self.assertTrue(wire.close_attempted)
        self.assertEqual((wire.journal.path / "command-000000.json").read_bytes(),
                         b"existing journal")

    def full_original_unit_fixture(self):
        # Synthetic protocol correlation data only, not a Dart typed body book
        # or actual producer evidence. Keep the full variant/theme/style shape.
        styles = ("defaultStyle", "liquidGlass", "neoBrutalism", "claymorphism", "neumorphism")
        supported_variants = {2, 4, 7, 10, 13, 18, 23}
        fields = ["backgroundColor", "borderColor", "borderRadiusPx", "borderWidthPx",
                  "boxShadow", "color", "fontFamily", "fontSizePx", "fontWeight",
                  "heightPx", "letterSpacingPx", "lineHeightPx", "opacity",
                  "outlineOffsetPx", "outlineWidthPx", "paddingPx", "widthPx"]
        entries, cases, requests = [], [], []
        for variant in range(28):
            for theme in ("light", "dark"):
                for style in styles:
                    entry = dict(key=f"unit-original-{variant}-{theme}-{style}",
                                 component="button", variant=f"unit-variant-{variant}",
                                 theme=theme, surfaceStyle=style,
                                 probes=[dict(role="root", fields=list(fields))])
                    entries.append(entry)
                    cases.append(dict(key=entry["key"], originalDescriptor=entry,
                                      supportsBody=variant in supported_variants))
                    requests.append(dict(descriptor=entry))
        return dict(entries=entries), dict(cases=cases,
            originalRequestBook=dict(requests=requests))

    def unit_subset(self, manifest, book, indices):
        return (dict(entries=[manifest["entries"][i] for i in indices]),
                dict(cases=[book["cases"][i] for i in indices], originalRequestBook=dict(
                    requests=[book["originalRequestBook"]["requests"][i] for i in indices])))

    def test_full280_keeps_all_original_slots_and_70_supported_210_unsupported(self):
        manifest, book = self.full_original_unit_fixture()
        rows = roster(manifest, book)
        self.assertEqual([row["slot"] for row in rows], list(range(280)))
        self.assertEqual([row["originalKey"] for row in rows],
                         [entry["key"] for entry in manifest["entries"]])
        supported = [row["slot"] for row in rows if row["supported"]]
        self.assertEqual(len(supported), 70)
        self.assertEqual(sum(not row["supported"] for row in rows), 210)
        self.assertEqual(supported[0], 20)
        self.assertNotEqual(supported, list(range(70)))
        self.assertFalse(rows[0]["supported"])
        self.assertEqual(len(manifest["entries"][0]["probes"][0]["fields"]), 17)

    def test_supported_only70_is_not_the_full_original_roster(self):
        manifest, book = self.full_original_unit_fixture()
        indices = [i for i, case in enumerate(book["cases"]) if case["supportsBody"]]
        self.assertEqual(len(indices), 70)
        with self.assertRaises(Failure):
            roster(*self.unit_subset(manifest, book, indices))

    def test_default_style_only56_is_not_the_full_original_roster(self):
        manifest, book = self.full_original_unit_fixture()
        indices = [i for i, entry in enumerate(manifest["entries"])
                   if entry["surfaceStyle"] == "defaultStyle"]
        self.assertEqual(len(indices), 56)
        with self.assertRaises(Failure):
            roster(*self.unit_subset(manifest, book, indices))

    def test_dropping_an_unsupported_original_row_is_rejected(self):
        manifest, book = self.full_original_unit_fixture()
        self.assertFalse(book["cases"][0]["supportsBody"])
        with self.assertRaises(Failure):
            roster(*self.unit_subset(manifest, book, list(range(1, 280))))

    def test_full280_with_wrong_supported_cardinality_is_rejected(self):
        for changed_slot, supported in [(20, False), (0, True)]:
            with self.subTest(changed_slot=changed_slot):
                manifest, book = self.full_original_unit_fixture()
                book["cases"][changed_slot]["supportsBody"] = supported
                with self.assertRaises(Failure):
                    roster(manifest, book)

    def test_full280_request_descriptor_order_mismatch_is_rejected(self):
        manifest, book = self.full_original_unit_fixture()
        requests = book["originalRequestBook"]["requests"]
        requests[20], requests[21] = requests[21], requests[20]
        with self.assertRaises(Failure):
            roster(manifest, book)

    def test_full280_duplicate_original_key_is_rejected(self):
        manifest, book = self.full_original_unit_fixture()
        # Descriptors still agree across input arrays; uniqueness must reject it.
        duplicate = manifest["entries"][0]["key"]
        manifest["entries"][1]["key"] = duplicate
        book["cases"][1]["key"] = duplicate
        with self.assertRaises(Failure):
            roster(manifest, book)

    def test_successful_reporter_done_does_not_hide_an_earlier_error(self):
        with self.assertRaises(Failure):
            framework_eof(encoded(dict(type="error", error="earlier failure")) +
                          encoded(dict(type="done", success=True)))

    def reporter_events(self):
        # Schema-faithful package:test layout: hidden belongs to testDone.
        return [dict(type="testStart", test=dict(id=1, name="loading producer")),
                dict(type="testDone", testID=1, result="success", skipped=False, hidden=True),
                dict(type="testStart", test=dict(id=2, name="whole original Native roster")),
                dict(type="testDone", testID=2, result="success", skipped=False, hidden=False),
                dict(type="done", success=True)]

    def test_real_reporter_layout_joins_hidden_completions_to_their_starts(self):
        result = framework_eof(b"".join(encoded(row) for row in self.reporter_events()))
        self.assertEqual(result["frameworkDriverTests"], 1)

    def test_hidden_loading_success_is_not_a_real_driver_completion(self):
        rows = self.reporter_events()
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows[:2] + rows[-1:]))

    def test_start_hidden_cannot_replace_a_missing_completion_hidden_field(self):
        rows = self.reporter_events()
        rows[2]["test"]["hidden"] = False
        del rows[3]["hidden"]
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows))

    def test_two_visible_driver_completions_are_rejected(self):
        rows = self.reporter_events()
        rows[1]["hidden"] = False
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows))

    def test_started_but_unfinished_driver_cannot_hide_behind_global_done(self):
        rows = self.reporter_events()
        del rows[3]
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows))

    def test_late_first_close_cannot_extend_the_absolute_cleanup_ceiling(self):
        selected = Deadline(int(time.time() * 1000) + 50, 20)
        time.sleep(0.15)
        with self.assertRaises(Failure):
            selected.remaining(cleanup=True)


@unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
class FailedCloseReporterTests(OwnedResources):
    def failed_parent(self, *, reporter_exit, blocked=False):
        # A synthetic reporter stands in for Flutter only in this operator
        # unit. _run still owns the real child/socket/peer and real EEXIST.
        root = self.root.resolve()
        worktree = root / "worktree"
        (worktree / "packages/coui_flutter").mkdir(parents=True)
        manifest, book = FileAndWireTests.full_original_unit_fixture(self)
        for case in book["cases"]:
            case["unsupportedReason"] = None if case["supportsBody"] else "unit unsupported"
        book["originalRequestBook"]["requests"][0]["context"] = {
            "constraintParameters": {"profile": native_parent.PROFILE}}
        source_head, source_tree = "a" * 40, "b" * 40
        manifest_path, book_path = root / "manifest.json", root / "book.json"
        manifest_path.write_bytes(encoded(manifest))
        book_path.write_bytes(encoded(book))
        reporter = FileAndWireTests.reporter_events(self)
        if reporter_exit:
            reporter[-2]["result"] = "error"
            reporter[-1]["success"] = False
        flutter = root / "unit-reporter"
        flutter.write_text(
            "#!" + sys.executable + "\n"
            "import json,os,signal,socket,sys,time\n"
            "def terminated(*unused):\n"
            " print(json.dumps({'type':'error','error':'reporter drain interrupted'}),flush=True)\n"
            " raise SystemExit(9)\n"
            "signal.signal(signal.SIGTERM,terminated)\n"
            "c=json.load(open(os.environ['PARITY_VARIANT_ORIGIN_ROOT_CONFIG']))\n"
            "s=socket.socket(socket.AF_UNIX);s.connect(c['socketPath'])\n"
            "command=json.loads(s.makefile('rb').readline())\n"
            "assert command['operation']=='close'\n"
            "event=dict(namespace='docs-live-source-control-v1',event='closed',"
            "runId=c['runId'],originalKey=None,slot=None,payload={})\n"
            "s.sendall((json.dumps(event)+'\\n').encode());s.close()\n"
            # Release is tied to the parent's first real wait, not a sleep or
            # scheduler race. TERM-first cannot complete this reporter drain.
            "assert sys.stdin.buffer.read(1)==b'1'\n"
            + ("while True: signal.pause()\n" if blocked else "")
            + "events=" + repr(reporter) + "\n"
            "for event in events: print(json.dumps(event),flush=True)\n"
            "raise SystemExit(" + str(reporter_exit) + ")\n")
        flutter.chmod(0o755)
        go = root / "RootGO.json"
        go.write_bytes(encoded(dict(operator="Root", sourceHead=source_head,
            sourceTree=source_tree, runId="unit-failed-reporter", flutterRef=PinnedFile.read(flutter).ref())))
        args = SimpleNamespace(worktree=worktree, flutter=flutter,
            manifest=manifest_path, manifest_sha256=PinnedFile.read(manifest_path).ref()["sha256"],
            book=book_path, book_sha256=PinnedFile.read(book_path).ref()["sha256"],
            root_go=go, root_go_sha256=PinnedFile.read(go).ref()["sha256"],
            output=root / "actual-parent", source_head=source_head, source_tree=source_tree,
            deadline_unix_milliseconds=int(time.time() * 1000) + 10000,
            cleanup_milliseconds=200 if blocked else 2000, maximum_frame_bytes=65536)
        scope = Scope(os.getpid(), os.getpgid(0), os.getsid(0), os.getpid(),
                      process_identity(os.getpid())[1], str(self.root))
        original_publish, original_popen = Journal.publish, subprocess.Popen
        terminations = []

        def collide(journal, name, raw):
            if journal.path.name == "origin" and name == "ledger-000000.json":
                (journal.path / name).mkdir()
            return original_publish(journal, name, raw)

        def launch(argv, **options):
            if str(argv[0]) != str(flutter):
                return original_popen(argv, **options)
            child = original_popen(argv, stdin=subprocess.PIPE, **options)
            self.children.append(child)
            original_wait, original_terminate = child.wait, child.terminate

            def wait(timeout=None):
                if not child.stdin.closed:
                    try:
                        child.stdin.write(b"1")
                        child.stdin.flush()
                    except BrokenPipeError:
                        pass
                    finally:
                        child.stdin.close()
                return original_wait(timeout=timeout)

            def terminate():
                terminations.append(child.pid)
                original_terminate()

            child.wait, child.terminate = wait, terminate
            return child

        started = time.monotonic()
        with mock.patch.object(Scope, "capture", return_value=scope), \
                mock.patch.object(native_parent, "git_epoch", return_value=(source_head, source_tree)), \
                mock.patch.object(Journal, "publish", new=collide), \
                mock.patch.object(native_parent.subprocess, "Popen", side_effect=launch):
            with self.assertRaises(FileExistsError) as caught:
                native_parent.run_source_origin(args)
        elapsed = time.monotonic() - started
        child = self.children[-1]
        child.wait(timeout=5)  # Test owns final reap if production's budget expired.
        eof = decode((args.output / "parent-EOF.json").read_bytes())
        self.assertEqual(eof["failure"], repr(caught.exception))
        self.assertEqual(eof["terminal"], "failed")
        self.assertFalse(eof["wholePairedCohortQualified"])
        self.assertTrue(eof["socketDirectoryAbsent"])
        self.assertEqual(decode(bytes.fromhex(eof["lastRetainedWireBytesHex"]))["event"], "closed")
        output = (args.output / "producer.stdout").read_bytes()
        return child, eof, output, terminations, elapsed

    def test_closed_failure_waits_for_actual_reporter_drain_and_preserves_primary(self):
        for code in (0, 1):
            with self.subTest(reporterExit=code):
                # Each invocation has fresh owned inputs, outputs and children.
                invocation = self.root / ("reporter-" + str(code))
                invocation.mkdir()
                old_root, self.root = self.root, invocation
                try:
                    child, eof, output, terminations, _ = self.failed_parent(reporter_exit=code)
                finally:
                    self.root = old_root
                self.assertEqual(terminations, [])
                self.assertEqual(child.returncode, code)
                self.assertEqual(eof["childExitCode"], code)
                self.assertEqual(eof["cleanupErrors"], [])
                reporter = [decode(row) for row in output.splitlines()]
                self.assertEqual(reporter[-1], dict(type="done", success=code == 0))
                self.assertNotIn(b"reporter drain interrupted", output)
                if code == 0:
                    self.assertEqual(framework_eof(output)["frameworkDriverTests"], 1)

    def test_closed_failure_reporter_timeout_remains_bounded_and_preserves_primary(self):
        child, eof, output, terminations, elapsed = self.failed_parent(reporter_exit=0, blocked=True)
        self.assertEqual(terminations, [child.pid])
        self.assertLess(elapsed, 3)
        self.assertTrue(any(error.startswith("Origin failure close/SDK EOF: ") and
                            "TimeoutExpired" in error for error in eof["cleanupErrors"]))
        self.assertFalse(any(decode(row).get("type") == "done" for row in output.splitlines()))


class HeldSessionTests(OwnedResources):
    """Real child/socket/FS with synthetic payloads; no Flutter qualification."""
    def test_linked_options_reject_data_and_changed_or_closing_clock_before_driver(self):
        args=SimpleNamespace(deadline_unix_milliseconds=int(time.time()*1000)+30000,
                                cleanup_milliseconds=2000)
        with mock.patch.object(native_parent,"_native_parent_steps") as driver:
            with self.assertRaises(Failure):
                native_parent._NativeAuthoredCaseSession(args,notify_failure={"revoke":True})
            with self.assertRaises(Failure):
                native_parent._NativeAuthoredCaseSession(args,deadline={"unix_ms":args.deadline_unix_milliseconds})
            with self.assertRaises(Failure):
                native_parent._NativeAuthoredCaseSession(args,
                    deadline=Deadline(args.deadline_unix_milliseconds+1,args.cleanup_milliseconds))
            clock=Deadline(args.deadline_unix_milliseconds,args.cleanup_milliseconds)
            clock.begin_close()
            with self.assertRaises(Failure):native_parent._NativeAuthoredCaseSession(args,deadline=clock)
            driver.assert_not_called()

    def parent_fixture(self, *, blocked_guard=False, blocked_reporter=False, viewport_frame=False):
        root = self.root.resolve()
        worktree = root / "worktree"
        (worktree / "packages/coui_flutter").mkdir(parents=True)
        manifest, book = FileAndWireTests.full_original_unit_fixture(self)
        fields = manifest["entries"][0]["probes"][0]["fields"]
        dependencies = {name: ["borderWidthPx"] if name == "borderColor" else [] for name in fields}
        for slot, (case, request) in enumerate(zip(book["cases"], book["originalRequestBook"]["requests"])):
            case.update(supportsBody=20 <= slot < 90,
                unsupportedReason=None if 20 <= slot < 90 else "unit unsupported",
                originalRequestValueSha256="a" * 64, caseValueSha256="c" * 64,
                originalScene=dict(selections=[dict(kind="props", component="button")]))
            request.update(dependencies=dependencies,
                context=dict(constraintParameters=dict(profile=native_parent.PROFILE)))
        from tool.parity.src.source.native_docs_authored_case_parent import QUANTITY
        cases = dict(schemaVersion=1, kind=QUANTITY, originalBodyBookValueSha256="d" * 64,
            originalRows=[dict(quantityId=QUANTITY, originalKey=case["key"], slot=slot,
                originalRequestValueSha256="a" * 64, originalBodyCaseValueSha256="c" * 64,
                originalSelection=dict(kind="props", component="button") if case["supportsBody"] else None,
                semanticDeclaration=dict(component="button") if case["supportsBody"] else None,
                unsupportedReason=case["unsupportedReason"], authoredCaseSha256="e" * 64,
                supported=case["supportsBody"], **native_parent.ORIGIN_GATES)
                for slot, case in enumerate(book["cases"])], **native_parent.ORIGIN_GATES)
        (root / "inputs").mkdir()
        paths = {}
        for name, value in [("manifest", manifest), ("book", book), ("case-book", cases)]:
            paths[name] = root / "inputs" / (name + ".json")
            paths[name].write_bytes(encoded(value))
        fixture = root / "unit-fixture.json"
        fixture.write_bytes(encoded(dict(manifest=manifest, book=book, cases=cases,
            reporter=FileAndWireTests.reporter_events(self), blockedGuard=blocked_guard,
            blockedReporter=blocked_reporter,viewportFrame=viewport_frame)))
        flutter = root / "unit-case-peer"
        # This stand-in implements the closed case protocol, including real
        # waits for caller release. It never invokes or represents Flutter.
        flutter.write_text("#!" + sys.executable + "\n" + textwrap.dedent('''
            import base64,hashlib,json,os,signal,socket,struct,sys,zlib
            from pathlib import Path
            def encoded(value):
                return (json.dumps(value,ensure_ascii=False,separators=(',',':'))+'\\n').encode()
            f=json.load(open(sys.argv[0]+'.fixture'))
            c=json.load(open(os.environ['PARITY_VARIANT_CASE_ROOT_CONFIG']))
            frame_spec=None
            if f['viewportFrame']:
                raw=Path(os.environ['PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC']).read_bytes()
                assert hashlib.sha256(raw).hexdigest()==os.environ['PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC_SHA256']
                assert 'PARITY_VARIANT_CASE_SELECTED_ROOT_RASTER' not in os.environ
                frame_spec=json.loads(raw)
                def chunk(kind,data):
                    return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data)&0xffffffff)
                pixels=(b'\\0'+b'\\x12\\x34\\x56\\xff'*800)*1200
                png=b'\\x89PNG\\r\\n\\x1a\\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',800,1200,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(pixels))+chunk(b'IEND',b'')
            else:
                assert 'PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC' not in os.environ
                assert 'PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC_SHA256' not in os.environ
            gates={key:False for key in f['cases'] if key not in
                ['schemaVersion','kind','originalBodyBookValueSha256','originalRows']}
            rows=[dict(originalKey=e['key'],slot=i,supported=20<=i<90)
                for i,e in enumerate(f['manifest']['entries'])]
            s=socket.socket(socket.AF_UNIX);s.connect(c['socketPath']);stream=s.makefile('rb')
            namespace='docs-live-source-control-v1'
            origin_namespace='docs-source-origin-query-v1'
            case_namespace='docs-authored-variant-row-case-v1'
            active=None; visited={}; starts=[]; guards=0; source=None; projection=None
            def send(name,payload,row=None):
                s.sendall(encoded(dict(namespace=namespace,event=name,runId=c['runId'],
                    originalKey=None if row is None else row['originalKey'],
                    slot=None if row is None else row['slot'],payload=payload)))
            def snapshot(status,retired=False):
                return dict(localHistory=dict(status=status,key=active['originalKey'],platform='flutter',
                    sourceLiteral=source,sourceRecordValueSha256='b'*64,**gates),
                    sourceLiteral=source,contextAudit={},normalOwnersRetired=retired,
                    historyFailure=None,proposalFailure=None,contextFailure=None,abortFailure=None,
                    actorErrors=[],**gates)
            for raw in stream:
                command=json.loads(raw);op=command['operation']
                assert command['runId']==c['runId']
                if op=='open':
                    send('opened',dict(originalRoster=rows,profile=dict(profile=c['profile']),
                        sourceHead=c['sourceHead'],sourceTree=c['sourceTree'],
                        manifestSha256=c['manifestSha256'],bodyBookSha256=c['bodyBookSha256']))
                elif op=='start-case':
                    if active is not None:
                        retired=snapshot('accepted',True);visited[active['originalKey']]=retired
                        send('case-closed',retired,active)
                    assert command['slot']==20+len(starts)
                    active=rows[command['slot']];starts.append(active['originalKey']);guards=0
                    dependencies=f['book']['originalRequestBook']['requests'][active['slot']]['dependencies']
                    source=encoded(dict(observation=dict(fields=[dict(field=k,status='observed',
                        dependencies=v) for k,v in dependencies.items()],
                        localEvidence=dict(frameId=None,sourceProofId=None)))).decode()
                    send('pending',snapshot('pending'),active)
                elif op=='accept':
                    send('accepted',snapshot('accepted'),active)
                elif op=='query-origin':
                    projection=dict(schemaVersion=1,kind='historical-docs-native-source-origin-projection',
                        namespace=command['namespace'],runId=c['runId'],originalKey=active['originalKey'],
                        slot=active['slot'],platform='flutter',scope='accepted-source-origin-only',
                        requestSha256='a'*64,sourceSha256='b'*64,fields=[dict(field=k,
                        sourceStatus='observed',dependencies=v,rejectionReason=None)
                        for k,v in dependencies.items()],**gates)
                    send('origin-projection',dict(projectionLiteral=encoded(projection).decode(),**gates),active)
                elif op=='query-authored-case':
                    projection=dict(schemaVersion=1,kind='historical-docs-authored-case-projection',
                        namespace=case_namespace,scope='accepted-normal-return-authored-case-only',
                        runId=c['runId'],originalKey=active['originalKey'],slot=active['slot'],platform='flutter',
                        authoredCaseSha256='e'*64,requestSha256='a'*64,sourceSha256='b'*64,
                        normalEntry='renderFlutterScene',normalSceneFactoryCalls=1,
                        internalPropsFactoryCalls='unobserved',semanticDeclaration=dict(component='button'),**gates)
                    send('authored-case-projection',dict(projectionLiteral=encoded(projection).decode(),**gates),active)
                elif op=='require-case-current':
                    guards+=1
                    if f['blockedGuard'] and guards==2:
                        continue
                    value=dict(schemaVersion=1,kind='historical-docs-authored-case-currentness',
                        namespace=case_namespace,runId=c['runId'],originalKey=active['originalKey'],
                        slot=active['slot'],platform='flutter',authoredCaseSha256='e'*64,
                        projectionValueSha256='f'*64,
                        projectionLiteralSha256=hashlib.sha256(encoded(projection)).hexdigest(),**gates)
                    send('authored-case-current',dict(currentnessLiteral=encoded(value).decode(),**gates),active)
                elif op=='capture-viewport-frame':
                    assert frame_spec is not None
                    current=dict(schemaVersion=1,kind='historical-docs-authored-case-currentness',
                        namespace=case_namespace,runId=c['runId'],originalKey=active['originalKey'],
                        slot=active['slot'],platform='flutter',authoredCaseSha256='e'*64,
                        projectionValueSha256='f'*64,
                        projectionLiteralSha256=hashlib.sha256(encoded(projection)).hexdigest(),**gates)
                    identity=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1]
                    frame=dict(schemaVersion=1,kind='local-held-Native-VariantRow-viewport-frame',
                        quantityId=frame_spec['quantityId'],spec=frame_spec,
                        frame=dict(x=0,y=0,width=800,height=1200),frameToViewTransform=identity,
                        componentToFrameTransform=[*identity[:12],399.5,43.5,0,1],
                        logicalRootSize=dict(width=1,height=1),
                        actualFrameConstraints=dict(minWidth=800,maxWidth=800,minHeight=1200,maxHeight=1200),
                        view=dict(physicalSize=dict(width=800,height=1200),devicePixelRatio=1),
                        normalSceneFactoryCalls=1,requestValueSha256='a'*64,bodyCaseValueSha256='c'*64,
                        finiteBoundaryOnly=True,raster=dict(pixelRatio=1,width=800,height=1200,
                        pngBytes=len(png),pngSha256=hashlib.sha256(png).hexdigest(),
                        pngBase64=base64.b64encode(png).decode()),**gates)
                    value=dict(schemaVersion=1,kind='historical-local-Native-VariantRow-viewport-frame',
                        namespace='docs-native-authored-variant-row-case-control-v1',runId=c['runId'],
                        originalKey=active['originalKey'],slot=active['slot'],platform='flutter',
                        authoredCaseSha256='e'*64,requestSha256='a'*64,
                        beforeCurrentnessLiteral=encoded(current).decode(),afterCurrentnessLiteral=encoded(current).decode(),
                        frame=frame,**gates)
                    send('viewport-frame',dict(frameLiteral=encoded(value).decode(),**gates),active)
                elif op=='close':
                    if active is not None:
                        retired=snapshot('accepted',True);visited[active['originalKey']]=retired
                        send('case-closed',retired,active)
                    complete=len(starts)==70
                    send('closed',dict(producerEOF=dict(terminal='completed' if complete else 'failed',
                        terminalError=None,inputEOFStatus='unchanged',inputEOFError=None,cleanupError=None,
                        frameworkDriverCount=1,PNGAttempted=False,cleanup={k:True for k in
                        ['normalEmptyRootPumped','viewMetricsRestored','iconCacheDirectoryRestored',
                         'ownedProcessIconMemoryCleared']}),controlHistory=dict(phase='closed',
                        closeRequested=True,terminalError=None,errors=[],originalSupportedOrdinals=list(range(20,90)),
                        visited=visited)))
                    stream.close();s.close()
                    if f['blockedReporter']:
                        while True: signal.pause()
                    output=Path(os.environ['PARITY_VARIANT_CASE_OUT']);output.mkdir()
                    ledger=dict(terminal='completed' if complete else 'failed',failures={},
                        originalEntries=f['manifest']['entries'],originalBodyBook=f['book'],packets=[{}]*280,
                        attemptedKeys=starts,sourceHead=c['sourceHead'],sourceTree=c['sourceTree'],
                        inputEOFStatus='unchanged',inputEOFError=None,cleanupError=None,rootControlError=None,
                        contextProfile=dict(profile=c['profile']),**gates)
                    (output/'ledger-000000.json').write_bytes(encoded(ledger))
                    for event in f['reporter']:
                        if not complete and event['type']=='testDone':event=dict(event,result='error')
                        if not complete and event['type']=='done':event=dict(event,success=False)
                        print(json.dumps(event),flush=True)
                    raise SystemExit(0 if complete else 1)
                else:
                    raise AssertionError('Unexpected actual unit command: '+op)
        '''))
        flutter.chmod(0o755)
        flutter.with_name(flutter.name + ".fixture").write_bytes(fixture.read_bytes())
        head, tree = "a" * 40, "b" * 40
        go = root / "RootGO.json"
        go.write_bytes(encoded(dict(operator="Root", sourceHead=head, sourceTree=tree,
            runId="synthetic-held-session", flutterRef=PinnedFile.read(flutter).ref(),
            authoredCaseBookSha256=PinnedFile.read(paths["case-book"]).ref()["sha256"])))
        args = SimpleNamespace(worktree=worktree, flutter=flutter,
            manifest=paths["manifest"], manifest_sha256=PinnedFile.read(paths["manifest"]).ref()["sha256"],
            book=paths["book"], book_sha256=PinnedFile.read(paths["book"]).ref()["sha256"],
            case_book=paths["case-book"], case_book_sha256=PinnedFile.read(paths["case-book"]).ref()["sha256"],
            root_go=go, root_go_sha256=PinnedFile.read(go).ref()["sha256"], output=root / "parent",
            source_head=head, source_tree=tree, deadline_unix_milliseconds=int(time.time()*1000)+30000,
            cleanup_milliseconds=300 if blocked_reporter else 2000, maximum_frame_bytes=1048576)
        if blocked_guard: args.deadline_unix_milliseconds=int(time.time()*1000)+1000
        if viewport_frame:
            spec=dict(schemaVersion=1,quantityId="variant-row-whole-viewport-frame-v1",
                profile=native_parent.PROFILE,frame=dict(x=0,y=0,width=800,height=1200,pixelRatio=1),
                layoutPolicy="retain-original-normal-stage-and-host",coordinateSpace="actual-viewport-origin",
                extent="finite-viewport-only",**native_parent.ORIGIN_GATES)
            spec_path=root/"inputs/viewport-frame.json";spec_path.write_bytes(encoded(spec))
            args.viewport_frame_spec=spec_path;args.viewport_frame_spec_sha256=PinnedFile.read(spec_path).ref()["sha256"]
            args.maximum_frame_bytes=16777216
            go_value=decode(go.read_bytes());go_value["viewportFrameSpecRef"]=PinnedFile.read(spec_path).ref()
            go.write_bytes(encoded(go_value));args.root_go_sha256=PinnedFile.read(go).ref()["sha256"]
        scope = Scope(os.getpid(), os.getpgid(0), os.getsid(0), os.getpid(),
                      process_identity(os.getpid())[1], str(self.root))
        for patch in [mock.patch.object(Scope,"capture",return_value=scope),
                      mock.patch.object(Scope,"require_current",return_value=None),
                      mock.patch.object(native_parent,"git_epoch",return_value=(head,tree))]:
            patch.start();self.addCleanup(patch.stop)
        return args

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_viewport_optin_uses_the_real_private_session_env_and_all70_owned_frame_stores(self):
        args=self.parent_fixture(viewport_frame=True)
        # All70 durable PNG/ledger publications need a bounded functional-test
        # budget on hosted disks; deadline-failure controls keep their short limits.
        args.deadline_unix_milliseconds=int(time.time()*1000)+120000
        self.assertEqual(native_parent._run(args,native_parent._RootProfile.authored_case),0)
        eof=decode((args.output/"parent-EOF.json").read_bytes())
        self.assertEqual(eof["childExitCode"],0)
        self.assertEqual(eof["authoredCaseProgress"]["viewportFrameSpecRef"],PinnedFile.read(args.viewport_frame_spec).ref())
        rows=eof["authoredCaseProgress"]["originalRows"]
        self.assertEqual(sum(bool(r["viewportFrame"]["pngRef"]) for r in rows),70)
        self.assertTrue(all(not r["viewportFrame"]["attempted"] for r in rows if not r["supported"]))
        self.assertEqual(sum(c["operation"]=="capture-viewport-frame" for c in eof["commandHistory"]),70)
        self.assertEqual(sum(c["operation"]=="require-case-current" for c in eof["commandHistory"]),350)
        self.assertTrue(all(eof[k] is False for k in native_parent.ORIGIN_GATES))
        self.assertTrue(eof["socketDirectoryAbsent"])

    def test_viewport_go_cli_and_selected_root_conflicts_are_rejected_before_any_child(self):
        for change in [lambda a:setattr(a,"viewport_frame_spec_sha256","0"*64),
                       lambda a:setattr(a,"selected_root_raster",True),
                       lambda a:setattr(a,"viewport_frame_spec",None)]:
            case=self.root/("prelaunch-"+uuid.uuid4().hex[:6]);case.mkdir()
            original,self.root=self.root,case
            try:
                args=self.parent_fixture(viewport_frame=True);change(args)
                with mock.patch.object(native_parent.subprocess,"Popen") as launch:
                    with self.assertRaises(Failure):native_parent._run(args,native_parent._RootProfile.authored_case)
                launch.assert_not_called()
                self.assertFalse(args.output.exists())
            finally:self.root=original

    def test_viewport_input_parent_overlap_is_rejected_before_launch_and_owned_socket_is_reclaimed(self):
        args=self.parent_fixture(viewport_frame=True)
        original=args.viewport_frame_spec.read_bytes()
        overlapping=self.root.resolve()/"viewport-spec.json";overlapping.write_bytes(original)
        args.viewport_frame_spec=overlapping
        go=decode(args.root_go.read_bytes());go["viewportFrameSpecRef"]=PinnedFile.read(overlapping).ref()
        args.root_go.write_bytes(encoded(go));args.root_go_sha256=PinnedFile.read(args.root_go).ref()["sha256"]
        with mock.patch.object(native_parent.subprocess,"Popen") as launch:
            with self.assertRaisesRegex(Failure,"overlaps") as caught:
                native_parent._run(args,native_parent._RootProfile.authored_case)
        launch.assert_not_called()
        self.assertEqual(overlapping.read_bytes(),original)
        eof=self.assert_failed_session(args,caught.exception)
        self.assertIsNone(eof["childExitCode"])

    def assert_failed_session(self, args, cause):
        eof=decode((args.output/"parent-EOF.json").read_bytes())
        self.assertEqual(eof["terminal"],"failed")
        self.assertEqual(eof["failure"],repr(cause))
        self.assertTrue(eof["socketDirectoryAbsent"])
        self.assertFalse(eof["centralCurrentAdmissionProved"])
        self.assertTrue(all(eof[key] is False for key in native_parent.ORIGIN_GATES))
        return eof

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_default_case_cli_drives_all70_through_the_real_owned_session(self):
        args=self.parent_fixture()
        self.assertEqual(native_parent._run(args,native_parent._RootProfile.authored_case),0)
        eof=decode((args.output/"parent-EOF.json").read_bytes())
        self.assertEqual(eof["childExitCode"],0)
        self.assertEqual(eof["normalFrameworkEOF"]["frameworkDriverTests"],1)
        self.assertEqual(eof["authoredCaseProgress"]["completedLocalUsesAndRetirements"],70)
        self.assertEqual(len(eof["originalRoster"]),280)
        self.assertEqual(len(eof["commandHistory"]),492)
        self.assertEqual(sum(c["operation"]=="require-case-current" for c in eof["commandHistory"]),210)
        self.assertTrue(eof["socketDirectoryAbsent"])

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_session_holds_real_child_and_socket_until_explicit_use_and_normal_retirement(self):
        args=self.parent_fixture()
        with native_parent._NativeAuthoredCaseSession(args) as session:
            self.children.append(session._resources.child)
            first=session.acquire_next()
            child=session._resources.child
            self.assertIsNone(child.poll())
            first.require_current();first.require_current()
            self.assertEqual(sum(c["operation"]=="start-case" for c in session._resources.wire.commands),1)
            self.assertIsNone(first._archive._progress[20]["useRef"])
            first.consume();session.release_current()
            self.assertTrue(first._archive._progress[20]["normalRetirementRef"])
            count=len(session._resources.wire.commands)
            with self.assertRaises(Failure):first.require_current()
            self.assertEqual(len(session._resources.wire.commands),count)
            for _ in range(69):
                session.acquire_next().consume();session.release_current()
            self.assertFalse((args.output/"parent-EOF.json").exists())
            self.assertEqual(session.finish(),0)
            self.assertEqual(child.poll(),0)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_caller_exception_retires_admission_and_keeps_the_original_failure(self):
        args=self.parent_fixture();cause=RuntimeError("caller failed while this exact case was held")
        with self.assertRaises(RuntimeError) as caught:
            with native_parent._NativeAuthoredCaseSession(args) as session:
                self.children.append(session._resources.child)
                held=session.acquire_next();child=session._resources.child
                raise cause
        self.assertIs(caught.exception,cause)
        eof=self.assert_failed_session(args,cause)
        self.assertEqual(eof["childExitCode"],1)
        self.assertEqual(eof["cleanupErrors"],[])
        self.assertEqual(child.poll(),1)
        self.assertIsNone(held._archive._admission)
        self.assertEqual(eof["acceptedHistory"][held._row["originalKey"]]["payload"]["localHistory"]["status"],"accepted")

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_linked_revocation_precedes_native_close_wait_and_shares_cleanup_clock(self):
        args=self.parent_fixture(blocked_reporter=True)
        clock=Deadline(args.deadline_unix_milliseconds,args.cleanup_milliseconds)
        cause=RuntimeError("linked Root cancellation before reporter drain")
        notified=[]
        def revoke(error):
            notified.append(dict(cause=error,admission=held._archive._admission,
                close_attempted=session._resources.wire.close_attempted,
                child_exit=child.poll(),close_end=clock.first_close_end))
        with self.assertRaises(RuntimeError) as caught:
            with native_parent._NativeAuthoredCaseSession(args,deadline=clock,
                    notify_failure=revoke) as session:
                child=session._resources.child;self.children.append(child)
                self.assertIs(session._resources.wire.deadline,clock)
                held=session.acquire_next()
                raise cause
        self.assertIs(caught.exception,cause)
        self.assertEqual(len(notified),1)
        event=notified[0]
        self.assertIs(event["cause"],cause)
        self.assertIsNone(event["admission"])
        self.assertIsNone(event["child_exit"])
        self.assertFalse(event["close_attempted"])
        self.assertIsNotNone(event["close_end"])
        self.assertEqual(clock.first_close_end,event["close_end"])
        eof=self.assert_failed_session(args,cause)
        self.assertTrue(any("Origin failure close/SDK EOF:" in e for e in eof["cleanupErrors"]))
        child.wait(timeout=5)  # Exact unit-owned reap; not healthy producer credit.
        self.assertNotEqual(child.returncode,0)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_linked_notifier_error_preserves_primary_and_still_drains_native(self):
        args=self.parent_fixture();cause=RuntimeError("primary linked caller failure");notifications=[]
        def revoke(error):
            notifications.append(error)
            raise ValueError("linked notifier secondary error")
        with self.assertRaises(RuntimeError) as caught:
            with native_parent._NativeAuthoredCaseSession(args,notify_failure=revoke) as session:
                child=session._resources.child;self.children.append(child)
                held=session.acquire_next()
                raise cause
        self.assertIs(caught.exception,cause)
        self.assertEqual(notifications,[cause])
        self.assertIsNone(held._archive._admission)
        eof=self.assert_failed_session(args,cause)
        self.assertTrue(any("Linked Root revocation:" in e and
            "linked notifier secondary error" in e for e in eof["cleanupErrors"]))
        self.assertEqual(child.poll(),1)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_early_context_exit_is_failed_not_successful_partial_eof(self):
        args=self.parent_fixture()
        with self.assertRaisesRegex(Failure,"left before whole normal EOF") as caught:
            with native_parent._NativeAuthoredCaseSession(args) as session:
                self.children.append(session._resources.child)
                held=session.acquire_next();held.consume()
        eof=self.assert_failed_session(args,caught.exception)
        self.assertEqual(eof["authoredCaseProgress"]["completedLocalUsesAndRetirements"],0)
        self.assertIsNone(eof["normalFrameworkEOF"])
        self.assertIsNone(held._archive._admission)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_publication_failure_preserves_sentinel_accepted_bytes_and_natural_failure_exit(self):
        args=self.parent_fixture()
        with self.assertRaises(FileExistsError) as caught:
            with native_parent._NativeAuthoredCaseSession(args) as session:
                self.children.append(session._resources.child)
                held=session.acquire_next()
                accepted=(args.output/"accepted-020.json").read_bytes()
                destination=args.output/"authored-case/use-020.json"
                destination.write_bytes(b"original case-use sentinel")
                held.consume()
        eof=self.assert_failed_session(args,caught.exception)
        self.assertEqual(destination.read_bytes(),b"original case-use sentinel")
        self.assertEqual((args.output/"accepted-020.json").read_bytes(),accepted)
        self.assertEqual(eof["childExitCode"],1)
        self.assertEqual(eof["cleanupErrors"],[])

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_guard_deadline_revokes_the_session_and_joins_its_actual_peer(self):
        args=self.parent_fixture(blocked_guard=True);started=time.monotonic()
        with self.assertRaises((Failure,socket.timeout)) as caught:
            with native_parent._NativeAuthoredCaseSession(args) as session:
                self.children.append(session._resources.child)
                held=session.acquire_next();held.require_current()
        eof=self.assert_failed_session(args,caught.exception)
        self.assertLess(time.monotonic()-started,4)
        self.assertIsNone(held._archive._admission)
        self.assertEqual(eof["childExitCode"],1)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_cleanup_timeout_does_not_replace_the_callers_primary_failure(self):
        args=self.parent_fixture(blocked_reporter=True);started=time.monotonic()
        cause=RuntimeError("primary caller error before blocked reporter EOF")
        with self.assertRaises(RuntimeError) as caught:
            with native_parent._NativeAuthoredCaseSession(args) as session:
                self.children.append(session._resources.child)
                held=session.acquire_next();raise cause
        self.assertIs(caught.exception,cause)
        eof=self.assert_failed_session(args,cause)
        self.assertTrue(any("Origin failure close/SDK EOF:" in error for error in eof["cleanupErrors"]))
        self.assertLess(time.monotonic()-started,4)
        self.children[-1].wait(timeout=5)  # Exact unit-owned final reap, never a healthy EOF claim.
        self.assertNotEqual(self.children[-1].returncode,0)
        self.assertIsNone(held._archive._admission)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_baseexception_exit_cannot_be_recorded_as_a_successful_generator_close(self):
        args=self.parent_fixture();cause=KeyboardInterrupt("unit caller cancellation")
        with self.assertRaises(KeyboardInterrupt) as caught:
            with native_parent._NativeAuthoredCaseSession(args) as session:
                self.children.append(session._resources.child)
                held=session.acquire_next();raise cause
        self.assertIs(caught.exception,cause)
        eof=self.assert_failed_session(args,cause)
        self.assertEqual(eof["childExitCode"],1)
        self.assertIsNone(held._archive._admission)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_close_publication_obstruction_keeps_primary_and_the_existing_eof_bytes(self):
        args=self.parent_fixture();cause=RuntimeError("caller failure before obstructed final publication")
        with self.assertRaises(RuntimeError) as caught:
            with native_parent._NativeAuthoredCaseSession(args) as session:
                child=session._resources.child;self.children.append(child)
                held=session.acquire_next()
                destination=args.output/"parent-EOF.json"
                destination.write_bytes(b"existing EOF destination sentinel")
                raise cause
        self.assertIs(caught.exception,cause)
        self.assertIsInstance(cause.__cause__,FileExistsError)
        self.assertEqual(destination.read_bytes(),b"existing EOF destination sentinel")
        self.assertEqual(child.poll(),1)
        self.assertIsNone(held._archive._admission)
        resource=decode((args.output/"socket-resource-plan.json").read_bytes())
        self.assertFalse(Path(resource["path"]).exists())
        self.assertTrue((args.output/"accepted-020.json").exists())


@unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
class ActualDarwinPeerTests(OwnedResources):
    def listener(self):
        address = self.root / "peer.sock"
        listener = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        listener.bind(str(address))
        listener.listen(1)
        listener.settimeout(5)
        self.sockets.append(listener)
        return listener, address

    def client(self, address, new_session=False):
        script = ("import os,socket,sys,time; s=socket.socket(socket.AF_UNIX); "
                  "s.connect(sys.argv[1]); s.sendall(b'{\\\"nominatedPID\\\":1}\\n'); "
                  "time.sleep(10)")
        child = subprocess.Popen([sys.executable, "-c", script, str(address)],
                                 start_new_session=new_session)
        self.children.append(child)
        return child

    def unit_scope(self):
        # Synthetic unit selection, with actual OS values; production capture()
        # additionally requires the real canonical JOB_DIR process ledger.
        return Scope(os.getpid(), os.getpgid(0), os.getsid(0), os.getpid(),
                     process_identity(os.getpid())[1], str(self.root))

    def test_public_syscall_uses_actual_child_not_wire_pid_nomination(self):
        listener, address = self.listener()
        child = self.client(address)
        connection, _ = listener.accept()
        self.sockets.append(connection)
        actual = admit_peer(connection, self.unit_scope(), child)
        self.assertEqual(actual["peerPID"], child.pid)
        self.assertEqual(decode(connection.recv(65536)), dict(nominatedPID=1))

    def test_actual_foreign_session_is_rejected_before_open(self):
        listener, address = self.listener()
        child = self.client(address, new_session=True)
        connection, _ = listener.accept()
        self.sockets.append(connection)
        with self.assertRaisesRegex(Failure, "outside the owned"):
            admit_peer(connection, self.unit_scope(), child)

    def test_actual_same_scope_peer_with_wrong_launch_ancestor_is_rejected(self):
        listener, address = self.listener()
        self.client(address)
        unrelated = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(10)"])
        self.children.append(unrelated)
        connection, _ = listener.accept()
        self.sockets.append(connection)
        with self.assertRaises(Failure):
            admit_peer(connection, self.unit_scope(), unrelated)


class OriginalRoleAuthoredInputTests(OwnedResources):
    def test_absent_input_preserves_old_mode_and_exact_raw_pin_is_required(self):
        args=SimpleNamespace(original_role_authored_case_book=None)
        self.assertIsNone(native_parent._original_role_authored_input(args,{},True))
        path=self.root/'authored.json';path.write_bytes(b'{"inert":"data"}\n')
        args.original_role_authored_case_book=path
        go=dict(originalRoleAuthoredCaseBookSha256=PinnedFile.read(path).ref()['sha256'])
        selected=native_parent._original_role_authored_input(args,go,True)
        self.assertEqual(selected.raw,path.read_bytes())
        for changed_args,changed_go,role in [
            (SimpleNamespace(original_role_authored_case_book=None),go,True),
            (args,{},True),(args,go,False),
            (args,dict(originalRoleAuthoredCaseBookSha256='f'*64),True),
            (SimpleNamespace(original_role_authored_case_book=Path('relative.json')),go,True),
        ]:
            with self.subTest(go=changed_go,role=role),self.assertRaises(Failure):
                native_parent._original_role_authored_input(changed_args,changed_go,role)

    def test_incomplete_go_file_pair_is_rejected_before_sdk_launch(self):
        worktree=self.root/'worktree';worktree.mkdir()
        paths={name:self.root/(name+'.json') for name in ['manifest','book','root_go','flutter']}
        paths['manifest'].write_bytes(b'{}');paths['book'].write_bytes(b'[]')
        paths['flutter'].write_bytes(b'not executed')
        base=dict(operator='Root',sourceHead='a'*40,sourceTree='b'*40,runId='preflight-only')
        for flag,pin in [(self.root/'missing-authored.json',None),(None,'f'*64)]:
            go=dict(base)
            if pin is not None:go['originalRoleAuthoredCaseBookSha256']=pin
            paths['root_go'].write_bytes(encoded(go))
            args=SimpleNamespace(worktree=worktree,output=self.root/'output',
                source_head='a'*40,source_tree='b'*40,original_role_authored_case_book=flag,
                **paths,**{name+'_sha256':PinnedFile.read(paths[name]).ref()['sha256']
                          for name in ['manifest','book','root_go']})
            with mock.patch.object(Scope,'capture'),mock.patch.object(native_parent,'git_epoch',
                    return_value=('a'*40,'b'*40)),mock.patch.object(subprocess,'Popen') as sdk:
                with self.assertRaises(Failure):
                    next(native_parent._native_parent_steps(args,native_parent._RootProfile.original_roles))
                sdk.assert_not_called()
            self.assertFalse(args.output.exists())


if __name__ == "__main__":
    unittest.main()
