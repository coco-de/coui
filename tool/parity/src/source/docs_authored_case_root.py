"""Sequential canonical Root coordinator; completed-phase index is AUDIT ONLY.

The known Native parent and known Ego host each consume/admit their local case
while their actual actor is held. This coordinator retains actual Popen objects
and launches phases sequentially in its existing canonical scope. It supplies
no portable authenticator and establishes no central current admission. Never
launch Flutter from Ego's persistent Node service. A later frame lane must
reacquire case+frame in the actual held local stage; this index cannot do so.
"""
from __future__ import annotations

import argparse
import dataclasses
import errno
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import subprocess
import socket
import sys
import threading
from typing import Any
from urllib.parse import quote, unquote_to_bytes

from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Journal, ORIGIN_GATES, PinnedFile, Scope, closed, decode, encoded,
    git_epoch, require, require_disjoint_output, sha,
    _viewport_frame_input,
)

NATIVE_MODULE = "tool.parity.src.source.native_docs_authored_case_parent"
WEB_MODULE = "tool/parity/src/web/ego_docs_authored_case_host.mjs"
_NATIVE_ARGUMENTS = {"worktree", "flutter", "manifest", "manifest-sha256", "book", "book-sha256",
    "root-go", "root-go-sha256", "output", "source-head", "source-tree", "case-book",
    "case-book-sha256", "deadline-unix-milliseconds", "cleanup-milliseconds", "maximum-frame-bytes"}


def _viewport_fragment(fragment: str, row: dict[str, Any], pin: PinnedFile) -> str:
    """Extend only the fixed normal bootstrap; preserve every original value."""
    value = closed(decode(unquote_to_bytes(fragment)), {"docsLiveSourceControl"})
    bootstrap = closed(value["docsLiveSourceControl"], {"schemaVersion", "namespace", "runId",
        "sourceHead", "sourceTree", "manifestSha256", "bodyBookSha256", "profile",
        "deadlineUnixMilliseconds", "cleanupMilliseconds", "originalKey", "slot"})
    require(type(bootstrap["slot"]) is int and bootstrap["slot"] == row["slot"] and
            bootstrap["originalKey"] == row["originalKey"], "Original bootstrap case changed")
    pin.require_current()
    selected = {**bootstrap, "viewportFrameSpecLiteral": pin.raw.decode("utf-8"),
                "viewportFrameSpecSha256": sha(pin.raw)}
    return quote(encoded(dict(docsLiveSourceControl=selected)).decode("utf-8"), safe="")


