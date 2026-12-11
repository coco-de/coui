"""Protocol/owned-FS units, plus Darwin kernel-peer units; no Ego/SDK authority."""
import json
import os
from pathlib import Path
import socket
import stat
import subprocess
import sys
import threading
import time
import unittest
from unittest import mock

from tool.parity.src.source.docs_web_held_transport import (
    _HeldControlWire, _HeldWebCase, _OwnedWebSocket, _WebHeldTransport, _peer_observation,
)
from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Failure, ORIGIN_GATES, PinnedFile, Scope, encoded, git_epoch, process_identity,
)
from tool.parity.test.source.native_docs_live_source_parent_test import OwnedResources


class TransportResources(OwnedResources):
    def unit_scope(self):
        # Actual OS values, explicitly not a claim of canonical JOB_DIR capture.
        return Scope(os.getpid(), os.getpgid(0), os.getsid(0), os.getpid(),
                     process_identity(os.getpid())[1], str(self.root))

    def deadline(self):
        return Deadline(int(time.time() * 1000) + 120000, 60000)

    def binding(self):
        return dict(runId="unit-protocol-not-admission", nonce="0" * 64,
                    sourceHead="a" * 40, sourceTree="b" * 40)

    def literal(self, sequence, operation, row=None):
        return dict(schemaVersion=1, namespace="docs-held-viewport-frame-control-v1",
            **self.binding(), sequence=sequence, operation=operation,
            slot=None if row is None else row["slot"],
            originalKey=None if row is None else row["originalKey"])

    def reply(self, command, **changes):
        value = dict(command, status="ok", result={"historicalUnitDataOnly": True}, **ORIGIN_GATES)
        value.update(changes)
        return value

    def wire(self, hello=True):
        left, right = socket.socketpair()
        self.sockets.extend([left, right])
        wire = _HeldControlWire(left, self.journal(), self.deadline(), self.binding())
        if hello:
            right.sendall(encoded(dict(self.literal(0, "hello"), status="ready",
                                       result=dict(nodePID=123), **ORIGIN_GATES)))
            wire.hello()  # Synthetic protocol data only; no peer/case capability is created.
        return wire, right

    def line(self, connection):
        raw = bytearray()
        while not raw.endswith(b"\n"):
            part = connection.recv(1)
            self.assertTrue(part)
            raw.extend(part)
        return bytes(raw)


