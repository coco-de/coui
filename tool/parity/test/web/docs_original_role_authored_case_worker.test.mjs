import test from 'node:test';
import assert from 'node:assert/strict';
import {createHash, randomUUID} from 'node:crypto';
import * as fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
import {execFile} from 'node:child_process';
import {promisify} from 'node:util';
import {runInNewContext} from 'node:vm';
import {createWebDocsOriginalRoleAuthoredCaseOriginRun,
  createWebDocsOriginalRoleSourceOriginRun} from '../../src/web/ego_docs_source_origin_worker.mjs';
import {originalRoleValueSha256} from '../../src/source/docs_live_source_root_journal.mjs';

// Actual manifest/model data + real FS + mock CDP. No mounted/read/live authority.
// File caps are the existing successful canonical Y Root setup, chosen before
// acquisition. The independent source DTO/wire 16MiB guard is unchanged.
const limits = {maxFileBytes: 134217728, maxJSONDepth: 64, maxJSONNodes: 4000000};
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
let generated;
async function data() {
  generated ??= promisify(execFile)(process.env.PARITY_DART || 'dart',
    ['--packages=.dart_tool/package_config.json',
      fileURLToPath(new URL('./docs_original_role_authored_case_worker_fixture.dart', import.meta.url))],
    {cwd:fileURLToPath(new URL('../../../../',import.meta.url)),
      maxBuffer:limits.maxFileBytes, timeout:600000, killSignal:'SIGTERM'})
    .then(result => JSON.parse(result.stdout));
  return generated;
}
async function fixture(t) {
 const model=await data();
 assert.equal(model.cases.length,90); assert.equal(model.manifest.entries.length,20430);
 assert.equal(model.roster.reduce((n,row)=>n+row.roles.length,0),140);
 const root=await fs.mkdtemp(path.join(os.tmpdir(),'coui-authored-worker-'));
 const owner=await fs.lstat(root);
 t.after(async()=>{const current=await fs.lstat(root);assert.equal(current.dev,owner.dev);
   assert.equal(current.ino,owner.ino);await fs.rm(root,{recursive:true});});
 const source=path.join(root,'source');await fs.mkdir(source);
 async function write(name,value){const bytes=Buffer.from(JSON.stringify(value));
  const target=path.join(root,name);await fs.writeFile(target,bytes,{flag:'wx',mode:0o600});
  return {path:target,sha256:sha(bytes),bytes:bytes.length,mode:'0o600'};}
 const manifestRef=await write('manifest.json',model.manifest);
 const caseBookRef=await write('cases.json',model.cases);
 const authoredCaseBookRef=await write('authored.json',model.book);
 const run={runId:model.runId,sourceHead:'a'.repeat(40),sourceTree:'b'.repeat(40),profile,
   manifestSha256:manifestRef.sha256,caseBookSha256:caseBookRef.sha256};
 const options={rootJournalOptions:{outputDirectory:path.join(root,'journal'),protectedPaths:[source],
  manifestRef,caseBookRef,run,roster:model.roster,limits},proofOutputDirectory:path.join(root,'origins'),
  authoredCaseBookRef};
 return {root,data:model,run,roster:model.roster,options};
}
class AuthoredGroupStandIn {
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
    this.commandMethod = () => {}; this.proofMethod = () => {};
    this.caseMethod = () => {}; this.currentMethod = () => {};
    this.project = value => value; this.caseLiteral = JSON.stringify(f.data.complete);
    this.currentLiteral = null; this.extraCapsule = false;
    this.authoredProfile = true;
    this.slowCaseMilliseconds = 0;
    this.transportCalls = [];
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
    this.sources=structuredClone(this.f.data.acceptedSources);
    for(const row of this.sources.roles) row.status=row.history.status='pending';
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
  async cdp(method, parameters = {}, options) {
    this.transportCalls.push({method, objectId:parameters.objectId,
      argumentCount:arguments.length, timeout:options?.timeout});
    if (options !== undefined) {
      assert.deepEqual(Object.keys(options), ['timeout']);
      assert.ok(Number.isSafeInteger(options.timeout) && options.timeout > 0 &&
        options.timeout <= 60000, 'CDP invocation budget must be finite and bounded');
    }
    const caseCall = parameters.objectId === 'group-case' ||
      parameters.objectId === 'group-case-current';
    const budget = options?.timeout ?? 15000;
    if (caseCall && this.slowCaseMilliseconds > budget) {
      throw new Error(`CDP request timed out after ${budget}ms`);
    }
    if (method === 'Runtime.enable') return {};
    if (method === 'Runtime.releaseObjectGroup') { this.trace.push('release'); return {}; }
    if (method === 'Page.getFrameTree') return {frameTree: {frame: {
      id: 'normal-frame', url: 'https://example.test/original', urlFragment: '#role-group'}}};
    if (method === 'Runtime.evaluate') {
      assert.ok(parameters.expression.includes(this.authoredProfile
        ? '__COUI_DOCS_ORIGINAL_ROLE_AUTHORED_CASE_BOOTSTRAP_V1__'
        : '__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_BOOTSTRAP_V2__'));
      this.trace.push('bootstrap-before-factory');
      return {result: {type: 'object', objectId: 'group-capsule'}};
    }
    assert.equal(method, 'Runtime.callFunctionOn');
    if (parameters.objectId === 'group-capsule') {
      if(parameters.arguments?.length) return this.command(parameters.arguments[0].value);
      assert.equal(this.factoryCalls, 0);
      const capsule = Object.freeze({command: this.commandMethod,
        queryOriginProof: this.proofMethod,
        ...(this.authoredProfile ? {queryAuthoredCase:this.caseMethod,
          requireAuthoredCaseCurrent:this.currentMethod} : {}),
        ...(this.extraCapsule ? {captureSelectedRootRaster: () => {}} : {})});
      const actual = runInNewContext(`(${parameters.functionDeclaration})`).call(capsule);
      const name = ['command', 'queryOriginProof', 'queryAuthoredCase',
        'requireAuthoredCaseCurrent'].find(key => capsule[key] === actual);
      assert.ok(name); this.trace.push(`retain-${name}-before-factory`);
      return {result: {type: 'function', objectId: {command:'group-command',
        queryOriginProof:'group-proof',queryAuthoredCase:'group-case',
        requireAuthoredCaseCurrent:'group-case-current'}[name]}};
    }
    if (parameters.objectId === 'group-case' || parameters.objectId === 'group-case-current') {
      assert.equal(parameters.arguments.length, 0);
      this.trace.push(parameters.objectId === 'group-case' ? 'query-case' : 'current-case');
      return {result:{type:'string', value:parameters.objectId === 'group-case' ?
        this.caseLiteral : this.currentLiteral ?? this.caseLiteral}};
    }
    if (parameters.objectId === 'group-command') return this.command(parameters.arguments[0].value);
    if (parameters.objectId === 'group-raw') return {result: {type: 'string', value: this.raw}};
    assert.equal(parameters.objectId, 'group-proof'); this.trace.push('query-proof');
    return {result: {type: 'string', value: JSON.stringify(this.projection())}};
  }
}

