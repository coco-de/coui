import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:test/test.dart';

import '../../src/manifest/capture_probes.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/web/docs_card_registry_ssr_source.dart';
import '../../src/web/docs_owned_child_layout_probe.dart';
import '../../src/web/docs_size_ssr_source.dart';
import '../../src/web/web_capture_backend.dart';
import 'docs_card_registry_real_entry_test.dart' as card;

typedef _Original = ({
  MatrixEntry entry,
  String tag,
  Map<String, Object?> receipt,
  Map<String, Object?> capture,
  List<int> ownerPath,
  Map<String, String>? route,
  String kind,
});

final _originals = <String, Future<_Original>>{};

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

List<int> _path(dom.Element capture, dom.Element owner) {
  final reverse = <int>[];
  dom.Node current = owner;
  while (!identical(current, capture)) {
    final parent = current.parentNode!;
    reverse.add(parent.nodes.indexOf(current));
    current = parent;
  }
  return reverse.reversed.toList();
}

Future<_Original> _original(String tag) =>
    _originals.putIfAbsent(tag, () async {
      final scene = readDocsScenes('button').firstWhere((s) => s.tag == tag);
      if (tag == 'Card') {
        final actual = await card.renderDocsFrameFixture('button', scene);
        expect(actual.builds, 1);
        expect(actual.observations, 1);
        return (
          entry: actual.entry,
          tag: tag,
          receipt: actual.receipt!,
          capture: _tree(actual.capture),
          ownerPath: _path(actual.capture, actual.owner),
          route: docsCardRegistrySceneRoute(actual.entry, scene),
          kind: kDocsCardRegistrySsrKind,
        );
      }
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
      final receipts = <Map<String, Object?>>[];
      final body = await renderCaptureBodyHtml(
        entry,
        onCurrentBoxSource: receipts.add,
      );
      expect(receipts, hasLength(1));
      expect(receipts.single.containsKey('error'), false);
      final capture = html
          .parseFragment(body)
          .querySelectorAll(
            '[data-parity-key]',
          )
          .single;
      final owner = capture
          .querySelectorAll(
            entry.probes.single.webSelector,
          )
          .single;
      return (
        entry: entry,
        tag: tag,
        receipt: receipts.single,
        capture: _tree(capture),
        ownerPath: _path(capture, owner),
        route: null,
        kind: requiredDocsSizeSsrKind(entry)!,
      );
    });

// Real normal SSR input, simulated DOM/CSS/Range only. These controls execute
// the generated script in Node; their rectangles are not browser measurements.
const _kDom = '''
global.Element=class Element {};
Element.prototype.getBoundingClientRect=function(){
  return {x:10,y:20,width:this.rectWidth??137,height:59};
};
const from=(data,parent=null)=>{
  if(data.nodeType!==1){
    const node={nodeType:data.nodeType,data:data.data,nodeValue:data.data,
      parentNode:parent,parentElement:parent,isConnected:true};
    Object.defineProperty(node,'textContent',{
      get:()=>node.data,set:value=>{node.data=value;node.nodeValue=value;}});
    return node;
  }
  const n=Object.create(Element.prototype),a={...data.attributes};
  Object.assign(n,{nodeType:1,localName:data.localName,
    namespaceURI:data.namespaceURI,parentNode:parent,parentElement:parent,
    isConnected:true,css:{},getAttribute:k=>Object.hasOwn(a,k)?a[k]:null,
    setAttribute:(k,v)=>{a[k]=v;},removeAttribute:k=>{delete a[k];}});
  n.childNodes=data.childNodes.map(c=>from(c,n));
  Object.defineProperty(n,'children',{
    get:()=>n.childNodes.filter(c=>c.nodeType===1)});
  Object.defineProperty(n,'attributes',{
    get:()=>Object.entries(a).map(([name,value])=>({name,value}))});
  return n;
};
global.location={href:'file:///owned/child-layout.html'};
Object.assign(global,{scrollX:0,scrollY:0,innerWidth:1476,innerHeight:1031,
  devicePixelRatio:2,visualViewport:{scale:1}});
let cssReads=0,cssMutation=null,fragmentWidth=17;
const rangeTargets=[];
global.getComputedStyle=node=>{
  cssReads++;
  if(cssMutation){const change=cssMutation;cssMutation=null;change();}
  return {getPropertyValue:name=>node.css[name]??
    (name==='line-height'?'normal':name==='font-size'?'14px':'')};
};
''';

