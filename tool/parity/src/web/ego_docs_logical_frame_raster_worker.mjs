// Natural frames never set metrics. The separate declared-context opt-in
// applies viewport/DPR only; no stylesheet or image substitution is performed.
const fs = await import('node:fs/promises');
const sync = await import('node:fs');
const crypto = await import('node:crypto');
const input = JSON.parse(await fs.readFile(__INSTRUCTIONS__, 'utf8'));
const group = `docs-frame-${crypto.randomUUID()}`;
const calls = [], errors = [], events = [];
let sequence = 0, page, lease, node, initial, initialQuad, failure, terminal;
let contextMetricsAttempted = false, incomingEnvironment, contextCleanupDeadline;
const contextProfile = input.sceneFrameContext ?? null;
const expectedContextProfile = {
  schemaVersion: 1, profile: 'original-normal-six-scene-context-v1',
  view: {logicalWidth: 800, logicalHeight: 1200, devicePixelRatio: 1},
  rasterPixelsPerLogicalPixel: 1, localeTag: 'en-US',
  localeScope: 'frame-host-only-not-navigator-or-used-paragraph', direction: 'ltr',
  textScalingPolicy: 'existing-normal-host-no-extra-override',
  animationPolicy: 'existing-per-route-policy-unchanged',
};
const environmentScript = `() => ({width:innerWidth,height:innerHeight,
  outerWidth,outerHeight,
  dpr:devicePixelRatio,offline:!navigator.onLine,
  mobile:navigator.userAgentData?.mobile ?? null,
  touchPoints:navigator.maxTouchPoints,
  screen:{width:screen.width,height:screen.height,availWidth:screen.availWidth,
    availHeight:screen.availHeight,colorDepth:screen.colorDepth,
    pixelDepth:screen.pixelDepth,orientation:screen.orientation?.type,
    angle:screen.orientation?.angle},
  visual:{width:visualViewport?.width,height:visualViewport?.height,
    scale:visualViewport?.scale,offsetLeft:visualViewport?.offsetLeft,
    offsetTop:visualViewport?.offsetTop}})`;
const equal = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const trace = (operation, phase) => sync.appendFileSync(
  __INSTRUCTIONS__ + '.trace.jsonl',
  JSON.stringify({sequence: ++sequence, operation, phase, errorCode: null}) + '\n',
  {mode: 0o600},
);
const write = async (path, value) => {
  await fs.writeFile(path + '.tmp', JSON.stringify(value));
  await fs.rename(path + '.tmp', path);
};
const cancelled = async () => {
  if (Date.now() >= input.softDeadlineEpochMs) throw Error('CAPTURE_CANCELLED');
  try { await fs.stat(input.cancelPath); throw Error('CAPTURE_CANCELLED'); }
  catch (error) { if (error.code !== 'ENOENT') throw error; }
};
const cdp = async (method, params, cleanup = false) => {
  if (terminal) throw terminal;
  if (!cleanup) await cancelled();
  const cleanupRemaining = cleanup && contextCleanupDeadline !== undefined
    ? contextCleanupDeadline - performance.now() : input.cleanupCallTimeoutMs;
  if (cleanup && Math.floor(cleanupRemaining) < 1)
    throw Error('Six-scene observable restoration deadline reached');
  calls.push(method);
  let value;
  try { value = await page.cdp(method, params, {timeout: cleanup
    ? Math.max(1, Math.floor(Math.min(input.cleanupCallTimeoutMs, cleanupRemaining)))
    : Math.max(1, Math.min(input.timeoutMs, input.softDeadlineEpochMs - Date.now()))}); }
  catch (error) {
    if (String(error?.code || '').startsWith('EGO_') ||
        /(?:task space not found|\bEGO_[A-Z_]+\b)/i.test(String(error?.message || error)))
      terminal = error;
    throw error;
  }
  if (!cleanup) await cancelled();
  if (cleanup && contextCleanupDeadline !== undefined &&
      performance.now() >= contextCleanupDeadline)
    throw Error('Late six-scene observable restoration response');
  if (value.exceptionDetails) throw Error(
    value.exceptionDetails.exception?.description || value.exceptionDetails.text);
  return value;
};
const evaluate = async expression => (await cdp('Runtime.evaluate', {
  expression, awaitPromise: true, returnByValue: true,
})).result?.value;
const expr = (script, ...args) => `(${script})(${args.map(value => JSON.stringify(value)).join(',')})`;
const readEnvironment = async (cleanup = false) => (await cdp(
  'Runtime.evaluate', {expression: expr(environmentScript), returnByValue: true},
  cleanup)).result?.value;
