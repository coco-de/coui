import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp, readFile, writeFile, rm} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {spawn} from 'node:child_process';
import {fileURLToPath} from 'node:url';

const worker = fileURLToPath(new URL('../../src/web/ego_docs_logical_frame_raster_worker.mjs', import.meta.url));
// Fake native wire responses test refusal/retention, not browser measurement.
async function fixture(mode) {
  const dir = await mkdtemp(join(tmpdir(), 'docs-frame-wire-'));
  let child;
  try {
    const input = {space: 1, page: 'p1', url: 'file:///normal-docs.html',
      entryKey: 'original', logicalUnitId: 'registry-scene-frame', sceneTag: 'Preview',
      timeoutMs: 2000, softDeadlineEpochMs: Date.now() + 8000, cleanupCallTimeoutMs: 500,
      cancelPath: join(dir, 'cancel'), geometryPath: join(dir, 'geometry'),
      clipsPath: join(dir, 'clips'), pngPath: join(dir, 'frame.png'),
      resultPath: join(dir, 'result'), cleanupPath: join(dir, 'cleanup'),
      request: {}, binding: '() => ({})', fonts: '() => true',
      images: '() => true', twoFrames: '() => true'};
    const path = join(dir, 'input.json');
    await writeFile(path, JSON.stringify(input));
    const bootstrap = `
const mode=${JSON.stringify(mode)};
const actualFS=await import('node:fs/promises');
const ioTargets=${JSON.stringify({trace: path + '.trace.jsonl', result: input.resultPath,
      cleanup: input.cleanupPath, nativeCalls: join(dir, 'native-calls.log')})};
let captured=false;
const facts=JSON.stringify({logicalUnitId:'registry-scene-frame',sceneTag:'Preview',
 rect:{x:10,y:20,width:100,height:40},scroll:{x:0,y:0},
 viewport:{width:1476,height:1031,dpr:2}});
const quad=[10,20,110,20,110,60,10,60];
const fakePage={events:async()=>[],cdp:async(method,p)=>{
 await actualFS.appendFile(ioTargets.nativeCalls,method+'\\n');
 if(method==='Page.navigate')return {};
 if(method==='Runtime.evaluate')return p.returnByValue===false
   ?{result:{type:'object',objectId:'held-binding'}}:{result:{value:true}};
 if(method==='Runtime.callFunctionOn'){
  if(p.functionDeclaration.includes('this.root'))return {result:{type:'object',subtype:'node',objectId:'actual-frame'}};
  if(captured&&['foreign-after-png','source-and-trace-io'].includes(mode))return {exceptionDetails:{text:'ACTUAL_SOURCE_OWNER_REPLACED'}};
  if(captured&&mode==='takeover-after-png')throw Object.assign(Error('taken over'),{code:'EGO_USER_TAKEOVER'});
  return {result:{type:'string',value:facts}};
 }
 if(method==='DOM.getBoxModel'){
  if(p.objectId!=='actual-frame')throw Error('WRONG_REMOTE_OWNER');
  return {model:{border:captured&&mode==='moved-after-png'?quad.map(v=>v+1):quad}};
 }
 if(method==='Page.captureScreenshot'){
  if(JSON.stringify(p.clip)!==JSON.stringify({x:10,y:20,width:100,height:40,scale:1}))throw Error('WRONG_ORIGINAL_CLIP');
  captured=true;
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
    const exited = new Promise(resolve => child.once('exit', resolve));
    const end = Date.now() + 4000;
    let geometry;
    while (Date.now() < end) {
      try { geometry = JSON.parse(await readFile(input.geometryPath, 'utf8')); break; }
      catch (error) { if (error.code !== 'ENOENT') throw error; }
      await new Promise(resolve => setTimeout(resolve, 5));
    }
    assert(geometry, stderr);
    assert.deepEqual(geometry.boxes.root.borderQuad, [10, 20, 110, 20, 110, 60, 10, 60]);
    await writeFile(input.clipsPath, JSON.stringify({root: {x: 10, y: 20, width: 100, height: 40, scale: 1}}));
    const code = await exited;
    const readJSON = async path => {
      try { return {value: JSON.parse(await readFile(path, 'utf8')), error: null}; }
      catch (error) {
        if (error.code !== 'EISDIR') throw error;
        return {value: null, error: error.code};
      }
    };
    const result = await readJSON(input.resultPath);
    const cleanup = await readJSON(input.cleanupPath);
    return {code, result: result.value, cleanup: cleanup.value,
      resultReadError: result.error, cleanupReadError: cleanup.error, stderr,
      nativeCalls: (await readFile(join(dir, 'native-calls.log'), 'utf8')).trim().split('\n'),
      png: await readFile(input.pngPath)};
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
