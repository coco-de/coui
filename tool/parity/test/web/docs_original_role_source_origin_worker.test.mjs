import test from 'node:test';
import assert from 'node:assert/strict';
import {createHash, randomUUID} from 'node:crypto';
import * as fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import {createWebDocsOriginalRoleSourceOriginRun} from '../../src/web/ego_docs_source_origin_worker.mjs';
import {originalRoleValueSha256} from '../../src/source/docs_live_source_root_journal.mjs';

// Real filesystem and actual worker protocol, with a synthetic CDP stand-in.
// This does not mount Dart or prove origin. The genuine Root browser test does.
const names = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved',
  'constraintCorrespondenceProved', 'textScaleEquivalenceProved', 'cropCorrespondenceProved',
  'wholePaintExtentProved', 'pairEligible'];
const gates = Object.fromEntries(names.map(name => [name, false]));
const profile = 'original-button-role-groups-v1';
const namespace = 'docs-original-role-source-origin-control-v2';
const fields = ['fontFamily', 'fontWeight', 'fontSizePx', 'lineHeightPx', 'letterSpacingPx',
  'color', 'backgroundColor', 'borderColor', 'borderWidthPx', 'borderRadiusPx', 'paddingPx',
  'outlineWidthPx', 'outlineOffsetPx', 'boxShadow', 'opacity', 'widthPx', 'heightPx'];
const sha = bytes => createHash('sha256').update(bytes).digest('hex');

async function fixture(t) {
  const root = path.join(os.tmpdir(), `coui-role-parent-${process.pid}-${randomUUID()}`);
  await fs.mkdir(root, {mode: 0o700}); const owner = await fs.lstat(root);
  t.after(async () => {
    const current = await fs.lstat(root);
    assert.equal(current.dev, owner.dev); assert.equal(current.ino, owner.ino);
    assert.ok(current.isDirectory() && !current.isSymbolicLink());
    await fs.rm(root, {recursive: true});
  });
  const source = path.join(root, 'source'); await fs.mkdir(source);
  const run = {runId: 'synthetic-group-transport-only', sourceHead: 'a'.repeat(40),
    sourceTree: 'b'.repeat(40), profile};
  const cases = [], roster = [], entries = [];
  for (let slot = 0; slot < 90; slot++) {
    const tag = slot < 10 ? 'SizeSpec' : slot < 20 ? 'Card' : 'VariantRow';
    const descriptor = {key: `original-entry-${slot}`, component: 'button', variant: `original-${slot}`};
    entries.push(descriptor);
    const original = {schemaVersion: 1, originalRequest: {descriptor,
      identity: {sourceHead: run.sourceHead, sourceTree: run.sourceTree}},
    originalScene: {tag}, roles: []};
    const roles = [];
    for (let index = 0; index < (tag === 'SizeSpec' ? 6 : 1); index++) {
      const sourceRole = tag === 'SizeSpec' ? `size-row:${index}.preview` :
        tag === 'Card' ? 'card-preview' : 'variant-primary.preview';
      const request = {captureId: 'synthetic-group-data-only', descriptor,
        identity: {...original.originalRequest.identity, sharedCaseId: null, sharedCaseSha256: null},
        context: {selectionIndex: index, sourceRole},
        dependencies: Object.fromEntries(fields.map(field => [field, []]))};
      request.dependencies.borderColor = ['borderWidthPx'];
      request.dependencies.outlineOffsetPx = ['outlineWidthPx'];
      const requestValueSha256 = originalRoleValueSha256(request);
      const declaration = {sourceRole, selectionIndex: index, requestSha256: requestValueSha256};
      original.roles.push(declaration);
      roles.push({roleSlot: index, sourceRole, request, requestValueSha256,
        declarationSha256: originalRoleValueSha256(declaration), fieldOrder: fields});
    }
    cases.push(original);
    roster.push({slot, originalKey: descriptor.key, roles, unsupportedReason: null,
      group: {schemaVersion: 2, kind: 'original-docs-button-role-source-origin-group-v2',
        profile, slot, originalKey: descriptor.key, roles: roles.map(role => ({roleSlot: role.roleSlot,
          sourceRole: role.sourceRole, requestSha256: role.requestValueSha256,
          declarationSha256: role.declarationSha256})), ...gates}});
  }
  for (let index = entries.length; index < 20430; index++) entries.push({key: `unselected-${index}`});
  async function write(name, data) {
    const bytes = Buffer.from(JSON.stringify(data)), target = path.join(root, name);
    await fs.writeFile(target, bytes, {flag: 'wx', mode: 0o600});
    return {path: target, sha256: sha(bytes), bytes: bytes.length, mode: '0o600'};
  }
  const manifestRef = await write('manifest.json', {entries});
  const caseBookRef = await write('cases.json', cases);
  Object.assign(run, {manifestSha256: manifestRef.sha256, caseBookSha256: caseBookRef.sha256});
  const options = {rootJournalOptions: {outputDirectory: path.join(root, 'journal'),
    protectedPaths: [source], manifestRef, caseBookRef, run, roster,
    limits: {maxFileBytes: 16 * 1024 * 1024, maxJSONDepth: 64, maxJSONNodes: 500000}},
  proofOutputDirectory: path.join(root, 'origins')};
  return {root, options, run, roster};
}

