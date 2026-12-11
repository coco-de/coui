"""Fixed opt-in Root retaining the actual Native and Web local owners.

Neither the control channel nor this historical audit is an admission port.
The Native session and Web transport are constructed here from fixed code;
their actual held objects never come from a configuration, response or file.
The ordinary sequential coordinator remains a separate, unchanged entry.
"""
from __future__ import annotations

import argparse
import dataclasses
from pathlib import Path
from typing import Any
from urllib.parse import unquote_to_bytes

from tool.parity.src.source.docs_authored_case_http import _OwnedDocsHTTP
from tool.parity.src.source.docs_authored_case_root import _NATIVE_ARGUMENTS, _viewport_fragment
from tool.parity.src.source.docs_web_held_transport import _WebHeldTransport
from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Journal, ORIGIN_GATES, PROFILE, PinnedFile, Scope,
    _NativeAuthoredCaseSession, _viewport_frame_input, closed, decode, encoded,
    git_epoch, require, require_disjoint_output, roster, sha,
)

_FIXED_SOURCES = (
    "tool/parity/src/source/docs_held_case_root.py",
    "tool/parity/src/source/docs_authored_case_root.py",
    "tool/parity/src/source/docs_authored_case_http.py",
    "tool/parity/src/source/docs_web_held_transport.py",
    "tool/parity/src/source/native_docs_live_source_parent.py",
    "tool/parity/src/source/native_docs_authored_case_parent.py",
    "tool/parity/src/web/ego_docs_held_case_host.mjs",
    "tool/parity/src/web/ego_docs_authored_case_worker.mjs",
    "tool/parity/src/web/ego_docs_source_origin_worker.mjs",
    "tool/parity/src/web/ego_docs_live_source_control_worker.mjs",
)
_WEB_SELECTION = {"space", "page", "nativeQualificationRef", "caseRunOptions",
                  "requiredInputs", "auditOutputDirectory"}


def _no_runtime_errors(value: Any) -> None:
    """Include worker-drained buffers, rather than only the host's last drain."""
    if type(value) is dict:
        require(value.get("method") != "Runtime.exceptionThrown" and not (
            value.get("method") == "Runtime.consoleAPICalled" and
            type(value.get("params")) is dict and value["params"].get("type") == "error"),
            "Actual unfiltered browser runtime error retained")
        for child in value.values():
            _no_runtime_errors(child)
    elif type(value) is list:
        for child in value:
            _no_runtime_errors(child)


