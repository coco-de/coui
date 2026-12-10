"""Fixed Native CASE12 Root entry and held local receiving consumer.

Execute only inside the existing canonical job scope. Reuses the normal parent
and actual Darwin peer admission; creates no second supervisor. Case book and
all publications are data. This private consumer is created by the known parent
with its actual Wire/Scope/Popen while Dart owners remain mounted. Its admission
is retired before release and is never serialized or reconstructed from files.
The later Python phase index is audit-only; central/frame proof is unproved.
"""
from __future__ import annotations

from pathlib import Path
import subprocess
from typing import Any

from tool.parity.src.source.native_docs_live_source_parent import (
    Failure, FULL_ROSTER, SUPPORTED_ROSTER, ORIGIN_GATES, Journal, PinnedFile,
    Scope, Wire, _NativeOriginArchive, _RootProfile, _arguments, _run,
    closed, decode, encoded, expect_event, process_identity, require, sha,
)

QUANTITY = "docs-original-variant-row-authored-button-case-v1"
NAMESPACE = "docs-authored-variant-row-case-v1"
CONTROL_NAMESPACE = "docs-native-authored-variant-row-case-control-v1"
ENTRY = "test/parity/capture_docs_variant_row_authored_case.dart"


def _validate_book(value: Any, rows: list[dict[str, Any]], origin: _NativeOriginArchive) -> None:
    closed(value, {"schemaVersion", "kind", "originalBodyBookValueSha256", "originalRows", *ORIGIN_GATES})
    require(value["schemaVersion"] == 1 and value["kind"] == QUANTITY and
            type(value["originalRows"]) is list and len(value["originalRows"]) == FULL_ROSTER,
            "Whole original280 authored-case declaration required")
    require(all(value[key] is False for key in ORIGIN_GATES), "Case declaration cannot grant proof")
    supported = []
    for slot, item in enumerate(value["originalRows"]):
        closed(item, {"quantityId", "originalKey", "slot", "originalRequestValueSha256",
            "originalBodyCaseValueSha256", "originalSelection", "semanticDeclaration",
            "unsupportedReason", "authoredCaseSha256", "supported", *ORIGIN_GATES})
        row, case = rows[slot], origin.book["cases"][slot]
        require(type(item["slot"]) is int and item["slot"] == slot and
                item["originalKey"] == row["originalKey"] and item["quantityId"] == QUANTITY and
                item["originalRequestValueSha256"] == case["originalRequestValueSha256"] and
                item["originalBodyCaseValueSha256"] == case["caseValueSha256"] and
                item["unsupportedReason"] == case["unsupportedReason"] and
                item["supported"] is row["supported"] and
                all(item[key] is False for key in ORIGIN_GATES),
                "Original case/slot/request/body disposition changed")
        if row["supported"]:
            require(type(item["semanticDeclaration"]) is dict and
                    item["semanticDeclaration"].get("component") == "button" and
                    item["originalSelection"] == case["originalScene"]["selections"][0],
                    "Actual original singleton Button declaration required")
            supported.append(slot)
        else:
            require(item["originalSelection"] is None and item["semanticDeclaration"] is None,
                    "Unsupported original cannot acquire a case declaration")
    require(supported == list(range(20, 90)) and len(supported) == SUPPORTED_ROSTER,
            "All70 singleton originals and explicit210 unsupported rows required")