const supportedIncoming = e => e && e.mobile === false && e.touchPoints === 0 &&
  typeof e.offline === 'boolean' &&
  [e.width, e.height, e.outerWidth, e.outerHeight, e.dpr,
    e.screen?.width, e.screen?.height,
    e.screen?.availWidth, e.screen?.availHeight, e.screen?.colorDepth,
    e.screen?.pixelDepth, e.screen?.angle, e.visual?.width,
    e.visual?.height].every(Number.isFinite) &&
  Number.isInteger(e.width) && Number.isInteger(e.height) &&
  e.width > 0 && e.height > 0 && e.outerWidth > 0 && e.outerHeight > 0 &&
  e.dpr > 0 &&
  e.screen.width > 0 && e.screen.height > 0 &&
  ['portrait-primary', 'portrait-secondary', 'landscape-primary',
    'landscape-secondary'].includes(e.screen.orientation) &&
  e.visual.width > 0 && e.visual.height > 0 && e.visual.scale === 1 &&
  e.visual.offsetLeft === 0 && e.visual.offsetTop === 0;
const consumesContext = e => supportedIncoming(e) &&
  e.width === contextProfile.view.logicalWidth &&
  e.height === contextProfile.view.logicalHeight &&
  e.dpr === contextProfile.view.devicePixelRatio;
const requireContextEnvironment = async () => {
  if (!contextProfile) return;
  const value = await readEnvironment();
  if (!consumesContext(value))
    throw Error('Actual six-scene viewport/DPR was not consumed');
};
const pump = async () => {
  await cancelled(); calls.push('Page.events');
  const batch = await page.events();
  const rows = Array.isArray(batch) ? batch : batch?.events;
  if (!Array.isArray(rows)) throw Error('Actual native event buffer required');
  events.push(...rows);
  if (rows.some(e => e.method === 'Runtime.exceptionThrown'))
    throw Error('Normal-document browser exception');
};
const wait = async (condition, label) => {
  const end = Math.min(input.softDeadlineEpochMs, Date.now() + input.timeoutMs);
  while (Date.now() < end) {
    await pump();
    if (await condition()) return;
    await new Promise(resolve => setTimeout(resolve, 10));
  }
  throw Error(`Normal-document frame timed out: ${label}`);
};
const read = async () => {
  await requireContextEnvironment();
  const result = await cdp('Runtime.callFunctionOn', {
    objectId: lease, functionDeclaration: 'function(){return this.read();}',
    objectGroup: group, returnByValue: true,
  });
  if (typeof result.result?.value !== 'string') throw Error('Held frame guard required');
  const json = result.result.value;
  if (initial !== undefined && json !== initial) throw Error('Held frame read changed');
  return json;
};
const box = async () => {
  const model = await cdp('DOM.getBoxModel', {objectId: node});
  const quad = model.model?.border;
  if (!Array.isArray(quad) || quad.length !== 8 || !quad.every(Number.isFinite))
    throw Error('Actual held-node border quad required');
  if (initialQuad !== undefined && JSON.stringify(quad) !== initialQuad)
    throw Error('Actual held-node border quad changed');
  return quad;
};
const flags = {sourceAuthenticated: false, sharedCaseAuthenticated: false,
  sharedFrameProved: false, constraintCorrespondenceProved: false,
  textScaleEquivalenceProved: false, cropCorrespondenceProved: false,
  wholePaintExtentProved: false, pairEligible: false};
const result = {schemaVersion: 1, kind: 'normal-docs-logical-frame-raster',
  entryKey: input.entryKey, logicalUnitId: input.logicalUnitId,
  sceneTag: input.sceneTag, captureComplete: false,
  capturePolicy: 'held-normal-owner-border-quad-canonical-document-clip-v1',
  componentFieldsRead: false, paddingQuantityRead: false,
  metricsOrCSSMutation: false, exteriorPaintCompleteness: 'unproved', ...flags};
const cleanup = {steps: {}, complete: false, metricsNeverSet: true,
  imageOrCSSSubstitutionNeverApplied: true};