class NativeGroupStandIn {
  constructor(f) {
    this.f = f; this.row = f.roster[0]; this.factoryCalls = 0; this.eventsCalls = 0;
    this.label = 'synthetic-group-owned-page'; this.spaceId = 1;
    this.url = 'https://example.test/original#role-group';
    this.trace = []; this.state = 'created'; this.failure = null;
    this.sources = this.envelope(this.row.roles.map(role => ({
      roleSlot: role.roleSlot, sourceRole: role.sourceRole, requestSha256: role.requestValueSha256,
      declarationSha256: role.declarationSha256, status: 'not-attempted',
      sourceLiteral: null, history: null, failure: null,
    })));
    this.project = value => value;
  }
  envelope(roles) { return {schemaVersion: 2,
    kind: 'historical-docs-original-role-source-origin-sources-v2', profile,
    runId: this.f.run.runId, slot: 0, originalKey: this.row.originalKey,
    platform: 'web', roles, failure: this.failure, ...gates}; }
  task() { return {ownership: 'agent', spaceId: 1,
    tabs: async () => [{label: this.label, openedBy: 'agent'}]}; }
  async events() {
    this.eventsCalls++;
    return {events: this.eventsCalls === 1 ? [{method: 'Runtime.executionContextCreated',
      params: {context: {id: 101, auxData: {isDefault: true, frameId: 'normal-frame'}}}}] :
      this.destroyed ? [{method: 'Runtime.executionContextDestroyed',
        params: {executionContextId: 101}}] : []};
  }
  read() {
    this.sources = this.envelope(this.row.roles.map(role => {
      const sourceLiteral = JSON.stringify({schemaVersion: 1, observation: {
        schemaVersion: 1, key: this.row.originalKey, platform: 'web',
        identity: role.request.identity, context: role.request.context,
        localEvidence: {captureId: role.request.captureId, frameId: null, sourceProofId: null},
        fields: fields.map(field => ({field, status: 'unproved', reason: 'Synthetic protocol data only'}))},
      readEvent: {key: this.row.originalKey, platform: 'web', captureId: role.request.captureId,
        requestSha256: role.requestValueSha256}});
      return {roleSlot: role.roleSlot, sourceRole: role.sourceRole,
        requestSha256: role.requestValueSha256, declarationSha256: role.declarationSha256,
        status: 'pending', sourceLiteral, failure: null,
        history: {schemaVersion: 1, kind: 'historical-live-source-transaction', runId: this.f.run.runId,
          key: this.row.originalKey, sourceRole: role.sourceRole, platform: 'web', status: 'pending',
          requestValueSha256: role.requestValueSha256, declarationSha256: role.declarationSha256,
          sourceLiteral, sourceRecordValueSha256: originalRoleValueSha256(JSON.parse(sourceLiteral)),
          failure: null, retentionFailure: null, ...gates}};
    }));
    if (this.partialRead) {
      this.sources.failure = this.failure = 'Synthetic third role failed'; this.state = 'failed';
      this.sources.roles[2].status = 'failed'; this.sources.roles[2].failure = this.failure;
      for (let i = 3; i < 6; i++) this.sources.roles[i] = {...this.sources.roles[i],
        status: 'not-attempted', sourceLiteral: null, history: null};
    }
    return JSON.stringify(this.sources);
  }
  command(literal) {
    const selected = JSON.parse(literal), operation = selected.operation;
    assert.equal(selected.namespace, namespace);
    this.trace.push(operation);
    if (operation === 'open') this.state = 'open';
    if (operation === 'start-group') {
      this.factoryCalls++; this.state = 'pending'; this.raw = this.read();
      return {result: {type: 'object', objectId: 'group-raw'}};
    }
    if (operation === 'accept-group') {
      this.state = 'accepted';
      for (const [index, role] of this.sources.roles.entries()) {
        if (this.partialAccept && index === 2) {
          this.failure = this.sources.failure = 'Synthetic late acceptance failure'; this.state = 'failed';
          role.status = 'failed'; role.failure = this.failure; role.history.status = 'failed';
          role.history.failure = this.failure; break;
        }
        role.status = role.history.status = 'accepted';
      }
    }
    if (operation === 'finish-group' || operation === 'close') {
      this.trace.push('normal-unmount'); this.state = this.failure ? 'failed' : 'closed';
    }
    return {result: {type: 'string', value: JSON.stringify({schemaVersion: 2,
      kind: 'historical-docs-original-role-source-origin-command-result-v2',
      profile, namespace, operation, runId: this.f.run.runId, originalKey: this.row.originalKey,
      slot: 0, state: this.state, factoryCalls: this.factoryCalls, primaryError: this.failure,
      cleanupError: null, sourcesLiteral: JSON.stringify(this.sources), ...gates})}};
  }
  projection() {
    return this.project({schemaVersion: 2, kind: 'historical-docs-original-role-source-origin-group-v2',
      profile, runId: this.f.run.runId, slot: 0, originalKey: this.row.originalKey,
      platform: 'web', scope: 'accepted-source-origin-only', roles: this.row.roles.map((role, index) => ({
        roleSlot: index, sourceRole: role.sourceRole, requestSha256: role.requestValueSha256,
        sourceSha256: originalRoleValueSha256(JSON.parse(this.sources.roles[index].sourceLiteral)),
        fields: fields.map(field => ({field, sourceStatus: 'unproved',
          dependencies: fields.filter(name => role.request.dependencies[field].includes(name)),
          rejectionReason: 'SOURCE_FIELD_UNPROVED:synthetic-data-only'})),
      })), ...gates});
  }
  async cdp(method, parameters = {}) {
    if (method === 'Runtime.enable') return {};
    if (method === 'Runtime.releaseObjectGroup') { this.trace.push('release'); return {}; }
    if (method === 'Page.getFrameTree') return {frameTree: {frame: {
      id: 'normal-frame', url: 'https://example.test/original', urlFragment: '#role-group'}}};
    if (method === 'Runtime.evaluate') {
      assert.ok(parameters.expression.includes('__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_BOOTSTRAP_V2__'));
      this.trace.push('bootstrap-before-factory');
      return {result: {type: 'object', objectId: 'group-capsule'}};
    }
    assert.equal(method, 'Runtime.callFunctionOn');
    if (parameters.objectId === 'group-capsule') {
      assert.equal(this.factoryCalls, 0);
      const proof = parameters.functionDeclaration.includes('return proof.value;');
      this.trace.push(proof ? 'retain-proof-before-factory' : 'retain-command-before-factory');
      return {result: {type: 'function', objectId: proof ? 'group-proof' : 'group-command'}};
    }
    if (parameters.objectId === 'group-command') return this.command(parameters.arguments[0].value);
    if (parameters.objectId === 'group-raw') return {result: {type: 'string', value: this.raw}};
    assert.equal(parameters.objectId, 'group-proof'); this.trace.push('query-proof');
    return {result: {type: 'string', value: JSON.stringify(this.projection())}};
  }
}

