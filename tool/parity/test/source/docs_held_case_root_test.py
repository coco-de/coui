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


class HeldRootTests(HTTPResources):
    def configuration(self, change=None):
        source = self.root / "source"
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
            supportsBody=20 <= slot < 90) for slot, e in enumerate(entries)],
            originalRequestBook=dict(requests=[dict(descriptor=e) for e in entries])))
        case = publish("case.json", dict(unitDataNotAdmission=True))
        frame = publish("frame.json", dict(schemaVersion=1, quantityId="variant-row-whole-viewport-frame-v1",
            profile=PROFILE, frame=dict(x=0, y=0, width=800, height=1200, pixelRatio=1),
            layoutPolicy="retain-original-normal-stage-and-host", coordinateSpace="actual-viewport-origin",
            extent="finite-viewport-only", **ORIGIN_GATES))
        flutter = publish("nonexecutable-SDK-fixture", dict(neverExecuted=True))
        ego = publish("nonexecutable-Ego-fixture", dict(neverExecuted=True))
        self.native_view = dict(width=960, height=891, dpr=2, screen=dict(width=1728, height=1117))
        native = publish("native.json", dict(qualifiedNative=self.native_view))
        run = dict(runId="synthetic-held-root-not-authority", sourceHead=head, sourceTree=tree, profile=PROFILE)
        go = publish("NativeGO.json", dict(operator="Root", sourceHead=head, sourceTree=tree,
            runId=run["runId"], viewportFrameSpecRef=frame, authoredCaseBookSha256=case["sha256"], flutterRef=flutter))
        # This actual HTML is deliberately not duplicated among critical inputs.
        resource = inputs.publish("normal.html", b"<html><body>owned synthetic HTTP bytes</body></html>")
        out = self.root.resolve() / "Root-output"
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
        c = dict(kind="Root-preselected-authored-case-held-v1", operator="Root", automaticRetry=False,
            forcedKill=False, centralCurrentAdmissionProved=False, **ORIGIN_GATES,
            sourceRoot=str(source), sourceHead=head, sourceTree=tree, requiredInputs=refs,
            outputDirectory=str(out), deadlineUnixMilliseconds=deadline, cleanupMilliseconds=60000,
            viewportFrameSpecRef=frame, egoCLIRef=ego, documents=documents,
            httpResources=[dict(route=d["route"], ref=resource, contentType="text/html") for d in documents],
            faviconRoutes=["/favicon.ico"], webPhase=dict(space=1, page="p1", nativeQualificationRef=native,
                requiredInputs=[frame, native, *refs[:len(module._FIXED_SOURCES)]],
                auditOutputDirectory=str(out / "Web-audit"), caseRunOptions=dict(authoredCaseBookRef=case,
                    viewportFrameSpecRef=frame, rootJournalOptions=dict(run=run, outputDirectory=str(out / "Web-journal")),
                    originProofOutputDirectory=str(out / "Web-origin"), caseOutputDirectory=str(out / "Web-case"))),
            nativeArguments={"worktree":str(source), "flutter":flutter["path"], "manifest":manifest["path"],
                "manifest-sha256":manifest["sha256"], "book":body["path"], "book-sha256":body["sha256"],
                "case-book":case["path"], "case-book-sha256":case["sha256"], "root-go":go["path"],
                "root-go-sha256":go["sha256"], "output":str(out / "Native"), "source-head":head,
                "source-tree":tree, "deadline-unix-milliseconds":deadline, "cleanup-milliseconds":60000,
                "maximum-frame-bytes":16777216})
        if change:
            change(c)
        pin = inputs.publish("configuration.json", encoded(c))
        return PinnedFile.read(Path(pin["path"]), pin["sha256"]), c, resource

    def root_instance(self, change=None):
        pin, c, resource = self.configuration(change)
        with mock.patch.object(Scope, "capture", return_value=self.unit_scope()):
            root = module._HeldRoot(pin)
        self.http_owners.append(root._http)
        self.addCleanup(lambda: root._journal.close() if root._state != "closed" else None)
        return root, c, resource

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
        class Native:
            def __init__(self, args, *, deadline, notify_failure):
                test.assertIs(deadline, root._deadline); test.assertIsInstance(args, argparse.Namespace)
                self.notify, self._held, self._state, self.index = notify_failure, None, "new", 0
                self.child = mock.Mock(pid=123456789)
                self.child.poll.return_value = None
                self._resources = argparse.Namespace(scope=root._scope, child=self.child)
            def __enter__(self): self._state="ready"; events.append(("native-open",)); return self
            def acquire_next(self):
                test.assertIsNone(self._held)
                self._held = NativeHeld(self, root._rows[self.index]); self._state="held"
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
                self._state="closed"; return False
        class WebHeld:
            def __init__(self, owner, row): self.owner, self.row = owner, row; self.slot=row["slot"]; self.original_key=row["originalKey"]
            def require_current(self): events.append(("web-current",self.slot)); return {}
            def capture_and_store(self):
                events.append(("web-capture",self.slot))
                web.journal.publish("raw-"+str(self.slot)+".bin",b"synthetic raw retained on failure")
                if fail == "web-capture": raise FileExistsError("synthetic capture EEXIST primary")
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
                phase=dict(kind="historical-known-held-Web-authored-case-phase",sourceHead=root._c["sourceHead"],
                    sourceTree=root._c["sourceTree"],failure=None,cleanupErrors=[],completeLocalCases=70,
                    originalRows=280,explicitUnsupportedRows=210,wholeFinishRequested=True,ownedControlSocketClosed=True,
                    commands=commands,responses=[{}]*352,results=self.results,**ORIGIN_GATES)
                history=dict(kind="historical-Root-authored-case-run",failure=None,acquiredCases=70,completedCases=70,
                    cases=cases,**ORIGIN_GATES)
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


if __name__ == "__main__":
    unittest.main()
