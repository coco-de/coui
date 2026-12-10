"""Private owned normal HTTP delivery; no renderer or admission authority.

The caller supplies its retained Scope, Deadline, Journal and actual input list.
Resource acquisition extends that same list, so the caller's phase-currentness
checks continue to include every actual resource path, including equal payloads.
The owner closes its listener, accepted sockets and joined request workers; the
caller retains its journal and aggregates cleanup errors in the same list.
"""
from __future__ import annotations

import dataclasses
import errno
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import os
from pathlib import Path
import socket
import threading
from typing import Any

from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Journal, PinnedFile, Scope, closed, encoded, require, sha,
)


class _OwnedDocsHTTP:
    def __init__(self, *, scope: Scope, deadline: Deadline, journal: Journal,
                 inputs: list[PinnedFile], cleanup_errors: list[str]):
        self._scope = scope
        self._deadline = deadline
        self._journal = journal
        self._inputs = inputs
        self._cleanup = cleanup_errors
        self._server = self._thread = None
        self._thread_started = False
        self._server_loop_entered = threading.Event()
        self._http = []
        self._http_errors = []
        self._connections = set()
        self._lock = threading.Lock()

    def start(self, resource_plan: list[dict[str, Any]], favicon_routes: list[str]) -> str:
        self._scope.require_current()
        resources = {}
        payloads = {}
        for item in resource_plan:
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
        owner = self
        body_files = {}
        def retain_body(sequence: int, body: bytes) -> dict[str, Any]:
            digest = sha(body)
            with owner._lock:
                owner._journal.require_current()
                stored = body_files.get(digest)
                if stored is None:
                    ref = owner._journal.publish(f"HTTP-{sequence:05d}.body", body)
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
                with owner._lock:
                    sequence = len(owner._http)
                    row = dict(sequence=sequence, method=getattr(self, "command", None),
                        route=getattr(self, "path", None),
                        rawRequestLineHex=getattr(self, "raw_requestline", b"").hex(),
                        protocolError=True, status=code, message=message,
                        responseFinished=False)
                    owner._http.append(row)
                    owner._http_errors.append(dict(kind="HTTP-protocol-error", sequence=sequence, status=code))
                body = (b"" if getattr(self, "command", None) == "HEAD" else
                    encoded(dict(kind="Root-owned-HTTP-protocol-error", status=code, message=message)))
                try:
                    row["retainedBodyRef"] = owner._journal.publish(f"HTTP-{sequence:05d}.body", body)
                    row.update(bodySha256=sha(body), bodyBytes=len(body))
                    owner._journal.publish(f"HTTP-{sequence:05d}-before.json", encoded(row))
                    self.send_response_only(code)
                    self.send_header("Content-Type", "application/json; charset=utf-8")
                    self.send_header("Content-Length", str(len(body)))
                    self.send_header("Connection", "close")
                    self.end_headers()
                    self.wfile.write(body)
                    self.wfile.flush(); row["responseFinished"] = True
                    owner._journal.publish(f"HTTP-{sequence:05d}-finished.json", encoded(row))
                except Exception as error:
                    owner._http_errors.append(repr(error))
                self.close_connection = True
            def do_GET(self) -> None:
                self._serve(False)
            def do_HEAD(self) -> None:
                self._serve(True)
            def _serve(self, head: bool) -> None:
                with owner._lock:
                    sequence = len(owner._http)
                    row = dict(sequence=sequence, method=self.command, route=self.path, responseFinished=False)
                    owner._http.append(row)
                try:
                    require(self.client_address[0] == "127.0.0.1", "Root HTTP accepts loopback only")
                    selected = resources.get(self.path)
                    favicon = self.path in favicon_routes
                    status = 204 if favicon else (200 if selected is not None else 404)
                    require(status != 404, "Unknown normal HTTP resource")
                    if selected is not None:
                        selected[0].require_current()
                    body = b"" if head or favicon else selected[0].raw
                    row.update(status=status, bodySha256=sha(body), bodyBytes=len(body),
                        originalResourceRef=None if selected is None else selected[0].ref())
                    row["retainedBodyRef"] = retain_body(sequence, body)
                    owner._journal.publish(f"HTTP-{sequence:05d}-before.json", encoded(row))
                    self.send_response(status)
                    self.send_header("Content-Type", "text/plain" if selected is None else selected[1])
                    self.send_header("Content-Length", str(0 if favicon else len(selected[0].raw)))
                    self.send_header("Cache-Control", "no-store")
                    self.send_header("Connection", "close")
                    self.end_headers(); self.wfile.write(body); self.wfile.flush()
                    row["responseFinished"] = True
                    owner._journal.publish(f"HTTP-{sequence:05d}-finished.json", encoded(row))
                except Exception as error:
                    owner._http_errors.append(repr(error))
                    self.close_connection = True
        class Server(ThreadingHTTPServer):
            daemon_threads = False
            block_on_close = True
            def get_request(self):
                connection, address = super().get_request()
                # Ownership begins immediately after accept, before any
                # fallible deadline/timeout setup. Never leave an untracked fd.
                with owner._lock:
                    owner._connections.add(connection)
                try:
                    connection.settimeout(min(30.0, owner._deadline.remaining()))
                    return connection, address
                except Exception as error:
                    owner._http_errors.append(dict(kind="owned-HTTP-accept-setup-failure", error=repr(error),
                        acceptedAddress=address, receivedHTTPBytesRead=False))
                    try:
                        owner._journal.publish("HTTP-accept-setup-failure.json", encoded(owner._http_errors[-1]))
                    except Exception as publication_error:
                        owner._http_errors.append(repr(publication_error))
                    finally:
                        connection.close()
                        with owner._lock:
                            owner._connections.discard(connection)
                    raise
            def close_request(self, connection):
                try:
                    super().close_request(connection)
                finally:
                    with owner._lock:
                        owner._connections.discard(connection)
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

    def require_complete(self) -> None:
        require(not self._http_errors and all(row["responseFinished"] for row in self._http),
                "Whole normal HTTP delivery/finish required")

    def close(self) -> None:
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

    def audit(self) -> dict[str, Any]:
        return dict(HTTP=self._http, HTTPFailures=self._http_errors,
            actualHTTPAddress=None if self._server is None else self._server.server_address,
            actualHTTPListenerClosed=self._server is None or self._server.socket.fileno() < 0,
            actualHTTPThreadStarted=self._thread_started,
            actualHTTPServerLoopEntered=self._server_loop_entered.is_set(),
            actualHTTPThreadJoined=self._thread is None or not self._thread.is_alive(),
            remainingOwnedHTTPConnections=len(self._connections), cleanupErrors=self._cleanup)
