const protocols = Object.freeze({
  frameContext: Object.freeze({
    instructions: 'ego-docs-frame-context-instructions-v1',
    module: 'docs_frame_context_packet_io.mjs',
    writer: 'createFrameContextPacketWriter', error: 'FrameContextPacketIOError',
    event: 'coui-docs-frame-context-companion-v1-read',
    decodeRequest: 'docs-frame-context-decode-request-v1',
    decodeResponse: 'docs-frame-context-decode-response-v1',
    decodeError: 'docs-frame-context-decode-response-error-v1',
    result: 'ego-docs-frame-context-worker-result-v1',
  }),
  variantRowSurface: Object.freeze({
    instructions: 'ego-docs-variant-row-surface-instructions-v1',
    module: 'docs_variant_row_surface_packet_io.mjs',
    writer: 'createVariantRowSurfacePacketWriter', error: 'VariantRowSurfacePacketIOError',
    event: 'coui-docs-original-variant-row-selected-surface-v1-read',
    decodeRequest: 'docs-variant-row-surface-decode-request-v1',
    decodeResponse: 'docs-variant-row-surface-decode-response-v1',
    decodeError: 'docs-variant-row-surface-decode-response-error-v1',
    result: 'ego-docs-variant-row-surface-worker-result-v1',
  }),
});

