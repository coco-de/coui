"""Fixed Native CASE12 Root entry and held local receiving consumer.

Execute only inside the existing canonical job scope. Reuses the normal parent
and actual Darwin peer admission; creates no second supervisor. Case book and
all publications are data. This private consumer is created by the known parent
with its actual Wire/Scope/Popen while Dart owners remain mounted. Its admission
is retired before release and is never serialized or reconstructed from files.
The later Python phase index is audit-only; central/frame proof is unproved.
"""
from __future__ import annotations

import base64
import math
from pathlib import Path
import struct
import subprocess
from typing import Any
import zlib

from tool.parity.src.source.native_docs_live_source_parent import (
    Failure, FULL_ROSTER, SUPPORTED_ROSTER, ORIGIN_GATES, Journal, PinnedFile,
    Scope, Wire, _NativeOriginArchive, _RootProfile, _arguments, _run,
    _viewport_frame_spec, closed, decode, encoded, expect_event, process_identity, require, sha,
)

QUANTITY = "docs-original-variant-row-authored-button-case-v1"
NAMESPACE = "docs-authored-variant-row-case-v1"
CONTROL_NAMESPACE = "docs-native-authored-variant-row-case-control-v1"
ENTRY = "test/parity/capture_docs_variant_row_authored_case.dart"
RASTER_POLICY = "actual-held-Button-logical-root-rectangle-v1"
RASTER_LIMITATIONS = [
    "Exterior shadow and focus paint are unproved.",
    "Ancestor backdrop and compositing correspondence are unproved.",
    "Canonical constraint correspondence is unproved.",
    "Cross-renderer scale and crop correspondence are unproved.",
]


def _png_dimensions(raw: bytes, width: int, height: int) -> None:
    """Verify bounded PNG checksums/scanlines and original raster dimensions.

    The held Dart reader also decodes the actual PNG with the engine codec.
    """
    require(raw.startswith(b"\x89PNG\r\n\x1a\n"), "Actual PNG signature required")
    cursor, header, ended, data = 8, None, False, bytearray()
    while cursor < len(raw):
        require(cursor + 12 <= len(raw), "Truncated PNG chunk")
        length = struct.unpack(">I", raw[cursor:cursor + 4])[0]
        kind = raw[cursor + 4:cursor + 8]
        end = cursor + 12 + length
        require(end <= len(raw), "Truncated PNG payload")
        payload = raw[cursor + 8:end - 4]
        require(zlib.crc32(kind + payload) & 0xffffffff ==
                struct.unpack(">I", raw[end - 4:end])[0], "PNG CRC changed")
        if header is None:
            require(kind == b"IHDR" and length == 13, "PNG starts with one IHDR")
            header = struct.unpack(">IIBBBBB", payload)
            w, h, depth, color, compression, filtering, interlace = header
            require((w, h) == (width, height) and compression == filtering == interlace == 0 and
                    color in {0, 2, 3, 4, 6} and
                    depth in ({1, 2, 4, 8, 16} if color == 0 else
                              {1, 2, 4, 8} if color == 3 else {8, 16}),
                    "PNG decoded dimensions/format changed")
        elif kind == b"IDAT":
            data.extend(payload)
        elif kind == b"IEND":
            require(length == 0 and end == len(raw), "PNG trailing/terminal data changed")
            ended = True
        else:
            require(kind != b"IHDR" and (kind == b"PLTE" or kind[0] & 32),
                    "Unknown/repeated critical PNG chunk")
        cursor = end
    require(ended and header is not None and data, "Complete PNG data required")
    _, _, depth, color, _, _, _ = header
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[color]
    stride = (width * depth * channels + 7) // 8 + 1
    # Bound expansion before decompressing; this is the existing wire ceiling,
    # not a new larger raster/resource budget.
    require(stride * height <= 16777216, "PNG decoded bytes exceed retained frame bound")
    decoder = zlib.decompressobj()
    pixels = decoder.decompress(bytes(data), stride * height + 1)
    require(len(pixels) == stride * height and decoder.eof and
            not decoder.unused_data and not decoder.unconsumed_tail and
            all(pixels[row * stride] <= 4 for row in range(height)),
            "PNG scanline stream changed")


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


