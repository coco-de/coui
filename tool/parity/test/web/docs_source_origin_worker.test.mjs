import test from 'node:test';
import assert from 'node:assert/strict';
import {createHash, randomUUID} from 'node:crypto';
import * as fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import {createWebDocsSourceOriginRun} from '../../src/web/ego_docs_source_origin_worker.mjs';
import {createWebDocsLiveSourceControlChannel} from '../../src/web/ego_docs_live_source_control_worker.mjs';
import {createDocsLiveSourceRootJournal} from '../../src/source/docs_live_source_root_journal.mjs';

// Real temporary FS plus an explicitly synthetic native transport stand-in.
// This does NOT execute CDP function bodies, mount Dart/DOM, authenticate an
// origin or qualify a real Root positive. Those require the genuine browser
// profile. Every synthetic history/projection retains all false proof gates.
const gates = Object.fromEntries(['sourceAuthenticated', 'sharedCaseAuthenticated',
  'sharedFrameProved', 'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'].map(key => [key, false]));
const bodyGates = {sourceAuthenticated: false, sharedCaseAuthenticated: false,
  pairEligible: false, numericComparisonEligible: false, sharedFrameProved: false,
  cropCorrespondenceProved: false, wholePaintExtentProved: false};
const fields = ['backgroundColor', 'borderColor', 'borderRadiusPx', 'borderWidthPx',
  'boxShadow', 'color', 'fontFamily', 'fontSizePx', 'fontWeight', 'heightPx',
  'letterSpacingPx', 'lineHeightPx', 'opacity', 'outlineOffsetPx', 'outlineWidthPx',
  'paddingPx', 'widthPx'];
const sha = bytes => createHash('sha256').update(bytes).digest('hex');

async function fixture(t) {
  const root = path.join(os.tmpdir(), `coui-origin-unit-${process.pid}-${randomUUID()}`);
  console.log(JSON.stringify({kind: 'Origin-worker-unit-resource-claim', path: root,
    ownerPID: process.pid, soleReclaimOwner: 'Root'}));
  await fs.mkdir(root, {mode: 0o700}); const owner = await fs.lstat(root);
  t.after(async () => {
    const now = await fs.lstat(root);
    assert.ok(now.isDirectory() && !now.isSymbolicLink());
    assert.equal(now.dev, owner.dev); assert.equal(now.ino, owner.ino);
    await fs.rm(root, {recursive: true});
    await assert.rejects(fs.lstat(root), {code: 'ENOENT'});
    console.log(JSON.stringify({kind: 'Origin-worker-unit-resource-closed', path: root,
      ownerPID: process.pid, directoryAbsent: true}));
  });
  const source = path.join(root, 'source'); await fs.mkdir(source);
  const run = {runId: 'synthetic-transport-not-a-capability', sourceHead: 'a'.repeat(40),
    sourceTree: 'b'.repeat(40), profile: 'synthetic-data-no-browser-origin'};
  const entries = ['first', 'unsupported', 'last'].map(key => ({key, synthetic: true}));
  const roster = entries.map((descriptor, slot) => {
    const dependencies = Object.fromEntries(fields.map(name => [name, []]));
    dependencies.borderColor = ['borderWidthPx'];
    dependencies.outlineOffsetPx = ['outlineWidthPx'];
    return {originalKey: descriptor.key, slot, request: {captureId: 'synthetic-transport-unit',
      descriptor, identity: {sourceHead: run.sourceHead, sourceTree: run.sourceTree},
      context: {constraintParameters: {profile: run.profile}}, dependencies},
    requestValueSha256: String(slot).repeat(64), fieldOrder: fields,
    unsupportedReason: slot === 1 ? 'Synthetic explicit unsupported row.' : null};
  });
  async function write(name, value) {
    const target = path.join(root, name), bytes = Buffer.from(JSON.stringify(value));
    await fs.writeFile(target, bytes, {flag: 'wx', mode: 0o600});
    return {path: target, sha256: sha(bytes), bytes: bytes.length, mode: '0o600'};
  }
  const manifestRef = await write('manifest.json', {entries});
  const bodyBookRef = await write('body.json', {schemaVersion: 1,
    kind: 'original-variant-row-body-book', originalRequestBook: {
      manifestSha256: manifestRef.sha256, requests: roster.map(row => row.request)},
    cases: roster.map(row => ({key: row.originalKey, originalDescriptor: row.request.descriptor,
      originalRequestValueSha256: row.requestValueSha256, supportsBody: row.unsupportedReason === null,
      unsupportedReason: row.unsupportedReason, ...bodyGates})), ...bodyGates});
  run.manifestSha256 = manifestRef.sha256; run.bodyBookSha256 = bodyBookRef.sha256;
  const options = {rootJournalOptions: {outputDirectory: path.join(root, 'journal'),
    protectedPaths: [source], manifestRef, bodyBookRef, run, roster,
    limits: {maxFileBytes: 8 * 1024 * 1024, maxJSONDepth: 64, maxJSONNodes: 100000}},
  proofOutputDirectory: path.join(root, 'origin')};
  return {root, source, options, run, roster};
}

