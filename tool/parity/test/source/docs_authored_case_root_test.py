"""Real owned loopback HTTP/FS/child joins; no SDK or live case authority.

HTTP units construct the actual private owner directly. Coordinator units use a
small owned Git source fixture and real Python children; only canonical scope
capture and the explicitly unexecuted SDK/Ego boundaries are substituted.
"""
import http.client
import json
import os
from pathlib import Path
import socket
import subprocess
import sys
import threading
import time
import unittest
from unittest import mock
from urllib.parse import quote, unquote_to_bytes

from tool.parity.src.source.docs_authored_case_http import _OwnedDocsHTTP
from tool.parity.src.source.docs_authored_case_root import _Root, _viewport_fragment
from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Failure, PinnedFile, Scope, ORIGIN_GATES, encoded, git_epoch, process_identity,
)
from tool.parity.test.source.native_docs_live_source_parent_test import OwnedResources


class HTTPResources(OwnedResources):
    def setUp(self):
        super().setUp()
        self.http_owners = []

    def tearDown(self):
        try:
            for owner in self.http_owners:
                audit = owner.audit()
                if (not audit["actualHTTPListenerClosed"] or not audit["actualHTTPThreadJoined"] or
                        audit["remainingOwnedHTTPConnections"]):
                    owner.close()
        finally:
            super().tearDown()

    def unit_scope(self):
        # Actual local process values, without claiming canonical JOB_DIR capture.
        return Scope(os.getpid(), os.getpgid(0), os.getsid(0), os.getpid(),
                     process_identity(os.getpid())[1], str(self.root))

    def http_owner(self, journal=None, inputs=None, cleanup=None):
        owner = _OwnedDocsHTTP(scope=self.unit_scope(),
            deadline=Deadline(int(time.time() * 1000) + 120000, 60000),
            journal=self.journal() if journal is None else journal,
            inputs=[] if inputs is None else inputs,
            cleanup_errors=[] if cleanup is None else cleanup)
        self.http_owners.append(owner)
        return owner


