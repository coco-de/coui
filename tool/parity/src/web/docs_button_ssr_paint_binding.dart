import 'dart:convert';

import 'package:coui_core/coui_core.dart'
    show CoreButtonShape, CoreButtonVariant, CoreComponentSize;

import 'docs_card_registry_binding.dart';
import 'docs_logical_frame_raster.dart';
import 'docs_size_binding.dart';

/// Distinct static-SSR correspondence. No client Element/State identity is
/// inferred from serialized data. The original frame resolver runs first.
/// A same-markup replacement before acquisition is historically unknowable;
/// after acquisition these exact runtime roots and source records are retained.
String get docsButtonSsrPaintBindingScript {
  final variants = jsonEncode(
    CoreButtonVariant.values.map((value) => value.name).toList(),
  );
  final sizes = jsonEncode(
    CoreComponentSize.values.map((value) => value.name).toList(),
  );
  final shapes = jsonEncode(
    CoreButtonShape.values.map((value) => value.name).toList(),
  );
  return '''
(request) => {
  const unit=request?.source?.logicalUnitId;
  const size=unit==='documentation-size-preview-frame';
  if(!size && unit!=='whole-documentation-card')
    throw Error('DOCS_BUTTON_SSR_FRAME_UNSUPPORTED');
  const frame=size ? ($docsSizeRequestBindingScript)(request)
    : ($docsCardRegistryRequestBindingScript)(request);
  if(frame.error || frame.applied!==true ||
     typeof frame.validateCurrentBinding!=='function' ||
     !frame.validateCurrentBinding())
    throw Error(frame.error || 'DOCS_BUTTON_SSR_CURRENT_FRAME_REQUIRED');
  const source=request.currentDocsButtonPaintSource;
  const old=request.currentSsrSource,raw=old.currentRaw;
  const flags=['sourceAuthenticated','sharedCaseAuthenticated',
    'sharedFrameProved','constraintCorrespondenceProved',
    'textScaleEquivalenceProved','cropCorrespondenceProved',
    'wholePaintExtentProved','pairEligible'];
  const exact=(value,keys)=>value && typeof value==='object' &&
    !Array.isArray(value) && Object.keys(value).length===keys.length &&
    keys.every(key=>Object.hasOwn(value,key));
  const sourceKeys=['kind','entryKey','sceneTag','sceneReference',
    'logicalUnitId','frameKind','currentFrameRaw','roots',
    'suppliedInteriorsRead','liveClientElementIdentityProved',
    ...flags,'harnessURL'];
  if(!exact(source,sourceKeys) ||
     source.kind!=='canonical-ssr-docs-button-paint-root-v1' ||
     source.entryKey!==old.entryKey ||
     source.sceneTag!==(size?'SizeSpec':'Card') ||
     source.sceneReference!==raw.sceneReference ||
     source.logicalUnitId!==unit ||
     !source.entryKey.startsWith('button-'+source.sceneReference+'-') ||
     source.frameKind!==old.kind ||
     source.frameKind!==request.requiredCurrentSsrKind ||
     source.harnessURL!==location.href || source.harnessURL!==old.harnessURL ||
     JSON.stringify(source.currentFrameRaw)!==JSON.stringify(raw) ||
     source.suppliedInteriorsRead!==false ||
     source.liveClientElementIdentityProved!==false ||
     flags.some(key=>source[key]!==false) ||
     !Array.isArray(source.roots) || source.roots.length!==(size?6:1) ||
     size && (raw.component!=='button' || raw.rowCount!==6))
    throw Error('DOCS_BUTTON_SSR_EXACT_COMPANION_REQUIRED');
  const variants=$variants;
  const sizes=$sizes;
  const shapes=$shapes;
  const attributes=node=>Object.fromEntries(
    Array.from(node.attributes,attribute=>[attribute.name,attribute.value]));
  const sameAttributes=(node,expected)=>{
    const actual=attributes(node);
    return Object.keys(actual).length===Object.keys(expected).length &&
      Object.keys(expected).every(key=>actual[key]===expected[key]);
  };
  const frameRoot=frame.frameSource,roots=[],parents=[];
  const shape=(node,declared)=>node instanceof Element && node.isConnected &&
    node.nodeType===declared.nodeType &&
    node.namespaceURI===declared.namespaceURI &&
    node.localName===declared.localName &&
    sameAttributes(node,declared.attributes);
  for(let index=0;index<source.roots.length;index++){
    const row=source.roots[index],button=row?.button,root=row?.root;
    const path=size?[index,0]:[0,0];
    if(!exact(row,['role','pathFromFrame','button','root']) ||
       row.role!==(size?'size-row:'+index+'.preview':'card-preview') ||
       !Array.isArray(row.pathFromFrame) || row.pathFromFrame.length!==2 ||
       row.pathFromFrame.some((value,i)=>value!==path[i]) ||
       !exact(button,['variant','size','shape','tag','expanded','enabled',
         'href','external']) || !variants.includes(button.variant) ||
       !sizes.includes(button.size) || !shapes.includes(button.shape) ||
       !['button','a'].includes(button.tag) ||
       typeof button.expanded!=='boolean' ||
       typeof button.external!=='boolean' ||
       button.enabled!==null && typeof button.enabled!=='boolean' ||
       button.href!==null && typeof button.href!=='string' ||
       !exact(root,['nodeType','namespaceURI','localName','attributes']) ||
       root.nodeType!==1 ||
       root.namespaceURI!=='http://www.w3.org/1999/xhtml' ||
       root.localName!==button.tag || !root.attributes ||
       typeof root.attributes!=='object' || Array.isArray(root.attributes) ||
       Object.values(root.attributes).some(value=>typeof value!=='string'))
      throw Error('DOCS_BUTTON_SSR_ROOT_ROSTER_REQUIRED');
    let node=frameRoot;
    for(const ordinal of path){
      const children=Array.from(node.children);
      parents.push({node,children});
      const child=children[ordinal];
      if(!(child instanceof Element) || child.parentElement!==node ||
         child.parentNode!==node)
        throw Error('DOCS_BUTTON_SSR_ORIGINAL_EDGE_REQUIRED');
      node=child;
    }
    if(!shape(node,root) || roots.some(held=>held.node===node))
      throw Error('DOCS_BUTTON_SSR_ORIGINAL_ROOT_REQUIRED');
    roots.push({node,parent:node.parentNode,declared:root,row});
    // Stop here. Neither root.children nor leading/child/trailing is consumed.
  }
  const records=value=>value && typeof value==='object'
    ? [value,...Object.values(value).flatMap(records)] : [];
  const heldRecords=records(source),sourceJSON=JSON.stringify(source);
  let closed=false,revoked=false,checking=false,reading=false,heldPaint;
  const validateCurrentBinding=()=>{
    if(closed || revoked || checking){revoked=true;return false;}
    checking=true;let valid=false;
    try{
      const now=records(request.currentDocsButtonPaintSource);
      valid=request.currentDocsButtonPaintSource===source &&
        source.harnessURL===location.href &&
        JSON.stringify(source)===sourceJSON &&
        now.length===heldRecords.length &&
        now.every((value,index)=>value===heldRecords[index]) &&
        frame.frameSource===frameRoot && frame.fieldUnitElement===frameRoot &&
        frame.validateCurrentBinding() &&
        parents.every(held=>held.node.isConnected &&
          held.children.length===held.node.children.length &&
          held.children.every((node,index)=>
            node===held.node.children[index])) &&
        roots.every(held=>held.node.parentNode===held.parent &&
          held.node.parentElement===held.parent &&
          shape(held.node,held.declared));
      return valid && !revoked && !closed;
    }catch(_){return false;}
    finally{checking=false;if(!valid)revoked=true;}
  };
  const cssNames=['background-color','border-top-color','border-right-color',
    'border-bottom-color','border-left-color','border-top-width',
    'border-right-width','border-bottom-width','border-left-width',
    'border-top-left-radius','border-top-right-radius',
    'border-bottom-right-radius','border-bottom-left-radius','box-shadow',
    'color','font-family','font-size','font-weight','letter-spacing',
    'line-height','opacity','outline-color','outline-style','outline-width',
    'outline-offset','padding-top','padding-right','padding-bottom',
    'padding-left','width','height','display','visibility','transform'];
  const geometry=node=>{
    const r=Element.prototype.getBoundingClientRect.call(node);
    const result={x:r.x,y:r.y,width:r.width,height:r.height};
    if(!Object.values(result).every(Number.isFinite))
      throw Error('DOCS_BUTTON_SSR_FINITE_RECT_REQUIRED');
    return result;
  };
  const readButtonPaintRoots=()=>{
    if(reading){revoked=true;throw Error('DOCS_BUTTON_SSR_READ_REENTRY');}
    reading=true;
    try{
      if(!validateCurrentBinding())
        throw Error('DOCS_BUTTON_SSR_SOURCE_CHANGED');
      const origin=geometry(frameRoot);
      const rows=roots.map(held=>{
        const box=geometry(held.node),css=getComputedStyle(held.node);
        const rawCSS=Object.fromEntries(cssNames.map(name=>{
          const value=css.getPropertyValue(name);
          if(typeof value!=='string')
            throw Error('DOCS_BUTTON_SSR_RAW_CSS_REQUIRED');
          return [name,value];
        }));
        return {role:held.row.role,pathFromFrame:held.row.pathFromFrame,
          button:held.row.button,rect:{raw:box,relativeToFrame:{
            x:box.x-origin.x,y:box.y-origin.y,
            width:box.width,height:box.height}},rawCSS};
      });
      const value={kind:'ssr-button-paint-root-diagnostics-v1',
        sourceKind:source.kind,sceneTag:source.sceneTag,roots:rows,
        scope:'own-root-computed-CSS-and-border-rect-only',
        suppliedInteriorsRead:false,liveClientElementIdentityProved:false,
        liveClientStateProved:false,textOrGlyphProved:false,
        wholeShadowExtentProved:false,preAcquisitionNodeHistoryProved:false,
        ...Object.fromEntries(flags.map(key=>[key,false]))};
      const json=JSON.stringify(value);
      if(!validateCurrentBinding())
        throw Error('DOCS_BUTTON_SSR_SOURCE_CHANGED');
      if(heldPaint!==undefined && json!==heldPaint)
        throw Error('DOCS_BUTTON_SSR_PAINT_DIAGNOSTIC_CHANGED');
      heldPaint=json;return value;
    }catch(error){revoked=true;throw error;}
    finally{reading=false;}
  };
  if(!validateCurrentBinding())throw Error('DOCS_BUTTON_SSR_SOURCE_CHANGED');
  return Object.freeze({...frame,validateCurrentBinding,readButtonPaintRoots,
    closeButtonPaintRoots:()=>{closed=true;}});
}
''';
}

