import test from 'node:test';
import assert from 'node:assert/strict';
import {createHash, randomUUID} from 'node:crypto';
import * as fs from 'node:fs/promises';
import fsBuiltin from 'node:fs/promises';
import {syncBuiltinESMExports} from 'node:module';
import os from 'node:os';
import path from 'node:path';
import {deflateSync} from 'node:zlib';
import {createWebDocsAuthoredCaseRun} from '../../src/web/ego_docs_authored_case_worker.mjs';
import {parseViewportFrameSpec} from '../../src/web/ego_docs_live_source_control_worker.mjs';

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
const frameSpec = {schemaVersion: 1, quantityId: 'variant-row-whole-viewport-frame-v1',
  profile: 'original-normal-variant-row-v1', frame: {x: 0, y: 0, width: 800, height: 1200, pixelRatio: 1},
  layoutPolicy: 'retain-original-normal-stage-and-host', coordinateSpace: 'actual-viewport-origin',
  extent: 'finite-viewport-only', ...gates};

function pngChunk(name, body) {
  const kind = Buffer.from(name), data = Buffer.concat([kind, body]);
  let crc = 0xffffffff;
  for (const byte of data) {
    crc ^= byte;
    for (let bit = 0; bit < 8; bit++) crc = (crc >>> 1) ^ (crc & 1 ? 0xedb88320 : 0);
  }
  const length = Buffer.alloc(4), checksum = Buffer.alloc(4);
  length.writeUInt32BE(body.length); checksum.writeUInt32BE((crc ^ 0xffffffff) >>> 0);
  return Buffer.concat([length, data, checksum]);
}

function rasterPng(width = 3, height = 2, filter = 0) {
  const header = Buffer.alloc(13); header.writeUInt32BE(width); header.writeUInt32BE(height, 4);
  header[8] = 8; header[9] = 6;
  const pixels = Buffer.alloc((width * 4 + 1) * height);
  for (let row = 0; row < height; row++) {
    const start = row * (width * 4 + 1); pixels[start] = filter;
    for (let x = 0; x < width; x++) pixels.set([17, 34, 51, 255], start + 1 + x * 4);
  }
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    pngChunk('IHDR', header), pngChunk('IDAT', deflateSync(pixels)), pngChunk('IEND', Buffer.alloc(0))]);
}

async function fixture(t, selectedRootRaster = false, viewportFrame = false, selectedLogicalSurface = false) {
  const root = path.join(await fs.realpath(os.tmpdir()), `coui-origin-unit-${process.pid}-${randomUUID()}`);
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
  if (selectedRootRaster || viewportFrame || selectedLogicalSurface) {
    for (const row of roster) row.request.context.constraintParameters.view = {
      logicalWidth: 800, logicalHeight: 1200, devicePixelRatio: 1};
  }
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
  if (selectedRootRaster) {
    options.selectedRootRaster = true;
  }
  if (viewportFrame) options.viewportFrameSpecRef = await write('frame-spec.json', frameSpec);
  if (selectedLogicalSurface) options.selectedLogicalSurface = true;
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
    this.png = rasterPng(); this.screenshotCalls = 0; this.rasterGuards = 0;
    this.borderQuad = [-0.5, 2.25, 1.5, 2.25, 1.5, 4.25, -0.5, 4.25]; this.boxCalls = 0;
    this.rootRect = {left: -0.5, top: 2.25, right: 1.5, bottom: 4.25, width: 2, height: 2};
    this.releasedObjects = []; this.rasterFinishes = [];
    this.viewportLeaseActive = false; this.viewportLeaseCalls = [];
    this.logicalLeaseActive = false; this.logicalLeaseCalls = []; this.logicalProject = value => value;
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
      platform: 'web', captureId: request.captureId, requestSha256: row.requestValueSha256,
      ...(this.f.options.selectedLogicalSurface ? {ownerEvidence: this.logicalRecipe()} : {})}});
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
  logicalRecipe() {
    return {recipe: 'original-variant-row-Button-plainText-v1', key: this.row.originalKey,
      requestSha256: this.row.requestValueSha256, bodyCaseSha256: 'f'.repeat(64),
      sceneValueSha256: '1'.repeat(64), sceneMetadataSha256: '2'.repeat(64),
      sourceAuthenticated: false, sharedCaseAuthenticated: false, sharedFrameProved: false,
      pairEligible: false, cropCorrespondenceProved: false};
  }
  logicalFacts() {
    return this.logicalProject({schemaVersion: 1, kind: 'historical-held-original-Button-logical-surface',
      recipe: this.logicalRecipe(), roles: {normalEntry: 'renderWebScene', geometry: 'original-Button-DomElement',
        paint: 'same-original-Button-DomElement', text: 'original-Button.child-Text-own-leaf'},
      sourceOrigin: this.projection(), ...gates});
  }
  rootFacts() {
    return {currentness: this.currentness(), view: {logicalWidth: 800, logicalHeight: 1200,
      devicePixelRatio: 1, scrollX: 0, scrollY: 0}, rootRect: {...this.rootRect},
      target: 'retained-original-Button-geometry-border-box',
      ...(this.f.options.selectedLogicalSurface ? {logicalSurface: this.logicalFacts()} : {}), ...gates};
  }
  async cdp(method, params = {}) {
    if (method === 'Runtime.releaseObject') { this.releasedObjects.push(params.objectId); return {}; }
    if (method === 'DOM.getBoxModel') {
      assert.equal(params.objectId, 'selected-Button-node');
      this.boxCalls++;
      return {model: {border: [...this.borderQuad]}};
    }
    if (method === 'Page.captureScreenshot') {
      this.screenshotCalls++; this.shot = params;
      if (this.viewportLeaseActive) this.viewportLeaseCalls.push('capture');
      return {data: this.png.toString('base64')};
    }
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
    if (params.objectId === 'viewport-lease') {
      if (params.functionDeclaration.includes('Object.isFrozen')) return {result: {type: 'boolean', value: true}};
      if (params.functionDeclaration.includes('this.finish')) {
        this.rasterFinishes.push(params.arguments[0].value);
        this.viewportLeaseCalls.push('finish:' + params.arguments[0].value);
        this.viewportLeaseActive = false;
        return {result: {type: 'string', value: 'synthetic-finish'}};
      }
      assert.equal(this.viewportLeaseActive, true, 'The actual synthetic lease must still be held');
      this.viewportLeaseCalls.push('current');
      this.rasterGuards++;
      if (this.rejectRasterGuard === this.rasterGuards)
        return {exceptionDetails: {text: 'Synthetic stale whole-viewport owner'}};
      return {result: {type: 'string', value: JSON.stringify({
        currentness: this.currentness(), spec: frameSpec,
        frameSpecLiteralSha256: this.f.options.viewportFrameSpecRef.sha256,
        frame: {x: 0, y: 0, width: 800, height: 1200},
        view: {logicalWidth: 800, logicalHeight: 1200, devicePixelRatio: 1,
          scrollX: this.frameScrollX ?? 0, scrollY: 0, visualScale: 1, visualOffsetLeft: 0, visualOffsetTop: 0},
        rootRect: {...this.rootRect}, stageRect: {left: 0, top: 0, right: 800, bottom: 88, width: 800, height: 88},
        documentURL: this.url, normalSceneFactoryCalls: this.factoryCalls,
        requestValueSha256: this.f.caseBook.originalRows[this.row.slot].originalRequestValueSha256,
        bodyCaseValueSha256: this.f.caseBook.originalRows[this.row.slot].originalBodyCaseValueSha256,
        target: 'same-held-VariantRow-whole-viewport', ...gates})}};
    }
    if (params.objectId === 'raster-lease') {
      if (params.functionDeclaration.includes('return this.node'))
        return {result: {type: 'object', subtype: 'node', objectId: 'selected-Button-node'}};
      if (params.functionDeclaration.includes('this.finish')) {
        this.rasterFinishes.push(params.arguments[0].value);
        if (this.f.options.selectedLogicalSurface) {
          this.logicalLeaseCalls.push('finish:' + params.arguments[0].value);
          const value = this.rootFacts(); this.logicalLeaseActive = false;
          return {result: {type: 'string', value: JSON.stringify(value)}};
        }
        return {result: {type: 'string', value: 'synthetic-finish'}};
      }
      this.rasterGuards++;
      if (this.f.options.selectedLogicalSurface) {
        assert.equal(this.logicalLeaseActive, true); this.logicalLeaseCalls.push('current');
      }
      if (this.rejectRasterGuard === this.rasterGuards)
        return {exceptionDetails: {text: 'Synthetic stale selected-root owner'}};
      return {result: {type: 'string', value: JSON.stringify(this.rootFacts())}};
    }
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
    assert.equal(params.objectId, 'original-guard');
    if (params.functionDeclaration.includes('capture-viewport-frame')) {
      this.viewportLeaseActive = true; this.viewportLeaseCalls.push('begin');
      return {result: {type: 'object', objectId: 'viewport-lease'}};
    }
    if (params.functionDeclaration.includes('capture-selected-logical-surface')) {
      this.logicalLeaseActive = true; this.logicalLeaseCalls.push('begin'); this.rasterAcquired = true;
      return {result: {type: 'object', objectId: 'raster-lease'}};
    }
    if (params.functionDeclaration.includes('capture-selected-root-raster')) {
      this.rasterAcquired = true;
      return {result: {type: 'object', objectId: 'raster-lease'}};
    }
    assert.equal(this.viewportLeaseActive, false,
      'Ordinary case operations must not run while the Dart frame scope is active');
    assert.equal(this.logicalLeaseActive, false, 'No ordinary case op may run inside a logical lease');
    this.guardCalls++;
    if (this.guardRejected) return {exceptionDetails: {text: 'Synthetic held stage retired'}};
    return {result: {type: 'string', value: JSON.stringify(this.currentness())}};
  }
  currentness() {
    const row = this.f.caseBook.originalRows[this.row.slot];
    return {schemaVersion: 1,
      kind: 'historical-docs-authored-case-currentness', namespace: 'docs-authored-variant-row-case-v1',
      runId: this.f.run.runId, originalKey: row.originalKey, slot: row.slot, platform: 'web',
      authoredCaseSha256: row.authoredCaseSha256, projectionValueSha256: 'c'.repeat(64),
      projectionLiteralSha256: sha(Buffer.from(this.caseLiteral)), ...gates};
  }
}