class NativeTransportStandIn {
  constructor(f, slot = 0, origin = true) {
    this.f = f; this.row = f.roster[slot]; this.origin = origin;
    this.label = 'synthetic-agent-page'; this.spaceId = 1;
    this.url = 'https://example.test/original#synthetic-unit';
    this.factoryCalls = 0; this.proofCalls = 0; this.eventsCalls = 0;
    this.trace = []; this.state = 'created'; this.historyValue = null;
    this.project = value => value;
  }
  task() { return {spaceId: 1, ownership: 'agent',
    tabs: async () => [{label: this.label, openedBy: 'agent'}]}; }
  async events() {
    this.eventsCalls++;
    return {events: this.eventsCalls === 1 ? [{method: 'Runtime.executionContextCreated',
      params: {context: {id: 101, auxData: {isDefault: true, frameId: 'original-frame'}}}}] :
      [{method: 'Runtime.consoleAPICalled', params: {type: 'debug',
        args: [{type: 'string', value: `retained-event-${this.eventsCalls}`} ]}}]};
  }
  snapshot() {
    const row = this.row, request = row.request;
    const sourceLiteral = JSON.stringify({schemaVersion: 1, observation: {schemaVersion: 1,
      key: row.originalKey, platform: 'web', identity: request.identity, context: request.context,
      localEvidence: {captureId: request.captureId, frameId: null, sourceProofId: null},
      fields: fields.map(field => ({field, status: 'observed',
        value: {kind: 'synthetic-unit-number', value: 1}, proofId: 'unit-data-not-origin',
        dependencies: request.dependencies[field]}))}, readEvent: {key: row.originalKey,
      platform: 'web', captureId: request.captureId, requestSha256: row.requestValueSha256}});
    this.historyValue = {schemaVersion: 1, kind: 'historical-live-source-transaction',
      runId: this.f.run.runId, key: row.originalKey, platform: 'web', status: 'pending',
      requestValueSha256: row.requestValueSha256, declarationSha256: 'c'.repeat(64),
      sourceLiteral, sourceRecordValueSha256: 'd'.repeat(64), failure: null,
      retentionFailure: null, ...gates};
    const auditLiteral = JSON.stringify({key: row.originalKey, platform: 'web',
      requestValueSha256: row.requestValueSha256,
      sourceRecordValueSha256: this.historyValue.sourceRecordValueSha256,
      sourceIdentity: request.identity, sourceReadStatus: 'sampled', contextAvailability: 'available',
      fields: fields.map(field => ({field})), sourceAuthenticated: false, pairEligible: false});
    return JSON.stringify({schemaVersion: 1, kind: 'historical-docs-live-source-snapshot',
      runId: this.f.run.runId, originalKey: row.originalKey, slot: row.slot, state: 'pending',
      sourceLiteral, auditLiteral, primaryError: null, contextError: null, abortError: null,
      history: this.historyValue, ...gates});
  }
  command(literal) {
    const command = JSON.parse(literal), operation = command.operation;
    this.trace.push({phase: operation, factoryCalls: this.factoryCalls});
    if (operation === 'open') this.state = 'open';
    if (operation === 'start-case') { this.factoryCalls++; this.state = 'pending';
      this.raw = this.snapshot(); return {result: {type: 'object', objectId: 'actual-slot'}}; }
    if (operation === 'accept') { this.state = 'accepted'; this.historyValue.status = 'accepted'; }
    if (operation === 'close') this.state = 'closed';
    if (operation === 'abort') this.state = 'failed';
    return {result: {type: 'string', value: JSON.stringify({schemaVersion: 1,
      kind: 'historical-docs-live-source-command-result', namespace: 'docs-live-source-control-v1',
      operation, runId: this.f.run.runId, originalKey: this.row.originalKey, slot: this.row.slot,
      state: this.state, factoryCalls: this.factoryCalls, primaryError: null, contextError: null,
      abortError: null, cleanupError: null, history: this.historyValue, ...gates})}};
  }
  projection() {
    return this.project({schemaVersion: 1, kind: 'historical-docs-source-origin-projection',
      namespace: 'docs-source-origin-proof-v1', runId: this.f.run.runId,
      originalKey: this.row.originalKey, slot: this.row.slot, platform: 'web',
      scope: 'accepted-source-origin-only', requestSha256: this.row.requestValueSha256,
      sourceSha256: this.historyValue.sourceRecordValueSha256,
      fields: fields.map(field => ({field, sourceStatus: 'observed',
        dependencies: this.row.request.dependencies[field], rejectionReason: null})), ...gates});
  }
  async cdp(method, params = {}) {
    if (method === 'Runtime.enable' || method === 'Runtime.releaseObjectGroup') return {};
    if (method === 'Page.getFrameTree') return {frameTree: {frame: {id: 'original-frame',
      url: 'https://example.test/original', urlFragment: '#synthetic-unit'}}};
    if (method === 'Runtime.evaluate') {
      const expected = this.origin ? '__COUI_DOCS_SOURCE_ORIGIN_PROOF_BOOTSTRAP_V1__' :
        '__COUI_DOCS_LIVE_SOURCE_BOOTSTRAP_V1__';
      assert.ok(params.expression.includes(expected));
      this.trace.push({phase: 'bootstrap', factoryCalls: this.factoryCalls});
      return {result: {type: 'object', objectId: 'one-original-capsule'}};
    }
    assert.equal(method, 'Runtime.callFunctionOn');
    if (params.objectId === 'one-original-capsule') {
      if (params.arguments?.length) return this.command(params.arguments[0].value);
      assert.equal(this.factoryCalls, 0, 'Both actual function handles precede the factory');
      const proof = params.functionDeclaration.includes('return proof.value;');
      this.trace.push({phase: proof ? 'retain-proof' : 'retain-command',
        capsule: params.objectId, factoryCalls: this.factoryCalls});
      if (this.rejectCapsule) return {exceptionDetails: {text: 'Synthetic foreign capsule rejection'}};
      return {result: {type: 'function', objectId: proof ? 'original-proof' : 'original-command'}};
    }
    if (params.objectId === 'original-command') return this.command(params.arguments[0].value);
    if (params.objectId === 'actual-slot') return {result: {type: 'string', value: this.raw}};
    assert.equal(params.objectId, 'original-proof');
    assert.deepEqual(params.arguments, []); this.proofCalls++;
    assert.equal(this.state, 'accepted');
    this.trace.push({phase: 'query-origin', factoryCalls: this.factoryCalls});
    return {result: {type: 'string', value: JSON.stringify(this.projection())}};
  }
}