async function acquire(t, configure = () => {}) {
 const f=await fixture(t); const run=await createWebDocsOriginalRoleAuthoredCaseOriginRun(f.options);
 const page=new AuthoredGroupStandIn(f);configure(page);
 const channel=await run.acquireCase({task:page.task(),page,expectedURL:page.url,
  originalKey:f.roster[0].originalKey,slot:0});return {...f,run,page,channel};
}
async function origin(t, configure) {
 const f=await acquire(t,configure);await f.channel.open();await f.channel.startGroupAndRetainRaw();
 await f.channel.acceptGroup();await f.channel.persistAccepted();
 await f.channel.queryOriginAndPersistProof();return f;
}

test('same canonical channel retains4 prefactory functions and durable ordered authored sequence', async t=>{
 const f=await origin(t);
 assert.deepEqual(f.page.trace.slice(0,5),['bootstrap-before-factory',
 'retain-command-before-factory','retain-queryOriginProof-before-factory',
 'retain-queryAuthoredCase-before-factory','retain-requireAuthoredCaseCurrent-before-factory']);
 const source=f.channel.history().control;
 const pending=JSON.parse(await fs.readFile(source.rawRef.path));
 assert.ok(pending.roles.every(row=>row.status==='pending'));
 const accepted=JSON.parse(await fs.readFile(source.durableAcceptanceRef.path));
 assert.ok(accepted.acceptedSources.roles.every(row=>row.status==='accepted'));
 const proof=await f.channel.queryAuthoredCaseAndPersist();
 const stored=JSON.parse(await fs.readFile(proof.path));
 assert.deepEqual(stored.acceptedSourceRef,source.durableAcceptanceRef);
 assert.deepEqual(stored.projection.roles.map(row=>row.status),Array(6).fill('completed'));
 assert.equal(await fs.readFile(stored.rawProjectionRef.path,'utf8'),f.page.caseLiteral);
 const current=await f.channel.requireAuthoredCaseCurrent();
 assert.equal(await fs.readFile(current.path,'utf8'),f.page.caseLiteral);
 await f.channel.finishGroup();await f.channel.close();
 assert.equal(f.channel.complete,true);assert.equal(f.page.factoryCalls,1);
 assert.ok(f.page.trace.indexOf('normal-unmount')<f.page.trace.indexOf('release'));
 assert.equal(f.channel.authoredCaseHistory().completeLocalAuthoredSequence,true);
 assert.equal('authoredCaseLiteral' in f.channel.history(),false);
 for(const name of names)assert.equal(stored[name],false);
});

