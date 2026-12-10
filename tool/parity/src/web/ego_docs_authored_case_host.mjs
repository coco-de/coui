import {constants} from 'node:fs';
import * as fs from 'node:fs/promises';
import path from 'node:path';
import {createHash} from 'node:crypto';
import {isDeepStrictEqual} from 'node:util';
import {fileURLToPath} from 'node:url';
import {createWebDocsAuthoredCaseRun} from './ego_docs_authored_case_worker.mjs';

const requireValue = (value, message) => { if (!value) throw new Error(message); };
const sha = bytes => createHash('sha256').update(bytes).digest('hex');
const gates = Object.fromEntries(['sourceAuthenticated', 'sharedCaseAuthenticated',
  'sharedFrameProved', 'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'].map(key => [key, false]));
async function checked(ref) {
  requireValue(ref && Object.keys(ref).sort().join(',') === 'bytes,mode,path,sha256' &&
    path.isAbsolute(ref.path), 'Closed absolute Root input required');
  const before = await fs.lstat(ref.path, {bigint: true});
  requireValue(before.isFile() && !before.isSymbolicLink() && before.size === BigInt(ref.bytes) &&
    `0o${(Number(before.mode) & 0o7777).toString(8)}` === ref.mode, 'Input metadata changed');
  const handle = await fs.open(ref.path, constants.O_RDONLY | constants.O_NOFOLLOW);
  let bytes;
  try {
    const opened = await handle.stat({bigint: true});
    requireValue(opened.dev === before.dev && opened.ino === before.ino, 'Opened input changed');
    bytes = await handle.readFile();
  } finally { await handle.close(); }
  const after = await fs.lstat(ref.path, {bigint: true});
  requireValue(before.dev === after.dev && before.ino === after.ino && before.mode === after.mode &&
    before.mtimeNs === after.mtimeNs && before.ctimeNs === after.ctimeNs &&
    bytes.length === ref.bytes && sha(bytes) === ref.sha256, 'Input bytes/identity changed');
  return bytes;
}

/** The canonical Python Root invokes this fixed host after Native has actually
 * ended. It supplies the actual goal-owned TaskSpace/Page handles itself; no
 * candidate callback/journal/verifier/factory can be passed. The completed
 * phase output is audit-only and cannot be used as a later live case/frame. */