class HeldWireTests(TransportResources):
    def test_actual_partial_socket_reads_preserve_closed_commands_and_monotonic_replies(self):
        wire, peer = self.wire()
        row = dict(slot=20, originalKey="unit-original-20")
        errors = []; received = []
        def serve():
            try:
                for sequence, operation in [(1, "acquire-next"), (2, "require-current")]:
                    raw = self.line(peer); received.append(raw)
                    command = json.loads(raw)
                    self.assertEqual(command, self.literal(sequence, operation, row))
                    reply = encoded(self.reply(command))
                    peer.sendall(reply[:7]); peer.sendall(reply[7:])
            except BaseException as error:
                errors.append(error)
        thread = threading.Thread(target=serve); thread.start()
        try:
            for operation in ["acquire-next", "require-current"]:
                self.assertEqual(wire.exchange(operation, row)["status"], "ok")
        finally:
            thread.join(timeout=5)
        self.assertFalse(thread.is_alive()); self.assertEqual(errors, [])
        self.assertEqual(wire.sequence, 2)
        for record in wire.buffers:
            self.assertEqual(PinnedFile.read(Path(record["ref"]["path"])).raw, record["raw"])
        sent = [row["raw"] for row in wire.buffers if row["direction"] == "sent"]
        self.assertEqual(sent, received)

    def test_wrong_correlation_extra_fields_true_gates_and_noninteger_sequence_are_rejected(self):
        row = dict(slot=20, originalKey="unit-original-20")
        changes = [dict(sequence=True), dict(sequence=2), dict(nonce="foreign"),
                   dict(sourceHead="f" * 40), dict(slot=True), dict(originalKey="other"),
                   dict(extra="not-in-contract"), dict(sourceAuthenticated=True),
                   dict(status="unexpected")]
        for change in changes:
            with self.subTest(change=change):
                wire, peer = self.wire()
                value = self.reply(self.literal(1, "acquire-next", row)); value.update(change)
                peer.sendall(encoded(value))
                with self.assertRaises(Failure): wire.exchange("acquire-next", row)
                self.assertEqual(wire.last_raw, encoded(value))
                self.assertEqual(wire.buffers[-1]["direction"], "received")

    def test_missing_false_gate_and_error_reply_are_retained_then_rejected(self):
        row = dict(slot=20, originalKey="unit-original-20")
        for missing in [True, False]:
            wire, peer = self.wire()
            value = self.reply(self.literal(1, "acquire-next", row))
            if missing: del value["sharedFrameProved"]
            else: value.update(status="error", result={"primary": "actual peer failure"})
            peer.sendall(encoded(value))
            with self.assertRaises(Failure): wire.exchange("acquire-next", row)
            self.assertEqual(wire.last_raw, encoded(value))
            if not missing: self.assertEqual(wire.failure_reply, value)

    def test_invalid_utf8_and_duplicate_fields_keep_actual_received_bytes(self):
        for raw in [b"\xff\n", b'{"schemaVersion":1,"schemaVersion":1}\n']:
            wire, peer = self.wire(hello=False)
            peer.sendall(raw)
            with self.assertRaises((Failure, UnicodeDecodeError)): wire.hello()
            self.assertEqual(b"".join(row["raw"] for row in wire.buffers), raw)
            self.assertTrue(all(row["ref"] for row in wire.buffers))
            with self.assertRaisesRegex(Failure, "one-shot"): wire.hello()

    def test_hello_is_required_one_shot_and_has_closed_pid_shape(self):
        wire, peer = self.wire(hello=False)
        with self.assertRaisesRegex(Failure, "hello must precede"):
            wire.exchange("acquire-next", dict(slot=20, originalKey="unit-original-20"))
        self.assertEqual(wire.sequence, 0)
        peer.sendall(encoded(dict(self.literal(0, "hello"), status="ready",
                                  result=dict(nodePID=True), **ORIGIN_GATES)))
        with self.assertRaisesRegex(Failure, "node PID"): wire.hello()
        with self.assertRaisesRegex(Failure, "hello must precede"):
            wire.exchange("acquire-next", dict(slot=20, originalKey="unit-original-20"))

    def test_unframed_eof_and_unsolicited_second_frame_cannot_become_a_reply(self):
        hello = encoded(dict(self.literal(0, "hello"), status="ready", result=dict(nodePID=123), **ORIGIN_GATES))
        for raw, end in [(b'{"partial":', True), (hello + b"{}\n", False)]:
            wire, peer = self.wire(hello=False)
            peer.sendall(raw)
            if end: peer.shutdown(socket.SHUT_WR)
            with self.assertRaises(Failure): wire.hello()
            self.assertEqual(b"".join(row["raw"] for row in wire.buffers), raw)

    def test_actual_sixteen_mib_frame_bound_retains_the_overflow_before_refusal(self):
        wire, peer = self.wire(hello=False)
        raw = b"x" * 16777216 + b"\n"
        errors = []
        def send():
            try: peer.sendall(raw)
            except OSError as error: errors.append(error)
        thread = threading.Thread(target=send); thread.start()
        try:
            with self.assertRaisesRegex(Failure, "fixed frame bound"): wire.hello()
        finally:
            wire.connection.close(); peer.close(); thread.join(timeout=5)
        self.assertFalse(thread.is_alive())
        actual = b"".join(row["raw"] for row in wire.buffers)
        self.assertEqual(actual, raw)

    def test_publication_eexist_preserves_existing_evidence_and_unpublished_actual_buffer(self):
        wire, peer = self.wire(hello=False)
        name = "Web-held-wire-000001.bin"
        wire.journal.publish(name, b"keep previous raw evidence")
        raw = encoded(dict(self.literal(0, "hello"), status="ready", result=dict(nodePID=123), **ORIGIN_GATES))
        peer.sendall(raw)
        with self.assertRaises(FileExistsError): wire.hello()
        self.assertEqual((wire.journal.path / name).read_bytes(), b"keep previous raw evidence")
        self.assertEqual(wire.snapshot()[0]["unpublishedRawHex"], raw.hex())

    def test_command_publication_failure_sends_nothing_and_keeps_first_bytes(self):
        wire, peer = self.wire()
        name = f"Web-held-wire-{len(wire.buffers)+1:06d}.bin"
        wire.journal.publish(name, b"keep original command evidence")
        with self.assertRaises(FileExistsError):
            wire.exchange("acquire-next", dict(slot=20, originalKey="unit-original-20"))
        peer.settimeout(0.05)
        with self.assertRaises(socket.timeout): peer.recv(1)
        self.assertEqual((wire.journal.path / name).read_bytes(), b"keep original command evidence")
        self.assertEqual(wire.buffers[-1]["direction"], "sent")
        self.assertIsNone(wire.buffers[-1]["ref"])

    def test_one_inflight_request_rejects_a_second_without_replaying_or_advancing_sequence(self):
        wire, peer = self.wire(); row = dict(slot=20, originalKey="unit-original-20")
        errors = []; replies = []
        def first():
            try: replies.append(wire.exchange("acquire-next", row))
            except BaseException as error: errors.append(error)
        thread = threading.Thread(target=first); thread.start()
        try:
            command = json.loads(self.line(peer))
            with self.assertRaisesRegex(Failure, "one Web held request"):
                wire.exchange("acquire-next", row)
            self.assertEqual(wire.sequence, 1)
            peer.sendall(encoded(self.reply(command)))
        finally:
            thread.join(timeout=5)
        self.assertFalse(thread.is_alive()); self.assertEqual(errors, [])
        self.assertEqual(len(replies), 1)

    def test_whole_finish_requires_actual_peer_eof_and_keeps_trailing_data(self):
        for tail in [b"", b"unexpected tail"]:
            wire, peer = self.wire()
            if tail: peer.sendall(tail)
            peer.shutdown(socket.SHUT_WR)
            if tail:
                with self.assertRaisesRegex(Failure, "after whole-finish"): wire.require_eof()
                self.assertEqual(wire.buffers[-1]["raw"], tail)
            else: wire.require_eof()


