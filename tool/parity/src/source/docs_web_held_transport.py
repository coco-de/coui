"""Private Root-owned Web control connection; all replies are historical data.

Only this owner creates the socket, launches the fixed Ego program and retains
the actual connection/process. A kernel peer and hello PID correlate that
connection; they do not authenticate a Dart source, case or pair. In particular
the persistent Node service is not the retained CLI child or its descendant.
"""
from __future__ import annotations

import errno
import os
from pathlib import Path
import secrets
import socket
import stat
import struct
import subprocess
import sys
import threading
from typing import Any

from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Failure, Journal, LOCAL_PEERPID, ORIGIN_GATES, PinnedFile, SOL_LOCAL,
    Scope, closed, decode, encoded, git_epoch, process_identity, require,
    require_disjoint_output, sha,
)

_NAMESPACE = "docs-held-viewport-frame-control-v1"
_MAXIMUM = 16777216
_HOST = "tool/parity/src/web/ego_docs_held_case_host.mjs"
_BASE_KEYS = {"schemaVersion", "namespace", "runId", "nonce", "sourceHead", "sourceTree",
              "sequence", "operation", "slot", "originalKey"}
_OPERATIONS = {"acquire-next", "require-current", "capture-and-store", "finish-case", "whole-finish"}


class _HeldControlWire:
    """Bounded literal protocol only; never a constructor of live admission."""
    def __init__(self, connection: socket.socket, journal: Journal, deadline: Deadline,
                 binding: dict[str, Any]):
        self.connection, self.journal, self.deadline = connection, journal, deadline
        self.binding = closed(dict(binding), {"runId", "nonce", "sourceHead", "sourceTree"})
        self.sequence = 0
        self.buffer = bytearray()
        self.buffers: list[dict[str, Any]] = []
        self.last_raw = b""
        self.failure_reply = None
        self.peer_eof = False
        self._inflight = threading.Lock()
        self._hello_read = False
        self._hello_attempted = False

    def _retain(self, direction: str, raw: bytes) -> None:
        # Keep the whole actual read/write buffer before fallible publication.
        row = dict(direction=direction, raw=raw, ref=None, publicationError=None)
        self.buffers.append(row)
        try:
            row["ref"] = self.journal.publish(f"Web-held-wire-{len(self.buffers):06d}.bin", raw)
        except BaseException as error:
            row["publicationError"] = repr(error)
            raise

    def snapshot(self) -> list[dict[str, Any]]:
        return [dict(direction=row["direction"], bytes=len(row["raw"]), sha256=sha(row["raw"]),
                     ref=row["ref"], publicationError=row["publicationError"],
                     unpublishedRawHex=row["raw"].hex() if row["ref"] is None else None)
                for row in self.buffers]

    def _literal(self, sequence: int, operation: str, row: dict[str, Any] | None) -> dict[str, Any]:
        return dict(schemaVersion=1, namespace=_NAMESPACE, **self.binding,
                    sequence=sequence, operation=operation,
                    slot=None if row is None else row["slot"],
                    originalKey=None if row is None else row["originalKey"])

    def _receive(self, expected: dict[str, Any], hello: bool = False) -> dict[str, Any]:
        while b"\n" not in self.buffer:
            self.connection.settimeout(self.deadline.remaining())
            part = self.connection.recv(min(65536, _MAXIMUM - len(self.buffer) + 1))
            if not part:
                self.peer_eof = True
            require(part, "Web held control EOF before expected reply")
            self.buffer.extend(part)
            self._retain("received", part)
            at = self.buffer.find(b"\n")
            require((len(self.buffer) if at < 0 else at + 1) <= _MAXIMUM,
                    "Web held reply exceeds the fixed frame bound")
        line, _, rest = self.buffer.partition(b"\n")
        self.buffer = bytearray(rest)
        self.last_raw = bytes(line) + b"\n"
        value = closed(decode(self.last_raw), _BASE_KEYS | {"status", "result", *ORIGIN_GATES})
        require(type(value["schemaVersion"]) is int and type(value["sequence"]) is int and
                all(value[key] == expected[key] for key in _BASE_KEYS) and
                type(value["slot"]) is type(expected["slot"]) and
                all(value[key] is False for key in ORIGIN_GATES),
                "Web held reply correlation/false-authority fields changed")
        require(not self.buffer, "Unsolicited Web held reply bytes")
        require(type(value["status"]) is str and value["status"] in ({"ready"} if hello else {"ok", "error"}),
                "Closed Web held reply status required")
        if hello:
            result = closed(value["result"], {"nodePID"})
            require(type(result["nodePID"]) is int and result["nodePID"] > 0,
                    "Actual hello node PID correlation required")
        else:
            if value["status"] == "error":
                self.failure_reply = value
            require(value["status"] == "ok", "Web held peer reported an operation failure")
        return value

    def hello(self) -> dict[str, Any]:
        require(self._inflight.acquire(blocking=False), "Only one Web held request may be in flight")
        try:
            require(self.sequence == 0 and not self._hello_attempted, "Web held hello is one-shot")
            self._hello_attempted = True
            result = self._receive(self._literal(0, "hello", None), hello=True)
            self._hello_read = True
            return result
        finally:
            self._inflight.release()

    def exchange(self, operation: str, row: dict[str, Any] | None) -> dict[str, Any]:
        require(self._inflight.acquire(blocking=False), "Only one Web held request may be in flight")
        try:
            require(operation in _OPERATIONS and ((operation == "whole-finish") == (row is None)),
                    "Closed Web held operation/case shape required")
            require(self._hello_read, "Web held hello must precede commands")
            require(self.sequence < 351, "Whole70 Web held command bound exceeded")
            require(not self.buffer, "Unexpected pending Web held bytes")
            self.sequence += 1
            command = self._literal(self.sequence, operation, row)
            raw = encoded(command)
            require(len(raw) <= _MAXIMUM, "Web held command exceeds the fixed frame bound")
            self._retain("sent", raw)
            self.connection.settimeout(self.deadline.remaining())
            self.connection.sendall(raw)
            return self._receive(command)
        finally:
            self._inflight.release()

    def require_eof(self) -> None:
        require(not self.buffer, "Web held trailing frame bytes")
        self.connection.settimeout(self.deadline.remaining())
        tail = self.connection.recv(65536)
        if tail:
            self._retain("received", tail)
        else:
            self.peer_eof = True
        require(not tail, "Web held bytes after whole-finish reply")