export async function runDocsSurfacePacketWorker(instructionsPath, protocolName, sdk) {
const protocol = Object.hasOwn(protocols, protocolName) ? protocols[protocolName] : null;
if (!protocol || typeof sdk?.taskSpace !== 'function') throw new Error('EXPLICIT_PACKET_PROTOCOL_REQUIRED');
const { taskSpace } = sdk;
const fs = await import('node:fs/promises');
const {createHash} = await import('node:crypto');
const journalFS = await import('node:fs');
const journalPath = instructionsPath + '.trace.jsonl';
const journalOperations = new Set(['worker','instructions','other','taskSpace','Page.events','Runtime.evaluate','Runtime.releaseObject','DOM.getBoxModel','Page.captureScreenshot','Page.navigate','Page.snapshot','Emulation.setDeviceMetricsOverride','Emulation.clearDeviceMetricsOverride','Emulation.setVisibleSize','Fetch.enable','Fetch.disable','Fetch.fulfillRequest','Network.emulateNetworkConditions','geometry','clips','result','context-read','context-source-read','frame-read','frame-geometry','frame-clips','frame-result','cleanup']);
const journalCodes = new Set(['CAPTURE_CANCELLED','EGO_CDP_REQUEST_TIMEOUT','EGO_PAGE_NOT_AGENT_OWNED','EGO_SPACE_NOT_AGENT_OWNED','EGO_TASK_SPACE_NOT_FOUND','EGO_USER_TAKEOVER','EACCES','EPERM','ENOENT','EIO','ENOSPC','EROFS','EISDIR','EMFILE','EINVAL']);
let journalSequence=0,journalWriteFailed=false;
// Synchronous append keeps overlapping evaluate/event-pump records distinct.
// Writes survive worker exit, not power loss; no fsync in the polling loop.
// Diagnostics never queue native calls or determine capture/cleanup success.
const journal = (operation,phase,error) => {
  let fd;
  try {
    const errorCode=error ? (journalCodes.has(error.code)?error.code:'OTHER') : null;
    const row={sequence:++journalSequence,operation:journalOperations.has(operation)?operation:'other',phase,errorCode};
    fd=journalFS.openSync(journalPath,'a',0o600);
    journalFS.writeSync(fd,JSON.stringify(row)+'\n');
  } catch {journalWriteFailed=true;}
  finally {if(fd!==undefined)try{journalFS.closeSync(fd);}catch{journalWriteFailed=true;}}
};
journal('worker','entry');
journal('instructions','begin');
let input;
try {input=JSON.parse(await fs.readFile(instructionsPath, 'utf8'));journal('instructions','end');}
catch(error){journal('instructions','error',error);throw error;}
const requests = [];
const calls = [];
const remoteHandles = new Set();
let task, page, before, failure, terminalStop, terminalCause;
let metrics = false, offline = false, intercepting = false;
const cleanup = {steps:{},stateFlagsMean:'attempted, possibly applied',priorEmulationIdentityReconstructed:false};
const errorInfo = error => ({name:error?.name || 'Error',code:error?.code || null,message:String(error?.message || error)});
const terminalError = error => {
  const code=String(error?.code || '');
  const text=String(error?.message || error);
  // EGO_* is the public native error family. Conservatively stop on all of
  // it; this does not claim every native safety stop means user takeover.
  return /task space not found:/i.test(text) || code.startsWith('EGO_') || /\bEGO_[A-Z_]+\b/.test(text) ||
    /(?:space|page).*(?:inactive|unassigned|user.owned|user.controlled|not.*agent.owned)/i.test(text);
};
const stopNative = (call,error) => {
  terminalCause ||= error;
  terminalStop ||= {call,error:errorInfo(error),nativeCallsAtDetection:calls.length};
};
const writeJSON = async (target,value) => {
  journal(target===input.resultPath?'result':target===input.semanticRequestPath?'context-source-read':'cleanup','begin');
  const staged=`${target}.pending`;
  const file=await fs.open(staged,'wx',0o600);
  try{await file.writeFile(JSON.stringify(value),'utf8');await file.sync();}finally{await file.close();}
  await fs.link(staged,target);await fs.unlink(staged);
};
const checkCancellation = async () => {
  let cancelled=Date.now() >= input.softDeadlineEpochMs;
  try {await fs.stat(input.cancelPath);cancelled=true;} catch(error) {if(error.code!=='ENOENT')throw error;}
  if(cancelled){const error=new Error('Owned capture cooperatively cancelled');error.code='CAPTURE_CANCELLED';throw error;}
};
const native = async (name,operation) => {
  if(terminalStop)throw terminalCause;
  journal(name,'begin');
  await checkCancellation();calls.push(name);
  try {const value=await operation();journal(name,'end');return value;} catch(error) {
    journal(name,'error',error);
    if(terminalError(error))stopNative(name,error);
    throw error;
  }
};
const cdp = (method,params) => native(method,()=>page.cdp(method,params,{timeout:Math.max(1,Math.min(input.timeoutMs,input.softDeadlineEpochMs-Date.now()))}));
const expression = (script,...args) => `(${script})(${args.map(v=>JSON.stringify(v)).join(',')})`;
const evaluate = async script => {
  const result=await cdp('Runtime.evaluate',{expression:script,awaitPromise:true,returnByValue:true});
  if(result.exceptionDetails)throw new Error(result.exceptionDetails.exception?.description || result.exceptionDetails.text);
  return result.result?.value;
};
const environmentScript = `() => ({width:innerWidth,height:innerHeight,dpr:devicePixelRatio,
  offline:!navigator.onLine,mobile:navigator.userAgentData?.mobile ?? null,
  touchPoints:navigator.maxTouchPoints,
  screen:{width:screen.width,height:screen.height,availWidth:screen.availWidth,
    availHeight:screen.availHeight,colorDepth:screen.colorDepth,pixelDepth:screen.pixelDepth,
    orientation:screen.orientation?.type,angle:screen.orientation?.angle},
  visual:{width:visualViewport?.width,height:visualViewport?.height,
    scale:visualViewport?.scale,offsetLeft:visualViewport?.offsetLeft,
    offsetTop:visualViewport?.offsetTop}})`;
const pump = async () => {
  const buffered=await native('Page.events',()=>page.events());
  const events=Array.isArray(buffered)?buffered:buffered?.events;
  if(!Array.isArray(events))throw new Error('Unsupported native event buffer');
  for(const event of events){
    if(event.method!=='Fetch.requestPaused')continue;
    const request=event.params;
    if(request.resourceType!=='Image')throw new Error('Unexpected paused resource type');
    // Request headers/credentials and bodies are never included in logs.
    requests.push({url:request.request.url,type:request.resourceType,id:request.requestId});
    await cdp('Fetch.fulfillRequest',{requestId:request.requestId,responseCode:200,
      responseHeaders:[{name:'Content-Type',value:'image/png'},{name:'access-control-allow-origin',value:'*'}],
      body:input.networkImageBase64});
  }
};
const wait = async (condition,label) => {
  const deadline=Date.now()+input.timeoutMs;
  while(Date.now()<deadline){
    await checkCancellation();await pump();
    if(await condition())return;
    await new Promise(done=>setTimeout(done,10));
  }
  throw new Error(`Ego capture timed out: ${label}`);
};
const withNetworkEvents = async operation => {
  let settled=false,value,error;
  const finished=operation.then(result=>{value=result;settled=true;},failure=>{error=failure;settled=true;});
  await wait(()=>settled,'asynchronous canonical script');await finished;
  if(error)throw error;return value;
};


const exact=(value,keys)=>value!==null && typeof value==='object' && !Array.isArray(value) &&
  Reflect.ownKeys(value).length===keys.length && keys.every(k=>Object.hasOwn(value,k));
const inputKeys=['schemaVersion','kind','key','space','page','url','width','timeoutMs',
  'softDeadlineEpochMs','cleanupCallTimeoutMs','cancelPath','imagePatterns','networkImageBase64',
  'runtimeReady','scripts','eventRequest','packetDirectory','protectedPaths','roster',
  'packetIOModuleURL','packetIOModuleSHA256','semanticRequestPath','semanticResponsePath','resultPath','cleanupPath'];
if(!exact(input,inputKeys) || input.schemaVersion!==1 || input.kind!==protocol.instructions ||
   !Number.isSafeInteger(input.space) || input.space<=0 || typeof input.page!=='string' || !input.page ||
   input.width!==800 || !Number.isFinite(input.timeoutMs) || input.timeoutMs<=0 ||
   !Number.isFinite(input.softDeadlineEpochMs) || !Number.isFinite(input.cleanupCallTimeoutMs))
  throw new Error('CONTEXT_CLOSED_INSTRUCTIONS_REQUIRED');
const moduleURL=new URL(input.packetIOModuleURL);
if(moduleURL.protocol!=='file:' || moduleURL.host || moduleURL.search || moduleURL.hash ||
   !moduleURL.pathname.endsWith('/'+protocol.module))throw new Error('CONTEXT_PINNED_IO_MODULE_REQUIRED');
const moduleStat=await fs.lstat(moduleURL);
const moduleBytes=await fs.readFile(moduleURL);
if(!moduleStat.isFile() || moduleStat.isSymbolicLink() ||
   createHash('sha256').update(moduleBytes).digest('hex')!==input.packetIOModuleSHA256)
  throw new Error('CONTEXT_IO_MODULE_BYTES_CHANGED');
const ioModule=await import(moduleURL.href);
const createPacketWriter=ioModule[protocol.writer],PacketIOError=ioModule[protocol.error];
if(typeof createPacketWriter!=='function' || typeof PacketIOError!=='function')throw new Error('PINNED_PACKET_ADAPTER_REQUIRED');

// Runs once in the real page. Snapshot BEFORE inspecting reply shape/error or
// invoking any live validator. The retained envelope never refreshes this read.
const beginContextExchange=(request,eventName)=>{
  if(eventName!=='coui-docs-frame-context-companion-v1-read')throw new Error('CONTEXT_EVENT_REQUIRED');
  const outers=Array.from(document.querySelectorAll('[data-parity-key][data-docs-frame-context-quantity]'))
    .filter(n=>n.getAttribute('data-parity-key')===request.key &&
      n.getAttribute('data-docs-frame-context-quantity')===request.quantityId);
  if(outers.length!==1)throw new Error('CONTEXT_UNIQUE_OUTER_REQUIRED');
  const outer=outers[0],frame=outer.childNodes[0];
  if(outer.localName!=='div' || !outer.isConnected || outer.childNodes.length!==1 ||
     !(frame instanceof Element))throw new Error('CONTEXT_IMMEDIATE_FRAME_REQUIRED');
  const exchange={request,response:null,error:null},url=location.href;
  const requestJSON=JSON.stringify(request);
  frame.dispatchEvent(new CustomEvent(eventName,{detail:exchange}));
  let acquired;
  return Object.freeze({
    complete:()=>exchange.response!==null || exchange.error!==null,
    acquire:()=>{
      if(acquired)return acquired;
      if(exchange.response===null && exchange.error===null)throw new Error('CONTEXT_EXCHANGE_PENDING');
      const reply=exchange.response;
      // Missing fields in a malformed PRESENT reply remain missing/invalid in
      // the raw string. Do not fill them into a fabricated valid envelope.
      const literalSnapshot=JSON.stringify({schemaVersion:1,
        sourceRecord:reply===null?null:reply.sourceRecord,
        audit:reply===null?null:reply.audit,error:exchange.error});
      const exact=(v,keys)=>v!==null && typeof v==='object' && !Array.isArray(v) &&
        Reflect.ownKeys(v).length===keys.length && keys.every(k=>Object.hasOwn(v,k));
      const shapeError=reply===null
        ? (typeof exchange.error==='string' && exchange.error.length>0?null:'CONTEXT_MISSING_COMPLETED_REPLY')
        : (!exact(reply,['sourceRecord','audit','validateCurrentRead']) ||
           reply.sourceRecord===null || typeof reply.sourceRecord!=='object' || Array.isArray(reply.sourceRecord) ||
           reply.audit===null || typeof reply.audit!=='object' || Array.isArray(reply.audit) ||
           typeof reply.validateCurrentRead!=='function' ||
           !(exchange.error===null || typeof exchange.error==='string' && exchange.error.length>0)
          ? 'CONTEXT_REPLY_SHAPE_CHANGED':null);
      const source=reply?.sourceRecord,audit=reply?.audit,validator=reply?.validateCurrentRead;
      const sourceJSON=JSON.stringify(source),auditJSON=JSON.stringify(audit);
      acquired=Object.freeze({literalSnapshot,shapeError,
        observedReplyKeys:reply!==null && typeof reply==='object'?Reflect.ownKeys(reply).map(String):null,
        validateAfterPersist:()=>{
          if(shapeError)throw new Error(shapeError);
          if(reply===null)return false;
          if(location.href!==url || !outer.isConnected || !frame.isConnected ||
             outer.childNodes.length!==1 || outer.childNodes[0]!==frame || frame.parentNode!==outer ||
             exchange.request!==request || JSON.stringify(request)!==requestJSON || exchange.response!==reply ||
             !exact(reply,['sourceRecord','audit','validateCurrentRead']) ||
             reply.sourceRecord!==source || reply.audit!==audit || reply.validateCurrentRead!==validator ||
             JSON.stringify(source)!==sourceJSON || JSON.stringify(audit)!==auditJSON)
            throw new Error('CONTEXT_HELD_PACKET_CHANGED');
          const current=validator();
          if(typeof current!=='boolean')throw new Error('CONTEXT_BOOLEAN_VALIDATOR_REQUIRED');
          return current;
        }});
      return acquired;
    }});
};
const beginVariantRowExchange=(request,eventName)=>{
  if(eventName!=='coui-docs-original-variant-row-selected-surface-v1-read')throw new Error('VARIANT_SURFACE_EVENT_REQUIRED');
  const outers=Array.from(document.querySelectorAll('[data-parity-key][data-docs-variant-row-surface-quantity]'))
    .filter(n=>n.getAttribute('data-parity-key')===request.key &&
      n.getAttribute('data-docs-variant-row-surface-quantity')===request.quantityId);
  if(outers.length!==1)throw new Error('VARIANT_SURFACE_UNIQUE_OUTER_REQUIRED');
  const outer=outers[0],host=outer.childNodes[0];
  if(outer.localName!=='div' || !outer.isConnected || outer.childNodes.length!==1 ||
     !(host instanceof Element))throw new Error('VARIANT_SURFACE_IMMEDIATE_FRAME_REQUIRED');
  const exchange={request,response:null,error:null},url=location.href;
  const requestJSON=JSON.stringify(request);
  host.dispatchEvent(new CustomEvent(eventName,{detail:exchange}));
  let acquired;
  return Object.freeze({
    complete:()=>exchange.response!==null || exchange.error!==null,
    acquire:()=>{
      if(acquired)return acquired;
      if(exchange.response===null && exchange.error===null)throw new Error('VARIANT_SURFACE_EXCHANGE_PENDING');
      const reply=exchange.response;
      // Missing fields in a malformed PRESENT reply remain missing/invalid in
      // the raw string. Do not fill them into a fabricated valid envelope.
      const literalSnapshot=JSON.stringify({schemaVersion:1,
        sourceRecord:reply===null?null:reply.sourceRecord,
        audit:reply===null?null:reply.audit,error:exchange.error});
      const exact=(v,keys)=>v!==null && typeof v==='object' && !Array.isArray(v) &&
        Reflect.ownKeys(v).length===keys.length && keys.every(k=>Object.hasOwn(v,k));
      const shapeError=reply===null
        ? (typeof exchange.error==='string' && exchange.error.length>0?null:'VARIANT_SURFACE_MISSING_COMPLETED_REPLY')
        : (!exact(reply,['sourceRecord','audit','validateCurrentRead']) ||
           reply.sourceRecord===null || typeof reply.sourceRecord!=='object' || Array.isArray(reply.sourceRecord) ||
           reply.audit===null || typeof reply.audit!=='object' || Array.isArray(reply.audit) ||
           typeof reply.validateCurrentRead!=='function' ||
           !(exchange.error===null || typeof exchange.error==='string' && exchange.error.length>0)
          ? 'VARIANT_SURFACE_REPLY_SHAPE_CHANGED':null);
      const source=reply?.sourceRecord,audit=reply?.audit,validator=reply?.validateCurrentRead;
      const sourceJSON=JSON.stringify(source),auditJSON=JSON.stringify(audit);
      acquired=Object.freeze({literalSnapshot,shapeError,
        observedReplyKeys:reply!==null && typeof reply==='object'?Reflect.ownKeys(reply).map(String):null,
        validateAfterPersist:()=>{
          if(shapeError)throw new Error(shapeError);
          if(reply===null)return false;
          if(location.href!==url || !outer.isConnected || !host.isConnected ||
             outer.childNodes.length!==1 || outer.childNodes[0]!==host || host.parentNode!==outer ||
             exchange.request!==request || JSON.stringify(request)!==requestJSON || exchange.response!==reply ||
             !exact(reply,['sourceRecord','audit','validateCurrentRead']) ||
             reply.sourceRecord!==source || reply.audit!==audit || reply.validateCurrentRead!==validator ||
             JSON.stringify(source)!==sourceJSON || JSON.stringify(audit)!==auditJSON)
            throw new Error('VARIANT_SURFACE_HELD_PACKET_CHANGED');
          const current=validator();
          if(typeof current!=='boolean')throw new Error('VARIANT_SURFACE_BOOLEAN_VALIDATOR_REQUIRED');
          return current;
        }});
      return acquired;
    }});
};
const callHeld=async(objectId,body,returnByValue=true)=>{
  const value=await cdp('Runtime.callFunctionOn',{objectId,functionDeclaration:body,returnByValue,awaitPromise:false});
  if(value.exceptionDetails)throw new Error(value.exceptionDetails.exception?.description || value.exceptionDetails.text);
  return value.result;
};
let literalSnapshot=null,shapeDiagnostics=null,packetOutcome=null,validatedRecord=null;
let integrityFailure=false,IOFailure=false,sourceOperationFailed=false,writer=null;
let cleanupPublicationError=null,resultPublicationError=null;
let envelopeId=null,acquiredId=null;
try{
  try{writer=await createPacketWriter({outputDirectory:input.packetDirectory,
    protectedPaths:input.protectedPaths,roster:input.roster});}
  catch(e){IOFailure=true;throw e;}
  task=await native('taskSpace',()=>taskSpace(input.space));
  if(task.ownership!=='agent'){const e=new Error('Existing space is not agent-owned');stopNative('taskSpace',e);throw e;}
  const managed=await native('taskSpace',()=>task.pages());
  if(!Array.isArray(managed) || !managed.some(p=>p.label===input.page))throw new Error('Existing managed page required');
  page=task.page(input.page);
  before=await evaluate(expression(environmentScript));
  const orientations={'portrait-primary':'portraitPrimary','portrait-secondary':'portraitSecondary',
    'landscape-primary':'landscapePrimary','landscape-secondary':'landscapeSecondary'};
  const desktop=before.mobile===false && before.touchPoints===0 && before.visual?.scale===1 &&
    before.visual.offsetLeft===0 && before.visual.offsetTop===0 && Number.isFinite(before.width) &&
    Number.isFinite(before.height) && before.dpr>0 && before.screen?.width>0 && before.screen.height>0 &&
    Object.hasOwn(orientations,before.screen.orientation) && Number.isFinite(before.screen.angle);
  if(!desktop)throw new Error('Unsupported incoming emulation; refused before mutation');
  metrics=true;await cdp('Emulation.setDeviceMetricsOverride',{width:input.width,height:1200,deviceScaleFactor:1,mobile:false});
  intercepting=true;await cdp('Fetch.enable',{patterns:input.imagePatterns});
  offline=true;await cdp('Network.emulateNetworkConditions',{offline:true,latency:0,downloadThroughput:-1,uploadThroughput:-1});
  await native('Page.events',()=>page.events());
  const navigation=await cdp('Page.navigate',{url:input.url});
  if(navigation.errorText)throw new Error(navigation.errorText);
  await wait(()=>evaluate(`location.href===${JSON.stringify(input.url)} && document.readyState==='complete'`),'file load');
  if(await evaluate('navigator.onLine')!==false)throw new Error('Offline policy did not apply');
  await wait(()=>evaluate(expression(input.runtimeReady)),'companion structural readiness');
  await wait(()=>evaluate(expression(input.scripts.iconify)),'icon readiness');
  await withNetworkEvents(evaluate(expression(input.scripts.fonts)));
  await withNetworkEvents(evaluate(expression(input.scripts.images)));
  await evaluate(expression(input.scripts.twoFrames));
  const remote=await cdp('Runtime.evaluate',{expression:expression(protocolName==='frameContext'?beginContextExchange:beginVariantRowExchange,input.eventRequest,
    protocol.event),returnByValue:false,awaitPromise:false});
  if(remote.exceptionDetails)throw new Error(remote.exceptionDetails.exception?.description || remote.exceptionDetails.text);
  envelopeId=remote.result?.objectId;
  if(!envelopeId)throw new Error('CONTEXT_REMOTE_ENVELOPE_REQUIRED');
  remoteHandles.add(envelopeId);
  await wait(async()=> (await callHeld(envelopeId,'function(){return this.complete();}')).value===true,'same companion exchange');
  const acquired=await callHeld(envelopeId,'function(){return this.acquire();}',false);
  acquiredId=acquired.objectId;
  if(!acquiredId)throw new Error('CONTEXT_ACQUIRED_ENVELOPE_REQUIRED');
  remoteHandles.add(acquiredId);
  const acquiredValue=(await callHeld(acquiredId,'function(){return {literalSnapshot:this.literalSnapshot,shapeDiagnostics:{error:this.shapeError,keys:this.observedReplyKeys}};}')).value;
  if(typeof acquiredValue?.literalSnapshot!=='string')throw new Error('CONTEXT_ACTUAL_LITERAL_SNAPSHOT_REQUIRED');
  literalSnapshot=acquiredValue.literalSnapshot;
  // Both come from the already acquired envelope in one retrieval. No further
  // browser operation is needed before B's first raw write.
  shapeDiagnostics=acquiredValue.shapeDiagnostics;
  integrityFailure=shapeDiagnostics?.error!==null;
  const acquiredLiteral=literalSnapshot; // Original immutable browser string.
  try{
    packetOutcome=await writer.publishPacket({key:input.key,literalSnapshot:acquiredLiteral,
      decodePacket:async()=>{
        // The IO callback's first argument is parsed data, not literal bytes.
        // Close over the already acquired original string; never re-encode it.
        try{await writeJSON(input.semanticRequestPath,{schemaVersion:1,kind:protocol.decodeRequest,key:input.key,literalSnapshot:acquiredLiteral});}
        catch(e){IOFailure=true;throw e;}
        await wait(async()=>{
          try{return (await fs.readFile(`${input.semanticResponsePath}.committed`,'utf8'))==='complete';}
          catch(e){if(e.code==='ENOENT')return false;throw e;}
        },'actual Dart semantic response');
        const decoded=JSON.parse(await fs.readFile(input.semanticResponsePath,'utf8'));
        if(exact(decoded,['schemaVersion','kind','key','error']) && decoded.schemaVersion===1 &&
           decoded.kind===protocol.decodeError && decoded.key===input.key){
          integrityFailure=true;throw new Error(decoded.error);
        }
        if(!exact(decoded,['schemaVersion','kind','key','sourceRecord','audit']) || decoded.schemaVersion!==1 ||
           decoded.kind!==protocol.decodeResponse || decoded.key!==input.key){
          integrityFailure=true;throw new Error('CONTEXT_SEMANTIC_RESPONSE_CHANGED');
        }
        return {sourceRecord:decoded.sourceRecord,audit:decoded.audit};
      },
      validateCurrentRead:async()=>{
        if(shapeDiagnostics?.error){integrityFailure=true;throw new Error(shapeDiagnostics.error);}
        try{return (await callHeld(acquiredId,'function(){return this.validateAfterPersist();}')).value;}
        catch(e){integrityFailure=true;throw e;}
      }});
  }catch(error){
    if(error instanceof PacketIOError){
      packetOutcome=error.outcome;validatedRecord=error.validatedRecord;
      IOFailure ||= Object.values(packetOutcome.writes || {}).some(v=>v.status==='failed');
      IOFailure ||= (packetOutcome.failures || []).some(f=>
        ['rawOrOwnership','validatedWrite','ledgerWrite'].includes(f.stage));
      const acquiredJSON=JSON.parse(literalSnapshot);
      const noSource=acquiredJSON.sourceRecord===null && acquiredJSON.audit===null && typeof acquiredJSON.error==='string';
      if(packetOutcome.decodeError && !noSource)integrityFailure=true;
      sourceOperationFailed=!IOFailure && !integrityFailure &&
        (typeof acquiredJSON.error==='string' || packetOutcome.liveValidation?.status==='rejected');
    }else{IOFailure=true;}
    throw error;
  }
  if(shapeDiagnostics?.error){integrityFailure=true;throw new Error(shapeDiagnostics.error);}
}catch(error){journal('worker','error',error);failure=errorInfo(error);}
finally{
  journal('cleanup','begin');
  const step=async(name,applied,operation)=>{
    if(!applied){cleanup.steps[name]={status:'not-applied'};return;}
    if(terminalStop){cleanup.steps[name]={status:'not-restored',reason:'terminal native safety stop'};return;}
    calls.push(`cleanup:${name}`);
    try{await operation();cleanup.steps[name]={status:'restored'};}
    catch(error){cleanup.steps[name]={status:'failed',error:errorInfo(error)};if(terminalError(error))stopNative(`cleanup:${name}`,error);}
  };
  const restore=async(method,params,timeout=input.cleanupCallTimeoutMs)=>{
    journal(method,'cleanup-begin');
    try{const value=await page.cdp(method,params,{timeout});journal(method,'cleanup-end');return value;}
    catch(error){journal(method,'cleanup-error',error);throw error;}
  };
  for(const objectId of remoteHandles){
    await step(`remoteHandle:${objectId}`,true,()=>restore('Runtime.releaseObject',{objectId}));
  }
  await step('fetch',intercepting,()=>restore('Fetch.disable'));
  await step('offline',offline,()=>restore('Network.emulateNetworkConditions',{offline:before.offline,latency:0,downloadThroughput:-1,uploadThroughput:-1}));
  await step('metrics',metrics,async()=>{
    cleanup.metricsRestoration={strategy:'clear-first, visible-size, observable equality'};
    await restore('Emulation.clearDeviceMetricsOverride');
    const readback=async(timeout=input.cleanupCallTimeoutMs)=>{
      const response=await restore('Runtime.evaluate',{
        expression:expression(environmentScript),returnByValue:true},timeout);
      if(response.exceptionDetails)throw new Error('Metrics restoration readback failed');
      return response.result.value;
    };
    // Native viewport and screen updates can arrive after the CDP response.
    // Split one existing restore-call budget across the three stages. Poll
    // only the full observed environment; never repeat a restoration command.
    const settle=async(first,stage)=>{
      let observed=first;
      const deadline=performance.now()+Math.floor(input.cleanupCallTimeoutMs/3);
      while(JSON.stringify(before)!==JSON.stringify(observed)){
        const remaining=deadline-performance.now();
        if(remaining<=10)break;
        await new Promise(done=>setTimeout(done,10));
        const readTimeout=Math.floor(deadline-performance.now());
        if(readTimeout<=0)break;
        observed=await readback(Math.min(input.cleanupCallTimeoutMs,readTimeout));
      }
      cleanup.metricsRestoration[stage]=observed;
      return JSON.stringify(before)===JSON.stringify(observed);
    };
    const cleared=await readback();
    cleanup.metricsRestoration.afterClear=cleared;
    if(await settle(cleared,'settledAfterClear'))return;
    // Resize the cleared viewport without replacing its native screen work area.
    const visibleSize={width:before.width,height:before.height};
    cleanup.metricsRestoration.visibleSizeParameters=visibleSize;
    await restore('Emulation.setVisibleSize',visibleSize);
    const visible=await readback();
    cleanup.metricsRestoration.afterVisibleSize=visible;
    if(await settle(visible,'settledAfterVisibleSize'))return;
    const explicitMetrics={width:before.width,height:before.height,
      deviceScaleFactor:before.dpr,mobile:false,scale:before.visual.scale};
    // Retain the native work area when only the viewport/DPR needs restoring.
    if(JSON.stringify(before.screen)!==JSON.stringify(visible.screen)){
      explicitMetrics.screenWidth=before.screen.width;
      explicitMetrics.screenHeight=before.screen.height;
      explicitMetrics.screenOrientation={type:before.screen.orientation.replace(/-([a-z])/g,(_,c)=>c.toUpperCase()),angle:before.screen.angle};
    }
    cleanup.metricsRestoration.explicitParameters=explicitMetrics;
    await restore('Emulation.setDeviceMetricsOverride',explicitMetrics);
    const explicit=await readback();
    cleanup.metricsRestoration.afterExplicit=explicit;
    if(!await settle(explicit,'settledAfterExplicit')){
      throw new Error('Observed desktop metrics were not restored');
    }
  });
  cleanup.beforeEnvironment=before || null;
  cleanup.restorationScope='Observed supported desktop viewport/DPR/screen/visual scale; prior hidden override identity is unknown';
  if(page && !terminalStop && (metrics||offline||intercepting)){
    calls.push('cleanup:observe');
    try{const observed=await restore('Runtime.evaluate',{expression:expression(environmentScript),returnByValue:true});if(observed.exceptionDetails)throw new Error('Environment observation failed');cleanup.afterEnvironment=observed.result.value;cleanup.observedEnvironmentEqual=JSON.stringify(before)===JSON.stringify(cleanup.afterEnvironment);}
    catch(error){cleanup.observationError=errorInfo(error);if(terminalError(error))stopNative('cleanup:observe',error);}
  }
  cleanup.complete=!terminalStop && Object.values(cleanup.steps).every(step=>['restored','not-applied'].includes(step.status)) &&
    (!(metrics||offline||intercepting) || cleanup.observedEnvironmentEqual===true);
  cleanup.journalWriteFailed=journalWriteFailed;
  cleanup.terminalStop=terminalStop || null;cleanup.failure=failure || null;cleanup.nativeCalls=calls;cleanup.pageCalls=calls.filter(name=>name!=='taskSpace');
  try{await writeJSON(input.cleanupPath,cleanup);}
  catch(error){cleanupPublicationError=errorInfo(error);}
}
try{
  await writeJSON(input.resultPath,{schemaVersion:1,kind:protocol.result,key:input.key,
    harnessURL:input.url,literalSnapshot,shapeDiagnostics,packetOutcome,validatedRecord,
    sourceOperationFailed,integrityFailure,IOFailure,
    captureError:failure || null,cleanup,cleanupPublicationError,
    sourceAuthenticated:false,pairEligible:false,PNGAttempted:false});
}catch(error){resultPublicationError=errorInfo(error);}
if(failure || !cleanup.complete || cleanupPublicationError || resultPublicationError){
  console.error(JSON.stringify({primaryError:failure || null,cleanupComplete:cleanup.complete,
    terminalStop:!!terminalStop,cleanupPublicationError,resultPublicationError}));process.exitCode=1;
}

}
