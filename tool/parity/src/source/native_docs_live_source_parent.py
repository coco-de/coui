"""External Root for the opt-in Native LIVE10 parity entry.

Run *inside* the qualified canonical job scope. Its outer invoker owns wall-time
TERM/reclaim and the final process-scope EOF join. This program creates no second
session/supervisor and launches only the ordinary fixed Flutter test entry.

Darwin's public SDK sys/un.h defines SOL_LOCAL=0, LOCAL_PEERPID=0x002. The actual
AF_UNIX peer must share this retained canonical scope and descend from the live
Flutter process before Root sends open. Run IDs/JSON/PID nominations are data,
never substitutes for that syscall. No private Node handle or nonce fallback.

Python checks wire/file correlation only. The existing Dart full-book parser,
protected read/context seam and actual private controller validate the live
source. The optional authored-role helper compares the existing typed-JSON data
digest only; no Python source-capability validator is introduced. Every
published source/pair/measurement proof gate stays false.

Unit OS/IO checks do not establish a completed Native producer run.
"""

from __future__ import annotations

import argparse
import dataclasses
import hashlib
import json
import os
from pathlib import Path
import re
import signal
import socket
import stat
import struct
import subprocess
import sys
import time
from typing import Any, Callable
from enum import Enum
import uuid


NAMESPACE = "docs-live-source-control-v1"
PROFILE = "original-normal-variant-row-v1"
ENTRY = "test/parity/capture_docs_variant_row_live_authority.dart"
FULL_ROSTER = 280
SUPPORTED_ROSTER = 70
SOL_LOCAL = 0
LOCAL_PEERPID = 0x002
GATES = {"sourceAuthenticated": False, "pairEligible": False}

ORIGIN_NAMESPACE = "docs-native-source-origin-proof-v1"
ORIGIN_ENTRY = "test/parity/capture_docs_variant_row_source_origin.dart"
ROLE_PROFILE = "original-button-role-groups-v1"
ROLE_NAMESPACE = "docs-original-role-source-origin-control-v2"
ROLE_ENTRY = "test/parity/docs_original_button_roles_test.dart"
ROLE_GROUP_KIND = "original-docs-button-role-source-origin-group-v2"
ROLE_SOURCES_KIND = "historical-docs-original-role-source-origin-sources-v2"
ROLE_PROJECTION_KIND = "historical-docs-original-role-source-origin-group-v2"
ROLE_AUTHORED_NAMESPACE = "docs-original-role-authored-case-control-v1"
ORIGIN_GATES = dict.fromkeys([
    "sourceAuthenticated", "sharedCaseAuthenticated", "sharedFrameProved",
    "constraintCorrespondenceProved", "textScaleEquivalenceProved",
    "cropCorrespondenceProved", "wholePaintExtentProved", "pairEligible"], False)


class _RootProfile(Enum):
    live = "live"
    source_origin = "source-origin"
    authored_case = "authored-case"
    original_roles = "original-role-source-origin"


class Failure(RuntimeError):
    pass


def require(condition: bool, message: str) -> None:
    if not condition:
        raise Failure(message)


def closed(value: Any, keys: set[str]) -> dict[str, Any]:
    require(type(value) is dict and set(value) == keys, "Closed object changed")
    return value


def _pairs(rows: list[tuple[str, Any]]) -> dict[str, Any]:
    result: dict[str, Any] = {}
    for key, value in rows:
        require(key not in result, "Duplicate JSON object field")
        result[key] = value
    return result


def decode(raw: bytes) -> Any:
    def invalid(value: str) -> None:
        raise Failure("Nonfinite JSON value: " + value)
    return json.loads(raw.decode("utf-8"), object_pairs_hook=_pairs,
                      parse_constant=invalid)


def encoded(value: Any) -> bytes:
    return (json.dumps(value, ensure_ascii=False, allow_nan=False,
                       separators=(",", ":")) + "\n").encode("utf-8")


def sha(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


def _fingerprint(info: os.stat_result) -> tuple[int, ...]:
    return (info.st_dev, info.st_ino, info.st_mode, info.st_size,
            info.st_mtime_ns, info.st_ctime_ns)


@dataclasses.dataclass(frozen=True)
class PinnedFile:
    path: Path
    raw: bytes
    fingerprint: tuple[int, ...]

    @classmethod
    def read(cls, path: Path, expected_sha: str | None = None) -> PinnedFile:
        require(path.is_absolute(), "Absolute pinned file required")
        before = path.lstat()
        require(stat.S_ISREG(before.st_mode), "Pinned regular file required")
        fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
        try:
            require(_fingerprint(os.fstat(fd)) == _fingerprint(before),
                    "Pinned file identity changed")
            chunks = []
            while True:
                part = os.read(fd, 65536)
                if not part:
                    break
                chunks.append(part)
            raw = b"".join(chunks)
            require(_fingerprint(os.fstat(fd)) == _fingerprint(before),
                    "Pinned file changed while reading")
        finally:
            os.close(fd)
        require(_fingerprint(path.lstat()) == _fingerprint(before),
                "Pinned path changed while reading")
        require(expected_sha is None or sha(raw) == expected_sha,
                "Pinned byte hash changed")
        return cls(path, raw, _fingerprint(before))

    def require_current(self) -> None:
        current = self.read(self.path, sha(self.raw))
        require(current.fingerprint == self.fingerprint,
                "Pinned acquisition identity changed")

    def ref(self) -> dict[str, Any]:
        return dict(path=str(self.path), sha256=sha(self.raw), bytes=len(self.raw),
                    mode=oct(stat.S_IMODE(self.fingerprint[2])))


def _viewport_frame_spec(raw: bytes) -> dict[str, Any]:
    """The fixed Dart/Node declaration as data; no typed-JSON trust port."""
    value = closed(decode(raw), {"schemaVersion", "quantityId", "profile", "frame",
        "layoutPolicy", "coordinateSpace", "extent", *ORIGIN_GATES})
    frame = closed(value["frame"], {"x", "y", "width", "height", "pixelRatio"})
    require(type(value["schemaVersion"]) is int and value["schemaVersion"] == 1 and
            value["quantityId"] == "variant-row-whole-viewport-frame-v1" and
            value["profile"] == PROFILE and
            all(type(v) is int for v in frame.values()) and
            frame == dict(x=0, y=0, width=800, height=1200, pixelRatio=1) and
            value["layoutPolicy"] == "retain-original-normal-stage-and-host" and
            value["coordinateSpace"] == "actual-viewport-origin" and
            value["extent"] == "finite-viewport-only" and
            all(value[key] is False for key in ORIGIN_GATES),
            "Exact predeclared finite whole-viewport frame required")
    return value


def _viewport_frame_input(ref: Any) -> PinnedFile:
    ref = closed(ref, {"path", "sha256", "bytes", "mode"})
    require(type(ref["path"]) is str and Path(ref["path"]).is_absolute() and
            type(ref["bytes"]) is int and ref["bytes"] > 0,
            "Exact absolute viewport declaration ref required")
    pin = PinnedFile.read(Path(ref["path"]), ref["sha256"])
    require(pin.ref() == ref, "Viewport declaration input changed")
    _viewport_frame_spec(pin.raw)
    return pin


class Journal:
    """Exclusive fsync + exact readback; a failure never removes evidence."""

    def __init__(self, directory: Path):
        require(directory.is_absolute(), "Absolute Root output required")
        directory.mkdir(mode=0o700)  # Existing/replaced output is an error.
        self.path = directory
        self.identity = directory.lstat()
        require(stat.S_ISDIR(self.identity.st_mode), "Root directory required")
        self.fd = os.open(directory, os.O_RDONLY | os.O_DIRECTORY)
        try:
            self.require_current()
            parent_fd = os.open(directory.parent, os.O_RDONLY | os.O_DIRECTORY)
            try:
                os.fsync(parent_fd)
            finally:
                os.close(parent_fd)
        except Exception:
            os.close(self.fd)
            raise

    def require_current(self) -> None:
        actual = self.path.lstat()
        require(stat.S_ISDIR(actual.st_mode) and
                (actual.st_dev, actual.st_ino) ==
                (self.identity.st_dev, self.identity.st_ino),
                "Root output identity changed")

    def publish(self, name: str, raw: bytes) -> dict[str, Any]:
        require(re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]*", name) is not None,
                "Root publication requires one basename")
        self.require_current()
        fd = os.open(name, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
                     0o600, dir_fd=self.fd)
        try:
            view = memoryview(raw)
            while view:
                count = os.write(fd, view)
                require(count > 0, "Root publication made no progress")
                view = view[count:]
            os.fsync(fd)
        finally:
            os.close(fd)
        os.fsync(self.fd)  # A directory durability failure fails the operation.
        selected = PinnedFile.read(self.path / name, sha(raw))
        require(selected.raw == raw, "Root publication readback changed")
        self.require_current()
        return selected.ref()

    def close(self) -> None:
        os.close(self.fd)


def process_identity(pid: int) -> tuple[int, str]:
    raw = subprocess.check_output(
        ["/bin/ps", "-o", "ppid=,lstart=", "-p", str(pid)], text=True).strip()
    fields = raw.split(None, 1)
    require(len(fields) == 2, "Actual live process identity required")
    return int(fields[0]), fields[1]


@dataclasses.dataclass(frozen=True)
class Scope:
    pid: int
    pgid: int
    sid: int
    canonical_pid: int
    canonical_start: str
    job_directory: str

    @classmethod
    def capture(cls) -> Scope:
        require(sys.platform == "darwin", "Darwin native peer API required")
        directory = Path(os.environ.get("JOB_DIR", ""))
        require(directory.is_absolute() and directory.is_dir() and
                not directory.is_symlink(), "Actual canonical JOB_DIR required")
        ledger = PinnedFile.read(directory / "procs.tsv")
        pgid, sid = os.getpgid(0), os.getsid(0)
        matched = []
        for row in ledger.raw.decode().splitlines():
            fields = row.split("\t", 4)
            if len(fields) == 5 and fields[3] == "g" and fields[0] == str(pgid):
                pid = int(fields[0])
                _, birth = process_identity(pid)
                if (birth == fields[1].strip() and os.getpgid(pid) == pgid and
                        os.getsid(pid) == sid):
                    matched.append((pid, birth))
        require(len(matched) == 1, "Current canonical inner scope not retained")
        return cls(os.getpid(), pgid, sid, *matched[0], str(directory))

    def require_current(self) -> None:
        require(os.getpid() == self.pid and os.getpgid(0) == self.pgid and
                os.getsid(0) == self.sid, "Root canonical scope changed")
        require(process_identity(self.canonical_pid)[1] == self.canonical_start,
                "Retained canonical scope process changed")