/// Adds diagnostics to the existing before/after frame lease. The retained
/// frame/PNG root is never replaced by an observed Button root.
String get docsButtonSsrPaintRasterBindingScript {
  final script = docsLogicalFrameRasterLeaseScript(
    '''
  const binding=($docsButtonSsrPaintBindingScript)(request);
  if(binding.frameSource!==binding.fieldUnitElement ||
     request.currentDocsButtonPaintSource.sceneTag!==sceneTag ||
     request.currentDocsButtonPaintSource.logicalUnitId!==logicalUnitId)
    throw Error('DOCS_BUTTON_SSR_FRAME_CORRESPONDENCE_REQUIRED');
''',
    readFields: 'buttonPaintRoots:binding.readButtonPaintRoots(),',
    finishBinding: 'binding.closeButtonPaintRoots();',
  );
  return '''
(request,logicalUnitId,sceneTag,contextProfile) => {
  const lease=($script)(request,logicalUnitId,sceneTag,contextProfile);
  let revoked=false;
  const read=()=>{
    if(revoked)throw Error('DOCS_BUTTON_SSR_LEASE_REVOKED');
    try{return lease.read();}catch(error){revoked=true;throw error;}
  };
  return Object.freeze({root:lease.root,read,finish:()=>{
    try{
      if(revoked)throw Error('DOCS_BUTTON_SSR_LEASE_REVOKED');
      return lease.finish();
    }finally{revoked=true;}
  }});
}
''';
}
