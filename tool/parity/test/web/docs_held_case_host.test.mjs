import {test} from 'node:test';
import assert from 'node:assert/strict';
import * as fs from 'node:fs/promises';
import net from 'node:net';
import path from 'node:path';
import {createHash} from 'node:crypto';
import {fileURLToPath} from 'node:url';
import {runKnownWebDocsHeldCaseHost} from '../../src/web/ego_docs_held_case_host.mjs';

// Actual owned Unix sockets and filesystem durability, with a synthetic page.
// No test reaches acquire-next, a component factory, actual CDP or a real browser.
// The worker's separate held-capsule tests cover capture/use/retirement; these
// tests exercise the fixed host's wire refusal and environment cleanup boundary.
const gates = Object.fromEntries(['sourceAuthenticated', 'sharedCaseAuthenticated',
  'sharedFrameProved', 'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'].map(key => [key, false]));
const namespace = 'docs-held-viewport-frame-control-v1';
const sourceRoot = fileURLToPath(new URL('../../../../', import.meta.url)).replace(/\/$/, '');
const digest = raw => createHash('sha256').update(raw).digest('hex');

async function fixture(t, selection, logicalSurface = false, change = null) {
  const root = await fs.mkdtemp(path.join(await fs.realpath('/tmp'), `coui-held-host-${process.pid}-`));
  const identity = await fs.lstat(root), sockets = new Set(), calls = [], serverErrors = [], replies = [];
  console.log(JSON.stringify({kind: 'Held-host-unit-resource-claim', path: root,
    ownerPID: process.pid, soleReclaimOwner: 'Root'}));
  let outcome;
  const server = net.createServer(socket => {
    sockets.add(socket); socket.on('error', () => {}); socket.once('close', () => sockets.delete(socket));
    let buffer = '';
    socket.on('data', chunk => {
      buffer += chunk.toString('utf8');
      const end = buffer.indexOf('\n');
      if (end < 0) return;
      const hello = JSON.parse(buffer.slice(0, end)); buffer = buffer.slice(end + 1);
      replies.push(hello);
      if (hello.operation === 'hello') Promise.resolve().then(() => selection(socket, hello, root))
        .catch(error => { serverErrors.push(error); socket.destroy(); });
    });
  });
  const socketPath = path.join(root, 'r.sock');
  await new Promise((resolve, reject) => { server.once('error', reject); server.listen(socketPath, resolve); });
  t.after(async () => {
    for (const socket of sockets) socket.destroy();
    await new Promise(resolve => server.close(resolve));
    if (outcome) await outcome;
    const current = await fs.lstat(root);
    assert.equal(current.dev, identity.dev); assert.equal(current.ino, identity.ino);
    await fs.rm(root, {recursive: true});
    console.log(JSON.stringify({kind: 'Held-host-unit-resource-closed', path: root,
      ownerPID: process.pid, directoryAbsent: true}));
  });
  async function write(name, value) {
    const raw = Buffer.from(JSON.stringify(value) + '\n'), file = path.join(root, name);
    await fs.writeFile(file, raw, {flag: 'wx', mode: 0o600});
    return {path: file, sha256: digest(raw), bytes: raw.length, mode: '0o600'};
  }
  const native = {width: 960, height: 891, dpr: 2, mobile: false,
    online: true, touch: 0, screen: {width: 1920, height: 1080,
      availWidth: 1920, availHeight: 1047, colorDepth: 24, pixelDepth: 24,
      orientation: 'landscape-primary', angle: 0},
    visual: {width: 960, height: 891, scale: 1, offsetLeft: 0, offsetTop: 0}};
  const nativeQualificationRef = await write('native.json', {space: 23, page: 'p1', ownership: 'agent',
    actualTestCallbacksExecuted: 0, screenMetadataInjection: false, historicalBaselineRewritten: false,
    allNativeObservablesEqualAfterClear: true, qualifiedNative: native,
    beforeClear: native, enabled: native, disabled: native, restored: native});
  const viewportFrameSpecRef = await write('frame.json', {schemaVersion: 1,
    quantityId: 'variant-row-whole-viewport-frame-v1', profile: 'original-normal-variant-row-v1',
    frame: {x: 0, y: 0, width: 800, height: 1200, pixelRatio: 1},
    layoutPolicy: 'retain-original-normal-stage-and-host', coordinateSpace: 'actual-viewport-origin',
    extent: 'finite-viewport-only', ...gates});
  const run = {runId: 'synthetic-host-wire-only', sourceHead: 'a'.repeat(40), sourceTree: 'b'.repeat(40),
    profile: 'original-normal-variant-row-v1'};
  const roster = Array.from({length: 280}, (_, slot) => ({slot, originalKey: `original-${slot}`,
    request: {context: {constraintParameters: {schemaVersion: 1, profile: run.profile,
      view: {logicalWidth: 800, logicalHeight: 1200, devicePixelRatio: 1}, allocation: {availableWidth: 800}}}}}));
  const config = {kind: 'Root-preselected-authored-case-held-Web-phase-v1', operator: 'Root',
    sourceRoot, sourceHead: run.sourceHead, sourceTree: run.sourceTree, space: 23, page: 'p1',
    deadlineUnixMilliseconds: Date.now() + 30000, cleanupMilliseconds: 60000,
    centralCurrentAdmissionProved: false, automaticRetry: false, forcedKill: false,
    requiredInputs: [nativeQualificationRef, viewportFrameSpecRef], nativeQualificationRef,
    caseRunOptions: {viewportFrameSpecRef, rootJournalOptions: {run, roster,
      outputDirectory: path.join(root, 'journal')}, originProofOutputDirectory: path.join(root, 'origin'),
    caseOutputDirectory: path.join(root, 'cases')}, auditOutputDirectory: path.join(root, 'audit'),
    cases: Array.from({length: 70}, (_, i) => ({slot: i + 20, originalKey: `original-${i + 20}`,
      url: `http://127.0.0.1:1/original-${i + 20}`})),
    control: {namespace, socketPath, nonce: 'c'.repeat(64), maximumFrameBytes: 16777216}, ...gates};
  if (logicalSurface) {
    config.caseRunOptions.selectedLogicalSurface = true;
    delete config.caseRunOptions.viewportFrameSpecRef;
    config.requiredInputs = [nativeQualificationRef];
  }
  if (change) change(config);
  const ref = await write('config.json', config);
  const task = {spaceId: 23, ownership: 'agent', tabs: async () => [{label: 'p1', openedBy: 'agent'}]};
  const page = {label: 'p1', evaluate: async () => structuredClone(native), events: async () => [],
    cdp: async (method, params) => { calls.push({method, params}); return {}; },
    goto: async () => { throw new Error('No wire-only test may navigate or acquire a case'); }};
  return {root, config, calls, serverErrors, replies, page, native, start() {
    outcome = runKnownWebDocsHeldCaseHost(task, page, ref).then(value => ({value}), error => ({error}));
    return outcome;
  }};
}