def admit_peer(connection: socket.socket, scope: Scope,
               child: subprocess.Popen[bytes]) -> dict[str, Any]:
    require(sys.platform == "darwin", "Darwin LOCAL_PEERPID unavailable")
    scope.require_current()
    require(child.poll() is None, "Launched Flutter process already ended")
    raw = connection.getsockopt(SOL_LOCAL, LOCAL_PEERPID, struct.calcsize("i"))
    require(len(raw) == struct.calcsize("i"), "Actual peer PID size changed")
    peer = struct.unpack("i", raw)[0]
    require(peer > 0 and peer != scope.pid, "External actual peer required")
    birth = process_identity(peer)
    require(os.getpgid(peer) == scope.pgid and os.getsid(peer) == scope.sid,
            "Actual peer is outside the owned canonical PGID/SID")
    ancestors = []
    cursor = peer
    for _ in range(64):  # Bounded normal process ancestry, no pid-name guessing.
        parent, started = process_identity(cursor)
        ancestors.append(dict(pid=cursor, parent=parent, started=started))
        if cursor == child.pid:
            break
        require(parent > 1 and parent != cursor, "Peer has no owned launch ancestor")
        cursor = parent
    require(cursor == child.pid and child.poll() is None,
            "Actual peer is not a descendant of the retained SDK child")
    require(process_identity(peer) == birth and
            os.getpgid(peer) == scope.pgid and os.getsid(peer) == scope.sid,
            "Actual peer changed during admission")
    return dict(peerPID=peer, peerPGID=scope.pgid, peerSID=scope.sid,
                actualPeerBirth=birth[1], retainedSDKChildPID=child.pid,
                actualAncestry=ancestors,
                mechanism="Darwin public SOL_LOCAL/LOCAL_PEERPID")


class Deadline:
    def __init__(self, unix_milliseconds: int, cleanup_milliseconds: int):
        require(type(unix_milliseconds) is int and
                type(cleanup_milliseconds) is int and cleanup_milliseconds > 0,
                "Preselected absolute deadline and cleanup required")
        self.unix_ms = unix_milliseconds
        self.cleanup_ms = cleanup_milliseconds
        self.monotonic_end = time.monotonic() + (
            unix_milliseconds / 1000 - time.time())
        self.first_close_end: float | None = None
        self.remaining()

    def begin_close(self) -> None:
        if self.first_close_end is None:
            self.first_close_end = time.monotonic() + self.cleanup_ms / 1000

    def remaining(self, cleanup: bool = False) -> float:
        if cleanup:
            self.begin_close()
            end = min(self.first_close_end,
                      self.monotonic_end + self.cleanup_ms / 1000,
                      time.monotonic() + (self.unix_ms + self.cleanup_ms) / 1000
                      - time.time())
        else:
            end = min(self.monotonic_end,
                      time.monotonic() + self.unix_ms / 1000 - time.time())
        left = end - time.monotonic()
        require(left > 0, "Preselected Root deadline exhausted")
        return left


class Wire:
    def __init__(self, connection: socket.socket, journal: Journal,
                 deadline: Deadline, run_id: str, maximum_frame_bytes: int,
                 namespace: str = NAMESPACE):
        require(type(maximum_frame_bytes) is int and maximum_frame_bytes > 0,
                "Root-selected positive frame bound required")
        require(namespace in {NAMESPACE, ROLE_NAMESPACE}, "Fixed Native wire profile required")
        self.namespace = namespace
        self.connection, self.journal, self.deadline = connection, journal, deadline
        self.run_id, self.maximum = run_id, maximum_frame_bytes
        self.buffer = bytearray()
        self.sequence = self.command_sequence = 0
        self.last_raw = b""
        self.close_attempted = False
        self.commands: list[dict[str, Any]] = []

    def receive(self, cleanup: bool = False, *, expected_namespace: str | None = None
                ) -> tuple[dict[str, Any], bytes]:
        self.deadline.remaining(cleanup)
        while b"\n" not in self.buffer:
            self.connection.settimeout(self.deadline.remaining(cleanup))
            part = self.connection.recv(min(65536, self.maximum - len(self.buffer) + 1))
            require(part, "Native control EOF before an expected event")
            self.buffer.extend(part)
            newline = self.buffer.find(b"\n")
            require((len(self.buffer) if newline < 0 else newline + 1) <= self.maximum,
                    "Native event exceeds preselected frame bound")
        line, _, rest = self.buffer.partition(b"\n")
        self.buffer = bytearray(rest)
        self.last_raw = bytes(line) + b"\n"  # Retain before any fallible journal IO.
        self.journal.publish(f"wire-{self.sequence:06d}.bin", self.last_raw)
        self.sequence += 1
        event = closed(decode(self.last_raw),
                       {"namespace", "event", "runId", "originalKey", "slot", "payload"})
        require(expected_namespace in {None, ROLE_AUTHORED_NAMESPACE} and
                (expected_namespace is None or self.namespace == ROLE_NAMESPACE),
                "Fixed same-socket authored reply selection required")
        selected_namespace = self.namespace if expected_namespace is None else expected_namespace
        require((event["namespace"] == selected_namespace or
                 expected_namespace == ROLE_AUTHORED_NAMESPACE and
                 event["namespace"] == self.namespace and event["event"] == "error") and
                event["runId"] == self.run_id,
                "Foreign live Native channel correlation")
        return event, self.last_raw

    def send(self, operation: str, row: dict[str, Any] | None = None) -> None:
        operations = ({"open", "start-group", "accept-group", "query-origin",
                       "require-current", "finish-group", "abort-group", "close"}
                      if self.namespace == ROLE_NAMESPACE else
                      {"open", "start-case", "accept", "abort", "close"})
        require(operation in operations, "Closed command operation required")
        run_level = operation in {"open", "close"}
        require(run_level == (row is None), "Command case/null shape changed")
        value = dict(namespace=self.namespace, operation=operation, runId=self.run_id,
                     originalKey=None if row is None else row["originalKey"],
                     slot=None if row is None else row["slot"])
        self._send(value, operation)

    def send_authored_case(self, operation: str, row: dict[str, Any]) -> None:
        require(self.namespace == ROLE_NAMESPACE and
                operation in {"query-authored-case", "require-case-current"},
                "Closed original authored-role operation required")
        value = dict(schemaVersion=1, namespace=ROLE_AUTHORED_NAMESPACE,
                     operation=operation, runId=self.run_id,
                     originalKey=row["originalKey"], slot=row["slot"])
        self._send(value, operation)

    def _send(self, value: dict[str, Any], operation: str) -> None:
        raw = encoded(value)
        self.commands.append(value)
        if operation == "close":
            require(not self.close_attempted, "Root close is one-shot")
            self.close_attempted = True
            self.deadline.begin_close()
            # Revoke even when storage has failed; acceptance never bypasses IO.
            error = None
            try:
                self.journal.publish(f"command-{self.command_sequence:06d}.json", raw)
            except Exception as cause:
                error = cause
            self.connection.settimeout(self.deadline.remaining(True))
            self.connection.sendall(raw)
            if error is not None:
                raise error
        else:
            self.journal.publish(f"command-{self.command_sequence:06d}.json", raw)
            self.connection.settimeout(self.deadline.remaining())
            self.connection.sendall(raw)
        self.command_sequence += 1


def roster(manifest: Any, book: Any) -> list[dict[str, Any]]:
    entries, cases = manifest["entries"], book["cases"]
    requests = book["originalRequestBook"]["requests"]
    require(type(entries) is list and len(entries) == len(cases) ==
            len(requests) == FULL_ROSTER, "Whole original 280-row roster required")
    result = []
    for ordinal, (entry, case, request) in enumerate(zip(entries, cases, requests)):
        require(type(entry["key"]) is str and entry["key"] and
                case["key"] == entry["key"] and
                case["originalDescriptor"] == entry and request["descriptor"] == entry,
                "Original full descriptors/order changed")
        require(type(case["supportsBody"]) is bool, "Original support declaration required")
        result.append(dict(originalKey=entry["key"], slot=ordinal,
                           supported=case["supportsBody"]))
    require(len({row["originalKey"] for row in result}) == FULL_ROSTER and
            sum(row["supported"] for row in result) == SUPPORTED_ROSTER,
            "Unique original 280-row roster with 70 supported/210 unsupported required")
    return result



def original_role_roster(manifest: Any, cases: Any, groups: Any) -> list[dict[str, Any]]:
    """Validate actual pinned full inputs; never recompute Dart typed digests."""
    require(type(manifest) is dict and type(manifest.get("entries")) is list and
            len(manifest["entries"]) == 20430 and type(cases) is list and len(cases) == 90 and
            type(groups) is list and len(groups) == 90,
            "Pinned full 20430-entry manifest and original90 groups required")
    entries = {entry["key"]: entry for entry in manifest["entries"]}
    require(len(entries) == 20430, "Full manifest keys must remain unique")
    result = []
    keys = set()
    for slot, (case, group) in enumerate(zip(cases, groups)):
        closed(case, {"schemaVersion", "originalRequest", "originalScene", "roles"})
        request, scene, recipes = case["originalRequest"], case["originalScene"], case["roles"]
        require(type(case["schemaVersion"]) is int and case["schemaVersion"] == 1,
                "Original role case schema required")
        descriptor = request["descriptor"]
        key = descriptor["key"]
        require(key not in keys and descriptor == entries.get(key) and
                descriptor["component"] == "button" and type(recipes) is list and
                len(recipes) == (6 if scene["tag"] == "SizeSpec" else 1) and
                scene["tag"] in {"SizeSpec", "Card", "VariantRow"},
                "Original role descriptor/source roster changed")
        keys.add(key)
        closed(group, {"schemaVersion", "kind", "profile", "slot", "originalKey", "roles", *ORIGIN_GATES})
        require(group["schemaVersion"] == 2 and group["kind"] == ROLE_GROUP_KIND and
                group["profile"] == ROLE_PROFILE and type(group["slot"]) is int and
                group["slot"] == slot and group["originalKey"] == key and
                type(group["roles"]) is list and len(group["roles"]) == len(recipes) and
                all(group[gate] is False for gate in ORIGIN_GATES),
                "Root-preselected original role group changed")
        for role_slot, (recipe, role) in enumerate(zip(recipes, group["roles"])):
            closed(role, {"roleSlot", "sourceRole", "requestSha256", "declarationSha256"})
            require(type(role["roleSlot"]) is int and role["roleSlot"] == role_slot and
                    role["sourceRole"] == recipe["sourceRole"] and
                    role["requestSha256"] == recipe["requestSha256"] and
                    re.fullmatch(r"[a-f0-9]{64}", role["declarationSha256"]) is not None,
                    "Exact original role order and request hashes required")
        result.append(dict(originalKey=key, slot=slot, supported=True, group=group))
    require(sum(len(row["group"]["roles"]) for row in result) == 140,
            "All original140 role slots required")
    return result


