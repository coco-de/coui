import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart'
    show CoreButtonShape, CoreButtonVariant, CoreComponentSize;
import 'package:test/test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/web/docs_button_client_paint_binding.dart';

// Executes the actual generated getters through Node. The event reply,
// DOM/CSS and producer lifecycle below are controlled fixtures, not real
// normal-client rendering, source authorization, pixel or pair evidence.
const _kFixture = r'''
global.Element=class Element {};
let cssReads=0,rectReads=0,eventCalls=0,typedCalls=0;
let cssMutation=null,rectMutation=null;
Element.prototype.getBoundingClientRect=function(){
  rectReads++;
  if(rectMutation){const change=rectMutation;rectMutation=null;change();}
  return {x:10,y:20,width:this.rectWidth??137,height:59};
};
global.CustomEvent=class CustomEvent {
  constructor(type,options){this.type=type;Object.assign(this,options);}
};
const node=(name,attributes={})=>{
  const value=Object.create(Element.prototype),data={...attributes};
  Object.assign(value,{nodeType:1,namespaceURI:'http://www.w3.org/1999/xhtml',
    localName:name,isConnected:true,parentNode:null,parentElement:null,
    childNodes:[],css:{},getAttribute:key=>Object.hasOwn(data,key)?data[key]:null,
    setAttribute:(key,item)=>{data[key]=item;},
    removeAttribute:key=>{delete data[key];}});
  Object.defineProperty(value,'attributes',{get:()=>Object.entries(data)
    .map(([name,value])=>({name,value}))});
  Object.defineProperty(value,'children',{configurable:true,
    get:()=>value.childNodes.filter(child=>child.nodeType===1)});
  return value;
};
const append=(parent,child)=>{
  parent.childNodes.push(child);child.parentNode=parent;child.parentElement=parent;
};
const data=value=>({nodeType:value.nodeType,namespaceURI:value.namespaceURI,
  localName:value.localName,attributes:Object.fromEntries(value.attributes
    .map(attribute=>[attribute.name,attribute.value]))});
global.getComputedStyle=value=>{
  cssReads++;
  if(cssMutation){const change=cssMutation;cssMutation=null;change();}
  return {getPropertyValue:name=>value.css[name]??'raw-unit-value'};
};
Object.assign(global,{scrollX:0,scrollY:0,innerWidth:800,innerHeight:1200,
  devicePixelRatio:1,visualViewport:{width:800,height:1200,scale:1,
    offsetLeft:0,offsetTop:0}});
''';

