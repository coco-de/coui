"""Synthetic channel data with real FS; not actual Native-origin qualification.

The unchanged legacy suite retains real Darwin admission tests. A new fixed
Native parent/producer whole70 run is independently required after source GO.
"""
import copy
import json
import hashlib
from pathlib import Path
import socket
import unittest

from tool.parity.src.source.native_docs_live_source_parent import (
    Failure, NAMESPACE, ORIGIN_GATES, ORIGIN_NAMESPACE, PinnedFile,
    _NativeOriginArchive, _NativeOriginalRoleOriginArchive, original_role_roster,
    ROLE_NAMESPACE, ROLE_PROFILE, ROLE_GROUP_KIND, ROLE_SOURCES_KIND, ROLE_PROJECTION_KIND,
    encoded,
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


class NativeOriginalRoleGroupDataTests(OwnedResources):
    """Synthetic correlation data and real durable IO; no live source authority."""
    def scenario(self):
        wire, peer = self.wire(maximum=1048576, namespace=ROLE_NAMESPACE)
        dependencies = {field: ['borderWidthPx'] if field == 'borderColor' else []
                        for field in FIELDS}
        entries = [dict(key=f'synthetic-catalog-{slot}', component='button')
                   for slot in range(20430)]
        cases, groups = [], []
        for slot in range(90):
            roles = []
            for role_slot in range(6 if slot < 10 else 1):
                roles.append(dict(roleSlot=role_slot,
                    sourceRole=f'synthetic-normal-role-{role_slot}',
                    requestSha256=hashlib.sha256(f'request-{slot}-{role_slot}'.encode()).hexdigest(),
                    declarationSha256=hashlib.sha256(f'declaration-{slot}-{role_slot}'.encode()).hexdigest()))
            cases.append(dict(schemaVersion=1,
                originalRequest=dict(descriptor=entries[slot], dependencies=dependencies),
                originalScene=dict(tag='SizeSpec' if slot < 10 else 'Card' if slot < 20 else 'VariantRow'),
                roles=[dict(sourceRole=role['sourceRole'], requestSha256=role['requestSha256'])
                       for role in roles]))
            groups.append(dict(schemaVersion=2, kind=ROLE_GROUP_KIND, profile=ROLE_PROFILE,
                slot=slot, originalKey=entries[slot]['key'], roles=roles, **ORIGIN_GATES))
        manifest = dict(entries=entries)
        rows = original_role_roster(manifest, cases, groups)
        archive = _NativeOriginalRoleOriginArchive(wire, self.journal(), cases, rows)
        row = rows[0]
        def sources(status='pending'):
            roles = []
            for role in row['group']['roles']:
                source = dict(observation=dict(fields=[dict(field=field, status='observed',
                    dependencies=dependencies[field]) for field in FIELDS],
                    localEvidence=dict(frameId=None, sourceProofId=None)))
                literal = encoded(source).decode()
                history = dict(runId=wire.run_id, key=row['originalKey'],
                    sourceRole=role['sourceRole'], platform='flutter', status=status,
                    requestValueSha256=role['requestSha256'], declarationSha256=role['declarationSha256'],
                    sourceRecordValueSha256='e'*64, sourceLiteral=literal, **ORIGIN_GATES)
                roles.append(dict(**role, status=status, sourceLiteral=literal, history=history, failure=None))
            return dict(schemaVersion=2, kind=ROLE_SOURCES_KIND, profile=ROLE_PROFILE,
                runId=wire.run_id, slot=0, originalKey=row['originalKey'], platform='flutter',
                roles=roles, failure=None, **ORIGIN_GATES)
        def projection():
            return dict(schemaVersion=2, kind=ROLE_PROJECTION_KIND, profile=ROLE_PROFILE,
                runId=wire.run_id, slot=0, originalKey=row['originalKey'], platform='flutter',
                scope='accepted-source-origin-only', roles=[dict(roleSlot=role['roleSlot'],
                    sourceRole=role['sourceRole'], requestSha256=role['requestSha256'],
                    sourceSha256='e'*64, fields=[dict(field=field, sourceStatus='observed',
                        dependencies=dependencies[field], rejectionReason=None) for field in FIELDS])
                    for role in row['group']['roles']], **ORIGIN_GATES)
        def event(name, value):
            source = name in {'pending', 'accepted', 'finish-ready', 'group-closed', 'error'}
            payload = (dict(sourcesLiteral=encoded(value).decode(), complete=name != 'pending',
                normalOwnersRetired=name == 'group-closed', **ORIGIN_GATES) if source else
                dict(projectionLiteral=encoded(value).decode(), **ORIGIN_GATES))
            return dict(namespace=ROLE_NAMESPACE, event=name, runId=wire.run_id,
                originalKey=row['originalKey'], slot=0, payload=payload)
        return archive, wire, peer, manifest, cases, groups, row, sources, projection, event

    def test_full_manifest_and_complete_role_roster_are_preselected(self):
        a,w,p,manifest,cases,groups,row,sources,projection,event = self.scenario()
        self.assertEqual(len(a.rows), 90)
        self.assertEqual(sum(len(group['roles']) for group in groups), 140)
        for changed in ['missing', 'duplicate', 'reordered', 'request', 'descriptor', 'small-manifest']:
            selected_manifest, selected_cases, selected_groups = copy.deepcopy((manifest, cases, groups))
            if changed == 'missing': selected_groups[0]['roles'].pop()
            elif changed == 'duplicate': selected_groups[0]['roles'][1] = selected_groups[0]['roles'][0]
            elif changed == 'reordered': selected_groups[0]['roles'].reverse()
            elif changed == 'request': selected_groups[0]['roles'][0]['requestSha256'] = 'f'*64
            elif changed == 'descriptor': selected_cases[0]['originalRequest']['descriptor']['component'] = 'foreign'
            else: selected_manifest['entries'].pop()
            with self.assertRaises(Failure):
                original_role_roster(selected_manifest, selected_cases, selected_groups)

    def test_group_preserves_six_sources_and_all17_before_actual_retirement_data(self):
        a,w,p,m,c,g,row,sources,projection,event = self.scenario()
        a.retain_sources(row, event('pending', sources()), 'pending')
        a.retain_sources(row, event('accepted', sources('accepted')), 'accepted')
        with self.assertRaises(Failure): a.require_release(row)
        a.retain_projection(row, event('origin-projection', projection()), 'origin-projection')
        with self.assertRaises(Failure): a.require_release(row)
        a.retain_projection(row, event('current', projection()), 'current')
        a.require_release(row)
        a.retain_sources(row, event('finish-ready', sources('accepted')), 'finish-ready')
        a.retain_sources(row, event('group-closed', sources('accepted')), 'group-closed')
        self.assertIsNotNone(a.progress[0]['retirementRef'])
        self.assertEqual(len(a.projections_by_slot[0]['roles']), 6)
        self.assertTrue(all(len(role['fields']) == 17 for role in a.projections_by_slot[0]['roles']))
        self.assertTrue(all(a.snapshot()[gate] is False for gate in ORIGIN_GATES))
        with self.assertRaises(Failure): a.require_complete()

    def test_raw_group_and_role_prefix_survive_later_foreign_tuple(self):
        a,w,p,m,c,g,row,sources,projection,event = self.scenario()
        data = sources()
        data['roles'][-1]['sourceRole'] = 'foreign-later-role'
        literal = encoded(data).decode()
        with self.assertRaises(Failure):
            a.retain_sources(row, event('pending', data), 'pending')
        self.assertEqual(a.raw_literals[(0,'pending')], literal)
        self.assertEqual((a.journal.path/'sources-000-pending.json').read_bytes(), literal.encode())
        self.assertTrue(all((a.journal.path/f'source-000-{slot}-pending.json').exists() for slot in range(6)))
        self.assertEqual(w.commands, [])

    def test_real_group_publication_obstruction_keeps_incoming_literal(self):
        a,w,p,m,c,g,row,sources,projection,event = self.scenario()
        original = a.journal.publish('sources-000-pending.json', b'keep old destination')
        with self.assertRaises(FileExistsError):
            a.retain_sources(row, event('pending', sources()), 'pending')
        self.assertEqual(Path(original['path']).read_bytes(), b'keep old destination')
        self.assertEqual(a.raw_literals[(0,'pending')], encoded(sources()).decode())
        self.assertEqual(w.commands, [])

    def test_later_failed_reply_retains_prior_accepted_history_without_group_pass(self):
        a,w,p,m,c,g,row,sources,projection,event = self.scenario()
        data = sources()
        data['roles'][0]['status'] = data['roles'][0]['history']['status'] = 'accepted'
        data['roles'][1]['status'] = 'failed'
        data['roles'][1]['failure'] = 'later actual producer failure'
        data['failure'] = 'later actual producer failure'
        with self.assertRaises(Failure):
            a.retain_sources(row, event('error', data), 'accepted')
        retained = json.loads((a.journal.path/'sources-000-accepted.json').read_bytes())
        self.assertEqual(retained['roles'][0]['history']['status'], 'accepted')
        self.assertEqual(retained['failure'], data['failure'])
        self.assertIsNone(a.progress[0]['retirementRef'])
        with self.assertRaises(Failure): a.require_release(row)

    def test_changed_current_field_and_tampered_bytes_cannot_release(self):
        a,w,p,m,c,g,row,sources,projection,event = self.scenario()
        a.retain_sources(row, event('accepted', sources('accepted')), 'accepted')
        a.retain_projection(row, event('origin-projection', projection()), 'origin-projection')
        data = projection()
        data['roles'][1]['fields'][-1]['rejectionReason'] = 'foreign later disposition'
        with self.assertRaises(Failure): a.retain_projection(row, event('current', data), 'current')
        self.assertTrue((a.journal.path/'projection-000-current.json').exists())
        with self.assertRaises(Failure): a.require_release(row)
