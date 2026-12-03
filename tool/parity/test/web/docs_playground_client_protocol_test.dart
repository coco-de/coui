import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/probe_spec.dart';
import '../../src/web/box_padding_observation_probe.dart';
import '../../src/web/client_box_source_protocol.dart';
import '../../src/web/computed_style_probe.dart';
import '../../src/web/docs_playground_binding.dart';

// Authored protocol fixtures do not represent a real mounted Jaspr operation.
// The browser suite separately exercises the original runtimeCaptureApp route.
MatrixEntry _entry({
  String variant = 'docs-v2-00000000000000000000000000000000',
  BoxObservationSourceSpec source = BoxObservationSourceSpec.docsPlayground,
}) => MatrixEntry.fromJson({
  'component': 'chat',
  'variant': variant,
  'theme': 'light',
  'surfaceStyle': 'defaultStyle',
  'tier': 't2',
  'probes': [
    rootProbeSpec(
      key: 'chat-$variant-light-defaultStyle',
      flutterClassName: 'source-only',
      boxObservationSource: source,
    ).toJson(),
  ],
});

Future<Map<String, Object?>> _run({
  String before = '',
  String during = '',
  String duringLegacy = '',
  bool own = false,
  bool combined = false,
  Object? sceneComponent = 'chat',
}) async {
  final descriptor = clientBoxSourceDescriptor(
    _entry(),
    additiveBoxObservations: true,
  )!;
  final legacy = computedStyleProbeScript;
  const prefix = '(selector) => (';
  const suffix = ')(selector)';
  expect(legacy.startsWith(prefix) && legacy.endsWith(suffix), true);
  final originalLegacy = legacy.substring(
    prefix.length,
    legacy.length - suffix.length,
  );
  final whole = sourceValidatedComputedStyleAndBoxScript(
    boxPaddingObservationScript,
  );
  expect(whole.split(originalLegacy).length, 2);
  // This replacement is a test-only legacy phase callback; it never claims
  // paint/SSR/source ownership. The actual combined wrapper and box run intact.
  final protocolCombined = whole.replaceFirst(
    originalLegacy,
    '(selector)=>{$duringLegacy return JSON.stringify({protocolOnly:true});}',
  );
  final script =
      '''
const html='http://www.w3.org/1999/xhtml';
const node=(tag,attributes={},children=[])=>{
  const n={nodeType:1,namespaceURI:html,localName:tag,tagName:tag.toUpperCase(),isConnected:true,childNodes:children,parentElement:null,parentNode:null};
  n.a=attributes;n.getAttribute=k=>n.a[k]??null;
  Object.defineProperty(n,'attributes',{configurable:true,get:()=>Object.entries(n.a).map(([name,value])=>({name,value}))});
  Object.defineProperty(n,'children',{get:()=>n.childNodes.filter(c=>c.nodeType===1)});
  n.classList={contains:c=>(n.a.class??'').split(' ').includes(c),[Symbol.iterator]:function*(){yield*(n.a.class??'').split(' ').filter(Boolean);}};
  n.contains=c=>c===n||n.childNodes.some(x=>x===c||x.contains?.(c));
  for(const c of children){c.parentNode=n;c.parentElement=n;}
  return n;
};
const text=()=>({nodeType:3,isConnected:true,parentNode:null});
const opaque=(tag='div')=>node(tag);
const descriptor=${jsonEncode(descriptor)},variant=${jsonEncode(_entry().variant)};
const sceneComponent=${jsonEncode(sceneComponent)};
const names=['capture','host','content','playground','ambient-root','scroll-root','backdrop','inner','main','stage','platforms','panes','pane'];
const fixed={host:{id:'docs-shell',class:'docs manual',style:'width: 100%; min-width: 0','data-docs-scene':variant},
  content:{class:'content'},playground:{class:'docs-playground not-content','data-coui-typography-tier':'desktop'},
  inner:{class:'docs-playground-inner','data-playground-component':sceneComponent},main:{class:'docs-playground-main'},stage:{class:'docs-playground-stage'},
  platforms:{class:'docs-playground-platforms'},panes:{class:'docs-playground-panes'},pane:{class:'docs-playground-pane'}};
const nodes=Object.fromEntries(names.map(r=>[r,node(r==='content'?'section':'div',fixed[r]??{})]));
nodes.capture.a={'data-parity-key':descriptor.entryKey,'data-parity-client-key':descriptor.entryKey,style:'display: flex; width: 800px'};
const set=(n,c)=>{n.childNodes=c;for(const x of c){x.parentNode=n;x.parentElement=n;}};
const preview=opaque(),controls=node('div',{class:'docs-playground-controls'}),toggle=opaque();
set(nodes.capture,[nodes.host]);set(nodes.host,[nodes.content]);set(nodes.content,[nodes.playground]);
set(nodes.playground,[text(),nodes['ambient-root']]);
set(nodes['ambient-root'],[opaque('style'),opaque('style'),nodes['scroll-root']]);
set(nodes['scroll-root'],[opaque('style'),nodes.backdrop,...Array.from({length:4},()=>opaque())]);
set(nodes.backdrop,[nodes.inner]);set(nodes.inner,[nodes.main]);set(nodes.main,[nodes.stage,controls]);
set(nodes.stage,[nodes.platforms,nodes.panes]);set(nodes.platforms,[toggle]);set(nodes.panes,[nodes.pane]);set(nodes.pane,[preview]);
const shape=n=>n.nodeType===3?{nodeType:3}:{nodeType:1,namespaceURI:n.namespaceURI,localName:n.localName};
const token=n=>{const r=names.find(r=>nodes[r]===n);return r?{owned:r}:{opaque:shape(n)};};
const slots={inner:[[nodes.main],[]]};
const raw={kind:'current-client-docs-playground-stage-raw-v1',sceneReference:variant,quantityBoundary:'own-docs-playground-stage-only',factoryOrCallbackReplayed:false,opaqueInteriorsRead:false,
  ownedOrder:names,ownedGraph:names.map(role=>({role,namespaceURI:html,localName:nodes[role].localName,attributes:{...nodes[role].a},
    slots:(slots[role]??(role==='playground'||role==='scroll-root'?[nodes[role].childNodes]:nodes[role].childNodes.map(n=>[n]))).map(s=>s.map(token))}))};
const payload={key:descriptor.entryKey,component:'chat',variant,width:800,scene:{tag:'Playground',selections:[{component:sceneComponent}]},currentClientBoxSource:descriptor};
const url='file:///protocol-only.html#'+encodeURIComponent(JSON.stringify(payload));
const authority={component:'chat',reference:variant,tag:'Playground',documentPath:'/protocol-only/chat.md',documentSha256:'0'.repeat(64),sourceClosureSha256:'1'.repeat(64),manifestSha256:'2'.repeat(64),sceneValueSha256:'3'.repeat(64)};
const operation={kind:'canonical-runtime-navigation-v1',navigationURL:url,preparedPayload:payload,authority,payloadAuthority:{...authority}};
const receipt={...descriptor,currentRaw:raw,completeRawSlotCount:13,rawOrderFromPublicProducerLists:true,harnessURL:url};
let typedValid=true,selectors=0,cssReads=0,events=0;
const reply={receipt,capture:nodes.capture,registryRoot:nodes.playground,stageOwner:nodes.stage,ownedNodes:names.map(r=>nodes[r]),validateCurrentBinding:()=>typedValid};
global.location={href:url,hash:'#'+url.split('#')[1]};
global.document={querySelectorAll:s=>{selectors++;return s==='[data-parity-key]'?[nodes.capture]:[nodes.stage];}};
global.CustomEvent=class{constructor(type,options){this.type=type;this.detail=options.detail;}};
nodes.capture.dispatchEvent=e=>{events++;e.detail.response=reply;return true;};
global.getComputedStyle=()=>{cssReads++;$during return {display:'block',paddingTop:'11px',paddingRight:'13px',paddingBottom:'17px',paddingLeft:'19px'};};
const request={requested:true,selector:'#stage',layoutSelector:'#stage',source:descriptor.source,currentClientBoxSource:descriptor,runtimeOperationReceipt:operation};
$before
let result;
try{
  ${combined
          ? 'result=JSON.parse(($protocolCombined)(request));'
          : own
          ? 'result=JSON.parse(($boxPaddingObservationScript)(request));'
          : 'const bound=($docsPlaygroundRequestBindingScript)(request);result={applied:bound.applied,...(bound.error?{error:bound.error}:{}),...(bound.applied&&!bound.error?{current:bound.validateCurrentBinding()}: {})};'}
}catch(e){result={thrown:String(e)};}
console.log(JSON.stringify({result,selectors,cssReads,events}));
''';
  final temp = await Directory.systemTemp.createTemp(
    'coui-playground-protocol-',
  );
  late final ProcessResult process;
  try {
    final file = File('${temp.path}/fixture.cjs');
    await file.writeAsString(script);
    process = await Process.run(Platform.environment['PARITY_NODE'] ?? 'node', [
      file.path,
    ]);
  } finally {
    await temp.delete(recursive: true);
  }
  expect(process.exitCode, 0, reason: '${process.stderr}');
  return (jsonDecode(process.stdout as String) as Map).cast<String, Object?>();
}

