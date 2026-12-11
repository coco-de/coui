import {constants} from 'node:fs';
import * as fs from 'node:fs/promises';
import net from 'node:net';
import path from 'node:path';
import {createHash} from 'node:crypto';
import {isDeepStrictEqual} from 'node:util';
import {fileURLToPath} from 'node:url';
import {createWebDocsAuthoredCaseRun} from './ego_docs_authored_case_worker.mjs';

const namespace = 'docs-held-viewport-frame-control-v1';
const gateNames = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved',
  'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'];
const unproved = Object.fromEntries(gateNames.map(key => [key, false]));
const commandKeys = ['schemaVersion', 'namespace', 'runId', 'nonce', 'sourceHead',
  'sourceTree', 'sequence', 'operation', 'slot', 'originalKey'];
const requireValue = (value, message) => { if (!value) throw new Error(message); };
const errorText = value => String(value?.stack || value);
const sha = value => createHash('sha256').update(value).digest('hex');
const closed = (value, keys, label) => requireValue(value && typeof value === 'object' &&
  !Array.isArray(value) && isDeepStrictEqual(Object.keys(value).sort(), [...keys].sort()),
`${label} has an unknown or missing field`);
const overlaps = (a, b) => a === b || a.startsWith(b + path.sep) || b.startsWith(a + path.sep);

async function checked(ref) {
  closed(ref, ['path', 'sha256', 'bytes', 'mode'], 'Pinned input');
  requireValue(path.isAbsolute(ref.path) && /^[a-f0-9]{64}$/.test(ref.sha256) &&
    Number.isSafeInteger(ref.bytes) && ref.bytes > 0, 'Closed absolute input ref required');
  const before = await fs.lstat(ref.path, {bigint: true});
  requireValue(before.isFile() && !before.isSymbolicLink() && before.size === BigInt(ref.bytes) &&
    `0o${(Number(before.mode) & 0o7777).toString(8)}` === ref.mode, 'Input metadata changed');
  const handle = await fs.open(ref.path, constants.O_RDONLY | constants.O_NOFOLLOW);
  let raw;
  try {
    const opened = await handle.stat({bigint: true});
    requireValue(opened.dev === before.dev && opened.ino === before.ino, 'Opened input changed');
    raw = await handle.readFile();
  } finally { await handle.close(); }
  const after = await fs.lstat(ref.path, {bigint: true});
  requireValue(before.dev === after.dev && before.ino === after.ino && before.mode === after.mode &&
    before.mtimeNs === after.mtimeNs && before.ctimeNs === after.ctimeNs &&
    raw.length === ref.bytes && sha(raw) === ref.sha256, 'Input bytes/identity changed');
  return raw;
}

// Commands contain scalar selection/correlation data only. In particular they
// cannot contain a stage, factory, module name, callback or admitted-frame token.
function command(raw, c, nextSequence) {
  const literal = raw.toString('utf8');
  requireValue(Buffer.from(literal).equals(raw), 'Control frame is not exact UTF8');
  const value = JSON.parse(literal);
  const keys = new Set();
  let depth = 0;
  for (let i = 0; i < literal.length; i++) {
    const ch = literal[i];
    if (ch === '{' || ch === '[') { depth++; continue; }
    if (ch === '}' || ch === ']') { depth--; continue; }
    if (ch !== '"') continue;
    const start = i++;
    while (i < literal.length) {
      if (literal[i] === '\\') { i += 2; continue; }
      if (literal[i] === '"') break;
      i++;
    }
    let after = i + 1;
    while (/\s/.test(literal[after] ?? '') && after < literal.length) after++;
    if (depth === 1 && literal[after] === ':') {
      const key = JSON.parse(literal.slice(start, i + 1));
      requireValue(!keys.has(key), 'Duplicate Root command field'); keys.add(key);
    }
  }
  closed(value, commandKeys, 'Root control command');
  requireValue(value.schemaVersion === 1 && value.namespace === namespace &&
    value.runId === c.caseRunOptions.rootJournalOptions.run.runId && value.nonce === c.control.nonce &&
    value.sourceHead === c.sourceHead && value.sourceTree === c.sourceTree &&
    Number.isSafeInteger(value.sequence) && value.sequence === nextSequence &&
    ['acquire-next', 'require-current', 'capture-and-store', 'finish-case', 'whole-finish'].includes(value.operation),
    'Foreign, replayed or out-of-order Root control command');
  if (value.operation === 'whole-finish') {
    requireValue(value.slot === null && value.originalKey === null, 'Whole finish must not select a case');
  } else {
    requireValue(Number.isSafeInteger(value.slot) && typeof value.originalKey === 'string' &&
      value.originalKey.length > 0, 'Exact original case selection required');
  }
  return value;
}