class _HeldNativeAuthoredCase:
    """The exact archive admission, never a decoded receipt or a Dart owner.

    A parent session may retain this while the actual SDK/socket stay open.
    Only the archive's currently registered instance can issue operations.
    """
    def __init__(self, archive: _NativeAuthoredCaseArchive, row: dict[str, Any],
                 projection: dict[str, Any]):
        self._archive, self._row, self._projection = archive, row, projection
        self._admission = archive._admission
        self._session = None

    def _operate(self, operation: Any) -> None:
        archive = self._archive
        require(archive._held_case is self and self._admission is not None and
                archive._admission is self._admission,
                "This exact unretired held case is required")
        try:
            operation()
        except Exception as error:
            archive.fail(error)
            if self._session is not None:
                self._session._fail(error)
            raise

    def require_current(self) -> None:
        self._operate(lambda: self._archive._guard(self._row, "held-session-current"))

    def consume(self) -> None:
        def consume() -> None:
            require(self._archive._progress[self._row["slot"]]["useRef"] is None,
                    "A held case can be consumed only once")
            self._archive._consume(self._row, self._projection)
            self._archive._ledger()
            if self._archive._frame_pin is not None:
                self._archive._guard(self._row, "viewport-frame-after-ledger")
                self._archive._held(self._row)
                require(self._archive._admission is self._admission,
                        "Viewport case retired during its actual ledger")
            if self._archive._selected_logical_surface:
                self._archive._guard(self._row, "logical-surface-after-ledger")
                self._archive._held(self._row)
                require(self._archive._admission is self._admission,
                        "Logical surface retired during its actual ledger")
        self._operate(consume)

    def _retire_before_release(self) -> None:
        self._operate(lambda: self._archive.retire_before_release(self._row))


