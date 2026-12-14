import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:test/test.dart';

import '../../src/manifest/capture_probes.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/web/docs_button_ssr_paint_binding.dart';
import '../../src/web/docs_card_registry_ssr_source.dart';
import '../../src/web/docs_size_ssr_source.dart';
import '../../src/web/web_capture_backend.dart';

typedef _Original = ({
  MatrixEntry entry,
  String tag,
  Map<String, Object?> frame,
  Map<String, Object?> paint,
  Map<String, Object?> capture,
  List<int> selectedPath,
  Map<String, String>? route,
  String frameKind,
});

final _cache = <String, Future<_Original>>{};

Map<String, Object?> _tree(dom.Node node) => node is dom.Element
    ? {
        'nodeType': 1,
        'namespaceURI': node.namespaceUri,
        'localName': node.localName,
        'attributes': {
          for (final attribute in node.attributes.entries)
            attribute.key.toString(): attribute.value,
        },
        'childNodes': node.nodes.map(_tree).toList(),
      }
    : {
        'nodeType': node.nodeType,
        'data': node is dom.Text
            ? node.data
            : node is dom.Comment
            ? node.data
            : '',
      };

List<int> _path(dom.Element capture, dom.Element selected) {
  final reverse = <int>[];
  dom.Node current = selected;
  while (!identical(current, capture)) {
    final parent = current.parentNode!;
    reverse.add(parent.nodes.indexOf(current));
    current = parent;
  }
  return reverse.reversed.toList();
}

Future<_Original> _original(String tag) => _cache.putIfAbsent(tag, () async {
  final scene = readDocsScenes(
    'button',
  ).firstWhere((value) => value.tag == tag);
  final key = 'button-${scene.reference}-light-defaultStyle';
  final entry = MatrixEntry.fromJson({
    'component': 'button',
    'variant': scene.reference,
    'theme': 'light',
    'surfaceStyle': 'defaultStyle',
    'tier': 't1',
    'probes': captureProbes(
      key: key,
      component: 'button',
      variant: scene.reference,
      flutterClassName: scene.flutterOwnerType,
      docsScene: scene,
    ).map((probe) => probe.toJson()).toList(),
  });
  final frames = <Map<String, Object?>>[];
  final paints = <Map<String, Object?>>[];
  final body = await renderCaptureBodyHtml(
    entry,
    onCurrentBoxSource: frames.add,
    onCurrentDocsButtonPaintSource: paints.add,
  );
  expect(frames, hasLength(1));
  expect(paints, hasLength(1));
  expect(frames.single.containsKey('error'), false);
  expect(paints.single.containsKey('error'), false);
  expect(paints.single['currentFrameRaw'], frames.single['currentRaw']);
  final capture = html
      .parseFragment(body)
      .querySelectorAll(
        '[data-parity-key]',
      )
      .single;
  final selected = capture
      .querySelectorAll(
        entry.probes.single.webSelector,
      )
      .single;
  return (
    entry: entry,
    tag: tag,
    frame: frames.single,
    paint: paints.single,
    capture: _tree(capture),
    selectedPath: _path(capture, selected),
    route: tag == 'Card' ? docsCardRegistrySceneRoute(entry, scene) : null,
    frameKind: tag == 'Card'
        ? kDocsCardRegistrySsrKind
        : requiredDocsSizeSsrKind(entry)!,
  );
});

// Actual normal SSR inputs, simulated DOM/CSS only. These controls execute
// both actual generated script getters through Node, not string assertions.
// No rectangle, CSS, text/glyph or client-identity measurement is credited.
const _kDom = '''
global.Element=class Element {};
Element.prototype.getBoundingClientRect=function(){
  return {x:10,y:20,width:this.rectWidth??137,height:59};
};
const from=(data,parent=null)=>{
  if(data.nodeType!==1){
    const node={nodeType:data.nodeType,data:data.data,
      parentNode:parent,parentElement:parent,isConnected:true};
    Object.defineProperty(node,'textContent',{
      get:()=>node.data,set:value=>{node.data=value;}});return node;
  }
  const node=Object.create(Element.prototype),attributes={...data.attributes};
  Object.assign(node,{nodeType:1,namespaceURI:data.namespaceURI,
    localName:data.localName,parentNode:parent,parentElement:parent,
    isConnected:true,css:{},getAttribute:name=>
      Object.hasOwn(attributes,name)?attributes[name]:null,
    setAttribute:(name,value)=>{attributes[name]=value;},
    removeAttribute:name=>{delete attributes[name];},
    cloneNode:()=>from(data,parent)});
  node.childNodes=data.childNodes.map(child=>from(child,node));
  Object.defineProperty(node,'children',{configurable:true,
    get:()=>node.childNodes.filter(child=>child.nodeType===1)});
  Object.defineProperty(node,'attributes',{
    get:()=>Object.entries(attributes).map(([name,value])=>({name,value}))});
  return node;
};
global.location={href:'file:///owned/ssr-button-paint.html'};
Object.assign(global,{scrollX:0,scrollY:0,innerWidth:800,innerHeight:1200,
  devicePixelRatio:1,visualViewport:{scale:1}});
let cssReads=0,cssMutation=null;
global.getComputedStyle=node=>{
  cssReads++;
  if(cssMutation){const change=cssMutation;cssMutation=null;change();}
  return {getPropertyValue:name=>node.css[name]??'raw-unit-value'};
};
''';