function request(hello, changes = {}) {
  const value = {...hello}; delete value.status; delete value.result;
  for (const key of Object.keys(gates)) delete value[key];
  return {...value, sequence: 1, operation: 'whole-finish', ...changes};
}

async function failedAndRestored(f, expression) {
  const result = await f.start(); assert.ok(result.error); assert.match(String(result.error), expression);
  assert.deepEqual(f.serverErrors, []);
  const audit = JSON.parse(await fs.readFile(path.join(f.root, 'audit/phase-EOF.json')));
  assert.equal(audit.completeLocalCases, 0); assert.ok(audit.failure);
  assert.equal(audit.ownedControlSocketClosed, true);
  for (const key of Object.keys(gates)) assert.equal(audit[key], false);
  assert.deepEqual(f.calls.map(row => row.method), ['egoAutomated.disable',
    'Emulation.setDeviceMetricsOverride', 'Runtime.disable',
    'Emulation.clearDeviceMetricsOverride', 'egoAutomated.enable']);
  const before = JSON.parse(await fs.readFile(path.join(f.root, 'audit/native-before.json')));
  assert.deepEqual(JSON.parse(await fs.readFile(path.join(f.root, 'audit/native-after.json'))), before);
  return audit;
}

test('real owned Root EOF after hello retains exact bounded wire and restores the synthetic environment', async t => {
  let seen;
  const f = await fixture(t, (socket, hello) => { seen = hello; socket.end(); });
  await failedAndRestored(f, /Root peer EOF|control socket closed/);
  assert.equal(seen.sequence, 0); assert.equal(seen.operation, 'hello'); assert.equal(seen.status, 'ready');
  assert.equal(seen.slot, null); assert.equal(seen.originalKey, null); assert.equal(seen.result.nodePID, process.pid);
  assert.equal(Object.keys(seen).length, 20);
  for (const key of Object.keys(gates)) assert.equal(seen[key], false);
});

