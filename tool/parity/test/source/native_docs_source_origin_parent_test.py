"""Synthetic channel data with real FS; not actual Native-origin qualification.

The unchanged legacy suite retains real Darwin admission tests. A new fixed
Native parent/producer whole70 run is independently required after source GO.
"""
import copy
import json
from pathlib import Path
import socket
import unittest

from tool.parity.src.source.native_docs_live_source_parent import (
    Failure, NAMESPACE, ORIGIN_GATES, ORIGIN_NAMESPACE, PinnedFile,
    _NativeOriginArchive, encoded,
)
from tool.parity.test.source.native_docs_live_source_parent_test import OwnedResources

FIELDS = ['fontFamily','fontWeight','fontSizePx','lineHeightPx','letterSpacingPx',
    'color','backgroundColor','borderColor','borderWidthPx','borderRadiusPx','paddingPx',
    'outlineWidthPx','outlineOffsetPx','boxShadow','opacity','widthPx','heightPx']


class NativeOriginDataAndFilesystemTests(OwnedResources):
    def scenario(self):
        wire, peer = self.wire(maximum=1048576)
        rows = [dict(originalKey='unit-original-'+str(slot), slot=slot,
                     supported=20 <= slot < 90) for slot in range(280)]
        dependencies = {field: ['borderWidthPx'] if field=='borderColor' else [] for field in FIELDS}
        book = dict(cases=[dict(originalRequestValueSha256='a'*64,
            unsupportedReason=None if row['supported'] else 'unit unsupported') for row in rows],
            originalRequestBook=dict(requests=[dict(dependencies=dependencies) for _ in rows]))
        journal = self.journal()
        archive = _NativeOriginArchive(wire, journal, book, rows)
        row=rows[20]
        fields=[dict(field=field,status='observed',dependencies=dependencies[field]) for field in FIELDS]
        source=dict(observation=dict(fields=fields,localEvidence=dict(frameId=None,sourceProofId=None)))
        source_literal=encoded(source).decode()
        payload=dict(localHistory=dict(status='accepted',sourceRecordValueSha256='b'*64,**ORIGIN_GATES),
                     sourceLiteral=source_literal, normalOwnersRetired=False,**ORIGIN_GATES)
        accepted=dict(namespace=NAMESPACE,event='accepted',runId=wire.run_id,
                      originalKey=row['originalKey'],slot=row['slot'],payload=payload)
        source_ref=wire.journal.publish('source-020.json',source_literal.encode())
        accepted_ref=wire.journal.publish('accepted-020.json',encoded(accepted))
        projection=dict(schemaVersion=1,kind='historical-docs-native-source-origin-projection',
            namespace=ORIGIN_NAMESPACE,runId=wire.run_id,originalKey=row['originalKey'],slot=20,
            platform='flutter',scope='accepted-source-origin-only',requestSha256='a'*64,
            sourceSha256='b'*64,fields=[dict(field=field,sourceStatus='observed',
                dependencies=dependencies[field],rejectionReason=None) for field in FIELDS],**ORIGIN_GATES)
        def event(value):
            return dict(namespace=NAMESPACE,event='origin-projection',runId=wire.run_id,
                originalKey=row['originalKey'],slot=20,
                payload=dict(projectionLiteral=encoded(value).decode(),**ORIGIN_GATES))
        return archive,wire,peer,row,source_ref,accepted_ref,projection,event

    def test_synthetic_wire_real_fs_retains_all17_and_whole280_without_authority(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        p.sendall(encoded(event(proof)))
        result=a.query_after_durable_accept(row,source,accepted)
        a.require_release(row)
        data=json.loads(PinnedFile.read(Path(result['path'])).raw)
        self.assertEqual(data['projection'],proof)
        self.assertEqual(len(a.rows),280)
        self.assertEqual(sum(not row['supported'] for row in a.rows),210)
        self.assertEqual(len(data['projection']['fields']),17)
        self.assertTrue(all(data[key] is False for key in ORIGIN_GATES))
        self.assertTrue(all(row['proofRef'] is None for row in a.rows if row['slot']!=20))
        with self.assertRaises(Failure):a.require_complete()
        sent=json.loads(p.recv(1048576))
        self.assertEqual(sent,dict(namespace=ORIGIN_NAMESPACE,operation='query-origin',
            runId=w.run_id,originalKey=row['originalKey'],slot=20))

    def test_real_accepted_write_obstruction_cannot_reach_query(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        before=PinnedFile.read(Path(accepted['path'])).raw
        with self.assertRaises(FileExistsError):
            a.persist_accepted_then_query(row,source,before)
        self.assertEqual(PinnedFile.read(Path(accepted['path'])).raw,before)
        self.assertFalse(a.rows[20]['queryAttempted'])
        p.setblocking(False)
        with self.assertRaises(BlockingIOError):p.recv(1)

    def test_actual_accepted_byte_tamper_blocks_the_query_before_send(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        Path(accepted['path']).write_bytes(b'changed accepted bytes')
        with self.assertRaises(Failure):a.query_after_durable_accept(row,source,accepted)
        self.assertFalse(a.rows[20]['queryAttempted'])
        p.setblocking(False)
        with self.assertRaises(BlockingIOError):p.recv(1)

    def test_real_raw_projection_obstruction_keeps_exact_incoming_literal(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        a.journal.publish('raw-020.json',b'keep existing raw destination')
        p.sendall(encoded(event(proof)))
        with self.assertRaises(FileExistsError):a.query_after_durable_accept(row,source,accepted)
        self.assertEqual(a.last_literal,encoded(proof).decode())
        self.assertIsNone(a.rows[20]['proofRef'])
        self.assertEqual((a.journal.path/'raw-020.json').read_bytes(),b'keep existing raw destination')
        self.assertTrue((w.journal.path/'wire-000000.bin').exists())

    def test_real_proof_collision_retains_raw_and_accepted_without_next_release(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        a.journal.publish('proof-020.json',b'keep existing proof destination')
        p.sendall(encoded(event(proof)))
        with self.assertRaises(FileExistsError):a.query_after_durable_accept(row,source,accepted)
        self.assertEqual(PinnedFile.read(Path(a.rows[20]['rawProjectionRef']['path'])).raw,
            encoded(proof))
        self.assertIsNone(a.rows[20]['proofRef'])
        with self.assertRaises(Failure):a.require_release(row)
        self.assertTrue(Path(accepted['path']).exists())

    def test_retained_proof_tamper_blocks_the_actual_release_barrier(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        p.sendall(encoded(event(proof)))
        result=a.query_after_durable_accept(row,source,accepted)
        Path(result['path']).write_bytes(b'changed retained proof')
        with self.assertRaises(Failure):a.require_release(row)
        self.assertEqual(a.next,0)
        self.assertIsNone(a.rows[20]['retirementRef'])

    def test_foreign_equal_looking_run_slot_platform_or_gate_cannot_complete(self):
        for changes in [dict(runId='foreign'),dict(slot=21),dict(platform='web'),
                        dict(sourceSha256='c'*64),dict(requestSha256='d'*64),
                        dict(sourceAuthenticated=True),dict(sharedFrameProved=True)]:
            with self.subTest(changes=changes):
                a,w,p,row,source,accepted,proof,event=self.scenario()
                changed=copy.deepcopy(proof);changed.update(changes)
                p.sendall(encoded(event(changed)))
                with self.assertRaises(Failure):a.query_after_durable_accept(row,source,accepted)
                self.assertIsNone(a.rows[20]['proofRef'])
                self.assertIsNotNone(a.rows[20]['rawProjectionRef'])

    def test_changed_field_order_dependencies_or_observed_reason_is_rejected(self):
        for mode in ['order','dependency','missing','false-negative']:
            with self.subTest(mode=mode):
                a,w,p,row,source,accepted,proof,event=self.scenario()
                changed=copy.deepcopy(proof)
                if mode=='order':changed['fields'].reverse()
                if mode=='dependency':changed['fields'][7]['dependencies']=[]
                if mode=='missing':changed['fields'].pop()
                if mode=='false-negative':changed['fields'][0]['rejectionReason']='not genuine'
                p.sendall(encoded(event(changed)))
                with self.assertRaises(Failure):a.query_after_durable_accept(row,source,accepted)
                self.assertIsNone(a.rows[20]['proofRef'])

    def test_unproved_source_dependency_cannot_gain_a_null_origin_reason(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        original=json.loads(Path(source['path']).read_bytes())
        original['observation']['fields'][8]['status']='unproved'
        raw=encoded(original)
        source2=w.journal.publish('source-unproved.json',raw)
        ack=json.loads(Path(accepted['path']).read_bytes());ack['payload']['sourceLiteral']=raw.decode()
        accepted2=w.journal.publish('accepted-unproved.json',encoded(ack))
        p.sendall(encoded(event(proof)))
        with self.assertRaises(Failure):a.query_after_durable_accept(row,source2,accepted2)
        self.assertIsNone(a.rows[20]['proofRef'])

    def test_directory_replacement_cannot_publish_or_mark_a_complete_cohort(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        original=a.journal.path;original.rename(original.with_name(original.name+'-owned-old'))
        original.mkdir()
        p.sendall(encoded(event(proof)))
        with self.assertRaises(Failure):a.query_after_durable_accept(row,source,accepted)
        self.assertIsNotNone(a.last_literal)
        self.assertIsNone(a.rows[20]['proofRef'])
        with self.assertRaises(Failure):a.require_complete()

    def test_replay_and_next_original_cannot_bypass_normal_retirement(self):
        a,w,p,row,source,accepted,proof,event=self.scenario()
        p.sendall(encoded(event(proof)));a.query_after_durable_accept(row,source,accepted)
        with self.assertRaises(Failure):a.query_after_durable_accept(row,source,accepted)
        foreign=dict(row,slot=21,originalKey='unit-original-21')
        with self.assertRaises(Failure):a.query_after_durable_accept(foreign,source,accepted)
        self.assertEqual(a.next,0)


if __name__=='__main__':unittest.main()