class _NativeOriginalRoleOriginArchive:
    """Historical data held by the canonical admitted Wire, never a verifier."""
    def __init__(self, wire: Wire, journal: Journal, cases: list[Any], rows: list[Any], *,
                 authored_book_pin: PinnedFile | None = None,
                 authored_journal: Journal | None = None):
        require(type(wire) is Wire and wire.namespace == ROLE_NAMESPACE and
                type(journal) is Journal, "Canonical original-role Wire/store required")
        self.wire, self.journal, self.cases, self.rows = wire, journal, cases, rows
        self.progress = [dict(originalKey=row["originalKey"], slot=row["slot"],
            sources={}, projections={}, retirementRef=None, failure=None) for row in rows]
        self.failure = None
        self.pins = []
        self.pins_by_slot = {row["slot"]: [] for row in rows}
        self.sources_by_slot = {}
        self.projections_by_slot = {}
        self.validated_projections = {row["slot"]: set() for row in rows}
        self.raw_literals = {}
        require((authored_book_pin is None) == (authored_journal is None),
                "Original authored input and separate archive must match")
        self.authored_book_pin = authored_book_pin
        self.authored_journal = authored_journal
        self.authored_book = None
        self.authored_progress = None
        self.authored_raw_literals = {}
        self.authored_validated = {row["slot"]: set() for row in rows}
        if authored_book_pin is not None:
            from tool.parity.src.source.native_docs_original_role_authored_data import validate_book
            require(type(authored_book_pin) is PinnedFile and type(authored_journal) is Journal,
                    "Canonical pinned authored input/store required")
            authored_book_pin.require_current()
            self.authored_book = validate_book(decode(authored_book_pin.raw), cases, rows)
            self.authored_progress = [dict(originalKey=row["originalKey"], slot=row["slot"],
                queryRef=None, currentRef=None, queryWireRef=None, currentWireRef=None,
                failure=None) for row in rows]

    def snapshot(self) -> dict[str, Any]:
        return dict(schemaVersion=2, profile=ROLE_PROFILE, originalGroupCount=90,
            originalRoleCount=140, groups=self.progress, failure=self.failure,
            completedRetirements=sum(row["retirementRef"] is not None for row in self.progress),
            wholePairedCohortQualified=False, **ORIGIN_GATES)

    def _save(self, name: str, raw: bytes, *, slot: int) -> dict[str, Any]:
        ref = self.journal.publish(name, raw)
        pin = PinnedFile.read(Path(ref["path"]), ref["sha256"])
        self.pins.append(pin)
        self.pins_by_slot[slot].append(pin)
        return ref

    def _header(self, value: Any, row: dict[str, Any], kind: str, extra: set[str]) -> dict[str, Any]:
        data = closed(value, {"schemaVersion", "kind", "profile", "runId", "slot",
            "originalKey", "platform", "roles", *extra, *ORIGIN_GATES})
        require(type(data["schemaVersion"]) is int and data["schemaVersion"] == 2 and data["kind"] == kind and
                data["profile"] == ROLE_PROFILE and data["runId"] == self.wire.run_id and
                type(data["slot"]) is int and data["slot"] == row["slot"] and
                data["originalKey"] == row["originalKey"] and data["platform"] == "flutter" and
                type(data["roles"]) is list and len(data["roles"]) == len(row["group"]["roles"]) and
                all(data[gate] is False for gate in ORIGIN_GATES),
                "Exact original role group envelope required")
        return data

    def retain_sources(self, row: dict[str, Any], event: dict[str, Any], name: str) -> dict[str, Any]:
        payload = event["payload"]
        require(type(payload) is dict and type(payload.get("sourcesLiteral")) is str,
                "Actual original-role sources literal required")
        literal = payload["sourcesLiteral"]
        self.raw_literals[(row["slot"], name)] = literal
        ref = self._save(f"sources-{row['slot']:03d}-{name}.json", literal.encode("utf-8"), slot=row["slot"])
        self.progress[row["slot"]]["sources"][name] = ref
        data = self._header(decode(literal.encode("utf-8")), row, ROLE_SOURCES_KIND, {"failure"})
        # Retain each available original literal before inspecting that role's
        # source record/history. A later malformed row preserves the prefix.
        for index, source in enumerate(data["roles"]):
            if type(source) is dict and type(source.get("sourceLiteral")) is str:
                self._save(f"source-{row['slot']:03d}-{index}-{name}.json",
                           source["sourceLiteral"].encode("utf-8"), slot=row["slot"])
            closed(source, {"roleSlot", "sourceRole", "requestSha256", "declarationSha256",
                           "status", "sourceLiteral", "history", "failure"})
            role = row["group"]["roles"][index]
            require(type(source["roleSlot"]) is int and
                    all(source[key] == value for key, value in role.items()),
                    "Original role tuple changed in sources")
            require(source["status"] in {"not-attempted", "registered", "completed", "pending", "accepted", "failed"},
                    "Unknown role source status")
            history = source["history"]
            if history is not None:
                require(type(history) is dict and history["runId"] == self.wire.run_id and
                        history["key"] == row["originalKey"] and history["sourceRole"] == role["sourceRole"] and
                        history["platform"] == "flutter" and history["requestValueSha256"] == role["requestSha256"] and
                        history["declarationSha256"] == role["declarationSha256"] and
                        (history["sourceLiteral"] is None or history["sourceLiteral"] == source["sourceLiteral"]) and
                        all(history[gate] is False for gate in ORIGIN_GATES),
                        "Exact role transaction history required")
            if source["status"] in {"pending", "accepted"}:
                require(type(source["sourceLiteral"]) is str and history is not None and
                        history["status"] == source["status"] and source["failure"] is None,
                        "Completed original role transaction missing")
            if source["status"] == "not-attempted":
                require(source["sourceLiteral"] is None and history is None and source["failure"] is None,
                        "Unattempted role cannot contain a source")
        expect_event(event, name, row)
        closed(payload, {"sourcesLiteral", "complete", "normalOwnersRetired", *ORIGIN_GATES})
        require(all(payload[gate] is False for gate in ORIGIN_GATES), "Source transport promoted proof gates")
        if name == "pending":
            require(payload["complete"] is False and payload["normalOwnersRetired"] is False and
                    all(source["status"] == "pending" for source in data["roles"]) and data["failure"] is None,
                    "Full original pending group required")
        if name in {"accepted", "finish-ready", "group-closed"}:
            require(payload["complete"] is True and
                    payload["normalOwnersRetired"] is (name == "group-closed") and
                    all(source["status"] == "accepted" for source in data["roles"]) and data["failure"] is None,
                    "Full accepted group or actual owner retirement missing")
        previous = self.sources_by_slot.get(row["slot"])
        if previous is not None:
            require([source["sourceLiteral"] for source in data["roles"]] ==
                    [source["sourceLiteral"] for source in previous["roles"]],
                    "A role source literal changed after its first publication")
        self.sources_by_slot[row["slot"]] = data
        if name == "group-closed": self.progress[row["slot"]]["retirementRef"] = ref
        return data

    def retain_projection(self, row: dict[str, Any], event: dict[str, Any], name: str) -> dict[str, Any]:
        payload = event["payload"]
        require(type(payload) is dict and type(payload.get("projectionLiteral")) is str,
                "Actual original-role projection literal required")
        literal = payload["projectionLiteral"]
        self.raw_literals[(row["slot"], name)] = literal
        ref = self._save(f"projection-{row['slot']:03d}-{name}.json", literal.encode("utf-8"), slot=row["slot"])
        self.progress[row["slot"]]["projections"][name] = ref
        data = self._header(decode(literal.encode("utf-8")), row, ROLE_PROJECTION_KIND, {"scope"})
        require(data["scope"] == "accepted-source-origin-only", "Source-only scope required")
        source_group = self.sources_by_slot.get(row["slot"])
        require(source_group is not None and source_group["failure"] is None and
                all(source["status"] == "accepted" for source in source_group["roles"]),
                "Validated complete accepted sources required before projection")
        sources = source_group["roles"]
        dependencies = self.cases[row["slot"]]["originalRequest"]["dependencies"]
        order = list(dependencies)
        for index, value in enumerate(data["roles"]):
            role, source = row["group"]["roles"][index], sources[index]
            closed(value, {"roleSlot", "sourceRole", "requestSha256", "sourceSha256", "fields"})
            require(type(value["roleSlot"]) is int and
                    all(value[key] == role[key] for key in ["roleSlot", "sourceRole", "requestSha256"]) and
                    value["sourceSha256"] == source["history"]["sourceRecordValueSha256"],
                    "Exact accepted original role source hash required")
            actual = decode(source["sourceLiteral"].encode("utf-8"))["observation"]
            fields = value["fields"]
            require(len(order) == 17 and type(fields) is list and len(fields) == 17 and
                    [field["field"] for field in fields] == order and
                    [field["field"] for field in actual["fields"]] == order,
                    "All17 original role fields must remain ordered")
            originals = {field["field"]: field for field in actual["fields"]}
            def observed(field: str, visited: set[str] | None = None) -> bool:
                visited = set() if visited is None else visited
                if field in visited: return True
                visited.add(field)
                return originals[field]["status"] == "observed" and all(
                    observed(dependency, visited) for dependency in dependencies[field])
            for field in fields:
                closed(field, {"field", "sourceStatus", "dependencies", "rejectionReason"})
                key = field["field"]
                require(field["sourceStatus"] == originals[key]["status"] and
                        field["sourceStatus"] in {"observed", "verifiedAbsent", "unproved"} and
                        field["dependencies"] == [name for name in order if name in dependencies[key]] and
                        ((field["rejectionReason"] is None) == observed(key)) and
                        (field["rejectionReason"] is None or type(field["rejectionReason"]) is str and field["rejectionReason"]),
                        "Original role field/dependency disposition changed")
            require(actual["localEvidence"]["frameId"] is None and
                    actual["localEvidence"]["sourceProofId"] is None,
                    "Original role origin cannot invent portable source/frame identity")
        expect_event(event, name, row)
        closed(payload, {"projectionLiteral", *ORIGIN_GATES})
        require(all(payload[gate] is False for gate in ORIGIN_GATES), "Projection transport promoted proof gates")
        previous = self.projections_by_slot.get(row["slot"])
        require(previous is None or previous == data, "Current guard changed accepted dispositions")
        self.projections_by_slot[row["slot"]] = data
        self.validated_projections[row["slot"]].add(name)
        return data

    def require_release(self, row: dict[str, Any]) -> None:
        self._require_source_release(row)
        if self.authored_book_pin is not None:
            require(self.authored_validated[row["slot"]] == {"query", "current"},
                    "Actual authored query/current required before group finish")
            self.authored_book_pin.require_current()
            self.authored_journal.require_current()

    def _require_source_release(self, row: dict[str, Any]) -> None:
        require("origin-projection" in self.validated_projections[row["slot"]] and
                "current" in self.validated_projections[row["slot"]],
                "Post-origin currentness required before group finish")
        for pin in self.pins_by_slot[row["slot"]]: pin.require_current()

    def require_complete(self) -> None:
        require(self.failure is None and len(self.progress) == 90 and
                all(row["retirementRef"] is not None for row in self.progress),
                "Whole original90 scene groups must actually retire")
        for pin in self.pins: pin.require_current()
        if self.authored_book_pin is not None:
            self.authored_book_pin.require_current()
            require(all(value == {"query", "current"} for value in self.authored_validated.values()),
                    "Whole original90 authored queries/currentness required")

    def fail(self, cause: BaseException) -> None:
        self.failure = self.failure or repr(cause)

    def authored_snapshot(self) -> dict[str, Any]:
        require(self.authored_book_pin is not None and self.authored_progress is not None,
                "Enriched original authored archive required")
        return dict(schemaVersion=1, namespace=ROLE_AUTHORED_NAMESPACE,
            profile="original-button-role-authored-cases-v1",
            inputRef=self.authored_book_pin.ref(), originalGroupCount=90, originalRoleCount=140,
            groups=self.authored_progress, failure=self.failure,
            completedQueries=sum("query" in value for value in self.authored_validated.values()),
            completedCurrentGuards=sum("current" in value for value in self.authored_validated.values()),
            completedRetirements=sum(self.authored_validated[row["slot"]] == {"query", "current"} and
                self.progress[row["slot"]]["retirementRef"] is not None for row in self.rows),
            wholePairedCohortQualified=False, **ORIGIN_GATES)

    def _save_authored(self, name: str, raw: bytes, *, slot: int) -> dict[str, Any]:
        ref = self.authored_journal.publish(name, raw)
        pin = PinnedFile.read(Path(ref["path"]), ref["sha256"])
        self.pins.append(pin)
        self.pins_by_slot[slot].append(pin)
        return ref

    def invoke_authored_case(self, row: dict[str, Any], phase: str) -> dict[str, Any]:
        require(self.authored_book_pin is not None and phase in {"query", "current"},
                "Fixed original authored phase required")
        progress = self.authored_progress[row["slot"]]
        try:
            self._require_source_release(row)
            self.authored_book_pin.require_current()
            self.authored_journal.require_current()
            require(phase not in self.authored_validated[row["slot"]] and
                    progress[phase + "WireRef"] is None and
                    (phase == "query" or "query" in self.authored_validated[row["slot"]]),
                    "One original authored query followed by actual current required")
            self.wire.send_authored_case(
                "query-authored-case" if phase == "query" else "require-case-current", row)
            event, raw = self.wire.receive(expected_namespace=ROLE_AUTHORED_NAMESPACE)
            progress[phase + "WireRef"] = self._save_authored(
                f"wire-{row['slot']:03d}-{phase}.bin", raw, slot=row["slot"])
            if event["namespace"] == ROLE_NAMESPACE:
                # Native failed currentness follows the existing source-error
                # packet. Keep it and its exact sources before failing this use.
                self.retain_sources(row, event, "error")
                raise Failure("Actual original authored current operation failed")
            payload = event["payload"]
            require(type(payload) is dict and type(payload.get("authoredCaseLiteral")) is str,
                    "Actual raw original authored group required")
            literal = payload["authoredCaseLiteral"]
            self.authored_raw_literals[(row["slot"], phase)] = literal
            progress[phase + "Ref"] = self._save_authored(
                f"group-{row['slot']:03d}-{phase}.json", literal.encode("utf-8"), slot=row["slot"])
            data = decode(literal.encode("utf-8"))
            # Save each available actual role literal before tuple/model checks.
            if type(data) is dict and type(data.get("roles")) is list:
                for index, result in enumerate(data["roles"]):
                    if type(result) is dict and type(result.get("projectionLiteral")) is str:
                        self._save_authored(f"role-{row['slot']:03d}-{index}-{phase}.json",
                            result["projectionLiteral"].encode("utf-8"), slot=row["slot"])
            expect_event(event, "authored-case-projection" if phase == "query" else "authored-case-current", row)
            closed(payload, {"authoredCaseLiteral", *ORIGIN_GATES})
            require(all(payload[gate] is False for gate in ORIGIN_GATES),
                    "Authored transport cannot promote proof gates")
            from tool.parity.src.source.native_docs_original_role_authored_data import validate_projection
            validate_projection(data, group=self.authored_book["groups"][row["slot"]],
                source_group=self.sources_by_slot[row["slot"]], run_id=self.wire.run_id)
            require(data["failure"] is None and all(result["status"] == "completed" for result in data["roles"]),
                    "Complete original authored group required")
            if phase == "current":
                require(literal == self.authored_raw_literals[(row["slot"], "query")],
                        "Authored current must retain the exact first query literal")
            self.authored_book_pin.require_current()
            self._require_source_release(row)
            self.authored_validated[row["slot"]].add(phase)
            return data
        except BaseException as error:
            progress["failure"] = progress["failure"] or repr(error)
            self.fail(error)
            raise


