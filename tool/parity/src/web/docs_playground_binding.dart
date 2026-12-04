import 'dart:convert';

import '../model/box_observation_source_spec.dart';
import 'box_padding_playground_units_probe.dart';
import 'client_box_source_protocol.dart';

/// Joins the existing frozen navigation authority to the actual mounted public
/// factory operation. It never reads CSS or an opaque preview's interior.
String get docsPlaygroundRequestBindingScript =>
    '''
(request) => {
  if(request.requested===false)return {applied:false};
  const expected=${jsonEncode(BoxObservationSourceSpec.docsPlayground.toJson())};
  const source=request.source,descriptor=request.currentClientBoxSource;
  const claimed=source&&['logicalUnitId','nativeAdapterId','webAdapterId'].some(k=>source[k]===expected[k])||
    descriptor&&descriptor.kind===${jsonEncode(kClientDocsPlaygroundSourceKind)};
  if(!claimed)return {applied:false};
  const fail=error=>({applied:true,error});
  const exact=(v,keys)=>v&&typeof v==='object'&&!Array.isArray(v)&&
    Object.keys(v).length===keys.length&&keys.every(k=>Object.hasOwn(v,k));
  const tuple=v=>exact(v,Object.keys(expected))&&Object.keys(expected).every(k=>v[k]===expected[k]);
  if(request.requested!==true||!tuple(source)||request.currentSsrSource!=null||request.requiredCurrentSsrKind!=null||
    !exact(descriptor,['kind','entryKey','source','renderPhase'])||!tuple(descriptor.source)||
    descriptor.kind!==${jsonEncode(kClientDocsPlaygroundSourceKind)}||descriptor.renderPhase!==${jsonEncode(kClientBoxSourcePhase)}||
    typeof descriptor.entryKey!=='string'||!descriptor.entryKey)
    return fail('PLAYGROUND_ACTUAL_CLIENT_REQUEST_REQUIRED');
  const navigation=request.runtimeOperationReceipt;
  if(!navigation||navigation.error||navigation.kind!=='canonical-runtime-navigation-v1')
    return fail('MISSING_ACTUAL_RUNTIME_OPERATION');
  const canonical=v=>Array.isArray(v)?v.map(canonical):v&&typeof v==='object'?
    Object.fromEntries(Object.keys(v).sort().map(k=>[k,canonical(v[k])])):v;
  let actualPayload;
  try{
    if(location.href!==navigation.navigationURL)return fail('RUNTIME_NAVIGATION_INPUT_CHANGED');
    actualPayload=JSON.parse(decodeURIComponent(location.hash.slice(1)));
    if(JSON.stringify(canonical(actualPayload))!==JSON.stringify(canonical(navigation.preparedPayload))||
      actualPayload.key!==descriptor.entryKey||JSON.stringify(canonical(actualPayload.currentClientBoxSource))!==
      JSON.stringify(canonical(descriptor)))return fail('RUNTIME_NAVIGATION_INPUT_CHANGED');
  }catch(_){return fail('UNOBSERVED_RUNTIME_INPUT');}
  const operation={entryKey:actualPayload.key,component:actualPayload.component,variant:actualPayload.variant,
    authority:navigation.authority,payloadAuthority:navigation.payloadAuthority,payload:actualPayload};
  const authorityCheck=($documentationPlaygroundOperationAuthorityScript)(source,operation);
  if(authorityCheck.error)return fail(authorityCheck.error);
  const selections=actualPayload.scene.selections;
  if(!Array.isArray(selections)||selections.length!==1||!selections[0]||
    typeof selections[0]!=='object'||Array.isArray(selections[0])||
    typeof selections[0].component!=='string'||!selections[0].component)
    return fail('PLAYGROUND_ORIGINAL_COMPONENT_REQUIRED');
  const componentName=selections[0].component;
  const one=selector=>{try{const nodes=Array.from(document.querySelectorAll(selector));return nodes.length===1?nodes[0]:null;}catch(_){return null;}};
  const selector=request.selector,layoutSelector=request.layoutSelector;
  if(typeof selector!=='string'||!selector||typeof layoutSelector!=='string'||!layoutSelector)
    return fail('PLAYGROUND_ORIGINAL_SELECTORS_REQUIRED');
  const stage=one(selector),layout=one(layoutSelector);
  if(!stage||layout!==stage)return fail('PLAYGROUND_ORIGINAL_STAGE_CHANGED');
  const captures=Array.from(document.querySelectorAll('[data-parity-key]')).filter(n=>
    n.getAttribute('data-parity-key')===descriptor.entryKey&&n.getAttribute('data-parity-client-key')===descriptor.entryKey);
  if(captures.length!==1)return fail('PLAYGROUND_ORIGINAL_CAPTURE_CHANGED');
  const capture=captures[0],exchange={request:descriptor,
    ...(request.docsSurfaceRequest?{docsSurfaceRequest:request.docsSurfaceRequest}:{}),
    ...(Object.hasOwn(request,'docsContextAuditRequest')?{docsContextAuditRequest:request.docsContextAuditRequest}:{})};
  capture.dispatchEvent(new CustomEvent(${jsonEncode(kClientDocsPlaygroundSourceEvent)},{detail:exchange,bubbles:false}));
  if(exchange.error)return fail(exchange.error);
  const reply=exchange.response;
  if(!exact(reply,['receipt','capture','registryRoot','stageOwner','ownedNodes','validateCurrentBinding'])||
    reply.capture!==capture||reply.stageOwner!==stage||!Array.isArray(reply.ownedNodes)||
    typeof reply.validateCurrentBinding!=='function')return fail('PLAYGROUND_MISSING_ACTUAL_TYPED_SOURCE');
  const receipt=reply.receipt,registry=reply.registryRoot,owned=reply.ownedNodes,typedValidate=reply.validateCurrentBinding;
  const roles=['capture','host','content','playground','ambient-root','scroll-root','backdrop','inner','main','stage','platforms','panes','pane'];
  if(!exact(receipt,['kind','entryKey','source','renderPhase','currentRaw','completeRawSlotCount','rawOrderFromPublicProducerLists','harnessURL'])||
    receipt.kind!==descriptor.kind||receipt.entryKey!==descriptor.entryKey||!tuple(receipt.source)||
    receipt.renderPhase!==descriptor.renderPhase||receipt.harnessURL!==location.href||
    receipt.rawOrderFromPublicProducerLists!==true||receipt.completeRawSlotCount!==roles.length||owned.length!==roles.length)
    return fail('PLAYGROUND_ACTUAL_CLIENT_HEADER_CHANGED');
  const raw=receipt.currentRaw;
  if(!exact(raw,['kind','sceneReference','quantityBoundary','factoryOrCallbackReplayed','opaqueInteriorsRead','ownedOrder','ownedGraph'])||
    raw.kind!=='current-client-docs-playground-stage-raw-v1'||raw.sceneReference!==actualPayload.variant||
    raw.quantityBoundary!=='own-docs-playground-stage-only'||raw.factoryOrCallbackReplayed!==false||
    raw.opaqueInteriorsRead!==false||JSON.stringify(raw.ownedOrder)!==JSON.stringify(roles)||
    !Array.isArray(raw.ownedGraph)||raw.ownedGraph.length!==roles.length)
    return fail('PLAYGROUND_CURRENT_FACTORY_GRAPH_CHANGED');
  const records=Object.fromEntries(roles.map((role,i)=>[role,raw.ownedGraph[i]]));
  const nodes=Object.fromEntries(roles.map((role,i)=>[role,owned[i]]));
  const html='http://www.w3.org/1999/xhtml',svg='http://www.w3.org/2000/svg';
  const equal=(a,b)=>JSON.stringify(canonical(a))===JSON.stringify(canonical(b));
  const attrs=n=>Object.fromEntries(Array.from(n.attributes).map(a=>[a.name,a.value]));
  const fixedAttrs={
    host:{id:'docs-shell',class:'docs manual',style:'width: 100%; min-width: 0','data-docs-scene':actualPayload.variant},
    content:{class:'content'},playground:{class:'docs-playground not-content','data-coui-typography-tier':'desktop'},
    inner:{class:'docs-playground-inner','data-playground-component':componentName},stage:{class:'docs-playground-stage'},
    platforms:{class:'docs-playground-platforms'},panes:{class:'docs-playground-panes'},pane:{class:'docs-playground-pane'},
  };
  // Capture display/width and normal ambient root declarations are recorded
  // caller/generated inputs, not a padding premise. The typed validator holds
  // them independently of this receipt and the DOM.
  const tokenShape=t=>exact(t,['owned'])&&roles.includes(t.owned)||exact(t,['opaque'])&&(
    exact(t.opaque,['nodeType'])&&t.opaque.nodeType===3||
    exact(t.opaque,['nodeType','namespaceURI','localName'])&&t.opaque.nodeType===1&&
      typeof t.opaque.localName==='string'&&!!t.opaque.localName&&
      t.opaque.namespaceURI===(t.opaque.localName==='svg'?svg:html));
  const ownSlot=(role,index,child)=>{
    const slot=records[role].slots[index];return slot.length===1&&equal(slot[0],{owned:child});
  };
  const opaqueSlot=(role,index)=>records[role].slots[index].every(t=>Object.hasOwn(t,'opaque'));
  const grammar=()=>{
    for(const role of roles){const r=records[role];
      if(!exact(r,['role','namespaceURI','localName','attributes','slots'])||r.role!==role||r.namespaceURI!==html||
        r.localName!==(role==='content'?'section':'div')||!r.attributes||typeof r.attributes!=='object'||Array.isArray(r.attributes)||
        Object.values(r.attributes).some(v=>typeof v!=='string')||!Array.isArray(r.slots)||
        r.slots.some(s=>!Array.isArray(s)||s.some(t=>!tokenShape(t))))return false;
      if(fixedAttrs[role]&&!equal(r.attributes,fixedAttrs[role]))return false;
    }
    if(!equal(records.main.attributes,{class:'docs-playground-main'})&&
      !equal(records.main.attributes,{class:'docs-playground-main is-bare'}))return false;
    const slots={capture:1,host:1,content:1,playground:1,'ambient-root':3,'scroll-root':1,backdrop:1,inner:2,stage:2,platforms:1,panes:1,pane:1};
    if(Object.entries(slots).some(([r,n])=>records[r].slots.length!==n))return false;
    const bare=records.main.attributes.class==='docs-playground-main is-bare';
    if(records.main.slots.length!==(bare?1:2)||!ownSlot('main',0,'stage')||!bare&&!opaqueSlot('main',1))return false;
    if(!ownSlot('capture',0,'host')||!ownSlot('host',0,'content')||!ownSlot('content',0,'playground')||
      !ownSlot('ambient-root',2,'scroll-root')||!ownSlot('backdrop',0,'inner')||!ownSlot('inner',0,'main')||records.inner.slots[1].length!==0||
      !ownSlot('stage',0,'platforms')||!ownSlot('stage',1,'panes')||!ownSlot('panes',0,'pane')||
      !opaqueSlot('platforms',0)||!opaqueSlot('pane',0)||!opaqueSlot('ambient-root',0)||!opaqueSlot('ambient-root',1))return false;
    // The complete normal public Fragment has Document.html text plus the
    // app root; the head Fragment has no body nodes. Overlay has six seats.
    const app=records.playground.slots[0],overlay=records['scroll-root'].slots[0];
    return app.length===2&&equal(app[0],{opaque:{nodeType:3}})&&equal(app[1],{owned:'ambient-root'})&&
      overlay.length===6&&Object.hasOwn(overlay[0],'opaque')&&equal(overlay[1],{owned:'backdrop'})&&
      overlay.slice(2).every(t=>Object.hasOwn(t,'opaque'));
  };
  if(!grammar())return fail('PLAYGROUND_CLOSED_PUBLIC_FACTORY_REQUIRED');
  const heldNodes=owned.slice(),opaqueNodes=[];
  const match=(collect)=>{
    if(new Set(owned).size!==roles.length||reply.registryRoot!==nodes.playground||registry!==nodes.playground||
      reply.stageOwner!==nodes.stage||capture!==nodes.capture)return false;
    let opaqueIndex=0;
    for(const role of roles){
      const node=nodes[role],r=records[role];
      if(!node||!node.isConnected||node.nodeType!==1||node.namespaceURI!==r.namespaceURI||node.localName!==r.localName||
        !equal(attrs(node),r.attributes))return false;
      const tokens=r.slots.flat(),children=Array.from(node.childNodes);
      if(children.length!==tokens.length)return false;
      for(let i=0;i<tokens.length;i++){
        const child=children[i],t=tokens[i];
        if(!child||!child.isConnected||child.parentNode!==node)return false;
        if(Object.hasOwn(t,'owned')){if(child!==nodes[t.owned])return false;}
        else{
          if(child.nodeType!==t.opaque.nodeType||child.nodeType===1&&
            (child.namespaceURI!==t.opaque.namespaceURI||child.localName!==t.opaque.localName))return false;
          if(collect)opaqueNodes.push(child);else if(opaqueNodes[opaqueIndex]!==child)return false;
          opaqueIndex++;
        }
      }
    }
    return collect||opaqueIndex===opaqueNodes.length;
  };
  if(!match(true)||typedValidate(reply)!==true)return fail('PLAYGROUND_CURRENT_TYPED_BINDING_CHANGED');
  let surfaceRecord=null,validateSurface=null;
  if(Object.hasOwn(request,'docsSurfaceRequest')){
    const response=exchange.docsSurfaceResponse;
    if(!exact(response,['record','validateCurrentSample'])||typeof response.validateCurrentSample!=='function'||
      !exact(response.record,['schemaVersion','observation','readEvent'])||response.record.schemaVersion!==1||
      response.record.observation?.key!==descriptor.entryKey||response.validateCurrentSample()!==true)
      return fail('DOCS_SURFACE_CURRENT_RESPONSE_REQUIRED');
    const recordBytes=JSON.stringify(response.record),requestBytes=JSON.stringify(request.docsSurfaceRequest);
    surfaceRecord=response.record;
    validateSurface=()=>{try{return response.record===surfaceRecord&&JSON.stringify(surfaceRecord)===recordBytes&&
      JSON.stringify(request.docsSurfaceRequest)===requestBytes&&response.validateCurrentSample()===true;
    }catch(_){return false;}};
  }else if(Object.hasOwn(exchange,'docsSurfaceResponse'))return fail('DOCS_SURFACE_UNREQUESTED_RESPONSE');
  let contextOutcome=null,validateContext=null;
  if(Object.hasOwn(request,'docsContextAuditRequest')){
    const asked=request.docsContextAuditRequest,response=exchange.docsContextAuditResponse;
    const unavailable=reason=>({context:null,reason});
    if(!exact(asked,['schemaVersion','requestValueSha256'])||asked.schemaVersion!==1||
      !surfaceRecord?.readEvent||surfaceRecord.readEvent.requestSha256!==asked.requestValueSha256){
      contextOutcome=unavailable('DOCS_CONTEXT_ORIGINAL_REQUEST_CHANGED');
    }else if(!exact(response,['schemaVersion','requestValueSha256','facts','reason','validateCurrentAudit'])||
      response.schemaVersion!==1||response.requestValueSha256!==asked.requestValueSha256||
      typeof response.validateCurrentAudit!=='function'){
      contextOutcome=unavailable('DOCS_CONTEXT_CURRENT_RESPONSE_REQUIRED');
    }else{
      const facts=response.facts,reason=response.reason,validator=response.validateCurrentAudit;
      const available=exact(facts,['platform','origin','facts','checkpoint','limitations'])&&facts.platform==='web'&&reason===null;
      const failed=facts===null&&typeof reason==='string'&&reason.length>0;
      contextOutcome=available?{context:facts,reason:null}:failed?unavailable(reason):unavailable('DOCS_CONTEXT_INVALID_OUTCOME');
      const askedBytes=JSON.stringify(asked),factsBytes=JSON.stringify(facts);
      const objects=v=>{const out=[];const visit=x=>{if(x&&typeof x==='object'){out.push(x);for(const child of Object.values(x))visit(child);}};visit(v);return out;};
      const heldContext=[...objects(asked),...objects(facts)];
      validateContext=()=>{try{const now=[...objects(asked),...objects(facts)];return (
        request.docsContextAuditRequest===asked&&response.facts===facts&&response.reason===reason&&response.validateCurrentAudit===validator&&
        JSON.stringify(asked)===askedBytes&&JSON.stringify(facts)===factsBytes&&
        now.length===heldContext.length&&now.every((v,i)=>v===heldContext[i])&&validator()===true);
      }catch(_){return false;}};
      if(!validateContext())contextOutcome=unavailable('DOCS_CONTEXT_CURRENT_VALIDATION_FAILED');
    }
  }
  const graph=v=>{const out=[];const visit=x=>{if(x&&typeof x==='object'){out.push(x);for(const child of Object.values(x))visit(child);}};visit(v);return out;};
  const held=[...graph(source),...graph(descriptor),...graph(receipt),...graph(navigation)];
  const frozen=[source,descriptor,receipt,navigation].map(v=>JSON.stringify(v));
  const validateCurrentBinding=()=>{try{
    const now=[...graph(request.source),...graph(request.currentClientBoxSource),...graph(reply.receipt),...graph(request.runtimeOperationReceipt)];
    return request.requested===true&&request.source===source&&request.currentClientBoxSource===descriptor&&
      request.runtimeOperationReceipt===navigation&&request.currentSsrSource==null&&request.requiredCurrentSsrKind==null&&
      request.selector===selector&&request.layoutSelector===layoutSelector&&reply.receipt===receipt&&
      reply.capture===capture&&reply.ownedNodes===owned&&reply.validateCurrentBinding===typedValidate&&
      owned.length===heldNodes.length&&owned.every((n,i)=>n===heldNodes[i])&&
      now.length===held.length&&now.every((n,i)=>n===held[i])&&
      [source,descriptor,receipt,navigation].every((v,i)=>JSON.stringify(v)===frozen[i])&&
      location.href===navigation.navigationURL&&one(selector)===stage&&one(layoutSelector)===stage&&
      grammar()&&match(false)&&typedValidate(reply)===true&&(!validateSurface||validateSurface());
  }catch(_){return false;}};
  return {applied:true,registryResultElement:registry,fieldUnitElement:stage,paddingSource:stage,frameSource:stage,registryIsLayoutRoot:false,
    authority:'Original frozen navigation plus same normal DocsScene/content/host returns and exact mounted public factory/slot prefix; opaque interiors excluded',
    currentClientSource:receipt,clientEvidence:{ownedNodeRoles:roles,wholeOwnedPrefixValidated:true,foreignInteriorUsedForAuthority:false},validateCurrentBinding,
    ...(surfaceRecord?{docsSurfaceRecord:surfaceRecord}:{}),
    ...(contextOutcome?{docsContextAuditOutcome:contextOutcome,validateCurrentContextAudit:validateContext}:{})};
}
''';

/// The new quantity uses the same original synchronous exchange and retained
/// Dart owners. The selector below remains only the unchanged legacy sampler.
String docsSurfaceAndLegacyObservationScript(String legacyScript) =>
    '''
(request) => {
  const binding=($docsPlaygroundRequestBindingScript)(request);
  if(binding.error)throw new Error(binding.error);
  if(!binding.applied||!binding.docsSurfaceRecord||!binding.validateCurrentBinding())
    throw new Error('DOCS_SURFACE_CURRENT_RESPONSE_REQUIRED');
  const legacy=JSON.parse(($legacyScript)(request.selector));
  if(!binding.validateCurrentBinding())throw new Error('DOCS_SURFACE_CHANGED_DURING_LEGACY_READ');
  return JSON.stringify({legacy,docsSurface:binding.docsSurfaceRecord});
}
''';
