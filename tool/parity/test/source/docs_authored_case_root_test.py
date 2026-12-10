"""Real loopback HTTP/FS/child joins; synthetic completed Native phase only.

No SDK/Ego/Root case-authority qualification is claimed by these units. They
exercise the actual owned HTTP boundary without running the coordinator phases.
"""
import http.client
import json
from pathlib import Path
import socket
import subprocess
import sys
import threading
import time
import unittest
from unittest import mock
from urllib.parse import quote, unquote_to_bytes

from tool.parity.src.source.docs_authored_case_root import _Root, _viewport_fragment
from tool.parity.src.source.native_docs_live_source_parent import Deadline, Failure, PinnedFile, ORIGIN_GATES, encoded
from tool.parity.test.source.native_docs_live_source_parent_test import OwnedResources


class RootOwnedHTTPTests(OwnedResources):
    def _http_root(self):
        root = _Root.__new__(_Root)  # Explicit unit fixture, never a live Root admission.
        journal = self.journal()
        ref = journal.publish("normal.html", b"<html><body>ordinary unit bytes</body></html>")
        child = subprocess.Popen([sys.executable, "-B", "-c", "pass"],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.assertEqual(child.wait(timeout=5), 0)
        root._completed = [("Native", child, ["SYNTHETIC-unit-no-SDK"])]
        root._c = {"httpResources": [{"route": "/normal.html", "ref": ref,
            "contentType": "text/html; charset=utf-8"}], "faviconRoutes": ["/favicon.ico"]}
        root._journal = self.journal()
        root._deadline = Deadline(int(time.time() * 1000) + 120000, 60000)
        root._lock = threading.Lock()
        root._http = []; root._http_errors = []; root._inputs = []
        root._connections = set(); root._cleanup = []
        root._server = root._thread = None
        root._thread_started = False
        root._server_loop_entered = threading.Event()
        def owned_cleanup():
            if root._server is None: return
            if root._thread_started and root._thread.is_alive(): root._close_http()
            else: root._server.server_close()
        self.addCleanup(owned_cleanup)
        return root

    def _duplicate_http_root(self):
        root = self._http_root()
        original = root._c["httpResources"][0]
        duplicate = self.journal().publish("duplicate.html",
            Path(original["ref"]["path"]).read_bytes())
        root._c["httpResources"].append(dict(route="/duplicate.html", ref=duplicate,
            contentType=original["contentType"]))
        return root

    def _get(self, root, route):
        connection = http.client.HTTPConnection(*root._server.server_address, timeout=5)
        try:
            connection.request("GET", route)
            response = connection.getresponse()
            return response.status, response.read()
        finally:
            connection.close()

    def _native_argument_root(self, options):
        root = self._http_root()
        root._source = root._journal.path
        root._failure = None
        root._completed = []
        case_ref = root._journal.publish("unit-case-input.json", b"{\"unitOnly\":true}")
        root._c.update(sourceHead="a" * 40, sourceTree="b" * 40,
            deadlineUnixMilliseconds=root._deadline.unix_ms,
            webPhase=dict(caseRunOptions=dict(authoredCaseBookRef=case_ref)),
            nativeArguments={
                "worktree": str(root._source), "flutter": "/unit-never-executed/flutter",
                "manifest": case_ref["path"], "manifest-sha256": case_ref["sha256"],
                "book": case_ref["path"], "book-sha256": case_ref["sha256"],
                "root-go": case_ref["path"], "root-go-sha256": case_ref["sha256"],
                "output": str(root._source / "unit-no-SDK-output"),
                "source-head": "a" * 40, "source-tree": "b" * 40,
                "case-book": case_ref["path"], "case-book-sha256": case_ref["sha256"],
                "deadline-unix-milliseconds": root._deadline.unix_ms,
                "cleanup-milliseconds": 60000, "maximum-frame-bytes": 1048576,
                **options})
        # run() closes this journal even when rejected before the process boundary.
        self.journals.remove(root._journal)
        return root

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
                self.assertFalse((root._source / "unit-no-SDK-output").exists())

    def test_selected_root_raster_rejects_non_boolean_before_any_process(self):
        for value in (None, 0, 1, "true", "false", []):
            with self.subTest(value=value):
                root = self._native_argument_root({"selected-root-raster": value})
                with mock.patch.object(root, "_phase") as phase:
                    with self.assertRaisesRegex(Failure, "explicit boolean"):
                        root.run()
                phase.assert_not_called()
                self.assertFalse((root._source / "unit-no-SDK-output").exists())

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
                sourceHead="a"*40,sourceTree="b"*40,manifestSha256="c"*64,bodyBookSha256="d"*64,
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
        self.assertIsNone(root._server)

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
            phase.assert_not_called();self.assertIsNone(root._server)

    def test_viewport_option_cannot_start_http_while_the_actual_native_child_is_alive(self):
        root=self._http_root()
        child=subprocess.Popen([sys.executable,"-B","-c","import time;time.sleep(30)"],
            stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        self.children.append(child)
        root._completed=[("Native",child,["SYNTHETIC-live-child-no-SDK"])]
        with self.assertRaisesRegex(Failure,"Native actual EOF"):root._start_http()
        self.assertIsNone(root._server)

    def test_equal_payloads_keep_distinct_actual_path_pins(self):
        root = self._duplicate_http_root()
        fingerprints = {item["ref"]["path"]:
            PinnedFile.read(Path(item["ref"]["path"])).fingerprint
            for item in root._c["httpResources"]}
        root._start_http()
        first, second = root._inputs
        self.assertIsNot(first, second)
        self.assertNotEqual(first.path, second.path)
        self.assertIs(first.raw, second.raw)
        for selected in root._inputs:
            self.assertEqual(selected.fingerprint, fingerprints[str(selected.path)])
            selected.require_current()

    def test_concurrent_duplicate_GETs_keep_exchange_rows_and_reuse_exact_body_ref(self):
        root = self._duplicate_http_root(); root._start_http()
        ready = threading.Barrier(3)
        results = []; errors = []
        def get(route):
            try:
                ready.wait(timeout=5)
                results.append(self._get(root, route))
            except Exception as error:
                errors.append(error)
        threads = [threading.Thread(target=get, args=(route,))
            for route in ["/normal.html", "/duplicate.html"]]
        for thread in threads: thread.start()
        ready.wait(timeout=5)
        for thread in threads:
            thread.join(timeout=5)
            self.assertFalse(thread.is_alive())
        root._close_http()
        self.assertEqual(errors, [])
        self.assertEqual(results, [(200, b"<html><body>ordinary unit bytes</body></html>")] * 2)
        self.assertEqual([row["sequence"] for row in root._http], [0, 1])
        self.assertEqual({row["originalResourceRef"]["path"] for row in root._http},
            {item["ref"]["path"] for item in root._c["httpResources"]})
        first, second = root._http
        self.assertEqual(first["retainedBodyRef"], second["retainedBodyRef"])
        stored = PinnedFile.read(Path(first["retainedBodyRef"]["path"]))
        self.assertEqual(stored.ref(), first["retainedBodyRef"])
        self.assertEqual(stored.raw, results[0][1])
        self.assertEqual(len(list(root._journal.path.glob("HTTP-*.body"))), 1)
        for row in root._http:
            prefix = root._journal.path / f"HTTP-{row['sequence']:05d}"
            self.assertEqual(json.loads(Path(str(prefix) + "-before.json").read_bytes()),
                dict(row, responseFinished=False))
            self.assertEqual(json.loads(Path(str(prefix) + "-finished.json").read_bytes()), row)
        root._require_http_complete()

    def test_shared_payload_keeps_each_input_path_currentness_guard(self):
        root = self._duplicate_http_root(); root._start_http()
        self._get(root, "/normal.html")
        duplicate = Path(root._c["httpResources"][1]["ref"]["path"])
        changed = b"x" * duplicate.stat().st_size
        duplicate.write_bytes(changed)
        with self.assertRaises((http.client.RemoteDisconnected, ConnectionResetError)):
            self._get(root, "/duplicate.html")
        root._close_http()
        self.assertEqual(duplicate.read_bytes(), changed)
        self.assertFalse(root._http[-1]["responseFinished"])
        self.assertTrue(root._http_errors)
        with self.assertRaises(Failure): root._require_http_complete()

    def test_cached_durable_body_tamper_fails_closed_without_republishing(self):
        root = self._duplicate_http_root(); root._start_http()
        self._get(root, "/normal.html")
        stored = Path(root._http[0]["retainedBodyRef"]["path"])
        changed = b"x" * stored.stat().st_size
        stored.write_bytes(changed)
        with self.assertRaises((http.client.RemoteDisconnected, ConnectionResetError)):
            self._get(root, "/duplicate.html")
        root._close_http()
        self.assertEqual(stored.read_bytes(), changed)
        self.assertEqual(len(list(root._journal.path.glob("HTTP-*.body"))), 1)
        self.assertFalse(root._http[-1]["responseFinished"])
        self.assertTrue(root._http_errors)
        with self.assertRaises(Failure): root._require_http_complete()

    def test_healthy_HTTP_does_not_start_cleanup_clock_and_retains_exact_bytes(self):
        root = self._http_root(); root._start_http()
        self.assertIsNone(root._deadline.first_close_end)
        connection = http.client.HTTPConnection(*root._server.server_address, timeout=5)
        connection.request("GET", "/normal.html")
        response = connection.getresponse()
        self.assertEqual(response.status, 200)
        self.assertEqual(response.read(), b"<html><body>ordinary unit bytes</body></html>")
        connection.close()
        self.assertIsNone(root._deadline.first_close_end)
        root._close_http()
        self.assertIsNotNone(root._deadline.first_close_end)
        self.assertTrue(all(row["responseFinished"] for row in root._http))
        self.assertFalse(root._thread.is_alive())
        self.assertEqual(root._connections, set())
        self.assertEqual(root._http_errors, [])

    def test_close_unblocks_only_owned_idle_connection_and_joins_worker(self):
        root = self._http_root(); root._start_http()
        connection = socket.create_connection(root._server.server_address, timeout=5)
        try:
            # A real partial request keeps the known owned request worker idle.
            connection.sendall(b"GET /normal.html HTTP/1.1\r\n")
            deadline = time.monotonic() + 5
            while not root._connections and time.monotonic() < deadline:
                time.sleep(0.005)
            self.assertEqual(len(root._connections), 1)
            self.assertIsNone(root._deadline.first_close_end)
            root._close_http()
            self.assertFalse(root._thread.is_alive())
            self.assertEqual(root._connections, set())
        finally:
            connection.close()

    def test_real_listener_publication_EEXIST_closes_bound_listener_without_shutdown(self):
        root = self._http_root()
        root._journal.publish("HTTP-listener.json", b"preserve existing listener record")
        with self.assertRaises(FileExistsError): root._start_http()
        self.assertIsNotNone(root._server)
        self.assertFalse(root._thread_started)
        self.assertGreaterEqual(root._server.socket.fileno(), 0)
        # Bounded guard against the old deadlock; real listener/FS are used.
        with mock.patch.object(root._server, "shutdown", side_effect=AssertionError("unstarted shutdown forbidden")):
            root._close_http()
        self.assertEqual(root._server.socket.fileno(), -1)
        self.assertEqual((root._journal.path / "HTTP-listener.json").read_bytes(), b"preserve existing listener record")

    def test_real_listener_closes_when_normal_thread_start_raises(self):
        root = self._http_root()
        with mock.patch.object(threading.Thread, "start", side_effect=RuntimeError("unit thread-start failure")):
            with self.assertRaises(RuntimeError): root._start_http()
        self.assertFalse(root._thread_started)
        with mock.patch.object(root._server, "shutdown", side_effect=AssertionError("unstarted shutdown forbidden")):
            root._close_http()
        self.assertEqual(root._server.socket.fileno(), -1)
        self.assertFalse(root._thread.is_alive())

    def test_actual_accept_deadline_setup_failure_closes_and_audits_owned_socket(self):
        root = self._http_root(); root._start_http()
        # Force the production deadline's normal acceptance boundary only after
        # the actual owned server loop has entered; no SDK/case admission here.
        with mock.patch.object(root._deadline, "remaining", side_effect=Failure("unit exhausted accept deadline")):
            connection = socket.create_connection(root._server.server_address, timeout=5)
            try:
                self.assertEqual(connection.recv(1), b"")
            finally:
                connection.close()
        root._thread.join(timeout=5)
        self.assertFalse(root._thread.is_alive())
        self.assertEqual(root._connections, set())
        self.assertTrue(root._http_errors)
        self.assertTrue((root._journal.path / "HTTP-accept-setup-failure.json").is_file())
        with self.assertRaises(Failure): root._require_http_complete()
        root._close_http()
        self.assertEqual(root._server.socket.fileno(), -1)

    def test_POST_and_unknown_verb_are_retained_failed_HTTP_exchanges(self):
        root = self._http_root(); root._start_http()
        for method in ["POST", "UNRECOGNIZED"]:
            with self.subTest(method=method):
                connection = http.client.HTTPConnection(*root._server.server_address, timeout=5)
                connection.request(method, "/normal.html")
                response = connection.getresponse()
                self.assertEqual(response.status, 501)
                self.assertIn(b"Root-owned-HTTP-protocol-error", response.read())
                connection.close()
                with self.assertRaises(Failure): root._require_http_complete()
        root._close_http()
        self.assertEqual([row["method"] for row in root._http], ["POST", "UNRECOGNIZED"])
        self.assertTrue(all(row["protocolError"] and row["responseFinished"] for row in root._http))
        self.assertTrue(all((root._journal.path / f"HTTP-{row['sequence']:05d}-before.json").is_file()
                            for row in root._http))
        self.assertTrue(all((root._journal.path / f"HTTP-{row['sequence']:05d}.body").is_file()
                            for row in root._http))

    def test_late_owned_protocol_worker_failure_cannot_return_overall_success(self):
        root = self._http_root()
        root._source = root._journal.path
        root._failure = None
        case_ref = root._journal.publish("case-input.json", b"{\"syntheticHTTPUnitOnly\":true}")
        cli_ref = root._journal.publish("CLI-unit-never-executed", b"unit-only-nonexecutable")
        c = root._c
        c.update(sourceHead="a" * 40, sourceTree="b" * 40,
            deadlineUnixMilliseconds=root._deadline.unix_ms,
            documents=[], egoCLIRef=cli_ref,
            webPhase=dict(space=1, page="p1", caseRunOptions=dict(authoredCaseBookRef=case_ref)),
            nativeArguments={
                "worktree": str(root._source), "flutter": "/unit-not-executed/flutter",
                "manifest": case_ref["path"], "manifest-sha256": case_ref["sha256"],
                "book": case_ref["path"], "book-sha256": case_ref["sha256"],
                "root-go": case_ref["path"], "root-go-sha256": case_ref["sha256"],
                "output": str(root._source / "unit-no-SDK-output"),
                "source-head": "a" * 40, "source-tree": "b" * 40,
                "case-book": case_ref["path"], "case-book-sha256": case_ref["sha256"],
                "deadline-unix-milliseconds": root._deadline.unix_ms,
                "cleanup-milliseconds": 60000, "maximum-frame-bytes": 1048576})
        entered = threading.Event(); release = threading.Event(); clients = []
        close = root._close_http
        def synthetic_phase(name, _argv, _stdin=None):
            # No Native/SDK/Ego invocation: only the finalization/real HTTP race
            # is tested. The actual production phase programs stay unchanged.
            if name == "Native": return
            self.assertEqual(name, "Web")
            handler = root._server.RequestHandlerClass
            original = handler.send_error
            def delayed_error(request, *args, **kwargs):
                entered.set()
                if not release.wait(timeout=5): raise AssertionError("unit worker release missing")
                return original(request, *args, **kwargs)
            handler.send_error = delayed_error
            client = socket.create_connection(root._server.server_address, timeout=5)
            clients.append(client)
            client.sendall(b"POST /normal.html HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Length: 0\r\n\r\n")
            self.assertTrue(entered.wait(timeout=5))
            self.assertEqual(root._http_errors, [])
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