class OwnedHTTPTests(HTTPResources):
    def _http_owner(self):
        ref = self.journal().publish("normal.html", b"<html><body>ordinary unit bytes</body></html>")
        return self.http_owner(), [dict(route="/normal.html", ref=ref,
            contentType="text/html; charset=utf-8")]

    def _duplicate_http_owner(self):
        owner, resources = self._http_owner()
        original = resources[0]
        duplicate = self.journal().publish("duplicate.html", Path(original["ref"]["path"]).read_bytes())
        resources.append(dict(route="/duplicate.html", ref=duplicate, contentType=original["contentType"]))
        return owner, resources

    def _get(self, owner, route):
        connection = http.client.HTTPConnection(*owner._server.server_address, timeout=5)
        try:
            connection.request("GET", route)
            response = connection.getresponse()
            return response.status, response.read()
        finally:
            connection.close()

    def test_owner_keeps_actual_caller_resources_and_closed_audit_shape(self):
        journal = self.journal(); inputs = []; cleanup = []
        owner = self.http_owner(journal=journal, inputs=inputs, cleanup=cleanup)
        ref = self.journal().publish("normal.html", b"ordinary caller-owned input")
        self.assertIs(owner._journal, journal)
        self.assertIs(owner._inputs, inputs)
        self.assertIs(owner._cleanup, cleanup)
        self.assertIsNone(owner._deadline.first_close_end)
        owner.start([dict(route="/normal.html", ref=ref, contentType="text/html")], ["/favicon.ico"])
        self.assertEqual([pin.ref() for pin in inputs], [ref])
        plan = json.loads((journal.path / "HTTP-resource-plan.json").read_bytes())
        listener = json.loads((journal.path / "HTTP-listener.json").read_bytes())
        self.assertEqual(plan, dict(address=["127.0.0.1", 0], ownerPID=os.getpid(),
                                   soleReclaimOwner="Root", allocated=False))
        self.assertEqual(listener, dict(address=list(owner._server.server_address),
                                       ownerPID=os.getpid(), soleReclaimOwner="Root"))
        self.assertEqual(self._get(owner, "/normal.html"), (200, b"ordinary caller-owned input"))
        owner.close(); owner.require_complete()
        audit = owner.audit()
        self.assertEqual(set(audit), {"HTTP", "HTTPFailures", "actualHTTPAddress",
            "actualHTTPListenerClosed", "actualHTTPThreadStarted", "actualHTTPServerLoopEntered",
            "actualHTTPThreadJoined", "remainingOwnedHTTPConnections", "cleanupErrors"})
        self.assertIs(audit["HTTP"], owner._http)
        self.assertIs(audit["cleanupErrors"], cleanup)
        self.assertTrue(all(audit[key] for key in ["actualHTTPListenerClosed", "actualHTTPThreadStarted",
            "actualHTTPServerLoopEntered", "actualHTTPThreadJoined"]))
        self.assertEqual(audit["remainingOwnedHTTPConnections"], 0)
        self.assertEqual(audit["HTTPFailures"], [])

    def test_actual_scope_change_refuses_before_listener_or_input_acquisition(self):
        owner, resources = self._http_owner()
        # A different actual process identity cannot own a listener in this process.
        owner._scope = Scope(0, os.getpgid(0), os.getsid(0), os.getpid(),
                             process_identity(os.getpid())[1], str(self.root))
        with self.assertRaisesRegex(Failure, "Root canonical scope changed"):
            owner.start(resources, ["/favicon.ico"])
        self.assertIsNone(owner._server)
        self.assertEqual(owner._inputs, [])
        self.assertFalse((owner._journal.path / "HTTP-resource-plan.json").exists())

    def test_HEAD_and_favicon_retain_exact_empty_bodies_and_original_content_lengths(self):
        owner, resources = self._http_owner(); owner.start(resources, ["/favicon.ico"])
        for method, route, status, length in [
                ("HEAD", "/normal.html", 200, resources[0]["ref"]["bytes"]),
                ("GET", "/favicon.ico", 204, 0)]:
            connection = http.client.HTTPConnection(*owner._server.server_address, timeout=5)
            try:
                connection.request(method, route)
                response = connection.getresponse()
                self.assertEqual(response.status, status)
                self.assertEqual(response.getheader("Content-Length"), str(length))
                self.assertEqual(response.read(), b"")
            finally:
                connection.close()
        owner.close(); owner.require_complete()
        self.assertEqual([row["method"] for row in owner._http], ["HEAD", "GET"])
        self.assertEqual([row["route"] for row in owner._http], ["/normal.html", "/favicon.ico"])
        self.assertEqual(owner._http[0]["originalResourceRef"], resources[0]["ref"])
        self.assertIsNone(owner._http[1]["originalResourceRef"])
        self.assertEqual(owner._http[0]["retainedBodyRef"], owner._http[1]["retainedBodyRef"])
        self.assertEqual(PinnedFile.read(Path(owner._http[0]["retainedBodyRef"]["path"])).raw, b"")

    def test_same_bytes_replacement_cannot_reconstruct_the_actual_resource_pin(self):
        owner, resources = self._http_owner(); owner.start(resources, ["/favicon.ico"])
        path = Path(resources[0]["ref"]["path"])
        original = path.read_bytes()
        replacement = path.with_name("replacement.html")
        replacement.write_bytes(original)
        replacement.replace(path)
        with self.assertRaises((http.client.RemoteDisconnected, ConnectionResetError)):
            self._get(owner, "/normal.html")
        owner.close()
        self.assertEqual(path.read_bytes(), original)
        self.assertFalse(owner._http[0]["responseFinished"])
        with self.assertRaisesRegex(Failure, "Whole normal HTTP"):
            owner.require_complete()

    def test_equal_payloads_keep_distinct_actual_path_pins(self):
        owner, resources = self._duplicate_http_owner()
        fingerprints = {item["ref"]["path"]:
            PinnedFile.read(Path(item["ref"]["path"])).fingerprint
            for item in resources}
        owner.start(resources, ["/favicon.ico"])
        first, second = owner._inputs
        self.assertIsNot(first, second)
        self.assertNotEqual(first.path, second.path)
        self.assertIs(first.raw, second.raw)
        for selected in owner._inputs:
            self.assertEqual(selected.fingerprint, fingerprints[str(selected.path)])
            selected.require_current()

    def test_concurrent_duplicate_GETs_keep_exchange_rows_and_reuse_exact_body_ref(self):
        owner, resources = self._duplicate_http_owner(); owner.start(resources, ["/favicon.ico"])
        ready = threading.Barrier(3)
        results = []; errors = []
        def get(route):
            try:
                ready.wait(timeout=5)
                results.append(self._get(owner, route))
            except Exception as error:
                errors.append(error)
        threads = [threading.Thread(target=get, args=(route,))
            for route in ["/normal.html", "/duplicate.html"]]
        for thread in threads: thread.start()
        ready.wait(timeout=5)
        for thread in threads:
            thread.join(timeout=5)
            self.assertFalse(thread.is_alive())
        owner.close()
        self.assertEqual(errors, [])
        self.assertEqual(results, [(200, b"<html><body>ordinary unit bytes</body></html>")] * 2)
        self.assertEqual([row["sequence"] for row in owner._http], [0, 1])
        self.assertEqual({row["originalResourceRef"]["path"] for row in owner._http},
            {item["ref"]["path"] for item in resources})
        first, second = owner._http
        self.assertEqual(first["retainedBodyRef"], second["retainedBodyRef"])
        stored = PinnedFile.read(Path(first["retainedBodyRef"]["path"]))
        self.assertEqual(stored.ref(), first["retainedBodyRef"])
        self.assertEqual(stored.raw, results[0][1])
        self.assertEqual(len(list(owner._journal.path.glob("HTTP-*.body"))), 1)
        for row in owner._http:
            prefix = owner._journal.path / f"HTTP-{row['sequence']:05d}"
            self.assertEqual(json.loads(Path(str(prefix) + "-before.json").read_bytes()),
                dict(row, responseFinished=False))
            self.assertEqual(json.loads(Path(str(prefix) + "-finished.json").read_bytes()), row)
        owner.require_complete()

    def test_shared_payload_keeps_each_input_path_currentness_guard(self):
        owner, resources = self._duplicate_http_owner(); owner.start(resources, ["/favicon.ico"])
        self._get(owner, "/normal.html")
        duplicate = Path(resources[1]["ref"]["path"])
        changed = b"x" * duplicate.stat().st_size
        duplicate.write_bytes(changed)
        with self.assertRaises((http.client.RemoteDisconnected, ConnectionResetError)):
            self._get(owner, "/duplicate.html")
        owner.close()
        self.assertEqual(duplicate.read_bytes(), changed)
        self.assertFalse(owner._http[-1]["responseFinished"])
        self.assertTrue(owner._http_errors)
        with self.assertRaises(Failure): owner.require_complete()

    def test_cached_durable_body_tamper_fails_closed_without_republishing(self):
        owner, resources = self._duplicate_http_owner(); owner.start(resources, ["/favicon.ico"])
        self._get(owner, "/normal.html")
        stored = Path(owner._http[0]["retainedBodyRef"]["path"])
        changed = b"x" * stored.stat().st_size
        stored.write_bytes(changed)
        with self.assertRaises((http.client.RemoteDisconnected, ConnectionResetError)):
            self._get(owner, "/duplicate.html")
        owner.close()
        self.assertEqual(stored.read_bytes(), changed)
        self.assertEqual(len(list(owner._journal.path.glob("HTTP-*.body"))), 1)
        self.assertFalse(owner._http[-1]["responseFinished"])
        self.assertTrue(owner._http_errors)
        with self.assertRaises(Failure): owner.require_complete()

    def test_healthy_HTTP_does_not_start_cleanup_clock_and_retains_exact_bytes(self):
        owner, resources = self._http_owner(); owner.start(resources, ["/favicon.ico"])
        self.assertIsNone(owner._deadline.first_close_end)
        connection = http.client.HTTPConnection(*owner._server.server_address, timeout=5)
        connection.request("GET", "/normal.html")
        response = connection.getresponse()
        self.assertEqual(response.status, 200)
        self.assertEqual(response.read(), b"<html><body>ordinary unit bytes</body></html>")
        connection.close()
        self.assertIsNone(owner._deadline.first_close_end)
        owner.close()
        self.assertIsNotNone(owner._deadline.first_close_end)
        self.assertTrue(all(row["responseFinished"] for row in owner._http))
        self.assertFalse(owner._thread.is_alive())
        self.assertEqual(owner._connections, set())
        self.assertEqual(owner._http_errors, [])

    def test_close_unblocks_only_owned_idle_connection_and_joins_worker(self):
        owner, resources = self._http_owner(); owner.start(resources, ["/favicon.ico"])
        connection = socket.create_connection(owner._server.server_address, timeout=5)
        try:
            # A real partial request keeps the known owned request worker idle.
            connection.sendall(b"GET /normal.html HTTP/1.1\r\n")
            deadline = time.monotonic() + 5
            while not owner._connections and time.monotonic() < deadline:
                time.sleep(0.005)
            self.assertEqual(len(owner._connections), 1)
            self.assertIsNone(owner._deadline.first_close_end)
            owner.close()
            self.assertFalse(owner._thread.is_alive())
            self.assertEqual(owner._connections, set())
        finally:
            connection.close()

    def test_real_listener_publication_EEXIST_closes_bound_listener_without_shutdown(self):
        owner, resources = self._http_owner()
        owner._journal.publish("HTTP-listener.json", b"preserve existing listener record")
        with self.assertRaises(FileExistsError): owner.start(resources, ["/favicon.ico"])
        self.assertIsNotNone(owner._server)
        self.assertFalse(owner._thread_started)
        self.assertGreaterEqual(owner._server.socket.fileno(), 0)
        # Bounded guard against the old deadlock; real listener/FS are used.
        with mock.patch.object(owner._server, "shutdown", side_effect=AssertionError("unstarted shutdown forbidden")):
            owner.close()
        self.assertEqual(owner._server.socket.fileno(), -1)
        self.assertEqual((owner._journal.path / "HTTP-listener.json").read_bytes(), b"preserve existing listener record")

    def test_real_listener_closes_when_normal_thread_start_raises(self):
        owner, resources = self._http_owner()
        with mock.patch.object(threading.Thread, "start", side_effect=RuntimeError("unit thread-start failure")):
            with self.assertRaises(RuntimeError): owner.start(resources, ["/favicon.ico"])
        self.assertFalse(owner._thread_started)
        with mock.patch.object(owner._server, "shutdown", side_effect=AssertionError("unstarted shutdown forbidden")):
            owner.close()
        self.assertEqual(owner._server.socket.fileno(), -1)
        self.assertFalse(owner._thread.is_alive())

    def test_actual_accept_deadline_setup_failure_closes_and_audits_owned_socket(self):
        owner, resources = self._http_owner(); owner.start(resources, ["/favicon.ico"])
        # Force the production deadline's normal acceptance boundary only after
        # the actual owned server loop has entered; no SDK/case admission here.
        with mock.patch.object(owner._deadline, "remaining", side_effect=Failure("unit exhausted accept deadline")):
            connection = socket.create_connection(owner._server.server_address, timeout=5)
            try:
                self.assertEqual(connection.recv(1), b"")
            finally:
                connection.close()
        owner._thread.join(timeout=5)
        self.assertFalse(owner._thread.is_alive())
        self.assertEqual(owner._connections, set())
        self.assertTrue(owner._http_errors)
        self.assertTrue((owner._journal.path / "HTTP-accept-setup-failure.json").is_file())
        with self.assertRaises(Failure): owner.require_complete()
        owner.close()
        self.assertEqual(owner._server.socket.fileno(), -1)

    def test_POST_and_unknown_verb_are_retained_failed_HTTP_exchanges(self):
        owner, resources = self._http_owner(); owner.start(resources, ["/favicon.ico"])
        for method in ["POST", "UNRECOGNIZED"]:
            with self.subTest(method=method):
                connection = http.client.HTTPConnection(*owner._server.server_address, timeout=5)
                connection.request(method, "/normal.html")
                response = connection.getresponse()
                self.assertEqual(response.status, 501)
                self.assertIn(b"Root-owned-HTTP-protocol-error", response.read())
                connection.close()
                with self.assertRaises(Failure): owner.require_complete()
        owner.close()
        self.assertEqual([row["method"] for row in owner._http], ["POST", "UNRECOGNIZED"])
        self.assertTrue(all(row["protocolError"] and row["responseFinished"] for row in owner._http))
        self.assertTrue(all((owner._journal.path / f"HTTP-{row['sequence']:05d}-before.json").is_file()
                            for row in owner._http))
        self.assertTrue(all((owner._journal.path / f"HTTP-{row['sequence']:05d}.body").is_file()
                            for row in owner._http))