test('partial authored query persists whole raw completed prefix before refusing proof',async t=>{
 const f=await origin(t,page=>{page.caseLiteral=JSON.stringify(page.f.data.partial);});
 await assert.rejects(f.channel.queryAuthoredCaseAndPersist(),/complete ordered raw prefix retained/);
 const h=f.channel.authoredCaseHistory();assert.equal(h.proofRef,null);
 const raw=await fs.readFile(h.rawProjectionRef.path,'utf8');assert.equal(raw,f.page.caseLiteral);
 const parsed=JSON.parse(raw);assert.equal(parsed.roles.length,6);
 assert.deepEqual(parsed.roles.map(row=>row.status),['completed','completed','failed',
 'not-attempted','not-attempted','not-attempted']);
 assert.ok(parsed.roles[2].projectionLiteral);assert.equal(h.successfulCurrentRefs.length,0);
 await assert.rejects(f.channel.close());assert.equal(f.channel.complete,false);
 assert.equal(f.page.trace.at(-1),'release');
});

test('changed authored current bytes retain first query and failed raw attempt',async t=>{
 const f=await origin(t);await f.channel.queryAuthoredCaseAndPersist();
 const query=f.channel.authoredCaseHistory();f.page.currentLiteral=f.page.caseLiteral+'\n';
 await assert.rejects(f.channel.requireAuthoredCaseCurrent(),/literal changed after query/);
 const h=f.channel.authoredCaseHistory();assert.equal(h.retainedQueryLiteral,query.retainedQueryLiteral);
 assert.deepEqual(h.rawProjectionRef,query.rawProjectionRef);assert.deepEqual(h.proofRef,query.proofRef);
 assert.equal(h.currentAttemptRefs.length,1);assert.equal(h.successfulCurrentRefs.length,0);
 assert.equal(await fs.readFile(h.currentAttemptRefs[0].path,'utf8'),f.page.currentLiteral);
 await assert.rejects(f.channel.close());assert.equal(f.page.trace.at(-1),'release');
});

test('changed pinned book refuses acquisition before capsule or factory',async t=>{
 const f=await fixture(t);const run=await createWebDocsOriginalRoleAuthoredCaseOriginRun(f.options);
 const page=new AuthoredGroupStandIn(f);await fs.appendFile(f.options.authoredCaseBookRef.path,'\n');
 await assert.rejects(run.acquireCase({task:page.task(),page,expectedURL:page.url,
 originalKey:f.roster[0].originalKey,slot:0}));
 assert.equal(page.factoryCalls,0);assert.deepEqual(page.trace,[]);
 assert.equal(run.history().acquiredCases,0);assert.ok(run.history().acquisitionFailure);
});