const retainFailure = error => {
  failure ||= error;
  result.failure = String(failure?.stack || failure);
  result.captureComplete = false;
  process.exitCode = 1;
};
const diagnosticFailure = error => {
  errors.push(String(error?.stack || error));
  retainFailure(error);
};
const updateOutcome = () => {
  cleanup.complete = errors.length === 0;
  cleanup.failure = failure ? String(failure?.stack || failure) : null;
  cleanup.nativeCalls = calls;
  result.captureComplete &&= !failure && cleanup.complete;
};
try {
  trace('worker', 'entry');
  if (contextProfile !== null && !equal(contextProfile, expectedContextProfile))
    throw Error('Foreign or altered six-scene context profile');
  calls.push('taskSpace');
  const task = await taskSpace(input.space);
  if (task.ownership !== 'agent') throw Error('Actual owned space required');
  page = task.page(input.page);
  if (contextProfile) {
    incomingEnvironment = await readEnvironment();
    if (!supportedIncoming(incomingEnvironment))
      throw Error('Unsupported incoming six-scene desktop environment');
    result.declaredContext = {
      profile: contextProfile, profileConsumed: false,
      incomingEnvironment, incomingObservableEnvironmentRestored: false,
      hiddenOverrideIdentityProved: false,
      imageOrCSSSubstitutionNeverApplied: true,
      restorationScope: 'exact-recorded-environment-object-only',
      restorationObservedKeys: Object.keys(incomingEnvironment),
      navigationOrPriorDocumentRestorationClaimed: false,
    };
    // Mark before awaiting: a failed response does not prove no mutation.
    contextMetricsAttempted = true;
    result.metricsOrCSSMutation = true;
    cleanup.metricsNeverSet = false;
    const parameters = {
      width: contextProfile.view.logicalWidth,
      height: contextProfile.view.logicalHeight,
      deviceScaleFactor: contextProfile.view.devicePixelRatio, mobile: false,
    };
    result.declaredContext.requestedDeviceMetrics = parameters;
    await cdp('Emulation.setDeviceMetricsOverride', parameters);
    await wait(async () => consumesContext(await readEnvironment()),
      'declared viewport/DPR');
    result.declaredContext.afterSetupEnvironment = await readEnvironment();
    await requireContextEnvironment();
  }
  const navigation = await cdp('Page.navigate', {url: input.url});
  if (navigation.errorText) throw Error(navigation.errorText);
  await wait(() => evaluate(`location.href===${JSON.stringify(input.url)}&&document.readyState==='complete'`), 'normal load');
  if (input.runtimeReady) await wait(() => evaluate(expr(input.runtimeReady)), 'normal client return');
  await evaluate(expr(input.fonts));
  await evaluate(expr(input.images));
  await evaluate(expr(input.twoFrames));
  const acquired = await cdp('Runtime.evaluate', {
    expression: expr(input.binding, input.request, input.logicalUnitId, input.sceneTag, contextProfile),
    objectGroup: group, returnByValue: false,
  });
  lease = acquired.result?.objectId;
  if (typeof lease !== 'string') throw Error('Original normal binding did not yield a lease');
  const root = await cdp('Runtime.callFunctionOn', {
    objectId: lease, functionDeclaration: 'function(){return this.root;}',
    objectGroup: group, returnByValue: false,
  });
  node = root.result?.objectId;
  if (root.result?.subtype !== 'node' || typeof node !== 'string')
    throw Error('Actual bound frame DOM node required');
  initial = await read();
  const facts = JSON.parse(initial), quad = await box();
  initialQuad = JSON.stringify(quad);
  await read();
  result.before = facts;
  if (contextProfile) {
    if (!equal(facts.declaredContext?.profile, contextProfile) ||
        facts.declaredContext?.documentLanguage !== contextProfile.localeTag ||
        facts.declaredContext?.direction !== contextProfile.direction)
      throw Error('Actual held owner lacks its declared context');
    result.declaredContext.profileConsumed = true;
    result.declaredContext.frameHost = facts.declaredContext;
  }
  result.actualBorderQuad = quad;
  // Existing Dart egoCaptureClips/captureCdpClip supplies the original clip.
  // No selector is used for raster ownership after the existing binding.
  trace('geometry', 'begin');
  await write(input.geometryPath, {boxes: {root: {borderQuad: quad,
    scrollX: facts.scroll.x, scrollY: facts.scroll.y}}});
  trace('geometry', 'end');
  let clips;
  await wait(async () => {
    try { clips = JSON.parse(await fs.readFile(input.clipsPath, 'utf8')); return true; }
    catch (error) { if (error.code === 'ENOENT') return false; throw error; }
  }, 'canonical Dart clip');
  if (!clips || Object.keys(clips).length !== 1 || !Object.hasOwn(clips, 'root'))
    throw Error('Exactly the canonical root clip is required');
  const clip = clips.root;
  if (!clip || Object.keys(clip).length !== 5 || clip.scale !== 1 ||
      !['x', 'y', 'width', 'height', 'scale'].every(k => Number.isFinite(clip[k])) ||
      clip.width <= 0 || clip.height <= 0) throw Error('Canonical finite clip required');
  await read(); await box();
  const shot = await cdp('Page.captureScreenshot', {
    format: 'png', fromSurface: true, captureBeyondViewport: true, clip,
  });
  if (typeof shot.data !== 'string') throw Error('Actual native PNG response required');
  const png = Buffer.from(shot.data, 'base64');
  if (png.length < 24 || png.length > 16777216 ||
      !png.subarray(0, 8).equals(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10])) ||
      png.toString('ascii', 12, 16) !== 'IHDR' ||
      png.readUInt32BE(16) === 0 || png.readUInt32BE(20) === 0)
    throw Error('Actual bounded PNG required');
  // Retain original bytes even if the following actual-source check rejects.
  await fs.writeFile(input.pngPath, png, {flag: 'wx'});
  result.originalPNG = {path: input.pngPath, bytes: png.length,
    sha256: crypto.createHash('sha256').update(png).digest('hex'),
    pixelWidth: png.readUInt32BE(16), pixelHeight: png.readUInt32BE(20)};
  if (contextProfile &&
      (png.readUInt32BE(16) !== clip.width * contextProfile.rasterPixelsPerLogicalPixel ||
       png.readUInt32BE(20) !== clip.height * contextProfile.rasterPixelsPerLogicalPixel))
    throw Error('Original PNG did not consume the declared raster density');
  result.actualClip = clip;
  result.after = JSON.parse(await read());
  await box(); await pump(); await read();
  const finished = await cdp('Runtime.callFunctionOn', {
    objectId: lease, functionDeclaration: 'function(){return this.finish();}',
    objectGroup: group, returnByValue: true,
  });
  if (finished.result?.value !== initial) throw Error('Last held-source guard changed');
  result.captureComplete = true;
} catch (error) {
  retainFailure(error);
} finally {
  // No logging or diagnostic write may gate the actual remote release.
  if (page) {
    try {
      await cdp('Runtime.releaseObjectGroup', {objectGroup: group}, true);
      cleanup.steps.remoteObjectGroup = {status: 'restored'};
    } catch (error) {
      cleanup.steps.remoteObjectGroup = {status: 'failed'};
      diagnosticFailure(error);
    }
  }
  if (contextMetricsAttempted) {
    contextCleanupDeadline = performance.now() + input.cleanupCallTimeoutMs;
    try {
      await cdp('Emulation.clearDeviceMetricsOverride', {}, true);
      let observed = await readEnvironment(true);
      while (!equal(observed, incomingEnvironment)) {
        if (contextCleanupDeadline - performance.now() <= 10)
          throw Error('Incoming observable six-scene environment not restored');
        await new Promise(resolve => setTimeout(resolve, 10));
        observed = await readEnvironment(true);
      }
      // A separate final full sample prevents a transient equal read qualifying.
      const finalEnvironment = await readEnvironment(true);
      if (!equal(finalEnvironment, incomingEnvironment))
        throw Error('Final incoming six-scene environment changed');
      result.declaredContext.afterRestorationEnvironment = finalEnvironment;
      result.declaredContext.incomingObservableEnvironmentRestored = true;
      cleanup.steps.declaredContext = {status: 'restored'};
    } catch (error) {
      cleanup.steps.declaredContext = {status: 'failed'};
      diagnosticFailure(error);
    } finally {
      contextCleanupDeadline = undefined;
    }
  }
  // Preserve failure-only console information after remote release has had
  // priority. This bounds our await, not the provider's in-flight RPC lifetime.
  if (failure && page && !terminal) {
    let timer;
    try {
      calls.push('Page.events');
      const batch = await Promise.race([
        page.events(),
        new Promise((_, reject) => {
          timer = setTimeout(() => reject(
            Error('Failure diagnostic event drain timed out'),
          ), input.cleanupCallTimeoutMs);
        }),
      ]);
      const rows = Array.isArray(batch) ? batch : batch?.events;
      if (!Array.isArray(rows)) throw Error('Actual diagnostic buffer required');
      events.push(...rows);
    } catch (error) {
      // Keep the original failure/stack and the actual release outcome.
      result.failureDiagnosticCollectionError = String(error?.stack || error);
    } finally {
      clearTimeout(timer);
    }
  }
  for (const phase of ['begin', 'end']) {
    try { trace('cleanup', phase); }
    catch (error) { diagnosticFailure(error); }
  }
  updateOutcome();
  // The completion result is published last. A failed cleanup publication
  // therefore cannot leave a healthy result at the admitted result path.
  try { await write(input.cleanupPath, {...cleanup, cleanupErrors: errors}); }
  catch (error) { diagnosticFailure(error); updateOutcome(); }
  try {
    await write(input.resultPath, {...result, cleanupErrors: errors,
      actualNativeEvents: events});
  } catch (error) {
    diagnosticFailure(error); updateOutcome();
    // Retain the later result-I/O cause when the other diagnostic path works.
    // This is a new failure snapshot, not another capture or browser attempt.
    try { await write(input.cleanupPath, {...cleanup, cleanupErrors: errors}); }
    catch (cleanupError) { diagnosticFailure(cleanupError); updateOutcome(); }
  }
}
if (failure || !cleanup.complete) process.exitCode = 1;
if (failure) console.error(String(failure?.stack || failure));