async function acquired(t, selectedRootRaster = false) {
  const f = await fixture(t, selectedRootRaster), run = await createWebDocsAuthoredCaseRun(f.options);
  const page = new NativeTransportStandIn(f);
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: f.roster[20].originalKey, slot: 20});
  return {...f, run, page, channel};
}
async function originAccepted(t, selectedRootRaster = false) {
  const f = await acquired(t, selectedRootRaster); await f.channel.open(); await f.channel.startCaseAndRetainRaw();
  await f.channel.accept(); await f.channel.persistAccepted(); await f.channel.queryOriginAndPersistProof();
  return f;
}

async function frameAdmitted(t) {
  const f = await fixture(t, false, true), run = await createWebDocsAuthoredCaseRun(f.options);
  const page = new NativeTransportStandIn(f);
  page.png = rasterPng(800, 1200);
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: f.roster[20].originalKey, slot: 20});
  await channel.open(); await channel.startCaseAndRetainRaw(); await channel.accept();
  await channel.persistAccepted(); await channel.queryOriginAndPersistProof();
  await channel.queryAuthoredCaseAndPersist(); await channel.admitCurrentAuthoredCase();
  return {...f, run, page, channel};
}

test('whole-viewport declaration rejects unknown geometry and every promoted gate', () => {
  assert.deepEqual(parseViewportFrameSpec(JSON.stringify(frameSpec)), frameSpec);
  for (const changed of [{extra: true}, {frame: {...frameSpec.frame, x: 1}},
    {frame: {...frameSpec.frame, width: 801}}, {extent: 'whole-paint'},
    ...Object.keys(gates).map(key => ({[key]: true}))])
    assert.throws(() => parseViewportFrameSpec(JSON.stringify({...frameSpec, ...changed})));
});

test('opt-in whole-viewport uses fixed actual view clip and durable original PNG, with subpixel root preserved', async t => {
  const f = await frameAdmitted(t);
  const used = await f.channel.consumeCurrentAuthoredCase();
  await f.channel.close();
  const history = f.channel.history(), frame = history.viewportFrame;
  assert.equal(history.completeLocalCaseSequence, true); assert.equal(frame.validated, true);
  assert.equal(Object.hasOwn(history, 'selectedRootRaster'), false);
  assert.deepEqual(await fs.readFile(frame.pngRef.path), f.page.png);
  const geometry = JSON.parse(await fs.readFile(frame.geometryRef.path));
  assert.deepEqual(geometry.rootRect, f.page.rootRect);
  assert.deepEqual(f.page.shot.clip, {x: 0, y: 0, width: 800, height: 1200, scale: 1});
  assert.equal(f.page.screenshotCalls, 1); assert.equal(f.page.boxCalls, 0);
  assert.equal(f.page.factoryCalls, 1); assert.equal(f.page.rasterGuards, 3);
  assert.deepEqual(f.page.rasterFinishes, [true]);
  assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  assert.deepEqual(JSON.parse(await fs.readFile(used.path)).viewportFrameRef, frame.metadataRef);
  assert.equal(history.currentnessRefs.length, 5);
  for (const [key, value] of Object.entries(gates)) assert.equal(geometry[key], value);
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
});

test('whole-viewport rejects actual scroll before screenshot and finishes/releases its lease', async t => {
  const f = await frameAdmitted(t); f.page.frameScrollX = 1;
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /actual view\/source correlation/);
  assert.equal(f.page.screenshotCalls, 0);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await assert.rejects(() => f.channel.close());
});

test('whole-viewport post-screenshot owner failure keeps exact raw PNG and cannot publish use', async t => {
  const f = await frameAdmitted(t); f.page.rejectRasterGuard = 3;
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /stale whole-viewport owner/);
  const frame = f.channel.history().viewportFrame;
  assert.equal(frame.validated, false); assert.equal(frame.metadataRef, null);
  assert.deepEqual(await fs.readFile(frame.pngRef.path), f.page.png);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await assert.rejects(() => f.channel.close());
});

test('whole-viewport predeclared file tampering rejects before screenshot', async t => {
  const f = await frameAdmitted(t);
  await fs.writeFile(f.options.viewportFrameSpecRef.path, 'changed');
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
  assert.equal(f.page.screenshotCalls, 0);
  assert.equal(f.channel.history().viewportFrame, null); // Guard rejects before capture is attempted.
  assert.equal(f.channel.history().retired, true); assert.ok(f.channel.history().failure);
  await assert.rejects(() => f.channel.close());
});

test('close during whole-viewport screenshot revokes before publication and preserves past bytes', async t => {
  const f = await frameAdmitted(t), native = f.page.cdp.bind(f.page);
  let closed;
  f.page.cdp = async (method, params) => {
    const result = await native(method, params);
    if (method === 'Page.captureScreenshot') closed = f.channel.close().then(() => null, error => error);
    return result;
  };
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /retired/);
  assert.ok(await closed);
  const frame = f.channel.history().viewportFrame;
  assert.equal(frame.validated, false); assert.equal(frame.metadataRef, null);
  assert.deepEqual(await fs.readFile(frame.pngRef.path), f.page.png);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
});