async function acquire(t, configure = () => {}) {
  const f = await fixture(t), run = await createWebDocsOriginalRoleSourceOriginRun(f.options);
  const page = new NativeGroupStandIn(f); configure(page);
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: f.roster[0].originalKey, slot: 0});
  return {...f, run, page, channel};
}
async function pending(t, configure) {
  const f = await acquire(t, configure); await f.channel.open();
  await f.channel.startGroupAndRetainRaw(); return f;
}
async function accepted(t, configure) {
  const f = await pending(t, configure); await f.channel.acceptGroup();
  await f.channel.persistAccepted(); return f;
}

test('six exact roles share one prefactory capsule and real ordered stores', async t => {
  const f = await accepted(t); const proof = await f.channel.queryOriginAndPersistProof();
  const stored = JSON.parse(await fs.readFile(proof.path));
  assert.equal(stored.projection.roles.length, 6);
  assert.equal(f.run.history().journal.rows.length, 90);
  assert.equal(f.run.history().originStore.rows.length, 90);
  assert.deepEqual(f.page.trace.slice(0, 3), ['bootstrap-before-factory',
    'retain-command-before-factory', 'retain-proof-before-factory']);
  await f.channel.requireCurrent(); await f.channel.finishGroup(); await f.channel.close();
  assert.equal(f.page.factoryCalls, 1); assert.equal(f.channel.complete, true);
  assert.ok(f.page.trace.indexOf('normal-unmount') < f.page.trace.indexOf('release'));
  for (const name of names) assert.equal(stored[name], false);
});