for (const [name, mutate, error] of [
  ['missing70', value => value, /Whole original70/],
  ['sequence', value => ({...value, sequence: 2}), /out-of-order/],
  ['nonce', value => ({...value, nonce: 'd'.repeat(64)}), /Foreign/],
  ['extra', value => ({...value, callback: 'no-callback-port'}), /unknown or missing/],
  ['foreign-current', value => ({...value, operation: 'require-current', slot: 21, originalKey: 'original-21'}), /currently held/],
]) {
  test(`real owned control rejects ${name} without acquiring a normal owner`, async t => {
    const f = await fixture(t, (socket, hello) => socket.write(JSON.stringify(mutate(request(hello))) + '\n'));
    await failedAndRestored(f, error);
  });
}

test('duplicate wire keys are refused rather than normalized into a Root admission', async t => {
  const f = await fixture(t, (socket, hello) => {
    const raw = JSON.stringify(request(hello)); socket.write(raw.slice(0, -1) + ',"sequence":1}\n');
  });
  await failedAndRestored(f, /Duplicate Root command field/);
});

test('EOF in a partial actual UTF8 frame preserves raw input and cannot finish a cohort', async t => {
  const f = await fixture(t, socket => socket.end('{"schemaVersion":1'));
  await failedAndRestored(f, /partial frame|control socket closed/);
  const raw = await fs.readFile(path.join(f.root, 'audit/control-input-000000.bin'));
  assert.equal(raw.toString(), '{"schemaVersion":1');
});

test('invalid actual UTF8 control bytes are retained and rejected before any acquisition', async t => {
  const invalid = Buffer.from([0xff, 0x0a]);
  const f = await fixture(t, socket => socket.write(invalid));
  await failedAndRestored(f, /not exact UTF8/);
  assert.deepEqual(await fs.readFile(path.join(f.root, 'audit/control-input-000000.bin')), invalid);
});

test('a pre-existing phase EOF keeps its original bytes and the primary Root EOF failure', async t => {
  const sentinel = Buffer.from('original phase EOF sentinel');
  const f = await fixture(t, async (socket, hello, root) => {
    await fs.writeFile(path.join(root, 'audit/phase-EOF.json'), sentinel, {flag: 'wx'});
    socket.end();
  });
  const result = await f.start();
  assert.ok(result.error); assert.match(String(result.error), /Root peer EOF|control socket closed/);
  assert.deepEqual(f.serverErrors, []);
  assert.deepEqual(await fs.readFile(path.join(f.root, 'audit/phase-EOF.json')), sentinel);
  assert.equal(f.calls.at(-1).method, 'egoAutomated.enable');
  assert.deepEqual(JSON.parse(await fs.readFile(path.join(f.root, 'audit/native-after.json'))),
    JSON.parse(await fs.readFile(path.join(f.root, 'audit/native-before.json'))));
});