test('authored close without explicit case flow fails while normal cleanup releases',async t=>{
 const f=await origin(t);await assert.rejects(f.channel.close(),/outer close incomplete/);
 assert.equal(f.channel.complete,false);assert.equal(f.page.trace.at(-1),'release');
 assert.ok(f.page.trace.includes('normal-unmount'));
 assert.equal(f.channel.authoredCaseHistory().proofRef,null);
});

test('source-v2 rejects book extras and authored capsule rejects a raster facade before factory',async t=>{
 const f=await fixture(t);
 await assert.rejects(createWebDocsOriginalRoleSourceOriginRun(f.options),/Closed Root origin run setup/);
 const run=await createWebDocsOriginalRoleAuthoredCaseOriginRun(f.options);
 const page=new AuthoredGroupStandIn(f);page.extraCapsule=true;
 await assert.rejects(run.acquireCase({task:page.task(),page,expectedURL:page.url,
 originalKey:f.roster[0].originalKey,slot:0}));
 assert.equal(page.factoryCalls,0);assert.ok(page.trace.includes('close'));
 assert.equal(page.trace.at(-1),'release');
});

test('authored original-role mode deliberately rejects body raster calls',async t=>{
 const f=await origin(t);
 await assert.rejects(f.channel.captureSelectedRootRaster(),error=>
 !(error instanceof TypeError)&&/requires|role|body|fixed/i.test(error.message));
 assert.equal(f.page.trace.includes('capture'),false);
 await assert.rejects(f.channel.close());assert.equal(f.page.trace.at(-1),'release');
});

test('authored retained case calls outlive default transport timeout with finite budget', async t => {
  // Model the actual Page.cdp contract without sleeping: this known operation
  // takes20s, exceeds the native15s default, and fits the selected finite60s.
  const f = await origin(t, page => { page.slowCaseMilliseconds = 20000; });
  try {
    await f.channel.queryAuthoredCaseAndPersist();
    await f.channel.requireAuthoredCaseCurrent();
    await f.channel.finishGroup();
    await f.channel.close();
    assert.equal(f.channel.complete, true);
    const known = new Set(['group-command', 'group-proof', 'group-case', 'group-case-current']);
    const calls = f.page.transportCalls.filter(call => known.has(call.objectId));
    assert.ok(calls.some(call => call.objectId === 'group-case'));
    assert.ok(calls.some(call => call.objectId === 'group-case-current'));
    assert.ok(calls.every(call => call.argumentCount === 3 && call.timeout === 60000));
    assert.ok(f.page.transportCalls.filter(call => call.objectId === 'group-raw')
      .every(call => call.argumentCount === 2 && call.timeout === undefined));
  } finally {
    if (!f.channel.complete) await f.channel.close().catch(() => {});
  }
});

test('legacy source-only profile retains exact two-argument CDP invocation contract', async t => {
  const f = await fixture(t);
  const {authoredCaseBookRef, ...options} = f.options;
  const run = await createWebDocsOriginalRoleSourceOriginRun(options);
  const page = new AuthoredGroupStandIn(f);
  page.authoredProfile = false;
  const channel = await run.acquireCase({task:page.task(), page, expectedURL:page.url,
    originalKey:f.roster[0].originalKey, slot:0});
  try {
    await channel.open(); await channel.startGroupAndRetainRaw();
    await channel.acceptGroup(); await channel.persistAccepted();
    await channel.queryOriginAndPersistProof(); await channel.requireCurrent();
    await channel.finishGroup(); await channel.close();
    assert.equal(channel.complete, true);
    assert.equal(channel.authoredCaseHistory(), null);
    const calls = page.transportCalls.filter(call =>
      ['group-command', 'group-proof'].includes(call.objectId));
    assert.ok(calls.length > 0);
    assert.ok(calls.every(call => call.argumentCount === 2 && call.timeout === undefined));
    assert.ok(!page.transportCalls.some(call =>
      ['group-case', 'group-case-current'].includes(call.objectId)));
  } finally {
    if (!channel.complete) await channel.close().catch(() => {});
  }
});