class _HeldRoot:
    def __init__(self, configuration: PinnedFile):
        value = decode(configuration.raw)
        logical = value.get("kind") == "Root-preselected-authored-case-held-logical-surface-v1" if type(value) is dict else False
        c = closed(value, {"kind", "operator", "automaticRetry", "forcedKill",
            "centralCurrentAdmissionProved", "deadlineUnixMilliseconds", "cleanupMilliseconds",
            "sourceRoot", "sourceHead", "sourceTree", "requiredInputs", "outputDirectory",
            "httpResources", "faviconRoutes", "nativeArguments", "webPhase", "egoCLIRef",
            "documents", *({"viewportFrameSpecRef"} if not logical else set()), *ORIGIN_GATES})
        require(c["kind"] in {"Root-preselected-authored-case-held-v1",
                "Root-preselected-authored-case-held-logical-surface-v1"} and c["operator"] == "Root" and
                c["automaticRetry"] is False and c["forcedKill"] is False and
                c["centralCurrentAdmissionProved"] is False and
                all(c[key] is False for key in ORIGIN_GATES) and c["cleanupMilliseconds"] == 60000,
                "Explicit bounded non-authoritative held Root selection required")
        self._c, self._source = c, Path(c["sourceRoot"])
        self._logical_surface = logical
        self._scope = Scope.capture()
        self._deadline = Deadline(c["deadlineUnixMilliseconds"], c["cleanupMilliseconds"])
        require(self._source.is_absolute() and git_epoch(self._source) == (c["sourceHead"], c["sourceTree"]),
                "Current fixed Root source required")
        self._inputs = [configuration]
        require(type(c["requiredInputs"]) is list, "Actual critical input list required")
        for ref in c["requiredInputs"]:
            self._inputs.append(self._read_ref(ref))
        require(len({pin.path for pin in self._inputs}) == len(self._inputs),
                "Critical input paths must be unique")
        require({self._source / path for path in _FIXED_SOURCES} <= {pin.path for pin in self._inputs},
                "All fixed consumer/transport sources must be directly pinned")
        self._frame = None if logical else _viewport_frame_input(c["viewportFrameSpecRef"])
        if not logical:
            self._selected_pin(c["viewportFrameSpecRef"])
        self._web_selection = closed(c["webPhase"], _WEB_SELECTION)
        self._args, self._rows, self._fragments = self._prepare()
        output = Path(c["outputDirectory"])
        require_disjoint_output(output, [self._source, *[pin.path for pin in self._inputs]])
        # HTTP takes/retains each actual per-path pin once at start, validates it
        # on each GET, and joins it into the final bookend. Never scan ~2GB of
        # HTML on each held command or add those bodies to Web critical inputs.
        self._http_inputs: list[PinnedFile] = []
        resource_paths = {Path(item["ref"]["path"]) for item in c["httpResources"]}
        require(not resource_paths.intersection(pin.path for pin in self._inputs),
                "HTTP payloads must use their actual HTTP closure, not duplicate critical pins")
        self._journal = Journal(output)
        self._cleanup: list[str] = []
        self._http = _OwnedDocsHTTP(scope=self._scope, deadline=self._deadline, journal=self._journal,
            inputs=self._http_inputs, cleanup_errors=self._cleanup)
        self._native = self._web = self._active_control = None
        self._native_finished = self._web_finished = False
        self._failure: BaseException | None = None
        self._completed = []
        self._web_eof = None
        self._state = "new"

    @staticmethod
    def _read_ref(ref: Any) -> PinnedFile:
        closed(ref, {"path", "sha256", "bytes", "mode"})
        selected = PinnedFile.read(Path(ref["path"]), ref["sha256"])
        require(selected.ref() == ref, "Exact current input ref changed")
        return selected

    def _selected_pin(self, ref: dict[str, Any]) -> PinnedFile:
        matches = [pin for pin in self._inputs if pin.ref() == ref]
        require(len(matches) == 1, "Selected input must be a direct actual critical pin")
        return matches[0]

    def _prepare(self) -> tuple[argparse.Namespace, list[dict[str, Any]], list[str]]:
        c, web = self._c, self._web_selection
        optional = {"selected-root-raster"} if "selected-root-raster" in c["nativeArguments"] else set()
        selected = closed(c["nativeArguments"], _NATIVE_ARGUMENTS | optional)
        require((self._logical_surface and optional and selected["selected-root-raster"] is True) or
                (not self._logical_surface and (not optional or
                 type(selected["selected-root-raster"]) is bool and selected["selected-root-raster"] is False)),
                "Held mode requires its exact exclusive capture selection")
        require(selected["worktree"] == str(self._source) and selected["source-head"] == c["sourceHead"] and
                selected["source-tree"] == c["sourceTree"] and
                selected["deadline-unix-milliseconds"] == c["deadlineUnixMilliseconds"] and
                selected["cleanup-milliseconds"] == c["cleanupMilliseconds"] and
                type(selected["maximum-frame-bytes"]) is int and selected["maximum-frame-bytes"] == 16777216,
                "Native must retain the same source, absolute clock and bound")
        args = argparse.Namespace(**{key.replace("-", "_"): value for key, value in selected.items()})
        for key in ["worktree", "flutter", "manifest", "book", "root_go", "output", "case_book"]:
            setattr(args, key, Path(getattr(args, key)))
        args.selected_root_raster = self._logical_surface
        if self._logical_surface:
            args.selected_logical_surface = True  # Fixed private caller, never a config-selected callback.
        else:
            args.viewport_frame_spec, args.viewport_frame_spec_sha256 = self._frame.path, sha(self._frame.raw)
        def selected_input(name):
            path, digest = selected[name], selected[name + "-sha256"]
            pins = [pin for pin in self._inputs if str(pin.path) == path and sha(pin.raw) == digest]
            require(len(pins) == 1, "Actual Native declaration/GO input must be directly pinned")
            return pins[0]
        manifest, body, case, go_pin = (selected_input(key) for key in ["manifest", "book", "case-book", "root-go"])
        go = decode(go_pin.raw)
        run = web["caseRunOptions"]["rootJournalOptions"]["run"]
        require(go["operator"] == "Root" and go["sourceHead"] == c["sourceHead"] and
                go["sourceTree"] == c["sourceTree"] and go["runId"] == run["runId"] and
                go["authoredCaseBookSha256"] == sha(case.raw), "Matching actual Native GO selection required")
        if self._logical_surface:
            require(go.get("selectedLogicalSurface") is True and go.get("selectedRootRaster") is True and
                    "viewportFrameSpecRef" not in go, "Explicit same-run logical Native GO required")
        else:
            require(go.get("viewportFrameSpecRef") == self._frame.ref() and
                    go.get("selectedRootRaster", False) is False and
                    go.get("selectedLogicalSurface", False) is False, "Matching viewport Native GO required")
        self._selected_pin(go["flutterRef"])
        require(go["flutterRef"]["path"] == str(args.flutter), "Actual Native SDK selection changed")
        options = web["caseRunOptions"]
        require(options["authoredCaseBookRef"] == case.ref() and
                ("selectedRootRaster" not in options or type(options["selectedRootRaster"]) is bool and
                 options["selectedRootRaster"] is False) and
                run["sourceHead"] == c["sourceHead"] and run["sourceTree"] == c["sourceTree"] and
                run["profile"] == PROFILE, "Both actual consumers must select the same complete original inputs")
        if self._logical_surface:
            require(options.get("selectedLogicalSurface") is True and "viewportFrameSpecRef" not in options,
                    "Web logical mode must exclude the viewport declaration")
        else:
            require(options["viewportFrameSpecRef"] == self._frame.ref() and
                    options.get("selectedLogicalSurface", False) is False,
                    "Web viewport selection cannot become another capture mode")
        for ref in [*web["requiredInputs"], web["nativeQualificationRef"], c["egoCLIRef"]]:
            self._selected_pin(ref)
        if not self._logical_surface:
            require(self._frame.ref() in web["requiredInputs"], "Web must directly guard the same actual frame input")
        rows = [row for row in roster(decode(manifest.raw), decode(body.raw)) if row["supported"]]
        docs = c["documents"]
        require(type(docs) is list and len(docs) == 70 and [row["slot"] for row in rows] == list(range(20, 90)),
                "Whole280 and the original70/unsupported210 must remain unchanged")
        routes = set()
        for item in c["httpResources"]:
            closed(item, {"route", "ref", "contentType"})
            require(item["route"] not in routes, "Unique fixed HTTP routes required")
            routes.add(item["route"])
        fragments = []
        for row, doc in zip(rows, docs):
            closed(doc, {"slot", "originalKey", "route", "fragment"})
            require(type(doc["slot"]) is int and doc["slot"] == row["slot"] and
                    doc["originalKey"] == row["originalKey"] and doc["route"] in routes,
                    "Actual original ordered70 normal documents required")
            bootstrap = decode(unquote_to_bytes(doc["fragment"]))["docsLiveSourceControl"]
            require(bootstrap == dict(schemaVersion=1, namespace="docs-live-source-control-v1", runId=go["runId"],
                sourceHead=c["sourceHead"], sourceTree=c["sourceTree"], manifestSha256=sha(manifest.raw),
                bodyBookSha256=sha(body.raw), profile=PROFILE, deadlineUnixMilliseconds=self._deadline.unix_ms,
                cleanupMilliseconds=self._deadline.cleanup_ms, originalKey=row["originalKey"], slot=row["slot"]),
                "Actual normal URL bootstrap must retain this same preselected run and input bytes")
            fragments.append(doc["fragment"] if self._logical_surface else
                             _viewport_fragment(doc["fragment"], doc, self._frame))
        require(len({doc["route"] for doc in docs}) == 70, "All70 distinct normal URLs required")
        output = Path(c["outputDirectory"])
        stores = [args.output, Path(web["auditOutputDirectory"]),
            Path(options["rootJournalOptions"]["outputDirectory"]),
            Path(options["originProofOutputDirectory"]), Path(options["caseOutputDirectory"])]
        for path in [output, *stores]:
            require(path.is_absolute() and path.resolve(strict=False) == path and not path.exists(),
                    "Physical fresh exclusive owned outputs required")
        require(all(path != output and path.is_relative_to(output) for path in stores) and
                all(not a.is_relative_to(b) and not b.is_relative_to(a)
                    for index, a in enumerate(stores) for b in stores[index + 1:]),
                "Native and four Web stores must be disjoint children of the actual Root output")
        return args, rows, fragments

    def _current(self, *, final: bool = False) -> None:
        self._scope.require_current()
        self._journal.require_current()
        self._deadline.remaining(final)
        for pin in [*self._inputs, *self._http_inputs] if final else self._inputs:
            pin.require_current()
        require(git_epoch(self._source) == (self._c["sourceHead"], self._c["sourceTree"]),
                "Actual held Root source changed")

    def _native_failure(self, cause: BaseException) -> None:
        # Fixed Python-only notifier: synchronously retire before the Native
        # generator waits for close/reporter drain. Never supplied by JSON.
        self._active_control = None
        self._deadline.begin_close()
        if self._web is not None:
            self._web.revoke(cause)

    def _start_http(self, held: Any) -> str:
        require(self._native is not None and self._native._held is held and
                self._native._state == "held" and self._native._resources.child.poll() is None,
                "Only this actual live Native held session may start HTTP")
        held.require_current()
        self._current()
        return self._http.start(self._c["httpResources"], self._c["faviconRoutes"])

    def _drive_case(self, native_held: Any, row: dict[str, Any]) -> None:
        require(self._active_control is None and self._native._held is native_held and
                native_held._row == row, "Only the actual ordered Native held case may overlap Web")
        self._current()
        web_held = self._web.acquire_next()
        require(web_held.slot == row["slot"] and web_held.original_key == row["originalKey"],
                "Both actual held owners must select this original")
        control = object()  # Private one-use local identity, never serialized as admission.
        self._active_control = control
        try:
            native_held.require_current()
            web_held.require_current()
            self._current()
            native_held.consume()
            native_logical = self._verify_native_logical_case(native_held, row) if self._logical_surface else None
            web_held.capture_and_store()
            native_held.require_current()
            web_held.require_current()
            self._current()
            if self._logical_surface:
                require(self._verify_native_logical_case(native_held, row) == native_logical,
                        "The same stored Native logical capture must remain held through Web post-current")
            require(self._active_control is control, "Root held control was revoked")
            self._active_control = None  # Before either producer may finish/release.
            self._web.finish_case(web_held)
            self._native.release_current()
            self._completed.append(dict(slot=row["slot"], originalKey=row["originalKey"],
                actualBothPostCurrentReturned=True, rootControlRetiredBeforeEitherRelease=True,
                **({"nativeLogicalSurfaceRef": native_logical} if self._logical_surface else {}),
                liveAdmissionSerialized=False, **ORIGIN_GATES))
            self._journal.publish(f"held-case-{row['slot']:03d}.json", encoded(self._completed[-1]))
        finally:
            self._active_control = None

    def _verify_native_logical_case(self, held: Any, row: dict[str, Any]) -> dict[str, Any]:
        # The actual fixed session still owns this private archive/admission.
        # A receipt is inspected only as data; it cannot create either object.
        archive = held._archive
        require(self._native._held is held and archive._held_case is held and
                held._admission is archive._admission and archive._admission is not None and
                archive._selected_logical_surface is True, "Actual held logical Native owner required")
        # Root and Native parse their declarations independently. Correlate
        # values, but pass only the actual Native owner's retained row object.
        native_row = held._row
        require(native_row["slot"] == row["slot"] and
                native_row["originalKey"] == row["originalKey"],
                "Native held original must match the Root declaration")
        archive._held(native_row)
        progress = archive._progress[native_row["slot"]]
        raster = progress["selectedLogicalSurfaceRaster"]
        require(progress["useRef"] is not None and progress["admissionRetired"] is False and
                raster["attempted"] is True and all(raster[key] is not None
                for key in ["rawRef", "pngRef", "receiptRef"]), "Actual stored logical Native capture required")
        receipt = decode(self._read_ref(raster["receiptRef"]).raw)
        require(receipt["kind"] == "historical-Root-stored-Native-selected-logical-surface" and
                receipt["slot"] == row["slot"] and receipt["originalKey"] == row["originalKey"] and
                receipt["pngRef"] == raster["pngRef"] and receipt["rawRasterRef"] == raster["rawRef"] and
                all(receipt[key] is False and receipt["metadata"][key] is False for key in ORIGIN_GATES),
                "Exact Native logical receipt changed")
        for key in ["rawRef", "pngRef"]:
            self._read_ref(raster[key])
        archive._validate_logical_surface(receipt["metadata"]["logicalSurface"], native_row)
        require(len(receipt["metadata"]["logicalSurface"]["sourceOrigin"]["fields"]) == 17,
                "All17 original Native source dispositions required")
        archive._held(native_row)
        return raster["receiptRef"]

    def _verify_web_eof(self) -> dict[str, Any]:
        root = Path(self._web_selection["auditOutputDirectory"])
        pins = {name: PinnedFile.read(root / (name + ".json"))
                for name in ["phase-EOF", "run-history", "native-before", "native-after"]}
        phase, history, before, after = (decode(pins[name].raw)
            for name in ["phase-EOF", "run-history", "native-before", "native-after"])
        expected_kind = ("historical-known-held-logical-surface-Web-authored-case-phase"
                         if self._logical_surface else "historical-known-held-Web-authored-case-phase")
        require(phase["kind"] == expected_kind and
                phase["sourceHead"] == self._c["sourceHead"] and phase["sourceTree"] == self._c["sourceTree"] and
                phase["failure"] is None and phase["cleanupErrors"] == [] and
                phase["completeLocalCases"] == 70 and phase["originalRows"] == 280 and
                phase["explicitUnsupportedRows"] == 210 and phase["wholeFinishRequested"] is True and
                phase["ownedControlSocketClosed"] is True and
                all(phase[key] is False for key in ORIGIN_GATES), "Actual Web host phase EOF failed")
        expected_ops = [op for _ in self._rows for op in
            ["acquire-next", "require-current", "capture-and-store", "require-current", "finish-case"]] + ["whole-finish"]
        commands = phase["commands"]
        require([item["operation"] for item in commands] == expected_ops and
                [item["sequence"] for item in commands] == list(range(1, 352)) and
                len(phase["responses"]) == 352 and len(phase["results"]) == 70,
                "Actual complete held Web protocol/hello/whole acknowledgment required")
        require(history["kind"] == "historical-Root-authored-case-run" and history["failure"] is None and
                history["acquiredCases"] == history["completedCases"] == 70 and
                len(history["cases"]) == 70 and all(history[key] is False for key in ORIGIN_GATES),
                "Actual whole held Web run history failed")
        for row, result, case in zip(self._rows, phase["results"], history["cases"]):
            held = case["heldSelectedLogicalSurface" if self._logical_surface else "heldViewportFrame"]
            require(result["slot"] == case["slot"] == row["slot"] and
                    result["originalKey"] == case["originalKey"] == row["originalKey"] and
                    case["completeLocalCaseSequence"] is True and case["retired"] is True and
                    case["failure"] is None and held["cleanupErrors"] == [] and
                    all(held[key] is True for key in
                        ["captureStored", "remoteFinished", "completed", "postCaptureCurrentObserved"]) and
                    all(case[key] is False and held[key] is False for key in ORIGIN_GATES),
                    "Every actual Web held case must capture/check/finish/retire completely")
            for key in ["historyRef", "useRef"]:
                self._read_ref(result[key])
            if self._logical_surface:
                self._verify_web_logical_case(row, result, case, history)
        qualification = decode(self._selected_pin(self._web_selection["nativeQualificationRef"]).raw)
        require(before == after == qualification["qualifiedNative"], "Actual Web native observables were not restored")
        _no_runtime_errors(phase)
        _no_runtime_errors(history)
        for pin in pins.values():
            pin.require_current()
        return dict(rawRefs={name: pin.ref() for name, pin in pins.items()},
            actualHostWhole70EOFVerified=True, actualNativeBeforeAfterEqualsQualification=True,
            fixedHostMetricsAndMaskRestoreAwaitedWithoutCleanupError=True,
            independentMaskStateObservableClaimed=False, **ORIGIN_GATES)

    def _verify_web_logical_case(self, row: dict[str, Any], result: dict[str, Any],
                                 case: dict[str, Any], history: dict[str, Any]) -> None:
        selected = case["selectedLogicalSurface"]
        require(selected["validated"] is True and selected["failure"] is None,
                "Actual complete logical Web capture required")
        for key in ["geometryRef", "pngRef", "metadataRef"]:
            self._read_ref(selected[key])
        metadata = decode(self._read_ref(selected["metadataRef"]).raw)
        use = decode(self._read_ref(result["useRef"]).raw)
        require(decode(self._read_ref(result["historyRef"]).raw) == case,
                "Actual current logical Web history must match its typed result")
        held = case["heldSelectedLogicalSurface"]
        raw_capture = decode(self._read_ref(held["rawCaptureRef"]).raw)
        require(raw_capture["kind"] == "historical-held-selected-logical-surface-raw-capture" and
                raw_capture["captureValidated"] is raw_capture["remoteLeaseFinishObserved"] is False and
                raw_capture["pngRef"] == selected["pngRef"] and
                raw_capture["logicalSurface"] == metadata["logicalSurface"] and
                all(raw_capture[key] is False for key in ORIGIN_GATES) and
                held["liveAdmissionSerialized"] is False and type(held["currentnessRefs"]) is list and
                len(held["currentnessRefs"]) > 0, "Actual raw and current held logical Web capture required")
        for guard in held["currentnessRefs"]:
            self._read_ref(guard["exchangeRef"])
            literal = decode(self._read_ref(guard["rawRef"]).raw)
            require(literal["logicalSurface"] == metadata["logicalSurface"] and
                    all(literal[key] is False for key in ORIGIN_GATES),
                    "Every actual held current guard must retain the same logical source17")
        logical = closed(metadata["logicalSurface"],
            {"schemaVersion", "kind", "recipe", "roles", "sourceOrigin", *ORIGIN_GATES})
        casebook = decode(self._selected_pin(self._web_selection["caseRunOptions"]["authoredCaseBookRef"]).raw)
        item = casebook["originalRows"][row["slot"]]
        body = decode(self._selected_pin(next(ref for ref in self._c["requiredInputs"]
            if ref["path"] == self._c["nativeArguments"]["book"])).raw)["cases"][row["slot"]]
        # Recipe/roles belong to the original fixed surface declaration, not Button props.
        expected_recipe = dict(recipe="original-variant-row-Button-plainText-v1", key=row["originalKey"],
            requestSha256=item["originalRequestValueSha256"], bodyCaseSha256=item["originalBodyCaseValueSha256"],
            sceneValueSha256=body["sceneValueSha256"], sceneMetadataSha256=body["sceneMetadataSha256"],
            sourceAuthenticated=False, sharedCaseAuthenticated=False, sharedFrameProved=False,
            pairEligible=False, cropCorrespondenceProved=False)
        proof_ref = history["origin"]["originStore"]["rows"][row["slot"]]["proofRef"]
        origin = decode(self._read_ref(proof_ref).raw)["projection"]
        require(metadata["kind"] == "historical-local-VariantRow-selected-logical-surface" and
                metadata["target"] == "same-held-original-Button-logical-surface" and
                metadata["captureValidated"] is True and metadata["pairedSourceAuthority"] is False and
                metadata["cleanupErrors"] == [] and metadata["pngRef"] == selected["pngRef"] and
                metadata["geometryRef"] == selected["geometryRef"] and
                use["selectedLogicalSurfaceRef"] == selected["metadataRef"] and
                logical["schemaVersion"] == 1 and type(logical["schemaVersion"]) is int and
                logical["kind"] == "historical-held-original-Button-logical-surface" and
                logical["recipe"] == expected_recipe and logical["roles"] == dict(normalEntry="renderWebScene",
                    geometry="original-Button-DomElement", paint="same-original-Button-DomElement",
                    text="original-Button.child-Text-own-leaf") and
                logical["sourceOrigin"] == origin and len(origin["fields"]) == 17 and
                all(logical[key] is False and metadata[key] is False and use[key] is False for key in ORIGIN_GATES),
                "Exact original Web logical roles/source17/use must remain current")

    def run(self) -> int:
        require(self._state == "new", "Held Root execution is one-shot")
        self._state = "running"
        try:
            self._current()
            self._native = _NativeAuthoredCaseSession(self._args, deadline=self._deadline,
                notify_failure=self._native_failure)
            with self._native:
                try:
                    require(self._native._resources.scope == self._scope,
                            "Actual Native child must retain the same canonical Root scope")
                    held = self._native.acquire_next()
                    base = self._start_http(held)
                    web = dict(self._web_selection, kind="Root-preselected-authored-case-held-Web-phase-v1",
                        operator="Root", automaticRetry=False, forcedKill=False, centralCurrentAdmissionProved=False,
                        sourceRoot=str(self._source), sourceHead=self._c["sourceHead"], sourceTree=self._c["sourceTree"],
                        deadlineUnixMilliseconds=self._deadline.unix_ms, cleanupMilliseconds=self._deadline.cleanup_ms,
                        cases=[dict(slot=row["slot"], originalKey=row["originalKey"],
                            url=base + row["route"] + "#" + self._fragments[index])
                            for index, row in enumerate(self._c["documents"])], **ORIGIN_GATES)
                    self._web = _WebHeldTransport(scope=self._scope, deadline=self._deadline,
                        journal=self._journal, ego_cli=self._selected_pin(self._c["egoCLIRef"]),
                        configuration=web, inputs=self._inputs)
                    self._web.start()
                    for index, row in enumerate(self._rows):
                        self._drive_case(held if index == 0 else self._native.acquire_next(), row)
                    self._web.finish()
                    self._web_eof = self._verify_web_eof()
                    self._web_finished = True
                    require(self._native.finish() == 0, "Actual whole Native EOF required")
                    self._native_finished = True
                except BaseException as error:
                    self._native_failure(error)
                    raise
            self._http.require_complete()
        except BaseException as error:
            self._failure = error
            self._native_failure(error)
            raise
        finally:
            original = self._failure
            self._active_control = None
            self._deadline.begin_close()
            def cleanup(action):
                try:
                    action()
                except BaseException as error:
                    self._cleanup.append(repr(error))
                    if self._failure is None:
                        self._failure = error
            if self._web is not None:
                cleanup(lambda: self._web.close(self._failure))
                audit = self._web.audit()
                if audit["cleanupErrors"]:
                    cleanup(lambda: require(False, "Actual Web transport cleanup errors retained"))
            cleanup(self._http.close)
            cleanup(self._http.require_complete)
            cleanup(lambda: self._current(final=True))
            try:
                resources = None if self._native is None else self._native._resources
                self._journal.publish("held-Root-EOF.json", encoded(dict(
                    kind="historical-fixed-Root-held-authored-case-EOF", failure=None if self._failure is None else repr(self._failure),
                    completedLocalHeldCases=len(self._completed), cases=self._completed,
                    actualNativeWholeEOFReturned=self._native_finished, actualWebWholeEOFVerified=self._web_finished,
                    actualNativeRetainedChildPID=None if resources is None else resources.child.pid,
                    actualNativeExitCode=None if resources is None else resources.child.poll(),
                    canonicalScope=dataclasses.asdict(self._scope),
                    Web=None if self._web is None else self._web.audit(), webPhaseEOF=self._web_eof,
                    **self._http.audit(), centralCurrentAdmissionProved=False, liveAdmissionSerialized=False,
                    futureFrameAdmissionReusable=False, wholePairedCohortQualified=False, **ORIGIN_GATES)))
            except BaseException as error:
                if self._failure is None:
                    self._failure = error
                else:
                    self._cleanup.append(repr(error))
            finally:
                cleanup(self._journal.close)
                self._state = "closed"
            if original is None and self._failure is not None:
                raise self._failure
        return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--configuration", type=Path, required=True)
    parser.add_argument("--configuration-sha256", required=True)
    args = parser.parse_args()
    return _HeldRoot(PinnedFile.read(args.configuration, args.configuration_sha256)).run()


if __name__ == "__main__":
    raise SystemExit(main())