class _OwnedWebSocket:
    def __init__(self, scope: Scope, deadline: Deadline, journal: Journal,
                 cancelled: threading.Event | None = None):
        self.scope, self.deadline, self.journal = scope, deadline, journal
        self._cancelled = threading.Event() if cancelled is None else cancelled
        self.directory = Path("/tmp").resolve() / ("cwh-" + secrets.token_hex(8))
        self.path = self.directory / "control.sock"
        self.listener: socket.socket | None = None
        self.directory_identity = self.socket_identity = None
        self._directory_reclaimed = False

    def _live(self) -> None:
        require(not self._cancelled.is_set(), "Owned Web socket startup was revoked")

    def open(self) -> None:
        self._live()
        self.scope.require_current()
        require(self.directory_identity is None, "Owned Web socket is one-shot")
        self.journal.publish("Web-held-socket-plan.json", encoded(dict(
            directory=str(self.directory), socketPath=str(self.path), ownerPID=os.getpid(),
            directoryMode="0o700", socketMode="0o600", allocated=False)))
        self._live()
        self.directory.mkdir(mode=0o700)
        info = self.directory.lstat()
        self.directory_identity = (info.st_dev, info.st_ino)
        self.require_current(socket_required=False)
        self._live()
        self.listener = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self._live()
        self.listener.bind(str(self.path))
        info = self.path.lstat()
        self.socket_identity = (info.st_dev, info.st_ino)
        self._live()
        os.chmod(self.path, 0o600)
        self.require_current()
        self._live()
        self.listener.listen(1)
        self.journal.publish("Web-held-socket-created.json", encoded(dict(
            directory=str(self.directory), socketPath=str(self.path), ownerPID=os.getpid(),
            directoryIdentity=list(self.directory_identity), socketIdentity=list(self.socket_identity))))
        self._live()

    def require_current(self, socket_required: bool = True) -> None:
        info = self.directory.lstat()
        require(stat.S_ISDIR(info.st_mode) and stat.S_IMODE(info.st_mode) == 0o700 and
                info.st_uid == os.geteuid() and (info.st_dev, info.st_ino) == self.directory_identity,
                "Owned Web socket directory identity changed")
        if socket_required:
            info = self.path.lstat()
            require(stat.S_ISSOCK(info.st_mode) and stat.S_IMODE(info.st_mode) == 0o600 and
                    info.st_uid == os.geteuid() and (info.st_dev, info.st_ino) == self.socket_identity,
                    "Owned Web socket path identity changed")

    def close(self) -> None:
        if self.listener is not None:
            self.listener.close()
        if self.directory_identity is not None and not self._directory_reclaimed:
            self.require_current(socket_required=False)
            if os.path.lexists(self.path):
                info = self.path.lstat()
                require(stat.S_ISSOCK(info.st_mode) and info.st_uid == os.geteuid() and
                        (info.st_dev, info.st_ino) == self.socket_identity,
                        "Owned Web socket path identity changed during cleanup")
                self.path.unlink()
            self.directory.rmdir()  # Never sweep an unexpected child or another directory.
            self._directory_reclaimed = True


