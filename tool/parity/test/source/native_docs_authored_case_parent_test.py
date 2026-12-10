"""Real FS/socket/subprocess + synthetic scope/data controls, UNQUALIFIED.

The scope guard is explicitly mocked in these units. They grant no Darwin peer,
normal Flutter, case-origin or full70 credit; genuine known Root qualification
must execute separately. Existing real Darwin tests remain registered unchanged.
"""
import base64
import copy
import os
from pathlib import Path
import subprocess
import struct
import sys
import threading
import unittest
from unittest import mock
import zlib

from tool.parity.src.source.native_docs_live_source_parent import (
    Failure, NAMESPACE, ORIGIN_GATES, PinnedFile, Scope, decode, encoded, sha,
    _viewport_frame_spec,
)
from tool.parity.src.source.native_docs_authored_case_parent import (
    NAMESPACE as CASE_NAMESPACE, QUANTITY, _NativeAuthoredCaseArchive, _validate_book,
    CONTROL_NAMESPACE, RASTER_POLICY, RASTER_LIMITATIONS, _png_dimensions,
    _HeldNativeAuthoredCase,
)
from tool.parity.test.source.native_docs_live_source_parent_test import OwnedResources
from tool.parity.test.source import native_docs_source_origin_parent_test as origin_test_helpers


def _original_button_props():
    """Real authored semantic shape; synthetic values, never renderer output."""
    return dict(component="button", variant="primary", size="md", shape="rectangle", role="content",
        enabledDeclaration=None, expanded=False, href=None, external=False, hasOnPressed=True,
        hasButtonStyleOverride=False, hasAlignmentOverride=False, hasMarginAlignmentOverride=False,
        disableTransition=False, disableFocusOutline=False, disableHoverEffect=False,
        leadingIconId=None, trailingIconId=None, childKind="plain-CoUI-Text",
        childText="synthetic-unit-original", childDeclaredInputs=dict.fromkeys([
            "style", "textSpan", "softWrap", "overflow", "maxLines", "textAlign", "textDirection",
            "locale", "semanticsLabel", "textScaler"]))


def _original_surface_roles(platform):
    """Original docs_shared_variant_row_case.dart roles, separate from props."""
    return dict(normalEntry="renderFlutterScene", geometry="original-Button-RenderBox",
        paint="unique-production-DecoratedBox", padding="actual-retained-RenderPadding",
        text="original-Button.child-Text-RichText-RenderParagraph") if platform == "flutter" else dict(
        normalEntry="renderWebScene", geometry="original-Button-DomElement",
        paint="same-original-Button-DomElement", text="original-Button.child-Text-own-leaf")