test('whole-viewport exact PNG extent is verified without resizing', async t => {
  const f = await frameAdmitted(t); f.page.png = rasterPng(799, 1200);
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /PNG extent changed/);
  assert.deepEqual(await fs.readFile(f.channel.history().viewportFrame.pngRef.path), f.page.png);
  assert.equal(f.channel.history().localCaseUseRef, null);
  await assert.rejects(() => f.channel.close());
});

for (const phase of ['frame-ledger', 'use-ledger']) {
  test(`whole-viewport declaration changed during real ${phase} await forbids healthy use/close`, async t => {
    const f = await frameAdmitted(t);
    const before = f.run.history().caseStore.lastLedgerRef;
    const next = Number(path.basename(before.path).match(/^ledger-(\d+)\.json$/)[1]) + 1;
    const ordinal = next + (phase === 'use-ledger' ? 1 : 0);
    const target = path.join(f.options.caseOutputDirectory, `ledger-${String(ordinal).padStart(6, '0')}.json`);
    const originalSpec = await fs.readFile(f.options.viewportFrameSpecRef.path);
    const realLink = fsBuiltin.link;
    let reached = false;
    try {
      // The original exclusive link/fsync/readback path still executes. Only
      // the separately pinned declaration is changed during this real await.
      fsBuiltin.link = async (...args) => {
        const result = await realLink(...args);
        if (args[1] === target) {
          reached = true;
          await fs.writeFile(f.options.viewportFrameSpecRef.path, 'changed during ledger await');
        }
        return result;
      };
      syncBuiltinESMExports();
      await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
    } finally { fsBuiltin.link = realLink; syncBuiltinESMExports(); }
    assert.equal(reached, true);
    const history = f.channel.history(), frame = history.viewportFrame;
    assert.equal(history.retired, true); assert.equal(history.completeLocalCaseSequence, false);
    assert.ok(history.failure); assert.equal(history.normalCloseRef, null);
    assert.deepEqual(await fs.readFile(frame.pngRef.path), f.page.png);
    if (phase === 'frame-ledger') {
      assert.equal(frame.validated, false); assert.equal(history.localCaseUseRef, null);
      await assert.rejects(fs.lstat(path.join(f.options.caseOutputDirectory, 'case-use-000020.json')), {code: 'ENOENT'});
    }
    // Restoring historical bytes cannot reactivate the retired local entry.
    await fs.writeFile(f.options.viewportFrameSpecRef.path, originalSpec);
    await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
    await assert.rejects(() => f.channel.close());
    assert.equal(f.channel.complete, false);
  });
}

test('whole-viewport declaration changed before normal release forbids complete close', async t => {
  const f = await frameAdmitted(t);
  await f.channel.consumeCurrentAuthoredCase();
  const frame = f.channel.history().viewportFrame;
  await fs.writeFile(f.options.viewportFrameSpecRef.path, 'changed before release');
  await assert.rejects(() => f.channel.close());
  assert.equal(f.channel.complete, false); assert.equal(f.channel.history().normalCloseRef, null);
  assert.deepEqual(await fs.readFile(frame.pngRef.path), f.page.png);
});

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
  assert.equal(f.page.screenshotCalls, 0);
  assert.equal(Object.hasOwn(f.channel.history(), 'selectedRootRaster'), false);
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

async function rasterAdmitted(t) {
  const f = await originAccepted(t, true);
  await f.channel.queryAuthoredCaseAndPersist(); await f.channel.admitCurrentAuthoredCase();
  return f;
}

test('opt-in preserves exact PNG bytes, decoded raster, finite border quad and Dart negative-half rounding', async t => {
  const f = await rasterAdmitted(t), use = await f.channel.consumeCurrentAuthoredCase();
  const raster = f.channel.history().selectedRootRaster;
  assert.equal(raster.validated, true);
  assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  const metadata = JSON.parse(await fs.readFile(raster.metadataRef.path));
  const geometry = JSON.parse(await fs.readFile(raster.geometryRef.path));
  assert.deepEqual(geometry.borderQuad, [-0.5, 2.25, 1.5, 2.25, 1.5, 4.25, -0.5, 4.25]);
  assert.deepEqual(geometry.clip, {x: -1, y: 2, width: 3, height: 2, scale: 1});
  assert.deepEqual(geometry.domRect, f.page.rootRect);
  assert.equal(geometry.boxChecks.length, 2);
  assert.ok(geometry.boxChecks.every(check => JSON.stringify(check.borderQuad) === JSON.stringify(geometry.borderQuad)));
  assert.deepEqual(f.page.shot, {format: 'png', fromSurface: true, captureBeyondViewport: true,
    clip: geometry.clip});
  const decodedPixels = Buffer.from(Array.from({length: 6}, () => [17, 34, 51, 255]).flat());
  assert.deepEqual(metadata.decoded, {pixelWidth: 3, pixelHeight: 2, channels: 4,
    decodedRasterSha256: sha(decodedPixels)});
  assert.equal(metadata.captureValidated, true);
  assert.equal(metadata.pairedSourceAuthority, false);
  assert.ok(Object.keys(gates).every(key => metadata[key] === false && geometry[key] === false));
  assert.deepEqual(JSON.parse(await fs.readFile(use.path)).selectedRootRasterRef, raster.metadataRef);
  assert.equal(f.page.factoryCalls, 1); assert.equal(f.page.caseCalls, 1);
  assert.equal(f.page.screenshotCalls, 1); assert.equal(f.page.rasterGuards, 3);
  assert.equal(f.page.boxCalls, 3);
  assert.deepEqual(f.page.rasterFinishes, [true]);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await f.channel.close(); assert.equal(f.channel.complete, true);
});

for (const [label, mutate] of [
  ['invalid PNG CRC', page => { page.png[page.png.length - 1] ^= 1; }],
  ['invalid decoded scanline', page => { page.png = rasterPng(3, 2, 5); }],
  ['PNG/clip dimension mismatch', page => { page.png = rasterPng(4, 2); }],
]) test(`${label} preserves raw PNG/geometry and rejects use`, async t => {
  const f = await rasterAdmitted(t); mutate(f.page);
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
  const raster = f.channel.history().selectedRootRaster;
  assert.equal(raster.validated, false); assert.equal(raster.metadataRef, null);
  assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  assert.ok(raster.geometryRef); assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await assert.rejects(() => f.channel.close());
});

for (const [guard, shots] of [[1, 0], [2, 0], [3, 1]]) {
  test(`actual captured guard rejection ${guard} keeps raw past and releases all handles`, async t => {
    const f = await rasterAdmitted(t); f.page.rejectRasterGuard = guard;
    await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /Synthetic stale selected-root owner/);
    const raster = f.channel.history().selectedRootRaster;
    assert.equal(raster.validated, false); assert.equal(raster.metadataRef, null);
    assert.equal(f.page.screenshotCalls, shots); assert.equal(f.page.factoryCalls, 1);
    if (shots) assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
    assert.deepEqual(f.page.rasterFinishes, [false]);
    assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
    await assert.rejects(() => f.channel.close());
  });
}

for (const name of ['selected-root-geometry-000020.json', 'selected-root-000020.png',
  'selected-root-raster-000020.json']) {
  test(`${name} EEXIST preserves its original bytes and the primary storage error`, async t => {
    const f = await rasterAdmitted(t), target = path.join(f.options.caseOutputDirectory, name);
    const original = Buffer.from('existing destination must survive');
    await fs.writeFile(target, original, {flag: 'wx'});
    await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), {code: 'EEXIST'});
    assert.deepEqual(await fs.readFile(target), original);
    const raster = f.channel.history().selectedRootRaster;
    assert.equal(raster.validated, false); assert.match(raster.failure, /EEXIST/);
    assert.equal(f.channel.history().localCaseUseRef, null); assert.equal(f.page.screenshotCalls, 1);
    assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
    await assert.rejects(() => f.channel.close());
  });
}