def _peer_observation(connection: socket.socket, scope: Scope,
                      child: subprocess.Popen[bytes]) -> dict[str, Any]:
    require(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID is required")
    scope.require_current()
    require(child.poll() is None, "Retained Ego CLI ended before peer selection")
    raw = connection.getsockopt(SOL_LOCAL, LOCAL_PEERPID, struct.calcsize("i"))
    require(len(raw) == struct.calcsize("i"), "Actual Web peer PID size changed")
    peer = struct.unpack("i", raw)[0]
    require(peer > 0 and peer != scope.pid, "External actual Web peer required")
    birth = process_identity(peer)
    pgid, sid = os.getpgid(peer), os.getsid(peer)
    require(process_identity(peer) == birth and os.getpgid(peer) == pgid and os.getsid(peer) == sid,
            "Actual Web peer changed during observation")
    return dict(peerPID=peer, peerPGID=pgid, peerSID=sid, peerBirth=list(birth),
                retainedCLIPID=child.pid, peerEqualsCLI=peer == child.pid,
                peerAncestryToCLIRequired=False, **ORIGIN_GATES)


class _HeldWebCase:
    def __init__(self, owner: _WebHeldTransport, row: dict[str, Any]):
        self._owner, self._row = owner, row
        self._stage = "acquired"
        self._revoked = False

    @property
    def slot(self) -> int:
        return self._row["slot"]

    @property
    def original_key(self) -> str:
        return self._row["originalKey"]

    def require_current(self) -> dict[str, Any]:
        return self._owner._case_operation(self, "require-current")

    def capture_and_store(self) -> dict[str, Any]:
        return self._owner._case_operation(self, "capture-and-store")


class _WebHeldTransport:
    """Own local control, not the host's final application audit.

    After finish/close, the fixed Root caller must independently validate the
    host's actual phase-EOF failure/cleanup and Native EOF. A whole-finish reply
    and even CLI exit0 alone are not the combined run's qualification.
    """
    def __init__(self, *, scope: Scope, deadline: Deadline, journal: Journal,
                 ego_cli: PinnedFile, configuration: dict[str, Any], inputs: list[PinnedFile]):
        self._scope, self._deadline, self._journal, self._ego = scope, deadline, journal, ego_cli
        # These are the caller's actual small critical pins, not HTTP's full payload list.
        self._inputs = tuple(inputs)
        self._c = decode(encoded(configuration))
        c = self._c
        keys = {"kind", "operator", "automaticRetry", "forcedKill", "centralCurrentAdmissionProved",
            "sourceRoot", "sourceHead", "sourceTree", "deadlineUnixMilliseconds", "cleanupMilliseconds",
            "space", "page", "nativeQualificationRef", "caseRunOptions", "requiredInputs",
            "auditOutputDirectory", "cases", *ORIGIN_GATES}
        require(keys <= set(c) and set(c) <= keys | {"control"},
                "Fixed Web held phase selection fields required")
        require(c["kind"] == "Root-preselected-authored-case-held-Web-phase-v1" and c["operator"] == "Root" and
                c["automaticRetry"] is False and c["forcedKill"] is False and
                c["centralCurrentAdmissionProved"] is False and
                all(c[key] is False for key in ORIGIN_GATES) and
                type(c["deadlineUnixMilliseconds"]) is int and c["deadlineUnixMilliseconds"] == deadline.unix_ms and
                type(c["cleanupMilliseconds"]) is int and c["cleanupMilliseconds"] == deadline.cleanup_ms == 60000,
                "Explicit bounded non-authoritative Web held selection required")
        self._source = Path(c["sourceRoot"])
        require(self._source.is_absolute() and type(c["space"]) is int and c["space"] > 0 and
                type(c["page"]) is str and c["page"] and
                all(type(c[key]) is str and len(c[key]) == 40 and
                    all(char in "0123456789abcdef" for char in c[key]) for key in ["sourceHead", "sourceTree"]),
                "Literal fixed source/task/page selection required")
        require(type(c["cases"]) is list and len(c["cases"]) == 70 and
                [row["slot"] for row in c["cases"]] == list(range(20, 90)) and
                all(type(row["slot"]) is int and type(row["originalKey"]) is str and row["originalKey"] and
                    type(row["url"]) is str for row in c["cases"]) and
                len({row["originalKey"] for row in c["cases"]}) == 70 and
                len({row["url"] for row in c["cases"]}) == 70,
                "Fixed complete original70 Web roster required")
        for row in c["cases"]:
            closed(row, {"slot", "originalKey", "url"})
        self._rows = tuple(dict(slot=row["slot"], originalKey=row["originalKey"]) for row in c["cases"])
        run = c["caseRunOptions"]["rootJournalOptions"]["run"]
        self._run_id = run["runId"]
        require(type(self._run_id) is str and self._run_id and
                run["sourceHead"] == c["sourceHead"] and run["sourceTree"] == c["sourceTree"],
                "Original Web run and source epoch required")
        require(type(c["requiredInputs"]) is list and
                all(isinstance(pin, PinnedFile) for pin in self._inputs) and isinstance(ego_cli, PinnedFile),
                "Actual critical pinned files required")
        for ref in c["requiredInputs"]:
            closed(ref, {"path", "sha256", "bytes", "mode"})
            require(type(ref["path"]) is str and Path(ref["path"]).is_absolute() and
                    type(ref["sha256"]) is str and type(ref["bytes"]) is int and ref["bytes"] >= 0 and
                    type(ref["mode"]) is str, "Typed absolute Web critical ref required")
            require(any(pin.ref() == ref for pin in self._inputs), "Web critical input must be an actual caller pin")
        options = c["caseRunOptions"]
        logical = options.get("selectedLogicalSurface", False)
        require(type(logical) is bool and
                ("selectedRootRaster" not in options or type(options["selectedRootRaster"]) is bool) and
                options.get("selectedRootRaster", False) is not True,
                "Held Web capture selection must be exclusive exact booleans")
        if logical:
            require("viewportFrameSpecRef" not in options,
                    "Logical held Web mode cannot retain a viewport declaration")
        else:
            frame_ref = options.get("viewportFrameSpecRef")
            require(type(frame_ref) is dict and frame_ref in c["requiredInputs"],
                    "Held Web mode requires the directly pinned exclusive viewport declaration")
        require(any(pin.ref() == c["nativeQualificationRef"] for pin in self._inputs),
                "Actual Root native qualification input must be critically pinned")
        hosts = [pin for pin in self._inputs if pin.path == self._source / _HOST]
        require(len(hosts) == 1, "Actual fixed held host source must be critically pinned")
        self._host = hosts[0]
        control = c.get("control")
        if control is not None:
            closed(control, {"socketPath", "nonce", "namespace", "maximumFrameBytes"})
            require(control["socketPath"] is None and control["nonce"] is None and
                    control["namespace"] == _NAMESPACE and type(control["maximumFrameBytes"]) is int and
                    control["maximumFrameBytes"] == _MAXIMUM, "Disabled control cannot nominate a previous connection")
        self._cancelled = threading.Event()
        self._startup_done = threading.Event()
        self._startup_done.set()
        self._startup_thread: int | None = None
        self._close_done = threading.Event()
        self._closing_thread: int | None = None
        self._socket = _OwnedWebSocket(scope, deadline, journal, cancelled=self._cancelled)
        self._connection = self._child = self._wire = self._configuration = self._peer = None
        self._stdout = self._stderr = None
        self._stream_identities: dict[str, tuple[int, int]] = {}
        self._stream_refs: dict[str, Any] = {}
        self._state = "new"
        self._active: _HeldWebCase | None = None
        self._completed = 0
        self._lock = threading.RLock()
        self._busy = False
        self._first_cause: BaseException | None = None
        self._cleanup_errors: list[str] = []
        self._finished = False
        self._revoked = False
        self._terminated = False
        self._observations: list[dict[str, Any]] = []

    def _live(self) -> None:
        with self._lock:
            require(not self._revoked and self._first_cause is None and
                    self._state not in {"revoked", "closing", "closed"},
                    "Held Web transport was revoked")

    def _starting(self) -> None:
        with self._lock:
            require(self._state == "starting" and not self._revoked and self._first_cause is None,
                    "Held Web startup was revoked before resource acquisition")

    def _current(self, *, child_required: bool = True) -> None:
        self._live()
        self._scope.require_current()
        self._journal.require_current()
        self._deadline.remaining()
        for pin in (*self._inputs, self._ego):
            pin.require_current()
        require(git_epoch(self._source) == (self._c["sourceHead"], self._c["sourceTree"]),
                "Held Web source changed")
        if self._configuration is not None:
            self._configuration.require_current()
        if self._socket.socket_identity is not None:
            self._socket.require_current()
        if self._peer is not None:
            peer = self._peer
            require(list(process_identity(peer["peerPID"])) == peer["peerBirth"] and
                    os.getpgid(peer["peerPID"]) == peer["peerPGID"] and
                    os.getsid(peer["peerPID"]) == peer["peerSID"], "Retained actual Web peer changed")
        if child_required:
            require(self._child is not None and self._child.poll() is None,
                    "Actual Ego CLI ended before whole70 finish")
        self._live()

    def start(self) -> _WebHeldTransport:
        with self._lock:
            require(self._state == "new" and not self._revoked and self._first_cause is None,
                    "Web held transport start is one-shot")
            self._state = "starting"
            self._startup_thread = threading.get_ident()
            self._startup_done.clear()
        try:
            require(sys.platform == "darwin", "Actual Darwin Web held peer observation required")
            self._current(child_required=False)
            require_disjoint_output(self._socket.directory,
                [self._source, self._journal.path, *[pin.path for pin in self._inputs]])
            self._starting()
            self._socket.open()
            self._starting()
            nonce = secrets.token_hex(32)
            configuration = {**self._c, "control": dict(socketPath=str(self._socket.path), nonce=nonce,
                namespace=_NAMESPACE, maximumFrameBytes=_MAXIMUM)}
            ref = self._journal.publish("Web-held-configuration.json", encoded(configuration))
            self._configuration = PinnedFile.read(Path(ref["path"]), ref["sha256"])
            self._starting()
            script = self._program(ref)
            self._journal.publish("Web-held-invocation.mjs", script.encode())
            argv = [str(self._ego.path), "nodejs", "-e", script]
            self._journal.publish("Web-held-CLI-intent.json", encoded(dict(argv=argv, cwd=str(self._source),
                ownerPID=os.getpid(), sourceAuthenticated=False, pairEligible=False)))
            self._starting()
            for name in ["stdout", "stderr"]:
                self._starting()
                fd = os.open(self._journal.path / ("Web-held-CLI." + name),
                             os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW, 0o600)
                try:
                    info = os.fstat(fd)
                    stream = os.fdopen(fd, "wb")
                except BaseException:
                    os.close(fd)
                    raise
                self._stream_identities[name] = (info.st_dev, info.st_ino)
                setattr(self, "_" + name, stream)
                self._starting()
            self._starting()
            self._child = subprocess.Popen(argv, cwd=self._source, env=os.environ.copy(),
                stdin=subprocess.DEVNULL, stdout=self._stdout, stderr=self._stderr, start_new_session=False)
            # Retain even a launch that raced with revoke; close waits for this
            # startup frontier before collecting all actually acquired handles.
            self._starting()
            require(os.getpgid(self._child.pid) == self._scope.pgid and os.getsid(self._child.pid) == self._scope.sid,
                    "Actual retained Ego CLI must inherit the Root scope")
            self._journal.publish("Web-held-CLI-started.json", encoded(dict(pid=self._child.pid,
                pgid=os.getpgid(self._child.pid), sid=os.getsid(self._child.pid), argv=argv)))
            while True:
                self._current()
                self._socket.listener.settimeout(min(0.2, self._deadline.remaining()))
                try:
                    self._connection, _ = self._socket.listener.accept()
                    self._starting()
                    break
                except socket.timeout:
                    continue  # Wait on this one retained launch, never retry it.
            self._socket.listener.close()
            self._peer = _peer_observation(self._connection, self._scope, self._child)
            self._journal.publish("Web-held-actual-peer.json", encoded(self._peer))
            self._wire = _HeldControlWire(self._connection, self._journal, self._deadline,
                dict(runId=self._run_id, nonce=nonce, sourceHead=self._c["sourceHead"], sourceTree=self._c["sourceTree"]))
            hello = self._wire.hello()
            require(hello["result"]["nodePID"] == self._peer["peerPID"],
                    "Hello PID must match the actual kernel peer; correlation only")
            self._current()
            with self._lock:
                require(self._state == "starting" and not self._revoked and self._first_cause is None,
                        "Web held start was revoked before readiness")
                self._state = "ready"
            return self
        except BaseException as error:
            self._fail(error)
            raise
        finally:
            self._startup_done.set()

    def _program(self, configuration_ref: dict[str, Any]) -> str:
        return ("const task=await taskSpace(" + str(self._c["space"]) + ");"
            "const page=task.page(" + encoded(self._c["page"]).decode().strip() + ");"
            "const {runKnownWebDocsHeldCaseHost}=await import(" +
            encoded((self._source / _HOST).as_uri()).decode().strip() + ");"
            "console.log(await runKnownWebDocsHeldCaseHost(task,page," + encoded(configuration_ref).decode().strip() + "));")

    def _request(self, operation: str, row: dict[str, Any] | None) -> dict[str, Any]:
        try:
            self._current()
            reply = self._wire.exchange(operation, row)
            self._observations.append(reply)  # Data only, never a live owner reconstructed from JSON.
            self._current(child_required=operation != "whole-finish")
            return reply["result"]
        except BaseException as error:
            self._fail(error)
            raise

    def acquire_next(self) -> _HeldWebCase:
        with self._lock:
            require(self._state == "ready" and self._active is None and not self._busy and self._completed < 70,
                    "One next actual Web case can be acquired")
            self._busy = True
            self._state = "acquiring"
            row = self._rows[self._completed]
        try:
            self._request("acquire-next", row)
            with self._lock:
                require(self._state == "acquiring", "Web acquisition was revoked")
                held = _HeldWebCase(self, row)
                self._active, self._state = held, "held"
                return held
        finally:
            with self._lock:
                self._busy = False

    def _case_operation(self, held: _HeldWebCase, operation: str) -> dict[str, Any]:
        with self._lock:
            require(self._state == "held" and self._active is held and held._owner is self and
                    not held._revoked and not self._busy, "Actual held Web case identity is not current")
            stage = held._stage
            target = ({"acquired": "prechecked", "captured": "postchecked"}.get(stage)
                      if operation == "require-current" else "captured" if stage == "prechecked" else None)
            require(target is not None and operation in {"require-current", "capture-and-store"},
                    "Held Web capture requires its original pre/post order")
            self._busy = True
        try:
            result = self._request(operation, held._row)
            with self._lock:
                require(self._state == "held" and self._active is held and not held._revoked,
                        "Held Web case was revoked during the operation")
                held._stage = target
                return result
        finally:
            with self._lock:
                self._busy = False

    def finish_case(self, held: _HeldWebCase) -> dict[str, Any]:
        with self._lock:
            require(self._state == "held" and self._active is held and held._owner is self and
                    not held._revoked and held._stage == "postchecked" and not self._busy,
                    "Only the actual fully checked Web case can finish")
            # Synchronously revoke before any fallible check, transport or cleanup IO.
            held._revoked = True
            self._active, self._state, self._busy = None, "releasing", True
        try:
            result = self._request("finish-case", held._row)
            with self._lock:
                require(self._state == "releasing", "Web release was revoked")
                held._stage = "finished"
                self._completed += 1
                self._state = "ready"
            return result
        finally:
            with self._lock:
                self._busy = False

    def finish(self) -> dict[str, Any]:
        with self._lock:
            require(self._state == "ready" and self._active is None and not self._busy and
                    self._completed == 70 and self._wire.sequence == 350,
                    "Only whole70 actual held Web cases can finish")
            self._state, self._busy = "finishing", True
        try:
            self._request("whole-finish", None)
            self._wire.require_eof()
            self._child.wait(timeout=self._deadline.remaining())
            require(self._child.returncode == 0, "Actual whole70 Ego CLI EOF failed")
            self._current(child_required=False)
            with self._lock:
                require(self._state == "finishing" and not self._revoked and self._first_cause is None,
                        "Web held finish was revoked before completion")
                self._finished = True
                self._state = "finished"
            return self.audit()
        except BaseException as error:
            self._fail(error)
            raise
        finally:
            with self._lock:
                self._busy = False

    def _fail(self, cause: BaseException) -> None:
        try:
            self.close(cause)
        except BaseException:
            pass  # close retains cleanup errors; the original primary must escape.

    def revoke(self, cause: BaseException | None = None) -> None:
        """Retire synchronously and signal peer EOF; no wait, journal or file IO.

        The Native failure notifier can call this before its own driver drains.
        Both producers then clean up within the same already-started deadline.
        """
        with self._lock:
            if cause is not None and self._first_cause is None:
                self._first_cause = cause
            if self._revoked:
                return
            if self._first_cause is None and not self._finished:
                self._first_cause = Failure("Held Web transport revoked before whole70 actual EOF")
            self._revoked = True
            self._cancelled.set()
            if self._active is not None:
                self._active._revoked = True
            self._active = None
            if self._state not in {"closing", "closed"}:
                self._state = "revoked"
            self._deadline.begin_close()
        self._signal_eof()

    def _signal_eof(self) -> None:
        # Reconciliation is also used after an in-flight accept has registered
        # a socket that did not yet exist at the first nonblocking revoke.
        def record(error):
            self._cleanup_errors.append(repr(error))
            if self._first_cause is None:
                self._first_cause = error
        if self._connection is not None:
            try:
                self._connection.shutdown(socket.SHUT_RDWR)
            except OSError as error:
                if error.errno not in {errno.EBADF, errno.ENOTCONN}:
                    record(error)
            finally:
                try:
                    self._connection.close()
                except OSError as error:
                    record(error)
        if self._socket.listener is not None:
            try:
                self._socket.listener.close()
            except OSError as error:
                record(error)

    def close(self, cause: BaseException | None = None) -> None:
        current_thread = threading.get_ident()
        wait_for_closer = False
        late_start_cleanup = False
        with self._lock:
            if self._state == "closed":
                # A timed-out external close must not orphan a handle whose OS
                # acquisition only now returned to the original startup thread.
                late_start_cleanup = (self._startup_thread == current_thread and
                                      not self._startup_done.is_set())
                if not late_start_cleanup:
                    if cause is None and self._first_cause is not None:
                        raise self._first_cause
                    return
            if self._state == "closing":
                if current_thread in {self._closing_thread, self._startup_thread}:
                    return  # The external closer waits for startup's finally.
                wait_for_closer = True
            if cause is not None and self._first_cause is None:
                self._first_cause = cause
            incomplete = cause is None and not self._finished
            if incomplete and self._first_cause is None:
                self._first_cause = Failure("Held Web transport closed before whole70 actual EOF")
            if not wait_for_closer:
                self._state = "closing"
                self._closing_thread = current_thread
                self._close_done.clear()
        self.revoke(cause)
        def record_cleanup(error):
            self._cleanup_errors.append(repr(error))
            if self._first_cause is None:
                self._first_cause = error
        def cleanup(action):
            try:
                action()
            except BaseException as error:
                record_cleanup(error)
        if wait_for_closer:
            cleanup(lambda: require(self._close_done.wait(timeout=self._deadline.remaining(True)),
                                    "Existing Web transport close did not settle"))
            if cause is None and self._first_cause is not None:
                raise self._first_cause
            return
        if self._startup_thread != current_thread and not self._startup_done.is_set():
            cleanup(lambda: require(self._startup_done.wait(timeout=self._deadline.remaining(True)),
                                    "In-flight Web startup did not settle within cleanup"))
        self._signal_eof()
        if self._child is not None:
            try:
                if self._child.poll() is None:
                    try:
                        self._child.wait(timeout=self._deadline.remaining(True) / 2)
                    except (subprocess.TimeoutExpired, Failure):
                        self._terminated = True
                        self._child.terminate()  # Only the retained CLI, never the persistent Node PID.
                        try:
                            remaining = self._deadline.remaining(True)
                        except Failure:
                            remaining = 0  # Nonblocking reap, never a fresh cleanup window.
                        self._child.wait(timeout=remaining)
            except BaseException as error:
                record_cleanup(error)
        cleanup(self._socket.close)
        for name, stream in [("stdout", self._stdout), ("stderr", self._stderr)]:
            if stream is not None:
                try:
                    if stream.closed:
                        fd = os.open(self._journal.path / ("Web-held-CLI." + name), os.O_RDONLY | os.O_NOFOLLOW)
                        try:
                            info = os.fstat(fd)
                            require((info.st_dev, info.st_ino) == self._stream_identities[name],
                                    "Retained Ego CLI output path identity changed")
                            os.fsync(fd)
                        finally:
                            os.close(fd)
                    else:
                        stream.flush(); os.fsync(stream.fileno())
                    selected = PinnedFile.read(self._journal.path / ("Web-held-CLI." + name))
                    require(selected.fingerprint[:2] == self._stream_identities[name],
                            "Retained Ego CLI output path identity changed")
                    self._stream_refs[name] = selected.ref()
                except BaseException as error:
                    record_cleanup(error)
                finally:
                    cleanup(stream.close)
        with self._lock:
            self._state = "closed"
        name = "Web-held-late-start-EOF.json" if late_start_cleanup else "Web-held-transport-EOF.json"
        cleanup(lambda: self._journal.publish(name, encoded(self.audit())))
        self._close_done.set()
        if cause is None:
            if self._first_cause is not None:
                raise self._first_cause
            require(not self._cleanup_errors, "Held Web owned resource cleanup failed")

    def audit(self) -> dict[str, Any]:
        return dict(kind="historical-owned-Web-held-transport", completedLocalWebCases=self._completed,
            whole70ActualCLIEnded=self._finished, actualCLIExitCode=None if self._child is None else self._child.poll(),
            retainedCLIPID=None if self._child is None else self._child.pid,
            actualPeer=self._peer, commandCount=0 if self._wire is None else self._wire.sequence,
            actualCLIOutputRefs=dict(self._stream_refs),
            primaryFailure=None if self._first_cause is None else repr(self._first_cause),
            cleanupErrors=list(self._cleanup_errors), retainedCLIOnlyTerminationAttempted=self._terminated,
            socketPath=str(self._socket.path), socketDirectory=str(self._socket.directory),
            socketPathAbsent=not os.path.lexists(self._socket.path),
            socketDirectoryAbsent=not os.path.lexists(self._socket.directory),
            actualConnectionClosed=self._connection is None or self._connection.fileno() < 0,
            actualListenerClosed=self._socket.listener is None or self._socket.listener.fileno() < 0,
            wireBuffers=[] if self._wire is None else self._wire.snapshot(),
            actualWirePeerEOF=False if self._wire is None else self._wire.peer_eof,
            historicalPeerFailureReply=None if self._wire is None else self._wire.failure_reply,
            historicalReplies=list(self._observations), centralCurrentAdmissionProved=False,
            liveAdmissionSerialized=False, **ORIGIN_GATES)

    def __enter__(self) -> _WebHeldTransport:
        return self.start()

    def __exit__(self, kind: Any, cause: BaseException | None, trace: Any) -> bool:
        self.close(cause)
        return False