void main() {
  test('closed descriptor preserves original tuple and false omission', () {
    final entry = _entry();
    final d = clientBoxSourceDescriptor(entry, additiveBoxObservations: true)!;
    expect(d['source'], BoxObservationSourceSpec.docsPlayground.toJson());
    expect(d['kind'], kClientDocsPlaygroundSourceKind);
    expect(
      clientBoxSourceDescriptor(entry, additiveBoxObservations: false),
      isNull,
    );
    expect(
      () => clientBoxSourceDescriptor(
        _entry(variant: 'default'),
        additiveBoxObservations: true,
      ),
      throwsStateError,
    );
  });
  test('protocol-only healthy owned prefix and zero codeView seat', () async {
    final r = await _run();
    expect(r['result'], {'applied': true, 'current': true});
    expect(r['cssReads'], 0);
  });
  test('inner component comes from the original scene selection', () async {
    // The protocol-only page/entry remains chat while its selected component
    // is autocomplete, as renderWebScene's componentName argument permits.
    final r = await _run(sceneComponent: 'autocomplete');
    expect(r['result'], {'applied': true, 'current': true});
    expect(r['cssReads'], 0);
  });
  for (final component in <Object?>['', null, 7, true]) {
    test('malformed selected component $component fails before DOM', () async {
      final r = await _run(sceneComponent: component);
      expect(
        (r['result']! as Map)['error'],
        'PLAYGROUND_ORIGINAL_COMPONENT_REQUIRED',
      );
      expect(r['selectors'], 0);
      expect(r['cssReads'], 0);
      expect(r['events'], 0);
    });
  }
  test(
    [
      'strict false is earlier than source/descript',
      'or/selector getters',
    ].join(),
    () async {
      final r = await _run(
        before: [
          "request.requested=false;for(const k of ['sou",
          "rce','currentClientBoxSource','runtimeOperat",
          "ionReceipt','selector'])Object.definePropert",
          "y(request,k,{get(){throw Error('poison');}})",
          ';',
        ].join(),
      );
      expect(r['result'], {'applied': false});
      expect(r['selectors'], 0);
      expect(r['events'], 0);
      final own = await _run(
        own: true,
        before: [
          "request.requested=false;for(const k of ['sou",
          "rce','currentClientBoxSource','runtimeOperat",
          "ionReceipt','selector'])Object.definePropert",
          "y(request,k,{get(){throw Error('poison');}})",
          ';',
        ].join(),
      );
      expect(own['result'], {'status': 'not-requested'});
      expect(own['selectors'], 0);
      expect(own['events'], 0);
    },
  );
  for (final flag in ['undefined', "'true'", 'null']) {
    test(
      'claimed malformed requested flag $flag fails before selectors',
      () async {
        for (final mode in ['binding', 'own', 'combined']) {
          final r = await _run(
            before: 'request.requested=$flag;',
            own: mode == 'own',
            combined: mode == 'combined',
          );
          final result = r['result']! as Map;
          if (mode == 'combined') {
            expect(
              result['thrown'],
              'Error: PLAYGROUND_ACTUAL_CLIENT_REQUEST_REQUIRED',
            );
          } else {
            expect(
              result['error'],
              'PLAYGROUND_ACTUAL_CLIENT_REQUEST_REQUIRED',
            );
          }
          expect(r['selectors'], 0);
          expect(r['cssReads'], 0);
          expect(r['events'], 0);
        }
      },
    );
  }
  for (final (name, mutation) in <(String, String)>[
    ('missing actual reply', 'nodes.capture.dispatchEvent=()=>true;'),
    ('wrong current phase', "descriptor.renderPhase='ssr';"),
    (
      'foreign source tuple',
      "request.source={...request.source,nativeAdapterId:'foreign'};",
    ),
    ('changed navigation', "operation.navigationURL='file:///other';"),
    ('typed rejection', 'typedValid=false;'),
    (
      'joint wrong inner component',
      [
        "nodes.inner.a['data-playground-component']='f",
        "oreign';raw.ownedGraph[7].attributes['data-pl",
        "ayground-component']='foreign';",
      ].join(),
    ),
    (
      'joint missing inner component',
      [
        "delete nodes.inner.a['data-playground-compone",
        "nt'];delete raw.ownedGraph[7].attributes['dat",
        "a-playground-component'];",
      ].join(),
    ),
    (
      'joint extra inner attribute',
      "nodes.inner.a.id='foreign';raw.ownedGraph[7].attributes.id='foreign';",
    ),
    (
      'joint inner style',
      [
        "nodes.inner.a.style='padding: 91px';raw.owned",
        "Graph[7].attributes.style='padding: 91px';",
      ].join(),
    ),
    (
      'joint inner event attribute',
      "nodes.inner.a.onclick='foreign()';"
          "raw.ownedGraph[7].attributes.onclick='foreign()';",
    ),
    (
      'inner wrapper with valid component attribute',
      [
        "const w=node('div',{},[nodes.main]);set(nodes",
        '.inner,[w]);raw.ownedGraph[7].slots[0]=[{opaq',
        'ue:shape(w)}];',
      ].join(),
    ),
    (
      'owner joint padding',
      [
        "nodes.stage.a.style='padding: 91px';raw.owne",
        "dGraph[9].attributes.style='padding: 91px';",
      ].join(),
    ),
    (
      'owned stage wrapper',
      [
        "const w=node('div',{},[nodes.panes]);set(nod",
        'es.stage,[nodes.platforms,w]);raw.ownedGraph',
        '[9].slots[1]=[{opaque:shape(w)}];',
      ].join(),
    ),
    ('owned roster extra', "raw.ownedOrder.push('extra');"),
    (
      'empty seat replaced',
      [
        'raw.ownedGraph[7].slots[1]=[{opaque:{nodeTyp',
        'e:3}}];set(nodes.inner,[nodes.main,text()]);',
      ].join(),
    ),
    (
      'foreign SVG namespace',
      [
        "preview.namespaceURI='http://www.w3.org/2000",
        "/svg';raw.ownedGraph[12].slots[0][0].opaque.",
        'namespaceURI=preview.namespaceURI;',
      ].join(),
    ),
  ]) {
    test('protocol rejects $name before own CSS', () async {
      final r = await _run(before: mutation, own: true);
      expect((r['result']! as Map)['status'], 'incomplete');
      expect(r['cssReads'], 0);
    });
  }
  for (final (field, value) in <(String, Object)>[
    ('schemaVersion', 2),
    ('quantityId', 'foreign'),
    ('logicalUnitId', 'foreign'),
    ('nativeAdapterId', 'foreign'),
    ('webAdapterId', 'foreign'),
  ]) {
    test('typed path rejects source field $field before selectors', () async {
      final r = await _run(
        before:
            'request.source={...request.source,$field:${jsonEncode(value)}};',
      );
      expect(
        (r['result']! as Map)['error'],
        'PLAYGROUND_ACTUAL_CLIENT_REQUEST_REQUIRED',
      );
      expect(r['selectors'], 0);
      expect(r['cssReads'], 0);
    });
  }
  for (final field in ['authority', 'payloadAuthority']) {
    test('typed path requires original operation $field', () async {
      final r = await _run(before: 'operation.$field=null;');
      expect((r['result']! as Map)['error'], 'MISSING_PLAYGROUND_OPERATION');
      expect(r['selectors'], 0);
      expect(r['cssReads'], 0);
    });
  }
  for (final field in ['component', 'reference', 'tag']) {
    test('typed path keeps original operation argument $field', () async {
      final r = await _run(before: "authority.$field='foreign';");
      expect(
        (r['result']! as Map)['error'],
        'PLAYGROUND_OPERATION_VALUE_MISMATCH',
      );
      expect(r['selectors'], 0);
      expect(r['cssReads'], 0);
    });
  }
  for (final field in [
    'documentSha256',
    'sourceClosureSha256',
    'manifestSha256',
    'sceneValueSha256',
  ]) {
    test('typed path keeps original hash grammar $field', () async {
      final r = await _run(before: "authority.$field='invalid';");
      expect((r['result']! as Map)['error'], 'INVALID_SCENE_VALUE_AUTHORITY');
      expect(r['selectors'], 0);
      expect(r['cssReads'], 0);
    });
  }
  test('typed path keeps original document path requirement', () async {
    final r = await _run(before: "authority.documentPath='';");
    expect((r['result']! as Map)['error'], 'INVALID_SCENE_VALUE_AUTHORITY');
    expect(r['selectors'], 0);
    expect(r['cssReads'], 0);
  });
  for (final field in [
    'component',
    'reference',
    'tag',
    'documentPath',
    'documentSha256',
    'sourceClosureSha256',
    'manifestSha256',
    'sceneValueSha256',
  ]) {
    test('typed path keeps all payload authority equality: $field', () async {
      final r = await _run(
        before: "operation.payloadAuthority.$field='foreign';",
      );
      expect(
        (r['result']! as Map)['error'],
        'PLAYGROUND_PAYLOAD_AUTHORITY_CHANGED',
      );
      expect(r['selectors'], 0);
      expect(r['cssReads'], 0);
    });
  }
  test(
    'opaque controls root attributes and interiors are not authority',
    () async {
      final r = await _run(
        before: [
          "for(const k of ['attributes','classList','childNodes',",
          "'textContent','outerHTML'])Object.defineProperty(controls,k,",
          "{get(){throw Error('opaque controls read');}});",
        ].join(),
      );
      expect((r['result']! as Map)['current'], true);
    },
  );
  test('opaque preview interiors are never authority', () async {
    final r = await _run(
      before: [
        "for(const k of ['attributes','childNodes','t",
        "extContent','outerHTML'])Object.defineProper",
        "ty(preview,k,{get(){throw Error('foreign int",
        "erior');}});",
      ].join(),
    );
    expect((r['result']! as Map)['current'], true);
  });
  test('actual CSS sampling rechecks held typed route', () async {
    final r = await _run(own: true, during: 'typedValid=false;');
    expect(
      (r['result']! as Map)['error'],
      'PLAYGROUND_BINDING_CHANGED_DURING_CSS_READ',
    );
    expect(r['cssReads'], 1);
  });
  test('actual CSS sampling rechecks receipt nested identities', () async {
    final r = await _run(own: true, during: 'receipt.currentRaw={...raw};');
    expect(
      (r['result']! as Map)['error'],
      'PLAYGROUND_BINDING_CHANGED_DURING_CSS_READ',
    );
  });
  test(
    'combined protocol shares the first reply across both samplers',
    () async {
      final r = await _run(combined: true);
      final result = r['result']! as Map;
      expect(result['legacy'], {'protocolOnly': true});
      expect((result['box'] as Map)['status'], 'source-complete');
      expect(r['events'], 2);
    },
  );
  for (final (name, mutation) in <(String, String)>[
    ('typed current ref', 'typedValid=false;'),
    ('nested raw replacement', 'receipt.currentRaw={...raw};'),
    ('current owner declaration', "nodes.stage.a.style='padding: 91px';"),
    (
      'joint selected component declaration',
      [
        "nodes.inner.a['data-playground-component']='f",
        "oreign';raw.ownedGraph[7].attributes['data-pl",
        "ayground-component']='foreign';",
      ].join(),
    ),
  ]) {
    test('combined phase rejects $name during legacy', () async {
      final r = await _run(combined: true, duringLegacy: mutation);
      expect(
        (r['result']! as Map)['thrown'],
        'Error: PLAYGROUND_BINDING_CHANGED_DURING_LEGACY_READ',
      );
      expect(r['cssReads'], 0);
    });
    test('combined phase rejects $name during box', () async {
      final r = await _run(combined: true, during: mutation);
      expect(
        (r['result']! as Map)['thrown'],
        'Error: PLAYGROUND_BINDING_CHANGED_DURING_BOX_READ',
      );
    });
  }
  test(
    'own sampler labels prefix separately from whole foreign tree',
    () async {
      final r = await _run(own: true);
      final result = r['result']! as Map;
      expect(result['status'], 'source-complete');
      expect(result['clientDomWholeTreeValidated'], false);
      expect(result['clientOwnedPrefixValidated'], true);
      expect(result['foreignInteriorUsedForAuthority'], false);
      expect(result['canonicalComparisonEligible'], false);
    },
  );
}
