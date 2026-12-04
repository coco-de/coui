const fs = await import('node:fs/promises');
const {createHash} = await import('node:crypto');
const journalFS = await import('node:fs');
const journalPath = __INSTRUCTIONS__ + '.trace.jsonl';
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
try {input=JSON.parse(await fs.readFile(__INSTRUCTIONS__, 'utf8'));journal('instructions','end');}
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
const writeJSON = async (path,value) => {
  const operation=path===input.readPath?'frame-read':path===input.geometryPath?'frame-geometry':path===input.resultPath?'frame-result':'cleanup';
  journal(operation,'begin');
  let file;
  try {
    file=await fs.open(`${path}.tmp`,'wx');
    await file.writeFile(JSON.stringify(value),'utf8');
    await file.close();file=null;
    // The parent predeclares fresh output paths. Refuse an existing final path.
    try {await fs.lstat(path);throw new Error('FRAME_OUTPUT_ALREADY_EXISTS');}
    catch(error){if(error.code!=='ENOENT')throw error;}
    await fs.rename(`${path}.tmp`,path);journal(operation,'end');
  } catch(error){journal(operation,'error',error);throw error;}
  finally {if(file)await file.close();}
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

// This function executes once after ordinary readiness. The returned object is
// remote and never published on window. It holds actual JS identities; object IDs
// recorded by the transport are diagnostic references, not authentication.
const acquireFrame = (request,eventName) => {
  const exact=(value,keys)=>value && typeof value==='object' && !Array.isArray(value) &&
    Object.keys(value).length===keys.length && keys.every(k=>Object.hasOwn(value,k));
  if(!exact(request,['schemaVersion','quantityId','key','caseId','caseValueSha256']) ||
      request.schemaVersion!==1 || request.quantityId!=='docs-props-measurement-frame-v1' ||
      typeof request.key!=='string' || !request.key || typeof request.caseId!=='string' ||
      !/^[a-f0-9]{64}$/.test(request.caseValueSha256) ||
      request.caseId!==`docs-measurement-frame-v1:${request.caseValueSha256}` ||
      eventName!=='coui-docs-measurement-frame-v1-read')
    throw new Error('FRAME_CLOSED_REQUEST_REQUIRED');
  const outers=Array.from(document.querySelectorAll('[data-parity-key][data-docs-measurement-quantity]'))
    .filter(node=>node.getAttribute('data-parity-key')===request.key &&
      node.getAttribute('data-docs-measurement-quantity')===request.quantityId);
  if(outers.length!==1)throw new Error('FRAME_UNIQUE_OUTER_REQUIRED');
  const outer=outers[0];
  if(outer.localName!=='div' || !outer.isConnected || outer.childNodes.length!==1 ||
      !(outer.childNodes[0] instanceof Element))throw new Error('FRAME_IMMEDIATE_NODE_REQUIRED');
  const frame=outer.childNodes[0],parent=outer.parentNode,url=location.href;
  const attributes=()=>JSON.stringify(Array.from(outer.attributes,a=>[a.name,a.value]));
  const originalAttributes=attributes();
  const requestJSON=JSON.stringify(request);
  const exchange={request};
  frame.dispatchEvent(new CustomEvent(eventName,{detail:exchange}));
  if(exchange.error!==undefined && exchange.error!==null)throw new Error(String(exchange.error));
  const reply=exchange.response;
  if(!exact(reply,['row','frame','validateCurrentRead']) || reply.frame!==frame ||
      typeof reply.validateCurrentRead!=='function' || !reply.row || typeof reply.row!=='object')
    throw new Error('FRAME_ORIGINAL_REPLY_REQUIRED');
  const row=reply.row,validator=reply.validateCurrentRead,rowJSON=JSON.stringify(row);
  const requireCurrent=()=>{
    if(location.href!==url || !outer.isConnected || !frame.isConnected ||
        outer.parentNode!==parent || outer.childNodes.length!==1 || outer.childNodes[0]!==frame ||
        frame.parentNode!==outer || attributes()!==originalAttributes ||
        exchange.request!==request || JSON.stringify(request)!==requestJSON ||
        exchange.response!==reply || !exact(reply,['row','frame','validateCurrentRead']) ||
        reply.row!==row || reply.frame!==frame || reply.validateCurrentRead!==validator ||
        validator()!==true || JSON.stringify(row)!==rowJSON)
      throw new Error('FRAME_RETAINED_READ_CHANGED');
  };
  requireCurrent();
  const r=frame.getBoundingClientRect();
  const rect={x:r.x,y:r.y,width:r.width,height:r.height};
  if(!Object.values(rect).every(Number.isFinite) || rect.width<=0 || rect.height<=0 ||
      innerWidth!==800 || innerHeight!==1200 || devicePixelRatio!==1)
    throw new Error('FRAME_FINITE_ORIGINAL_VIEW_REQUIRED');
  const packet={schemaVersion:1,kind:'ego-docs-measurement-frame-read-packet',
    key:request.key,quantityId:request.quantityId,caseId:request.caseId,
    caseValueSha256:request.caseValueSha256,harnessURL:url,row:JSON.parse(rowJSON),
    frameRect:rect,viewport:{width:innerWidth,height:innerHeight,devicePixelRatio},
    boundary:'same-synchronous-frame-event-and-retained-validator',
    sourceAuthenticated:false,pairEligible:false,sharedFrameProved:false,wholePaintExtentProved:false,cropCorrespondenceProved:false};
  requireCurrent();
  // Immutable historical bytes survive later currentness changes.
  return {frame,packetJSON:JSON.stringify(packet),requireCurrent};
};
const callHeld = async (objectId,functionDeclaration,returnByValue=true) => {
  const result=await cdp('Runtime.callFunctionOn',{objectId,functionDeclaration,returnByValue,awaitPromise:false});
  if(result.exceptionDetails)throw new Error(result.exceptionDetails.exception?.description || result.exceptionDetails.text);
  return result.result;
};
const requireHeld = async objectId => {
  const result=await callHeld(objectId,'function(){this.requireCurrent();return true;}');
  if(result.value!==true)throw new Error('FRAME_CURRENT_READ_REQUIRED');
};
const packetFrom = async objectId => {
  const result=await callHeld(objectId,'function(){return this.packetJSON;}');
  if(typeof result.value!=='string')throw new Error('FRAME_HISTORICAL_PACKET_REQUIRED');
  return JSON.parse(result.value);
};
const validClip = clips => {
  const clip=clips?.frame;
  if(!clips || Object.keys(clips).length!==1 || !clip ||
      Object.keys(clip).length!==5 || !['x','y','width','height','scale'].every(k=>Object.hasOwn(clip,k)) ||
      !Object.values(clip).every(Number.isFinite) || !['x','y','width','height'].every(k=>Number.isSafeInteger(clip[k])) ||
      clip.width<=0 || clip.height<=0 || clip.scale!==1)
    throw new Error('FRAME_FINITE_PINNED_CLIP_REQUIRED');
  return clip;
};
const pngMetadata = bytes => {
  if(bytes.length<33 || bytes.subarray(0,8).toString('hex')!=='89504e470d0a1a0a' ||
      bytes.readUInt32BE(8)!==13 || bytes.subarray(12,16).toString('ascii')!=='IHDR')
    throw new Error('FRAME_PNG_IHDR_REQUIRED');
  const width=bytes.readUInt32BE(16),height=bytes.readUInt32BE(20);
  if(width===0 || height===0)throw new Error('FRAME_NONEMPTY_PNG_REQUIRED');
  return {sha256:createHash('sha256').update(bytes).digest('hex'),bytes:bytes.length,pixelWidth:width,pixelHeight:height};
};
let readPacket=null,readWriteStatus='notAttempted',readWriteError=null;
let cleanupPublicationError=null,resultPublicationError=null;
let pngAttempted=false,pngValidated=false,pngRawMetadata=null,pngWriteStatus='notAttempted',pngWriteError=null;
let retainedEnvelopeObjectId=null,frameObjectId=null,geometry=null,clip=null;

try {
  task=await native('taskSpace',()=>taskSpace(input.space));
  if(task.ownership!=='agent'){
    const error=new Error('Existing space is not agent-owned');
    stopNative('taskSpace',error);throw error;
  }
  page=task.page(input.page);
  before=await evaluate(expression(environmentScript));
  const orientations={'portrait-primary':'portraitPrimary','portrait-secondary':'portraitSecondary','landscape-primary':'landscapePrimary','landscape-secondary':'landscapeSecondary'};
  const desktop=before.mobile===false && before.touchPoints===0 &&
    before.visual?.scale===1 && before.visual.offsetLeft===0 && before.visual.offsetTop===0 &&
    Number.isFinite(before.width) && Number.isFinite(before.height) && before.dpr>0 &&
    before.screen?.width>0 && before.screen.height>0 &&
    Object.hasOwn(orientations,before.screen.orientation) && Number.isFinite(before.screen.angle);
  if(!desktop)throw new Error('Unsupported incoming emulation; capture refused before mutation');
  metrics=true;await cdp('Emulation.setDeviceMetricsOverride',{width:input.width,height:1200,deviceScaleFactor:1,mobile:false});
  intercepting=true;await cdp('Fetch.enable',{patterns:input.imagePatterns});
  offline=true;await cdp('Network.emulateNetworkConditions',{offline:true,latency:0,downloadThroughput:-1,uploadThroughput:-1});
  await native('Page.events',()=>page.events());
  const navigation=await cdp('Page.navigate',{url:input.url});
  if(navigation.errorText)throw new Error(`Canonical file navigation failed: ${navigation.errorText}`);
  await wait(()=>evaluate(`location.href === ${JSON.stringify(input.url)} && document.readyState === 'complete'`),'file load');
  if(await evaluate('navigator.onLine')!==false)throw new Error('Target offline policy did not apply');
  if(input.runtimeReady)await wait(()=>evaluate(expression(input.runtimeReady)),'client readiness');
  await wait(()=>evaluate(expression(input.scripts.iconify)),'icon readiness');
  await withNetworkEvents(evaluate(expression(input.scripts.fonts)));
  await withNetworkEvents(evaluate(expression(input.scripts.images)));
  if(input.fixedTime)await evaluate(expression(input.scripts.initialAnimation));
  await evaluate(expression(input.scripts.twoFrames));
  if(input.runtimeReady)await wait(()=>evaluate(expression(input.runtimeReady)),'settled client readiness');

  // Do not call legacy runtimeCaptureReadyPredicate: it looks for the old docs
  // stage. This new structural predicate does not sample or dispatch events.
  const acquired=await cdp('Runtime.evaluate',{
    expression:expression(acquireFrame,input.frameRequest,'coui-docs-measurement-frame-v1-read'),
    awaitPromise:false,returnByValue:false});
  if(acquired.exceptionDetails)throw new Error(acquired.exceptionDetails.exception?.description || acquired.exceptionDetails.text);
  retainedEnvelopeObjectId=acquired.result?.objectId;
  if(!retainedEnvelopeObjectId)throw new Error('FRAME_REMOTE_ENVELOPE_REQUIRED');
  remoteHandles.add(retainedEnvelopeObjectId);
  readPacket=await packetFrom(retainedEnvelopeObjectId);
  try {await writeJSON(input.readPath,readPacket);readWriteStatus='written';}
  catch(error){readWriteStatus='failed';readWriteError=errorInfo(error);throw error;}
  // The only node used for geometry is the frame from the held exact reply.
  const frameRemote=await callHeld(retainedEnvelopeObjectId,
    'function(){this.requireCurrent();return this.frame;}',false);
  frameObjectId=frameRemote.objectId;
  if(!frameObjectId)throw new Error('FRAME_REMOTE_NODE_REQUIRED');
  remoteHandles.add(frameObjectId);
  await requireHeld(retainedEnvelopeObjectId);
  const model=await cdp('DOM.getBoxModel',{objectId:frameObjectId});
  const scroll=await evaluate('({x:scrollX,y:scrollY})');
  geometry={schemaVersion:1,key:input.frameRequest.key,caseId:input.frameRequest.caseId,
    borderQuad:model.model?.border,scrollX:scroll.x,scrollY:scroll.y};
  if(!Array.isArray(geometry.borderQuad) || geometry.borderQuad.length!==8 ||
      !geometry.borderQuad.every(Number.isFinite) || !Number.isFinite(scroll.x) || !Number.isFinite(scroll.y))
    throw new Error('FRAME_FINITE_BORDER_QUAD_REQUIRED');
  await requireHeld(retainedEnvelopeObjectId);
  await writeJSON(input.geometryPath,geometry);
  let clips;
  await wait(async()=>{
    try{clips=JSON.parse(await fs.readFile(input.clipsPath,'utf8'));return true;}
    catch(error){if(error.code==='ENOENT')return false;throw error;}
  },'Dart authored-frame clip response');
  if(clips.error)throw new Error(clips.error);
  clip=validClip(clips);
  await requireHeld(retainedEnvelopeObjectId);
  pngAttempted=true;
  const shot=await cdp('Page.captureScreenshot',{format:'png',fromSurface:true,captureBeyondViewport:true,clip});
  const bytes=Buffer.from(shot.data,'base64');
  pngRawMetadata=pngMetadata(bytes);
  try {
    const pngFile=await fs.open(input.pngPath,'wx');
    try{await pngFile.writeFile(bytes);}finally{await pngFile.close();}
    pngWriteStatus='written';
  } catch(error){pngWriteStatus='failed';pngWriteError=errorInfo(error);throw error;}
  // If this fails, retain the read and raw PNG; it is NOT a validated frame PNG.
  await requireHeld(retainedEnvelopeObjectId);
  if(pngRawMetadata.pixelWidth!==clip.width || pngRawMetadata.pixelHeight!==clip.height)
    throw new Error('FRAME_PNG_CLIP_DIMENSIONS_CHANGED');
  pngValidated=true;
} catch(error) {
  journal('worker','error',error);failure=errorInfo(error);
} finally {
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

// Capture, read durability, raw PNG bytes and cleanup are independent facts.
// If the first read-file write failed, packet recovery here is explicit and
// never relabeled as successful standalone read publication.
try {
await writeJSON(input.resultPath,{schemaVersion:1,kind:'ego-docs-measurement-frame-worker-result',
  key:input.frameRequest.key,quantityId:input.frameRequest.quantityId,
  caseId:input.frameRequest.caseId,harnessURL:input.url,
  read:{observed:readPacket!==null,writeStatus:readWriteStatus,writeError:readWriteError,
    packet:readPacket,path:input.readPath},
  png:{attempted:pngAttempted,rawWriteStatus:pngWriteStatus,rawWriteError:pngWriteError,
    path:pngWriteStatus!=='notAttempted'?input.pngPath:null,rawMetadata:pngRawMetadata,
    validatedCurrentBeforeAndAfterScreenshot:pngValidated,clip,geometry},
  retainedRemoteReferences:{envelopeObjectId:retainedEnvelopeObjectId,frameObjectId,
    meaning:'actual worker CDP handles; cleanup release outcomes recorded separately; not source authentication'},
  captureError:failure || null,cleanup,cleanupPublicationError,
  sourceAuthenticated:false,pairEligible:false,sharedFrameProved:false,wholePaintExtentProved:false,cropCorrespondenceProved:false});
} catch(error){resultPublicationError=errorInfo(error);}
if(failure || !cleanup.complete || cleanupPublicationError || resultPublicationError){
  console.error(JSON.stringify({primaryCaptureError:failure || null,
    cleanupComplete:cleanup.complete,terminalStop:!!terminalStop,
    cleanupPublicationError,resultPublicationError}));process.exitCode=1;
}