class NativeCaseDataAndFilesystemTests(OwnedResources):
    def scenario(self, *, selected_root_raster=False, viewport_frame=False,
                 selected_logical_surface=False):
        origin, wire, peer, row, source, accepted, projection, event = origin_test_helpers.NativeOriginDataAndFilesystemTests.scenario(self)
        rows = [dict(originalKey=value["originalKey"], slot=value["slot"], supported=value["supported"])
                for value in origin.rows]
        for item in origin.book["cases"]:
            item.update(caseValueSha256="c" * 64, originalScene=dict(selections=[dict(kind="props", component="button")]))
        cases = dict(schemaVersion=1, kind=QUANTITY, originalBodyBookValueSha256="d" * 64,
            originalRows=[dict(quantityId=QUANTITY, originalKey=value["originalKey"], slot=value["slot"],
                originalRequestValueSha256="a" * 64, originalBodyCaseValueSha256="c" * 64,
                originalSelection=dict(kind="props", component="button") if value["supported"] else None,
                semanticDeclaration=(_original_button_props() if selected_logical_surface else
                    dict(component="button", childText="synthetic-unit-original")) if value["supported"] else None,
                unsupportedReason=origin.rows[value["slot"]]["unsupportedReason"],
                authoredCaseSha256="e" * 64, supported=value["supported"], **ORIGIN_GATES) for value in rows], **ORIGIN_GATES)
        if selected_logical_surface:
            for body in origin.book["cases"]:
                body.update(sceneValueSha256="1" * 64, sceneMetadataSha256="2" * 64)
            # The accepted record owns the recipe evidence. Never inject it,
            # or source roles, into the authored Button constructor props.
            original_source = decode(Path(source["path"]).read_bytes())
            original_source["readEvent"] = dict(ownerEvidence=dict(
                recipe="original-variant-row-Button-plainText-v1", key=row["originalKey"],
                requestSha256="a" * 64, bodyCaseSha256="c" * 64,
                sceneValueSha256="1" * 64, sceneMetadataSha256="2" * 64,
                sourceAuthenticated=False, sharedCaseAuthenticated=False, sharedFrameProved=False,
                pairEligible=False, cropCorrespondenceProved=False))
            source = wire.journal.publish("unit-logical-source-020.json", encoded(original_source))
            actual_accepted = decode(Path(accepted["path"]).read_bytes())
            actual_accepted["payload"]["sourceLiteral"] = encoded(original_source).decode()
            accepted = wire.journal.publish("unit-logical-accepted-020.json", encoded(actual_accepted))
        # Real pinned file + live retained child. Canonical scope is explicitly a
        # unit stand-in, never a production Scope.capture or kernel admission.
        case_journal = self.journal()
        ref = wire.journal.publish("unit-case-book.json", encoded(cases))
        pin = PinnedFile.read(Path(ref["path"]), ref["sha256"])
        child = subprocess.Popen([sys.executable, "-B", "-c", "import time; time.sleep(30)"],
                                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        def joined():
            if child.poll() is None: child.terminate()
            child.wait(timeout=5)
        self.addCleanup(joined)
        scope = Scope(os.getpid(), os.getpgid(0), os.getsid(0), os.getpid(), "SYNTHETIC", "/unit-not-canonical")
        patch = mock.patch.object(Scope, "require_current", return_value=None)
        patch.start(); self.addCleanup(patch.stop)
        frame_pin = None
        if viewport_frame:
            # The same closed declaration consumed by the Dart/Node entries.
            spec = dict(schemaVersion=1, quantityId="variant-row-whole-viewport-frame-v1",
                profile="original-normal-variant-row-v1", frame=dict(x=0,y=0,width=800,height=1200,pixelRatio=1),
                layoutPolicy="retain-original-normal-stage-and-host", coordinateSpace="actual-viewport-origin",
                extent="finite-viewport-only", **ORIGIN_GATES)
            r=wire.journal.publish("unit-viewport-spec.json",encoded(spec))
            frame_pin=PinnedFile.read(Path(r["path"]),r["sha256"])
        archive = _NativeAuthoredCaseArchive(wire, case_journal, origin, scope, child, pin, rows,
                                           selected_root_raster=selected_root_raster,viewport_frame_pin=frame_pin,
                                           selected_logical_surface=selected_logical_surface)
        peer.sendall(encoded(event(projection)))
        origin.query_after_durable_accept(row, source, accepted)
        row = rows[20]
        value = dict(schemaVersion=1, kind="historical-docs-authored-case-projection", namespace=CASE_NAMESPACE,
            scope="accepted-normal-return-authored-case-only", runId=wire.run_id, originalKey=row["originalKey"],
            slot=20, platform="flutter", authoredCaseSha256="e" * 64, requestSha256="a" * 64,
            sourceSha256="b" * 64, normalEntry="renderFlutterScene", normalSceneFactoryCalls=1,
            internalPropsFactoryCalls="unobserved", semanticDeclaration=cases["originalRows"][20]["semanticDeclaration"], **ORIGIN_GATES)
        def case_event(current=False, changed=None):
            payload = value if not current else dict(schemaVersion=1,
                kind="historical-docs-authored-case-currentness", namespace=CASE_NAMESPACE,
                runId=wire.run_id, originalKey=row["originalKey"], slot=20, platform="flutter",
                authoredCaseSha256="e" * 64, projectionValueSha256="f" * 64,
                projectionLiteralSha256=sha(encoded(value)), **ORIGIN_GATES)
            payload = copy.deepcopy(payload)
            if changed: payload.update(changed)
            return dict(namespace=NAMESPACE, event="authored-case-current" if current else "authored-case-projection",
                runId=wire.run_id, originalKey=row["originalKey"], slot=20,
                payload={"currentnessLiteral" if current else "projectionLiteral": encoded(payload).decode(), **ORIGIN_GATES})
        return archive, origin, wire, peer, row, cases, case_event, accepted

    def raster_scenario(self, *, logical=False):
        a, o, w, p, row, book, event, accepted = self.scenario(
            selected_root_raster=True, selected_logical_surface=logical)
        def chunk(kind, data):
            return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
        # A complete synthetic PNG for real wire/FS controls; no Flutter credit.
        png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 1, 1, 8, 6, 0, 0, 0)) + \
              chunk(b"IDAT", zlib.compress(b"\0\x12\x34\x56\xff")) + chunk(b"IEND", b"")
        metadata = dict(schemaVersion=1, kind="local-held-Native-selected-root-raster", policy=RASTER_POLICY,
            targetRole="same-held-normal-Button.logical-root", boundaryRole="initial-normal-stage-capture-infrastructure",
            sceneFactoryCalls=1, logicalRootSize=dict(width=1, height=1),
            rootBoundsInBoundary=dict(left=399.5, top=43.5, width=1, height=1),
            componentToBoundaryTransform=[1,0,0,0,0,1,0,0,0,0,1,0,399.5,43.5,0,1],
            boundaryLogicalSize=dict(width=800,height=88),
            rootConstraints=dict(minWidth=0,maxWidth=752,minHeight=0,maxHeight="infinity"),
            view=dict(physicalSize=dict(width=800,height=1200),devicePixelRatio=1),
            raster=dict(pixelRatio=1,rounding="ceil-width-and-height",width=1,height=1,
                pngBytes=len(png),pngSha256=sha(png),pngBase64=base64.b64encode(png).decode()),
            limitations=RASTER_LIMITATIONS, **ORIGIN_GATES)
        current = event(True)["payload"]["currentnessLiteral"]
        value = dict(schemaVersion=1,kind="historical-local-Native-selected-root-raster",namespace=CONTROL_NAMESPACE,
            runId=w.run_id,originalKey=row["originalKey"],slot=20,platform="flutter",
            authoredCaseSha256="e"*64,requestSha256="a"*64,beforeCurrentnessLiteral=current,
            afterCurrentnessLiteral=current,raster=metadata, **ORIGIN_GATES)
        name = "selected-logical-surface" if logical else "selected-root-raster"
        if logical:
            # Full original dispositions came through the actual fixture wire
            # and its retained raw file; this is synthetic data, not a new
            # admission or a claim that Flutter rendered this one-pixel PNG.
            logical_surface = dict(schemaVersion=1,
                kind="historical-held-original-Button-logical-surface",
                recipe=copy.deepcopy(decode(o.accepted_pins[str(row["slot"])][0].raw)["readEvent"]["ownerEvidence"]),
                roles=_original_surface_roles("flutter"),
                sourceOrigin=decode(PinnedFile.read(Path(o.rows[20]["rawProjectionRef"]["path"])).raw),
                **ORIGIN_GATES)
            metadata.update(kind="local-held-Native-selected-logical-surface",
                            logicalSurface=copy.deepcopy(logical_surface))
            value.update(kind="historical-local-Native-selected-logical-surface",
                beforeLogicalSurface=copy.deepcopy(logical_surface),
                afterLogicalSurface=copy.deepcopy(logical_surface))
        def raster_event(changed=None):
            selected = copy.deepcopy(value)
            if changed: changed(selected)
            return dict(namespace=NAMESPACE,event=name,runId=w.run_id,
                originalKey=row["originalKey"],slot=20,payload=dict(rasterLiteral=encoded(selected).decode(), **ORIGIN_GATES))
        prefix = encoded(event()) + encoded(event(True)) + encoded(event(True))
        return a,o,w,p,row,book,event,accepted,png,raster_event,prefix

    def test_logical_surface_refuses_missing_selected_capture_infrastructure_opt_in(self):
        with self.assertRaises(Failure):
            self.scenario(selected_logical_surface=True)

    def test_logical_surface_explicit_route_retains_all17_without_old_raster_alias(self):
        a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario(logical=True)
        before=Path(accepted["path"]).read_bytes();book_before=a._case_pin.path.read_bytes()
        semantic=book["originalRows"][20]["semanticDeclaration"]
        self.assertEqual(set(semantic),set(_original_button_props()))
        self.assertNotIn("recipe",semantic);self.assertNotIn("roles",semantic)
        finish=self._send_case_replies(p,prefix+encoded(raster())+encoded(event(True))*3)
        held=a.acquire_held_case(row);held.consume();held._retire_before_release();finish()
        progress=a.snapshot()["originalRows"][20]
        self.assertNotIn("selectedRootRaster",progress)
        stored=progress["selectedLogicalSurfaceRaster"]
        self.assertEqual(Path(stored["pngRef"]["path"]).name,"logical-surface-020.png")
        self.assertEqual(Path(stored["pngRef"]["path"]).read_bytes(),png)
        receipt=decode(Path(stored["receiptRef"]["path"]).read_bytes())
        logical=receipt["metadata"]["logicalSurface"]
        self.assertEqual(logical["sourceOrigin"],decode(Path(o.rows[20]["rawProjectionRef"]["path"]).read_bytes()))
        self.assertEqual(len(logical["sourceOrigin"]["fields"]),17)
        self.assertEqual(logical["roles"],_original_surface_roles("flutter"))
        self.assertEqual(logical["recipe"],decode(o.accepted_pins["20"][0].raw)["readEvent"]["ownerEvidence"])
        self.assertEqual(a._case_pin.path.read_bytes(),book_before)
        self.assertTrue(all(logical[key] is False for key in ORIGIN_GATES))
        self.assertNotIn("pngBase64",receipt["metadata"]["raster"])
        self.assertFalse((a._journal.path/"selected-root-020.png").exists())
        self.assertEqual(Path(accepted["path"]).read_bytes(),before)
        self.assertTrue(progress["admissionRetired"])
        self.assertIsNone(a._admission)
        self.assertEqual([item["purpose"] for item in progress["guardRefs"]],
            ["admit-after-durable-case","consume-while-held","after-durable-selected-logical-surface",
             "logical-surface-after-ledger","before-normal-release"])
        commands=len(w.commands)
        with self.assertRaises(Failure):held.consume()
        self.assertEqual(len(w.commands),commands)

    def test_logical_surface_rejects_old_envelope_roles_full17_dependencies_and_true_gates_before_png(self):
        changes=[
            lambda v:v.update(kind="historical-local-Native-selected-root-raster"),
            lambda v:v["raster"].update(kind="local-held-Native-selected-root-raster"),
            lambda v:v["beforeLogicalSurface"]["roles"].update(paint="same-looking-other-paint"),
            lambda v:v["beforeLogicalSurface"]["sourceOrigin"]["fields"][0].update(dependencies=["borderWidthPx"]),
            lambda v:v["beforeLogicalSurface"]["sourceOrigin"]["fields"].pop(),
            lambda v:v["afterLogicalSurface"]["recipe"].update(requestSha256="0"*64),
            lambda v:v["raster"]["logicalSurface"]["roles"].update(text="other-identical-label"),
            lambda v:v["beforeLogicalSurface"].update(pairEligible=True),
            # Coherent foreign roles/recipe cannot pass only because before,
            # after and raster agree with each other.
            lambda v:[part["roles"].update(paint="coherent-foreign-paint") for part in
                [v["beforeLogicalSurface"],v["afterLogicalSurface"],v["raster"]["logicalSurface"]]],
            lambda v:[part["recipe"].update(recipe="coherent-foreign-recipe") for part in
                [v["beforeLogicalSurface"],v["afterLogicalSurface"],v["raster"]["logicalSurface"]]],
            lambda v:v["afterLogicalSurface"]["sourceOrigin"]["fields"][0].update(
                sourceStatus="verifiedAbsent",rejectionReason=None),
        ]
        for ordinal,change in enumerate(changes):
            with self.subTest(change=ordinal):
                a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario(logical=True)
                before=Path(accepted["path"]).read_bytes()
                finish=self._send_case_replies(p,prefix+encoded(raster(change)))
                with self.assertRaises(Failure):a.query_store_admit_use(row)
                finish();progress=a._progress[20]
                self.assertIsNotNone(progress["selectedLogicalSurfaceRaster"]["rawRef"])
                self.assertIsNone(progress["selectedLogicalSurfaceRaster"]["pngRef"])
                self.assertIsNone(progress["useRef"])
                self.assertIsNone(a._admission)
                self.assertTrue(progress["admissionRetired"])
                self.assertEqual(Path(accepted["path"]).read_bytes(),before)

    def test_logical_surface_real_png_and_ledger_publications_cannot_hide_input_revocation(self):
        for destination in ["logical-surface-020.png","logical-surface-020.json","use-020.json","ledger-000001.json"]:
            with self.subTest(destination=destination):
                a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario(logical=True)
                before=Path(accepted["path"]).read_bytes();publish=a._journal.publish
                def changed(name,raw):
                    value=publish(name,raw)
                    if name==destination:a._case_pin.path.write_bytes(b"original case input changed during real durable IO")
                    return value
                finish=self._send_case_replies(p,prefix+encoded(raster())+encoded(event(True))*2)
                with mock.patch.object(a._journal,"publish",side_effect=changed):
                    with self.assertRaises(Failure):a.query_store_admit_use(row)
                finish();progress=a._progress[20]
                self.assertEqual((a._journal.path/"logical-surface-020.png").read_bytes(),png)
                self.assertIsNotNone(progress["selectedLogicalSurfaceRaster"]["rawRef"])
                self.assertIsNotNone(a.snapshot()["failure"])
                self.assertEqual(a.snapshot()["completedLocalUsesAndRetirements"],0)
                self.assertTrue(progress["admissionRetired"])
                self.assertIsNone(a._admission)
                self.assertEqual(Path(accepted["path"]).read_bytes(),before)

    def test_logical_surface_png_and_receipt_collisions_preserve_sentinels_and_failed_past(self):
        for filename in ["logical-surface-020.png","logical-surface-020.json"]:
            with self.subTest(filename=filename):
                a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario(logical=True)
                before=Path(accepted["path"]).read_bytes();sentinel=b"original exclusive logical destination"
                a._journal.publish(filename,sentinel)
                finish=self._send_case_replies(p,prefix+encoded(raster())+encoded(event(True)))
                with self.assertRaises(FileExistsError):a.query_store_admit_use(row)
                finish();progress=a._progress[20]
                self.assertEqual((a._journal.path/filename).read_bytes(),sentinel)
                self.assertIsNotNone(progress["selectedLogicalSurfaceRaster"]["rawRef"])
                self.assertIsNone(progress["selectedLogicalSurfaceRaster"]["receiptRef"])
                if filename.endswith(".json"):
                    self.assertEqual(Path(progress["selectedLogicalSurfaceRaster"]["pngRef"]["path"]).read_bytes(),png)
                self.assertIsNone(progress["useRef"])
                self.assertIsNone(a._admission)
                self.assertTrue(progress["admissionRetired"])
                self.assertIn("FileExistsError",a.snapshot()["failure"])
                self.assertEqual(Path(accepted["path"]).read_bytes(),before)

    def viewport_scenario(self):
        a,o,w,p,row,book,event,accepted=self.scenario(viewport_frame=True)
        def chunk(kind,data):
            return struct.pack(">I",len(data))+kind+data+struct.pack(">I",zlib.crc32(kind+data)&0xffffffff)
        pixels=(b"\0"+b"\x12\x34\x56\xff"*800)*1200
        png=b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",800,1200,8,6,0,0,0))+chunk(b"IDAT",zlib.compress(pixels))+chunk(b"IEND",b"")
        identity=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1]
        frame=dict(schemaVersion=1,kind="local-held-Native-VariantRow-viewport-frame",
            quantityId="variant-row-whole-viewport-frame-v1",spec=decode(a._frame_pin.raw),
            frame=dict(x=0,y=0,width=800,height=1200),frameToViewTransform=identity,
            componentToFrameTransform=[*identity[:12],399.5,43.5,0,1],logicalRootSize=dict(width=1,height=1),
            actualFrameConstraints=dict(minWidth=800,maxWidth=800,minHeight=1200,maxHeight=1200),
            view=dict(physicalSize=dict(width=800,height=1200),devicePixelRatio=1),normalSceneFactoryCalls=1,
            requestValueSha256="a"*64,bodyCaseValueSha256="c"*64,finiteBoundaryOnly=True,
            raster=dict(pixelRatio=1,width=800,height=1200,pngBytes=len(png),pngSha256=sha(png),
                pngBase64=base64.b64encode(png).decode()),**ORIGIN_GATES)
        def frame_event(change=None):
            value=dict(schemaVersion=1,kind="historical-local-Native-VariantRow-viewport-frame",
                namespace=CONTROL_NAMESPACE,runId=w.run_id,originalKey=row["originalKey"],slot=20,
                platform="flutter",authoredCaseSha256="e"*64,requestSha256="a"*64,
                beforeCurrentnessLiteral=event(True)["payload"]["currentnessLiteral"],
                afterCurrentnessLiteral=event(True)["payload"]["currentnessLiteral"],
                frame=copy.deepcopy(frame),**ORIGIN_GATES)
            if change:change(value)
            return dict(namespace=NAMESPACE,event="viewport-frame",runId=w.run_id,originalKey=row["originalKey"],
                slot=20,payload=dict(frameLiteral=encoded(value).decode(),**ORIGIN_GATES))
        return a,o,w,p,row,event,accepted,png,frame_event

    def test_viewport_held_consumer_stores_original_full_png_and_input_ref_without_root_crop(self):
        a,o,w,p,row,event,accepted,png,frame=self.viewport_scenario()
        finish=self._send_case_replies(p,encoded(event())+encoded(event(True))*2+encoded(frame())+encoded(event(True))*3)
        held=a.acquire_held_case(row);held.consume();held._retire_before_release();finish()
        progress=a._progress[20]["viewportFrame"]
        self.assertEqual(Path(progress["pngRef"]["path"]).read_bytes(),png)
        receipt=decode(Path(progress["receiptRef"]["path"]).read_bytes())
        self.assertEqual(receipt["viewportFrameSpecRef"],a._frame_pin.ref())
        self.assertEqual(receipt["metadata"]["frame"],dict(x=0,y=0,width=800,height=1200))
        self.assertEqual(receipt["metadata"]["componentToFrameTransform"][12:14],[399.5,43.5])
        self.assertNotIn("pngBase64",receipt["metadata"]["raster"])
        self.assertTrue(all(receipt[k] is False for k in ORIGIN_GATES))
        use=decode(Path(a._progress[20]["useRef"]["path"]).read_bytes())
        self.assertEqual(use["viewportFrameRef"],progress["receiptRef"])
        self.assertTrue(all(not r["viewportFrame"]["attempted"] for r in a._progress if not r["supported"]))
        with self.assertRaises(Failure):held.require_current()

    def test_viewport_source_pin_change_after_actual_reply_keeps_raw_but_forbids_png_and_use(self):
        a,o,w,p,row,event,accepted,png,frame=self.viewport_scenario()
        original=a._publish
        def changed(name,raw):
            r=original(name,raw)
            if name.startswith("capture-viewport-frame-"):a._frame_pin.path.write_bytes(b"changed held declaration")
            return r
        finish=self._send_case_replies(p,encoded(event())+encoded(event(True))*2+encoded(frame()))
        with mock.patch.object(a,"_publish",side_effect=changed):
            with self.assertRaises(Failure):a.acquire_held_case(row).consume()
        finish()
        self.assertTrue(list(a._journal.path.glob("capture-viewport-frame-*.json")))
        self.assertFalse((a._journal.path/"viewport-frame-020.png").exists())
        self.assertIsNone(a._progress[20]["useRef"])
        self.assertIsNone(a._admission)

    def test_viewport_png_collision_keeps_actual_reply_accepted_source_and_sentinel(self):
        a,o,w,p,row,event,accepted,png,frame=self.viewport_scenario()
        before=Path(accepted["path"]).read_bytes();a._journal.publish("viewport-frame-020.png",b"viewport PNG sentinel")
        finish=self._send_case_replies(p,encoded(event())+encoded(event(True))*2+encoded(frame()))
        with self.assertRaises(FileExistsError):a.acquire_held_case(row).consume()
        finish()
        self.assertEqual((a._journal.path/"viewport-frame-020.png").read_bytes(),b"viewport PNG sentinel")
        self.assertIsNotNone(a._progress[20]["viewportFrame"]["rawRef"])
        self.assertIsNone(a._progress[20]["viewportFrame"]["pngRef"])
        self.assertEqual(Path(accepted["path"]).read_bytes(),before)
        self.assertIsNone(a._admission)

    def test_viewport_source_change_during_each_real_publication_retires_without_discarding_png(self):
        for destination in ["viewport-frame-020.png","viewport-frame-020.json","use-020.json","ledger-000001.json"]:
            a,o,w,p,row,event,accepted,png,frame=self.viewport_scenario()
            publish=a._journal.publish
            def changed(name,raw):
                r=publish(name,raw)
                if name==destination:a._frame_pin.path.write_bytes(b"changed during actual durable publication")
                return r
            finish=self._send_case_replies(p,encoded(event())+encoded(event(True))*2+encoded(frame())+encoded(event(True))*2)
            with mock.patch.object(a._journal,"publish",side_effect=changed):
                with self.assertRaises(Failure):a.acquire_held_case(row).consume()
            finish()
            self.assertEqual((a._journal.path/"viewport-frame-020.png").read_bytes(),png)
            self.assertIsNotNone(a._progress[20]["viewportFrame"]["rawRef"])
            self.assertIsNone(a._admission)
            self.assertTrue(a._progress[20]["admissionRetired"])
            self.assertIsNotNone(a.snapshot()["failure"])

    def test_viewport_rejects_changed_spec_extent_origin_decoded_png_or_authority(self):
        changes=[lambda v:v["frame"]["spec"]["frame"].update(width=799),
            lambda v:v["frame"]["frameToViewTransform"].__setitem__(12,1),
            lambda v:v["frame"].update(finiteBoundaryOnly=False),
            lambda v:v["frame"]["raster"].update(width=799),
            lambda v:v["frame"]["raster"].update(pngSha256="0"*64),
            lambda v:v.update(sharedFrameProved=True)]
        for change in changes:
            a,o,w,p,row,event,accepted,png,frame=self.viewport_scenario()
            finish=self._send_case_replies(p,encoded(event())+encoded(event(True))*2+encoded(frame(change)))
            with self.assertRaises(Failure):a.acquire_held_case(row).consume()
            finish()
            self.assertFalse((a._journal.path/"viewport-frame-020.png").exists())
            self.assertIsNotNone(a._progress[20]["viewportFrame"]["rawRef"])
            self.assertIsNone(a._admission)

    def test_viewport_strict_declaration_cannot_accept_float_dimensions_or_extra_or_true_gates(self):
        a,o,w,p,row,event,accepted,png,frame=self.viewport_scenario()
        for change in [lambda s:s["frame"].update(width=800.0),lambda s:s.update(schemaVersion=True),
                       lambda s:s.update(extra=True),lambda s:s.update(pairEligible=True)]:
            spec=decode(a._frame_pin.raw);change(spec)
            with self.assertRaises(Failure):_viewport_frame_spec(encoded(spec))

    def _send_case_replies(self, peer, payload):
        # A batch can exceed Darwin's socketpair buffer. Start its reader before
        # waiting for the whole write; keep the original literal and wire order.
        errors = []
        completed = threading.Event()
        peer.settimeout(5)

        def send():
            try:
                peer.sendall(payload)
            except BaseException as error:
                errors.append(error)
            finally:
                completed.set()

        sender = threading.Thread(target=send, name="unit-case-replies")
        sender.start()
        joined = False

        def finish():
            nonlocal joined
            if joined:
                return
            sender.join(timeout=5)
            if sender.is_alive():
                # This peer is registered in OwnedResources.sockets. Closing it
                # also bounds cleanup after an unexpected early consumer error.
                peer.close()
                sender.join(timeout=5)
            self.assertFalse(sender.is_alive(), "Owned reply sender did not join")
            joined = True
            self.assertTrue(completed.is_set(), "Reply sender did not complete")
            self.assertEqual(errors, [], "Reply sender failed")

        # OwnedResources.tearDown closes both sockets before addCleanup runs;
        # a consumer exception therefore cannot strand this owned sender.
        self.addCleanup(finish)
        return finish

    def test_opt_in_raster_durably_stores_exact_png_while_original_admission_is_held(self):
        a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario()
        finish_send = self._send_case_replies(p, prefix+encoded(raster())+encoded(event(True))+encoded(event(True)))
        a.query_store_admit_use(row)
        finish_send()
        progress=a.snapshot()["originalRows"][20]["selectedRootRaster"]
        self.assertEqual(PinnedFile.read(Path(progress["pngRef"]["path"])).raw,png)
        receipt=decode(PinnedFile.read(Path(progress["receiptRef"]["path"])).raw)
        self.assertEqual(receipt["metadata"]["rootBoundsInBoundary"]["left"],399.5)
        self.assertNotIn("pngBase64",receipt["metadata"]["raster"])
        self.assertFalse(any(receipt[key] for key in ORIGIN_GATES))
        self.assertIsNotNone(a._admission)
        a.retire_before_release(row)
        self.assertIsNone(a._admission)
        with self.assertRaises(Failure):a._capture_selected_root_raster(row)
        self.assertEqual(PinnedFile.read(Path(progress["pngRef"]["path"])).raw,png)

    def test_raster_png_eexist_preserves_sentinel_wire_source_and_failed_retirement(self):
        a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario()
        before=Path(accepted["path"]).read_bytes()
        a._journal.publish("selected-root-020.png",b"original PNG destination sentinel")
        finish_send = self._send_case_replies(p, prefix+encoded(raster()))
        with self.assertRaises(FileExistsError):a.query_store_admit_use(row)
        finish_send()
        state=a.snapshot()["originalRows"][20]
        self.assertEqual((a._journal.path/"selected-root-020.png").read_bytes(),b"original PNG destination sentinel")
        self.assertIsNotNone(state["selectedRootRaster"]["rawRef"])
        self.assertIsNone(state["selectedRootRaster"]["pngRef"])
        self.assertIsNone(state["useRef"])
        self.assertTrue(state["admissionRetired"])
        self.assertIsNone(a._admission)
        self.assertIn("FileExistsError",a.snapshot()["failure"])
        self.assertEqual(Path(accepted["path"]).read_bytes(),before)

    def test_raster_receipt_eexist_preserves_completed_png_and_primary_failure(self):
        a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario()
        a._journal.publish("selected-root-020.json",b"original receipt destination sentinel")
        finish_send = self._send_case_replies(p, prefix+encoded(raster())+encoded(event(True)))
        with self.assertRaises(FileExistsError):a.query_store_admit_use(row)
        finish_send()
        state=a.snapshot()["originalRows"][20]
        self.assertEqual(Path(state["selectedRootRaster"]["pngRef"]["path"]).read_bytes(),png)
        self.assertEqual((a._journal.path/"selected-root-020.json").read_bytes(),b"original receipt destination sentinel")
        self.assertIsNone(state["selectedRootRaster"]["receiptRef"])
        self.assertIsNone(state["useRef"])
        self.assertIsNone(a._admission)

    def test_raster_rejects_changed_post_store_guard_after_preserving_actual_png(self):
        a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario()
        finish_send = self._send_case_replies(p, prefix+encoded(raster())+encoded(event(True,{"projectionLiteralSha256":"0"*64})))
        with self.assertRaises(Failure):a.query_store_admit_use(row)
        finish_send()
        state=a.snapshot()["originalRows"][20]
        self.assertEqual(Path(state["selectedRootRaster"]["pngRef"]["path"]).read_bytes(),png)
        self.assertIsNone(state["selectedRootRaster"]["receiptRef"])
        self.assertIsNone(state["useRef"])
        self.assertTrue(state["admissionRetired"])

    def test_raster_rejects_case_input_change_during_reply_before_png_publication(self):
        a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario()
        publish=a._journal.publish
        def changed(name, raw):
            ref=publish(name,raw)
            if name.startswith("capture-selected-root-raster-"):
                a._case_pin.path.write_bytes(b"changed original case book during raster reply")
            return ref
        finish_send = self._send_case_replies(p, prefix+encoded(raster()))
        with mock.patch.object(a._journal,"publish",side_effect=changed):
            with self.assertRaises(Failure):a.query_store_admit_use(row)
        finish_send()
        self.assertFalse((a._journal.path/"selected-root-020.png").exists())
        self.assertTrue(list(a._journal.path.glob("capture-selected-root-raster-*.json")))
        self.assertIsNone(a._admission)
        self.assertIsNotNone(a.snapshot()["failure"])

    def test_complete_png_rejects_crc_truncation_trailing_and_wrong_dimensions(self):
        a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario()
        _png_dimensions(png,1,1)
        for changed in [png[:-1],png+b"trailing",png[:20]+bytes([png[20]^1])+png[21:]]:
            with self.assertRaises(Failure):_png_dimensions(changed,1,1)
        with self.assertRaises(Failure):_png_dimensions(png,2,1)

    def test_raster_reply_rejects_owner_geometry_png_or_gate_change_before_publication(self):
        for change in [lambda v:v["raster"].update(targetRole="stage"),
                       lambda v:v["raster"]["raster"].update(width=2),
                       lambda v:v["raster"]["raster"].update(pngSha256="0"*64),
                       lambda v:v["raster"].update(pairEligible=True),
                       lambda v:v.update(afterCurrentnessLiteral=encoded({
                           **decode(v["afterCurrentnessLiteral"].encode()),"projectionLiteralSha256":"0"*64}).decode())]:
            a,o,w,p,row,book,event,accepted,png,raster,prefix=self.raster_scenario()
            finish_send = self._send_case_replies(p, prefix+encoded(raster(change)))
            with self.assertRaises(Failure):a.query_store_admit_use(row)
            finish_send()
            self.assertFalse((a._journal.path/"selected-root-020.png").exists())
            self.assertIsNotNone(a._progress[20]["selectedRootRaster"]["rawRef"])
            self.assertIsNone(a._admission)

    def test_synthetic_local_admission_uses_actual_invocation_and_retires_before_unmount(self):
        a,o,w,p,row,book,event,accepted = self.scenario()
        p.sendall(encoded(event()) + encoded(event(True)) + encoded(event(True)) + encoded(event(True)))
        a.query_store_admit_use(row)
        self.assertIsNotNone(a._admission)
        self.assertIs(a._admission[1], w)
        self.assertIs(a._admission[4], row)
        self.assertIs(a._admission[5], a._query_invocation)
        a.retire_before_release(row)
        self.assertIsNone(a._admission)
        retired = dict(namespace=NAMESPACE,event="case-closed",runId=w.run_id,
            originalKey=row["originalKey"],slot=20,payload=dict(normalOwnersRetired=True,localHistory=dict(status="accepted")))
        a.observe_normal_retirement(row,encoded(retired))
        self.assertEqual(a.snapshot()["completedLocalUsesAndRetirements"],1)
        self.assertFalse(a.snapshot()["centralCurrentAdmissionProved"])
        self.assertEqual(len(a.snapshot()["originalRows"]),280)
        self.assertEqual(sum(not v["supported"] for v in a.snapshot()["originalRows"]),210)
        with self.assertRaises(Failure): a.require_complete()
        with self.assertRaises(Failure): a.retire_before_release(row)

    def test_foreign_equal_row_cannot_invoke_local_case_query(self):
        a,o,w,p,row,book,event,accepted = self.scenario()
        count=len(w.commands)
        with self.assertRaises(Failure): a.query_store_admit_use(dict(row))
        self.assertEqual(len(w.commands),count)
        self.assertIsNone(a._admission)

    def test_held_case_waits_for_explicit_consume_and_uses_the_same_actual_channel(self):
        a,o,w,p,row,book,event,accepted = self.scenario()
        p.sendall(encoded(event()) + encoded(event(True)) + encoded(event(True)) +
                  encoded(event(True)) + encoded(event(True)) + encoded(event(True)))
        held = a.acquire_held_case(row)
        self.assertIsNone(a._progress[20]["useRef"])
        self.assertIs(held._admission[1], w)
        self.assertIs(held._admission[3], a._child)
        held.require_current()
        held.require_current()
        held.consume()
        self.assertIsNotNone(a._progress[20]["useRef"])
        self.assertFalse(a._progress[20]["admissionRetired"])
        held._retire_before_release()
        commands = len(w.commands)
        for operation in (held.require_current, held.consume, held._retire_before_release):
            with self.assertRaises(Failure): operation()
        self.assertEqual(len(w.commands), commands)
        self.assertIsNone(a._admission)
        self.assertIsNone(a.snapshot()["failure"])

    def test_equal_looking_held_instance_cannot_replace_the_registered_admission(self):
        a,o,w,p,row,book,event,accepted = self.scenario()
        p.sendall(encoded(event()) + encoded(event(True)))
        held = a.acquire_held_case(row)
        forged = _HeldNativeAuthoredCase(a, row, held._projection)
        commands = len(w.commands)
        with self.assertRaises(Failure): forged.require_current()
        self.assertEqual(len(w.commands), commands)
        self.assertIs(a._held_case, held)
        self.assertIs(a._admission, held._admission)

    def test_input_change_after_acquisition_retires_held_admission_before_any_new_command(self):
        a,o,w,p,row,book,event,accepted = self.scenario()
        p.sendall(encoded(event()) + encoded(event(True)))
        held = a.acquire_held_case(row)
        before = Path(accepted["path"]).read_bytes()
        commands = len(w.commands)
        a._case_pin.path.write_bytes(b"changed after the caller received the held case")
        with self.assertRaises(Failure): held.require_current()
        self.assertEqual(len(w.commands), commands)
        self.assertIsNone(a._admission)
        self.assertTrue(a._progress[20]["admissionRetired"])
        self.assertEqual(Path(accepted["path"]).read_bytes(), before)

    def test_real_case_proof_collision_forbids_current_guard_and_preserves_accepted_past(self):
        a,o,w,p,row,book,event,accepted = self.scenario()
        before=PinnedFile.read(Path(accepted["path"])).raw
        a._journal.publish("proof-020.json",b"preserve existing case destination")
        p.sendall(encoded(event()))
        with self.assertRaises(FileExistsError):a.query_store_admit_use(row)
        self.assertIsNone(a._admission)
        self.assertTrue(a._progress[20]["queryAttempted"])
        self.assertIsNotNone(a._progress[20]["rawCaseRef"])
        self.assertEqual(PinnedFile.read(Path(accepted["path"])).raw,before)
        self.assertEqual(sum(v.get("operation")=="require-case-current" for v in w.commands),0)
        self.assertEqual((a._journal.path/"proof-020.json").read_bytes(),b"preserve existing case destination")

    def test_guard_mismatch_after_case_storage_preserves_raw_and_does_not_admit(self):
        a,o,w,p,row,book,event,accepted=self.scenario()
        p.sendall(encoded(event())+encoded(event(True,{"projectionLiteralSha256":"0"*64})))
        with self.assertRaises(Failure):a.query_store_admit_use(row)
        self.assertIsNone(a._admission)
        self.assertIsNotNone(a._progress[20]["proofRef"])
        self.assertIsNone(a._progress[20]["useRef"])
        self.assertEqual(decode(PinnedFile.read(Path(accepted["path"])).raw)["payload"]["localHistory"]["status"],"accepted")

    def test_complete_book_rejects_subset_reorder_and_promoted_gate(self):
        a,o,w,p,row,book,event,accepted=self.scenario()
        for mutate in [lambda value:value["originalRows"].pop(),
                       lambda value:value["originalRows"].reverse(),
                       lambda value:value.update(sharedCaseAuthenticated=True)]:
            changed=copy.deepcopy(book);mutate(changed)
            with self.assertRaises(Failure):_validate_book(changed,a._rows,o)
        self.assertFalse(any(a.snapshot()[key] for key in ORIGIN_GATES))

    def test_real_pinned_case_input_mutation_blocks_query_before_send(self):
        a,o,w,p,row,book,event,accepted=self.scenario()
        count=len(w.commands)
        a._case_pin.path.write_bytes(b"replaced original case book")
        with self.assertRaises(Failure):a.query_store_admit_use(row)
        self.assertEqual(len(w.commands),count)
        self.assertIsNone(a._admission)


if __name__ == "__main__":
    unittest.main()