test('retirement callback during box acquisition stops before screenshot and closes owned handles', async t => {
  const f = await rasterAdmitted(t), native = f.page.cdp.bind(f.page);
  let closed;
  f.page.cdp = async (method, params) => {
    if (method === 'DOM.getBoxModel') {
      closed = f.channel.close().then(() => null, error => error);
    }
    return native(method, params);
  };
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /retired/);
  assert.ok(await closed); assert.equal(f.page.screenshotCalls, 0);
  assert.equal(f.channel.history().retired, true);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
});

test('stored source changes after screenshot keep raw bytes and reject final consume', async t => {
  const f = await rasterAdmitted(t), native = f.page.cdp.bind(f.page);
  const proof = f.channel.history().durableCaseProofRef;
  f.page.cdp = async (method, params) => {
    const response = await native(method, params);
    if (method === 'Page.captureScreenshot') await fs.writeFile(proof.path, 'changed source history');
    return response;
  };
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase());
  const raster = f.channel.history().selectedRootRaster;
  assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  assert.equal(raster.validated, false); assert.equal(raster.metadataRef, null);
  assert.equal(f.channel.history().localCaseUseRef, null);
  await assert.rejects(() => f.channel.close());
});

test('object release error preserves PNG and the primary error while attempting both handle releases', async t => {
  const f = await rasterAdmitted(t), native = f.page.cdp.bind(f.page);
  f.page.cdp = async (method, params) => {
    const response = await native(method, params);
    if (method === 'Runtime.releaseObject' && params.objectId === 'selected-Button-node')
      throw new Error('actual release failure marker');
    return response;
  };
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /actual release failure marker/);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  const raster = f.channel.history().selectedRootRaster;
  assert.equal(raster.validated, false); assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  await assert.rejects(() => f.channel.close());
});

test('realm change after box acquisition prevents screenshot and preserves complete transport', async t => {
  const f = await rasterAdmitted(t), native = f.page.cdp.bind(f.page);
  let changed = false;
  f.page.cdp = async (method, params) => {
    const response = await native(method, params);
    if (method === 'DOM.getBoxModel') changed = true;
    if (changed && method === 'Page.getFrameTree') response.frameTree.frame.id = 'foreign-frame';
    return response;
  };
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /document changed/);
  assert.equal(f.page.screenshotCalls, 0);
  assert.equal(f.channel.history().selectedRootRaster.validated, false);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await assert.rejects(() => f.channel.close());
});

test('error callback buffer after screenshot is preserved and forbids raster validation', async t => {
  const f = await rasterAdmitted(t), events = f.page.events.bind(f.page);
  f.page.events = async () => {
    const result = await events();
    if (f.page.screenshotCalls) result.events.push({method: 'Runtime.consoleAPICalled',
      params: {type: 'error', args: [{type: 'string', value: 'actual-raster-buffer-error-marker'}]}});
    return result;
  };
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /uncaught\/error event/);
  const raster = f.channel.history().selectedRootRaster;
  assert.equal(raster.validated, false); assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  await assert.rejects(() => f.channel.close());
  const row = f.run.history().origin.originStore.rows[20];
  const transport = JSON.parse(await fs.readFile(row.transportRef.path));
  assert.ok(JSON.stringify(transport.actualTransportHistory).includes('actual-raster-buffer-error-marker'));
});

test('concurrent consume callback retires the opt-in capture before screenshot', async t => {
  const f = await rasterAdmitted(t), native = f.page.cdp.bind(f.page);
  let competing;
  f.page.cdp = async (method, params) => {
    if (method === 'DOM.getBoxModel')
      competing = f.channel.consumeCurrentAuthoredCase().then(() => null, error => error);
    return native(method, params);
  };
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /retired/);
  assert.ok(await competing); assert.equal(f.page.screenshotCalls, 0);
  assert.equal(f.channel.history().retired, true);
  await assert.rejects(() => f.channel.close());
});

test('use publication EEXIST retains a completed raster as past evidence without completing the case', async t => {
  const f = await rasterAdmitted(t), target = path.join(f.options.caseOutputDirectory, 'case-use-000020.json');
  await fs.writeFile(target, 'existing use file', {flag: 'wx'});
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), {code: 'EEXIST'});
  const raster = f.channel.history().selectedRootRaster;
  assert.equal(raster.validated, true); assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  assert.equal(await fs.readFile(target, 'utf8'), 'existing use file');
  assert.equal(f.channel.history().localCaseUseRef, null); assert.equal(f.channel.complete, false);
  await assert.rejects(() => f.channel.close());
});

for (const phase of ['before-screenshot', 'after-screenshot']) {
  test(`same-owner position change ${phase} rejects the original clip without selecting a new owner`, async t => {
    const f = await rasterAdmitted(t), native = f.page.cdp.bind(f.page);
    let moved = false;
    f.page.cdp = async (method, params) => {
      const result = await native(method, params);
      if (!moved && (phase === 'before-screenshot' && method === 'DOM.getBoxModel' ||
          phase === 'after-screenshot' && method === 'Page.captureScreenshot')) {
        moved = true;
        // The synthetic guard keeps the same node/parent/DOMRect/view/size.
        // Only the real CDP box response changes position, independently.
        f.page.borderQuad = f.page.borderQuad.map((value, index) => value + (index % 2 === 0 ? 12 : 0));
      }
      return result;
    };
    await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /actual border quad\/clip changed/);
    const raster = f.channel.history().selectedRootRaster;
    assert.equal(raster.validated, false); assert.equal(raster.metadataRef, null);
    assert.equal(f.page.factoryCalls, 1); assert.equal(f.page.caseCalls, 1);
    assert.equal(f.page.screenshotCalls, phase === 'after-screenshot' ? 1 : 0);
    if (phase === 'after-screenshot') assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
    const geometry = JSON.parse(await fs.readFile(raster.geometryRef.path));
    assert.deepEqual(geometry.borderQuad, [-0.5, 2.25, 1.5, 2.25, 1.5, 4.25, -0.5, 4.25]);
    assert.notDeepEqual(geometry.boxChecks.at(-1).borderQuad, geometry.borderQuad);
    assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
    assert.equal(f.channel.history().localCaseUseRef, null);
    await assert.rejects(() => f.channel.close());
  });
}

for (const [name, make] of [
  ['high-bit IHDR name', png => Buffer.concat([png.subarray(0, 8),
    pngChunk(Buffer.from([0xc9, 0x48, 0x44, 0x52]), png.subarray(16, 29)), png.subarray(33)])],
  ['nonletter ancillary name', png => Buffer.concat([png.subarray(0, 33),
    pngChunk('a1CD', Buffer.alloc(0)), png.subarray(33)])],
  ['reserved ancillary name bit', png => Buffer.concat([png.subarray(0, 33),
    pngChunk('abct', Buffer.alloc(0)), png.subarray(33)])],
]) test(`CRC-correct ${name} cannot acquire validated raster/use`, async t => {
  const f = await rasterAdmitted(t); f.page.png = make(f.page.png);
  await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /chunk name\/reserved bit changed/);
  const raster = f.channel.history().selectedRootRaster;
  assert.equal(raster.validated, false); assert.equal(raster.metadataRef, null);
  assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await assert.rejects(() => f.channel.close());
});