async function acquired(t) {
  const f = await fixture(t), run = await createWebDocsSourceOriginRun(f.options);
  const page = new NativeTransportStandIn(f);
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: 'first', slot: 0});
  return {...f, run, page, channel};
}
async function accepted(t) {
  const f = await acquired(t); await f.channel.open(); await f.channel.startCaseAndRetainRaw();
  await f.channel.accept(); await f.channel.persistAccepted(); return f;
}
async function failedClose(f) {
  await assert.rejects(() => f.channel.close(), /Origin outer close incomplete/);
  assert.equal(f.channel.history().control.localAcceptedDataValidated, true);
  assert.equal(f.channel.history().control.completeDurabilityAndClose, true);
  assert.equal(f.channel.history().completeLocalOriginSequence, false);
}

test('synthetic transport with real FS retains same-capsule order, all17 and whole original rows', async t => {
  const f = await accepted(t); const proofRef = await f.channel.queryOriginAndPersistProof();
  const stored = JSON.parse(await fs.readFile(proofRef.path));
  assert.equal(stored.projection.fields.length, 17);
  assert.deepEqual(stored.projection.fields.map(field => field.field), fields);
  assert.deepEqual(f.page.trace.filter(value => value.phase.startsWith('retain-'))
    .map(value => [value.phase, value.capsule, value.factoryCalls]),
  [['retain-command', 'one-original-capsule', 0], ['retain-proof', 'one-original-capsule', 0]]);
  await f.channel.close(); assert.equal(f.channel.complete, true);
  const history = f.run.history(); assert.equal(history.originStore.rows.length, 3);
  assert.equal(history.originStore.rows[1].unsupportedReason, f.roster[1].unsupportedReason);
  assert.equal(history.originStore.rows[2].rawProofRef, null);
  assert.equal(history.wholeCohortComplete, false);
  for (const name of Object.keys(gates)) assert.equal(stored[name], false);
  const transport = JSON.parse(await fs.readFile(f.channel.history().transportRef.path));
  assert.ok(transport.actualTransportHistory.some(value => value.nativeResult?.events?.[0]
    ?.method === 'Runtime.consoleAPICalled'));
});