def expect_event(event: dict[str, Any], name: str,
                 row: dict[str, Any] | None) -> dict[str, Any]:
    require(event["event"] == name, "Unexpected Native control event")
    if row is not None:
        require(type(event["originalKey"]) is str and type(event["slot"]) is int,
                "Case event requires an actual key/integer ordinal")
    require(event["originalKey"] == (None if row is None else row["originalKey"]) and
            event["slot"] == (None if row is None else row["slot"]),
            "Native original ordinal/key changed")
    require(type(event["payload"]) is dict, "Native payload object required")
    return event["payload"]


def retain_pending(journal: Journal, event: dict[str, Any], row: dict[str, Any]
                   ) -> tuple[str, dict[str, Any]]:
    payload = event["payload"]
    require(type(payload) is dict and type(payload.get("sourceLiteral")) is str,
            "Actual retained Native source literal missing")
    literal = payload["sourceLiteral"]
    # Do not inspect context/history/status until the exact literal is durable.
    source_ref = journal.publish(f"source-{row['slot']:03d}.json", literal.encode("utf-8"))
    payload = expect_event(event, "pending", row)
    require(all(payload.get(gate) is False for gate in GATES),
            "Historical data cannot promote source/pair gates")
    require(all(payload.get(key) is None for key in
                ["historyFailure", "proposalFailure", "contextFailure", "abortFailure"])
            and payload.get("actorErrors") == [] and
            payload.get("normalOwnersRetired") is False,
            "Pending source/context operation failed")
    history = payload["localHistory"]
    require(history["status"] == "pending" and history["key"] == row["originalKey"]
            and history["platform"] == "flutter" and history["sourceLiteral"] == literal,
            "Pending historical correlation changed")
    require(type(payload["contextAudit"]) is dict and type(decode(literal.encode())) is dict,
            "Existing actual source/context data required")
    return literal, source_ref


def git_epoch(worktree: Path) -> tuple[str, str]:
    result = subprocess.check_output(
        ["/usr/bin/git", "rev-parse", "HEAD", "HEAD^{tree}"],
        cwd=worktree, text=True).splitlines()
    require(len(result) == 2 and not subprocess.check_output(
        ["/usr/bin/git", "status", "--porcelain", "--untracked-files=all"],
        cwd=worktree), "Clean pinned Native source epoch required")
    return result[0], result[1]


def require_disjoint_output(output: Path, protected_directories: list[Path]) -> None:
    """Mirror the preflight path relation; existing Dart guard remains final.

    The Native plan protects the *parent directories* of Root config/socket,
    not merely their file leaves. Resolve actual ancestors even before output
    allocation so a physical alias cannot hide the old parent/child overlap.
    """
    selected = output.resolve(strict=False)
    for directory in protected_directories:
        protected = directory.resolve(strict=True)
        require(not selected.is_relative_to(protected) and
                not protected.is_relative_to(selected),
                "Producer output overlaps a protected Root control directory")


def framework_eof(raw: bytes) -> dict[str, Any]:
    events = [decode(line) for line in raw.splitlines() if line.strip()]
    require(events and events[-1].get("type") == "done" and
            events[-1].get("success") is True and
            not any(event.get("type") == "error" for event in events),
            "Normal framework reporter EOF failed")
    starts: dict[int, dict[str, Any]] = {}
    completions: dict[int, dict[str, Any]] = {}
    for event in events:
        if event.get("type") == "testStart":
            test = event["test"]
            require(type(test) is dict and type(test.get("id")) is int and
                    test["id"] not in starts, "Unique actual test start required")
            starts[test["id"]] = test
        elif event.get("type") == "testDone":
            test_id = event.get("testID")
            require(type(test_id) is int and test_id in starts and
                    test_id not in completions and type(event.get("hidden")) is bool
                    and type(event.get("skipped")) is bool,
                    "Normal reporter completion/hidden/skipped fields required")
            completions[test_id] = event
    require(set(starts) == set(completions), "Every started framework test must finish")
    # package:test emits hidden on testDone, never on testStart.test.
    completed = [event for event in completions.values() if event["hidden"] is False]
    require(len(completed) == 1 and completed[0]["result"] == "success" and
            completed[0]["skipped"] is False,
            "One actual whole-roster framework driver must finish normally")
    return dict(frameworkDriverTests=1, reporterDone=events[-1])


