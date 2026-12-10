import test from 'node:test';
import assert from 'node:assert/strict';
import {createHash, randomUUID} from 'node:crypto';
import * as fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import {createWebDocsAuthoredCaseRun} from '../../src/web/ego_docs_authored_case_worker.mjs';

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
  const entries = Array.from({length: 280}, (_, slot) => ({key: `original-${slot}`, synthetic: true}));
  const roster = entries.map((descriptor, slot) => {
    const dependencies = Object.fromEntries(fields.map(name => [name, []]));
    dependencies.borderColor = ['borderWidthPx'];
    dependencies.outlineOffsetPx = ['outlineWidthPx'];
    return {originalKey: descriptor.key, slot, request: {captureId: 'synthetic-transport-unit',
      descriptor, identity: {sourceHead: run.sourceHead, sourceTree: run.sourceTree},
      context: {constraintParameters: {profile: run.profile}}, dependencies},
    requestValueSha256: sha(Buffer.from(String(slot))), fieldOrder: fields,
    unsupportedReason: slot < 20 || slot >= 90 ? 'Synthetic explicit unsupported row.' : null};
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
  originProofOutputDirectory: path.join(root, 'origin'), caseOutputDirectory: path.join(root, 'cases')};
  const caseBook = {schemaVersion: 1, kind: 'docs-original-variant-row-authored-button-case-v1',
    originalBodyBookValueSha256: 'e'.repeat(64), originalRows: roster.map(row => ({
      quantityId: 'docs-original-variant-row-authored-button-case-v1', originalKey: row.originalKey,
      slot: row.slot, originalRequestValueSha256: row.requestValueSha256,
      originalBodyCaseValueSha256: 'f'.repeat(64),
      originalSelection: row.unsupportedReason === null ? {kind: 'props', component: 'button'} : null,
      semanticDeclaration: row.unsupportedReason === null ? {component: 'button', childText: `label-${row.slot}`} : null,
      unsupportedReason: row.unsupportedReason, authoredCaseSha256: 'a'.repeat(64),
      supported: row.unsupportedReason === null, ...gates})), ...gates};
  options.authoredCaseBookRef = await write('case-book.json', caseBook);
  return {root, source, options, run, roster, caseBook};
}