test('explicit logical held host uses its honest phase kind and cleans up actual wire EOF without a frame alias', async t => {
  const f = await fixture(t, socket => socket.end(), true);
  const audit = await failedAndRestored(f, /Root peer EOF|control socket closed/);
  assert.equal(audit.kind, 'historical-known-held-logical-surface-Web-authored-case-phase');
  assert.equal(Object.hasOwn(f.config.caseRunOptions, 'viewportFrameSpecRef'), false);
  assert.equal(f.config.caseRunOptions.selectedLogicalSurface, true);
  assert.equal(audit.completeLocalCases, 0);
});

for (const [name, change] of [
  ['mixed-viewport', config => { config.caseRunOptions.viewportFrameSpecRef = config.nativeQualificationRef; }],
  ['mixed-selected-root', config => { config.caseRunOptions.selectedRootRaster = true; }],
  ['nonboolean', config => { config.caseRunOptions.selectedLogicalSurface = 'true'; }],
]) {
  test(`held host rejects ${name} logical mode before output, metrics or socket use`, async t => {
    const f = await fixture(t, () => assert.fail('Invalid selection must not connect'), true, change);
    const outcome = await f.start(); assert.ok(outcome.error);
    assert.deepEqual(f.calls, []);
    await assert.rejects(fs.lstat(path.join(f.root, 'audit')), {code: 'ENOENT'});
    assert.deepEqual(f.serverErrors, []);
  });
}


// Restoration-only synthetic page observations start after the actual clear
// and mask-enable calls. This does not create a stage, factory or held owner.
function restorationReadSequence(f, sequence) {
  const evaluate = f.page.evaluate, cdp = f.page.cdp, samples = [];
  let cleared = false, enabled = false;
  f.page.cdp = async (method, params) => {
    const result = await cdp(method, params);
    if (method === 'Emulation.clearDeviceMetricsOverride') cleared = true;
    if (method === 'egoAutomated.enable') { assert.equal(cleared, true); enabled = true; }
    return result;
  };
  f.page.evaluate = async (...args) => {
    const native = await evaluate(...args);
    if (!enabled) return native;
    const observed = structuredClone(sequence[Math.min(samples.length, sequence.length - 1)]);
    samples.push(observed); return observed;
  };
  return samples;
}

for (const difference of ['viewport', 'available-height']) {
  test(`readonly cleanup waits for asynchronous native ${difference} before a separate final sample`, async t => {
    const f = await fixture(t, socket => socket.end());
    const wrong = structuredClone(f.native);
    if (difference === 'viewport') {
      wrong.width = wrong.visual.width = 800;
      wrong.height = wrong.visual.height = 1200;
    } else wrong.screen.availHeight -= 84;
    const samples = restorationReadSequence(f, [wrong, f.native]);
    const audit = await failedAndRestored(f, /Root peer EOF|control socket closed/);
    assert.deepEqual(audit.cleanupErrors, []);
    assert.ok(samples.length >= 3, 'Mismatch, settled observation and distinct final sample must all occur');
    assert.deepEqual(samples[0], wrong); assert.deepEqual(samples.at(-1), f.native);
    assert.deepEqual(f.replies.map(row => row.operation), ['hello']);
  });
}