test('origin query before accepted storage cannot call the captured function', async t => {
  const f = await acquired(t); await f.channel.open(); await f.channel.startCaseAndRetainRaw();
  await f.channel.accept();
  await assert.rejects(() => f.channel.queryOriginAndPersistProof(), /durable acceptance/);
  assert.equal(f.page.proofCalls, 0);
  await assert.rejects(() => f.channel.close());
  assert.equal(f.channel.history().control.localAcceptedDataValidated, true);
});

test('real accepted-store write obstruction forbids proof query and preserves accepted past', async t => {
  const f = await acquired(t);
  await f.channel.open(); await f.channel.startCaseAndRetainRaw(); await f.channel.accept();
  const acceptedBefore = f.run.history().journal.acceptedHistories;
  const rawRef = f.channel.history().control.rawRef;
  const rawBytes = await fs.readFile(rawRef.path);
  const collision = path.join(f.options.rootJournalOptions.outputDirectory,
    'accepted', path.basename(rawRef.path));
  await fs.writeFile(collision, 'keep preexisting accepted destination', {flag: 'wx'});
  await assert.rejects(() => f.channel.persistAccepted());
  assert.equal(f.channel.history().control.durableAcceptanceRef, null);
  await assert.rejects(() => f.channel.queryOriginAndPersistProof());
  assert.equal(f.page.proofCalls, 0);
  assert.equal(f.channel.history().queryAttempted, false);
  assert.equal(f.channel.history().rawProjectionRef, null);
  assert.deepEqual(f.run.history().journal.acceptedHistories, acceptedBefore);
  assert.deepEqual(await fs.readFile(rawRef.path), rawBytes);
  assert.equal(await fs.readFile(collision, 'utf8'), 'keep preexisting accepted destination');
  await assert.rejects(() => f.channel.close());
  assert.equal(f.page.state, 'closed', 'The known control close is still attempted');
  assert.equal(f.channel.history().control.localAcceptedDataValidated, true);
  assert.deepEqual(f.run.history().journal.acceptedHistories, acceptedBefore);
});