class _NativeAuthoredCaseArchive:
    def __init__(self, wire: Wire, journal: Journal, origin: _NativeOriginArchive,
                 scope: Scope, child: subprocess.Popen[bytes], case_pin: PinnedFile,
                 rows: list[dict[str, Any]]):
        require(type(wire) is Wire and type(journal) is Journal and
                type(origin) is _NativeOriginArchive and origin.wire is wire and
                type(scope) is Scope and isinstance(child, subprocess.Popen) and
                child.poll() is None, "Known retained Root wire/store/scope/child required")
        self._wire, self._journal, self._origin = wire, journal, origin
        self._scope, self._child, self._case_pin, self._rows = scope, child, case_pin, rows
        self._child_birth = process_identity(child.pid)[1]
        self._book = decode(case_pin.raw)
        _validate_book(self._book, rows, origin)
        self._progress = [dict(originalKey=row["originalKey"], slot=row["slot"],
            supported=row["supported"], unsupportedReason=self._book["originalRows"][row["slot"]]["unsupportedReason"],
            queryAttempted=False, rawCaseRef=None, proofRef=None, useRef=None,
            guardRefs=[], admissionRetired=False, normalRetirementRef=None,
            failure=None) for row in rows]
        self._active = None
        self._admission = None
        self._query_invocation = None
        self._guards = []
        self._failure = None
        self._revision = self._completed = 0
        self._pins: list[PinnedFile] = []
        self._last_literal = None
        self._ledger()

    def _held(self, row: dict[str, Any]) -> None:
        require(self._failure is None and self._rows[row["slot"]] is row and
                row["supported"] and self._active is row,
                "This exact currently held original is required")
        self._scope.require_current()
        require(self._child.poll() is None and
                process_identity(self._child.pid)[1] == self._child_birth,
                "Retained SDK child lifetime changed")
        self._case_pin.require_current()
        self._origin.require_release(row)
        for pin in self._pins:
            pin.require_current()

    def _publish(self, name: str, raw: bytes) -> dict[str, Any]:
        ref = self._journal.publish(name, raw)
        pin = PinnedFile.read(Path(ref["path"]), ref["sha256"])
        require(pin.ref() == ref, "Exact case publication metadata changed")
        self._pins.append(pin)
        return ref

    def _invoke(self, row: dict[str, Any], operation: str, event_name: str, field: str) -> tuple[Any, bytes]:
        self._held(row)
        command = dict(namespace=CONTROL_NAMESPACE, operation=operation,
            runId=self._wire.run_id, originalKey=row["originalKey"], slot=row["slot"])
        # Retain the actual command object. Neither command bytes nor a decoded
        # response can create this private local receiving stage.
        raw = encoded(command)
        self._wire.commands.append(command)
        self._wire.journal.publish(f"case-command-{row['slot']:03d}-{len(self._guards):03d}-{operation}.json", raw)
        self._wire.connection.settimeout(self._wire.deadline.remaining())
        self._wire.connection.sendall(raw)
        event, actual_wire = self._wire.receive()
        incoming = event.get("payload")
        require(type(incoming) is dict and type(incoming.get(field)) is str,
                "Whole actual case response literal required")
        literal = incoming[field]
        self._last_literal = literal  # Before parsing or any additional IO.
        invocation = (command, event, actual_wire)
        ref = self._publish(f"{operation}-{row['slot']:03d}-{len(self._guards):03d}.json", literal.encode("utf-8"))
        payload = expect_event(event, event_name, row)
        closed(payload, {field, *ORIGIN_GATES})
        require(all(payload[key] is False for key in ORIGIN_GATES), "Case wire cannot promote proof gates")
        self._held(row)
        return (invocation, ref, decode(literal.encode("utf-8"))), actual_wire

    def query_store_admit_use(self, row: dict[str, Any]) -> None:
        require(self._active is None and row["slot"] == 20 + self._completed and
                self._rows[row["slot"]] is row, "Whole original order/previous retirement required")
        self._active = row
        progress = self._progress[row["slot"]]
        require(not progress["queryAttempted"], "One actual case query required")
        progress["queryAttempted"] = True
        self._held(row)
        try:
            result, actual_wire = self._invoke(row, "query-authored-case", "authored-case-projection", "projectionLiteral")
            invocation, raw_ref, value = result
            self._query_invocation = invocation
            progress["rawCaseRef"] = raw_ref
            item = self._book["originalRows"][row["slot"]]
            self._validate_projection(value, row, item)
            progress["proofRef"] = self._publish(f"proof-{row['slot']:03d}.json", encoded(dict(
                kind="Root-stored-historical-Native-authored-case", projection=value,
                rawProjectionRef=raw_ref, authoredCaseBookRef=self._case_pin.ref(),
                sourceOriginProofRef=self._origin.rows[row["slot"]]["proofRef"],
                actualQueryWireRef=PinnedFile.read(self._wire.journal.path /
                    f"wire-{self._wire.sequence - 1:06d}.bin", sha(actual_wire)).ref(), **ORIGIN_GATES)))
            guard = self._guard(row, "admit-after-durable-case")
            # This private entry refers to actual retained Python objects only.
            self._admission = (self, self._wire, self._scope, self._child, row,
                               self._query_invocation, guard)
            self._consume(row, value)
            self._ledger()
        except Exception as error:
            self.fail(error)
            raise

    def _validate_projection(self, value: Any, row: dict[str, Any], item: dict[str, Any]) -> None:
        closed(value, {"schemaVersion", "kind", "namespace", "scope", "runId", "originalKey",
            "slot", "platform", "authoredCaseSha256", "requestSha256", "sourceSha256",
            "normalEntry", "normalSceneFactoryCalls", "internalPropsFactoryCalls", "semanticDeclaration", *ORIGIN_GATES})
        accepted = self._origin.accepted_pins[str(row["slot"])][1]
        source_sha = expect_event(decode(accepted.raw), "accepted", row)["localHistory"]["sourceRecordValueSha256"]
        require(value["schemaVersion"] == 1 and value["kind"] == "historical-docs-authored-case-projection" and
                value["namespace"] == NAMESPACE and value["scope"] == "accepted-normal-return-authored-case-only" and
                value["runId"] == self._wire.run_id and value["originalKey"] == row["originalKey"] and
                type(value["slot"]) is int and value["slot"] == row["slot"] and value["platform"] == "flutter" and
                value["authoredCaseSha256"] == item["authoredCaseSha256"] and
                value["requestSha256"] == item["originalRequestValueSha256"] and
                value["sourceSha256"] == source_sha and value["normalEntry"] == "renderFlutterScene" and
                type(value["normalSceneFactoryCalls"]) is int and value["normalSceneFactoryCalls"] == 1 and
                value["internalPropsFactoryCalls"] == "unobserved" and
                value["semanticDeclaration"] == item["semanticDeclaration"] and
                all(value[key] is False for key in ORIGIN_GATES),
                "Actual original Native authored declaration changed")

    def _guard(self, row: dict[str, Any], purpose: str) -> Any:
        progress = self._progress[row["slot"]]
        require(progress["proofRef"] is not None, "Durable case proof required before currentness")
        result, _ = self._invoke(row, "require-case-current", "authored-case-current", "currentnessLiteral")
        invocation, ref, value = result
        self._guards.append(invocation)  # Actual invocation identity, never loaded from JSON.
        closed(value, {"schemaVersion", "kind", "namespace", "runId", "originalKey", "slot",
            "platform", "authoredCaseSha256", "projectionValueSha256", "projectionLiteralSha256", *ORIGIN_GATES})
        require(value["schemaVersion"] == 1 and value["kind"] == "historical-docs-authored-case-currentness" and
                value["namespace"] == NAMESPACE and value["runId"] == self._wire.run_id and
                value["originalKey"] == row["originalKey"] and type(value["slot"]) is int and
                value["slot"] == row["slot"] and value["platform"] == "flutter" and
                value["authoredCaseSha256"] == self._book["originalRows"][row["slot"]]["authoredCaseSha256"] and
                value["projectionLiteralSha256"] == progress["rawCaseRef"]["sha256"] and
                all(value[key] is False for key in ORIGIN_GATES), "Actual held case currentness changed")
        progress["guardRefs"].append(dict(purpose=purpose, rawRef=ref))
        return invocation

    def _consume(self, row: dict[str, Any], projection: dict[str, Any]) -> None:
        entry = self._admission
        require(entry is not None and all(actual is held for actual, held in zip(entry[:5],
                    (self, self._wire, self._scope, self._child, row))) and entry[5] is self._query_invocation and
                any(entry[6] is guard for guard in self._guards),
                "Historical/foreign/replayed values cannot admit this held local stage")
        self._guard(row, "consume-while-held")
        self._held(row)
        require(self._admission is entry, "Admission retired during actual currentness")
        self._progress[row["slot"]]["useRef"] = self._publish(f"use-{row['slot']:03d}.json", encoded(dict(
            kind="historical-local-Native-Root-authored-case-use", originalKey=row["originalKey"], slot=row["slot"],
            semanticDeclaration=projection["semanticDeclaration"], caseProofRef=self._progress[row["slot"]]["proofRef"],
            actualGuardRef=self._progress[row["slot"]]["guardRefs"][-1],
            liveAdmissionSerialized=False, centralCurrentAdmissionProved=False, **ORIGIN_GATES)))

    def retire_before_release(self, row: dict[str, Any]) -> None:
        self._held(row)
        require(self._admission is not None and self._progress[row["slot"]]["useRef"] is not None,
                "Actual local use must precede normal release")
        try:
            self._guard(row, "before-normal-release")
        finally:
            self._admission = None
            self._progress[row["slot"]]["admissionRetired"] = True
        self._ledger()

    def observe_normal_retirement(self, row: dict[str, Any], raw: bytes) -> None:
        require(self._active is row and self._admission is None and
                self._progress[row["slot"]]["admissionRetired"], "Admission must retire before actual unmount")
        value = expect_event(decode(raw), "case-closed", row)
        require(value["normalOwnersRetired"] is True and value["localHistory"]["status"] == "accepted",
                "Actual normal retirement required; accepted past is preserved")
        self._progress[row["slot"]]["normalRetirementRef"] = self._publish(f"retired-{row['slot']:03d}.json", raw)
        self._active = None; self._query_invocation = None; self._guards = []
        self._completed += 1
        self._ledger()

    def fail(self, cause: Exception) -> None:
        self._failure = self._failure or repr(cause)
        self._admission = None
        if self._active is not None:
            self._progress[self._active["slot"]]["failure"] = self._failure
            self._progress[self._active["slot"]]["admissionRetired"] = True

    def snapshot(self) -> dict[str, Any]:
        return dict(kind="historical-local-Native-Root-authored-case-progress", originalRows=self._progress,
            originalRosterCount=FULL_ROSTER, completedLocalUsesAndRetirements=self._completed,
            activeSlot=None if self._active is None else self._active["slot"], failure=self._failure,
            retainedLastLiteral=self._last_literal, liveAdmissionSerialized=False,
            centralCurrentAdmissionProved=False, wholePairedCohortQualified=False, **ORIGIN_GATES)

    def _ledger(self) -> None:
        self._journal.publish(f"ledger-{self._revision:06d}.json", encoded(self.snapshot()))
        self._revision += 1

    def require_complete(self) -> None:
        require(self._failure is None and self._active is None and self._admission is None and
                self._completed == SUPPORTED_ROSTER, "Whole original70 local cases must retire normally")
        require(all(row["useRef"] and row["normalRetirementRef"] and row["admissionRetired"]
                    for row in self._progress if row["supported"]) and
                all(not row["queryAttempted"] and row["proofRef"] is None and row["useRef"] is None
                    for row in self._progress if not row["supported"]),
                "All280 original case dispositions required")


def main() -> int:
    return _run(_arguments(authored_case=True), _RootProfile.authored_case)


if __name__ == "__main__":
    raise SystemExit(main())