Future<Map<String, Object?>> _observe({
  String tag = 'SizeSpec',
  bool raster = false,
  String before = '',
  String after = '',
  String restore = '',
}) async {
  final source = tag == 'SizeSpec'
      ? BoxObservationSourceSpec.docsSizePreview.toJson()
      : BoxObservationSourceSpec.wholeDocCard.toJson();
  const reference = 'docs-v2-aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  const key = 'button-$reference-light-defaultStyle';
  final descriptor = {
    'kind': 'canonical-client-docs-button-paint-root-v1',
    'entryKey': key,
    'source': source,
    'renderPhase': 'client-settled',
  };
  final config = {
    'key': key,
    'component': 'button',
    'variant': reference,
    'scene': {'tag': tag},
    'currentClientBoxSource': descriptor,
  };
  final request = {
    'requested': true,
    'source': source,
    'selector': '.original-normal-result',
    'layoutSelector': '.original-normal-result',
    'currentClientBoxSource': descriptor,
  };
  final constructor = {
    'variant': CoreButtonVariant.values.first.name,
    'size': CoreComponentSize.values.first.name,
    'shape': CoreButtonShape.values.first.name,
    'tag': 'button',
    'expanded': false,
    'enabled': null,
    'href': null,
    'external': false,
  };
  final binding = raster
      ? docsButtonClientPaintRasterBindingScript
      : docsButtonClientPaintBindingScript;
  final program =
      '''
$_kFixture
const tag=${jsonEncode(tag)},size=tag==='SizeSpec';
const request=${jsonEncode(request)},config=${jsonEncode(config)};
const descriptor=request.currentClientBoxSource;
const hash='#'+encodeURIComponent(JSON.stringify(config));
global.location={hash,href:'file:///owned/client-button.html'+hash};
const originalURL=location.href;
const outer=node('body'),capture=node('div',{
  'data-parity-key':descriptor.entryKey,'data-parity-client-key':descriptor.entryKey});
append(outer,capture);
const selected=node('div',{class:size?'docs-size-spec':'docs-card'});
append(capture,selected);
const frameRoot=size?node('div',{class:'docs-stage docs-stage--hug docs-stage--row'}):selected;
if(size){append(selected,frameRoot);append(selected,node('div',{class:'docs-table'}));}
const nodes=[];
for(let index=0;index<(size?6:1);index++){
  const parent=node(size?'figure':'div');append(frameRoot,parent);
  const button=node('button',{'data-original-role':String(index)});
  append(parent,button);nodes.push(button);
  if(size)append(parent,node('figcaption'));
}
const flags=['sourceAuthenticated','sharedCaseAuthenticated','sharedFrameProved',
  'constraintCorrespondenceProved','textScaleEquivalenceProved','cropCorrespondenceProved',
  'wholePaintExtentProved','pairEligible'];
const runtimeRoots=nodes.map((node,index)=>({
  role:size?'size-row:'+index+'.preview':'card-preview',node}));
const receipt={...descriptor,harnessURL:location.href,runtimeGeneration:1,
  normalFactoryCalls:1,suppliedInteriorsRead:false,
  ...Object.fromEntries(flags.map(name=>[name,false])),currentRaw:{
    kind:'current-client-docs-button-paint-roots-v1',sceneTag:tag,
    sceneReference:config.variant,component:'button',logicalUnitId:request.source.logicalUnitId,
    frame:data(frameRoot),roots:nodes.map((node,index)=>({
      role:runtimeRoots[index].role,pathFromFrame:size?[index,0]:[0,0],
      button:${jsonEncode(constructor)},root:data(node)}))}};
let typedCurrent=true,disposed=false,generation=1,normalFactoryCalls=1;
let exchange,querySelected=selected,listenerPresent=true;
const sourceReply={receipt,capture,layoutRoot:frameRoot,roots:runtimeRoots,
  validateCurrentBinding:observed=>{
    typedCalls++;return observed===sourceReply && typedCurrent && !disposed &&
      generation===1 && normalFactoryCalls===1;
  }};
capture.dispatchEvent=event=>{
  eventCalls++;exchange=event.detail;
  if(listenerPresent && event.type==='coui-parity-current-docs-button-paint-roots'){
    if(exchange.request!==descriptor)throw Error('WRONG_REQUEST_IDENTITY');
    exchange.response=sourceReply;
  }
};
global.document={documentElement:node('html'),querySelectorAll:value=>
  value==='[data-parity-key]'?[capture]:
  value==='.original-normal-result'?[querySelected]:[]};
const target=nodes[0],firstParent=target.parentNode;
const originalValidator=sourceReply.validateCurrentBinding;
let binding,first=null,current=null,initialError=null,error=null;
let restoredRejected=false,closedRejected=false,reentryObserved=false;
const raster=${raster ? 'true' : 'false'};
const read=()=>raster?JSON.parse(binding.read()):binding.readClientButtonPaintRoots();
$before
try{
  binding=($binding)(request,request.source.logicalUnitId,tag);
  first=read();
}catch(e){initialError=String(e.message);}
if(binding && first){
  $after
  try{current=read();}catch(e){error=String(e.message);}
  $restore
  if(error){try{read();}catch(e){restoredRejected=true;}}
  else{
    if(raster)binding.finish();else binding.closeClientButtonPaintRoots();
    try{read();}catch(e){closedRejected=true;}
  }
}
console.log(JSON.stringify({first,current,
  diagnostic:first?(raster?first.clientButtonPaintRoots:first):null,
  initialError,error,restoredRejected,closedRejected,reentryObserved,
  cssReads,rectReads,eventCalls,typedCalls,
  sameFrame:!!binding && (raster?binding.root:binding.frameSource)===frameRoot}));
''';
  final directory = Directory.systemTemp.createTempSync('client-button-paint-');
  try {
    final file = File('${directory.path}/fixture.cjs')
      ..writeAsStringSync(program);
    final result = await Process.run(
      Platform.environment['PARITY_NODE'] ?? 'node',
      [file.path],
    );
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    return (jsonDecode(result.stdout as String) as Map<Object?, Object?>)
        .cast<String, Object?>();
  } finally {
    directory.deleteSync(recursive: true);
  }
}

