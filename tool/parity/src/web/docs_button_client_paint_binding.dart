import 'dart:convert';

import 'package:coui_core/coui_core.dart'
    show CoreButtonShape, CoreButtonVariant, CoreComponentSize;

import '../model/box_observation_source_spec.dart';
import 'docs_logical_frame_raster.dart';

/// Acquires the actual normal client reply before any geometry or CSS read.
/// Serialized SSR data never substitutes for the retained DOM references.
String get docsButtonClientPaintBindingScript => _kBinding
    .replaceAll(
      '__SOURCE_TUPLES__',
      jsonEncode([
        BoxObservationSourceSpec.docsSizePreview.toJson(),
        BoxObservationSourceSpec.wholeDocCard.toJson(),
      ]),
    )
    .replaceAll(
      '__VARIANTS__',
      jsonEncode(CoreButtonVariant.values.map((value) => value.name).toList()),
    )
    .replaceAll(
      '__SIZES__',
      jsonEncode(CoreComponentSize.values.map((value) => value.name).toList()),
    )
    .replaceAll(
      '__SHAPES__',
      jsonEncode(CoreButtonShape.values.map((value) => value.name).toList()),
    );

const _kBinding = r'''
(request) => {
  const kind='canonical-client-docs-button-paint-root-v1';
  const event='coui-parity-current-docs-button-paint-roots';
  const tuples=__SOURCE_TUPLES__;
  const source=request?.source,descriptor=request?.currentClientBoxSource;
  const expected=tuples.find(value=>value.logicalUnitId===source?.logicalUnitId);
  const exact=(value,keys)=>value && typeof value==='object' &&
    !Array.isArray(value) && Object.keys(value).length===keys.length &&
    keys.every(key=>Object.hasOwn(value,key));
  const list=value=>Array.isArray(value) && Object.keys(value).length===value.length &&
    Object.keys(value).every((key,index)=>key===String(index));
  const tuple=value=>expected && exact(value,Object.keys(expected)) &&
    Object.keys(expected).every(key=>value[key]===expected[key]);
  if(request?.requested!==true || !tuple(source) ||
     request.currentSsrSource!=null || request.requiredCurrentSsrKind!=null ||
     !exact(descriptor,['kind','entryKey','source','renderPhase']) ||
     descriptor.kind!==kind || descriptor.renderPhase!=='client-settled' ||
     !tuple(descriptor.source) || typeof descriptor.entryKey!=='string' ||
     !descriptor.entryKey)
    throw Error('DOCS_BUTTON_CLIENT_EXACT_REQUEST_REQUIRED');
  const size=source.logicalUnitId==='documentation-size-preview-frame';
  const sceneTag=size?'SizeSpec':'Card';
  const canonical=value=>Array.isArray(value)?value.map(canonical):
    value && typeof value==='object'?Object.fromEntries(
      Object.keys(value).sort().map(key=>[key,canonical(value[key])])):value;
  const equal=(a,b)=>JSON.stringify(canonical(a))===JSON.stringify(canonical(b));
  const url=location.href;
  let config;
  try{config=JSON.parse(decodeURIComponent(location.hash.slice(1)));}
  catch(_){throw Error('DOCS_BUTTON_CLIENT_ACTUAL_CONFIG_REQUIRED');}
  if(!config || typeof config!=='object' || Array.isArray(config) ||
     config.key!==descriptor.entryKey || config.component!=='button' ||
     typeof config.variant!=='string' || !/^docs-v2-[0-9a-f]{32}$/.test(config.variant) ||
     config.scene?.tag!==sceneTag ||
     !equal(config.currentClientBoxSource,descriptor))
    throw Error('DOCS_BUTTON_CLIENT_ACTUAL_CONFIG_CHANGED');
  const selector=request.selector,layoutSelector=request.layoutSelector;
  if(typeof selector!=='string' || !selector ||
     typeof layoutSelector!=='string' || !layoutSelector)
    throw Error('DOCS_BUTTON_CLIENT_SELECTORS_REQUIRED');
  const one=value=>{
    try{const nodes=Array.from(document.querySelectorAll(value));
      return nodes.length===1?nodes[0]:null;}catch(_){return null;}
  };
  const selected=one(selector);
  if(!(selected instanceof Element) || selected!==one(layoutSelector))
    throw Error('DOCS_BUTTON_CLIENT_ORIGINAL_FRAME_REQUIRED');
  const captures=Array.from(document.querySelectorAll('[data-parity-key]')).filter(
    node=>node.getAttribute('data-parity-key')===descriptor.entryKey &&
      node.getAttribute('data-parity-client-key')===descriptor.entryKey);
  if(captures.length!==1)
    throw Error('DOCS_BUTTON_CLIENT_ORIGINAL_CAPTURE_REQUIRED');
  const capture=captures[0],exchange={request:descriptor};
  capture.dispatchEvent(new CustomEvent(event,{detail:exchange,bubbles:false}));
  if(exchange.error)throw Error(exchange.error);
  const reply=exchange.response;
  if(!exact(reply,['receipt','capture','layoutRoot','roots','validateCurrentBinding']) ||
     reply.capture!==capture || !(reply.layoutRoot instanceof Element) ||
     !list(reply.roots) || typeof reply.validateCurrentBinding!=='function')
    throw Error('DOCS_BUTTON_CLIENT_ACTUAL_TYPED_REPLY_REQUIRED');
  const receipt=reply.receipt,frameRoot=reply.layoutRoot;
  const runtimeRoots=reply.roots,typedValidate=reply.validateCurrentBinding;
  const flags=['sourceAuthenticated','sharedCaseAuthenticated','sharedFrameProved',
    'constraintCorrespondenceProved','textScaleEquivalenceProved',
    'cropCorrespondenceProved','wholePaintExtentProved','pairEligible'];
  if(!exact(receipt,['kind','entryKey','source','renderPhase','harnessURL',
       'runtimeGeneration','normalFactoryCalls','currentRaw','suppliedInteriorsRead',...flags]) ||
     receipt.kind!==kind || receipt.entryKey!==descriptor.entryKey ||
     !tuple(receipt.source) || receipt.renderPhase!=='client-settled' ||
     receipt.harnessURL!==url || receipt.runtimeGeneration!==1 ||
     receipt.normalFactoryCalls!==1 || receipt.suppliedInteriorsRead!==false ||
     flags.some(key=>receipt[key]!==false))
    throw Error('DOCS_BUTTON_CLIENT_CURRENT_RECEIPT_REQUIRED');
  const raw=receipt.currentRaw;
  if(!exact(raw,['kind','sceneTag','sceneReference','component','logicalUnitId','frame','roots']) ||
     raw.kind!=='current-client-docs-button-paint-roots-v1' ||
     raw.sceneTag!==sceneTag || raw.sceneReference!==config.variant ||
     raw.component!=='button' || raw.logicalUnitId!==source.logicalUnitId ||
     !descriptor.entryKey.startsWith('button-'+raw.sceneReference+'-') ||
     !list(raw.roots) || raw.roots.length!==(size?6:1) ||
     runtimeRoots.length!==raw.roots.length)
    throw Error('DOCS_BUTTON_CLIENT_CURRENT_ROOT_ROSTER_REQUIRED');
  const variants=__VARIANTS__,sizes=__SIZES__,shapes=__SHAPES__;
  const attrs=node=>Object.fromEntries(Array.from(node.attributes,
    attribute=>[attribute.name,attribute.value]));
  const nodeData=value=>exact(value,['nodeType','namespaceURI','localName','attributes']) &&
    value.nodeType===1 && value.namespaceURI==='http://www.w3.org/1999/xhtml' &&
    typeof value.localName==='string' && !!value.localName && value.attributes &&
    typeof value.attributes==='object' && !Array.isArray(value.attributes) &&
    Object.values(value.attributes).every(item=>typeof item==='string');
  const shape=(node,data)=>node instanceof Element && node.isConnected &&
    node.nodeType===data.nodeType && node.namespaceURI===data.namespaceURI &&
    node.localName===data.localName && equal(attrs(node),data.attributes);
  if(!nodeData(raw.frame) || !shape(frameRoot,raw.frame) ||
     (size ? selected.children.length!==2 || selected.children[0]!==frameRoot
       : selected!==frameRoot))
    throw Error('DOCS_BUTTON_CLIENT_ACTUAL_LAYOUT_ROOT_REQUIRED');
  const ancestors=[];let ancestor=frameRoot;
  while(ancestor!==capture){
    if(!(ancestor instanceof Element) || !ancestor.isConnected ||
       ancestors.some(held=>held.node===ancestor))
      throw Error('DOCS_BUTTON_CLIENT_CAPTURE_EDGE_REQUIRED');
    ancestors.push({node:ancestor,parent:ancestor.parentNode});
    if(ancestor.parentNode!==ancestor.parentElement)
      throw Error('DOCS_BUTTON_CLIENT_CAPTURE_EDGE_REQUIRED');
    ancestor=ancestor.parentElement;
  }
  const captureParent=capture.parentNode,parents=[],roots=[];
  for(let index=0;index<raw.roots.length;index++){
    const row=raw.roots[index],owned=runtimeRoots[index];
    const path=size?[index,0]:[0,0],role=size?'size-row:'+index+'.preview':'card-preview';
    const button=row?.button;
    if(!exact(row,['role','pathFromFrame','button','root']) || row.role!==role ||
       !list(row.pathFromFrame) || row.pathFromFrame.length!==2 ||
       row.pathFromFrame.some((value,i)=>value!==path[i]) ||
       !exact(button,['variant','size','shape','tag','expanded','enabled','href','external']) ||
       !variants.includes(button.variant) || !sizes.includes(button.size) ||
       !shapes.includes(button.shape) || !['button','a'].includes(button.tag) ||
       typeof button.expanded!=='boolean' || typeof button.external!=='boolean' ||
       button.enabled!==null && typeof button.enabled!=='boolean' ||
       button.href!==null && typeof button.href!=='string' ||
       !nodeData(row.root) || row.root.localName!==button.tag ||
       !exact(owned,['role','node']) || owned.role!==role ||
       !(owned.node instanceof Element))
      throw Error('DOCS_BUTTON_CLIENT_ORIGINAL_ROLE_REQUIRED');
    let node=frameRoot;
    for(const ordinal of path){
      const children=Array.from(node.children),child=children[ordinal];
      parents.push({node,children});
      if(!(child instanceof Element) || child.parentNode!==node || child.parentElement!==node)
        throw Error('DOCS_BUTTON_CLIENT_ORIGINAL_ROOT_EDGE_REQUIRED');
      node=child;
    }
    if(node!==owned.node || !shape(node,row.root) || roots.some(held=>held.node===node))
      throw Error('DOCS_BUTTON_CLIENT_ACTUAL_ROOT_IDENTITY_REQUIRED');
    roots.push({node,parent:node.parentNode,owned,row});
    // Stop at each original Button root. Never read its children or Text.
  }
  const records=value=>value && typeof value==='object'
    ? [value,...Object.values(value).flatMap(records)]:[];
  const heldRecords=[...records(source),...records(descriptor),...records(receipt)];
  const frozen=[source,descriptor,receipt].map(value=>JSON.stringify(value));
  let closed=false,revoked=false,checking=false,reading=false,heldPaint;
  const validateCurrentBinding=()=>{
    if(closed || revoked || checking){revoked=true;return false;}
    checking=true;let valid=false;
    try{
      const now=[...records(request.source),...records(request.currentClientBoxSource),
        ...records(reply.receipt)];
      valid=request.requested===true && request.source===source &&
        request.currentClientBoxSource===descriptor && request.currentSsrSource==null &&
        request.requiredCurrentSsrKind==null && request.selector===selector &&
        request.layoutSelector===layoutSelector && exchange.request===descriptor &&
        exchange.response===reply && !exchange.error &&
        exact(reply,['receipt','capture','layoutRoot','roots','validateCurrentBinding']) &&
        reply.receipt===receipt &&
        reply.capture===capture && reply.layoutRoot===frameRoot && reply.roots===runtimeRoots &&
        reply.validateCurrentBinding===typedValidate && now.length===heldRecords.length &&
        now.every((value,index)=>value===heldRecords[index]) &&
        [source,descriptor,receipt].every((value,index)=>JSON.stringify(value)===frozen[index]) &&
        location.href===url && capture.isConnected && capture.parentNode===captureParent &&
        capture.getAttribute('data-parity-key')===descriptor.entryKey &&
        capture.getAttribute('data-parity-client-key')===descriptor.entryKey &&
        one(selector)===selected && one(layoutSelector)===selected && shape(frameRoot,raw.frame) &&
        (size ? selected.children.length===2 && selected.children[0]===frameRoot : selected===frameRoot) &&
        ancestors.every(held=>held.node.isConnected && held.node.parentNode===held.parent &&
          held.node.parentElement===held.parent) &&
        parents.every(held=>held.node.isConnected && held.node.children.length===held.children.length &&
          held.children.every((node,index)=>held.node.children[index]===node)) &&
        list(raw.roots) && list(runtimeRoots) && runtimeRoots.length===roots.length &&
        roots.every((held,index)=>list(held.row.pathFromFrame) &&
          exact(held.owned,['role','node']) &&
          runtimeRoots[index]===held.owned && held.owned.node===held.node &&
          held.owned.role===held.row.role && held.node.parentNode===held.parent &&
          held.node.parentElement===held.parent && shape(held.node,held.row.root)) &&
        typedValidate(reply)===true;
      return valid && !closed && !revoked;
    }catch(_){return false;}
    finally{checking=false;if(!valid)revoked=true;}
  };
  // Typed route validation is mandatory before the first CSS or rectangle read.
  if(!validateCurrentBinding())throw Error('DOCS_BUTTON_CLIENT_SOURCE_CHANGED');
  const cssNames=['background-color','border-top-color','border-right-color',
    'border-bottom-color','border-left-color','border-top-width','border-right-width',
    'border-bottom-width','border-left-width','border-top-left-radius','border-top-right-radius',
    'border-bottom-right-radius','border-bottom-left-radius','box-shadow','color','font-family',
    'font-size','font-weight','letter-spacing','line-height','opacity','outline-color',
    'outline-style','outline-width','outline-offset','padding-top','padding-right',
    'padding-bottom','padding-left','width','height','display','visibility','transform'];
  const geometry=node=>{
    const rect=Element.prototype.getBoundingClientRect.call(node);
    const value={x:rect.x,y:rect.y,width:rect.width,height:rect.height};
    if(!Object.values(value).every(Number.isFinite))
      throw Error('DOCS_BUTTON_CLIENT_FINITE_RECT_REQUIRED');
    return value;
  };
  const readClientButtonPaintRoots=()=>{
    if(reading){revoked=true;throw Error('DOCS_BUTTON_CLIENT_READ_REENTRY');}
    reading=true;
    try{
      if(!validateCurrentBinding())throw Error('DOCS_BUTTON_CLIENT_SOURCE_CHANGED');
      const origin=geometry(frameRoot);
      const rows=roots.map(held=>{
        const box=geometry(held.node),css=getComputedStyle(held.node);
        const rawCSS=Object.fromEntries(cssNames.map(name=>{
          const value=css.getPropertyValue(name);
          if(typeof value!=='string')throw Error('DOCS_BUTTON_CLIENT_RAW_CSS_REQUIRED');
          return [name,value];
        }));
        return {role:held.row.role,pathFromFrame:[...held.row.pathFromFrame],
          button:{...held.row.button},rect:{raw:box,relativeToFrame:{
            x:box.x-origin.x,y:box.y-origin.y,width:box.width,height:box.height}},rawCSS};
      });
      const value={kind:'client-button-paint-root-diagnostics-v1',sourceKind:kind,
        sceneTag,roots:rows,scope:'actual-client-own-root-CSS-and-border-rect-only',
        runtimeGeneration:receipt.runtimeGeneration,normalFactoryCalls:receipt.normalFactoryCalls,
        suppliedInteriorsRead:false,actualClientDomReferencesRetained:true,
        liveClientStateProved:false,textOrGlyphProved:false,wholeShadowExtentProved:false,
        preAcquisitionNodeHistoryProved:false,...Object.fromEntries(flags.map(key=>[key,false]))};
      const json=JSON.stringify(value);
      if(!validateCurrentBinding())throw Error('DOCS_BUTTON_CLIENT_SOURCE_CHANGED');
      if(heldPaint!==undefined && json!==heldPaint)
        throw Error('DOCS_BUTTON_CLIENT_PAINT_DIAGNOSTIC_CHANGED');
      heldPaint=json;return value;
    }catch(error){revoked=true;throw error;}
    finally{reading=false;}
  };
  return Object.freeze({applied:true,registryResultElement:selected,
    fieldUnitElement:frameRoot,frameSource:frameRoot,validateCurrentBinding,
    currentClientSource:receipt,readClientButtonPaintRoots,
    closeClientButtonPaintRoots:()=>{closed=true;}});
}
''';

