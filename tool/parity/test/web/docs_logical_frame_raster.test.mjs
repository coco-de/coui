import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp, readFile, writeFile, rename, rm} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {spawn} from 'node:child_process';
import {fileURLToPath} from 'node:url';

const worker = fileURLToPath(new URL('../../src/web/ego_docs_logical_frame_raster_worker.mjs', import.meta.url));
// Fake native wire responses test refusal/retention, not browser measurement.
async function fixture(mode) {
  const dir = await mkdtemp(join(tmpdir(), 'docs-frame-wire-'));
  let child;
  const contextMode = mode.startsWith('context-');
  const profile = {
    schemaVersion: 1, profile: 'original-normal-six-scene-context-v1',
    view: {logicalWidth: 800, logicalHeight: 1200, devicePixelRatio: 1},
    rasterPixelsPerLogicalPixel: 1, localeTag: 'ko',
    localeScope: 'frame-host-only-not-navigator-or-used-paragraph', direction: 'ltr',
    textScalingPolicy: 'existing-normal-host-no-extra-override',
    animationPolicy: 'existing-per-route-policy-unchanged',
  };
  const contextWidth = mode === 'context-wrong-png-density' ? 2 : 1;
  const expectedQuad = contextMode
    ? [10, 20, 10 + contextWidth, 20, 10 + contextWidth, 21, 10, 21]
    : [10, 20, 110, 20, 110, 60, 10, 60];
  const expectedClip = {x: 10, y: 20, width: contextMode ? contextWidth : 100,
    height: contextMode ? 1 : 40, scale: 1};
  try {
    const input = {space: 1, page: 'p1', url: 'file:///normal-docs.html',
      entryKey: 'original', logicalUnitId: 'registry-scene-frame', sceneTag: 'Preview',
      timeoutMs: 2000, softDeadlineEpochMs: Date.now() + 8000, cleanupCallTimeoutMs: 500,
      cancelPath: join(dir, 'cancel'), geometryPath: join(dir, 'geometry'),
      clipsPath: join(dir, 'clips'), pngPath: join(dir, 'frame.png'),
      resultPath: join(dir, 'result'), cleanupPath: join(dir, 'cleanup'),
      request: {}, binding: '() => ({})', fonts: '() => true',
      images: '() => true', twoFrames: '() => true',
      ...(contextMode ? {sceneFrameContext: profile} : {})};
    if (mode === 'context-foreign-profile')
      input.sceneFrameContext = {...profile, localeTag: 'en-GB'};
    if (mode === 'context-malformed-profile') input.sceneFrameContext = false;
    const path = join(dir, 'input.json');
    await writeFile(path, JSON.stringify(input));
    const bootstrap = `
const mode=${JSON.stringify(mode)};
const contextMode=${JSON.stringify(contextMode)};
const profile=${JSON.stringify(profile)};
const expectedClip=${JSON.stringify(expectedClip)};
const actualFS=await import('node:fs/promises');
const ioTargets=${JSON.stringify({trace: path + '.trace.jsonl', result: input.resultPath,
      cleanup: input.cleanupPath, nativeCalls: join(dir, 'native-calls.log')})};
let captured=false, restored=false, restoredReads=0;
const fixtureIncomingEnvironment={width:1476,height:1031,
 outerWidth:1728,outerHeight:1084,dpr:2,offline:false,
 mobile:false,touchPoints:0,screen:{width:1728,height:1117,availWidth:1728,
 availHeight:1000,colorDepth:24,pixelDepth:24,
 orientation:'landscape-primary',angle:0},
 visual:{width:1476,height:1031,scale:1,offsetLeft:0,offsetTop:0}};
let environment=structuredClone(fixtureIncomingEnvironment);
const facts=JSON.stringify({logicalUnitId:'registry-scene-frame',sceneTag:'Preview',
 rect:{x:10,y:20,width:expectedClip.width,height:expectedClip.height},
 scroll:{x:0,y:0},viewport:contextMode?{width:800,height:1200,dpr:1}:
 {width:1476,height:1031,dpr:2},
 ...(contextMode?{declaredContext:{profile,
 documentLanguage:mode==='context-foreign-language'?'en-GB':'ko',
 direction:'ltr',visual:{width:800,height:1200,scale:1,offsetLeft:0,offsetTop:0},
 usedParagraphLocaleOrScalerProved:false,
 existingAnimationAndTextScalingPoliciesUnchanged:true}}:{})});
const quad=${JSON.stringify(expectedQuad)};
const fakePage={events:async()=>[],cdp:async(method,p)=>{
 await actualFS.appendFile(ioTargets.nativeCalls,method+'\\n');
 if(method==='Emulation.setDeviceMetricsOverride'){
  if(!contextMode)throw Error('UNDECLARED_METRICS_MUTATION');
  if(mode!=='context-ignored-metrics')environment={...fixtureIncomingEnvironment,
   width:p.width,height:p.height,dpr:p.deviceScaleFactor,
   visual:{...fixtureIncomingEnvironment.visual,width:p.width,height:p.height}};
  return {};
 }
 if(method==='Emulation.clearDeviceMetricsOverride'){
  if(['context-restore-failure','context-source-and-restore-failure'].includes(mode))
   throw Error('ACTUAL_RESTORE_REFUSED');
  restored=true;environment=structuredClone(fixtureIncomingEnvironment);return {};
 }
 if(method==='Page.navigate')return {};
 if(method==='Runtime.evaluate'){
  if(p.expression.includes('navigator.userAgentData')){
   if(mode==='context-final-restoration-drift'&&restored&&++restoredReads>=2)
    environment={...environment,dpr:3};
   if(mode==='context-outer-only-restoration-drift'&&restored)
    environment={...environment,outerHeight:fixtureIncomingEnvironment.outerHeight+1};
   return {result:{value:structuredClone(environment)}};
  }
  return p.returnByValue===false?{result:{type:'object',objectId:'held-binding'}}:
   {result:{value:true}};
 }
 if(method==='Runtime.callFunctionOn'){
  if(p.functionDeclaration.includes('this.root'))return {result:{type:'object',subtype:'node',objectId:'actual-frame'}};
  if(captured&&['foreign-after-png','source-and-trace-io','context-source-and-restore-failure'].includes(mode))return {exceptionDetails:{text:'ACTUAL_SOURCE_OWNER_REPLACED'}};
  if(captured&&mode==='takeover-after-png')throw Object.assign(Error('taken over'),{code:'EGO_USER_TAKEOVER'});
  return {result:{type:'string',value:facts}};
 }
 if(method==='DOM.getBoxModel'){
  if(p.objectId!=='actual-frame')throw Error('WRONG_REMOTE_OWNER');
  return {model:{border:captured&&mode==='moved-after-png'?quad.map(v=>v+1):quad}};
 }
 if(method==='Page.captureScreenshot'){
  if(JSON.stringify(p.clip)!==JSON.stringify(expectedClip))throw Error('WRONG_ORIGINAL_CLIP');
  captured=true;
  if(mode==='context-mutated-dpr-after-png')environment={...environment,dpr:2};
  if(['trace-io-after-png','source-and-trace-io'].includes(mode)){
   await actualFS.unlink(ioTargets.trace);
   await actualFS.mkdir(ioTargets.trace);
  }
  if(mode==='result-io-after-png')await actualFS.mkdir(ioTargets.result);
  if(mode==='cleanup-io-after-png')await actualFS.mkdir(ioTargets.cleanup);
  return {data:'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aJ1cAAAAASUVORK5CYII='};
 }
 if(method==='Runtime.releaseObjectGroup')return {};
 throw Error('UNEXPECTED_NATIVE_MUTATION:'+method);
}};
globalThis.taskSpace=async()=>({ownership:'agent',page:()=>fakePage});
`;
    await writeFile(join(dir, 'worker.mjs'), bootstrap +
      (await readFile(worker, 'utf8')).replaceAll('__INSTRUCTIONS__', JSON.stringify(path)));
    child = spawn(process.execPath, [join(dir, 'worker.mjs')], {stdio: ['ignore', 'pipe', 'pipe']});
    let stderr = '';
    child.stderr.on('data', data => {stderr += data;});
    let didExit = false;
    const exited = new Promise(resolve => child.once('exit', code => {
      didExit = true; resolve(code);
    }));
    const end = Date.now() + 4000;
    let geometry;
    while (Date.now() < end && !didExit) {
      try { geometry = JSON.parse(await readFile(input.geometryPath, 'utf8')); break; }
      catch (error) { if (error.code !== 'ENOENT') throw error; }
      await new Promise(resolve => setTimeout(resolve, 5));
    }
    if (geometry) {
      assert.deepEqual(geometry.boxes.root.borderQuad, expectedQuad);
      await writeFile(input.clipsPath + '.tmp', JSON.stringify({root: expectedClip}));
      await rename(input.clipsPath + '.tmp', input.clipsPath);
    } else {
      assert(contextMode, stderr);
      assert(didExit, 'The context wire must fail within its own bounded wait');
    }
    const code = await exited;
    const readJSON = async path => {
      try { return {value: JSON.parse(await readFile(path, 'utf8')), error: null}; }
      catch (error) {
        if (!['EISDIR', 'ENOENT'].includes(error.code)) throw error;
        return {value: null, error: error.code};
      }
    };
    const result = await readJSON(input.resultPath);
    const cleanup = await readJSON(input.cleanupPath);
    const optionalRead = async path => {
      try { return await readFile(path); }
      catch (error) { if (error.code !== 'ENOENT') throw error; return null; }
    };
    const callBytes = await optionalRead(join(dir, 'native-calls.log'));
    return {code, result: result.value, cleanup: cleanup.value,
      resultReadError: result.error, cleanupReadError: cleanup.error, stderr,
      nativeCalls: callBytes ? callBytes.toString().trim().split('\n') : [],
      png: await optionalRead(input.pngPath)};
  } finally {
    if (child && child.exitCode === null) child.kill('SIGTERM');
    await rm(dir, {recursive: true, force: true});
  }
}

