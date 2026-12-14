import 'docs_card_registry_binding.dart';
import 'docs_logical_frame_raster.dart';
import 'docs_size_binding.dart';

/// Opt-in raw allocation diagnostics on the existing exact normal owners.
/// The PNG root and the existing owner/currentness guard remain unchanged.
/// Card frontiers stop at their original top nodes; only SizeSpec's owned
/// caption Text supplies Range fragments. No paragraph/shaper proof is made.
String get docsOwnedChildLayoutRasterBindingScript {
  final script = docsLogicalFrameRasterLeaseScript(
    '''
  if(!((logicalUnitId==='documentation-size-preview-frame' &&
        sceneTag==='SizeSpec') ||
       (logicalUnitId==='whole-documentation-card' && sceneTag==='Card')) ||
     request?.source?.logicalUnitId!==logicalUnitId)
    throw Error('DOCS_OWNED_CHILD_LAYOUT_UNSUPPORTED');
  const binding=sceneTag==='SizeSpec'
    ? ($docsSizeRequestBindingScript)(request)
    : ($docsCardRegistryRequestBindingScript)(request);
  if(binding.error || binding.applied!==true ||
     typeof binding.validateCurrentBinding!=='function' ||
     !binding.validateCurrentBinding())
    throw Error(binding.error || 'DOCS_OWNED_CHILD_BINDING_REQUIRED');
$_kOwnedChildLayoutRead
''',
    readFields: 'ownedChildLayout:readOwnedChildLayout(),',
  );
  return '''
(request,logicalUnitId,sceneTag,contextProfile) => {
  const lease=($script)(request,logicalUnitId,sceneTag,contextProfile);
  let revoked=false;
  const read=()=>{
    if(revoked)throw Error('DOCS_OWNED_CHILD_LEASE_REVOKED');
    try{return lease.read();}catch(error){revoked=true;throw error;}
  };
  return Object.freeze({root:lease.root,read,finish:()=>{
    try{
      if(revoked)throw Error('DOCS_OWNED_CHILD_LEASE_REVOKED');
      return lease.finish();
    }finally{revoked=true;}
  }});
}
''';
}