Future<Map<String, Object?>> _observe(
  _Original original, {
  bool raster = false,
  String before = '',
  String after = '',
  String restore = '',
}) async {
  final selector = original.entry.probes.single.webSelector;
  final source = original.entry.probes.single.boxObservationSource!.toJson();
  const url = 'file:///owned/ssr-button-paint.html';
  final request = {
    'requested': true,
    'selector': selector,
    'layoutSelector': selector,
    'source': source,
    'currentSsrSource': {...original.frame, 'harnessURL': url},
    'requiredCurrentSsrKind': original.frameKind,
    'currentDocsButtonPaintSource': {...original.paint, 'harnessURL': url},
    if (original.route != null) ...{
      'documentationSceneTag': original.tag,
      'documentationSceneRoute': original.route,
    },
  };
  final script = raster
      ? docsButtonSsrPaintRasterBindingScript
      : docsButtonSsrPaintBindingScript;
  final program =
      '''
$_kDom
const capture=from(${jsonEncode(original.capture)});
let selected=capture;
for(const index of ${jsonEncode(original.selectedPath)})
  selected=selected.childNodes[index];
const tag=${jsonEncode(original.tag)},selector=${jsonEncode(selector)};
const frameRoot=tag==='SizeSpec'?selected.children[0]:selected;
const request=${jsonEncode(request)};
const companion=request.currentDocsButtonPaintSource;
const locate=path=>path.reduce((node,index)=>node.children[index],frameRoot);
const target=locate(companion.roots[0].pathFromFrame);
global.document={querySelectorAll:value=>value===selector?[selected]:[]};
let binding,first=null,current=null,initialError=null,error=null;
let restoredRejected=false,closedRejected=false,reentryObserved=false;
const raster=${raster ? 'true' : 'false'};
const read=()=>raster?JSON.parse(binding.read()):binding.readButtonPaintRoots();
$before
try{
  binding=($script)(request,${jsonEncode(source['logicalUnitId'])},tag);
  first=read();
}catch(e){initialError=String(e.message);}
if(binding){
  $after
  try{current=read();}catch(e){error=String(e.message);}
  $restore
  if(error){try{read();}catch(e){restoredRejected=true;}}
  else{
    if(raster)binding.finish();else binding.closeButtonPaintRoots();
    try{read();}catch(e){closedRejected=true;}
  }
}
const diagnostic=first?(raster?first.buttonPaintRoots:first):null;
console.log(JSON.stringify({first,current,diagnostic,initialError,error,
  restoredRejected,closedRejected,reentryObserved,cssReads,
  sameFrame:binding&&(raster?binding.root:binding.frameSource)===frameRoot}));
''';
  final directory = Directory.systemTemp.createTempSync('ssr-button-paint-');
  try {
    final file = File('${directory.path}/fixture.cjs')
      ..writeAsStringSync(program);
    final result = await Process.run(
      Platform.environment['PARITY_NODE'] ?? 'node',
      [file.path],
    );
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    return (jsonDecode(result.stdout as String) as Map).cast<String, Object?>();
  } finally {
    directory.deleteSync(recursive: true);
  }
}