test('original bound node reaches original PNG without device/CSS mutation', async () => {
  const value = await fixture('current');
  assert.equal(value.code, 0);
  assert.equal(value.result.captureComplete, true);
  assert.equal(value.result.before.viewport.dpr, 2);
  assert.equal(value.result.originalPNG.pixelWidth, 1); // Actual fake-wire bytes; never resized.
  assert.equal(value.result.sharedFrameProved, false);
  assert.equal(value.result.pairEligible, false);
  assert(value.cleanup.nativeCalls.includes('Page.captureScreenshot'));
  assert(!value.cleanup.nativeCalls.some(m => /Emulation|Fetch|Network/.test(m)));
});

for (const mode of ['foreign-after-png', 'moved-after-png', 'takeover-after-png']) {
  test(`${mode} retains raw PNG and refuses completion`, async () => {
    const value = await fixture(mode);
    assert.equal(value.code, 1);
    assert.equal(value.result.captureComplete, false);
    assert(value.png.length > 24);
    assert.equal(value.result.originalPNG.bytes, value.png.length);
    if (mode === 'takeover-after-png') {
      assert.equal(value.cleanup.complete, false);
      assert(!value.cleanup.nativeCalls.includes('Runtime.releaseObjectGroup'));
    }
  });
}

test('real trace EISDIR after lease and screenshot cannot prevent release', async () => {
  const value = await fixture('trace-io-after-png');
  assert.equal(value.code, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Page.captureScreenshot').length, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Runtime.releaseObjectGroup').length, 1);
  assert(value.png.length > 24);
  assert.equal(value.result.originalPNG.bytes, value.png.length);
  assert.equal(value.result.captureComplete, false);
  assert.match(value.result.failure, /EISDIR/);
  assert.equal(value.cleanup.complete, false);
  assert(value.cleanup.cleanupErrors.some(error => /EISDIR/.test(error)));
});