class _Root:
    def __init__(self, configuration: PinnedFile):
        self._pin = configuration
        self._c = decode(configuration.raw)
        c = self._c
        require(c["kind"] == "Root-preselected-authored-case-sequential-v1" and c["operator"] == "Root" and
                c["automaticRetry"] is False and c["forcedKill"] is False and
                c["centralCurrentAdmissionProved"] is False,
                "Explicit known Root sequential selection required")
        self._scope = Scope.capture()
        self._deadline = Deadline(c["deadlineUnixMilliseconds"], c["cleanupMilliseconds"])
        self._source = Path(c["sourceRoot"])
        require(git_epoch(self._source) == (c["sourceHead"], c["sourceTree"]), "Current Root source required")
        self._inputs = [configuration]
        for ref in c["requiredInputs"]:
            closed(ref, {"path", "sha256", "bytes", "mode"})
            selected = PinnedFile.read(Path(ref["path"]), ref["sha256"])
            require(selected.ref() == ref, "Complete Root input ref changed")
            self._inputs.append(selected)
        require({str(pin.path) for pin in self._inputs}.issuperset({
            str(self._source / WEB_MODULE),
            str(self._source / "tool/parity/src/source/native_docs_authored_case_parent.py")}),
            "Both fixed program source bytes must be Root-pinned")
        require_disjoint_output(Path(c["outputDirectory"]), [self._source, *[pin.path for pin in self._inputs]])
        self._journal = Journal(Path(c["outputDirectory"]))
        self._active = None
        self._completed = []  # actual retained Popen + argv objects, not decoded claims
        self._server = self._thread = None
        self._thread_started = False
        self._server_loop_entered = threading.Event()
        self._http = []
        self._http_errors = []
        self._connections = set()
        self._lock = threading.Lock()
        self._failure = None
        self._cleanup = []

    def _current(self) -> None:
        self._scope.require_current()
        for pin in self._inputs:
            pin.require_current()
        require(git_epoch(self._source) == (self._c["sourceHead"], self._c["sourceTree"]),
                "Root source changed during phase")

    def _phase(self, name: str, argv: list[str], stdin: bytes | None = None) -> None:
        require(self._active is None and name == ("Native" if not self._completed else "Web"),
                "Known phases are sequential and one-shot")
        self._current()
        self._journal.publish(name + "-intent.json", encoded(dict(argv=argv, cwd=str(self._source),
            scope=dataclasses.asdict(self._scope), centralCurrentAdmissionProved=False)))
        out = (self._journal.path / (name + ".stdout")).open("xb")
        err = (self._journal.path / (name + ".stderr")).open("xb")
        child = None
        try:
            child = subprocess.Popen(argv, cwd=self._source, env=os.environ.copy(),
                stdin=subprocess.PIPE if stdin is not None else subprocess.DEVNULL,
                stdout=out, stderr=err, start_new_session=False)
            self._active = child
            require(os.getpgid(child.pid) == self._scope.pgid and os.getsid(child.pid) == self._scope.sid,
                    "Actual known phase must inherit canonical scope")
            self._journal.publish(name + "-started.json", encoded(dict(pid=child.pid,
                pgid=os.getpgid(child.pid), sid=os.getsid(child.pid), argv=argv)))
            child.communicate(input=stdin, timeout=self._deadline.remaining())
            require(child.returncode == 0, "Actual known " + name + " phase failed")
            self._current()
            self._completed.append((name, child, argv))
        finally:
            if child is not None and child.poll() is None:
                child.terminate()  # retained own child only; outer canonical scope owns descendant reclaim
                child.wait(timeout=self._deadline.remaining(True))
            for stream in (out, err):
                stream.flush(); os.fsync(stream.fileno()); stream.close()
            self._active = None
            self._journal.publish(name + "-EOF.json", encoded(dict(
                exitCode=None if child is None else child.poll(),
                invocationRetained=child is not None, centralCurrentAdmissionProved=False,
                liveAdmissionSerialized=False, **ORIGIN_GATES)))

    def _start_http(self) -> str:
        require(len(self._completed) == 1 and self._completed[0][0] == "Native" and
                self._completed[0][1].poll() == 0, "Native actual EOF must precede browser/HTTP phase")
        resources = {}
        payloads = {}
        for item in self._c["httpResources"]:
            closed(item, {"route", "ref", "contentType"})
            route = item["route"]
            require(type(route) is str and route.startswith("/") and ".." not in route and
                    not any(char in route for char in "?#") and route not in resources,
                    "Closed unique ordinary HTTP resource required")
            ref = item["ref"]
            selected = PinnedFile.read(Path(ref["path"]), ref["sha256"])
            require(selected.ref() == ref, "Exact normal HTML/asset input required")
            payload = payloads.setdefault(ref["sha256"], selected.raw)
            require(payload == selected.raw, "Pinned resource payload changed")
            selected = dataclasses.replace(selected, raw=payload)
            self._inputs.append(selected)
            resources[route] = (selected, item["contentType"])
        root = self
        body_files = {}
        def retain_body(sequence: int, body: bytes) -> dict[str, Any]:
            digest = sha(body)
            with root._lock:
                root._journal.require_current()
                stored = body_files.get(digest)
                if stored is None:
                    ref = root._journal.publish(f"HTTP-{sequence:05d}.body", body)
                    actual = PinnedFile.read(Path(ref["path"]), digest)
                    require(actual.ref() == ref and actual.raw == body,
                            "Retained HTTP body changed")
                    body_files[digest] = dataclasses.replace(actual, raw=body)
                    return ref
                actual = PinnedFile.read(stored.path, digest)
                require(actual.fingerprint == stored.fingerprint and
                        actual.ref() == stored.ref() and actual.raw == body,
                        "Cached retained HTTP body changed")
                return stored.ref()
        class Handler(BaseHTTPRequestHandler):
            def log_message(self, _format: str, *args: Any) -> None:
                pass
            def send_error(self, code, message=None, explain=None):
                # BaseHTTPRequestHandler routes every unsupported verb/parser
                # error here. Retain it as a failed owned exchange before any
                # response, rather than silently dropping the501 fallback.
                with root._lock:
                    sequence = len(root._http)
                    row = dict(sequence=sequence, method=getattr(self, "command", None),
                        route=getattr(self, "path", None),
                        rawRequestLineHex=getattr(self, "raw_requestline", b"").hex(),
                        protocolError=True, status=code, message=message,
                        responseFinished=False)
                    root._http.append(row)
                    root._http_errors.append(dict(kind="HTTP-protocol-error", sequence=sequence, status=code))
                body = (b"" if getattr(self, "command", None) == "HEAD" else
                    encoded(dict(kind="Root-owned-HTTP-protocol-error", status=code, message=message)))
                try:
                    row["retainedBodyRef"] = root._journal.publish(f"HTTP-{sequence:05d}.body", body)
                    row.update(bodySha256=sha(body), bodyBytes=len(body))
                    root._journal.publish(f"HTTP-{sequence:05d}-before.json", encoded(row))
                    self.send_response_only(code)
                    self.send_header("Content-Type", "application/json; charset=utf-8")
                    self.send_header("Content-Length", str(len(body)))
                    self.send_header("Connection", "close")
                    self.end_headers()
                    self.wfile.write(body)
                    self.wfile.flush(); row["responseFinished"] = True
                    root._journal.publish(f"HTTP-{sequence:05d}-finished.json", encoded(row))
                except Exception as error:
                    root._http_errors.append(repr(error))
                self.close_connection = True
            def do_GET(self) -> None:
                self._serve(False)
            def do_HEAD(self) -> None:
                self._serve(True)
            def _serve(self, head: bool) -> None:
                with root._lock:
                    sequence = len(root._http)
                    row = dict(sequence=sequence, method=self.command, route=self.path, responseFinished=False)
                    root._http.append(row)
                try:
                    require(self.client_address[0] == "127.0.0.1", "Root HTTP accepts loopback only")
                    selected = resources.get(self.path)
                    favicon = self.path in root._c["faviconRoutes"]
                    status = 204 if favicon else (200 if selected is not None else 404)
                    require(status != 404, "Unknown normal HTTP resource")
                    if selected is not None:
                        selected[0].require_current()
                    body = b"" if head or favicon else selected[0].raw
                    row.update(status=status, bodySha256=sha(body), bodyBytes=len(body),
                        originalResourceRef=None if selected is None else selected[0].ref())
                    row["retainedBodyRef"] = retain_body(sequence, body)
                    root._journal.publish(f"HTTP-{sequence:05d}-before.json", encoded(row))
                    self.send_response(status)
                    self.send_header("Content-Type", "text/plain" if selected is None else selected[1])
                    self.send_header("Content-Length", str(0 if favicon else len(selected[0].raw)))
                    self.send_header("Cache-Control", "no-store")
                    self.send_header("Connection", "close")
                    self.end_headers(); self.wfile.write(body); self.wfile.flush()
                    row["responseFinished"] = True
                    root._journal.publish(f"HTTP-{sequence:05d}-finished.json", encoded(row))
                except Exception as error:
                    root._http_errors.append(repr(error))
                    self.close_connection = True
        class Server(ThreadingHTTPServer):
            daemon_threads = False
            block_on_close = True
            def get_request(self):
                connection, address = super().get_request()
                # Ownership begins immediately after accept, before any
                # fallible deadline/timeout setup. Never leave an untracked fd.
                with root._lock:
                    root._connections.add(connection)
                try:
                    connection.settimeout(min(30.0, root._deadline.remaining()))
                    return connection, address
                except Exception as error:
                    root._http_errors.append(dict(kind="owned-HTTP-accept-setup-failure", error=repr(error),
                        acceptedAddress=address, receivedHTTPBytesRead=False))
                    try:
                        root._journal.publish("HTTP-accept-setup-failure.json", encoded(root._http_errors[-1]))
                    except Exception as publication_error:
                        root._http_errors.append(repr(publication_error))
                    finally:
                        connection.close()
                        with root._lock:
                            root._connections.discard(connection)
                    raise
            def close_request(self, connection):
                try:
                    super().close_request(connection)
                finally:
                    with root._lock:
                        root._connections.discard(connection)
        self._journal.publish("HTTP-resource-plan.json", encoded(dict(address=["127.0.0.1", 0],
            ownerPID=os.getpid(), soleReclaimOwner="Root", allocated=False)))
        self._server = Server(("127.0.0.1", 0), Handler)
        self._journal.publish("HTTP-listener.json", encoded(dict(address=self._server.server_address,
            ownerPID=os.getpid(), soleReclaimOwner="Root")))
        self._thread = threading.Thread(target=self._serve_http, daemon=False)
        self._thread.start()
        self._thread_started = True
        require(self._server_loop_entered.wait(timeout=self._deadline.remaining()),
                "Owned HTTP server loop did not enter")
        return "http://127.0.0.1:" + str(self._server.server_address[1])

    def _serve_http(self) -> None:
        self._server_loop_entered.set()
        try:
            self._server.serve_forever()
        except Exception as error:
            # The exact owned thread failure is data/cleanup failure, never an
            # invitation to replace/retry the server or browser phase.
            self._http_errors.append(dict(kind="owned-HTTP-loop-failure", error=repr(error)))

    def _require_http_complete(self) -> None:
        require(not self._http_errors and all(row["responseFinished"] for row in self._http),
                "Whole normal HTTP delivery/finish required")

    def _close_http(self) -> None:
        self._deadline.begin_close()
        if self._server is not None:
            # shutdown() waits forever if serve_forever never ran. A bound
            # listener is still ours on publication/start failure: close it
            # directly. No private BaseServer state or replacement loop.
            if self._thread_started and self._thread.is_alive():
                self._server.shutdown()
            with self._lock:
                connections = list(self._connections)
            # Close only sockets actually accepted by this owned server. This
            # unblocks request workers before the ordinary server/thread joins.
            for connection in connections:
                try:
                    connection.shutdown(socket.SHUT_RDWR)
                except OSError as error:
                    if error.errno not in {errno.EBADF, errno.ENOTCONN}:
                        self._cleanup.append(repr(error))
                finally:
                    connection.close()
            self._server.server_close()
        if self._thread_started:
            self._thread.join(timeout=self._deadline.remaining(True))
            require(not self._thread.is_alive(), "Owned HTTP thread did not join")
        require(not self._connections and not self._cleanup,
                "Owned HTTP connection cleanup incomplete")

    def run(self) -> int:
        c = self._c
        try:
            arguments = c["nativeArguments"]
            raster_option = {"selected-root-raster"} if (
                isinstance(arguments, dict) and "selected-root-raster" in arguments) else set()
            selected = closed(arguments, _NATIVE_ARGUMENTS | raster_option)
            if raster_option:
                require(type(selected["selected-root-raster"]) is bool,
                        "Selected-root raster option must be an explicit boolean")
            frame_pin = None
            frame_ref = c.get("viewportFrameSpecRef")
            web_options = c["webPhase"]["caseRunOptions"]
            if "viewportFrameSpecRef" in c:
                require("selectedRootRaster" not in web_options or
                        type(web_options["selectedRootRaster"]) is bool,
                        "Web selected-root option must remain an exact boolean")
                require(not selected.get("selected-root-raster", False) and
                        web_options.get("selectedRootRaster", False) is not True,
                        "Viewport and selected-root capture are mutually exclusive")
                frame_pin = _viewport_frame_input(frame_ref)
                require(any(pin.ref() == frame_ref for pin in self._inputs),
                        "Viewport declaration must be in canonical Root required inputs")
                require("viewportFrameSpecRef" not in web_options or web_options["viewportFrameSpecRef"] == frame_ref,
                        "Both renderers must select the same viewport declaration")
                native_go = PinnedFile.read(Path(selected["root-go"]), selected["root-go-sha256"])
                require(decode(native_go.raw).get("viewportFrameSpecRef") == frame_ref and
                        int(selected["maximum-frame-bytes"]) == 16777216,
                        "Native Root GO must preselect the same bounded viewport declaration")
                self._inputs += [frame_pin, native_go]
            else:
                require("viewportFrameSpecRef" not in web_options,
                        "Web viewport capture requires explicit common Root selection")
            require(selected["worktree"] == str(self._source) and
                    selected["source-head"] == c["sourceHead"] and selected["source-tree"] == c["sourceTree"] and
                    int(selected["deadline-unix-milliseconds"]) == c["deadlineUnixMilliseconds"],
                    "Both known phases must bind the same current source/deadline")
            case_ref = c["webPhase"]["caseRunOptions"]["authoredCaseBookRef"]
            require(selected["case-book"] == case_ref["path"] and
                    selected["case-book-sha256"] == case_ref["sha256"],
                    "Both local receiving stages must select the same complete declaration file")
            current_case = PinnedFile.read(Path(case_ref["path"]), case_ref["sha256"])
            require(current_case.ref() == case_ref, "Shared declaration input changed")
            self._inputs.append(current_case)
            argv = [sys.executable, "-B", "-m", NATIVE_MODULE]
            for key in sorted(_NATIVE_ARGUMENTS):
                argv += ["--" + key, str(selected[key])]
            if selected.get("selected-root-raster", False):
                argv.append("--selected-root-raster")
            if frame_pin is not None:
                argv += ["--viewport-frame-spec", str(frame_pin.path),
                         "--viewport-frame-spec-sha256", sha(frame_pin.raw)]
                # Validate every normal fragment before launching either renderer.
                require(type(c["documents"]) is list and len(c["documents"]) == 70 and
                        [row["slot"] for row in c["documents"]] == list(range(20, 90)) and
                        len({row["route"] for row in c["documents"]}) == 70 and
                        len({row["originalKey"] for row in c["documents"]}) == 70,
                        "Whole original70 viewport documents must retain their order")
                fragments = [_viewport_fragment(row["fragment"], row, frame_pin) for row in c["documents"]]
            self._phase("Native", argv)
            base = self._start_http()
            web = dict(c["webPhase"])
            if frame_pin is not None:
                frame_pin.require_current()
                web["caseRunOptions"] = {**web_options, "viewportFrameSpecRef": frame_ref}
            web.update(kind="Root-preselected-authored-case-Web-phase-v1", operator="Root",
                automaticRetry=False, forcedKill=False, centralCurrentAdmissionProved=False,
                sourceHead=c["sourceHead"], sourceTree=c["sourceTree"],
                deadlineUnixMilliseconds=c["deadlineUnixMilliseconds"],
                cases=[dict(slot=row["slot"], originalKey=row["originalKey"],
                    url=base + row["route"] + "#" + (row["fragment"] if frame_pin is None else fragments[index]))
                    for index, row in enumerate(c["documents"])])
            web_ref = self._journal.publish("Web-configuration.json", encoded(web))
            ego_ref = c["egoCLIRef"]
            ego = PinnedFile.read(Path(ego_ref["path"]), ego_ref["sha256"])
            require(ego.ref() == ego_ref, "Exact Root-selected normal Ego CLI required")
            self._inputs.append(ego)
            module_url = (self._source / WEB_MODULE).as_uri()
            # Fixed script with literal-only selected config and actual built-in
            # TaskSpace/Page. No nominated source verifier/callback/phase script.
            script = ("const task = await taskSpace(" + json.dumps(web["space"]) + ");"
                "const page = task.page(" + json.dumps(web["page"]) + ");"
                "const {runKnownWebDocsAuthoredCaseCohort} = await import(" + json.dumps(module_url) + ");"
                "console.log(await runKnownWebDocsAuthoredCaseCohort(task,page," + json.dumps(web_ref) + "));")
            self._journal.publish("Web-invocation.mjs", script.encode("utf-8"))
            self._phase("Web", [str(ego.path), "nodejs"], script.encode("utf-8"))
            self._require_http_complete()
        except Exception as error:
            self._failure = repr(error)
            raise
        finally:
            primary_before_close = self._failure
            cleanup_failure = None
            try:
                self._close_http()
                # Request workers can fail while close is joining them. Only
                # their final joined state can validate a successful phase.
                self._require_http_complete()
            except Exception as error:
                self._cleanup.append(repr(error))
                cleanup_failure = error
                if self._failure is None:
                    self._failure = repr(error)
            try:
                self._journal.publish("completed-phase-audit.json", encoded(dict(
                kind="historical-canonical-Root-authored-case-phase-index", failure=self._failure,
                phases=[dict(name=name, actualRetainedChildPID=child.pid, exitCode=child.poll(), argv=argv)
                        for name, child, argv in self._completed],
                nativeAndEgoWereSequential=True, HTTP=self._http, HTTPFailures=self._http_errors,
                actualHTTPAddress=None if self._server is None else self._server.server_address,
                actualHTTPListenerClosed=self._server is None or self._server.socket.fileno() < 0,
                actualHTTPThreadStarted=self._thread_started,
                actualHTTPServerLoopEntered=self._server_loop_entered.is_set(),
                actualHTTPThreadJoined=self._thread is None or not self._thread.is_alive(),
                remainingOwnedHTTPConnections=len(self._connections), cleanupErrors=self._cleanup, centralCurrentAdmissionProved=False, liveAdmissionSerialized=False,
                futureFrameAdmissionReusable=False, wholePairedCohortQualified=False, **ORIGIN_GATES)))
            finally:
                self._journal.close()
            if cleanup_failure is not None and primary_before_close is None:
                raise cleanup_failure
        return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--configuration", type=Path, required=True)
    parser.add_argument("--configuration-sha256", required=True)
    args = parser.parse_args()
    return _Root(PinnedFile.read(args.configuration, args.configuration_sha256)).run()


if __name__ == "__main__":
    raise SystemExit(main())