void main() {
  for (final tag in ['SizeSpec', 'Card']) {
    for (final raster in [false, true]) {
      test(
        'actual generated $tag client roots preserve frame, raster=$raster',
        () async {
          final result = await _observe(tag: tag, raster: raster);
          expect(result['initialError'], isNull);
          expect(result['error'], isNull);
          expect(result['sameFrame'], true);
          expect(result['closedRejected'], true);
          expect(result['eventCalls'], 1);
          expect(result['first'], result['current']);
          final diagnostic = result['diagnostic']! as Map<Object?, Object?>;
          final roots = diagnostic['roots']! as List<Object?>;
          expect(roots, hasLength(tag == 'SizeSpec' ? 6 : 1));
          for (final value in roots) {
            final row = value as Map<Object?, Object?>;
            final button = row['button']! as Map<Object?, Object?>;
            expect(button['enabled'], isNull);
            expect(button['href'], isNull);
            expect(
              (row['rawCSS']! as Map<Object?, Object?>)['opacity'],
              'raw-unit-value',
            );
          }
          expect(diagnostic['actualClientDomReferencesRetained'], true);
          expect(diagnostic['liveClientStateProved'], false);
          expect(diagnostic['preAcquisitionNodeHistoryProved'], false);
          for (final flag in [
            'sourceAuthenticated',
            'sharedCaseAuthenticated',
            'sharedFrameProved',
            'constraintCorrespondenceProved',
            'textScaleEquivalenceProved',
            'cropCorrespondenceProved',
            'wholePaintExtentProved',
            'pairEligible',
          ]) {
            expect(diagnostic[flag], false);
          }
        },
      );
    }
  }
  final malformed = <String, String>{
    'SSR markup plus spoofed client key without listener':
        'listenerPresent=false;',
    'missing descriptor': 'request.currentClientBoxSource=null;',
    'foreign descriptor kind': "descriptor.kind='foreign';",
    'extra descriptor key': 'descriptor.extra=true;',
    'SSR receipt alias': 'request.currentSsrSource=receipt;',
    'foreign actual config': "location.hash='#not-json';",
    'missing typed validator': 'delete sourceReply.validateCurrentBinding;',
    'extra reply key': 'sourceReply.extra=true;',
    'foreign runtime generation': 'receipt.runtimeGeneration=2;',
    'second normal build': 'receipt.normalFactoryCalls=2;',
    'promoted proof flag': 'receipt.sourceAuthenticated=true;',
    'missing actual root': 'runtimeRoots.pop();',
    'foreign role': "runtimeRoots[0].role='foreign';",
    'foreign node with same markup':
        "runtimeRoots[0].node=node('button',data(target).attributes);",
    'invalid nullable enabled':
        'receipt.currentRaw.roots[0].button.enabled=42;',
    'wrong original root path':
        'receipt.currentRaw.roots[0].pathFromFrame=[0,0,0];',
    'typed currentness false': 'typedCurrent=false;',
    'producer disposed': 'disposed=true;',
  };
  for (final entry in malformed.entries) {
    test('rejects ${entry.key} before any CSS or rectangle', () async {
      final result = await _observe(before: entry.value);
      expect(result['initialError'], isNotNull);
      expect(result['cssReads'], 0);
      expect(result['rectReads'], 0);
    });
  }
  for (final tag in ['SizeSpec', 'Card']) {
    test('$tag supplied root interiors stay opaque', () async {
      final result = await _observe(
        tag: tag,
        before: r'''
for(const key of ['children','childNodes','textContent'])
  Object.defineProperty(target,key,{configurable:true,
    get:()=>{throw Error('OPAQUE_INTERIOR_READ');}});
''',
      );
      expect(result['initialError'], isNull);
      expect(result['error'], isNull);
    });
  }
  final changed = <String, ({String after, String restore})>{
    'equal receipt replacement': (
      after: 'sourceReply.receipt={...receipt};',
      restore: 'sourceReply.receipt=receipt;',
    ),
    'equal descriptor replacement': (
      after: 'request.currentClientBoxSource={...descriptor};',
      restore: 'request.currentClientBoxSource=descriptor;',
    ),
    'equal root array replacement': (
      after: 'sourceReply.roots=[...runtimeRoots];',
      restore: 'sourceReply.roots=runtimeRoots;',
    ),
    'validator replacement': (
      after: 'sourceReply.validateCurrentBinding=()=>true;',
      restore: 'sourceReply.validateCurrentBinding=originalValidator;',
    ),
    'extra reply field': (
      after: 'sourceReply.extra=true;',
      restore: 'delete sourceReply.extra;',
    ),
    'same node reparent': (
      after: "target.parentNode=target.parentElement=node('div');",
      restore: 'target.parentNode=target.parentElement=firstParent;',
    ),
    'same markup node replacement': (
      after: r'''
const replacement=node('button',data(target).attributes);
replacement.parentNode=replacement.parentElement=firstParent;
firstParent.childNodes[0]=replacement;
''',
      restore: 'firstParent.childNodes[0]=target;',
    ),
    'public constructor drift': (
      after: 'receipt.currentRaw.roots[0].button.enabled=false;',
      restore: 'receipt.currentRaw.roots[0].button.enabled=null;',
    ),
    'actual producer second build': (
      after: 'normalFactoryCalls=2;',
      restore: 'normalFactoryCalls=1;',
    ),
    'producer disposal': (after: 'disposed=true;', restore: 'disposed=false;'),
    'URL config change': (
      after: "location.href=originalURL+'changed';",
      restore: 'location.href=originalURL;',
    ),
    'raw CSS drift': (
      after: "target.css.opacity='changed';",
      restore: 'delete target.css.opacity;',
    ),
    'nonstring computed CSS': (
      after: "target.css['font-size']=42;",
      restore: "delete target.css['font-size'];",
    ),
    'mutation during actual CSS read': (
      after: 'cssMutation=()=>{typedCurrent=false;};',
      restore: 'typedCurrent=true;',
    ),
    'reentrant CSS read': (
      after: r'''
cssMutation=()=>{try{read();}catch(_){reentryObserved=true;}};
''',
      restore: '',
    ),
  };
  for (final entry in changed.entries) {
    test(
      'observed ${entry.key} permanently retires cached client read',
      () async {
        final result = await _observe(
          after: entry.value.after,
          restore: entry.value.restore,
        );
        expect(result['initialError'], isNull);
        expect(result['error'], isNotNull);
        expect(result['restoredRejected'], true);
        if (entry.key == 'reentrant CSS read') {
          expect(result['reentryObserved'], true);
        }
      },
    );
  }
  test(
    'raster keeps original environment guard and permanent revocation',
    () async {
      final result = await _observe(
        raster: true,
        after: 'scrollY=1;',
        restore: 'scrollY=0;',
      );
      expect(result['initialError'], isNull);
      expect(result['error'], isNotNull);
      expect(result['restoredRejected'], true);
    },
  );
}