test('partial group bytes are durable before failed pending validation', async t => {
  const f = await acquire(t, page => { page.partialRead = true; });
  await f.channel.open(); await assert.rejects(f.channel.startGroupAndRetainRaw());
  const ref = f.run.history().journal.rows[0].rawRef;
  assert.equal(await fs.readFile(ref.path, 'utf8'), f.page.raw);
  const raw = JSON.parse(f.page.raw);
  assert.equal(raw.roles.length, 6); assert.equal(raw.roles[2].status, 'failed');
  assert.deepEqual(raw.roles.slice(3).map(role => role.status), Array(3).fill('not-attempted'));
  await assert.rejects(f.channel.close());
  assert.equal(f.page.trace.at(-1), 'release');
});

test('later acceptance failure retains accepted prefix without group success', async t => {
  const f = await pending(t, page => { page.partialAccept = true; });
  await assert.rejects(f.channel.acceptGroup());
  assert.equal(f.run.history().journal.acceptedHistories.length, 2);
  assert.equal(f.run.history().journal.rows[0].acceptedRef, null);
  await assert.rejects(f.channel.close());
  assert.equal(f.channel.complete, false);
});

test('equal-key sibling projection cannot replace its declared role', async t => {
  const f = await accepted(t, page => { page.project = value => {
    value.roles[1].sourceRole = value.roles[0].sourceRole; return value;
  }; });
  await assert.rejects(f.channel.queryOriginAndPersistProof());
  assert.ok(f.channel.history().rawProjectionRef);
  assert.equal(f.channel.history().durableProjectionRef, null);
  await assert.rejects(f.channel.close());
});

test('unproved role fields cannot gain origin credit from a null reason', async t => {
  const f = await accepted(t, page => { page.project = value => {
    value.roles[0].fields[0].rejectionReason = null; return value;
  }; });
  await assert.rejects(f.channel.queryOriginAndPersistProof());
  await assert.rejects(f.channel.close());
});

test('destroyed original context remains terminal after data restoration', async t => {
  const f = await accepted(t); f.page.destroyed = true;
  await assert.rejects(f.channel.queryOriginAndPersistProof()); f.page.destroyed = false;
  await assert.rejects(f.channel.requireCurrent());
  await assert.rejects(f.channel.close());
  assert.equal(f.channel.complete, false); assert.equal(f.page.trace.at(-1), 'release');
});
