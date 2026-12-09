"""Real loopback HTTP/FS/child joins; synthetic completed Native phase only.

No SDK/Ego/Root case-authority qualification is claimed by these units. They
exercise the actual owned HTTP boundary without running the coordinator phases.
"""
import http.client
import json
import socket
import subprocess
import sys
import threading
import time
import unittest
from unittest import mock

from tool.parity.src.source.docs_authored_case_root import _Root
from tool.parity.src.source.native_docs_live_source_parent import Deadline, Failure, PinnedFile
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