test('persistent available-height drift remains a strict cleanup failure with its raw final sample and no ACK', async t => {
  const f = await fixture(t, socket => socket.end());
  const wrong = structuredClone(f.native); wrong.screen.availHeight -= 84;
  const samples = restorationReadSequence(f, [wrong]);
  const originalNow = Date.now; let advance = 0;
  const clock = t.mock.method(Date, 'now', () => originalNow() + advance);
  const evaluate = f.page.evaluate;
  f.page.evaluate = async (...args) => {
    const observed = await evaluate(...args);
    if (samples.length) advance = 20001; // Exhaust the existing first third, not the whole cleanup budget.
    return observed;
  };
  let result;
  try { result = await f.start(); } finally { clock.mock.restore(); }
  assert.match(String(result.error), /Root peer EOF|control socket closed/);
  const audit = JSON.parse(await fs.readFile(path.join(f.root, 'audit/phase-EOF.json')));
  assert.equal(audit.completeLocalCases, 0); assert.equal(audit.cleanupErrors.length, 1);
  assert.match(audit.cleanupErrors[0], /actual native restoration:.*Actual native environment was not restored/s);
  assert.deepEqual(JSON.parse(await fs.readFile(path.join(f.root, 'audit/native-after.json'))), wrong);
  assert.ok(samples.length >= 2, 'Persistent mismatch still requires an independent final sample');
  assert.deepEqual(f.replies.map(row => row.operation), ['hello']);
  for (const key of Object.keys(gates)) assert.equal(audit[key], false);
});

test('a matched intermediate environment cannot hide drift in the separate final native sample', async t => {
  const f = await fixture(t, socket => socket.end());
  const wrong = structuredClone(f.native); wrong.screen.availHeight -= 84;
  const samples = restorationReadSequence(f, [f.native, wrong]);
  const result = await f.start();
  assert.match(String(result.error), /Root peer EOF|control socket closed/);
  const audit = JSON.parse(await fs.readFile(path.join(f.root, 'audit/phase-EOF.json')));
  assert.equal(audit.cleanupErrors.length, 1);
  assert.match(audit.cleanupErrors[0], /Actual native environment was not restored/);
  assert.ok(samples.length >= 2); assert.deepEqual(samples[0], f.native);
  assert.deepEqual(JSON.parse(await fs.readFile(path.join(f.root, 'audit/native-after.json'))), wrong);
  assert.deepEqual(f.replies.map(row => row.operation), ['hello']);
});

test('cleanup deadline exhausted by a read prevents later reads, native publication and any ACK', async t => {
  const f = await fixture(t, socket => socket.end());
  const samples = restorationReadSequence(f, [f.native]);
  const originalNow = Date.now; let advance = 0;
  const clock = t.mock.method(Date, 'now', () => originalNow() + advance);
  const evaluate = f.page.evaluate;
  f.page.evaluate = async (...args) => {
    const observed = await evaluate(...args);
    if (samples.length) advance = 60001;
    return observed;
  };
  let result;
  try { result = await f.start(); } finally { clock.mock.restore(); }
  assert.match(String(result.error), /Root peer EOF|control socket closed/);
  assert.equal(samples.length, 1, 'A late completed read must never start another read');
  await assert.rejects(fs.lstat(path.join(f.root, 'audit/native-after.json')), {code: 'ENOENT'});
  assert.deepEqual(f.replies.map(row => row.operation), ['hello']);
  assert.deepEqual(f.serverErrors, []);
});

test('readonly restoration preserves the actual first native sentinel while settling its complete environment', async t => {
  const sentinel = new Error('original native restoration sentinel');
  const f = await fixture(t, () => assert.fail('Failed native setup must not connect'));
  const wrong = structuredClone(f.native); wrong.width = wrong.visual.width = 800;
  const samples = restorationReadSequence(f, [wrong, f.native]);
  const cdp = f.page.cdp;
  f.page.cdp = async (method, params) => {
    const value = await cdp(method, params);
    if (method === 'Emulation.setDeviceMetricsOverride') throw sentinel;
    return value;
  };
  const result = await f.start(); assert.equal(result.error.message, sentinel.stack);
  const audit = JSON.parse(await fs.readFile(path.join(f.root, 'audit/phase-EOF.json')));
  assert.equal(audit.failure, sentinel.stack);
  assert.deepEqual(audit.cleanupErrors, []);
  assert.ok(samples.length >= 3);
  assert.deepEqual(JSON.parse(await fs.readFile(path.join(f.root, 'audit/native-after.json'))), f.native);
  assert.deepEqual(f.replies, []); assert.deepEqual(f.serverErrors, []);
});