test('original source error survives later real cleanup trace EISDIR', async () => {
  const value = await fixture('source-and-trace-io');
  assert.equal(value.code, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Page.captureScreenshot').length, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Runtime.releaseObjectGroup').length, 1);
  assert(value.png.length > 24);
  assert.equal(value.result.captureComplete, false);
  assert.match(value.result.failure, /ACTUAL_SOURCE_OWNER_REPLACED/);
  assert.doesNotMatch(value.result.failure, /EISDIR/);
  assert.equal(value.cleanup.failure, value.result.failure);
  assert(value.cleanup.cleanupErrors.some(error => /EISDIR/.test(error)));
});

test('real result-publication EISDIR retains raw PNG and failed cleanup snapshot', async () => {
  const value = await fixture('result-io-after-png');
  assert.equal(value.code, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Page.captureScreenshot').length, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Runtime.releaseObjectGroup').length, 1);
  assert(value.png.length > 24);
  assert.equal(value.result, null);
  assert.equal(value.resultReadError, 'EISDIR');
  assert.equal(value.cleanup.complete, false);
  assert.match(value.cleanup.failure, /EISDIR/);
  assert.match(value.stderr, /EISDIR/);
});

test('real cleanup-publication EISDIR cannot publish a healthy capture', async () => {
  const value = await fixture('cleanup-io-after-png');
  assert.equal(value.code, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Page.captureScreenshot').length, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Runtime.releaseObjectGroup').length, 1);
  assert(value.png.length > 24);
  assert.equal(value.cleanup, null);
  assert.equal(value.cleanupReadError, 'EISDIR');
  assert.equal(value.result.captureComplete, false);
  assert.match(value.result.failure, /EISDIR/);
  assert(value.result.cleanupErrors.some(error => /EISDIR/.test(error)));
});