class _NativeAuthoredCaseArchive:
    def __init__(self, wire: Wire, journal: Journal, origin: _NativeOriginArchive,
                 scope: Scope, child: subprocess.Popen[bytes], case_pin: PinnedFile,
                 rows: list[dict[str, Any]], *, selected_root_raster: bool = False,
                 viewport_frame_pin: PinnedFile | None = None,
                 selected_logical_surface: bool = False):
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
        self._held_case = None
        self._query_invocation = None
        self._guards = []
        self._failure = None
        self._revision = self._completed = 0
        self._pins: list[PinnedFile] = []
        self._last_literal = None
        require(type(selected_root_raster) is bool, "Exact raster opt-in required")
        require(type(selected_logical_surface) is bool and
                (not selected_logical_surface or selected_root_raster),
                "Logical surface requires the explicit actual selected-root capture owner")
        self._selected_root_raster = selected_root_raster
        self._selected_logical_surface = selected_logical_surface
        self._raster_key = "selectedLogicalSurfaceRaster" if selected_logical_surface else "selectedRootRaster"
        require(viewport_frame_pin is None or type(viewport_frame_pin) is PinnedFile and
                not selected_root_raster, "Exclusive pinned whole-viewport mode required")
        self._frame_pin = viewport_frame_pin
        if viewport_frame_pin is not None:
            self._frame_spec = _viewport_frame_spec(viewport_frame_pin.raw)
            viewport_frame_pin.require_current()
            for progress in self._progress:
                progress["viewportFrame"] = dict(attempted=False, rawRef=None, pngRef=None, receiptRef=None)
        if selected_root_raster:
            for progress in self._progress:
                progress[self._raster_key] = dict(
                    attempted=False, rawRef=None, pngRef=None, receiptRef=None)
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
        if self._frame_pin is not None:
            self._frame_pin.require_current()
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
        self.acquire_held_case(row).consume()

    def acquire_held_case(self, row: dict[str, Any]) -> _HeldNativeAuthoredCase:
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
            self._held_case = _HeldNativeAuthoredCase(self, row, value)
            return self._held_case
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
        self._validate_current(value, row)
        progress["guardRefs"].append(dict(purpose=purpose, rawRef=ref))
        return invocation

    def _validate_current(self, value: Any, row: dict[str, Any]) -> None:
        progress = self._progress[row["slot"]]
        closed(value, {"schemaVersion", "kind", "namespace", "runId", "originalKey", "slot",
            "platform", "authoredCaseSha256", "projectionValueSha256", "projectionLiteralSha256", *ORIGIN_GATES})
        require(value["schemaVersion"] == 1 and value["kind"] == "historical-docs-authored-case-currentness" and
                value["namespace"] == NAMESPACE and value["runId"] == self._wire.run_id and
                value["originalKey"] == row["originalKey"] and type(value["slot"]) is int and
                value["slot"] == row["slot"] and value["platform"] == "flutter" and
                value["authoredCaseSha256"] == self._book["originalRows"][row["slot"]]["authoredCaseSha256"] and
                value["projectionLiteralSha256"] == progress["rawCaseRef"]["sha256"] and
                all(value[key] is False for key in ORIGIN_GATES), "Actual held case currentness changed")

    def _consume(self, row: dict[str, Any], projection: dict[str, Any]) -> None:
        entry = self._admission
        require(entry is not None and all(actual is held for actual, held in zip(entry[:5],
                    (self, self._wire, self._scope, self._child, row))) and entry[5] is self._query_invocation and
                any(entry[6] is guard for guard in self._guards),
                "Historical/foreign/replayed values cannot admit this held local stage")
        self._guard(row, "consume-while-held")
        self._held(row)
        require(self._admission is entry, "Admission retired during actual currentness")
        if self._selected_root_raster:
            self._capture_selected_root_raster(row)
            self._held(row)
            require(self._admission is entry, "Admission retired during raster storage")
        if self._frame_pin is not None:
            self._capture_viewport_frame(row)
            self._held(row)
            require(self._admission is entry, "Admission retired during viewport storage")
        self._progress[row["slot"]]["useRef"] = self._publish(f"use-{row['slot']:03d}.json", encoded(dict(
            kind="historical-local-Native-Root-authored-case-use", originalKey=row["originalKey"], slot=row["slot"],
            semanticDeclaration=projection["semanticDeclaration"], caseProofRef=self._progress[row["slot"]]["proofRef"],
            actualGuardRef=self._progress[row["slot"]]["guardRefs"][-1],
            **({self._raster_key + "Ref": self._progress[row["slot"]][self._raster_key]["receiptRef"]}
               if self._selected_root_raster else {}),
            **({"viewportFrameRef": self._progress[row["slot"]]["viewportFrame"]["receiptRef"]}
               if self._frame_pin is not None else {}),
            liveAdmissionSerialized=False, centralCurrentAdmissionProved=False, **ORIGIN_GATES)))
        if self._frame_pin is not None or self._selected_logical_surface:
            self._held(row)
            require(self._admission is entry, "Viewport admission retired during use publication")

    def _capture_viewport_frame(self, row: dict[str, Any]) -> None:
        progress = self._progress[row["slot"]]["viewportFrame"]
        require(not progress["attempted"] and self._admission is not None,
                "One actual admitted whole-viewport capture required")
        progress["attempted"] = True
        result, actual_wire = self._invoke(row, "capture-viewport-frame", "viewport-frame", "frameLiteral")
        _, raw_ref, value = result
        progress["rawRef"] = raw_ref
        wire_ref = PinnedFile.read(self._wire.journal.path /
            f"wire-{self._wire.sequence - 1:06d}.bin", sha(actual_wire)).ref()
        closed(value, {"schemaVersion", "kind", "namespace", "runId", "originalKey", "slot",
            "platform", "authoredCaseSha256", "requestSha256", "beforeCurrentnessLiteral",
            "afterCurrentnessLiteral", "frame", *ORIGIN_GATES})
        item = self._book["originalRows"][row["slot"]]
        require(type(value["schemaVersion"]) is int and value["schemaVersion"] == 1 and
                value["kind"] == "historical-local-Native-VariantRow-viewport-frame" and
                value["namespace"] == CONTROL_NAMESPACE and value["runId"] == self._wire.run_id and
                value["originalKey"] == row["originalKey"] and type(value["slot"]) is int and
                value["slot"] == row["slot"] and value["platform"] == "flutter" and
                value["authoredCaseSha256"] == item["authoredCaseSha256"] and
                value["requestSha256"] == item["originalRequestValueSha256"] and
                all(value[key] is False for key in ORIGIN_GATES), "Original viewport envelope changed")
        for name in ["beforeCurrentnessLiteral", "afterCurrentnessLiteral"]:
            require(type(value[name]) is str, "Actual viewport currentness literal required")
            self._validate_current(decode(value[name].encode("utf-8")), row)
        frame = closed(value["frame"], {"schemaVersion", "kind", "quantityId", "spec", "frame",
            "frameToViewTransform", "componentToFrameTransform", "logicalRootSize",
            "actualFrameConstraints", "view", "normalSceneFactoryCalls", "requestValueSha256",
            "bodyCaseValueSha256", "finiteBoundaryOnly", "raster", *ORIGIN_GATES})
        require(type(frame["schemaVersion"]) is int and frame["schemaVersion"] == 1 and
                frame["kind"] == "local-held-Native-VariantRow-viewport-frame" and
                frame["quantityId"] == self._frame_spec["quantityId"] and
                _viewport_frame_spec(encoded(frame["spec"])) == self._frame_spec and
                type(frame["normalSceneFactoryCalls"]) is int and frame["normalSceneFactoryCalls"] == 1 and
                frame["requestValueSha256"] == item["originalRequestValueSha256"] and
                frame["bodyCaseValueSha256"] == item["originalBodyCaseValueSha256"] and
                frame["finiteBoundaryOnly"] is True and
                all(frame[key] is False for key in ORIGIN_GATES), "Held viewport owner/spec/source changed")
        def finite(v: Any) -> bool:
            return type(v) in {int, float} and math.isfinite(v)
        rectangle = closed(frame["frame"], {"x", "y", "width", "height"})
        require(all(finite(v) for v in rectangle.values()) and
                rectangle == dict(x=0, y=0, width=800, height=1200), "Actual full viewport rectangle changed")
        identity = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
        for name in ["frameToViewTransform", "componentToFrameTransform"]:
            transform = frame[name]
            require(type(transform) is list and len(transform) == 16 and all(finite(v) for v in transform),
                    "Actual viewport transform required")
        require(frame["frameToViewTransform"] == identity, "Actual viewport origin/scale changed")
        logical_root = closed(frame["logicalRootSize"], {"width", "height"})
        require(all(finite(v) and v > 0 for v in logical_root.values()), "Actual logical root size required")
        constraints = closed(frame["actualFrameConstraints"], {"minWidth", "maxWidth", "minHeight", "maxHeight"})
        require(all(finite(v) for v in constraints.values()) and
                constraints == dict(minWidth=800, maxWidth=800, minHeight=1200, maxHeight=1200),
                "Actual tight viewport constraints changed")
        view = closed(frame["view"], {"physicalSize", "devicePixelRatio"})
        physical = closed(view["physicalSize"], {"width", "height"})
        require(all(finite(v) for v in physical.values()) and finite(view["devicePixelRatio"]) and
                physical == dict(width=800, height=1200) and view["devicePixelRatio"] == 1,
                "Actual 800x1200 DPR1 view required")
        raster = closed(frame["raster"], {"pixelRatio", "width", "height", "pngBytes", "pngSha256", "pngBase64"})
        require(all(type(raster[k]) is int for k in ["pixelRatio", "width", "height", "pngBytes"]) and
                (raster["pixelRatio"], raster["width"], raster["height"]) == (1, 800, 1200) and
                0 < raster["pngBytes"] <= 16777216 and type(raster["pngBase64"]) is str,
                "Actual bounded viewport PNG required")
        png = base64.b64decode(raster["pngBase64"], validate=True)
        require(base64.b64encode(png).decode("ascii") == raster["pngBase64"] and
                len(png) == raster["pngBytes"] and sha(png) == raster["pngSha256"],
                "Actual viewport PNG literal changed")
        _png_dimensions(png, 800, 1200)
        self._held(row)
        progress["pngRef"] = self._publish(f"viewport-frame-{row['slot']:03d}.png", png)
        self._guard(row, "viewport-frame-after-storage")
        self._held(row)
        metadata = {**frame, "raster": {k: v for k, v in raster.items() if k != "pngBase64"}}
        progress["receiptRef"] = self._publish(f"viewport-frame-{row['slot']:03d}.json", encoded(dict(
            kind="historical-Root-stored-Native-VariantRow-viewport-frame", originalKey=row["originalKey"],
            slot=row["slot"], viewportFrameSpecRef=self._frame_pin.ref(), rawFrameRef=raw_ref,
            pngRef=progress["pngRef"], metadata=metadata, actualWireRef=wire_ref,
            actualPostStoreGuardRef=self._progress[row["slot"]]["guardRefs"][-1],
            liveAdmissionSerialized=False, centralCurrentAdmissionProved=False, **ORIGIN_GATES)))
        self._held(row)

    def _capture_selected_root_raster(self, row: dict[str, Any]) -> None:
        logical = self._selected_logical_surface
        name = "selected-logical-surface" if logical else "selected-root-raster"
        progress = self._progress[row["slot"]][self._raster_key]
        require(not progress["attempted"] and self._admission is not None,
                "One held admitted raster attempt required")
        progress["attempted"] = True
        result, actual_wire = self._invoke(row, "capture-" + name, name, "rasterLiteral")
        invocation, raw_ref, value = result
        progress["rawRef"] = raw_ref
        actual_wire_ref = PinnedFile.read(self._wire.journal.path /
            f"wire-{self._wire.sequence - 1:06d}.bin", sha(actual_wire)).ref()
        closed(value, {"schemaVersion", "kind", "namespace", "runId", "originalKey", "slot",
            "platform", "authoredCaseSha256", "requestSha256", "beforeCurrentnessLiteral",
            "afterCurrentnessLiteral", "raster", *ORIGIN_GATES,
            *({"beforeLogicalSurface", "afterLogicalSurface"} if logical else set())})
        item = self._book["originalRows"][row["slot"]]
        require(type(value["schemaVersion"]) is int and value["schemaVersion"] == 1 and value["kind"] == "historical-local-Native-" + name and
                value["namespace"] == CONTROL_NAMESPACE and value["runId"] == self._wire.run_id and
                value["originalKey"] == row["originalKey"] and type(value["slot"]) is int and
                value["slot"] == row["slot"] and value["platform"] == "flutter" and
                value["authoredCaseSha256"] == item["authoredCaseSha256"] and
                value["requestSha256"] == item["originalRequestValueSha256"] and
                all(value[key] is False for key in ORIGIN_GATES), "Actual raster case changed")
        for key in ["beforeCurrentnessLiteral", "afterCurrentnessLiteral"]:
            require(type(value[key]) is str, "Whole actual raster guard literal required")
            self._validate_current(decode(value[key].encode("utf-8")), row)
        if logical:
            for key in ["beforeLogicalSurface", "afterLogicalSurface"]:
                self._validate_logical_surface(value[key], row)
            require(value["beforeLogicalSurface"] == value["afterLogicalSurface"],
                    "Actual local logical source/roles changed across capture")
        metadata = value["raster"]
        closed(metadata, {"schemaVersion", "kind", "policy", "targetRole", "boundaryRole",
            "sceneFactoryCalls", "logicalRootSize", "rootBoundsInBoundary",
            "componentToBoundaryTransform", "boundaryLogicalSize", "rootConstraints",
            "view", "raster", "limitations", *ORIGIN_GATES,
            *({"logicalSurface"} if logical else set())})
        require(type(metadata["schemaVersion"]) is int and metadata["schemaVersion"] == 1 and metadata["kind"] == "local-held-Native-" + name and
                metadata["policy"] == RASTER_POLICY and
                metadata["targetRole"] == "same-held-normal-Button.logical-root" and
                metadata["boundaryRole"] == "initial-normal-stage-capture-infrastructure" and
                type(metadata["sceneFactoryCalls"]) is int and metadata["sceneFactoryCalls"] == 1 and
                metadata["limitations"] == RASTER_LIMITATIONS and
                all(metadata[key] is False for key in ORIGIN_GATES), "Local raster policy changed")
        if logical:
            require(metadata["logicalSurface"] == value["afterLogicalSurface"],
                    "Stored raster must retain the same actual logical source/roles")
        def finite(value: Any) -> bool:
            return type(value) in {int, float} and math.isfinite(value)
        root = closed(metadata["logicalRootSize"], {"width", "height"})
        boundary = closed(metadata["boundaryLogicalSize"], {"width", "height"})
        bounds = closed(metadata["rootBoundsInBoundary"], {"left", "top", "width", "height"})
        require(all(finite(v) for v in [*root.values(), *boundary.values(), *bounds.values()]) and
                all(v > 0 for v in [*root.values(), *boundary.values()]) and
                bounds["width"] == (bounds["left"] + root["width"]) - bounds["left"] and
                bounds["height"] == (bounds["top"] + root["height"]) - bounds["top"] and
                bounds["left"] >= 0 and bounds["top"] >= 0 and
                bounds["left"] + bounds["width"] <= boundary["width"] and
                bounds["top"] + bounds["height"] <= boundary["height"], "Actual root rectangle changed")
        transform = metadata["componentToBoundaryTransform"]
        require(type(transform) is list and len(transform) == 16 and all(finite(v) for v in transform) and
                transform == [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, bounds["left"], bounds["top"], 0, 1],
                "Root transform is not the declared translation-only quantity")
        constraints = closed(metadata["rootConstraints"], {"minWidth", "maxWidth", "minHeight", "maxHeight"})
        for axis in ["Width", "Height"]:
            minimum, maximum = constraints["min" + axis], constraints["max" + axis]
            require(finite(minimum) and minimum >= 0 and
                    (maximum == "infinity" or finite(maximum) and maximum >= minimum) and
                    root[axis.lower()] >= minimum and
                    (maximum == "infinity" or root[axis.lower()] <= maximum),
                    "Invalid actual root constraints")
        view = closed(metadata["view"], {"physicalSize", "devicePixelRatio"})
        size = closed(view["physicalSize"], {"width", "height"})
        require(all(finite(v) for v in size.values()) and
                finite(view["devicePixelRatio"]) and
                size == {"width": 800, "height": 1200} and view["devicePixelRatio"] == 1,
                "Original normal capture view changed")
        raster = closed(metadata["raster"], {"pixelRatio", "rounding", "width", "height", "pngBytes", "pngSha256", "pngBase64"})
        require(type(raster["pixelRatio"]) is int and raster["pixelRatio"] == 1 and
                raster["rounding"] == "ceil-width-and-height" and
                type(raster["width"]) is int and type(raster["height"]) is int and
                (raster["width"], raster["height"]) == (math.ceil(bounds["width"]), math.ceil(bounds["height"])) and
                type(raster["pngBase64"]) is str, "Actual raster dimensions changed")
        png = base64.b64decode(raster["pngBase64"], validate=True)
        require(base64.b64encode(png).decode("ascii") == raster["pngBase64"] and
                type(raster["pngBytes"]) is int and len(png) == raster["pngBytes"] and
                sha(png) == raster["pngSha256"], "Actual PNG literal bytes changed")
        _png_dimensions(png, raster["width"], raster["height"])
        self._held(row)
        prefix = "logical-surface" if logical else "selected-root"
        progress["pngRef"] = self._publish(f"{prefix}-{row['slot']:03d}.png", png)
        self._guard(row, "after-durable-" + name)
        self._held(row)
        metadata_without_bytes = {**metadata, "raster": {k: v for k, v in raster.items() if k != "pngBase64"}}
        progress["receiptRef"] = self._publish(f"{prefix}-{row['slot']:03d}.json", encoded(dict(
            kind="historical-Root-stored-Native-" + name, originalKey=row["originalKey"],
            slot=row["slot"], rawRasterRef=raw_ref, pngRef=progress["pngRef"], metadata=metadata_without_bytes,
            actualWireRef=actual_wire_ref,
            actualPostStoreGuardRef=self._progress[row["slot"]]["guardRefs"][-1],
            liveAdmissionSerialized=False, centralCurrentAdmissionProved=False, **ORIGIN_GATES)))
        if logical:
            self._held(row)

    def _validate_logical_surface(self, value: Any, row: dict[str, Any]) -> None:
        # These correlated bytes describe the current operation. They never
        # construct the private held owner, admission or Dart authenticator.
        closed(value, {"schemaVersion", "kind", "recipe", "roles", "sourceOrigin", *ORIGIN_GATES})
        item = self._book["originalRows"][row["slot"]]
        body = self._origin.book["cases"][row["slot"]]
        # Recipe/roles belong to the original fixed surface declaration, not Button props.
        expected_recipe = dict(recipe="original-variant-row-Button-plainText-v1", key=row["originalKey"],
            requestSha256=item["originalRequestValueSha256"], bodyCaseSha256=item["originalBodyCaseValueSha256"],
            sceneValueSha256=body["sceneValueSha256"], sceneMetadataSha256=body["sceneMetadataSha256"],
            sourceAuthenticated=False, sharedCaseAuthenticated=False, sharedFrameProved=False,
            pairEligible=False, cropCorrespondenceProved=False)
        origin_ref = self._origin.rows[row["slot"]]["rawProjectionRef"]
        require(origin_ref is not None, "This actual retained origin query must precede logical capture")
        origin_pin = self._origin._pin(origin_ref)
        require(type(value["schemaVersion"]) is int and value["schemaVersion"] == 1 and
                value["kind"] == "historical-held-original-Button-logical-surface" and
                value["recipe"] == expected_recipe and
                value["roles"] == dict(normalEntry="renderFlutterScene",
                    geometry="original-Button-RenderBox", paint="unique-production-DecoratedBox",
                    padding="actual-retained-RenderPadding",
                    text="original-Button.child-Text-RichText-RenderParagraph") and
                value["sourceOrigin"] == decode(origin_pin.raw) and
                all(value[key] is False for key in ORIGIN_GATES),
                "Original recipe/roles and the whole17 actual local source dispositions must remain current")
        origin_pin.require_current()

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
            **({"viewportFrameSpecRef": self._frame_pin.ref()} if self._frame_pin is not None else {}),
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
        if self._selected_root_raster:
            require(all(item[self._raster_key]["attempted"] and
                        item[self._raster_key]["rawRef"] and
                        item[self._raster_key]["pngRef"] and
                        item[self._raster_key]["receiptRef"]
                        for item in self._progress if item["supported"]) and
                    all(not item[self._raster_key]["attempted"]
                        for item in self._progress if not item["supported"]),
                    "Opt-in requires all70 stored local rasters and untouched210 unsupported rows")
        if self._frame_pin is not None:
            self._frame_pin.require_current()
            require(all(item["viewportFrame"]["attempted"] and item["viewportFrame"]["rawRef"] and
                        item["viewportFrame"]["pngRef"] and item["viewportFrame"]["receiptRef"]
                        for item in self._progress if item["supported"]) and
                    all(not item["viewportFrame"]["attempted"] for item in self._progress if not item["supported"]),
                    "Opt-in requires all70 stored viewport frames and untouched210 unsupported rows")


def main() -> int:
    return _run(_arguments(authored_case=True), _RootProfile.authored_case)


if __name__ == "__main__":
    raise SystemExit(main())
