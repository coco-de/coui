"""Real FS/socket/subprocess + synthetic scope/data controls, UNQUALIFIED.

The scope guard is explicitly mocked in these units. They grant no Darwin peer,
normal Flutter, case-origin or full70 credit; genuine known Root qualification
must execute separately. Existing real Darwin tests remain registered unchanged.
"""
import copy
import os
from pathlib import Path
import subprocess
import sys
import unittest
from unittest import mock

from tool.parity.src.source.native_docs_live_source_parent import (
    Failure, NAMESPACE, ORIGIN_GATES, PinnedFile, Scope, decode, encoded, sha,
)
from tool.parity.src.source.native_docs_authored_case_parent import (
    NAMESPACE as CASE_NAMESPACE, QUANTITY, _NativeAuthoredCaseArchive, _validate_book,
)
from tool.parity.test.source.native_docs_live_source_parent_test import OwnedResources
from tool.parity.test.source import native_docs_source_origin_parent_test as origin_test_helpers


class NativeCaseDataAndFilesystemTests(OwnedResources):
    def scenario(self):
        origin, wire, peer, row, source, accepted, projection, event = origin_test_helpers.NativeOriginDataAndFilesystemTests.scenario(self)
        rows = [dict(originalKey=value["originalKey"], slot=value["slot"], supported=value["supported"])
                for value in origin.rows]
        for item in origin.book["cases"]:
            item.update(caseValueSha256="c" * 64, originalScene=dict(selections=[dict(kind="props", component="button")]))
        cases = dict(schemaVersion=1, kind=QUANTITY, originalBodyBookValueSha256="d" * 64,
            originalRows=[dict(quantityId=QUANTITY, originalKey=value["originalKey"], slot=value["slot"],
                originalRequestValueSha256="a" * 64, originalBodyCaseValueSha256="c" * 64,
                originalSelection=dict(kind="props", component="button") if value["supported"] else None,
                semanticDeclaration=dict(component="button", childText="synthetic-unit-original") if value["supported"] else None,
                unsupportedReason=origin.rows[value["slot"]]["unsupportedReason"],
                authoredCaseSha256="e" * 64, supported=value["supported"], **ORIGIN_GATES) for value in rows], **ORIGIN_GATES)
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
        archive = _NativeAuthoredCaseArchive(wire, case_journal, origin, scope, child, pin, rows)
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