class OwnedWebSocketTests(TransportResources):
    def owner(self):
        return _OwnedWebSocket(self.unit_scope(), self.deadline(), self.journal())

    def test_pre_revoked_socket_owner_allocates_no_directory_listener_or_plan(self):
        cancelled = threading.Event(); cancelled.set()
        journal = self.journal()
        owner = _OwnedWebSocket(self.unit_scope(), self.deadline(), journal, cancelled=cancelled)
        with self.assertRaisesRegex(Failure, "startup was revoked"): owner.open()
        owner.close()
        self.assertFalse(owner.directory.exists()); self.assertIsNone(owner.listener)
        self.assertEqual(list(journal.path.iterdir()), [])

    def test_real_private_directory_and_socket_modes_identity_and_cleanup(self):
        owner = self.owner()
        try:
            owner.open(); owner.require_current()
            self.assertEqual(stat.S_IMODE(owner.directory.stat().st_mode), 0o700)
            self.assertEqual(stat.S_IMODE(owner.path.stat().st_mode), 0o600)
            self.assertTrue(stat.S_ISSOCK(owner.path.stat().st_mode))
            with self.assertRaisesRegex(Failure, "one-shot"): owner.open()
        finally: owner.close()
        self.assertFalse(owner.directory.exists()); self.assertFalse(owner.path.exists())

    def test_path_replacement_is_not_unlinked_as_if_it_were_the_original_socket(self):
        owner = self.owner(); replacement = b"owned unit fault injection only"
        try:
            owner.open(); owner.path.unlink(); owner.path.write_bytes(replacement)
            with self.assertRaisesRegex(Failure, "socket path identity"): owner.close()
            self.assertEqual(owner.path.read_bytes(), replacement)
        finally:
            # Only this unit-created foreign file, after the preservation assertion.
            if owner.path.exists() and owner.path.is_file(): owner.path.unlink()
            owner.close()
        self.assertFalse(owner.directory.exists())

    def test_listener_publication_eexist_still_closes_the_actual_allocated_socket(self):
        owner = self.owner()
        owner.journal.publish("Web-held-socket-created.json", b"preserve original socket evidence")
        try:
            with self.assertRaises(FileExistsError): owner.open()
            self.assertIsNotNone(owner.listener)
        finally: owner.close()
        self.assertEqual((owner.journal.path / "Web-held-socket-created.json").read_bytes(),
                         b"preserve original socket evidence")
        self.assertEqual(owner.listener.fileno(), -1)
        self.assertFalse(owner.directory.exists())

    def test_permission_setup_failure_still_reclaims_its_actual_bound_socket_inode(self):
        owner = self.owner()
        try:
            with mock.patch("tool.parity.src.source.docs_web_held_transport.os.chmod",
                            side_effect=OSError("unit chmod setup failure")):
                with self.assertRaisesRegex(OSError, "chmod setup failure"): owner.open()
            self.assertIsNotNone(owner.socket_identity)
        finally: owner.close()
        self.assertEqual(owner.listener.fileno(), -1)
        self.assertFalse(owner.directory.exists())