/** Fixed opt-in host. Only actual stages and frame capsules created below can
 * remain held across this Root-owned socket. Every wire value is audit data;
 * no response, nonce, PID or stored PNG is an admission or source authority. */
export async function runKnownWebDocsHeldCaseHost(task, page, configurationRef) {
  const literal = await checked(configurationRef), c = JSON.parse(literal.toString('utf8'));
  closed(c, ['kind', 'operator', 'sourceRoot', 'sourceHead', 'sourceTree', 'space', 'page',
    'deadlineUnixMilliseconds', 'cleanupMilliseconds', 'centralCurrentAdmissionProved',
    'automaticRetry', 'forcedKill', 'requiredInputs', 'nativeQualificationRef', 'caseRunOptions',
    'auditOutputDirectory', 'cases', 'control', ...gateNames], 'Held Web configuration');
  closed(c.control, ['socketPath', 'nonce', 'namespace', 'maximumFrameBytes'], 'Held Root socket');
  const runId = c.caseRunOptions.rootJournalOptions.run.runId;
  const logicalSurface = c.caseRunOptions.selectedLogicalSurface === true;
  requireValue(c.kind === 'Root-preselected-authored-case-held-Web-phase-v1' && c.operator === 'Root' &&
    c.centralCurrentAdmissionProved === false && c.automaticRetry === false && c.forcedKill === false &&
    gateNames.every(key => c[key] === false) && Number.isSafeInteger(c.deadlineUnixMilliseconds) &&
    c.deadlineUnixMilliseconds > Date.now() && c.cleanupMilliseconds === 60000 &&
    c.control.namespace === namespace && path.isAbsolute(c.control.socketPath) &&
    typeof c.control.nonce === 'string' && /^[a-f0-9]{32,128}$/.test(c.control.nonce) &&
    c.control.maximumFrameBytes === 16777216 &&
    typeof runId === 'string' && runId.length > 0 &&
    c.sourceHead === c.caseRunOptions.rootJournalOptions.run.sourceHead &&
    c.sourceTree === c.caseRunOptions.rootJournalOptions.run.sourceTree &&
    /^[a-f0-9]{40}$/.test(c.sourceHead) && /^[a-f0-9]{40}$/.test(c.sourceTree),
    'Explicit bounded current Root held-viewport selection required');
  requireValue(task.ownership === 'agent' && task.spaceId === c.space && page.label === c.page &&
    (await task.tabs()).some(tab => tab.label === c.page && tab.openedBy === 'agent'),
    'Actual agent-owned TaskSpace and page required');
  requireValue(path.normalize(c.sourceRoot + path.sep) ===
    path.normalize(fileURLToPath(new URL('../../../../', import.meta.url))),
  'Fixed imported held host and Root source checkout must coincide');
  requireValue(Array.isArray(c.requiredInputs) && c.cases.length === 70 &&
    isDeepStrictEqual(c.cases.map(row => row.slot), Array.from({length: 70}, (_, i) => i + 20)) &&
    new Set(c.cases.map(row => row.url)).size === 70 &&
    (logicalSurface ? !Object.hasOwn(c.caseRunOptions, 'viewportFrameSpecRef') && c.caseRunOptions.selectedRootRaster !== true
      : c.caseRunOptions.viewportFrameSpecRef && c.caseRunOptions.selectedRootRaster !== true) &&
    (!Object.hasOwn(c.caseRunOptions, 'selectedLogicalSurface') || typeof c.caseRunOptions.selectedLogicalSurface === 'boolean'),
    logicalSurface ? 'All original70 documents and exclusive logical surface mode required'
      : 'All original70 documents and exclusive viewport mode required');
  for (const row of c.cases) closed(row, ['slot', 'originalKey', 'url'], 'Original document');
  for (const ref of c.requiredInputs) await checked(ref);
  requireValue(logicalSurface || c.requiredInputs.some(ref => isDeepStrictEqual(ref, c.caseRunOptions.viewportFrameSpecRef)),
    'Viewport declaration must remain a direct required input');
  const root = c.auditOutputDirectory;
  requireValue(path.isAbsolute(root) && path.join(await fs.realpath(path.dirname(root)), path.basename(root)) === root,
    'Physical fresh held audit output required');
  for (const selected of [c.sourceRoot, configurationRef.path, c.control.socketPath,
    ...c.requiredInputs.map(ref => ref.path), c.caseRunOptions.rootJournalOptions.outputDirectory,
    c.caseRunOptions.originProofOutputDirectory, c.caseRunOptions.caseOutputDirectory]) {
    requireValue(!overlaps(root, path.resolve(selected)), 'Held audit output overlaps a protected input/store');
  }
  await fs.mkdir(root, {mode: 0o700}); const owner = await fs.lstat(root);
  async function retainBytes(name, raw) {
    const current = await fs.lstat(root);
    requireValue(current.isDirectory() && !current.isSymbolicLink() && current.dev === owner.dev &&
      current.ino === owner.ino && !/[\\/]/.test(name), 'Owned held audit directory changed');
    const file = path.join(root, name), handle = await fs.open(file,
      constants.O_WRONLY | constants.O_CREAT | constants.O_EXCL | constants.O_NOFOLLOW, 0o600);
    try { await handle.writeFile(raw); await handle.sync(); } finally { await handle.close(); }
    const directory = await fs.open(root, 'r');
    try { await directory.sync(); } finally { await directory.close(); }
    const ref = {path: file, sha256: sha(raw), bytes: raw.length, mode: '0o600'};
    requireValue((await checked(ref)).equals(raw), 'Held audit durability/readback changed');
    const after = await fs.lstat(root);
    requireValue(after.isDirectory() && !after.isSymbolicLink() && after.dev === owner.dev &&
      after.ino === owner.ino, 'Owned held audit directory changed during publication');
    return ref;
  }
  const retain = (name, value) => retainBytes(name, Buffer.from(JSON.stringify(value) + '\n'));
  const environment = () => ({width: innerWidth, height: innerHeight, dpr: devicePixelRatio,
    online: navigator.onLine, touch: navigator.maxTouchPoints, mobile: navigator.userAgentData?.mobile ?? null,
    screen: {width: screen.width, height: screen.height, availWidth: screen.availWidth,
      availHeight: screen.availHeight, colorDepth: screen.colorDepth, pixelDepth: screen.pixelDepth,
      orientation: screen.orientation?.type, angle: screen.orientation?.angle},
    visual: {width: visualViewport?.width, height: visualViewport?.height, scale: visualViewport?.scale,
      offsetLeft: visualViewport?.offsetLeft, offsetTop: visualViewport?.offsetTop}});
  const cleanupErrors = [], results = [], commands = [], responses = [], eventRefs = [], wholeEvents = [];
  let before = null, run = null, active = null, activeClose = null, primary = null;
  let failedAcquisitionHistory = null;
  let socket = null, waiting = null, pending = null, buffer = Buffer.alloc(0), reading = Promise.resolve();
  let sequence = 1, chunkSequence = 0, writing = false, processing = false, expectedEnd = false;
  let metricsAttempted = false, maskAttempted = false, wholeFinish = null, phase = 'acquire-next';
  let timer = null, closingDeadline = null, phaseEOFRef = null;
  let rejectFatal;
  const fatal = new Promise((_, reject) => { rejectFatal = reject; });
  fatal.catch(() => {});
  function closeActive() {
    if (active && !activeClose) {
      // close() synchronously revokes before its first await. Do not defer this
      // call to a Promise callback, even while PNG/ledger/native IO is pending.
      try { activeClose = Promise.resolve(active.stage.close()); }
      catch (error) { activeClose = Promise.reject(error); }
      activeClose.catch(() => {});
    }
  }
  function abort(error) {
    primary ??= error;
    closeActive();
    rejectFatal(primary);
    if (waiting) { const reject = waiting.reject; waiting = null; reject(primary); }
  }
  function current() {
    if (primary) throw primary;
    requireValue(Date.now() < c.deadlineUnixMilliseconds, 'Absolute original Root deadline exhausted');
  }
  async function operation(promise) {
    const result = await Promise.race([promise, fatal]); current(); return result;
  }
  async function events(label) {
    const nativeResult = await page.events();
    wholeEvents.push({label, nativeResult}); // Before filtering or fallible storage.
    const ref = await retain(`events-${String(eventRefs.length + 1).padStart(4, '0')}.json`, {label, nativeResult});
    eventRefs.push(ref);
    const rows = Array.isArray(nativeResult) ? nativeResult : nativeResult?.events;
    requireValue(Array.isArray(rows) && !rows.some(row => row.method === 'Runtime.exceptionThrown' ||
      row.method === 'Runtime.consoleAPICalled' && row.params.type === 'error'), 'Unfiltered browser error buffer');
  }
  const header = (number, op, slot, originalKey) => ({schemaVersion: 1, namespace, runId,
    nonce: c.control.nonce, sourceHead: c.sourceHead, sourceTree: c.sourceTree,
    sequence: number, operation: op, slot, originalKey});
  async function reply(selected, status, result) {
    const value = {...selected, status, result, ...unproved};
    const bytes = Buffer.from(JSON.stringify(value) + '\n');
    requireValue(bytes.length <= c.control.maximumFrameBytes && !writing, 'One bounded Root response required');
    const ref = await retainBytes(`control-response-${String(selected.sequence).padStart(6, '0')}.bin`, bytes);
    writing = true;
    try {
      await new Promise((resolve, reject) => socket.write(bytes, error => {
        writing = false;
        if (error) { reject(error); return; }
        processing = false; resolve();
      }));
      responses.push(ref);
    } finally { writing = false; }
  }
  function next() {
    current();
    if (pending) { const value = pending; pending = null; return Promise.resolve(value); }
    requireValue(!waiting, 'One pending Root command required');
    return new Promise((resolve, reject) => { waiting = {resolve, reject}; });
  }
  async function ingest(chunk) {
    requireValue(chunk.length <= c.control.maximumFrameBytes &&
      buffer.length + chunk.length <= c.control.maximumFrameBytes, 'Root control frame exceeded fixed byte bound');
    buffer = Buffer.concat([buffer, chunk]);
    await retainBytes(`control-input-${String(chunkSequence++).padStart(6, '0')}.bin`, chunk);
    requireValue(buffer.length <= c.control.maximumFrameBytes, 'Root control frame exceeded fixed byte bound');
    const end = buffer.indexOf(10);
    if (end < 0) return;
    requireValue(end === buffer.length - 1 && !processing && !pending,
      'Root commands must wait for the preceding acknowledgment');
    processing = true;
    const selected = command(buffer.subarray(0, end), c, sequence++); buffer = Buffer.alloc(0);
    commands.push(selected);
    if (waiting) { const resolve = waiting.resolve; waiting = null; resolve(selected); }
    else pending = selected;
  }
  async function connect() {
    const identity = await fs.lstat(c.control.socketPath, {bigint: true});
    requireValue(identity.isSocket() && !identity.isSymbolicLink(), 'Actual Root-owned socket path required');
    socket = net.createConnection({path: c.control.socketPath});
    socket.on('error', abort);
    socket.on('end', () => { if (!expectedEnd) abort(new Error(buffer.length ? 'Root EOF in a partial frame' : 'Root peer EOF')); });
    socket.on('close', () => { if (!expectedEnd) abort(new Error('Root control socket closed')); });
    socket.on('data', chunk => {
      if (primary) { socket.pause(); return; }
      if (processing || pending) {
        abort(new Error('Concurrent Root command before acknowledgment')); socket.pause();
        if (chunk.length <= c.control.maximumFrameBytes) {
          reading = reading.then(() => retainBytes(`control-input-${String(chunkSequence++).padStart(6, '0')}.bin`, chunk))
            .catch(error => { cleanupErrors.push(`rejected control retention: ${errorText(error)}`); });
        }
        socket.destroy(); return;
      }
      socket.pause();
      reading = reading.then(() => ingest(chunk)).catch(error => {
        abort(error); socket.destroy();
      }).finally(() => { if (!expectedEnd && !primary) socket.resume(); });
    });
    await new Promise((resolve, reject) => { socket.once('connect', resolve); socket.once('error', reject); });
    const after = await fs.lstat(c.control.socketPath, {bigint: true});
    requireValue(identity.dev === after.dev && identity.ino === after.ino && after.isSocket(), 'Root socket path was replaced');
    await reply(header(0, 'hello', null, null), 'ready', {nodePID: process.pid});
  }
  async function acquire(selected) {
    requireValue(phase === 'acquire-next' && !active && results.length < 70, 'Previous original case must finish before acquire');
    const original = c.cases[results.length];
    requireValue(selected.slot === original.slot && selected.originalKey === original.originalKey,
      'Only the predetermined next original case may be acquired');
    for (const ref of c.requiredInputs) await operation(checked(ref));
    // No destructive Page.events drain before acquisition selects its realm.
    await operation(page.goto(original.url, {timeout: Math.min(30000, c.deadlineUnixMilliseconds - Date.now())}));
    if (!run) run = await operation(createWebDocsAuthoredCaseRun(c.caseRunOptions));
    const acquiring = run.acquireCase({task, page, expectedURL: original.url,
      originalKey: original.originalKey, slot: original.slot}).then(stage => {
      active = {stage, original, held: null};
      if (primary) closeActive();
      return stage;
    }).catch(error => {
      if (Array.isArray(error?.actualAcquisitionHistory)) failedAcquisitionHistory = error.actualAcquisitionHistory;
      throw error;
    });
    const stage = await operation(acquiring);
    current();
    for (const invoke of [() => stage.open(), () => stage.startCaseAndRetainRaw(), () => stage.accept(),
      () => stage.persistAccepted(), () => stage.queryOriginAndPersistProof(),
      () => stage.queryAuthoredCaseAndPersist(), () => stage.admitCurrentAuthoredCase()]) await operation(invoke());
    active.held = await operation(logicalSurface ? stage.beginHeldSelectedLogicalSurface() : stage.beginHeldViewportFrame());
    phase = 'pre-current';
    return {historyRef: await retain(`case-${original.slot}-held.json`, stage.history())};
  }
  async function dispatch(selected) {
    current();
    for (const ref of c.requiredInputs) await operation(checked(ref));
    if (selected.operation === 'acquire-next') return acquire(selected);
    if (selected.operation === 'whole-finish') {
      requireValue(results.length === 70 && !active && phase === 'acquire-next', 'Whole original70 must finish before whole finish');
      wholeFinish = selected; return null;
    }
    requireValue(active && selected.slot === active.original.slot && selected.originalKey === active.original.originalKey,
      'This exact currently held original is required');
    if (selected.operation === 'require-current') {
      requireValue(phase === 'pre-current' || phase === 'post-current', 'Held currentness is required in its declared order');
      const result = await operation(active.held.requireCurrent());
      phase = phase === 'pre-current' ? 'capture-and-store' : 'finish-case'; return result;
    }
    if (selected.operation === 'capture-and-store') {
      requireValue(phase === 'capture-and-store', 'Capture requires its actual preceding currentness');
      const result = await operation(active.held.captureAndStore()); phase = 'post-current'; return result;
    }
    requireValue(selected.operation === 'finish-case' && phase === 'finish-case', 'Finish requires capture and actual post-currentness');
    const useRef = await operation(active.held.finish());
    closeActive(); await operation(activeClose);
    const historyRef = await retain(`case-${active.original.slot}.json`, active.stage.history());
    requireValue(active.stage.history().completeLocalCaseSequence === true, 'Original case did not retire completely');
    const result = {slot: active.original.slot, originalKey: active.original.originalKey, historyRef, useRef};
    results.push(result); active = null; activeClose = null; phase = 'acquire-next';
    await operation(events(`after-${selected.slot}`)); return result;
  }
  async function cleanup(label, action) {
    let timeout;
    try {
      const remaining = closingDeadline - Date.now(); requireValue(remaining > 0, 'Existing Root cleanup window exhausted');
      await Promise.race([Promise.resolve().then(action), new Promise((_, reject) => {
        timeout = setTimeout(() => reject(new Error('Existing Root cleanup window exhausted')), remaining);
      })]);
    } catch (error) { cleanupErrors.push(`${label}: ${errorText(error)}`); }
    finally { clearTimeout(timeout); }
  }
  try {
    timer = setTimeout(() => {
      abort(new Error('Absolute original Root deadline exhausted')); socket?.destroy();
    }, Math.max(1, c.deadlineUnixMilliseconds - Date.now()));
    const native = JSON.parse((await operation(checked(c.nativeQualificationRef))).toString('utf8'));
    requireValue(native.space === task.spaceId && native.page === page.label && native.ownership === 'agent' &&
      native.actualTestCallbacksExecuted === 0 && native.screenMetadataInjection === false &&
      native.historicalBaselineRewritten === false && native.allNativeObservablesEqualAfterClear === true &&
      ['beforeClear', 'enabled', 'disabled', 'restored'].every(key => isDeepStrictEqual(native[key], native.qualifiedNative)),
      'Current Root native qualification required');
    before = await operation(page.evaluate(environment)); await operation(retain('native-before.json', before));
    requireValue(isDeepStrictEqual(before, native.qualifiedNative), 'Actual native environment changed');
    const journal = c.caseRunOptions.rootJournalOptions;
    const contexts = c.cases.map(row => journal.roster[row.slot]?.request?.context?.constraintParameters);
    const view = contexts[0]?.view;
    requireValue(view && view.logicalWidth === 800 && view.logicalHeight === 1200 && view.devicePixelRatio === 1 &&
      contexts.every(context => context?.schemaVersion === 1 && context.profile === journal.run.profile &&
        isDeepStrictEqual(context.view, view) && context.allocation?.availableWidth === view.logicalWidth),
      'Original normal viewport/allocation must remain unchanged');
    await retain('viewport-selection.json', {view, source: 'validated-original-roster', nativeBefore: before, ...unproved});
    maskAttempted = true; await operation(page.cdp('egoAutomated.disable'));
    metricsAttempted = true; await operation(page.cdp('Emulation.setDeviceMetricsOverride', {
      width: view.logicalWidth, height: view.logicalHeight, deviceScaleFactor: view.devicePixelRatio, mobile: false}));
    await operation(connect());
    while (!wholeFinish) {
      const selected = await next();
      try {
        const result = await dispatch(selected);
        for (const ref of c.requiredInputs) await operation(checked(ref));
        if (!wholeFinish) await reply(selected, 'ok', result);
      }
      catch (error) {
        abort(error);
        try { await reply(selected, 'error', {failure: errorText(primary)}); } catch { /* Preserve primary. */ }
        throw primary;
      }
    }
  } catch (error) { abort(error); }
  finally {
    clearTimeout(timer); closingDeadline = Date.now() + c.cleanupMilliseconds;
    closeActive();
    if (activeClose) await cleanup('active normal close', () => activeClose);
    await cleanup('control input retention', () => reading);
    if (failedAcquisitionHistory) await cleanup('failed acquisition history', () =>
      retain('failed-acquisition-history.json', {actualAcquisitionHistory: failedAcquisitionHistory}));
    await cleanup('final events', () => events('final'));
    await cleanup('Runtime.disable', () => page.cdp('Runtime.disable'));
    if (metricsAttempted) await cleanup('native metrics restore', () => page.cdp('Emulation.clearDeviceMetricsOverride'));
    if (maskAttempted) await cleanup('native mask restore', () => page.cdp('egoAutomated.enable'));
    if (before) await cleanup('actual native restoration', async () => {
      const remaining = () => {
        const left = closingDeadline - Date.now();
        requireValue(left > 0, 'Existing Root cleanup window exhausted');
        return left;
      };
      // Reuse the clear-first convention's first-third read budget. Native
      // updates may settle after clear/enable; no restoration command repeats.
      const stageEnd = Math.min(closingDeadline, Date.now() + Math.floor(remaining() / 3));
      const sample = async () => {
        remaining();
        const observed = await page.evaluate(environment);
        remaining(); return observed;
      };
      let observed = await sample(); remaining();
      while (!isDeepStrictEqual(observed, before) && stageEnd - Date.now() > 10) {
        await new Promise(resolve => setTimeout(resolve, 10)); remaining();
        if (Date.now() >= stageEnd) break;
        observed = await sample(); remaining();
      }
      // A settled intermediate read is not the final restoration receipt.
      const after = await sample(); remaining();
      await retain('native-after.json', after); remaining();
      requireValue(isDeepStrictEqual(after, before), 'Actual native environment was not restored');
    });
    await cleanup('run history', () => retain('run-history.json', run?.history() ?? null));
    if (!primary && (!wholeFinish || results.length !== 70 || cleanupErrors.length)) {
      primary = new Error('Held whole70 or bounded cleanup incomplete');
    }
    if (!primary) {
      await cleanup('final current inputs and whole acknowledgment', async () => {
        for (const ref of c.requiredInputs) await checked(ref);
        requireValue((await checked(configurationRef)).equals(literal), 'Root held configuration changed');
        requireValue(!primary && cleanupErrors.length === 0 && Date.now() < closingDeadline,
          'Whole acknowledgment requires current, completely drained cleanup');
        // Root still requires the actual CLI exit and phase EOF after socket
        // close; this acknowledgment alone cannot grant a successful run.
        await reply(wholeFinish, 'ok', {completed: 70, ...unproved});
      });
      if (!primary && cleanupErrors.length) primary = new Error('Held host final validation/publication failed');
    }
    expectedEnd = true;
    if (socket) {
      socket.end();
      await cleanup('owned control socket close', () => new Promise(resolve => {
        if (socket.closed) { resolve(); return; }
        socket.once('close', resolve); socket.destroy();
      }));
    }
    if (!primary && cleanupErrors.length) primary = new Error('Held host cleanup/publication failed');
    await cleanup('phase EOF', async () => {
      phaseEOFRef = await retain('phase-EOF.json', {kind: logicalSurface ? 'historical-known-held-logical-surface-Web-authored-case-phase'
          : 'historical-known-held-Web-authored-case-phase',
        sourceHead: c.sourceHead, sourceTree: c.sourceTree, failure: primary ? errorText(primary) : null,
        cleanupErrors, completeLocalCases: results.length, originalRows: 280, explicitUnsupportedRows: 210,
        commands, responses, results, eventRefs, wholeFinishRequested: wholeFinish !== null,
        ownedControlSocketClosed: socket === null || socket.closed,
        unfilteredEventBuffers: wholeEvents,
        nodePID: process.pid, persistentNodePIDIsNotNativeOrCLIAncestryProof: true,
        centralCurrentAdmissionProved: false, liveAdmissionSerialized: false,
        futureFrameAdmissionReusable: false, wholePairedCohortQualified: false, ...unproved});
    });
  }
  requireValue(!primary && cleanupErrors.length === 0 && wholeFinish && results.length === 70,
    primary ? errorText(primary) : 'Held whole70 Web phase failed; original evidence retained');
  return {kind: 'historical-held-Web-case-phase-return', completed: 70, phaseEOFRef,
    centralCurrentAdmissionProved: false, liveAdmissionSerialized: false, ...unproved};
}