test('close during real raster-ledger link prevents promotion and never starts case-use IO', async t => {
  const f = await rasterAdmitted(t);
  const refs = [f.channel.history().durableCaseProofRef, f.channel.history().rawProjectionRef,
    f.run.history().origin.originStore.rows[20].proofRef];
  const prior = await Promise.all(refs.map(ref => fs.readFile(ref.path)));
  const last = path.basename(f.run.history().caseStore.lastLedgerRef.path);
  const ordinal = Number(last.match(/^ledger-(\d+)\.json$/)[1]) + 1;
  const target = path.join(f.options.caseOutputDirectory, `ledger-${String(ordinal).padStart(6, '0')}.json`);
  const realLink = fsBuiltin.link;
  let reached = false, closed;
  try {
    // Only the exact owned ledger link is intercepted, after the real FS link
    // succeeds and before its awaiting producer resumes. No store/verifier is
    // substituted; all bytes, fsync, readback and later cleanup are real IO.
    fsBuiltin.link = async (...args) => {
      const result = await realLink(...args);
      if (args[1] === target) {
        reached = true;
        closed = f.channel.close().then(() => null, error => error);
        assert.equal(f.channel.history().retired, true);
      }
      return result;
    };
    syncBuiltinESMExports();
    await assert.rejects(() => f.channel.consumeCurrentAuthoredCase(), /retired during raster ledger publication/);
  } finally {
    fsBuiltin.link = realLink;
    syncBuiltinESMExports();
    if (!closed) closed = f.channel.close().then(() => null, error => error);
    await closed;
  }
  assert.equal(reached, true); assert.ok(await closed);
  const history = f.channel.history(), raster = history.selectedRootRaster;
  assert.equal(raster.validated, false);
  assert.match(history.failure, /retired during raster ledger publication/);
  assert.equal(history.localCaseUseRef, null);
  await assert.rejects(fs.lstat(path.join(f.options.caseOutputDirectory, 'case-use-000020.json')), {code: 'ENOENT'});
  assert.deepEqual(await fs.readFile(raster.pngRef.path), f.page.png);
  assert.ok(raster.geometryRef); assert.ok(raster.metadataRef);
  assert.deepEqual(await Promise.all(refs.map(ref => fs.readFile(ref.path))), prior);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
});


// The following are real-FS / synthetic-CDP lifecycle checks only. The capsule
// never crosses a serialized boundary and these are not two-producer proof.
async function heldFrame(t) {
  const f = await frameAdmitted(t);
  return {...f, held: await f.channel.beginHeldViewportFrame()};
}

test('private held viewport remains live across durable capture and post-current until explicit finish', async t => {
  const f = await heldFrame(t);
  assert.ok(Object.isFrozen(f.held));
  assert.deepEqual(Object.keys(f.held).sort(), ['captureAndStore', 'finish', 'requireCurrent']);
  assert.equal(f.page.viewportLeaseActive, true); assert.equal(f.page.guardCalls, 2);
  await f.held.requireCurrent();
  const raw = await f.held.captureAndStore();
  const candidate = JSON.parse(await fs.readFile(raw.path));
  assert.equal(candidate.captureValidated, false); assert.equal(candidate.remoteLeaseFinishObserved, false);
  assert.equal(f.page.viewportLeaseActive, true);
  assert.deepEqual(f.page.rasterFinishes, []); assert.deepEqual(f.page.releasedObjects, []);
  assert.equal(f.page.guardCalls, 2, 'No case op is legal inside the actual frame lease');
  let history = f.channel.history();
  assert.equal(history.localCaseUseRef, null); assert.equal(history.viewportFrame.validated, false);
  assert.equal(history.viewportFrame.metadataRef, null); assert.equal(history.heldViewportFrame.completed, false);
  assert.deepEqual(await fs.readFile(history.viewportFrame.pngRef.path), f.page.png);
  await f.held.requireCurrent();
  assert.equal(f.page.viewportLeaseActive, true);
  const used = await f.held.finish();
  assert.deepEqual(f.page.rasterFinishes, [true]);
  assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  assert.equal(f.page.viewportLeaseActive, false);
  await f.channel.close(); history = f.channel.history();
  assert.equal(f.channel.complete, true); assert.equal(history.heldViewportFrame.completed, true);
  assert.equal(history.heldViewportFrame.remoteFinished, true);
  assert.deepEqual(history.heldViewportFrame.currentnessRefs.map(x => x.purpose),
    ['held-viewport-current', 'held-viewport-after-storage', 'held-viewport-after-ledger', 'held-viewport-current']);
  assert.deepEqual(history.currentnessRefs.map(x => x.purpose), ['admit-after-durable-case',
    'consume-while-held', 'viewport-frame-after-storage', 'viewport-frame-after-ledger', 'before-normal-release']);
  assert.deepEqual(JSON.parse(await fs.readFile(used.path)).viewportFrameRef, history.viewportFrame.metadataRef);
  assert.equal(f.page.factoryCalls, 1); assert.equal(f.page.caseCalls, 1); assert.equal(f.page.screenshotCalls, 1);
  for (const key of Object.keys(gates)) assert.equal(history[key], false);
  await assert.rejects(() => f.held.requireCurrent());
});

test('held viewport capsule cannot be forged from a history or used with a foreign receiver', async t => {
  const f = await heldFrame(t);
  await assert.rejects(async () => f.held.requireCurrent.call({...f.held}));
  await assert.rejects(async () => f.held.captureAndStore.call(f.channel.history()));
  assert.equal(f.page.screenshotCalls, 0); assert.equal(f.page.viewportLeaseActive, true);
  await assert.rejects(() => f.channel.close());
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await assert.rejects(() => f.held.captureAndStore());
});

test('held viewport finish before capture revokes the real lease and cannot complete a case', async t => {
  const f = await heldFrame(t);
  await assert.rejects(() => f.held.finish(), /durable actual held capture/);
  assert.equal(f.channel.history().retired, true); assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [false]); assert.equal(f.page.screenshotCalls, 0);
  await assert.rejects(() => f.channel.close());
});

for (const mutation of ['scroll', 'owner']) {
  test(`held viewport ${mutation} change after capture preserves raw PNG and rejects post-current`, async t => {
    const f = await heldFrame(t); await f.held.captureAndStore();
    const before = await fs.readFile(f.channel.history().viewportFrame.pngRef.path);
    if (mutation === 'scroll') f.page.frameScrollX = 1;
    else f.page.rejectRasterGuard = f.page.rasterGuards + 1;
    await assert.rejects(() => f.held.requireCurrent());
    assert.equal(f.channel.history().retired, true); assert.equal(f.channel.history().localCaseUseRef, null);
    assert.equal(f.channel.history().viewportFrame.validated, false);
    assert.deepEqual(await fs.readFile(f.channel.history().viewportFrame.pngRef.path), before);
    assert.deepEqual(f.page.rasterFinishes, [false]);
    assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
    await assert.rejects(() => f.held.finish()); await assert.rejects(() => f.channel.close());
  });
}

for (const name of ['viewport-frame-geometry-000020.json', 'viewport-frame-000020.png',
  'viewport-frame-held-capture-000020.json']) {
  test(`held viewport ${name} EEXIST preserves the primary error and closes the actual lease`, async t => {
    const f = await heldFrame(t), target = path.join(f.options.caseOutputDirectory, name);
    const sentinel = Buffer.from('existing owned payload must not be overwritten');
    await fs.writeFile(target, sentinel, {flag: 'wx'});
    await assert.rejects(() => f.held.captureAndStore(), {code: 'EEXIST'});
    assert.deepEqual(await fs.readFile(target), sentinel);
    assert.match(f.channel.history().failure, /EEXIST/);
    assert.equal(f.channel.history().localCaseUseRef, null); assert.equal(f.channel.history().viewportFrame.validated, false);
    assert.deepEqual(f.page.rasterFinishes, [false]); assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
    await assert.rejects(() => f.channel.close());
    const transportRef = f.run.history().origin.originStore.rows[20].transportRef;
    const transport = JSON.parse(await fs.readFile(transportRef.path));
    const rawShot = transport.actualTransportHistory.find(x => x.phase === 'viewport-frame-png');
    assert.equal(rawShot.nativeResponse.data, f.page.png.toString('base64'));
  });
}