class RootCoordinatorTests(HTTPResources):
    def _root(self, options=None):
        source = self.root / ("unit-source-" + str(self._next_journal_id))
        source.mkdir()
        pins = []
        for relative in ["tool/parity/src/source/native_docs_authored_case_parent.py",
                         "tool/parity/src/web/ego_docs_authored_case_host.mjs"]:
            path = source / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b"Owned unit source, never executed as SDK or Ego")
            pins.append(PinnedFile.read(path).ref())
        git = ["/usr/bin/git", "-c", "core.hooksPath=/dev/null",
               "-c", "commit.gpgsign=false", "-c", "user.name=Owned HTTP unit",
               "-c", "user.email=owned-http-unit@example.invalid"]
        subprocess.run(git + ["init", "--quiet", str(source)], check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        subprocess.run(git + ["add", "--force", "."], cwd=source, check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        subprocess.run(git + ["commit", "--quiet", "-m", "Owned unit source fixture"],
                       cwd=source, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        head, tree = git_epoch(source)
        inputs = self.journal()
        case_ref = inputs.publish("case-input.json", b'{"unitOnly":true}')
        cli_ref = inputs.publish("CLI-unit-never-executed", b"unit-only-nonexecutable")
        resource_ref = inputs.publish("normal.html", b"<html><body>ordinary unit bytes</body></html>")
        deadline = int(time.time() * 1000) + 120000
        c = dict(kind="Root-preselected-authored-case-sequential-v1", operator="Root",
            automaticRetry=False, forcedKill=False, centralCurrentAdmissionProved=False,
            sourceRoot=str(source), sourceHead=head, sourceTree=tree,
            requiredInputs=pins, outputDirectory=str(self.root / ("Root-output-" + str(self._next_journal_id))),
            deadlineUnixMilliseconds=deadline, cleanupMilliseconds=60000,
            httpResources=[dict(route="/normal.html", ref=resource_ref, contentType="text/html; charset=utf-8")],
            faviconRoutes=["/favicon.ico"], documents=[], egoCLIRef=cli_ref,
            webPhase=dict(space=1, page="p1", caseRunOptions=dict(authoredCaseBookRef=case_ref)),
            nativeArguments={
                "worktree": str(source), "flutter": "/unit-never-executed/flutter",
                "manifest": case_ref["path"], "manifest-sha256": case_ref["sha256"],
                "book": case_ref["path"], "book-sha256": case_ref["sha256"],
                "root-go": case_ref["path"], "root-go-sha256": case_ref["sha256"],
                "output": str(self.root / "unit-no-SDK-output"),
                "source-head": head, "source-tree": tree,
                "case-book": case_ref["path"], "case-book-sha256": case_ref["sha256"],
                "deadline-unix-milliseconds": deadline, "cleanup-milliseconds": 60000,
                "maximum-frame-bytes": 1048576, **(options or {})})
        ref = inputs.publish("Root-configuration.json", encoded(c))
        with mock.patch.object(Scope, "capture", return_value=self.unit_scope()):
            root = _Root(PinnedFile.read(Path(ref["path"]), ref["sha256"]))
        self.journals.append(root._journal)
        self.http_owners.append(root._http_owner)
        return root

    def _native_argument_root(self, options):
        root = self._root(options)
        # run() owns this actual journal; the fixture owns the containing directory.
        self.journals.remove(root._journal)
        return root

    def test_only_actual_successful_native_phase_can_start_http_and_keeps_phase_audit(self):
        root = self._root()
        self.assertIs(root._http_owner._scope, root._scope)
        self.assertIs(root._http_owner._deadline, root._deadline)
        self.assertIs(root._http_owner._journal, root._journal)
        self.assertIs(root._http_owner._inputs, root._inputs)
        self.assertIs(root._http_owner._cleanup, root._cleanup)
        with self.assertRaisesRegex(Failure, "Native actual EOF"):
            root._start_http()
        argv = [sys.executable, "-B", "-c", "pass"]
        root._phase("Native", argv)
        name, child, retained_argv = root._completed[0]
        self.assertEqual((name, child.poll(), retained_argv), ("Native", 0, argv))
        base = root._start_http()
        self.assertEqual(base, "http://127.0.0.1:" + str(root._http_owner._server.server_address[1]))
        intent = json.loads((root._journal.path / "Native-intent.json").read_bytes())
        started = json.loads((root._journal.path / "Native-started.json").read_bytes())
        eof = json.loads((root._journal.path / "Native-EOF.json").read_bytes())
        self.assertEqual(intent["argv"], argv)
        self.assertEqual(started["pid"], child.pid)
        self.assertEqual(started["argv"], argv)
        self.assertEqual(eof, dict(exitCode=0, invocationRetained=True,
            centralCurrentAdmissionProved=False, liveAdmissionSerialized=False, **ORIGIN_GATES))
        resource = Path(root._c["httpResources"][0]["ref"]["path"])
        resource.write_bytes(b"changed after HTTP actual acquisition")
        with self.assertRaises(Failure):
            root._current()

    def test_failed_actual_native_child_never_allocates_http(self):
        root = self._root()
        with self.assertRaisesRegex(Failure, "Actual known Native phase failed"):
            root._phase("Native", [sys.executable, "-B", "-c", "raise SystemExit(3)"])
        self.assertEqual(root._completed, [])
        self.assertEqual(json.loads((root._journal.path / "Native-EOF.json").read_bytes())["exitCode"], 3)
        with self.assertRaisesRegex(Failure, "Native actual EOF"):
            root._start_http()
        self.assertIsNone(root._http_owner._server)
        self.assertFalse((root._journal.path / "HTTP-resource-plan.json").exists())

    def test_viewport_option_cannot_start_http_while_the_actual_native_child_is_alive(self):
        root = self._root()
        errors = []
        def native_phase():
            try:
                root._phase("Native", [sys.executable, "-B", "-c", "import time;time.sleep(30)"])
            except Exception as error:
                errors.append(error)
        thread = threading.Thread(target=native_phase)
        thread.start()
        try:
            end = time.monotonic() + 5
            started = root._journal.path / "Native-started.json"
            while not started.exists() and time.monotonic() < end:
                time.sleep(0.005)
            self.assertTrue(started.exists())
            self.assertIsNotNone(root._active)
            child = root._active
            self.children.append(child)
            self.assertIsNone(child.poll())
            self.assertEqual(root._completed, [])
            with self.assertRaisesRegex(Failure, "Native actual EOF"):
                root._start_http()
            self.assertIsNone(root._http_owner._server)
        finally:
            if root._active is not None:
                root._active.terminate()
            thread.join(timeout=5)
        self.assertFalse(thread.is_alive())
        self.assertEqual(len(errors), 1)
        self.assertIsInstance(errors[0], Failure)

    def test_selected_root_raster_is_explicit_opt_in_without_changing_default_arguments(self):
        for option in ({}, {"selected-root-raster": False}, {"selected-root-raster": True}):
            with self.subTest(option=option):
                root = self._native_argument_root(option)
                original = dict(root._c["nativeArguments"])
                with mock.patch.object(root, "_phase",
                        side_effect=RuntimeError("unit stops before any SDK process")) as phase:
                    with self.assertRaisesRegex(RuntimeError, "unit stops before any SDK process"):
                        root.run()
                name, argv = phase.call_args.args
                self.assertEqual(name, "Native")
                self.assertEqual(root._c["nativeArguments"], original)
                expected = [sys.executable, "-B", "-m",
                    "tool.parity.src.source.native_docs_authored_case_parent"]
                for key in sorted(original.keys() - {"selected-root-raster"}):
                    expected += ["--" + key, str(original[key])]
                if option.get("selected-root-raster", False):
                    expected.append("--selected-root-raster")
                self.assertEqual(argv, expected)
                self.assertFalse(Path(root._c["nativeArguments"]["output"]).exists())

    def test_selected_root_raster_rejects_non_boolean_before_any_process(self):
        for value in (None, 0, 1, "true", "false", []):
            with self.subTest(value=value):
                root = self._native_argument_root({"selected-root-raster": value})
                with mock.patch.object(root, "_phase") as phase:
                    with self.assertRaisesRegex(Failure, "explicit boolean"):
                        root.run()
                phase.assert_not_called()
                self.assertFalse(Path(root._c["nativeArguments"]["output"]).exists())

    def _viewport_root(self):
        root=self._native_argument_root({})
        spec=dict(schemaVersion=1,quantityId="variant-row-whole-viewport-frame-v1",
            profile="original-normal-variant-row-v1",frame=dict(x=0,y=0,width=800,height=1200,pixelRatio=1),
            layoutPolicy="retain-original-normal-stage-and-host",coordinateSpace="actual-viewport-origin",
            extent="finite-viewport-only",**ORIGIN_GATES)
        ref=self.journal().publish("viewport-spec.json",encoded(spec))
        root._c["viewportFrameSpecRef"]=ref;root._inputs.append(PinnedFile.read(Path(ref["path"]),ref["sha256"]))
        go=self.journal().publish("NativeGO.json",encoded(dict(viewportFrameSpecRef=ref)))
        root._c["nativeArguments"].update({"root-go":go["path"],"root-go-sha256":go["sha256"],
                                          "maximum-frame-bytes":16777216})
        root._c["documents"]=[]
        for slot in range(20,90):
            bootstrap=dict(schemaVersion=1,namespace="docs-live-source-control-v1",runId="unit-only-not-a-live-run",
                sourceHead=root._c["sourceHead"],sourceTree=root._c["sourceTree"],manifestSha256="c"*64,bodyBookSha256="d"*64,
                profile="original-normal-variant-row-v1",deadlineUnixMilliseconds=root._deadline.unix_ms,
                cleanupMilliseconds=60000,originalKey="unit-original-"+str(slot),slot=slot)
            root._c["documents"].append(dict(slot=slot,originalKey=bootstrap["originalKey"],route="/case-"+str(slot)+".html",
                fragment=quote(encoded(dict(docsLiveSourceControl=bootstrap)).decode(),safe="")))
        return root

    def test_viewport_root_derives_exact_native_arguments_from_its_pinned_common_ref(self):
        root=self._viewport_root();original=dict(root._c["nativeArguments"])
        with mock.patch.object(root,"_phase",side_effect=RuntimeError("unit stops before real SDK")) as phase:
            with self.assertRaisesRegex(RuntimeError,"unit stops before real SDK"):root.run()
        name,argv=phase.call_args.args
        self.assertEqual(name,"Native")
        self.assertEqual(root._c["nativeArguments"],original)
        self.assertEqual(argv[-4:],["--viewport-frame-spec",root._c["viewportFrameSpecRef"]["path"],
            "--viewport-frame-spec-sha256",root._c["viewportFrameSpecRef"]["sha256"]])
        self.assertNotIn("--selected-root-raster",argv)
        self.assertIsNone(root._http_owner._server)

    def test_viewport_fragment_extends_only_the_existing_bootstrap_and_keeps_exact_literal_bytes(self):
        root=self._viewport_root();row=root._c["documents"][0]
        self.addCleanup(root._journal.close)
        pin=next(p for p in root._inputs if p.path==Path(root._c["viewportFrameSpecRef"]["path"]))
        before=json.loads(unquote_to_bytes(row["fragment"]))["docsLiveSourceControl"]
        fragment=_viewport_fragment(row["fragment"],row,pin)
        after=json.loads(unquote_to_bytes(fragment))["docsLiveSourceControl"]
        self.assertEqual(after,{**before,"viewportFrameSpecLiteral":pin.raw.decode(),"viewportFrameSpecSha256":pin.ref()["sha256"]})
        self.assertEqual(json.loads(unquote_to_bytes(row["fragment"]))["docsLiveSourceControl"],before)
        pin.path.write_bytes(b"changed before normal URL publication")
        with self.assertRaises(Failure):_viewport_fragment(row["fragment"],row,pin)

    def test_viewport_conflicts_missing_pin_go_mismatch_and_subset_fail_before_native_phase(self):
        for change in [lambda r:r._c["nativeArguments"].update({"selected-root-raster":True}),
                       lambda r:r._c["webPhase"]["caseRunOptions"].update(selectedRootRaster=True),
                       lambda r:r._c["webPhase"]["caseRunOptions"].update(viewportFrameSpecRef={}),
                       lambda r:r._inputs.clear(),lambda r:r._c["documents"].pop(),
                       lambda r:r._c["nativeArguments"].update({"root-go":r._c["viewportFrameSpecRef"]["path"],
                           "root-go-sha256":r._c["viewportFrameSpecRef"]["sha256"]})]:
            root=self._viewport_root();change(root)
            with mock.patch.object(root,"_phase") as phase:
                with self.assertRaises(Failure):root.run()
            phase.assert_not_called();self.assertIsNone(root._http_owner._server)

    def test_late_owned_protocol_worker_failure_cannot_return_overall_success(self):
        root = self._root()
        entered = threading.Event(); release = threading.Event(); clients = []
        close = root._close_http
        phase = root._phase
        def synthetic_phase(name, _argv, _stdin=None):
            # No Native/SDK/Ego invocation: only the finalization/real HTTP race
            # is tested. The actual production phase programs stay unchanged.
            if name == "Native":
                return phase(name, [sys.executable, "-B", "-c", "pass"])
            self.assertEqual(name, "Web")
            handler = root._http_owner._server.RequestHandlerClass
            original = handler.send_error
            def delayed_error(request, *args, **kwargs):
                entered.set()
                if not release.wait(timeout=5): raise AssertionError("unit worker release missing")
                return original(request, *args, **kwargs)
            handler.send_error = delayed_error
            client = socket.create_connection(root._http_owner._server.server_address, timeout=5)
            clients.append(client)
            client.sendall(b"POST /normal.html HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Length: 0\r\n\r\n")
            self.assertTrue(entered.wait(timeout=5))
            self.assertEqual(root._http_owner._http_errors, [])
        def close_and_release():
            # Deterministically release a real already-accepted worker only
            # after run's pre-close check, reproducing the reported EOF window.
            release.set(); return close()
        # run() now owns and closes this exact journal; the inherited fixture
        # still owns its directory and all other journals, never double-closes.
        self.journals.remove(root._journal)
        try:
            with mock.patch.object(root, "_phase", side_effect=synthetic_phase), \
                    mock.patch.object(root, "_close_http", side_effect=close_and_release):
                with self.assertRaises(Failure): root.run()
            data = json.loads((root._journal.path / "completed-phase-audit.json").read_bytes())
            self.assertIsNotNone(data["failure"])
            self.assertTrue(data["HTTPFailures"])
            self.assertTrue(data["actualHTTPThreadJoined"])
            self.assertTrue(data["actualHTTPListenerClosed"])
            self.assertEqual(data["remainingOwnedHTTPConnections"], 0)
            self.assertFalse(data["centralCurrentAdmissionProved"])
        finally:
            release.set()
            for client in clients: client.close()


if __name__ == "__main__":
    unittest.main()