// Wire/refusal controls only. These do not prove browser environment behavior.
test('declared context wire applies once, releases, and restores incoming raw', async () => {
  const value = await fixture('context-current');
  assert.equal(value.code, 0, JSON.stringify({failure: value.result?.failure,
    cleanupErrors: value.result?.cleanupErrors, stderr: value.stderr}));
  assert.equal(value.result.captureComplete, true);
  assert.equal(value.result.metricsOrCSSMutation, true);
  assert.equal(value.cleanup.metricsNeverSet, false);
  const context = value.result.declaredContext;
  assert.equal(context.profileConsumed, true);
  assert.equal(context.incomingObservableEnvironmentRestored, true);
  assert.equal(context.hiddenOverrideIdentityProved, false);
  assert.deepEqual(context.afterRestorationEnvironment, context.incomingEnvironment);
  assert.equal(value.nativeCalls.filter(m => m === 'Emulation.setDeviceMetricsOverride').length, 1);
  assert.equal(value.nativeCalls.filter(m => m === 'Emulation.clearDeviceMetricsOverride').length, 1);
  assert(value.nativeCalls.indexOf('Runtime.releaseObjectGroup') <
    value.nativeCalls.indexOf('Emulation.clearDeviceMetricsOverride'));
  assert.equal(value.result.originalPNG.pixelWidth, 1);
  assert.equal(value.result.pairEligible, false);
});

for (const mode of ['context-foreign-profile', 'context-malformed-profile',
  'context-ignored-metrics',
  'context-foreign-language']) {
  test(`${mode} refuses a healthy context before screenshot`, async () => {
    const value = await fixture(mode);
    assert.equal(value.code, 1);
    assert.equal(value.result.captureComplete, false);
    assert(!value.nativeCalls.includes('Page.captureScreenshot'));
    if (['context-foreign-profile', 'context-malformed-profile'].includes(mode)) {
      assert.equal(value.nativeCalls.length, 0);
    } else {
      assert(value.nativeCalls.includes('Runtime.releaseObjectGroup'));
      assert(value.nativeCalls.includes('Emulation.clearDeviceMetricsOverride'));
    }
  });
}

for (const mode of ['context-mutated-dpr-after-png', 'context-wrong-png-density',
  'context-restore-failure',
  'context-final-restoration-drift', 'context-source-and-restore-failure',
  'context-outer-only-restoration-drift']) {
  test(`${mode} retains original PNG but never final success`, async () => {
    const value = await fixture(mode);
    assert.equal(value.code, 1);
    assert.equal(value.result.captureComplete, false);
    assert(value.png.length > 24);
    assert.equal(value.result.originalPNG.bytes, value.png.length);
    assert.equal(value.nativeCalls.filter(m => m === 'Page.captureScreenshot').length, 1);
    assert(value.nativeCalls.includes('Runtime.releaseObjectGroup'));
    if (mode === 'context-source-and-restore-failure') {
      assert.match(value.result.failure, /ACTUAL_SOURCE_OWNER_REPLACED/);
      assert.doesNotMatch(value.result.failure, /ACTUAL_RESTORE_REFUSED/);
      assert(value.cleanup.cleanupErrors.some(error => /ACTUAL_RESTORE_REFUSED/.test(error)));
    }
    if (mode === 'context-outer-only-restoration-drift') {
      assert.match(value.result.failure, /restor(?:ation|ed)/i);
      assert.equal(value.result.declaredContext.incomingEnvironment.outerHeight, 1084);
      assert(!value.nativeCalls.some(method => /VisibleSize|WindowBounds/.test(method)));
    }
    if (mode.includes('restore') || mode.includes('restoration')) {
      assert.equal(value.result.declaredContext.incomingObservableEnvironmentRestored, false);
    }
  });
}
