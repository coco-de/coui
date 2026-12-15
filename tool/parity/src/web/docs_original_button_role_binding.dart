/// A distinct normal-client role exchange. JSON is completed local history;
/// only the actual producer's typed validator supplies live owner checks.
String get docsOriginalButtonRoleBindingScript => _kBinding;

const _kBinding = r'''
(roleCase,contextProfile=null) => {
  const event='coui-parity-current-docs-button-consumed-roles';
  const exact=(v,keys)=>v!==null && typeof v==='object' && !Array.isArray(v) &&
    Object.keys(v).length===keys.length && keys.every(k=>Object.hasOwn(v,k));
  const list=v=>Array.isArray(v) && Object.keys(v).length===v.length &&
    Object.keys(v).every((k,i)=>k===String(i));
  const canonical=v=>Array.isArray(v)?v.map(canonical):
    v && typeof v==='object'?Object.fromEntries(Object.keys(v).sort()
      .map(k=>[k,canonical(v[k])])):v;
  const equal=(a,b)=>JSON.stringify(canonical(a))===JSON.stringify(canonical(b));
  if(!exact(roleCase,['schemaVersion','originalRequest','originalScene','roles']) ||
     roleCase.schemaVersion!==1 || !list(roleCase.roles))
    throw Error('DOCS_ORIGINAL_ROLE_CLOSED_CASE_REQUIRED');
  const declaration=roleCase.originalRequest?.descriptor;
  const key=declaration?.key,scene=roleCase.originalScene;
  // DocsScene.reference is a Dart getter, not a serialized scene field.
  // The original descriptor supplies the reference; the actual scene/config,
  // full case and typed producer validator retain declaration correspondence.
  const variantRows={
    'docs-v2-daf0078dab52b7a9b88d2e26e188ae75':{name:'primary',rawProps:'variant=primary',props:{variant:'primary'}},
    'docs-v2-b5495d591ac22f93ed0eabfacdb69c47':{name:'secondary',rawProps:'variant=secondary',props:{variant:'secondary'}},
    'docs-v2-376457f4ad0ed032af6c02b5e1fbd5af':{name:'tonal',rawProps:'variant=tonal',props:{variant:'tonal'}},
    'docs-v2-a0616c418022e4819ec914ef6bce898d':{name:'outline',rawProps:'variant=outline',props:{variant:'outline'}},
    'docs-v2-a488004db2bc500ca7c56478ada0d01c':{name:'ghost',rawProps:'variant=ghost',props:{variant:'ghost'}},
    'docs-v2-2d10a7a08f04f42006c440db2e99cd1f':{name:'plain',rawProps:'variant=plain',props:{variant:'plain'}},
    'docs-v2-a4d3c6aba02ee641150f017faa679605':{name:'destructive',rawProps:'variant=destructive;leading=trash-2',props:{variant:'destructive',leading:'trash-2'}},
  };
  const originalVariant=Object.hasOwn(variantRows,declaration?.variant)?
    variantRows[declaration.variant]:undefined;
  const originalVariantRow=scene?.tag==='VariantRow' && originalVariant!==undefined &&
    exact(scene,['tag','attributes','selections','origins','anatomyParts']) &&
    scene.attributes?.component==='button' && scene.attributes?.name===originalVariant.name &&
    scene.attributes?.props===originalVariant.rawProps &&
    list(scene.origins) && scene.origins.length===1 &&
    typeof scene.origins[0]==='string' && scene.origins[0].length>0 &&
    list(scene.anatomyParts) && scene.anatomyParts.length===0 &&
    list(scene.selections) && scene.selections.length===1 &&
    exact(scene.selections[0],['kind','component','name','props','label']) &&
    scene.selections[0].kind==='props' && scene.selections[0].component==='button' &&
    scene.selections[0].name===null &&
    typeof scene.selections[0].label==='string' &&
    scene.selections[0].label===scene.attributes.label &&
    equal(scene.selections[0].props,originalVariant.props);
  const count=scene?.tag==='SizeSpec'?6:scene?.tag==='Card'||originalVariantRow?1:0;
  if(!count || typeof key!=='string' || !key ||
     declaration.component!=='button' || roleCase.roles.length!==count)
    throw Error('DOCS_ORIGINAL_ROLE_ORIGINAL_ROSTER_REQUIRED');
  const roles=Array.from({length:count},(_,i)=>count===6?
    `size-row:${i}.preview`:originalVariantRow?`variant-${originalVariant.name}.preview`:'card-preview');
  for(let i=0;i<count;i++) {
    if(roleCase.roles[i]?.sourceRole!==roles[i] ||
       !equal(roleCase.roles[i]?.pathFromFrame,[count===6?i:0,0]))
      throw Error('DOCS_ORIGINAL_ROLE_ORIGINAL_PATH_REQUIRED');
  }
  const url=location.href;
  let config;
  try{config=JSON.parse(decodeURIComponent(location.hash.slice(1)));}
  catch(_){throw Error('DOCS_ORIGINAL_ROLE_ACTUAL_CONFIG_REQUIRED');}
  if(config?.key!==key || config.component!=='button' ||
     config.variant!==declaration.variant || !equal(config.scene,scene) ||
     !equal(config.originalButtonRoleCase,roleCase) ||
     config.currentClientBoxSource?.kind!==
       'canonical-client-docs-button-paint-root-v1' ||
     config.currentClientBoxSource.entryKey!==key ||
     config.currentClientBoxSource.renderPhase!=='client-settled')
    throw Error('DOCS_ORIGINAL_ROLE_ACTUAL_CONFIG_CHANGED');
  const nodes=Array.from(document.querySelectorAll('[data-parity-client-key]'))
    .filter(n=>n.getAttribute('data-parity-key')===key &&
      n.getAttribute('data-parity-client-key')===key);
  if(nodes.length!==1 || !(nodes[0] instanceof Element) || !nodes[0].isConnected)
    throw Error('DOCS_ORIGINAL_ROLE_ACTUAL_CAPTURE_REQUIRED');
  const node=nodes[0],request=roleCase,exchange={request};
  const documentRoot=document.documentElement;
  const requestedTheme=declaration.theme,requestedStyle=declaration.surfaceStyle;
  if(!['light','dark'].includes(requestedTheme) ||
     !['defaultStyle','liquidGlass','neoBrutalism','claymorphism','neumorphism']
       .includes(requestedStyle))
    throw Error('DOCS_ORIGINAL_ROLE_REGISTERED_AXES_REQUIRED');
  // The canonical harness omits the style attribute for defaultStyle.
  const requestedStyleAttribute=requestedStyle==='defaultStyle'?null:requestedStyle;
  const checkRequestedAxes=()=>{
    if(document.documentElement!==documentRoot ||
       documentRoot.getAttribute('data-theme')!==requestedTheme ||
       documentRoot.getAttribute('data-coui-style')!==requestedStyleAttribute)
      throw Error('DOCS_ORIGINAL_ROLE_HOST_AXES_CHANGED');
  };
  checkRequestedAxes();
  node.dispatchEvent(new CustomEvent(event,{detail:exchange,bubbles:false}));
  let postDispatchAxesError=null;
  try{checkRequestedAxes();}catch(error){postDispatchAxesError=error;}
  const reply=exchange.response;
  if(!exact(reply,['capture','validateCurrentBinding']) ||
     typeof reply.validateCurrentBinding!=='function')
    throw Error(exchange.error || 'DOCS_ORIGINAL_ROLE_TYPED_REPLY_REQUIRED');
  const capture=reply.capture,validate=reply.validateCurrentBinding;
  if(!exact(capture,['schemaVersion','case','platform','records']) ||
     capture.schemaVersion!==1 || capture.platform!=='web' ||
     !equal(capture.case,roleCase) || !list(capture.records) ||
     capture.records.length!==count || capture.records.some((row,i)=>
       !exact(row,['sourceRole','record']) || row.sourceRole!==roles[i] ||
       row.record===null || typeof row.record!=='object' || Array.isArray(row.record)))
    throw Error('DOCS_ORIGINAL_ROLE_CLOSED_CAPTURE_REQUIRED');
  const literal=JSON.stringify(capture),configLiteral=JSON.stringify(config);
  const requestLiteral=JSON.stringify(request);
  // Retain every serialized object identity as well as its bytes. A cloned
  // receipt is not the original typed reply, even when values are equal.
  const held=[];
  const retain=v=>{
    if(v && typeof v==='object'){
      held.push([v,Object.keys(v),Object.values(v)]);
      Object.values(v).forEach(retain);
    }
  };
  retain(capture);retain(request);
  const checkContext=()=>{
    checkRequestedAxes();
    if(contextProfile===null)return;
    let language=null;
    for(let current=node;current;current=current.parentElement){
      const value=current.getAttribute('lang');
      if(value!==null){language=value;break;}
    }
    if(document.documentElement!==documentRoot ||
       documentRoot.getAttribute('lang')!==contextProfile.localeTag ||
       documentRoot.getAttribute('dir')!==contextProfile.direction ||
       language!==contextProfile.localeTag ||
       getComputedStyle(node).direction!==contextProfile.direction)
      throw Error('DOCS_ORIGINAL_ROLE_HOST_CONTEXT_CHANGED');
  };
  let closed=false,retired=false;
  const primary=exchange.error;
  const read=()=>{
    try {
      // A valid sealed reply remains history even if its host drifted at dispatch.
      if(primary)throw Error(primary);
      if(postDispatchAxesError!==null)throw postDispatchAxesError;
      if(closed || retired || primary || location.href!==url ||
         !node.isConnected || node.getAttribute('data-parity-key')!==key ||
         node.getAttribute('data-parity-client-key')!==key ||
         exchange.request!==request || exchange.response!==reply ||
         reply.capture!==capture || reply.validateCurrentBinding!==validate ||
         JSON.stringify(capture)!==literal || JSON.stringify(request)!==requestLiteral ||
         JSON.stringify(JSON.parse(decodeURIComponent(location.hash.slice(1))))!==configLiteral ||
         held.some(([object,keys,values])=>Object.keys(object).length!==keys.length ||
           keys.some((k,i)=>Object.keys(object)[i]!==k || object[k]!==values[i])) ||
         validate(reply)!==true)
        throw Error(primary || 'DOCS_ORIGINAL_ROLE_BINDING_CHANGED');
      // Typed ownership is validated before and after the context guard.
      checkContext();
      if(validate(reply)!==true)throw Error('DOCS_ORIGINAL_ROLE_BINDING_CHANGED');
      checkRequestedAxes();
      return literal;
    } catch(error) {retired=true;throw error;}
  };
  // history never reads the producer again and cannot qualify a live read.
  return Object.freeze({read,history:()=>literal,abort:()=>{closed=true;},
    finish:()=>{try{return read();}finally{closed=true;}}});
}
''';