/// Shares the original frame geometry, context and one-shot PNG lease.
String get docsButtonClientPaintRasterBindingScript {
  final script = docsLogicalFrameRasterLeaseScript(
    '''
  const binding=($docsButtonClientPaintBindingScript)(request);
  if(request.source.logicalUnitId!==logicalUnitId ||
     binding.currentClientSource.currentRaw.sceneTag!==sceneTag)
    throw Error('DOCS_BUTTON_CLIENT_FRAME_CORRESPONDENCE_REQUIRED');
''',
    readFields: 'clientButtonPaintRoots:binding.readClientButtonPaintRoots(),',
    finishBinding: 'binding.closeClientButtonPaintRoots();',
  );
  return '''
(request,logicalUnitId,sceneTag,contextProfile) => {
  const lease=($script)(request,logicalUnitId,sceneTag,contextProfile);
  let revoked=false;
  const read=()=>{
    if(revoked)throw Error('DOCS_BUTTON_CLIENT_LEASE_REVOKED');
    try{return lease.read();}catch(error){revoked=true;throw error;}
  };
  return Object.freeze({root:lease.root,read,finish:()=>{
    try{
      if(revoked)throw Error('DOCS_BUTTON_CLIENT_LEASE_REVOKED');
      return lease.finish();
    }finally{revoked=true;}
  }});
}
''';
}