test('close during pending held viewport screenshot revokes before IO drains and preserves returned raw PNG', async t => {
  const f = await heldFrame(t), native = f.page.cdp.bind(f.page);
  let entered, resume;
  const reached = new Promise(resolve => { entered = resolve; });
  const blocked = new Promise(resolve => { resume = resolve; });
  f.page.cdp = async (method, params) => {
    const result = await native(method, params);
    if (method === 'Page.captureScreenshot') { entered(); await blocked; }
    return result;
  };
  const capture = f.held.captureAndStore();
  await reached;
  const close = f.channel.close().then(() => null, error => error);
  assert.equal(f.channel.history().retired, true); assert.deepEqual(f.page.rasterFinishes, []);
  resume();
  await assert.rejects(() => capture, /retired/); assert.ok(await close);
  const history = f.channel.history();
  assert.equal(history.localCaseUseRef, null); assert.equal(history.heldViewportFrame.completed, false);
  assert.deepEqual(await fs.readFile(history.viewportFrame.pngRef.path), f.page.png);
  assert.deepEqual(f.page.rasterFinishes, [false]); assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
});

test('duplicate held viewport operation revokes a pending real currentness call without a second capture', async t => {
  const f = await heldFrame(t), native = f.page.cdp.bind(f.page);
  let entered, resume;
  const reached = new Promise(resolve => { entered = resolve; });
  const blocked = new Promise(resolve => { resume = resolve; });
  f.page.cdp = async (method, params) => {
    if (method === 'Runtime.callFunctionOn' && params?.objectId === 'viewport-lease' &&
        typeof params.functionDeclaration === 'string' && params.functionDeclaration.includes('this.requireCurrent')) {
      entered(); await blocked;
    }
    return native(method, params);
  };
  const active = f.held.requireCurrent(); await reached;
  await assert.rejects(() => f.held.captureAndStore(), /serial/);
  assert.equal(f.channel.history().retired, true); resume();
  await assert.rejects(() => active); assert.equal(f.page.screenshotCalls, 0);
  assert.deepEqual(f.page.rasterFinishes, [false]); assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await assert.rejects(() => f.channel.close());
});

test('close during real held capture ledger link keeps raw past and never permits successful finish', async t => {
  const f = await heldFrame(t);
  const before = path.basename(f.run.history().caseStore.lastLedgerRef.path);
  const ordinal = Number(before.match(/^ledger-(\d+)\.json$/)[1]) + 1;
  const target = path.join(f.options.caseOutputDirectory, `ledger-${String(ordinal).padStart(6, '0')}.json`);
  const realLink = fsBuiltin.link; let close, reached = false;
  try {
    fsBuiltin.link = async (...args) => {
      const result = await realLink(...args);
      if (args[1] === target) { reached = true; close = f.channel.close().then(() => null, error => error); }
      return result;
    };
    syncBuiltinESMExports();
    await assert.rejects(() => f.held.captureAndStore(), {
      message: 'The same actual held viewport/admission must remain current',
    });
  } finally {
    fsBuiltin.link = realLink; syncBuiltinESMExports();
    if (!close) close = f.channel.close().then(() => null, error => error);
    await close;
  }
  assert.equal(reached, true); assert.ok(await close);
  const history = f.channel.history();
  assert.equal(history.retired, true);
  assert.equal(history.heldViewportFrame.completed, false); assert.equal(history.viewportFrame.validated, false);
  assert.equal(history.localCaseUseRef, null); assert.equal(history.viewportFrame.metadataRef, null);
  assert.deepEqual(await fs.readFile(history.viewportFrame.pngRef.path), f.page.png);
  assert.deepEqual(f.page.rasterFinishes, [false]); assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await assert.rejects(() => f.held.finish());
});


test('held viewport cannot finish from stored PNG without a subsequent actual capsule currentness', async t => {
  const f = await heldFrame(t); await f.held.captureAndStore();
  await assert.rejects(() => f.held.finish(), /durable actual held capture/);
  assert.equal(f.channel.history().heldViewportFrame.postCaptureCurrentObserved, false);
  assert.equal(f.channel.history().heldViewportFrame.completed, false);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await assert.rejects(() => f.channel.close());
});


test('a second held capture cannot reuse its durable PNG or revive the admission', async t => {
  const f = await heldFrame(t); const raw = await f.held.captureAndStore();
  const before = await fs.readFile(f.channel.history().viewportFrame.pngRef.path);
  await assert.rejects(() => f.held.captureAndStore(), /one-shot/);
  assert.equal(f.page.screenshotCalls, 1); assert.equal(f.channel.history().retired, true);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(await fs.readFile(f.channel.history().viewportFrame.pngRef.path), before);
  assert.ok(await fs.readFile(raw.path));
  assert.deepEqual(f.page.rasterFinishes, [false]); assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await assert.rejects(() => f.held.requireCurrent()); await assert.rejects(() => f.channel.close());
});

test('held declaration mutation during real capture ledger IO revokes before post-current and preserves raw PNG', async t => {
  const f = await heldFrame(t);
  const before = path.basename(f.run.history().caseStore.lastLedgerRef.path);
  const ordinal = Number(before.match(/^ledger-(\d+)\.json$/)[1]) + 1;
  const target = path.join(f.options.caseOutputDirectory, `ledger-${String(ordinal).padStart(6, '0')}.json`);
  const original = await fs.readFile(f.options.viewportFrameSpecRef.path);
  const realLink = fsBuiltin.link; let reached = false;
  try {
    fsBuiltin.link = async (...args) => {
      const result = await realLink(...args);
      if (args[1] === target) {
        reached = true; await fs.writeFile(f.options.viewportFrameSpecRef.path, 'changed while actual lease held');
      }
      return result;
    };
    syncBuiltinESMExports(); await assert.rejects(() => f.held.captureAndStore());
  } finally { fsBuiltin.link = realLink; syncBuiltinESMExports(); }
  assert.equal(reached, true); assert.equal(f.channel.history().retired, true);
  assert.equal(f.channel.history().localCaseUseRef, null); assert.equal(f.channel.history().viewportFrame.validated, false);
  assert.deepEqual(await fs.readFile(f.channel.history().viewportFrame.pngRef.path), f.page.png);
  assert.deepEqual(f.page.rasterFinishes, [false]); assert.deepEqual(f.page.releasedObjects, ['viewport-lease']);
  await fs.writeFile(f.options.viewportFrameSpecRef.path, original);
  await assert.rejects(() => f.held.requireCurrent()); await assert.rejects(() => f.held.finish());
  await assert.rejects(() => f.channel.close());
});


// Real FS / explicit synthetic CDP only. These new checks do not execute Dart,
// a browser, renderer factories or source authentication.
async function heldLogical(t) {
  const f = await fixture(t, false, false, true), run = await createWebDocsAuthoredCaseRun(f.options);
  const page = new NativeTransportStandIn(f);
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: f.roster[20].originalKey, slot: 20});
  await channel.open(); await channel.startCaseAndRetainRaw(); await channel.accept();
  await channel.persistAccepted(); await channel.queryOriginAndPersistProof();
  await channel.queryAuthoredCaseAndPersist(); await channel.admitCurrentAuthoredCase();
  return {...f, run, page, channel, held: await channel.beginHeldSelectedLogicalSurface()};
}

