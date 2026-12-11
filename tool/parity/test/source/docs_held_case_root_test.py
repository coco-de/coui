"""Synthetic coordinator lifetimes with real owned FS/HTTP; no SDK/Ego credit.

Only the two fixed producer boundaries are substituted, at their actual Python
call sites. No test fixture or callback is accepted by the production config.
Existing transport/Native/Node tests separately exercise those real owners.
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import time
import unittest
from unittest import mock
from urllib.parse import quote

from tool.parity.src.source import docs_held_case_root as module
from tool.parity.src.source.native_docs_live_source_parent import (
    Failure, ORIGIN_GATES, PROFILE, PinnedFile, Scope, encoded, git_epoch,
)
from tool.parity.test.source.docs_authored_case_root_test import HTTPResources
from tool.parity.test.source.native_docs_authored_case_parent_test import (
    _original_button_props, _original_surface_roles,
)


class HeldRootTests(HTTPResources):
    def configuration(self, change=None, *, logical=False):
        source = self.root / ("logical-source-" + str(self._next_journal_id) if logical else "source")
        source.mkdir()
        refs = []
        for name in module._FIXED_SOURCES:
            path = source / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b"Synthetic source fixture, never imported or executed")
            refs.append(PinnedFile.read(path).ref())
        git = ["/usr/bin/git", "-c", "core.hooksPath=/dev/null", "-c", "commit.gpgsign=false",
               "-c", "user.name=Held Root unit", "-c", "user.email=held-root-unit@example.invalid"]
        for argv, cwd in [(["init", "--quiet", str(source)], None),
                          (["add", "--force", "."], source),
                          (["commit", "--quiet", "-m", "Synthetic source fixture"], source)]:
            subprocess.run(git + argv, cwd=cwd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        head, tree = git_epoch(source)
        inputs = self.journal()
        def publish(name, value):
            ref = inputs.publish(name, encoded(value)); refs.append(ref); return ref
        entries = [dict(key="unit-original-" + str(slot)) for slot in range(280)]
        manifest = publish("manifest.json", dict(entries=entries))
        body = publish("body.json", dict(cases=[dict(key=e["key"], originalDescriptor=e,
            supportsBody=20 <= slot < 90,
            **(dict(sceneValueSha256="a"*64,sceneMetadataSha256="b"*64) if logical else {}))
            for slot, e in enumerate(entries)],
            originalRequestBook=dict(requests=[dict(descriptor=e) for e in entries])))
        case = publish("case.json", dict(unitDataNotAdmission=True,
            **(dict(originalRows=[dict(originalRequestValueSha256="c"*64,
                originalBodyCaseValueSha256="d"*64,semanticDeclaration=_original_button_props())
                for _ in entries]) if logical else {})))
        frame = None if logical else publish("frame.json", dict(schemaVersion=1, quantityId="variant-row-whole-viewport-frame-v1",
            profile=PROFILE, frame=dict(x=0, y=0, width=800, height=1200, pixelRatio=1),
            layoutPolicy="retain-original-normal-stage-and-host", coordinateSpace="actual-viewport-origin",
            extent="finite-viewport-only", **ORIGIN_GATES))
        flutter = publish("nonexecutable-SDK-fixture", dict(neverExecuted=True))
        ego = publish("nonexecutable-Ego-fixture", dict(neverExecuted=True))
        self.native_view = dict(width=960, height=891, dpr=2, screen=dict(width=1728, height=1117))
        native = publish("native.json", dict(qualifiedNative=self.native_view))
        run = dict(runId="synthetic-held-root-not-authority", sourceHead=head, sourceTree=tree, profile=PROFILE)
        go = publish("NativeGO.json", dict(operator="Root", sourceHead=head, sourceTree=tree,
            runId=run["runId"], **(dict(selectedRootRaster=True,selectedLogicalSurface=True) if logical else
            dict(viewportFrameSpecRef=frame)), authoredCaseBookSha256=case["sha256"], flutterRef=flutter))
        # This actual HTML is deliberately not duplicated among critical inputs.
        resource = inputs.publish("normal.html", b"<html><body>owned synthetic HTTP bytes</body></html>")
        out = self.root.resolve() / ("logical-Root-output-" + str(self._next_journal_id) if logical else "Root-output")
        deadline = int(time.time() * 1000) + 120000
        documents = []
        for slot in range(20, 90):
            bootstrap = dict(schemaVersion=1, namespace="docs-live-source-control-v1", **{k:run[k]
                for k in ["runId", "sourceHead", "sourceTree", "profile"]},
                manifestSha256=manifest["sha256"], bodyBookSha256=body["sha256"],
                deadlineUnixMilliseconds=deadline, cleanupMilliseconds=60000,
                slot=slot, originalKey=entries[slot]["key"])
            documents.append(dict(slot=slot, originalKey=bootstrap["originalKey"], route=f"/case-{slot}.html",
                fragment=quote(encoded(dict(docsLiveSourceControl=bootstrap)).decode(), safe="")))
        c = dict(kind="Root-preselected-authored-case-held-logical-surface-v1" if logical else
            "Root-preselected-authored-case-held-v1", operator="Root", automaticRetry=False,
            forcedKill=False, centralCurrentAdmissionProved=False, **ORIGIN_GATES,
            sourceRoot=str(source), sourceHead=head, sourceTree=tree, requiredInputs=refs,
            outputDirectory=str(out), deadlineUnixMilliseconds=deadline, cleanupMilliseconds=60000,
            **({} if logical else dict(viewportFrameSpecRef=frame)), egoCLIRef=ego, documents=documents,
            httpResources=[dict(route=d["route"], ref=resource, contentType="text/html") for d in documents],
            faviconRoutes=["/favicon.ico"], webPhase=dict(space=1, page="p1", nativeQualificationRef=native,
                requiredInputs=([native] if logical else [frame,native]) + refs[:len(module._FIXED_SOURCES)],
                auditOutputDirectory=str(out / "Web-audit"), caseRunOptions=dict(authoredCaseBookRef=case,
                    **(dict(selectedLogicalSurface=True) if logical else dict(viewportFrameSpecRef=frame)),
                    rootJournalOptions=dict(run=run, outputDirectory=str(out / "Web-journal")),
                    originProofOutputDirectory=str(out / "Web-origin"), caseOutputDirectory=str(out / "Web-case"))),
            nativeArguments={"worktree":str(source), "flutter":flutter["path"], "manifest":manifest["path"],
                "manifest-sha256":manifest["sha256"], "book":body["path"], "book-sha256":body["sha256"],
                "case-book":case["path"], "case-book-sha256":case["sha256"], "root-go":go["path"],
                "root-go-sha256":go["sha256"], "output":str(out / "Native"), "source-head":head,
                "source-tree":tree, "deadline-unix-milliseconds":deadline, "cleanup-milliseconds":60000,
                "maximum-frame-bytes":16777216, **({"selected-root-raster":True} if logical else {})})
        if change:
            change(c)
        pin = inputs.publish("configuration.json", encoded(c))
        return PinnedFile.read(Path(pin["path"]), pin["sha256"]), c, resource

    def root_instance(self, change=None, *, logical=False):
        pin, c, resource = self.configuration(change,logical=logical)
        with mock.patch.object(Scope, "capture", return_value=self.unit_scope()):
            root = module._HeldRoot(pin)
        self.http_owners.append(root._http)
        self.addCleanup(lambda: root._journal.close() if root._state != "closed" else None)
        return root, c, resource

    def logical_data(self, root, row, platform):
        fields=["fontFamily","fontWeight","fontSizePx","lineHeightPx","letterSpacingPx","color",
            "backgroundColor","borderColor","borderWidthPx","borderRadiusPx","paddingPx",
            "outlineWidthPx","outlineOffsetPx","boxShadow","opacity","widthPx","heightPx"]
        return dict(schemaVersion=1,kind="historical-held-original-Button-logical-surface",
            recipe=dict(recipe="original-variant-row-Button-plainText-v1",key=row["originalKey"],
                requestSha256="c"*64,bodyCaseSha256="d"*64,sceneValueSha256="a"*64,
                sceneMetadataSha256="b"*64,sourceAuthenticated=False,sharedCaseAuthenticated=False,
                sharedFrameProved=False,pairEligible=False,cropCorrespondenceProved=False),
            roles=_original_surface_roles(platform),
            sourceOrigin=dict(platform=platform,fields=[dict(field=name,sourceStatus="unproved",
                dependencies=["borderWidthPx"] if name=="borderColor" else
                    ["outlineWidthPx"] if name=="outlineOffsetPx" else [],
                rejectionReason="SYNTHETIC-unproved-origin-channel")for name in fields],**ORIGIN_GATES),**ORIGIN_GATES)

    def boundaries(self, root, fail=None, phase_change=None):
        """The fake owners are not claimed to be Native/Wire/Ego execution."""
        events = []
        test = self
        class NativeHeld:
            def __init__(self, owner, row): self.owner, self._row = owner, row
            def require_current(self):
                events.append(("native-current", self._row["slot"]))
                if fail == "native-initial" and not hasattr(self.owner, "guarded"):
                    raise Failure("synthetic initial stale")
                self.owner.guarded = True
            def consume(self):
                events.append(("native-capture", self._row["slot"]))
                if fail == "native-capture":
                    error = Failure("synthetic native capture primary")
                    self.owner.notify(error)
                    test.assertTrue(web.revoked)
                    events.append(("native-drain", self._row["slot"]))
                    raise error
                if root._logical_surface:
                    held=self;row=self._row;journal=self.owner.journal
                    logical=test.logical_data(root,row,"flutter")
                    raw=journal.publish(f"logical-raw-{row['slot']}.json",encoded(logical))
                    png=journal.publish(f"logical-{row['slot']}.bin",b"synthetic bytes; not an SDK PNG")
                    receipt=journal.publish(f"logical-receipt-{row['slot']}.json",encoded(dict(
                        kind="historical-Root-stored-Native-selected-logical-surface",slot=row["slot"],
                        originalKey=row["originalKey"],pngRef=png,rawRasterRef=raw,
                        metadata=dict(logicalSurface=logical,**ORIGIN_GATES),**ORIGIN_GATES)))
                    class Archive:
                        _selected_logical_surface=True
                        def _held(self,actual):
                            module.require(actual is row, "This exact currently held original is required")
                            test.assertIs(root._native._held,held)
                            test.assertIs(self._admission,held._admission)
                        def _validate_logical_surface(self,value,actual):
                            self._held(actual);test.assertEqual(value,logical)
                    self._archive=Archive();self._admission=object()
                    self._archive._admission=self._admission;self._archive._held_case=self
                    self._archive._progress={row["slot"]:dict(useRef=raw,admissionRetired=False,
                        selectedLogicalSurfaceRaster=dict(attempted=True,rawRef=raw,pngRef=png,receiptRef=receipt))}
                    if fail == "native-row-foreign":
                        self._row = dict(row)
                        test.assertEqual(self._row,row);test.assertIsNot(self._row,row)
                    elif fail == "root-row-wrong-key":
                        root._rows[self.owner.index]["originalKey"] = "foreign-Root-original-key"
                    elif fail == "root-row-wrong-slot":
                        root._rows[self.owner.index]["slot"] = row["slot"] + 1
        class Native:
            def __init__(self, args, *, deadline, notify_failure):
                test.assertIs(deadline, root._deadline); test.assertIsInstance(args, argparse.Namespace)
                self.notify, self._held, self._state, self.index = notify_failure, None, "new", 0
                self.child = mock.Mock(pid=123456789)
                self.child.poll.return_value = None
                self._resources = argparse.Namespace(scope=root._scope, child=self.child)
                # The real Native parser retains equal-valued independent rows.
                self.rows = json.loads(json.dumps(root._rows)) if root._logical_surface else root._rows
            def __enter__(self):
                self._state="ready";events.append(("native-open",))
                if root._logical_surface:
                    test.assertIs(root._args.selected_root_raster,True)
                    test.assertIs(root._args.selected_logical_surface,True)
                    test.assertFalse(hasattr(root._args,"viewport_frame_spec"))
                    self.journal=module.Journal(root._args.output)
                return self
            def acquire_next(self):
                test.assertIsNone(self._held)
                self._held = NativeHeld(self, self.rows[self.index]); self._state="held"
                events.append(("native-acquire", self._held._row["slot"])); return self._held
            def release_current(self):
                test.assertIsNone(root._active_control); test.assertIsNone(web.active)
                events.append(("native-release", self._held._row["slot"]))
                self._held=None; self._state="ready"; self.index+=1
            def finish(self):
                test.assertEqual(self.index, 70); test.assertTrue(web.finished)
                events.append(("native-EOF",)); self.child.poll.return_value=0; return 0
            def __exit__(self, kind, cause, trace):
                if cause:
                    test.assertTrue(web is None or web.revoked)
                    events.append(("native-error-drain",)); self.child.poll.return_value=1
                if root._logical_surface:self.journal.close()
                self._state="closed"; return False
        class WebHeld:
            def __init__(self, owner, row): self.owner, self.row = owner, row; self.slot=row["slot"]; self.original_key=row["originalKey"]
            def require_current(self): events.append(("web-current",self.slot)); return {}
            def capture_and_store(self):
                events.append(("web-capture",self.slot))
                web.journal.publish("raw-"+str(self.slot)+".bin",b"synthetic raw retained on failure")
                if fail == "web-capture": raise FileExistsError("synthetic capture EEXIST primary")
                if fail == "native-receipt-tamper":
                    progress=root._native._held._archive._progress[self.slot]["selectedLogicalSurfaceRaster"]
                    Path(progress["receiptRef"]["path"]).write_bytes(b"changed actual retained Native receipt")
                return {}
        class Web:
            def __init__(self, **kwargs):
                test.assertIs(kwargs["scope"],root._scope);test.assertIs(kwargs["deadline"],root._deadline)
                test.assertIs(kwargs["journal"],root._journal);test.assertIs(kwargs["inputs"],root._inputs)
                self.config=kwargs["configuration"];self.active=None;self.index=0;self.revoked=False;self.finished=False
                self.journal=module.Journal(Path(self.config["auditOutputDirectory"]));self.results=[]
            def start(self):
                test.assertIsNotNone(root._native._held);test.assertIsNotNone(root._http._server)
                events.append(("web-start",));return self
            def acquire_next(self):
                self.active=WebHeld(self,root._rows[self.index]);events.append(("web-acquire",self.active.slot));return self.active
            def finish_case(self, held):
                test.assertIs(held,self.active);test.assertIsNone(root._active_control)
                events.append(("web-finish",held.slot))
                history=self.journal.publish(f"case-{held.slot}.json",encoded({"syntheticOnly":True}))
                use=self.journal.publish(f"use-{held.slot}.json",encoded({"syntheticOnly":True}))
                self.results.append(dict(slot=held.slot,originalKey=held.original_key,historyRef=history,useRef=use))
                self.active=None;self.index+=1;return {}
            def finish(self):
                test.assertEqual(self.index,70);events.append(("web-EOF",))
                commands=[]
                for row in root._rows:
                    for op in ["acquire-next","require-current","capture-and-store","require-current","finish-case"]:
                        commands.append(dict(operation=op,sequence=len(commands)+1))
                commands.append(dict(operation="whole-finish",sequence=351))
                cases=[dict(slot=r["slot"],originalKey=r["originalKey"],completeLocalCaseSequence=True,
                    retired=True,failure=None,heldViewportFrame=dict(captureStored=True,remoteFinished=True,
                        completed=True,postCaptureCurrentObserved=True,cleanupErrors=[],**ORIGIN_GATES),**ORIGIN_GATES)
                    for r in root._rows]
                origin_rows=[dict(proofRef=None)for _ in range(280)]
                if root._logical_surface:
                    for row,result,case in zip(root._rows,self.results,cases):
                        slot=row["slot"];logical=test.logical_data(root,row,"web")
                        origin_rows[slot]["proofRef"]=self.journal.publish(f"origin-{slot}.json",
                            encoded(dict(projection=logical["sourceOrigin"])))
                        geometry=self.journal.publish(f"logical-geometry-{slot}.json",encoded(dict(syntheticOnly=True)))
                        png=self.journal.publish(f"logical-{slot}.bin",b"synthetic Web raw; not a browser PNG")
                        metadata=self.journal.publish(f"logical-metadata-{slot}.json",encoded(dict(
                            kind="historical-local-VariantRow-selected-logical-surface",
                            target="same-held-original-Button-logical-surface",captureValidated=True,
                            pairedSourceAuthority=False,cleanupErrors=[],geometryRef=geometry,pngRef=png,
                            logicalSurface=logical,**ORIGIN_GATES)))
                        raw=self.journal.publish(f"logical-raw-{slot}.json",encoded(dict(
                            kind="historical-held-selected-logical-surface-raw-capture",logicalSurface=logical,
                            pngRef=png,captureValidated=False,remoteLeaseFinishObserved=False,**ORIGIN_GATES)))
                        guard=self.journal.publish(f"logical-current-{slot}.json",encoded(dict(logicalSurface=logical,**ORIGIN_GATES)))
                        exchange=self.journal.publish(f"logical-exchange-{slot}.json",encoded(dict(syntheticOnly=True)))
                        case["heldSelectedLogicalSurface"]=dict(case.pop("heldViewportFrame"),
                            rawCaptureRef=raw,liveAdmissionSerialized=False,
                            currentnessRefs=[dict(purpose="synthetic-local-current",rawRef=guard,exchangeRef=exchange)])
                        case["selectedLogicalSurface"]=dict(geometryRef=geometry,pngRef=png,
                            metadataRef=metadata,validated=True,failure=None)
                        result["useRef"]=self.journal.publish(f"logical-use-{slot}.json",
                            encoded(dict(selectedLogicalSurfaceRef=metadata,**ORIGIN_GATES)))
                        result["historyRef"]=self.journal.publish(f"logical-case-{slot}.json",encoded(case))
                phase=dict(kind="historical-known-held-logical-surface-Web-authored-case-phase" if root._logical_surface else
                    "historical-known-held-Web-authored-case-phase",sourceHead=root._c["sourceHead"],
                    sourceTree=root._c["sourceTree"],failure=None,cleanupErrors=[],completeLocalCases=70,
                    originalRows=280,explicitUnsupportedRows=210,wholeFinishRequested=True,ownedControlSocketClosed=True,
                    commands=commands,responses=[{}]*352,results=self.results,**ORIGIN_GATES)
                history=dict(kind="historical-Root-authored-case-run",failure=None,acquiredCases=70,completedCases=70,
                    cases=cases,**ORIGIN_GATES)
                if root._logical_surface:history["origin"]=dict(originStore=dict(rows=origin_rows))
                if phase_change: phase_change(phase,history)
                for name,value in [("phase-EOF",phase),("run-history",history),
                                   ("native-before",test.native_view),("native-after",test.native_view)]:
                    self.journal.publish(name+".json",encoded(value))
                self.finished=True
                if fail == "http-final-tamper":
                    Path(root._c["httpResources"][0]["ref"]["path"]).write_bytes(b"stale HTTP input")
                return self.audit()
            def revoke(self,cause=None): self.revoked=True;self.active=None;events.append(("web-revoke",))
            def close(self,cause=None):
                self.revoke(cause);self.journal.close();events.append(("web-close",))
                if fail == "cleanup":raise RuntimeError("synthetic cleanup primary")
            def audit(self): return dict(cleanupErrors=[],actualCLIExitCode=0 if self.finished else 1,
                whole70ActualCLIEnded=self.finished,completedLocalWebCases=self.index)
        web=None
        def create_web(**kwargs):
            nonlocal web
            web=Web(**kwargs);return web
        return events, mock.patch.object(module,"_NativeAuthoredCaseSession",Native), mock.patch.object(module,"_WebHeldTransport",side_effect=create_web)

    def test_complete70_retains_actual_boundary_order_and_one_shared_clock(self):
        root,_,_=self.root_instance();events,native,web=self.boundaries(root)
        with native,web:self.assertEqual(root.run(),0)
        self.assertEqual(len(root._completed),70)
        self.assertLess(events.index(("native-current",20)),events.index(("web-start",)))
        self.assertLess(events.index(("web-EOF",)),events.index(("native-EOF",)))
        for slot in range(20,90):
            segment=[e[0]for e in events if len(e)==2 and e[1]==slot]
            self.assertEqual(segment,(["native-acquire","native-current"]if slot==20 else["native-acquire"])+
                ["web-acquire","native-current","web-current","native-capture","web-capture",
                 "native-current","web-current","web-finish","native-release"])
        eof=json.loads((root._journal.path/"held-Root-EOF.json").read_bytes())
        self.assertIsNone(eof["failure"]);self.assertEqual(eof["completedLocalHeldCases"],70)
        self.assertTrue(eof["actualNativeWholeEOFReturned"]and eof["actualWebWholeEOFVerified"])
        self.assertTrue(eof["actualHTTPListenerClosed"]and eof["actualHTTPThreadJoined"])
        self.assertTrue(all(eof[k]is False for k in ORIGIN_GATES))
        with self.assertRaisesRegex(Failure,"one-shot"):root.run()

    def test_initial_native_stale_never_allocates_http_or_web(self):
        root,_,_=self.root_instance();events,native,web=self.boundaries(root,fail="native-initial")
        with native,web,self.assertRaisesRegex(Failure,"initial stale"):root.run()
        self.assertIsNone(root._http._server);self.assertNotIn(("web-start",),events)

    def test_native_notifier_revokes_web_before_native_failure_wait(self):
        root,_,_=self.root_instance();events,native,web=self.boundaries(root,fail="native-capture")
        with native,web,self.assertRaisesRegex(Failure,"native capture primary"):root.run()
        self.assertLess(events.index(("web-revoke",)),events.index(("native-drain",20)))
        self.assertIsNone(root._active_control);self.assertEqual(root._completed,[])

    def test_web_IO_primary_retires_before_native_drain_and_keeps_raw(self):
        root,c,_=self.root_instance();events,native,web=self.boundaries(root,fail="web-capture")
        with native,web,self.assertRaisesRegex(FileExistsError,"EEXIST primary"):root.run()
        self.assertLess(events.index(("web-revoke",)),events.index(("native-error-drain",)))
        self.assertEqual((Path(c["webPhase"]["auditOutputDirectory"])/"raw-20.bin").read_bytes(),b"synthetic raw retained on failure")
        self.assertEqual(root._completed,[])

    def test_cli_success_cannot_hide_host_failure_or_worker_runtime_error(self):
        root,_,_=self.root_instance()
        def change(phase,history):
            history["cases"][0]["workerBuffer"]={"nativeResult":{"events":[
                dict(method="Runtime.consoleAPICalled",params=dict(type="error"))]}}
        _,native,web=self.boundaries(root,phase_change=change)
        with native,web,self.assertRaisesRegex(Failure,"runtime error"):root.run()
        self.assertFalse(root._web_finished);self.assertFalse(root._native_finished)

    def test_actual_phase_failure_after_whole_ack_refuses_success(self):
        root,_,_=self.root_instance();_,native,web=self.boundaries(root,
            phase_change=lambda phase,history:phase.update(failure="synthetic late EOF failure"))
        with native,web,self.assertRaisesRegex(Failure,"phase EOF"):root.run()

    def test_HTTP_payload_is_not_rescanned_per_command_but_final_tamper_fails(self):
        root,_,resource=self.root_instance();self.assertNotIn(resource,[p.ref()for p in root._inputs])
        _,native,web=self.boundaries(root,fail="http-final-tamper")
        with native,web,self.assertRaises(Failure):root.run()
        eof=json.loads((root._journal.path/"held-Root-EOF.json").read_bytes())
        self.assertIsNotNone(eof["failure"]);self.assertTrue(eof["actualHTTPListenerClosed"])

    def test_cleanup_failure_prevents_success(self):
        root,_,_=self.root_instance();_,native,web=self.boundaries(root,fail="cleanup")
        with native,web,self.assertRaisesRegex(RuntimeError,"cleanup primary"):root.run()

    def test_config_cannot_nominate_callback_or_historical_completion(self):
        pin,c,_=self.configuration(lambda c:c.update(factory="not-a-fixed-producer"))
        with mock.patch.object(Scope,"capture",return_value=self.unit_scope()),self.assertRaises(Failure):
            module._HeldRoot(pin)
        self.assertFalse(Path(c["outputDirectory"]).exists())

    def test_missing_frame_direct_pin_refuses_before_output_creation(self):
        pin,c,_=self.configuration(lambda c:c["requiredInputs"].remove(c["viewportFrameSpecRef"]))
        with mock.patch.object(Scope,"capture",return_value=self.unit_scope()),self.assertRaises(Failure):
            module._HeldRoot(pin)
        self.assertFalse(Path(c["outputDirectory"]).exists())

    def test_logical_mode_is_closed26_explicit_native_flags_and_unchanged_original_urls(self):
        root,c,_=self.root_instance(logical=True)
        self.assertEqual(len(c),26);self.assertNotIn("viewportFrameSpecRef",c)
        self.assertIsNone(root._frame)
        self.assertIs(root._args.selected_root_raster,True)
        self.assertIs(root._args.selected_logical_surface,True)
        self.assertFalse(hasattr(root._args,"viewport_frame_spec"))
        self.assertEqual(root._fragments,[d["fragment"]for d in c["documents"]])
        self.assertNotIn("viewportFrameSpecRef",c["webPhase"]["caseRunOptions"])
        self.assertTrue(c["webPhase"]["caseRunOptions"]["selectedLogicalSurface"])

    def test_logical_complete70_keeps_both_post_current_before_revoke_release_and_native_receipts(self):
        root,_,_=self.root_instance(logical=True);events,native,web=self.boundaries(root)
        book_path=Path(root._args.case_book);book_before=book_path.read_bytes()
        for row in root._rows:
            semantic=json.loads(book_before)["originalRows"][row["slot"]]["semanticDeclaration"]
            self.assertEqual(set(semantic),set(_original_button_props()))
            self.assertNotIn("recipe",semantic);self.assertNotIn("roles",semantic)
        with native,web:self.assertEqual(root.run(),0)
        self.assertEqual(root._native.rows,root._rows)
        for native_row,root_row in zip(root._native.rows,root._rows):
            self.assertIsNot(native_row,root_row)
        self.assertEqual(book_path.read_bytes(),book_before)
        self.assertLess(events.index(("native-current",20)),events.index(("web-start",)))
        self.assertLess(events.index(("web-EOF",)),events.index(("native-EOF",)))
        for slot in range(20,90):
            segment=[e[0]for e in events if len(e)==2 and e[1]==slot]
            self.assertEqual(segment,(["native-acquire","native-current"]if slot==20 else["native-acquire"])+
                ["web-acquire","native-current","web-current","native-capture","web-capture",
                 "native-current","web-current","web-finish","native-release"])
        eof=json.loads((root._journal.path/"held-Root-EOF.json").read_bytes())
        self.assertIsNone(eof["failure"]);self.assertEqual(len(eof["cases"]),70)
        for case in eof["cases"]:
            receipt=json.loads(Path(case["nativeLogicalSurfaceRef"]["path"]).read_bytes())
            self.assertEqual(len(receipt["metadata"]["logicalSurface"]["sourceOrigin"]["fields"]),17)
        self.assertTrue(eof["actualNativeWholeEOFReturned"]and eof["actualWebWholeEOFVerified"])
        self.assertTrue(all(eof[key] is False for key in ORIGIN_GATES))

    def test_logical_capture_failure_still_retires_web_before_native_drain(self):
        for failure in ["native-capture","web-capture","native-receipt-tamper",
                        "native-row-foreign","root-row-wrong-key","root-row-wrong-slot"]:
            with self.subTest(failure=failure):
                root,_,_=self.root_instance(logical=True);events,native,web=self.boundaries(root,fail=failure)
                with native,web,self.assertRaises((Failure,FileExistsError)) as caught:root.run()
                if failure == "native-row-foreign":
                    self.assertIn("This exact currently held original is required",str(caught.exception))
                elif failure in ["root-row-wrong-key","root-row-wrong-slot"]:
                    self.assertIn("Native held original must match the Root declaration",str(caught.exception))
                drain=("native-drain",20)if failure=="native-capture"else("native-error-drain",)
                self.assertLess(events.index(("web-revoke",)),events.index(drain))
                self.assertIsNone(root._active_control);self.assertEqual(root._completed,[])

    def test_logical_configuration_cannot_select_viewport_legacy_raster_or_untyped_opt_in(self):
        changes=[lambda c:c.update(viewportFrameSpecRef={}),
            lambda c:c["nativeArguments"].pop("selected-root-raster"),
            lambda c:c["nativeArguments"].update({"selected-root-raster":False}),
            lambda c:c["webPhase"]["caseRunOptions"].update(selectedLogicalSurface="true"),
            lambda c:c["webPhase"]["caseRunOptions"].update(viewportFrameSpecRef=None),
            lambda c:c["webPhase"]["caseRunOptions"].update(selectedRootRaster=True)]
        for change in changes:
            with self.subTest(change=changes.index(change)):
                pin,c,_=self.configuration(change,logical=True)
                with mock.patch.object(Scope,"capture",return_value=self.unit_scope()),self.assertRaises(Failure):
                    module._HeldRoot(pin)
                self.assertFalse(Path(c["outputDirectory"]).exists())

    def test_logical_whole_ack_cannot_hide_old_phase_or_incomplete_new_capsule(self):
        changes=[lambda p,h:p.update(kind="historical-known-held-Web-authored-case-phase"),
            lambda p,h:h["cases"][0]["heldSelectedLogicalSurface"].update(remoteFinished=False),
            lambda p,h:h["cases"][0]["selectedLogicalSurface"].update(validated=False)]
        for change in changes:
            with self.subTest(change=changes.index(change)):
                root,_,_=self.root_instance(logical=True);_,native,web=self.boundaries(root,phase_change=change)
                with native,web,self.assertRaises(Failure):root.run()
                self.assertFalse(root._web_finished);self.assertFalse(root._native_finished)


if __name__ == "__main__":
    unittest.main()