export async function runKnownWebDocsAuthoredCaseCohort(task, page, configurationRef) {
  const literal = await checked(configurationRef);
  const c = JSON.parse(literal.toString('utf8'));
  requireValue(c.kind === 'Root-preselected-authored-case-Web-phase-v1' &&
    c.operator === 'Root' && c.centralCurrentAdmissionProved === false &&
    c.automaticRetry === false && c.forcedKill === false &&
    Number.isSafeInteger(c.deadlineUnixMilliseconds) && Date.now() < c.deadlineUnixMilliseconds &&
    task.spaceId === c.space && page.label === c.page && task.ownership === 'agent',
    'Known Root phase/actual goal ownership required');
  for (const ref of c.requiredInputs) await checked(ref);
  requireValue(c.cases.length === 70 && isDeepStrictEqual(c.cases.map(row => row.slot),
    Array.from({length: 70}, (_, i) => 20 + i)) &&
    new Set(c.cases.map(row => row.url)).size === 70,
    'Seventy distinct normal original documents in complete order required');
  const moduleRoot = path.normalize(fileURLToPath(new URL('../../../../', import.meta.url)));
  requireValue(path.normalize(c.sourceRoot + path.sep) === moduleRoot,
    'Fixed imported host and Root source checkout must coincide');
  const root = c.auditOutputDirectory;
  const physicalRoot = path.join(await fs.realpath(path.dirname(root)), path.basename(root));
  const overlaps = (left, right) => left === right || left.startsWith(right + path.sep) || right.startsWith(left + path.sep);
  requireValue(physicalRoot === root, 'Physical owned phase output parent required');
  for (const selected of [c.sourceRoot, configurationRef.path, ...c.requiredInputs.map(ref => ref.path),
    c.caseRunOptions.rootJournalOptions.outputDirectory, c.caseRunOptions.originProofOutputDirectory,
    c.caseRunOptions.caseOutputDirectory]) {
    requireValue(!overlaps(root, path.resolve(selected)), 'Phase output overlaps protected input/store');
  }
  requireValue(path.isAbsolute(root), 'Absolute new Web phase audit output required');
  await fs.mkdir(root, {mode: 0o700}); const owner = await fs.lstat(root);
  async function retain(name, value) {
    const current = await fs.lstat(root);
    requireValue(current.isDirectory() && !current.isSymbolicLink() &&
      current.dev === owner.dev && current.ino === owner.ino && !name.includes('/'),
      'Owned audit directory changed');
    const bytes = Buffer.from(JSON.stringify(value) + '\n');
    const target = path.join(root, name), h = await fs.open(target,
      constants.O_WRONLY | constants.O_CREAT | constants.O_EXCL | constants.O_NOFOLLOW, 0o600);
    try { await h.writeFile(bytes); await h.sync(); } finally { await h.close(); }
    const directory = await fs.open(root, 'r');
    try { await directory.sync(); } finally { await directory.close(); }
    const ref = {path: target, sha256: sha(bytes), bytes: bytes.length, mode: '0o600'};
    requireValue((await checked(ref)).equals(bytes), 'Audit durability/readback changed');
    return ref;
  }
  const native = JSON.parse((await checked(c.nativeQualificationRef)).toString('utf8'));
  requireValue(native.space === task.spaceId && native.page === page.label && native.ownership === 'agent' &&
    native.actualTestCallbacksExecuted === 0 && native.screenMetadataInjection === false &&
    native.allNativeObservablesEqualAfterClear === true, 'Fresh Root native qualification required');
  const environment = () => ({width: innerWidth, height: innerHeight, dpr: devicePixelRatio,
    online: navigator.onLine, touch: navigator.maxTouchPoints, mobile: navigator.userAgentData?.mobile ?? null,
    screen: {width: screen.width, height: screen.height, availWidth: screen.availWidth,
      availHeight: screen.availHeight, colorDepth: screen.colorDepth, pixelDepth: screen.pixelDepth,
      orientation: screen.orientation?.type, angle: screen.orientation?.angle},
    visual: {width: visualViewport?.width, height: visualViewport?.height, scale: visualViewport?.scale,
      offsetLeft: visualViewport?.offsetLeft, offsetTop: visualViewport?.offsetTop}});
  const before = await page.evaluate(environment);
  await retain('native-before.json', before);
  requireValue(isDeepStrictEqual(before, native.qualifiedNative), 'Actual native environment changed before case phase');
  const run = await createWebDocsAuthoredCaseRun(c.caseRunOptions);
  let active = null, failure = null, metricsAttempted = false, maskAttempted = false;
  const results = [], cleanupErrors = [];
  const wholeEvents = [];
  async function events(label) {
    const result = await page.events();
    wholeEvents.push({label, result}); // Before filtering or fallible IO.
    const ref = await retain(`events-${String(wholeEvents.length).padStart(4, '0')}.json`,
      {label, nativeResult: result});
    const rows = Array.isArray(result) ? result : result?.events;
    requireValue(Array.isArray(rows), 'Whole actual native event buffer required');
    requireValue(!rows.some(row => row.method === 'Runtime.exceptionThrown' ||
      row.method === 'Runtime.consoleAPICalled' && row.params.type === 'error'),
      'Normal document emitted an uncaught/error event');
    return ref;
  }
  try {
    const journal = c.caseRunOptions.rootJournalOptions;
    const contexts = c.cases.map(original =>
      journal.roster[original.slot]?.request?.context?.constraintParameters);
    const view = contexts[0]?.view;
    requireValue(view && Number.isSafeInteger(view.logicalWidth) && view.logicalWidth > 0 &&
      Number.isSafeInteger(view.logicalHeight) && view.logicalHeight > 0 &&
      Number.isFinite(view.devicePixelRatio) && view.devicePixelRatio > 0 &&
      contexts.every(context => context?.schemaVersion === 1 &&
        context.profile === journal.run.profile && isDeepStrictEqual(context.view, view) &&
        context.allocation?.availableWidth === view.logicalWidth),
      'One declared viewport/allocation for the selected original cohort required');
    await retain('viewport-selection.json', {profile: journal.run.profile, view,
      source: 'validated-original-roster', nativeBefore: before, ...gates});
    maskAttempted = true;
    await page.cdp('egoAutomated.disable');
    metricsAttempted = true;
    await page.cdp('Emulation.setDeviceMetricsOverride', {
      width: view.logicalWidth, height: view.logicalHeight,
      deviceScaleFactor: view.devicePixelRatio, mobile: false,
    });
    for (const original of c.cases) {
      requireValue(Date.now() < c.deadlineUnixMilliseconds, 'Absolute Root deadline exhausted');
      for (const ref of c.requiredInputs) await checked(ref);
      await page.goto(original.url, {timeout: Math.min(30000, c.deadlineUnixMilliseconds - Date.now())});
      // Acquisition itself retains the complete context-created buffer.
      // Do not destructively drain Page.events before its fixed realm selection.
      active = await run.acquireCase({task, page, expectedURL: original.url,
        originalKey: original.originalKey, slot: original.slot});
      await active.open(); await active.startCaseAndRetainRaw(); await active.accept();
      await active.persistAccepted(); await active.queryOriginAndPersistProof();
      await active.queryAuthoredCaseAndPersist();
      await active.admitCurrentAuthoredCase();
      await active.consumeCurrentAuthoredCase();
      await active.close();
      const historyRef = await retain(`case-${original.slot}.json`, active.history());
      results.push({originalKey: original.originalKey, slot: original.slot, historyRef});
      active = null;
      await events(`after-${original.slot}`);
    }
  } catch (error) {
    failure = String(error?.stack || error);
    if (Array.isArray(error?.actualAcquisitionHistory)) {
      try {
        await retain('failed-acquisition-history.json',
          {actualAcquisitionHistory: error.actualAcquisitionHistory});
      } catch (retentionError) { cleanupErrors.push(String(retentionError?.stack || retentionError)); }
    }
  }
  finally {
    if (active) {
      try { await active.close(); } catch (error) { cleanupErrors.push(String(error?.stack || error)); }
    }
    // The controller closes/unmounts first; full raw results remain separate
    // before the compact final index. No stringification of70 repeated runs.
    try { await events('final'); } catch (error) { cleanupErrors.push(String(error?.stack || error)); }
    try { await page.cdp('Runtime.disable'); } catch (error) { cleanupErrors.push(String(error?.stack || error)); }
    try {
      if (metricsAttempted) await page.cdp('Emulation.clearDeviceMetricsOverride');
    } catch (error) { cleanupErrors.push(String(error?.stack || error)); }
    try {
      if (maskAttempted) await page.cdp('egoAutomated.enable');
    } catch (error) { cleanupErrors.push(String(error?.stack || error)); }
    try {
      const after = await page.evaluate(environment);
      await retain('native-after.json', after);
      requireValue(isDeepStrictEqual(after, before), 'Actual native environment was not restored');
    } catch (error) { cleanupErrors.push(String(error?.stack || error)); }
    await retain('run-history.json', run.history());
    await retain('phase-EOF.json', {kind: 'historical-known-Web-authored-case-phase',
      sourceHead: c.sourceHead, sourceTree: c.sourceTree, failure, cleanupErrors,
      completeLocalCases: results.length, originalRows: 280, explicitUnsupportedRows: 210,
      results, centralCurrentAdmissionProved: false, liveAdmissionSerialized: false,
      futureFrameAdmissionReusable: false, wholePairedCohortQualified: false, ...gates});
  }
  requireValue(!failure && cleanupErrors.length === 0 && results.length === 70,
    'Known whole70 Web case phase failed; accepted past/raw evidence retained');
  requireValue((await checked(configurationRef)).equals(literal), 'Root configuration changed');
  return {kind: 'historical-Web-case-phase-return', completed: 70,
    centralCurrentAdmissionProved: false, liveAdmissionSerialized: false, ...gates};
}