test('held logical source17 and original PNG stay live until Root post-current and explicit finish', async t => {
  const f = await heldLogical(t);
  assert.ok(Object.isFrozen(f.held));
  assert.deepEqual(Object.keys(f.held).sort(), ['captureAndStore', 'finish', 'requireCurrent']);
  assert.equal(f.page.logicalLeaseActive, true); assert.equal(f.page.factoryCalls, 1);
  const current = await f.held.requireCurrent();
  const facts = JSON.parse(await fs.readFile(current.rawRef.path));
  assert.deepEqual(facts.logicalSurface.sourceOrigin.fields.map(field => field.field), fields);
  const rawRef = await f.held.captureAndStore();
  const raw = JSON.parse(await fs.readFile(rawRef.path));
  assert.equal(raw.captureValidated, false); assert.equal(raw.remoteLeaseFinishObserved, false);
  assert.equal(f.page.logicalLeaseActive, true); assert.deepEqual(f.page.rasterFinishes, []);
  assert.deepEqual(f.page.releasedObjects, []);
  assert.equal(f.page.guardCalls, 2, 'No ordinary case operation may replace a held logical guard');
  let history = f.channel.history();
  assert.equal(history.localCaseUseRef, null); assert.equal(history.selectedLogicalSurface.validated, false);
  assert.equal(Object.hasOwn(history, 'viewportFrame'), false); assert.equal(Object.hasOwn(history, 'selectedRootRaster'), false);
  assert.deepEqual(await fs.readFile(history.selectedLogicalSurface.pngRef.path), f.page.png);
  await f.held.requireCurrent();
  const use = await f.held.finish();
  assert.deepEqual(f.page.rasterFinishes, [true]); assert.equal(f.page.logicalLeaseActive, false);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await f.channel.close(); history = f.channel.history();
  assert.equal(history.heldSelectedLogicalSurface.completed, true); assert.equal(history.selectedLogicalSurface.validated, true);
  const metadata = JSON.parse(await fs.readFile(history.selectedLogicalSurface.metadataRef.path));
  assert.deepEqual(metadata.logicalSurface, facts.logicalSurface);
  assert.equal(metadata.kind, 'historical-local-VariantRow-selected-logical-surface');
  assert.deepEqual(JSON.parse(await fs.readFile(use.path)).selectedLogicalSurfaceRef, history.selectedLogicalSurface.metadataRef);
  assert.deepEqual(metadata.decoded, raw.decoded); assert.equal(f.page.screenshotCalls, 1);
  assert.deepEqual(f.page.shot.clip, {x: -1, y: 2, width: 3, height: 2, scale: 1});
  for (const key of Object.keys(gates)) assert.equal(metadata[key], false);
  await assert.rejects(() => f.held.requireCurrent());
});

for (const value of [undefined, null, 0, 1, 'true', [], {}]) {
  test(`logical selection rejects nonboolean ${JSON.stringify(value)} before stores are created`, async t => {
    const f = await fixture(t); f.options.selectedLogicalSurface = value;
    await assert.rejects(() => createWebDocsAuthoredCaseRun(f.options), /explicit boolean/);
    await assert.rejects(fs.lstat(f.options.caseOutputDirectory), {code: 'ENOENT'});
  });
}
for (const other of ['selected-root', 'viewport']) {
  test(`logical selection refuses mixed ${other} capture quantities`, async t => {
    const f = await fixture(t, other === 'selected-root', other === 'viewport', true);
    await assert.rejects(() => createWebDocsAuthoredCaseRun(f.options), /exclusive/);
    await assert.rejects(fs.lstat(f.options.caseOutputDirectory), {code: 'ENOENT'});
  });
}

test('logical capsule rejects a history-shaped or foreign receiver without a screenshot', async t => {
  const f = await heldLogical(t);
  await assert.rejects(async () => f.held.requireCurrent.call({...f.held}));
  await assert.rejects(async () => f.held.captureAndStore.call(f.channel.history()));
  assert.equal(f.page.screenshotCalls, 0);
  await assert.rejects(() => f.channel.close());
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
});

test('logical finish without Root post-current refuses completion even after PNG publication', async t => {
  const f = await heldLogical(t); await f.held.captureAndStore();
  await assert.rejects(() => f.held.finish(), /post-current/);
  assert.equal(f.channel.history().localCaseUseRef, null);
  assert.equal(f.channel.history().heldSelectedLogicalSurface.completed, false);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  await assert.rejects(() => f.channel.close());
});

for (const mutation of ['recipe', 'roles', 'field17', 'dependency', 'proof-gate']) {
  test(`logical ${mutation} replacement after capture retains PNG but cannot pass Root post-current`, async t => {
    const f = await heldLogical(t); await f.held.captureAndStore();
    const prior = f.channel.history().selectedLogicalSurface.pngRef;
    f.page.logicalProject = proof => {
      if (mutation === 'recipe') proof.recipe.key = 'foreign-original';
      if (mutation === 'roles') proof.roles.text = 'foreign-first-text';
      if (mutation === 'field17') proof.sourceOrigin.fields.pop();
      if (mutation === 'dependency') proof.sourceOrigin.fields[1].dependencies = [];
      if (mutation === 'proof-gate') proof.sourceAuthenticated = true;
      return proof;
    };
    await assert.rejects(() => f.held.requireCurrent(), /Logical|logical/);
    assert.deepEqual(await fs.readFile(prior.path), f.page.png);
    assert.equal(f.channel.history().selectedLogicalSurface.validated, false);
    assert.equal(f.channel.history().localCaseUseRef, null);
    assert.deepEqual(f.page.rasterFinishes, [false]);
    assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
    await assert.rejects(() => f.channel.close());
  });
}

for (const name of ['selected-logical-geometry-000020.json', 'selected-logical-000020.png',
  'selected-logical-held-capture-000020.json']) {
  test(`held logical ${name} EEXIST keeps sentinel, primary failure and real lease cleanup`, async t => {
    const f = await heldLogical(t), target = path.join(f.options.caseOutputDirectory, name);
    const sentinel = Buffer.from('existing logical proof must not be overwritten');
    await fs.writeFile(target, sentinel, {flag: 'wx'});
    await assert.rejects(() => f.held.captureAndStore(), {code: 'EEXIST'});
    assert.deepEqual(await fs.readFile(target), sentinel);
    assert.match(f.channel.history().failure, /EEXIST/);
    assert.equal(f.channel.history().localCaseUseRef, null);
    assert.deepEqual(f.page.rasterFinishes, [false]);
    await assert.rejects(() => f.channel.close());
  });
}