class _NativeOriginArchive:
    """Root's historical IO, never an authenticator decoded from data.

    The fixed runner creates this only with its actual Wire after kernel peer
    admission. Tests can exercise data/FS framing but cannot grant that origin.
    """
    def __init__(self, wire: Wire, journal: Journal, book: dict[str, Any],
                 rows: list[dict[str, Any]]):
        require(type(wire) is Wire and type(journal) is Journal,
                "Known concrete Native Root wire/store required")
        self.wire, self.journal, self.book = wire, journal, book
        self.rows = [dict(**row, unsupportedReason=book["cases"][row["slot"]]["unsupportedReason"],
                         queryAttempted=False, rawProjectionRef=None,
                         proofRef=None, retirementRef=None, failure=None) for row in rows]
        self.next = self.revision = 0
        self.active: int | None = None
        self.last_literal: str | None = None
        self.failure: str | None = None
        self.pins: dict[str, PinnedFile] = {}
        self.accepted_pins: dict[str, tuple[PinnedFile, PinnedFile]] = {}
        self.ledger()

    def snapshot(self) -> dict[str, Any]:
        return dict(kind="historical-external-Native-origin-progress",
                    originalRoster=self.rows, originalRosterCount=FULL_ROSTER,
                    supportedOriginalRows=SUPPORTED_ROSTER, explicitUnsupportedRows=210,
                    activeSlot=self.active, completedRetirements=self.next,
                    failure=self.failure, retainedProjectionLiteral=self.last_literal,
                    wholePairedCohortQualified=False, **ORIGIN_GATES)

    def ledger(self) -> None:
        self.journal.publish(f"ledger-{self.revision:06d}.json", encoded(self.snapshot()))
        self.revision += 1

    def _pin(self, ref: dict[str, Any]) -> PinnedFile:
        closed(ref, {"path", "sha256", "bytes", "mode"})
        pin = PinnedFile.read(Path(ref["path"]), ref["sha256"])
        require(pin.ref() == ref, "Exact actual Native publication changed")
        return pin

    def persist_accepted_then_query(self, row: dict[str, Any], source_ref: dict[str, Any],
                                    actual_accepted_wire: bytes) -> dict[str, Any]:
        # Called only by the fixed run after actual receive/admission. Publishing
        # a collision or uncertain acknowledgment cannot invoke the Dart query.
        accepted_ref = self.wire.journal.publish(
            f"accepted-{row['slot']:03d}.json", actual_accepted_wire)
        return self.query_after_durable_accept(row, source_ref, accepted_ref)

    def query_after_durable_accept(self, row: dict[str, Any], source_ref: dict[str, Any],
                                   accepted_ref: dict[str, Any]) -> dict[str, Any]:
        supported = [value for value in self.rows if value["supported"]]
        require(self.failure is None and self.active is None and
                self.next < len(supported) and supported[self.next]["slot"] == row["slot"]
                and supported[self.next]["originalKey"] == row["originalKey"],
                "Original Native origin order/normal retirement changed")
        source_pin, accepted_pin = self._pin(source_ref), self._pin(accepted_ref)
        source_pin.require_current(); accepted_pin.require_current()
        self.accepted_pins[str(row["slot"])] = (source_pin, accepted_pin)
        accepted = decode(accepted_pin.raw)
        payload = expect_event(accepted, "accepted", row)
        require(accepted["namespace"] == NAMESPACE and accepted["runId"] == self.wire.run_id
                and payload["localHistory"]["status"] == "accepted"
                and payload["sourceLiteral"].encode("utf-8") == source_pin.raw
                and payload["normalOwnersRetired"] is False
                and all(payload.get(gate) is False and payload["localHistory"].get(gate) is False
                        for gate in ORIGIN_GATES),
                "Actual mounted accepted storage with all false gates required before origin query")
        progress = self.rows[row["slot"]]
        require(not progress["queryAttempted"], "Native origin query is one-shot")
        progress["queryAttempted"] = True
        self.active = row["slot"]
        query = dict(namespace=ORIGIN_NAMESPACE, operation="query-origin",
                     runId=self.wire.run_id, originalKey=row["originalKey"], slot=row["slot"])
        raw_query = encoded(query)
        self.wire.commands.append(query)  # Uncertain calls are never retried.
        try:
            self.wire.journal.publish(f"origin-query-{row['slot']:03d}.json", raw_query)
            self.wire.connection.settimeout(self.wire.deadline.remaining())
            self.wire.connection.sendall(raw_query)
            event, actual_wire = self.wire.receive()
            incoming = event["payload"]
            require(type(incoming) is dict and type(incoming.get("projectionLiteral")) is str,
                    "Exact actual Native projection literal missing")
            # Complete wire was already durable in Wire.receive. Retain the exact
            # inner literal before inspecting origin fields, status or any gates.
            self.last_literal = incoming["projectionLiteral"]
            progress["rawProjectionRef"] = self.journal.publish(
                f"raw-{row['slot']:03d}.json", self.last_literal.encode("utf-8"))
            payload = expect_event(event, "origin-projection", row)
            closed(payload, {"projectionLiteral", *ORIGIN_GATES})
            require(all(payload[key] is False for key in ORIGIN_GATES),
                    "Native projection transport cannot promote proof gates")
            projection = decode(self.last_literal.encode("utf-8"))
            self._validate_projection(projection, row, payload=decode(accepted_pin.raw)["payload"],
                                      source=decode(source_pin.raw))
            source_pin.require_current(); accepted_pin.require_current()
            proof = dict(schemaVersion=1, kind="Root-stored-historical-Native-source-origin",
                runId=self.wire.run_id, originalKey=row["originalKey"], slot=row["slot"],
                sourceRawRef=source_ref, acceptedStorageRef=accepted_ref,
                rawProjectionRef=progress["rawProjectionRef"],
                actualProjectionWireRef=PinnedFile.read(self.wire.journal.path /
                    f"wire-{self.wire.sequence - 1:06d}.bin", sha(actual_wire)).ref(), projection=projection,
                **ORIGIN_GATES)
            progress["proofRef"] = self.journal.publish(f"proof-{row['slot']:03d}.json", encoded(proof))
            self.pins[str(row["slot"])] = self._pin(progress["proofRef"])
            self.ledger()
            return progress["proofRef"]
        except Exception as error:
            self.failure = self.failure or repr(error)
            progress["failure"] = self.failure
            raise

    def _validate_projection(self, value: Any, row: dict[str, Any], *,
                             payload: dict[str, Any], source: dict[str, Any]) -> None:
        closed(value, {"schemaVersion", "kind", "namespace", "runId", "originalKey",
            "slot", "platform", "scope", "requestSha256", "sourceSha256", "fields", *ORIGIN_GATES})
        case = self.book["cases"][row["slot"]]
        request = self.book["originalRequestBook"]["requests"][row["slot"]]
        require(type(value["schemaVersion"]) is int and value["schemaVersion"] == 1 and
            value["kind"] == "historical-docs-native-source-origin-projection" and
            value["namespace"] == ORIGIN_NAMESPACE and value["platform"] == "flutter" and
            value["scope"] == "accepted-source-origin-only" and value["runId"] == self.wire.run_id and
            type(value["slot"]) is int and value["slot"] == row["slot"] and
            value["originalKey"] == row["originalKey"] and
            value["requestSha256"] == case["originalRequestValueSha256"] and
            value["sourceSha256"] == payload["localHistory"]["sourceRecordValueSha256"] and
            all(value[key] is False for key in ORIGIN_GATES),
            "Exact actual Native origin/request/source correlation changed")
        order = list(request["dependencies"])
        fields = value["fields"]
        original_fields = source["observation"]["fields"]
        require(len(order) == 17 and type(fields) is list and len(fields) == 17 and
            [field["field"] for field in fields] == order and
            [field["field"] for field in original_fields] == order,
            "All17 original Native field positions/order required")
        originals = {field["field"]: field for field in original_fields}
        def observed(name: str, visited: set[str] | None = None) -> bool:
            visited = set() if visited is None else visited
            if name in visited:
                return True
            visited.add(name)
            dependencies = request["dependencies"][name]
            return originals[name]["status"] == "observed" and all(
                observed(dependency, visited) for dependency in dependencies)
        for field in fields:
            closed(field, {"field", "sourceStatus", "dependencies", "rejectionReason"})
            name = field["field"]
            require(field["sourceStatus"] == originals[name]["status"] and
                field["sourceStatus"] in {"observed", "verifiedAbsent", "unproved"} and
                field["dependencies"] == [key for key in order if key in request["dependencies"][name]] and
                ((field["rejectionReason"] is None) == observed(name)) and
                (field["rejectionReason"] is None or
                 (type(field["rejectionReason"]) is str and field["rejectionReason"])),
                "Original Native field/dependency disposition changed")
        evidence = source["observation"]["localEvidence"]
        require(evidence["frameId"] is None and evidence["sourceProofId"] is None,
                "Local Native origin cannot invent frame/source proof identities")

    def require_release(self, row: dict[str, Any]) -> None:
        require(self.active == row["slot"] and self.failure is None,
                "Actual selected Native proof must precede release")
        for pin in self.accepted_pins[str(row["slot"])]:
            pin.require_current()
        self.pins[str(row["slot"])].require_current()
        self._pin(self.rows[row["slot"]]["rawProjectionRef"]).require_current()

    def fail(self, cause: Exception) -> None:
        self.failure = self.failure or repr(cause)
        if self.active is not None:
            self.rows[self.active]["failure"] = self.failure

    def retire(self, row: dict[str, Any], actual_event: bytes) -> None:
        require(self.active == row["slot"] and self.failure is None,
                "Actual Native origin must complete before retirement")
        progress = self.rows[row["slot"]]
        self.pins[str(row["slot"])].require_current()
        require(progress["proofRef"] is not None, "Durable Native proof required before release")
        retired = expect_event(decode(actual_event), "case-closed", row)
        require(retired["normalOwnersRetired"] is True and retired["localHistory"]["status"] == "accepted",
                "Actual normal Native owner retirement required")
        progress["retirementRef"] = self.journal.publish(f"retired-{row['slot']:03d}.json", actual_event)
        self.next += 1; self.active = None
        self.ledger()

    def require_complete(self) -> None:
        require(self.failure is None and self.active is None and self.next == SUPPORTED_ROSTER,
                "Whole original70 Native origin closure required")
        require(all(row["proofRef"] is not None and row["retirementRef"] is not None
            for row in self.rows if row["supported"]) and
            all(not row["queryAttempted"] and row["proofRef"] is None
                for row in self.rows if not row["supported"]),
            "All280 Native origin dispositions must remain explicit")


def run(args: argparse.Namespace) -> int:
    return _run(args, _RootProfile.live)


def run_source_origin(args: argparse.Namespace) -> int:
    return _run(args, _RootProfile.original_roles if
        getattr(args, "profile", PROFILE) == ROLE_PROFILE else _RootProfile.source_origin)


@dataclasses.dataclass(frozen=True)
class _NativeSessionOpened:
    wire: Wire
    scope: Scope
    child: subprocess.Popen[bytes]


@dataclasses.dataclass(frozen=True)
class _NativeCaseReleased:
    held: Any


class _NativeAuthoredCaseSession:
    """Own the real parent execution across explicit case hold/release points.

    The suspended driver retains its actual allocation/cleanup locals. No
    transport, source record, child claim or capability is accepted from JSON.
    Existing live/source-origin callers exhaust that same driver directly.
    """
    def __init__(self, args: argparse.Namespace, *, deadline: Deadline | None = None,
                 notify_failure: Callable[[BaseException], None] | None = None):
        # A linked Root can supply its actual clock and synchronous revocation
        # method. Neither is accepted from serialized invocation data.
        require(notify_failure is None or callable(notify_failure),
                "Actual linked Root failure notifier required")
        if deadline is not None:
            require(type(deadline) is Deadline and
                    deadline.unix_ms == args.deadline_unix_milliseconds and
                    deadline.cleanup_ms == args.cleanup_milliseconds and
                    deadline.first_close_end is None,
                    "Linked Native execution must retain the actual matching Root clock")
            deadline.remaining()
        if deadline is None and notify_failure is None:
            self._driver = _native_parent_steps(args, _RootProfile.authored_case)
        else:
            self._driver = _native_parent_steps(args, _RootProfile.authored_case,
                retained_deadline=deadline, notify_failure=notify_failure)
        self._state = "new"
        self._resources = self._held = None
        self._released = 0

    def _advance(self) -> Any:
        try:
            return next(self._driver)
        except BaseException:
            if self._driver.gi_frame is None:
                self._state = "closed"
            raise

    def __enter__(self) -> _NativeAuthoredCaseSession:
        require(self._state == "new", "Native session is one-shot")
        opened = self._advance()
        require(type(opened) is _NativeSessionOpened,
                "Actual Native parent setup required")
        self._resources = opened
        self._state = "ready"
        return self

    def acquire_next(self) -> Any:
        require(self._state == "ready" and self._released < SUPPORTED_ROSTER,
                "Previous held case must release before the next original")
        held = self._advance()
        require(held._session is None and held._archive._wire is self._resources.wire and
                held._archive._scope is self._resources.scope and
                held._archive._child is self._resources.child and
                held._row["slot"] == 20 + self._released,
                "This parent session's actual next case is required")
        held._session = self
        self._held = held
        self._state = "held"
        return held

    def release_current(self) -> None:
        require(self._state == "held" and self._held is not None,
                "This parent session has no held case to release")
        held = self._held
        # Revocation precedes sending start-next/close and waiting for unmount.
        held._retire_before_release()
        released = self._advance()
        require(type(released) is _NativeCaseReleased and released.held is held,
                "Actual normal retirement must precede the next case")
        self._held = None
        self._released += 1
        self._state = "ready"

    def finish(self) -> int:
        require(self._state == "ready" and self._released == SUPPORTED_ROSTER,
                "All original70 cases must release before Native EOF")
        try:
            self._advance()
        except StopIteration as completed:
            require(completed.value == 0, "Actual Native parent EOF required")
            return 0
        self._fail(Failure("Unexpected Native session continuation"))

    def _fail(self, cause: BaseException) -> None:
        if self._state != "closed":
            try:
                self._driver.throw(cause)
            except BaseException as close_error:
                if close_error is not cause:
                    raise cause from close_error
                raise
            finally:
                self._state = "closed"
                self._held = None
        raise cause

    def __exit__(self, kind: Any, cause: BaseException | None, trace: Any) -> bool:
        if self._state != "closed":
            if cause is None:
                self._fail(Failure("Native held session left before whole normal EOF"))
            self._fail(cause)
        return False


def _run(args: argparse.Namespace, profile: _RootProfile) -> int:
    if profile is _RootProfile.authored_case:
        with _NativeAuthoredCaseSession(args) as session:
            for _ in range(SUPPORTED_ROSTER):
                session.acquire_next().consume()
                session.release_current()
            return session.finish()
    driver = _native_parent_steps(args, profile)
    try:
        next(driver)
    except StopIteration as completed:
        return completed.value
    raise Failure("Only authored-case execution can expose a held session")


def _original_role_authored_input(args: argparse.Namespace, go: dict[str, Any],
                                  role_profile: bool) -> PinnedFile | None:
    path = getattr(args, "original_role_authored_case_book", None)
    key = "originalRoleAuthoredCaseBookSha256"
    require((path is not None) == (key in go) and
            (path is None or role_profile),
            "Original-role authored file and explicit matching GO pin required")
    if path is None:
        return None
    require(isinstance(path, Path) and path.is_absolute() and
            type(go[key]) is str and re.fullmatch(r"[a-f0-9]{64}", go[key]) is not None,
            "Exact absolute original-role authored input required")
    path = path.parent.resolve(strict=True) / path.name
    args.original_role_authored_case_book = path
    return PinnedFile.read(path, go[key])