test('candidate proof/store flag arguments are rejected rather than offered to Dart', async t => {
  const f = await accepted(t);
  await assert.rejects(() => f.channel.queryOriginAndPersistProof({validate: true}), /zero-argument/);
  assert.equal(f.page.proofCalls, 0); await failedClose(f);
});

for (const [name, mutate] of [
  ['foreign run', value => { value.runId = 'foreign'; }],
  ['foreign original slot', value => { value.slot = 2; }],
  ['changed source digest', value => { value.sourceSha256 = 'e'.repeat(64); }],
  ['proof-gate promotion', value => { value.sourceAuthenticated = true; }],
  ['missing dependency', value => { value.fields[1].dependencies = []; }],
]) test(`durable raw precedes rejection of ${name}`, async t => {
  const f = await accepted(t); f.page.project = value => { mutate(value); return value; };
  await assert.rejects(() => f.channel.queryOriginAndPersistProof());
  const h = f.channel.history(); assert.ok(h.rawProjectionRef); assert.equal(h.durableProjectionRef, null);
  assert.equal(await fs.readFile(h.rawProjectionRef.path, 'utf8'), h.retainedOriginLiteral);
  assert.ok(h.control.durableAcceptanceRef); await failedClose(f);
});

test('unproved dependency cannot acquire a null origin rejection reason', async t => {
  const f = await acquired(t); await f.channel.open();
  // Synthetic input mutation precedes normal raw acquisition/acceptance.
  const originalSnapshot = f.page.snapshot.bind(f.page);
  f.page.snapshot = () => {
    const value = JSON.parse(originalSnapshot()); const source = JSON.parse(value.sourceLiteral);
    source.observation.fields[3] = {field: 'borderWidthPx', status: 'unproved', reason: 'Unit dependency absent'};
    value.sourceLiteral = JSON.stringify(source); value.history.sourceLiteral = value.sourceLiteral;
    f.page.historyValue.sourceLiteral = value.sourceLiteral; return JSON.stringify(value);
  };
  await f.channel.startCaseAndRetainRaw(); await f.channel.accept(); await f.channel.persistAccepted();
  f.page.project = value => { value.fields[3].sourceStatus = 'unproved';
    value.fields[3].rejectionReason = 'SOURCE_FIELD_UNPROVED'; return value; };
  await assert.rejects(() => f.channel.queryOriginAndPersistProof(), /source dependency/);
  await failedClose(f);
});

test('origin replay preserves already published projection and accepted history', async t => {
  const f = await accepted(t), ref = await f.channel.queryOriginAndPersistProof();
  const bytes = await fs.readFile(ref.path);
  await assert.rejects(() => f.channel.queryOriginAndPersistProof(), /One zero-argument/);
  assert.equal(f.page.proofCalls, 1); assert.deepEqual(await fs.readFile(ref.path), bytes);
  assert.deepEqual(f.channel.history().durableProjectionRef, ref); await failedClose(f);
});

for (const name of ['raw-000000.json', 'proof-000000.json']) {
  test(`real ${name} collision preserves prior source/acceptance and existing bytes`, async t => {
    const f = await accepted(t), collision = path.join(f.options.proofOutputDirectory, name);
    await fs.writeFile(collision, 'keep owned existing bytes', {flag: 'wx'});
    await assert.rejects(() => f.channel.queryOriginAndPersistProof());
    assert.equal(await fs.readFile(collision, 'utf8'), 'keep owned existing bytes');
    assert.equal(f.page.proofCalls, 1); assert.ok(f.channel.history().retainedOriginLiteral);
    await assert.rejects(() => f.channel.queryOriginAndPersistProof());
    assert.equal(f.page.proofCalls, 1); await failedClose(f);
  });
}