Future<Map<String, Object?>> _observe(
  _Original original, {
  String before = '',
  String after = '',
  String restore = '',
}) async {
  final selector = original.entry.probes.single.webSelector;
  final unit = original.entry.probes.single.boxObservationSource!.logicalUnitId;
  final request = {
    'requested': true,
    'selector': selector,
    'layoutSelector': selector,
    'source': original.entry.probes.single.boxObservationSource!.toJson(),
    'requiredCurrentSsrKind': original.kind,
    'currentSsrSource': {
      ...original.receipt,
      'harnessURL': 'file:///owned/child-layout.html',
    },
    if (original.route != null) ...{
      'documentationSceneTag': original.tag,
      'documentationSceneRoute': original.route,
    },
  };
  final program =
      '''
$_kDom
const capture=from(${jsonEncode(original.capture)});
let selectedResult=capture;
for(const index of ${jsonEncode(original.ownerPath)})
  selectedResult=selectedResult.childNodes[index];
const selector=${jsonEncode(selector)},request=${jsonEncode(request)};
const tag=${jsonEncode(original.tag)};
const owner=tag==='SizeSpec'?selectedResult.children[0]:selectedResult;
const figure=tag==='SizeSpec'?owner.children[0]:null;
const caption=figure?.children[1],code=caption?.children[0];
const sourceAttributes=
  request.currentSsrSource.currentRaw.originalSceneInput?.attributes;
const bodyWrapper=tag==='Card'?owner.children[1+
  (sourceAttributes.eyebrow!=null?1:0)+(sourceAttributes.title!=null?1:0)]:null;
global.document={querySelectorAll:s=>s===selector?[selectedResult]:[],
  createRange:()=>{let text;return {
    selectNodeContents:n=>{if(n.nodeType!==3 || n.parentNode.localName!=='code')
      throw Error('ONLY_ORIGINAL_CAPTION_TEXT');text=n;rangeTargets.push(n);},
    getClientRects:()=>{if(!text)throw Error('OWNED_TEXT_REQUIRED');
      return [{x:11,y:21,width:fragmentWidth,height:13}];}};}};
let lease,first=null,current=null,error=null,initialError=null;
let restoredRejected=false,closedRejected=false;
$before
try{lease=($docsOwnedChildLayoutRasterBindingScript)(request,
  ${jsonEncode(unit)},tag);
  first=JSON.parse(lease.read());
}catch(e){initialError=String(e.message);}
if(lease){
  $after
  try{current=JSON.parse(lease.read());}catch(e){error=String(e.message);}
  $restore
  if(error){try{lease.read();}catch(e){restoredRejected=true;}}
  else{lease.finish();try{lease.read();}catch(e){closedRejected=true;}}
}
console.log(JSON.stringify({first,current,error,initialError,restoredRejected,
  closedRejected,cssReads,rangeTargetCount:rangeTargets.length,
  rangeTargetsAreOwned:rangeTargets.every(n=>n.parentNode.localName==='code'),
  sameFrame:lease?.root===owner}));
''';
  final directory = Directory.systemTemp.createTempSync('owned-child-layout-');
  try {
    final file = File('${directory.path}/probe.cjs')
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
    test('original $tag keeps same frame and closes the diagnostic', () async {
      final result = await _observe(await _original(tag));
      expect(result['initialError'], isNull);
      expect(result['error'], isNull);
      expect(result['sameFrame'], true);
      expect(result['closedRejected'], true);
      final first = result['first']! as Map;
      expect(first, result['current']);
      final layout = first['ownedChildLayout']! as Map;
      expect(layout['opaqueCardInteriorsRead'], false);
      expect(layout['pairEligible'], false);
      expect(layout['usedShaperLocaleOrTextScalerProved'], false);
      if (tag == 'SizeSpec') {
        final raw = _sizeRowCount(await _original(tag));
        final fragments = layout['ownedCaptionFragments']! as List;
        expect(fragments, hasLength(raw));
        expect(
          fragments.map((f) => (f as Map)['index']),
          List.generate(raw, (index) => index),
        );
        expect(result['rangeTargetsAreOwned'], true);
        expect(result['rangeTargetCount'], greaterThan(0));
        final rows = layout['rows']! as List;
        expect(
          rows.every(
            (r) => ((r as Map)['rawStyle'] as Map?)?['line-height'] == 'normal',
          ),
          true,
        );
      } else {
        expect(layout['ownedCaptionFragments'], isEmpty);
        expect(result['rangeTargetCount'], 0);
      }
    });
  }

  test('Card opaque descendants and text are never consumed', () async {
    final result = await _observe(
      await _original('Card'),
      before: '''
const frontier=bodyWrapper.childNodes.find(n=>n.nodeType===1);
if(!frontier)throw Error('ORIGINAL_CARD_ELEMENT_FRONTIER_REQUIRED');
for(const name of ['childNodes','textContent','data'])
  Object.defineProperty(frontier,name,{get:()=>{
    throw Error('OPAQUE_INTERIOR_READ');}});
''',
    );
    expect(result['initialError'], isNull);
    expect(result['error'], isNull);
    expect(result['rangeTargetCount'], 0);
  });

  final changes = <String, ({String tag, String change, String restore})>{
    'equal-looking caption replacement': (
      tag: 'SizeSpec',
      change: '''
const original=figure.childNodes.indexOf(caption);
figure.childNodes[original]=
  Object.assign(Object.create(Element.prototype),caption);
''',
      restore: 'figure.childNodes[original]=caption;',
    ),
    'owned text mutation': (
      tag: 'SizeSpec',
      change: '''
const old=code.childNodes[0].data;
code.childNodes[0].data='changed';
''',
      restore: 'code.childNodes[0].data=old;',
    ),
    'caption reparent': (
      tag: 'SizeSpec',
      change: 'code.childNodes[0].parentNode=figure;',
      restore: 'code.childNodes[0].parentNode=code;',
    ),
    'row reorder': (
      tag: 'SizeSpec',
      change: 'owner.childNodes.reverse();',
      restore: 'owner.childNodes.reverse();',
    ),
    'raw style drift': (
      tag: 'SizeSpec',
      change: "code.css['font-size']='18px';",
      restore: "delete code.css['font-size'];",
    ),
    'fragment drift': (
      tag: 'SizeSpec',
      change: 'fragmentWidth=19;',
      restore: 'fragmentWidth=17;',
    ),
    'same opaque root replacement': (
      tag: 'Card',
      change: '''
const at=bodyWrapper.childNodes.findIndex(n=>n.nodeType===1);
const old=bodyWrapper.childNodes[at];
bodyWrapper.childNodes[at]=Object.assign(Object.create(Element.prototype),old);
''',
      restore: 'bodyWrapper.childNodes[at]=old;',
    ),
    'wrapper attribute drift': (
      tag: 'Card',
      change: "bodyWrapper.setAttribute('data-stale','true');",
      restore: "bodyWrapper.removeAttribute('data-stale');",
    ),
    'wrapper geometry drift': (
      tag: 'Card',
      change: 'bodyWrapper.rectWidth=139;',
      restore: 'delete bodyWrapper.rectWidth;',
    ),
    'source receipt equal replacement': (
      tag: 'Card',
      change:
          'const old=request.currentSsrSource;request.currentSsrSource= '
          'JSON.parse(JSON.stringify(old));',
      restore: 'request.currentSsrSource=old;',
    ),
    'callback closes while reading': (
      tag: 'Card',
      change: 'cssMutation=()=>lease.finish();',
      restore: '',
    ),
  };
  for (final entry in changes.entries) {
    test('observed ${entry.key} then restoration revokes old lease', () async {
      final result = await _observe(
        await _original(entry.value.tag),
        after: entry.value.change,
        restore: entry.value.restore,
      );
      expect(result['initialError'], isNull);
      expect(result['error'], isNotNull);
      expect(result['restoredRejected'], true);
    });
  }

  test('unsupported source rejects before computed CSS', () async {
    final result = await _observe(
      await _original('SizeSpec'),
      before: "request.source.logicalUnitId='registry-scene-frame';",
    );
    expect(result['initialError'], 'DOCS_OWNED_CHILD_LAYOUT_UNSUPPORTED');
    expect(result['cssReads'], 0);
  });
}

int _sizeRowCount(_Original original) =>
    (original.receipt['currentRaw']! as Map)['rowCount']! as int;