const _kOwnedChildLayoutRead = r'''
  const owner=binding.frameSource;
  const roles=[],captions=[];
  const add=(role,node,{opaque=false}={})=>{
    if(!node || !node.isConnected ||
       !(node instanceof Element) && !(opaque && node.nodeType===3))
      throw Error('DOCS_OWNED_CHILD_NODE_REQUIRED');
    roles.push({role,node,parent:node.parentNode,opaque});
  };
  if(sceneTag==='SizeSpec'){
    // The original binder has already proved every figure, caption, code and
    // Text edge, including original row order. Never enter preview interiors.
    add('preview-frame',owner);
    Array.from(owner.children).forEach((figure,index)=>{
      const preview=figure.children[0],caption=figure.children[1];
      const code=caption.children[0],text=code.childNodes[0];
      if(text?.nodeType!==3 || text.parentNode!==code)
        throw Error('DOCS_SIZE_OWNED_CAPTION_TEXT_REQUIRED');
      add('row:'+index,figure);
      add('preview-root:'+index,preview,{opaque:true});
      add('caption:'+index,caption);add('caption-code:'+index,code);
      captions.push({index,text,parent:code});
    });
  }else{
    // Exact direct child order is already closed by the original Card binder.
    // These source-declared branches name wrappers; values never select nodes.
    const raw=request.currentSsrSource.currentRaw;
    const attributes=raw.originalSceneInput.attributes;
    const parts=Array.from(owner.children);let at=0;
    add('whole-card',owner);add('media-wrapper',parts[at++]);
    if(attributes.eyebrow!=null)add('eyebrow-wrapper',parts[at++]);
    if(attributes.title!=null)add('head-wrapper',parts[at++]);
    add('body-wrapper',parts[at++]);
    if(attributes.href!=null && attributes.more!=null){
      const more=parts[at++];add('more-wrapper',more);
      add('arrow-wrapper',more.children[more.children.length-1]);
    }
    if(at!==parts.length)throw Error('DOCS_CARD_OWNED_ROSTER_CHANGED');
    const elements=t=>t.children.filter(c=>c.nodeType===1);
    const host=elements(raw.capture)[0],section=elements(host)[0];
    const registry=elements(section)[0],card=elements(registry)[0];
    const frontiers=(node,tree)=>{
      const children=Array.from(node.childNodes);
      tree.children.forEach((child,index)=>{
        const actual=children[index];
        if(Object.hasOwn(child,'opaqueNode')){
          const frontier=raw.opaqueFrontiers[child.opaqueNode];
          add('frontier:'+frontier.purpose+':'+child.frontierNode,
            actual,{opaque:true});
          // Do not read this root's children, text or paragraph descendants.
        }else if(child.nodeType===1){frontiers(actual,child);}
      });
    };
    frontiers(owner,card);
  }
  const styleNames=[
    'display','position','box-sizing','width','height','min-width','min-height',
    'max-width','max-height','padding-top','padding-right','padding-bottom',
    'padding-left','margin-top','margin-right','margin-bottom','margin-left',
    'border-top-width','border-right-width','border-bottom-width',
    'border-left-width','gap','row-gap','column-gap','align-items',
    'justify-content','flex-direction','flex-wrap','transform','zoom',
    'font-family','font-weight','font-size','line-height','letter-spacing',
    'direction','writing-mode','text-size-adjust','-webkit-text-size-adjust'
  ];
  const geometry=node=>{
    const r=Element.prototype.getBoundingClientRect.call(node);
    const value={x:r.x,y:r.y,width:r.width,height:r.height};
    if(!Object.values(value).every(Number.isFinite))
      throw Error('DOCS_OWNED_CHILD_FINITE_RECT_REQUIRED');
    return value;
  };
  const box=(value,origin)=>({raw:value,relativeToFrame:{
    x:value.x-origin.x,y:value.y-origin.y,
    width:value.width,height:value.height}});
  const language=node=>{
    for(let current=node;current;current=current.parentElement){
      const value=current.getAttribute('lang');if(value!==null)return value;
    }
    return null;
  };
  const readOwnedChildLayout=()=>{
    if(!binding.validateCurrentBinding())
      throw Error('DOCS_OWNED_CHILD_SOURCE_CHANGED');
    const origin=geometry(owner);
    const rows=roles.map(({role,node,parent,opaque})=>{
      if(!node.isConnected || node.parentNode!==parent)
        throw Error('DOCS_OWNED_CHILD_EDGE_CHANGED');
      if(!(node instanceof Element))return {role,nodeType:node.nodeType,
        opaque:true,observation:'opaque-text-root-not-consumed'};
      const style=getComputedStyle(node);
      const rawStyle=Object.fromEntries(styleNames.map(name=>{
        const value=style.getPropertyValue(name);
        if(typeof value!=='string')
          throw Error('DOCS_OWNED_CHILD_RAW_CSS_REQUIRED');
        return [name,value];
      }));
      return {role,nodeType:1,localName:node.localName,opaque,
        rect:box(geometry(node),origin),rawStyle,DOMLanguage:language(node),
        usedParagraphStyleOrLocaleProved:false};
    });
    const fragments=captions.map(({index,text,parent})=>{
      if(!text.isConnected || text.parentNode!==parent)
        throw Error('DOCS_SIZE_CAPTION_TEXT_CHANGED');
      const range=document.createRange();range.selectNodeContents(text);
      const rects=Array.from(range.getClientRects(),r=>{
        const value={x:r.x,y:r.y,width:r.width,height:r.height};
        if(!Object.values(value).every(Number.isFinite))
          throw Error('DOCS_SIZE_FINITE_TEXT_FRAGMENT_REQUIRED');
        return box(value,origin);
      });
      return {index,UTF16Length:text.data.length,text:text.data,
        kind:'owned-Text-Range-fragments',rects,lineMetricsProved:false};
    });
    const visual=globalThis.visualViewport;
    const visualScale=visual?visual.scale:null;
    if(visualScale!==null && !Number.isFinite(visualScale))
      throw Error('DOCS_OWNED_CHILD_FINITE_VISUAL_SCALE_REQUIRED');
    return {kind:'docs-owned-child-layout-raw-v1',sceneTag,rows,
      ownedCaptionFragments:fragments,visualViewportScale:visualScale,
      coordinateUnit:'CSS-px',PNGProcessingApplied:false,
      computedLineHeightNormalKeptRaw:true,
      opaqueCardInteriorsRead:false,usedShaperLocaleOrTextScalerProved:false,
      sourceAuthenticated:false,sharedCaseAuthenticated:false,
      sharedFrameProved:false,constraintCorrespondenceProved:false,
      textScaleEquivalenceProved:false,cropCorrespondenceProved:false,
      wholePaintExtentProved:false,pairEligible:false};
  };
''';