test('real accepted-store mutation fails before the proof function runs', async t => {
  const f = await accepted(t); const history = f.channel.history();
  await fs.writeFile(history.control.durableAcceptanceRef.path, '{}');
  await assert.rejects(() => f.channel.queryOriginAndPersistProof(), /metadata changed|bytes\/identity/);
  assert.equal(f.page.proofCalls, 0); assert.equal(f.channel.history().rawProjectionRef, null);
  await failedClose(f);
});

test('real previous-ledger mutation retains published raw proof without replacing the prior ledger', async t => {
  const f = await accepted(t), prior = f.run.history().originStore.lastLedgerRef;
  await fs.writeFile(prior.path, 'keep this tampered prior ledger');
  await assert.rejects(() => f.channel.queryOriginAndPersistProof());
  assert.ok(f.channel.history().rawProjectionRef);
  assert.equal(await fs.readFile(prior.path, 'utf8'), 'keep this tampered prior ledger');
  await assert.rejects(() => f.channel.close());
  assert.ok(f.channel.history().control.durableAcceptanceRef);
});

test('real origin-directory replacement rejects owned publication while retaining acquired literal', async t => {
  const f = await accepted(t); await fs.rename(f.options.proofOutputDirectory,
    path.join(f.root, 'retained-original-origin')); await fs.mkdir(f.options.proofOutputDirectory);
  await assert.rejects(() => f.channel.queryOriginAndPersistProof(), /Owned origin directory changed/);
  assert.ok(f.channel.history().retainedOriginLiteral); assert.equal(f.channel.history().rawProjectionRef, null);
  await assert.rejects(() => f.channel.close());
  assert.ok(f.channel.history().control.durableAcceptanceRef);
});

test('physical alias into protected source and candidate verifier setup reject before factories', async t => {
  const f = await fixture(t); const alias = path.join(f.root, 'source-alias');
  await fs.symlink(f.source, alias);
  await assert.rejects(() => createWebDocsSourceOriginRun({...f.options,
    proofOutputDirectory: path.join(alias, 'origin')}), /overlaps/);
  const other = await fixture(t);
  await assert.rejects(() => createWebDocsSourceOriginRun({...other.options,
    verifier: () => true}), /Closed Root origin run setup/);
});

test('a foreign capsule fails acquisition before any factory and retains native buffers', async t => {
  const f = await fixture(t), run = await createWebDocsSourceOriginRun(f.options);
  const page = new NativeTransportStandIn(f); page.rejectCapsule = true;
  await assert.rejects(() => run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: 'first', slot: 0}), error => {
    assert.ok(error.actualAcquisitionHistory.some(value => value.nativeResult?.events)); return true;
  });
  assert.equal(page.factoryCalls, 0); assert.equal(page.proofCalls, 0);
});

test('old v1 export keeps its bootstrap, one-method facade and unchanged history grammar', async t => {
  const f = await fixture(t); const journal = await createDocsLiveSourceRootJournal(f.options.rootJournalOptions);
  const page = new NativeTransportStandIn(f, 0, false);
  const channel = await createWebDocsLiveSourceControlChannel({task: page.task(), page,
    expectedURL: page.url, runId: f.run.runId, originalKey: 'first', slot: 0, rootJournal: journal});
  assert.equal(typeof channel.queryOriginProof, 'undefined');
  await channel.open(); await channel.startCaseAndRetainRaw(); await channel.accept();
  await channel.persistAccepted(); await channel.close();
  assert.equal(page.proofCalls, 0); assert.equal(channel.history().completeDurabilityAndClose, true);
  assert.equal(Object.hasOwn(channel.history(), 'sourceOriginProof'), false);
  assert.deepEqual(page.trace.filter(value => value.phase.startsWith('retain-'))
    .map(value => value.phase), ['retain-command']);
});