test('close during an actual pending logical screenshot retains returned PNG before bounded lease cleanup', async t => {
  const f = await heldLogical(t), native = f.page.cdp.bind(f.page);
  let entered, resume;
  const reached = new Promise(resolve => { entered = resolve; }), blocked = new Promise(resolve => { resume = resolve; });
  f.page.cdp = async (method, params) => {
    const result = await native(method, params);
    if (method === 'Page.captureScreenshot') { entered(); await blocked; }
    return result;
  };
  const capturing = f.held.captureAndStore(); await reached;
  const closing = f.channel.close().then(() => null, error => error);
  assert.equal(f.channel.history().retired, true); assert.deepEqual(f.page.rasterFinishes, []);
  resume(); await assert.rejects(() => capturing, /retired/); assert.ok(await closing);
  const history = f.channel.history();
  assert.deepEqual(await fs.readFile(history.selectedLogicalSurface.pngRef.path), f.page.png);
  assert.equal(history.heldSelectedLogicalSurface.completed, false); assert.equal(history.localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
});

test('logical close during actual ledger publication cannot promote stored PNG into a case use', async t => {
  const f = await heldLogical(t);
  const ordinal = Number(path.basename(f.run.history().caseStore.lastLedgerRef.path).match(/^ledger-(\d+)\.json$/)[1]) + 1;
  const target = path.join(f.options.caseOutputDirectory, `ledger-${String(ordinal).padStart(6, '0')}.json`);
  const actualLink = fsBuiltin.link; let closing, reached = false;
  try {
    fsBuiltin.link = async (...args) => {
      const result = await actualLink(...args);
      if (args[1] === target) { reached = true; closing = f.channel.close().then(() => null, error => error); }
      return result;
    };
    syncBuiltinESMExports();
    await assert.rejects(() => f.held.captureAndStore(), /held logical surface/);
  } finally {
    fsBuiltin.link = actualLink; syncBuiltinESMExports();
    if (!closing) closing = f.channel.close().then(() => null, error => error);
    await closing;
  }
  assert.equal(reached, true);
  const history = f.channel.history();
  assert.deepEqual(await fs.readFile(history.selectedLogicalSurface.pngRef.path), f.page.png);
  assert.equal(history.selectedLogicalSurface.validated, false); assert.equal(history.localCaseUseRef, null);
});

test('logical source change at actual lease finish cannot validate already published PNG bytes', async t => {
  const f = await heldLogical(t); await f.held.captureAndStore(); await f.held.requireCurrent();
  const native = f.page.cdp.bind(f.page);
  f.page.cdp = async (method, params) => {
    if (method === 'Runtime.callFunctionOn' && params?.objectId === 'raster-lease' &&
        params.functionDeclaration.includes('this.finish')) {
      f.page.logicalProject = proof => ({...proof, roles: {...proof.roles, paint: 'foreign-paint-owner'}});
    }
    return native(method, params);
  };
  await assert.rejects(() => f.held.finish(), /logical|Logical/);
  const history = f.channel.history();
  assert.deepEqual(await fs.readFile(history.selectedLogicalSurface.pngRef.path), f.page.png);
  assert.equal(history.localCaseUseRef, null); assert.equal(history.selectedLogicalSurface.validated, false);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await assert.rejects(() => f.channel.close());
});


for (const mutation of ['recipe', 'roles']) {
  test(`first logical ${mutation} must match the accepted source before any screenshot`, async t => {
    const f = await heldLogical(t);
    f.page.logicalProject = proof => {
      if (mutation === 'recipe') proof.recipe.sceneValueSha256 = '3'.repeat(64);
      else proof.roles.geometry = 'foreign-same-sized-box';
      return proof;
    };
    await assert.rejects(() => f.held.requireCurrent(), /actual source recipe/);
    assert.equal(f.page.screenshotCalls, 0); assert.equal(f.channel.history().localCaseUseRef, null);
    assert.deepEqual(f.page.rasterFinishes, [false]);
    assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
    await assert.rejects(() => f.channel.close());
  });
}

test('close during pending logical lease acquisition releases a late actual handle and cannot return a held capsule', async t => {
  const f = await fixture(t, false, false, true), run = await createWebDocsAuthoredCaseRun(f.options);
  const page = new NativeTransportStandIn(f);
  const channel = await run.acquireCase({task: page.task(), page, expectedURL: page.url,
    originalKey: f.roster[20].originalKey, slot: 20});
  await channel.open(); await channel.startCaseAndRetainRaw(); await channel.accept();
  await channel.persistAccepted(); await channel.queryOriginAndPersistProof();
  await channel.queryAuthoredCaseAndPersist(); await channel.admitCurrentAuthoredCase();
  const native = page.cdp.bind(page); let entered, resume;
  const reached = new Promise(resolve => { entered = resolve; }), blocked = new Promise(resolve => { resume = resolve; });
  page.cdp = async (method, params) => {
    const result = await native(method, params);
    if (method === 'Runtime.callFunctionOn' && params?.functionDeclaration?.includes('capture-selected-logical-surface')) {
      entered(); await blocked;
    }
    return result;
  };
  const acquiring = channel.beginHeldSelectedLogicalSurface(); await reached;
  const closing = channel.close().then(() => null, error => error); resume();
  await assert.rejects(() => acquiring, /retired/); assert.ok(await closing);
  assert.equal(channel.history().localCaseUseRef, null); assert.equal(page.screenshotCalls, 0);
  assert.deepEqual(page.rasterFinishes, [false]); assert.deepEqual(page.releasedObjects, ['raster-lease']);
});


test('a duplicate held logical operation revokes pending currentness before a second screenshot', async t => {
  const f = await heldLogical(t), native = f.page.cdp.bind(f.page);
  let entered, resume;
  const reached = new Promise(resolve => { entered = resolve; }), blocked = new Promise(resolve => { resume = resolve; });
  f.page.cdp = async (method, params) => {
    if (method === 'Runtime.callFunctionOn' && params?.objectId === 'raster-lease' &&
        params.functionDeclaration.includes('this.requireCurrent')) { entered(); await blocked; }
    return native(method, params);
  };
  const current = f.held.requireCurrent(); await reached;
  await assert.rejects(() => f.held.captureAndStore(), /serial/); resume();
  await assert.rejects(() => current); assert.equal(f.page.screenshotCalls, 0);
  assert.equal(f.channel.history().retired, true); assert.equal(f.channel.history().localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await assert.rejects(() => f.channel.close());
});

test('logical final metadata EEXIST preserves finished raw capture and refuses case-use completion', async t => {
  const f = await heldLogical(t); await f.held.captureAndStore(); await f.held.requireCurrent();
  const target = path.join(f.options.caseOutputDirectory, 'selected-logical-raster-000020.json');
  const sentinel = Buffer.from('existing final metadata sentinel');
  await fs.writeFile(target, sentinel, {flag: 'wx'});
  await assert.rejects(() => f.held.finish(), {code: 'EEXIST'});
  assert.deepEqual(await fs.readFile(target), sentinel);
  const history = f.channel.history();
  assert.deepEqual(await fs.readFile(history.selectedLogicalSurface.pngRef.path), f.page.png);
  assert.equal(history.selectedLogicalSurface.validated, false); assert.equal(history.localCaseUseRef, null);
  assert.deepEqual(f.page.rasterFinishes, [true]);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  await assert.rejects(() => f.channel.close());
});


test('a stable actual logical viewport different from the original retains PNG but cannot publish a use', async t => {
  const f = await heldLogical(t), native = f.page.cdp.bind(f.page);
  f.page.cdp = async (method, params) => {
    const result = await native(method, params);
    if (method === 'Runtime.callFunctionOn' && params?.objectId === 'raster-lease' && result.result?.type === 'string') {
      const facts = JSON.parse(result.result.value);
      facts.view.logicalWidth = 900; // Stable actual CDP reply; original request stays800.
      return {...result, result: {...result.result, value: JSON.stringify(facts)}};
    }
    return result;
  };
  const pre = await f.held.requireCurrent();
  const current = JSON.parse(await fs.readFile(pre.rawRef.path));
  assert.equal(current.view.logicalWidth, 900);
  assert.deepEqual(current.logicalSurface.sourceOrigin, f.page.projection());
  assert.equal(current.logicalSurface.sourceOrigin.fields.length, 17);
  await assert.rejects(() => f.held.captureAndStore(), /unchanged original view/);
  const history = f.channel.history();
  const geometry = JSON.parse(await fs.readFile(history.selectedLogicalSurface.geometryRef.path));
  assert.equal(geometry.view.logicalWidth, 900);
  assert.equal(f.roster[20].request.context.constraintParameters.view.logicalWidth, 800);
  assert.deepEqual(await fs.readFile(history.selectedLogicalSurface.pngRef.path), f.page.png);
  assert.equal(history.selectedLogicalSurface.validated, false);
  assert.equal(history.selectedLogicalSurface.metadataRef, null);
  assert.equal(history.localCaseUseRef, null);
  assert.equal(history.heldSelectedLogicalSurface.captureStored, false);
  assert.equal(history.heldSelectedLogicalSurface.completed, false);
  assert.match(history.failure, /unchanged original view/);
  assert.deepEqual(f.page.rasterFinishes, [false]);
  assert.deepEqual(f.page.releasedObjects, ['selected-Button-node', 'raster-lease']);
  const failure = JSON.parse(await fs.readFile(path.join(f.options.caseOutputDirectory, 'selected-logical-failure-000020.json')));
  assert.equal(failure.captureValidated, false); assert.deepEqual(failure.pngRef, history.selectedLogicalSurface.pngRef);
  await assert.rejects(() => f.held.finish()); await assert.rejects(() => f.channel.close());
});