class HeldTransportPrelaunchTests(TransportResources):
    def selection(self, *, logical=False):
        source = self.root / ("source-" + str(self._next_journal_id)); source.mkdir()
        host = source / "tool/parity/src/web/ego_docs_held_case_host.mjs"
        host.parent.mkdir(parents=True); host.write_bytes(b"unit source never imported or executed")
        pin = PinnedFile.read(host)
        journal = self.journal()
        ego_ref = journal.publish("unit-nonexecutable-CLI", b"never invoked")
        ego = PinnedFile.read(Path(ego_ref["path"]))
        frame_ref = None if logical else journal.publish("unit-declaration.json", encoded(dict(unitDataOnly=True, **ORIGIN_GATES)))
        frame = None if logical else PinnedFile.read(Path(frame_ref["path"]))
        deadline = self.deadline()
        c = dict(kind="Root-preselected-authored-case-held-Web-phase-v1", operator="Root",
            automaticRetry=False, forcedKill=False, centralCurrentAdmissionProved=False,
            sourceRoot=str(source), sourceHead="a" * 40, sourceTree="b" * 40,
            deadlineUnixMilliseconds=deadline.unix_ms, cleanupMilliseconds=60000,
            space=23, page="p1", nativeQualificationRef=ego_ref,
            caseRunOptions=dict(rootJournalOptions=dict(run=dict(runId="unit-selection-only",
                sourceHead="a" * 40, sourceTree="b" * 40)),
                **(dict(selectedLogicalSurface=True) if logical else dict(viewportFrameSpecRef=frame_ref))),
            requiredInputs=([pin.ref(),ego_ref]if logical else[pin.ref(),frame_ref,ego_ref]), auditOutputDirectory=str(self.root / "unit-not-created-audit"),
            cases=[dict(slot=slot, originalKey="unit-original-" + str(slot),
                        url="http://127.0.0.1:1/unit-" + str(slot)) for slot in range(20, 90)], **ORIGIN_GATES)
        return dict(scope=self.unit_scope(), deadline=deadline, journal=journal, ego_cli=ego,
                    configuration=c, inputs=([pin,ego]if logical else[pin,frame,ego])), host

    def current_selection(self):
        args, host = self.selection(); source = Path(args["configuration"]["sourceRoot"])
        git = ["/usr/bin/git", "-c", "core.hooksPath=/dev/null", "-c", "commit.gpgsign=false",
               "-c", "user.name=Owned transport unit", "-c", "user.email=transport-unit@example.invalid"]
        for argv in [["init", "--quiet"], ["add", "--force", "."],
                     ["commit", "--quiet", "-m", "Owned transport source fixture"]]:
            subprocess.run(git + argv, cwd=source, check=True,
                           stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        head, tree = git_epoch(source)
        args["configuration"].update(sourceHead=head, sourceTree=tree)
        args["configuration"]["caseRunOptions"]["rootJournalOptions"]["run"].update(sourceHead=head, sourceTree=tree)
        return args, host

    def hello_cli(self, args):
        """Real Python protocol peer only; no JavaScript, renderer or Ego service."""
        cli = self.root / "synthetic-python-hello-peer"
        cli.write_text("#!" + sys.executable + "\n" +
            "import json,os,socket,sys\n"
            "program=sys.argv[-1]; prefix='runKnownWebDocsHeldCaseHost(task,page,'\n"
            "ref=json.JSONDecoder().raw_decode(program.split(prefix,1)[1])[0]\n"
            "c=json.load(open(ref['path'])); control=c['control']\n"
            "s=socket.socket(socket.AF_UNIX);s.connect(control['socketPath'])\n"
            "value=dict(schemaVersion=1,namespace=control['namespace'],runId=c['caseRunOptions']['rootJournalOptions']['run']['runId'],nonce=control['nonce'],sourceHead=c['sourceHead'],sourceTree=c['sourceTree'],sequence=0,operation='hello',slot=None,originalKey=None,status='ready',result=dict(nodePID=os.getpid()))\n"
            "value.update(" + repr(ORIGIN_GATES) + ")\n"
            "s.sendall((json.dumps(value)+'\\n').encode())\n"
            "while s.recv(4096): pass\n"
            "s.close()\n")
        cli.chmod(0o700); args["ego_cli"] = PinnedFile.read(cli)
        return cli

    def test_constructor_has_no_launch_or_output_and_configuration_cannot_nominate_a_program(self):
        args, _ = self.selection()
        owner = _WebHeldTransport(**args)
        self.assertFalse(owner._socket.directory.exists())
        self.assertIsNone(owner._child); self.assertIsNone(owner._connection)
        self.assertEqual(owner.audit()["commandCount"], 0)
        for key in ["module", "callback", "expectedPeerPID"]:
            selected = {**args, "configuration": {**args["configuration"], key: "nominated"}}
            with self.assertRaisesRegex(Failure, "selection fields"): _WebHeldTransport(**selected)

    def test_explicit_logical_transport_selects_same_fixed_host_without_frame_pin_or_resources(self):
        args,_=self.selection(logical=True);before=set(args["journal"].path.iterdir())
        owner=_WebHeldTransport(**args)
        self.assertTrue(owner._c["caseRunOptions"]["selectedLogicalSurface"])
        self.assertNotIn("viewportFrameSpecRef",owner._c["caseRunOptions"])
        self.assertFalse(owner._socket.directory.exists());self.assertIsNone(owner._child)
        self.assertEqual(set(args["journal"].path.iterdir()),before)
        script=owner._program(args["ego_cli"].ref())
        self.assertIn('const {runKnownWebDocsHeldCaseHost}=await import(',script)
        self.assertNotIn('eval(',script)
        self.assertEqual(owner.audit()["commandCount"],0)

    def test_logical_transport_refuses_ambiguous_or_untyped_selection_before_any_allocation(self):
        changes=[lambda c:c["caseRunOptions"].update(selectedLogicalSurface="true"),
            lambda c:c["caseRunOptions"].update(selectedLogicalSurface=1),
            lambda c:c["caseRunOptions"].update(viewportFrameSpecRef=None),
            lambda c:c["caseRunOptions"].update(viewportFrameSpecRef={}),
            lambda c:c["caseRunOptions"].update(selectedRootRaster=True),
            lambda c:c["caseRunOptions"].update(selectedRootRaster="false"),
            lambda c:c.update(callback="not-fixed-code")]
        for change in changes:
            with self.subTest(change=changes.index(change)):
                args,_=self.selection(logical=True);change(args["configuration"])
                before=set(args["journal"].path.iterdir())
                with self.assertRaises(Failure):_WebHeldTransport(**args)
                self.assertEqual(set(args["journal"].path.iterdir()),before)

    def test_logical_flag_and_historical_case_cannot_create_held_capability_or_whole_finish(self):
        args,_=self.selection(logical=True);owner=_WebHeldTransport(**args)
        forged=_HeldWebCase(owner,dict(slot=20,originalKey="unit-original-20"))
        with self.assertRaisesRegex(Failure,"identity is not current"):forged.require_current()
        with self.assertRaisesRegex(Failure,"identity is not current"):forged.capture_and_store()
        with self.assertRaisesRegex(Failure,"fully checked"):owner.finish_case(forged)
        with self.assertRaisesRegex(Failure,"whole70"):owner.finish()
        self.assertIsNone(owner._child);self.assertFalse(owner._socket.directory.exists())
        self.assertEqual(owner.audit()["commandCount"],0)

    def test_literal_fixed_program_contains_only_the_actual_host_and_literal_task_page_ref(self):
        args, _ = self.selection()
        args["configuration"]["page"] = 'p1");throw Error("nominated")//'
        owner = _WebHeldTransport(**args)
        ref = args["ego_cli"].ref()
        script = owner._program(ref)
        self.assertIn('const page=task.page(' + encoded(args["configuration"]["page"]).decode().strip() + ');', script)
        self.assertIn('const {runKnownWebDocsHeldCaseHost}=await import(', script)
        self.assertIn('/tool/parity/src/web/ego_docs_held_case_host.mjs', script)
        self.assertTrue(script.endswith(encoded(ref).decode().strip() + '));'))
        self.assertNotIn("eval(", script)

    def test_wrong_roster_reused_control_true_gate_and_extended_cleanup_refuse_before_resources(self):
        for change in [lambda c:c["cases"].pop(), lambda c:c["cases"].reverse(),
                       lambda c:c["cases"][0].update(slot=True),
                       lambda c:c.update(sourceAuthenticated=True),
                       lambda c:c.pop("sourceAuthenticated"),
                       lambda c:c["caseRunOptions"]["rootJournalOptions"]["run"].update(sourceHead="f" * 40),
                       lambda c:c["caseRunOptions"].pop("viewportFrameSpecRef"),
                       lambda c:c["caseRunOptions"].update(selectedRootRaster="true"),
                       lambda c:c.update(cleanupMilliseconds=60001),
                       lambda c:c.update(control=dict(socketPath="/tmp/old.sock", nonce="old",
                           namespace="docs-held-viewport-frame-control-v1", maximumFrameBytes=16777216))]:
            args, _ = self.selection(); change(args["configuration"])
            before = set(args["journal"].path.iterdir())
            with self.assertRaises(Failure): _WebHeldTransport(**args)
            self.assertEqual(set(args["journal"].path.iterdir()), before)

    def test_source_pin_change_is_refused_before_any_process_or_socket(self):
        args, host = self.selection(); owner = _WebHeldTransport(**args)
        host.write_bytes(b"changed after original actual pin")
        with self.assertRaises(Failure): owner._current(child_required=False)
        self.assertIsNone(owner._child); self.assertFalse(owner._socket.directory.exists())

    def test_forged_case_and_partial_finish_cannot_create_a_live_owner_or_success(self):
        args, _ = self.selection(); owner = _WebHeldTransport(**args)
        forged = _HeldWebCase(owner, dict(slot=20, originalKey="unit-original-20"))
        with self.assertRaisesRegex(Failure, "identity is not current"): forged.require_current()
        with self.assertRaisesRegex(Failure, "identity is not current"): forged.capture_and_store()
        with self.assertRaisesRegex(Failure, "fully checked"): owner.finish_case(forged)
        with self.assertRaisesRegex(Failure, "whole70"): owner.finish()
        with self.assertRaisesRegex(Failure, "closed before whole70"): owner.close()
        audit = owner.audit()
        self.assertFalse(audit["whole70ActualCLIEnded"])
        self.assertEqual(audit["completedLocalWebCases"], 0)
        self.assertTrue(all(audit[key] is False for key in ORIGIN_GATES))

    def test_original_context_error_survives_cleanup_publication_eexist(self):
        args, _ = self.selection(); owner = _WebHeldTransport(**args)
        args["journal"].publish("Web-held-transport-EOF.json", b"preserve first evidence")
        primary = RuntimeError("original caller failure")
        self.assertFalse(owner.__exit__(RuntimeError, primary, None))
        self.assertIs(owner._first_cause, primary)
        self.assertTrue(owner.audit()["cleanupErrors"])
        self.assertEqual((args["journal"].path / "Web-held-transport-EOF.json").read_bytes(), b"preserve first evidence")

    def test_handled_earlier_failure_cannot_turn_context_exit_into_partial_success(self):
        args, _ = self.selection(); owner = _WebHeldTransport(**args)
        primary = RuntimeError("earlier actual operation failure")
        owner.close(primary)
        with self.assertRaises(RuntimeError) as actual:
            owner.__exit__(None, None, None)
        self.assertIs(actual.exception, primary)
        self.assertFalse(owner.audit()["whole70ActualCLIEnded"])

    def test_early_revoke_sends_actual_socket_eof_without_journal_or_new_cleanup_window(self):
        args, _ = self.selection(); owner = _WebHeldTransport(**args)
        left, peer = socket.socketpair(); self.sockets.extend([left, peer])
        # Raw cancellation fixture only: no hello, CLI, acquired case or live admission.
        owner._connection = left
        primary = RuntimeError("original Native-side failure before its driver drains")
        before = set(args["journal"].path.iterdir())
        with mock.patch.object(args["journal"], "publish", side_effect=AssertionError("revoke must not publish")), \
                mock.patch.object(owner, "_current", side_effect=AssertionError("revoke must not scan inputs")):
            owner.revoke(primary)
            first_end = args["deadline"].first_close_end
            self.assertIsNotNone(first_end)
            peer.settimeout(1)
            self.assertEqual(peer.recv(1), b"")
            owner.revoke(RuntimeError("secondary error"))
            self.assertEqual(args["deadline"].first_close_end, first_end)
        self.assertEqual(set(args["journal"].path.iterdir()), before)
        self.assertIs(owner._first_cause, primary)
        self.assertIsNone(owner._active)
        self.assertEqual(left.fileno(), -1)
        owner.close(primary)
        self.assertEqual(args["deadline"].first_close_end, first_end)
        self.assertFalse(owner.audit()["whole70ActualCLIEnded"])

    def test_revoke_after_actual_child_wait_cannot_be_overwritten_by_finish(self):
        args, _ = self.current_selection(); owner = _WebHeldTransport(**args)
        wire, peer = self.wire(); peer.shutdown(socket.SHUT_WR)
        child = subprocess.Popen([sys.executable, "-B", "-c", "pass"],
                                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.children.append(child); self.assertEqual(child.wait(timeout=5), 0)
        # Synthetic completion frontier only, not seventy rendered cases or Ego
        # execution. Framing/child wait/currentness are real; earlier RPCs are
        # outside this single final-state race regression.
        owner._wire, owner._connection, owner._child = wire, wire.connection, child
        owner._state, owner._completed, wire.sequence = "ready", 70, 350
        entered = threading.Event(); resume = threading.Event(); errors = []; results = []
        actual_wait = child.wait
        def waited(timeout):
            result = actual_wait(timeout=timeout)
            entered.set()
            if not resume.wait(timeout=5): raise AssertionError("unit finish barrier not released")
            return result
        def whole_finish(operation, row):
            self.assertEqual((operation, row), ("whole-finish", None))
            wire.sequence += 1
            return {"syntheticCompletionFrontierOnly": True}
        def finish():
            try: results.append(owner.finish())
            except BaseException as error: errors.append(error)
        primary = RuntimeError("actual concurrent Root revocation")
        with mock.patch.object(owner, "_request", side_effect=whole_finish), \
                mock.patch.object(child, "wait", side_effect=waited):
            thread = threading.Thread(target=finish); thread.start()
            try:
                self.assertTrue(entered.wait(timeout=5))
                owner.revoke(primary)
            finally:
                resume.set(); thread.join(timeout=5)
        self.assertFalse(thread.is_alive())
        self.assertEqual(results, []); self.assertEqual(len(errors), 1)
        self.assertIsInstance(errors[0], Failure)
        self.assertIs(owner._first_cause, primary)
        self.assertFalse(owner._finished); self.assertEqual(owner._state, "closed")
        self.assertFalse(owner.audit()["whole70ActualCLIEnded"])

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_revoke_after_actual_hello_currentness_cannot_be_overwritten_by_start(self):
        args, _ = self.current_selection()
        # A real Python socket peer interprets only the fixed config literal.
        # It executes no JavaScript, renderer or Ego service; kernel PID/scope,
        # UDS ownership, hello framing and the production start path are real.
        self.hello_cli(args)
        owner = _WebHeldTransport(**args)
        current = owner._current
        entered = threading.Event(); resume = threading.Event(); errors = []; results = []
        def checked(*args, **kwargs):
            current(*args, **kwargs)
            if owner._peer is not None:
                entered.set()
                if not resume.wait(timeout=5): raise AssertionError("unit start barrier not released")
        def start():
            try: results.append(owner.start())
            except BaseException as error: errors.append(error)
        primary = RuntimeError("Root revoked after actual hello")
        with mock.patch.object(owner, "_current", side_effect=checked):
            thread = threading.Thread(target=start); thread.start()
            try:
                self.assertTrue(entered.wait(timeout=5))
                owner.revoke(primary)
            finally:
                resume.set(); thread.join(timeout=5)
                if owner._child is not None: self.children.append(owner._child)
                owner.close(primary)
        self.assertFalse(thread.is_alive())
        self.assertEqual(results, []); self.assertEqual(len(errors), 1)
        self.assertIsInstance(errors[0], Failure)
        self.assertIs(owner._first_cause, primary)
        self.assertEqual(owner._state, "closed")
        self.assertTrue(owner.audit()["socketDirectoryAbsent"])
        self.assertFalse(owner._finished)

    def startup_cancellation(self, boundary, also_close):
        args, _ = self.current_selection()
        if boundary in {"popen", "accept"}: self.hello_cli(args)
        owner = _WebHeldTransport(**args)
        entered = threading.Event(); resume = threading.Event(); close_entered = threading.Event()
        errors = []; results = []; close_errors = []; launches = []
        current = owner._current; socket_open = owner._socket.open; popen = subprocess.Popen
        socket_accept = socket.socket.accept
        def barrier():
            entered.set()
            if not resume.wait(timeout=5): raise AssertionError("unit acquisition barrier not released")
        def checked(*a, **kw):
            result = current(*a, **kw)
            if boundary == "current": barrier()
            return result
        def opened():
            result = socket_open()
            if boundary == "socket": barrier()
            return result
        def launched(argv, *a, **kw):
            if argv[0] != str(args["ego_cli"].path): return popen(argv, *a, **kw)
            launches.append(argv)
            if boundary not in {"popen", "accept"}: raise AssertionError("revoked startup must not launch CLI")
            child = popen(argv, *a, **kw); self.children.append(child)
            if boundary == "popen": barrier()  # OS child exists before its retained registration.
            return child
        def accepted(listener, *a, **kw):
            result = socket_accept(listener, *a, **kw)
            if boundary == "accept" and listener is owner._socket.listener: barrier()
            return result
        def start():
            try: results.append(owner.start())
            except BaseException as error: errors.append(error)
        primary = RuntimeError("Root cancelled in-flight " + boundary)
        def close():
            close_entered.set()
            try: owner.close(primary)
            except BaseException as error: close_errors.append(error)
        with mock.patch.object(owner, "_current", side_effect=checked), \
                mock.patch.object(owner._socket, "open", side_effect=opened), \
                mock.patch("tool.parity.src.source.docs_web_held_transport.subprocess.Popen", side_effect=launched), \
                mock.patch.object(socket.socket, "accept", new=accepted):
            thread = threading.Thread(target=start); closer = None; thread.start()
            try:
                self.assertTrue(entered.wait(timeout=5))
                owner.revoke(primary); close_end = args["deadline"].first_close_end
                if also_close:
                    closer = threading.Thread(target=close); closer.start()
                    self.assertTrue(close_entered.wait(timeout=5))
                    close_started = time.monotonic() + 5
                    while owner._state not in {"closing", "closed"} and time.monotonic() < close_started:
                        time.sleep(0.005)
                    self.assertIn(owner._state, {"closing", "closed"})
            finally:
                resume.set(); thread.join(timeout=5)
                if closer is not None: closer.join(timeout=5)
                owner.close(primary)
        self.assertFalse(thread.is_alive())
        if closer is not None: self.assertFalse(closer.is_alive())
        self.assertEqual(results, []); self.assertEqual(len(errors), 1); self.assertEqual(close_errors, [])
        self.assertEqual(len(launches), 1 if boundary in {"popen", "accept"} else 0)
        self.assertEqual(args["deadline"].first_close_end, close_end)
        self.assertIs(owner._first_cause, primary)
        self.assertFalse(owner._finished); self.assertEqual(owner._state, "closed")
        self.assertFalse(owner._socket.directory.exists())
        if owner._socket.listener is not None: self.assertEqual(owner._socket.listener.fileno(), -1)
        if owner._child is not None:
            self.assertEqual(owner._child.pid, self.children[-1].pid)
            self.assertIsNotNone(owner._child.poll())
        self.assertTrue(owner.audit()["actualConnectionClosed"])
        if boundary == "current":
            self.assertFalse((args["journal"].path / "Web-held-socket-plan.json").exists())
        self.assertEqual((args["journal"].path / "Web-held-CLI-started.json").exists(), boundary == "accept")

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin transport startup tests")
    def test_cancel_during_initial_currentness_prevents_all_resource_acquisition(self):
        for also_close in [False, True]:
            with self.subTest(also_close=also_close): self.startup_cancellation("current", also_close)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin transport startup tests")
    def test_cancel_after_actual_socket_creation_prevents_cli_and_reclaims_socket(self):
        for also_close in [False, True]:
            with self.subTest(also_close=also_close): self.startup_cancellation("socket", also_close)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin transport startup tests")
    def test_cancel_during_actual_popen_retains_and_reaps_the_inflight_child(self):
        for also_close in [False, True]:
            with self.subTest(also_close=also_close): self.startup_cancellation("popen", also_close)

    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin transport startup tests")
    def test_cancel_during_actual_accept_closes_the_late_registered_connection(self):
        for also_close in [False, True]:
            with self.subTest(also_close=also_close): self.startup_cancellation("accept", also_close)


class DarwinHeldPeerTests(TransportResources):
    @unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
    def test_kernel_peer_may_be_outside_retained_cli_ancestry_and_scope(self):
        scope = self.unit_scope(); listener = _OwnedWebSocket(scope, self.deadline(), self.journal())
        listener.open(); connection = None
        try:
            cli = subprocess.Popen([sys.executable, "-B", "-c", "import time;time.sleep(30)"],
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            self.children.append(cli)
            code = "import socket,sys,time;s=socket.socket(socket.AF_UNIX);s.connect(sys.argv[1]);time.sleep(30)"
            peer = subprocess.Popen([sys.executable, "-B", "-c", code, str(listener.path)],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            self.children.append(peer)
            listener.listener.settimeout(5); connection, _ = listener.listener.accept()
            result = _peer_observation(connection, scope, cli)
            self.assertEqual(result["peerPID"], peer.pid)
            self.assertNotEqual(result["peerPID"], result["retainedCLIPID"])
            self.assertNotEqual(result["peerPGID"], scope.pgid)
            self.assertFalse(result["peerAncestryToCLIRequired"])
            self.assertFalse(result["sourceAuthenticated"]); self.assertFalse(result["pairEligible"])
        finally:
            if connection is not None: connection.close()
            listener.close()
        self.assertFalse(listener.directory.exists())


if __name__ == "__main__":
    unittest.main()