def _native_parent_steps(args: argparse.Namespace, profile: _RootProfile, *,
                         retained_deadline: Deadline | None = None,
                         notify_failure: Callable[[BaseException], None] | None = None) -> Any:
    require(profile in {_RootProfile.live, _RootProfile.source_origin, _RootProfile.authored_case,
                        _RootProfile.original_roles},
            "Fixed compiled Native parent profile required")
    case_profile = profile is _RootProfile.authored_case
    role_profile = profile is _RootProfile.original_roles
    origin_profile = profile is not _RootProfile.live
    require((retained_deadline is None and notify_failure is None) or case_profile,
            "Only an authored-case session can retain a linked Root lifetime")
    require(notify_failure is None or callable(notify_failure),
            "Actual linked Root failure notifier required")
    for name in ["worktree", "flutter", "manifest", "book", "root_go", "output"]:
        selected = getattr(args, name)
        require(selected.is_absolute(), "All Root-selected paths must be absolute")
        # Resolve parent aliases, preserving leaf identity checks in PinnedFile.
        setattr(args, name, selected.parent.resolve(strict=True) / selected.name)
    args.worktree = args.worktree.resolve(strict=True)
    scope = Scope.capture()
    require(git_epoch(args.worktree) == (args.source_head, args.source_tree),
            "Selected Native source epoch changed")
    inputs = [PinnedFile.read(args.manifest, args.manifest_sha256),
              PinnedFile.read(args.book, args.book_sha256),
              PinnedFile.read(args.root_go, args.root_go_sha256)]
    manifest, book, go = (decode(selected.raw) for selected in inputs)
    selected_root_raster = getattr(args, "selected_root_raster", False)
    require(type(selected_root_raster) is bool and
            (not selected_root_raster or case_profile) and
            type(go.get("selectedRootRaster", False)) is bool and
            go.get("selectedRootRaster", False) is selected_root_raster,
            "Selected-root raster requires matching explicit Root GO/profile")
    # Only the fixed linked logical Root supplies this private in-process
    # selection. Existing command-line profiles cannot opt into it via JSON.
    selected_logical_surface = getattr(args, "selected_logical_surface", False)
    require(type(selected_logical_surface) is bool and
            (not selected_logical_surface or case_profile and selected_root_raster) and
            type(go.get("selectedLogicalSurface", False)) is bool and
            go.get("selectedLogicalSurface", False) is selected_logical_surface,
            "Logical surface requires the actual fixed Root selection and matching GO")
    require(go["operator"] == "Root" and go["sourceHead"] == args.source_head and
            go["sourceTree"] == args.source_tree and type(go["runId"]) is str and
            go["runId"], "Root-preselected invocation data required")
    role_authored_pin = _original_role_authored_input(args, go, role_profile)
    if role_authored_pin is not None:
        inputs.append(role_authored_pin)
    flutter_ref = closed(go["flutterRef"], {"path", "sha256", "bytes", "mode"})
    require(flutter_ref["path"] == str(args.flutter), "Root-selected SDK path changed")
    flutter_pin = PinnedFile.read(args.flutter, flutter_ref["sha256"])
    require(flutter_pin.ref() == flutter_ref, "Root-selected SDK executable changed")
    inputs.append(flutter_pin)
    case_pin = None
    if case_profile:
        # This original external input is also protected by the Dart CASE12 plan.
        # Never point CASE_BOOK at a copy beneath the producer's shared root.
        args.case_book = args.case_book.parent.resolve(strict=True) / args.case_book.name
        case_pin = PinnedFile.read(args.case_book, args.case_book_sha256)
        require(go.get("authoredCaseBookSha256") == sha(case_pin.raw),
                "Root must preselect the complete authored-case book")
        inputs.append(case_pin)
    frame_path = getattr(args, "viewport_frame_spec", None)
    frame_sha = getattr(args, "viewport_frame_spec_sha256", None)
    require((frame_path is None) == (frame_sha is None) and
            (frame_path is None or case_profile and not selected_root_raster),
            "Complete exclusive authored-case viewport inputs required")
    frame_pin = None
    if frame_path is not None:
        require(frame_path.is_absolute(), "Absolute viewport declaration path required")
        args.viewport_frame_spec = frame_path.parent.resolve(strict=True) / frame_path.name
        frame_pin = _viewport_frame_input(go.get("viewportFrameSpecRef"))
        require(frame_pin.path == args.viewport_frame_spec and sha(frame_pin.raw) == frame_sha and
                args.maximum_frame_bytes == 16777216,
                "Viewport CLI and Root GO must select the same bounded input")
        inputs.append(frame_pin)
    else:
        require("viewportFrameSpecRef" not in go,
                "Viewport Root GO requires its explicit CLI inputs")
    rows = (original_role_roster(manifest, book, go.get("originalRoleGroups"))
            if role_profile else roster(manifest, book))
    supported = [row for row in rows if row["supported"]]
    declared_profile = (book[0]["originalRequest"]["context"]["constraintParameters"] if role_profile else
                        book["originalRequestBook"]["requests"][0]["context"]["constraintParameters"])
    require(declared_profile["profile"] ==
            ("original-normal-six-scene-context-v1" if role_profile else PROFILE),
            "Normal profile changed")
    if role_profile:
        require(go.get("profile") == ROLE_PROFILE and
                go.get("manifestSha256") == args.manifest_sha256 and
                go.get("roleCasesSha256") == args.book_sha256,
                "Root must preselect the exact full manifest and original-role inputs")
        if role_authored_pin is not None:
            from tool.parity.src.source.native_docs_original_role_authored_data import validate_book
            validate_book(decode(role_authored_pin.raw), book, rows)
    if retained_deadline is None:
        deadline = Deadline(args.deadline_unix_milliseconds, args.cleanup_milliseconds)
    else:
        require(type(retained_deadline) is Deadline and
                retained_deadline.unix_ms == args.deadline_unix_milliseconds and
                retained_deadline.cleanup_ms == args.cleanup_milliseconds and
                retained_deadline.first_close_end is None,
                "Linked Root deadline values changed")
        retained_deadline.remaining()
        deadline = retained_deadline
    require(args.output.is_absolute() and not args.output.is_relative_to(args.worktree),
            "Root artifacts must be outside the source checkout")
    journal = Journal(args.output)
    socket_directory: Path | None = None
    socket_directory_identity = None
    address: Path | None = None
    address_identity = None
    listener: socket.socket | None = None
    child: subprocess.Popen[bytes] | None = None
    wire: Wire | None = None
    connection: socket.socket | None = None
    accepted: dict[str, Any] = {}
    attempted: list[str] = []
    primary: BaseException | None = None
    cleanup_errors: list[str] = []
    normal_eof: dict[str, Any] | None = None
    config_pin: PinnedFile | None = None
    controls: Journal | None = None
    origin_journal: Journal | None = None
    origin: _NativeOriginArchive | None = None
    case_journal: Journal | None = None
    authored_case = None
    out = err = None
    previous_handlers = {}
    def interrupted(number: int, _frame: Any) -> None:
        raise Failure("Canonical Root scope interrupted by signal " + str(number))
    try:
        for number in [signal.SIGTERM, signal.SIGINT, signal.SIGHUP]:
            previous_handlers[number] = signal.signal(number, interrupted)
        # Name randomness isolates files only; it never authenticates a peer.
        socket_directory = Path("/tmp") / f"cns-{os.getpid()}-{uuid.uuid4().hex[:12]}"
        address = socket_directory / "root.sock"
        journal.publish("socket-resource-plan.json", encoded(dict(
            path=str(socket_directory), socketPath=str(address),
            ownerPID=scope.pid, ownerPGID=scope.pgid, ownerSID=scope.sid,
            soleReclaimOwner="Root", allocated=False)))
        # The durable exact claim precedes allocation; collision fails, no retry.
        socket_directory.mkdir(mode=0o700)
        socket_directory_identity = socket_directory.lstat()
        require(len(os.fsencode(address)) < 100, "Short Darwin AF_UNIX path required")
        listener = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        journal.publish("input-manifest.json", inputs[0].raw)
        journal.publish("input-role-cases.json" if role_profile else "input-body-book.json", inputs[1].raw)
        if role_authored_pin is not None:
            journal.publish("input-original-role-authored-case-book.json", role_authored_pin.raw)
        journal.publish("Root-scope.json", encoded(dataclasses.asdict(scope)))
        listener.bind(str(address))
        address_identity = address.lstat()
        os.chmod(address, 0o600)
        listener.listen(1)  # Listener is actual before the only SDK launch.
        # Native protects config.parent. The owned control directory must be a
        # disjoint sibling of producer, never their shared output root.
        controls = Journal(args.output / "control")
        require_disjoint_output(args.output / "producer",
                                [controls.path, socket_directory, args.worktree,
                                 *([] if case_pin is None else [case_pin.path.parent]),
                                 *([] if role_authored_pin is None else [role_authored_pin.path.parent]),
                                 *([] if frame_pin is None else [frame_pin.path.parent])])
        if role_profile:
            configuration = dict(schemaVersion=2, namespace=ROLE_NAMESPACE,
                profile=ROLE_PROFILE, runId=go["runId"], socketPath=str(address),
                deadlineUnixMilliseconds=args.deadline_unix_milliseconds,
                cleanupMilliseconds=args.cleanup_milliseconds,
                sourceHead=args.source_head, sourceTree=args.source_tree,
                manifestSha256=args.manifest_sha256, roleCasesSha256=args.book_sha256,
                sceneFrameContext=declared_profile)
            if role_authored_pin is not None:
                configuration["originalRoleAuthoredCaseBookSha256"] = sha(role_authored_pin.raw)
            config_ref = controls.publish("root-config.json", encoded(configuration))
            config_pin = PinnedFile.read(Path(config_ref["path"]), config_ref["sha256"])
            environment = os.environ.copy()
            require(not any(key.startswith(("PARITY_VARIANT_", "COUI_DOCS_ORIGINAL_BUTTON_ROLE_"))
                            for key in environment),
                    "Inherited Native role/control namespace must be empty")
            values = dict(CASES=str(args.book), OUT=str(args.output / "producer"),
                SOURCE_ORIGIN="true", MANIFEST=str(args.manifest),
                MANIFEST_SHA256=args.manifest_sha256, ROOT_CONFIG=str(config_pin.path),
                ROOT_CONFIG_SHA256=sha(config_pin.raw))
            if role_authored_pin is not None:
                values["AUTHORED_CASE_BOOK"] = str(role_authored_pin.path)
            argv = [str(args.flutter), "--suppress-analytics", "--no-version-check", "test",
                    "--no-pub", "--concurrency=1", "--reporter=json",
                    *["--dart-define=COUI_DOCS_ORIGINAL_BUTTON_ROLE_" + key + "=" + value
                      for key, value in values.items()], ROLE_ENTRY]
            launch_cwd = args.worktree / "app/docs_app"
        else:
            configuration = dict(schemaVersion=1, namespace=ORIGIN_NAMESPACE if origin_profile else NAMESPACE, runId=go["runId"],
                                 socketPath=str(address),
                                 deadlineUnixMilliseconds=args.deadline_unix_milliseconds,
                                 cleanupMilliseconds=args.cleanup_milliseconds,
                                 sourceHead=args.source_head, sourceTree=args.source_tree,
                                 manifestSha256=args.manifest_sha256,
                                 bodyBookSha256=args.book_sha256, profile=PROFILE)
            config_ref = controls.publish("root-config.json", encoded(configuration))
            config_pin = PinnedFile.read(Path(config_ref["path"]), config_ref["sha256"])
            environment = os.environ.copy()
            prefixes = (("PARITY_VARIANT_LIVE_", "PARITY_VARIANT_ORIGIN_", "PARITY_VARIANT_CASE_")
                        if case_profile else (("PARITY_VARIANT_LIVE_", "PARITY_VARIANT_ORIGIN_")
                        if origin_profile else ("PARITY_VARIANT_LIVE_",)))
            require(not any(key.startswith(prefixes) for key in environment),
                    "Inherited live-control namespace must be empty")
            prefix = ("PARITY_VARIANT_CASE_" if case_profile else
                      ("PARITY_VARIANT_ORIGIN_" if origin_profile else "PARITY_VARIANT_LIVE_"))
            environment.update({prefix + key: value for key, value in dict(
                MANIFEST=str(args.manifest), MANIFEST_SHA256=args.manifest_sha256,
                BOOK=str(args.book), BOOK_SHA256=args.book_sha256,
                SOURCE_HEAD=args.source_head, SOURCE_TREE=args.source_tree,
                OUT=str(args.output / "producer"), PROFILE=PROFILE,
                ROOT_CONFIG=str(config_pin.path), ROOT_CONFIG_SHA256=sha(config_pin.raw)).items()})
            if case_pin is not None:
                environment.update({prefix + "CASE_BOOK": str(case_pin.path),
                                    prefix + "CASE_BOOK_SHA256": sha(case_pin.raw)})
                if selected_root_raster:
                    environment[prefix + "SELECTED_ROOT_RASTER"] = "1"
                if frame_pin is not None:
                    environment[prefix + "VIEWPORT_FRAME_SPEC"] = str(frame_pin.path)
                    environment[prefix + "VIEWPORT_FRAME_SPEC_SHA256"] = sha(frame_pin.raw)
            argv = [str(args.flutter), "--suppress-analytics", "--no-version-check",
                    "test", "--no-pub", "--concurrency=1", "--reporter=json",
                    ("test/parity/capture_docs_variant_row_authored_case.dart" if case_profile else
                     (ORIGIN_ENTRY if origin_profile else ENTRY))]
            launch_cwd = args.worktree / "packages/coui_flutter"
        journal.publish("launch.json", encoded(dict(argv=argv,
            cwd=str(launch_cwd),
            scope=dataclasses.asdict(scope), configurationRef=config_ref,
            originalRoster=rows, inputRefs=[selected.ref() for selected in inputs])))
        out = (args.output / "producer.stdout").open("xb")
        err = (args.output / "producer.stderr").open("xb")
        child = subprocess.Popen(argv, cwd=launch_cwd,
                                 env=environment, stdout=out, stderr=err,
                                 start_new_session=False)
        require(os.getpgid(child.pid) == scope.pgid and os.getsid(child.pid) == scope.sid,
                "Launched SDK child did not retain the canonical inner scope")
        journal.publish("actual-SDK-child.json", encoded(dict(
            pid=child.pid, pgid=os.getpgid(child.pid), sid=os.getsid(child.pid),
            actualBirth=process_identity(child.pid)[1])))
        listener.settimeout(deadline.remaining())
        connection, _ = listener.accept()
        admission = admit_peer(connection, scope, child)
        listener.close()  # No reconnection/retry/replacement peer.
        journal.publish("actual-peer.json", encoded(admission))
        for selected in inputs:
            selected.require_current()
        config_pin.require_current()
        wire = Wire(connection, journal, deadline, go["runId"], args.maximum_frame_bytes,
                    namespace=ROLE_NAMESPACE if role_profile else NAMESPACE)
        if origin_profile:
            origin_journal = Journal(args.output / "origin")
            require_disjoint_output(args.output / "producer", [origin_journal.path])
            if role_authored_pin is not None:
                case_journal = Journal(args.output / "original-role-authored-case")
                require_disjoint_output(args.output / "producer", [case_journal.path])
            origin = (_NativeOriginalRoleOriginArchive(wire, origin_journal, book, rows,
                        authored_book_pin=role_authored_pin, authored_journal=case_journal)
                      if role_profile else _NativeOriginArchive(wire, origin_journal, book, rows))
        if case_profile:
            from tool.parity.src.source.native_docs_authored_case_parent import _NativeAuthoredCaseArchive
            case_journal = Journal(args.output / "authored-case")
            require_disjoint_output(args.output / "producer", [case_journal.path])
            authored_case = _NativeAuthoredCaseArchive(
                wire, case_journal, origin, scope, child, case_pin, rows,
                selected_root_raster=selected_root_raster, viewport_frame_pin=frame_pin,
                **({"selected_logical_surface": True} if selected_logical_surface else {}))
        wire.send("open")
        opened, _ = wire.receive()
        payload = expect_event(opened, "opened", None)
        if role_profile:
            closed(payload, {"schemaVersion", "profile", "sourceHead", "sourceTree",
                            "manifestSha256", "roleCasesSha256", "groups", *ORIGIN_GATES})
            require(payload["schemaVersion"] == 2 and payload["profile"] == ROLE_PROFILE and
                    payload["sourceHead"] == args.source_head and payload["sourceTree"] == args.source_tree and
                    payload["manifestSha256"] == args.manifest_sha256 and
                    payload["roleCasesSha256"] == args.book_sha256 and
                    payload["groups"] == go["originalRoleGroups"] and
                    all(payload[gate] is False for gate in ORIGIN_GATES),
                    "Actual opened full original-role group/profile changed")
            for row in rows:
                wire.send("start-group", row)
                pending, _ = wire.receive()
                origin.retain_sources(row, pending, "pending")
                for selected in [*inputs, config_pin]: selected.require_current()
                journal.publish(f"accept-intent-{row['slot']:03d}.json", encoded(dict(
                    originalKey=row["originalKey"], slot=row["slot"], group=row["group"])))
                attempted.append(row["originalKey"])
                wire.send("accept-group", row)
                event, actual_ack = wire.receive()
                if event.get("event") == "accepted":
                    accepted[row["originalKey"]] = event  # Retain before later decode/storage.
                journal.publish(f"accepted-{row['slot']:03d}.json", actual_ack)
                origin.retain_sources(row, event, "accepted")
                wire.send("query-origin", row)
                event, _ = wire.receive()
                origin.retain_projection(row, event, "origin-projection")
                wire.send("require-current", row)
                event, _ = wire.receive()
                origin.retain_projection(row, event, "current")
                if role_authored_pin is not None:
                    for selected in [*inputs, config_pin]: selected.require_current()
                    origin.invoke_authored_case(row, "query")
                    for selected in [*inputs, config_pin]: selected.require_current()
                    origin.invoke_authored_case(row, "current")
                    for selected in [*inputs, config_pin]: selected.require_current()
                origin.require_release(row)
                wire.send("finish-group", row)
                event, _ = wire.receive()
                origin.retain_sources(row, event, "finish-ready")
                event, _ = wire.receive()
                origin.retain_sources(row, event, "group-closed")
            origin.require_complete()
            wire.send("close")
            event, _ = wire.receive(cleanup=True)
            final = expect_event(event, "closed", None)
            closed(final, {"producerEOF", "history", *ORIGIN_GATES})
            eof, history = final["producerEOF"], final["history"]
            require(eof["terminal"] == "completed" and eof["failure"] is None and
                    eof["completedGroups"] == 90 and eof["completedOriginalRoles"] == 140 and
                    eof["incomingObservableViewRestored"] is True and
                    history["closed"] is True and history["completedGroups"] == 90 and
                    history["failure"] is None and history["errors"] == [] and
                    all(group["complete"] is True and group["normalOwnersRetired"] is True
                        for group in history["groups"]) and
                    all(final[gate] is False and history[gate] is False for gate in ORIGIN_GATES),
                    "Whole original90/140 actual owner retirement/EOF failed")
        else:
            require(payload["originalRoster"] == rows and payload["profile"] == declared_profile
                    and payload["sourceHead"] == args.source_head and
                    payload["sourceTree"] == args.source_tree and
                    payload["manifestSha256"] == args.manifest_sha256 and
                    payload["bodyBookSha256"] == args.book_sha256,
                    "Actual opened epoch/whole cohort changed")
            if authored_case is not None:
                yield _NativeSessionOpened(wire, scope, child)
            wire.send("start-case", supported[0])
            for index, row in enumerate(supported):
                pending, _ = wire.receive()
                literal, source_ref = retain_pending(journal, pending, row)
                if origin is not None:
                    require(all(pending["payload"].get(gate) is False and
                        pending["payload"]["localHistory"].get(gate) is False for gate in ORIGIN_GATES),
                        "Native origin pending history cannot promote any proof gate")
                for selected in inputs:
                    selected.require_current()
                config_pin.require_current()
                journal.publish(f"accept-intent-{row['slot']:03d}.json", encoded(dict(
                    originalKey=row["originalKey"], slot=row["slot"], sourceRef=source_ref)))
                attempted.append(row["originalKey"])  # Never retry an uncertain accept.
                wire.send("accept", row)
                event, actual_ack = wire.receive()
                ack = expect_event(event, "accepted", row)
                accepted[row["originalKey"]] = event  # Preserve before any later IO/guard.
                require(ack["localHistory"]["status"] == "accepted" and
                        ack["sourceLiteral"] == literal and not ack["normalOwnersRetired"] and
                        all(ack.get(key) is None for key in
                            ["historyFailure", "proposalFailure", "contextFailure", "abortFailure"])
                        and ack["actorErrors"] == [], "Actual acceptance data failed")
                if origin is None:
                    journal.publish(f"accepted-{row['slot']:03d}.json", actual_ack)
                else:
                    origin.persist_accepted_then_query(row, source_ref, actual_ack)
                    origin.require_release(row)
                if authored_case is not None:
                    held = authored_case.acquire_held_case(row)
                    yield held
                    require(authored_case._admission is None and
                            authored_case._progress[row["slot"]]["admissionRetired"] and
                            authored_case._progress[row["slot"]]["useRef"] is not None,
                            "Actual held use and admission retirement required before release")
                # Source/accepted file fsync and exact readback completed while mounted.
                if index + 1 < len(supported):
                    wire.send("start-case", supported[index + 1])
                else:
                    wire.send("close")
                retired, actual_retired = wire.receive(cleanup=wire.close_attempted)
                retirement = expect_event(retired, "case-closed", row)
                require(retirement["normalOwnersRetired"] is True and
                        retirement["localHistory"]["status"] == "accepted" and
                        retirement["sourceLiteral"] == literal, "Normal retirement failed")
                if origin is not None:
                    origin.retire(row, actual_retired)
                if authored_case is not None:
                    authored_case.observe_normal_retirement(row, actual_retired)
                    yield _NativeCaseReleased(held)
            if authored_case is not None:
                authored_case.require_complete()
            if origin is not None:
                origin.require_complete()
            event, _ = wire.receive(cleanup=True)
            final = expect_event(event, "closed", None)
            eof, history = final["producerEOF"], final["controlHistory"]
            require(eof["terminal"] == "completed" and eof["terminalError"] is None and
                    eof["inputEOFStatus"] == "unchanged" and eof["inputEOFError"] is None and
                    eof["cleanupError"] is None and eof["frameworkDriverCount"] == 1 and
                    eof["PNGAttempted"] is False, "Whole producer EOF failed")
            require(all(eof["cleanup"].get(key) is True for key in
                        ["normalEmptyRootPumped", "viewMetricsRestored",
                         "iconCacheDirectoryRestored", "ownedProcessIconMemoryCleared"]),
                    "Normal observable restoration failed")
            require(history["phase"] == "closed" and history["closeRequested"] is True and
                    history["terminalError"] is None and history["errors"] == [] and
                    history["originalSupportedOrdinals"] == [row["slot"] for row in supported]
                    and set(history["visited"]) == set(accepted), "Whole live history failed")
            require(all(value["normalOwnersRetired"] is True and
                        value["localHistory"]["status"] == "accepted" and
                        value["sourceLiteral"] == accepted[key]["payload"]["sourceLiteral"]
                        for key, value in history["visited"].items()),
                    "Whole retained owner retirement changed")
        connection.settimeout(deadline.remaining(True))
        require(not wire.buffer and connection.recv(1) == b"", "Native channel EOF missing")
        require(child.wait(timeout=deadline.remaining(True)) == 0, "Normal SDK EOF failed")
        for stream in [out, err]:
            stream.flush()
            os.fsync(stream.fileno())
            stream.close()
        normal_eof = framework_eof((args.output / "producer.stdout").read_bytes())
        if role_profile:
            captures_pin = PinnedFile.read(args.output / "producer/captures.json")
            readiness_pin = PinnedFile.read(args.output / "producer/readiness-and-closure.json")
            origin_pin = PinnedFile.read(args.output / "producer/source-origin.json")
            captures, readiness, local_origins = (decode(pin.raw) for pin in
                [captures_pin, readiness_pin, origin_pin])
            require(type(captures) is list and len(captures) == 90 and
                    sum(len(capture["records"]) for capture in captures) == 140 and
                    all(capture["case"] == case and
                        [record["sourceRole"] for record in capture["records"]] ==
                        [role["sourceRole"] for role in row["group"]["roles"]] and
                        all(record["record"]["readEvent"] is not None for record in capture["records"])
                        for capture, case, row in zip(captures, book, rows)) and
                    readiness["failure"] is None and readiness["cleanupErrors"] == [] and
                    readiness["completedOriginalRoles"] == 140 and len(readiness["closedCases"]) == 90 and
                    all(group["normalFactoryCalls"] == 1 and group["frameClosed"] is True and
                        group["complete"] is True for group in readiness["closedCases"]) and
                    local_origins["schemaVersion"] == 2 and len(local_origins["cases"]) == 90 and
                    all(group["complete"] is True for group in local_origins["cases"]) and
                    all(readiness[gate] is False and local_origins[gate] is False for gate in ORIGIN_GATES),
                    "Actual unchanged original capture outputs/normal factories incomplete")
            for name, pin in [("final-original-role-captures.json", captures_pin),
                              ("final-original-role-readiness.json", readiness_pin),
                              ("final-original-role-origins.json", origin_pin)]:
                journal.publish(name, pin.raw)
        else:
            ledgers = sorted((args.output / "producer").glob("ledger-*.json"))
            require(bool(ledgers), "Final original producer ledger missing")
            last = PinnedFile.read(ledgers[-1])
            ledger = decode(last.raw)
            require(ledger["terminal"] == "completed" and ledger["failures"] == {} and
                    ledger["originalEntries"] == manifest["entries"] and
                    ledger["originalBodyBook"] == book and len(ledger["packets"]) == FULL_ROSTER
                    and ledger["attemptedKeys"] == [row["originalKey"] for row in supported]
                    and ledger["sourceHead"] == args.source_head and
                    ledger["sourceTree"] == args.source_tree and
                    ledger["inputEOFStatus"] == "unchanged" and
                    ledger["inputEOFError"] is None and ledger["cleanupError"] is None and
                    ledger["rootControlError"] is None and
                    ledger["contextProfile"] == declared_profile and
                    all(ledger.get(gate) is False for gate in GATES),
                    "Final complete original ledger changed or partial")
            journal.publish("final-producer-ledger.json", last.raw)
        for selected in [*inputs, config_pin]:
            selected.require_current()
        require(git_epoch(args.worktree) == (args.source_head, args.source_tree),
                "Native source EOF changed")
        scope.require_current()
    except BaseException as error:
        primary = error
        if authored_case is not None:
            authored_case.fail(error)
        if origin is not None:
            origin.fail(error)
        if notify_failure is not None:
            # Revoke the peer synchronously before this generator waits for
            # Native close/reporter drain. Both use this same cleanup ceiling.
            deadline.begin_close()
            try:
                notify_failure(error)
            except BaseException as notification_error:
                cleanup_errors.append("Linked Root revocation: " + repr(notification_error))
    finally:
        deadline.begin_close()
        if wire is not None and not wire.close_attempted:
            try:
                wire.send("close")  # Dart revokes first, aborts only unaccepted pending.
            except Exception as error:
                cleanup_errors.append("Root close: " + repr(error))
        if origin_profile and primary is not None and wire is not None and child is not None:
            try:
                # No healthy-prefix credit: preserve actual retirement/closed
                # evidence while permitting only the existing bounded cleanup.
                observed_closed = False
                for _ in range(3):
                    event, _ = wire.receive(cleanup=True)
                    if event["event"] == "closed":
                        observed_closed = True
                        break
                require(observed_closed, "Origin failure normal close acknowledgment missing")
                # Actor close precedes package:test's reporter drain. Give the
                # retained SDK its existing cleanup window before the TERM
                # fallback below; a partial producer may naturally exit nonzero.
                child.wait(timeout=deadline.remaining(True))
            except Exception as error:
                cleanup_errors.append("Origin failure close/SDK EOF: " + repr(error))
        if connection is not None:
            connection.close()
        if listener is not None:
            listener.close()
        if child is not None and child.poll() is None:
            # Only the retained child receives TERM. Canonical outer scope owns
            # descendant/group reclaim; never KILL or signal this Root's own group.
            child.terminate()
            try:
                child.wait(timeout=deadline.remaining(True))
            except Exception as error:
                primary = primary or error
                cleanup_errors.append("Retained SDK child EOF: " + repr(error))
        for stream in [out, err]:
            if stream is not None and not stream.closed:
                try:
                    stream.flush()
                    os.fsync(stream.fileno())
                except Exception as error:
                    cleanup_errors.append("SDK stream durability: " + repr(error))
                finally:
                    stream.close()
        # Remove exactly the owned socket entry/directory; retain durable evidence.
        try:
            if socket_directory is not None and socket_directory_identity is not None:
                actual_directory = socket_directory.lstat()
                require(stat.S_ISDIR(actual_directory.st_mode) and
                        (actual_directory.st_dev, actual_directory.st_ino) ==
                        (socket_directory_identity.st_dev, socket_directory_identity.st_ino),
                        "Owned socket directory identity changed; retained")
                if address is not None and os.path.lexists(address):
                    actual_socket = address.lstat()
                    require(address_identity is not None and stat.S_ISSOCK(actual_socket.st_mode)
                            and (actual_socket.st_dev, actual_socket.st_ino) ==
                            (address_identity.st_dev, address_identity.st_ino),
                            "Owned socket entry changed; retained")
                    address.unlink()
                socket_directory.rmdir()
        except Exception as error:
            cleanup_errors.append("Owned socket cleanup: " + repr(error))
        if cleanup_errors and primary is None:
            primary = Failure("Root cleanup incomplete")
        try:
            journal.publish("parent-EOF.json", encoded(dict(
                kind="historical-external-Native-Root-source-origin-control" if origin_profile else "historical-external-Native-Root-control",
                terminal="failed" if primary else "completed-awaiting-outer-jobscope-EOF",
                failure=None if primary is None else repr(primary),
                cleanupErrors=cleanup_errors,
                acceptedHistory=accepted, acceptAttemptedKeys=attempted,
                acceptMayHaveSucceededWithoutValidatedAck=[key for key in attempted
                                                         if key not in accepted],
                normalFrameworkEOF=normal_eof,
                childExitCode=None if child is None else child.poll(),
                socketDirectoryAbsent=socket_directory is None or not socket_directory.exists(),
                lastRetainedWireBytesHex=None if wire is None else wire.last_raw.hex(),
                retainedUnframedTailHex=None if wire is None else bytes(wire.buffer).hex(),
                commandHistory=[] if wire is None else wire.commands,
                **({"originProgress": origin.snapshot() if origin is not None else None,
                    **ORIGIN_GATES} if origin_profile else {}),
                **({"authoredCaseProgress": authored_case.snapshot() if authored_case is not None else None,
                    "centralCurrentAdmissionProved": False} if case_profile else {}),
                originalRoster=rows, originalRosterCount=90 if role_profile else FULL_ROSTER,
                **({"originalRoleCount": 140, "profile": ROLE_PROFILE} if role_profile else {}),
                **({"originalRoleAuthoredCaseProgress": origin.authored_snapshot()
                    if origin is not None else None} if role_authored_pin is not None else {}),
                outerOwnedProcessScopeRestorationProved=False,
                wholePairedCohortQualified=False, **({} if origin_profile else GATES))))
        finally:
            try:
                if controls is not None:
                    controls.close()
            finally:
                try:
                    if origin_journal is not None:
                        origin_journal.close()
                finally:
                    try:
                        if case_journal is not None:
                            case_journal.close()
                    finally:
                        journal.close()
            for number, previous in previous_handlers.items():
                signal.signal(number, previous)
    if primary is not None:
        raise primary
    return 0