class NativeTransportStandIn {
  constructor(f, slot = 20, origin = true) {
    this.f = f; this.row = f.roster[slot]; this.origin = origin;
    this.label = 'synthetic-agent-page'; this.spaceId = 1;
    this.url = 'https://example.test/original#synthetic-unit';
    this.factoryCalls = 0; this.proofCalls = 0; this.eventsCalls = 0;
    this.caseCalls = 0; this.guardCalls = 0; this.caseProject = value => value;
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
      const expected = '__COUI_DOCS_AUTHORED_CASE_BOOTSTRAP_V1__';
      assert.ok(params.expression.includes(expected));
      this.trace.push({phase: 'bootstrap', factoryCalls: this.factoryCalls});
      return {result: {type: 'object', objectId: 'one-original-capsule'}};
    }
    assert.equal(method, 'Runtime.callFunctionOn');
    if (params.objectId === 'one-original-capsule') {
      if (params.arguments?.length) return this.command(params.arguments[0].value);
      assert.equal(this.factoryCalls, 0, 'Both actual function handles precede the factory');
      const declaration = params.functionDeclaration;
      const role = /getOwnPropertyDescriptor\(this, ['"]requireAuthoredCaseCurrent['"]\)\.value/.test(declaration) ? 'guard' :
        /getOwnPropertyDescriptor\(this, ['"]queryAuthoredCase['"]\)\.value/.test(declaration) ? 'case' :
        /getOwnPropertyDescriptor\(this, ['"]queryOriginProof['"]\)\.value/.test(declaration) ? 'proof' : 'command';
      this.trace.push({phase: `retain-${role}`, capsule: params.objectId, factoryCalls: this.factoryCalls});
      if (this.rejectCapsule) return {exceptionDetails: {text: 'Synthetic foreign capsule rejection'}};
      return {result: {type: 'function', objectId: `original-${role}`}};
    }
    if (params.objectId === 'original-command') return this.command(params.arguments[0].value);
    if (params.objectId === 'actual-slot') return {result: {type: 'string', value: this.raw}};
    assert.deepEqual(params.arguments, []);
    assert.equal(this.state, 'accepted');
    if (params.objectId === 'original-proof') {
      this.proofCalls++; return {result: {type: 'string', value: JSON.stringify(this.projection())}};
    }
    const row = this.f.caseBook.originalRows[this.row.slot];
    if (params.objectId === 'original-case') {
      this.caseCalls++;
      const value = this.caseProject({schemaVersion: 1, kind: 'historical-docs-authored-case-projection',
        namespace: 'docs-authored-variant-row-case-v1', scope: 'accepted-normal-return-authored-case-only',
        runId: this.f.run.runId, originalKey: row.originalKey, slot: row.slot, platform: 'web',
        authoredCaseSha256: row.authoredCaseSha256, requestSha256: row.originalRequestValueSha256,
        sourceSha256: this.historyValue.sourceRecordValueSha256, normalEntry: 'renderWebScene',
        normalSceneFactoryCalls: 1, internalPropsFactoryCalls: 'unobserved',
        semanticDeclaration: row.semanticDeclaration, ...gates});
      this.caseLiteral = JSON.stringify(value);
      return {result: {type: 'string', value: this.caseLiteral}};
    }
    assert.equal(params.objectId, 'original-guard'); this.guardCalls++;
    if (this.guardRejected) return {exceptionDetails: {text: 'Synthetic held stage retired'}};
    return {result: {type: 'string', value: JSON.stringify({schemaVersion: 1,
      kind: 'historical-docs-authored-case-currentness', namespace: 'docs-authored-variant-row-case-v1',
      runId: this.f.run.runId, originalKey: row.originalKey, slot: row.slot, platform: 'web',
      authoredCaseSha256: row.authoredCaseSha256, projectionValueSha256: 'c'.repeat(64),
      projectionLiteralSha256: sha(Buffer.from(this.caseLiteral)), ...gates})}};
  }
}


async function acquired(t) {
  const f = await fixture(t), run = await createWebDocsAuthoredCaseRun(f.options);
  const page = new NativeTransportStandIn(f);
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: f.roster[20].originalKey, slot: 20});
  return {...f, run, page, channel};
}
async function originAccepted(t) {
  const f = await acquired(t); await f.channel.open(); await f.channel.startCaseAndRetainRaw();
  await f.channel.accept(); await f.channel.persistAccepted(); await f.channel.queryOriginAndPersistProof();
  return f;
}

test('synthetic transport/real FS preserves whole280 and private held local admission order', async t => {
  const f = await originAccepted(t);
  await f.channel.queryAuthoredCaseAndPersist(); await f.channel.admitCurrentAuthoredCase();
  const used = await f.channel.consumeCurrentAuthoredCase();
  assert.equal(JSON.parse(await fs.readFile(used.path)).centralCurrentAdmissionProved, false);
  await f.channel.close(); assert.equal(f.channel.complete, true);
  assert.equal(f.run.history().caseStore.rows.length, 280);
  assert.equal(f.run.history().caseStore.rows.filter(row => row.unsupportedReason !== null).length, 210);
  assert.equal(f.page.caseCalls, 1); assert.equal(f.page.guardCalls, 3);
  assert.deepEqual(f.page.trace.filter(row => row.phase.startsWith('retain-'))
    .map(row => [row.phase, row.factoryCalls]),
    [['retain-command', 0], ['retain-proof', 0], ['retain-case', 0], ['retain-guard', 0]]);
  assert.equal(f.channel.history().retired, true);
  assert.equal(f.channel.history().liveAdmissionSerialized, false);
  assert.equal(f.run.history().wholeCohortComplete, false);
});

for (const [position, shape, method] of [
  ['initial', 'object', 'Runtime.exceptionThrown'],
  ['initial', 'array', 'Runtime.consoleAPICalled'],
  ['later', 'array', 'Runtime.exceptionThrown'],
  ['later', 'object', 'Runtime.consoleAPICalled'],
]) test(`${position} ${shape} worker buffer ${method} prevents clean case completion`, async t => {
  const f = await fixture(t), run = await createWebDocsAuthoredCaseRun(f.options);
  const page = new NativeTransportStandIn(f), readEvents = page.events.bind(page);
  const marker = `retained-${position}-${shape}-${method}`;
  let ready = position === 'initial', injected = false;
  page.events = async () => {
    const result = await readEvents(), events = result.events;
    if (ready && !injected) {
      injected = true;
      events.push({method, params: method === 'Runtime.exceptionThrown'
        ? {exceptionDetails: {text: marker}}
        : {type: 'error', args: [{type: 'string', value: marker}]}});
    }
    return shape === 'array' ? events : result;
  };
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: f.roster[20].originalKey, slot: 20});
  await channel.open(); await channel.startCaseAndRetainRaw();
  await channel.accept(); await channel.persistAccepted(); await channel.queryOriginAndPersistProof();
  const proof = await channel.queryAuthoredCaseAndPersist();
  const originRef = run.history().origin.originStore.rows[20].proofRef;
  const origin = JSON.parse(await fs.readFile(originRef.path, 'utf8'));
  const refs = [proof, channel.history().rawProjectionRef, originRef,
    origin.acceptedStorageRef, origin.sourceRawRef];
  const before = await Promise.all(refs.map(ref => fs.readFile(ref.path)));
  ready = true;
  await channel.admitCurrentAuthoredCase(); await channel.consumeCurrentAuthoredCase();
  await assert.rejects(() => channel.close(), /Case outer close failed/);
  const history = channel.history(), row = run.history().origin.originStore.rows[20];
  assert.equal(injected, true); assert.equal(page.state, 'closed');
  assert.equal(history.retired, true); assert.equal(history.completeLocalCaseSequence, false);
  assert.equal(history.normalCloseRef, null);
  assert.match(history.failure, /uncaught\/error event in retained worker buffer/);
  assert.equal(run.history().completedCases, 0);
  assert.deepEqual(await Promise.all(refs.map(ref => fs.readFile(ref.path))), before);
  assert.ok(row.normalCloseRef);
  const transport = JSON.parse(await fs.readFile(row.transportRef.path, 'utf8'));
  assert.equal(transport.completeDurabilityAndClose, true);
  assert.ok(JSON.stringify(transport.actualTransportHistory).includes(marker));
  assert.ok(Object.keys(gates).every(key => history[key] === false));
});

test('before durable origin, case query cannot call its captured function', async t => {
  const f = await acquired(t); await f.channel.open(); await f.channel.startCaseAndRetainRaw();
  await f.channel.accept(); await f.channel.persistAccepted();
  await assert.rejects(() => f.channel.queryAuthoredCaseAndPersist());
  assert.equal(f.page.caseCalls, 0); assert.equal(f.page.guardCalls, 0);
  await assert.rejects(() => f.channel.close());
  assert.equal(f.page.state, 'closed');
});

for (const name of ['raw-case-000020.json', 'case-proof-000020.json']) {
  test(`real ${name} EEXIST forbids admission/use and retains accepted source`, async t => {
    const f = await originAccepted(t), target = path.join(f.options.caseOutputDirectory, name);
    await fs.writeFile(target, 'preserve existing case destination', {flag: 'wx'});
    await assert.rejects(() => f.channel.queryAuthoredCaseAndPersist());
    await assert.rejects(() => f.channel.admitCurrentAuthoredCase());
    await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
    assert.equal(f.page.caseCalls, 1); assert.equal(f.page.guardCalls, 0);
    assert.equal(await fs.readFile(target, 'utf8'), 'preserve existing case destination');
    assert.ok(f.channel.history().retainedCaseLiteral);
    assert.equal(f.channel.history().localCaseUseRef, null);
    await assert.rejects(() => f.channel.close()); assert.equal(f.page.state, 'closed');
  });
}

for (const [name, mutation] of [
  ['foreign slot', value => { value.slot++; }],
  ['changed label', value => { value.semanticDeclaration = {component: 'button', childText: 'forced'}; }],
  ['source tamper', value => { value.sourceSha256 = 'e'.repeat(64); }],
  ['frame promotion', value => { value.sharedFrameProved = true; }],
]) test(`raw case retained before ${name} rejection`, async t => {
  const f = await originAccepted(t); f.page.caseProject = value => { mutation(value); return value; };
  await assert.rejects(() => f.channel.queryAuthoredCaseAndPersist());
  const h = f.channel.history(); assert.ok(h.rawProjectionRef);
  assert.equal(await fs.readFile(h.rawProjectionRef.path, 'utf8'), h.retainedCaseLiteral);
  assert.equal(h.durableCaseProofRef, null); assert.equal(f.page.guardCalls, 0);
  await assert.rejects(() => f.channel.close());
});

test('real case proof replacement fails before currentness/admission', async t => {
  const f = await originAccepted(t), proof = await f.channel.queryAuthoredCaseAndPersist();
  await fs.writeFile(proof.path, 'replaced historical data');
  await assert.rejects(() => f.channel.admitCurrentAuthoredCase());
  assert.equal(f.page.guardCalls, 0); assert.equal(f.channel.history().localCaseUseRef, null);
  await assert.rejects(() => f.channel.close());
});

test('live currentness failure after admission forbids use but preserves durable past', async t => {
  const f = await originAccepted(t), proof = await f.channel.queryAuthoredCaseAndPersist();
  const before = await fs.readFile(proof.path); await f.channel.admitCurrentAuthoredCase();
  f.page.guardRejected = true;
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
  assert.deepEqual(await fs.readFile(proof.path), before);
  assert.equal(f.channel.history().retired, true);
  await assert.rejects(() => f.channel.close());
});

test('historical/foreign argument, replay and postclose cannot create or reuse admission', async t => {
  const f = await originAccepted(t); await f.channel.queryAuthoredCaseAndPersist();
  await assert.rejects(() => f.channel.admitCurrentAuthoredCase(f.channel.history()));
  assert.equal(f.page.guardCalls, 0); assert.equal(f.channel.history().retired, true);
  await assert.rejects(() => f.channel.close());
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
});

test('case consume is one-shot and a saved use ref cannot reactivate it', async t => {
  const f = await originAccepted(t); await f.channel.queryAuthoredCaseAndPersist();
  await f.channel.admitCurrentAuthoredCase(); const use = await f.channel.consumeCurrentAuthoredCase();
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
  assert.ok(await fs.readFile(use.path)); await assert.rejects(() => f.channel.close());
  await assert.rejects(() => f.channel.admitCurrentAuthoredCase());
});