void main() {
  for (final tag in ['SizeSpec', 'Card']) {
    for (final raster in [false, true]) {
      test(
        'original $tag roots, raster=$raster retain original frame',
        () async {
          final original = await _original(tag);
          final result = await _observe(original, raster: raster);
          expect(result['initialError'], isNull);
          expect(result['error'], isNull);
          expect(result['sameFrame'], true);
          expect(result['closedRejected'], true);
          expect(result['first'], result['current']);
          final diagnostic = result['diagnostic']! as Map;
          final rows = diagnostic['roots']! as List;
          expect(rows, hasLength(tag == 'SizeSpec' ? 6 : 1));
          final supplied = original.paint['roots']! as List;
          for (var index = 0; index < rows.length; index++) {
            final row = rows[index] as Map;
            expect(row['button'], (supplied[index] as Map)['button']);
          }
          expect(diagnostic['preAcquisitionNodeHistoryProved'], false);
          expect(diagnostic['liveClientElementIdentityProved'], false);
          expect(diagnostic['liveClientStateProved'], false);
          expect(diagnostic['textOrGlyphProved'], false);
          expect(diagnostic['wholePaintExtentProved'], false);
          expect(diagnostic['pairEligible'], false);
        },
      );
    }
  }

  final malformed = <String, String>{
    'foreign kind': "companion.kind='foreign';",
    'foreign entry': "companion.entryKey='foreign';",
    'foreign URL': "companion.harnessURL='file:///foreign.html';",
    'frame body data tamper': "companion.currentFrameRaw.kind='foreign';",
    'missing role': 'companion.roots.pop();',
    'root outside declared path': 'companion.roots[0].pathFromFrame=[0,0,0];',
    'foreign role': "companion.roots[0].role='foreign';",
    'unknown public variant': "companion.roots[0].button.variant='foreign';",
    'numeric enabled': 'companion.roots[0].button.enabled=1;',
    'extra root attr':
        "companion.roots[0].root.attributes['data-fake']='true';",
    'extra companion key': 'companion.extra=true;',
    'invalid old frame': "request.currentSsrSource.kind='foreign';",
  };
  for (final entry in malformed.entries) {
    test('rejects ${entry.key} before computed CSS', () async {
      final result = await _observe(
        await _original('SizeSpec'),
        before: entry.value,
      );
      expect(result['initialError'], isNotNull);
      expect(result['cssReads'], 0);
    });
  }

  for (final tag in ['SizeSpec', 'Card']) {
    test('original $tag root interiors remain opaque', () async {
      final result = await _observe(
        await _original(tag),
        before: '''
for(const field of ['childNodes','children','textContent'])
  Object.defineProperty(target,field,{get:()=>{throw Error('OPAQUE_READ');}});
''',
      );
      expect(result['initialError'], isNull);
      expect(result['error'], isNull);
    });

    test('equal markup before $tag acquire grants no history proof', () async {
      final result = await _observe(
        await _original(tag),
        before: '''
const parent=target.parentNode,index=parent.childNodes.indexOf(target);
parent.childNodes[index]=target.cloneNode();
''',
      );
      expect(result['initialError'], isNull);
      expect(result['error'], isNull);
      expect(
        (result['diagnostic']! as Map)['preAcquisitionNodeHistoryProved'],
        false,
      );
    });
  }

  final drift = <String, ({String change, String restore})>{
    'equal root replacement': (
      change: '''
const parent=target.parentNode,index=parent.childNodes.indexOf(target);
parent.childNodes[index]=target.cloneNode();
''',
      restore: 'parent.childNodes[index]=target;',
    ),
    'own source attribute': (
      change: "target.setAttribute('data-stale','true');",
      restore: "target.removeAttribute('data-stale');",
    ),
    'root reparent': (
      change: 'const parent=target.parentNode;target.parentNode=frameRoot;',
      restore: 'target.parentNode=parent;',
    ),
    'equal companion object replacement': (
      change:
          'request.currentDocsButtonPaintSource='
          'JSON.parse(JSON.stringify(companion));',
      restore: 'request.currentDocsButtonPaintSource=companion;',
    ),
    'equal body data object replacement': (
      change:
          'const old=companion.currentFrameRaw; '
          'companion.currentFrameRaw=JSON.parse(JSON.stringify(old));',
      restore: 'companion.currentFrameRaw=old;',
    ),
    'public source semantic mutation': (
      change:
          'const old=companion.roots[0].button.enabled; '
          'companion.roots[0].button.enabled=old===true?false:true;',
      restore: 'companion.roots[0].button.enabled=old;',
    ),
    'computed CSS drift': (
      change: "target.css.opacity='0.25';",
      restore: 'delete target.css.opacity;',
    ),
    'root geometry drift': (
      change: 'target.rectWidth=139;',
      restore: 'delete target.rectWidth;',
    ),
    'read reentry': (
      change: '''
cssMutation=()=>{try{binding.readButtonPaintRoots();}
  catch(e){reentryObserved=e.message==='DOCS_BUTTON_SSR_READ_REENTRY';}};
''',
      restore: '',
    ),
    'close while reading': (
      change: 'cssMutation=()=>binding.closeButtonPaintRoots();',
      restore: '',
    ),
  };
  for (final entry in drift.entries) {
    test(
      'observed ${entry.key} then restoration cannot revive lease',
      () async {
        final result = await _observe(
          await _original('SizeSpec'),
          after: entry.value.change,
          restore: entry.value.restore,
        );
        expect(result['initialError'], isNull);
        expect(result['error'], isNotNull);
        expect(result['restoredRejected'], true);
        if (entry.key == 'read reentry') {
          expect(result['reentryObserved'], true);
        }
      },
    );
  }
}