def _arguments(*, authored_case: bool = False, original_roles: bool = False) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ["worktree", "flutter", "manifest", "book", "root-go", "output"]:
        parser.add_argument("--" + name, type=Path, required=True)
    for name in ["manifest-sha256", "book-sha256", "root-go-sha256", "source-head", "source-tree"]:
        parser.add_argument("--" + name, required=True)
    for name in ["deadline-unix-milliseconds", "cleanup-milliseconds", "maximum-frame-bytes"]:
        parser.add_argument("--" + name, type=int, required=True)
    if authored_case:
        parser.add_argument("--case-book", type=Path, required=True)
        parser.add_argument("--case-book-sha256", required=True)
        parser.add_argument("--selected-root-raster", action="store_true")
        parser.add_argument("--viewport-frame-spec", type=Path)
        parser.add_argument("--viewport-frame-spec-sha256")
    if original_roles:
        parser.add_argument("--profile", choices=[PROFILE, ROLE_PROFILE], default=PROFILE)
        parser.add_argument("--original-role-authored-case-book", type=Path)
    args = parser.parse_args()
    if authored_case:
        require(args.case_book.is_absolute() and
                re.fullmatch(r"[a-f0-9]{64}", args.case_book_sha256) is not None,
                "Exact absolute authored-case input required")
        require((args.viewport_frame_spec is None) == (args.viewport_frame_spec_sha256 is None) and
                (args.viewport_frame_spec is None or not args.selected_root_raster and
                 args.viewport_frame_spec.is_absolute() and
                 re.fullmatch(r"[a-f0-9]{64}", args.viewport_frame_spec_sha256) is not None),
                "Complete exclusive viewport declaration arguments required")
    for name in ["manifest_sha256", "book_sha256", "root_go_sha256"]:
        require(re.fullmatch(r"[a-f0-9]{64}", getattr(args, name)) is not None,
                "Exact input byte SHA required")
    for name in ["source_head", "source_tree"]:
        require(re.fullmatch(r"[a-f0-9]{40}", getattr(args, name)) is not None,
                "Exact source epoch required")
    return args


def main() -> int:
    return run(_arguments())


def main_source_origin() -> int:
    return run_source_origin(_arguments(original_roles=True))


if __name__ == "__main__":
    raise SystemExit(main())
