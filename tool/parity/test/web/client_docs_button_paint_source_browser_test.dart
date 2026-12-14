@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:jaspr/dom.dart' show div, figure;
import 'package:jaspr_test/client_test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_original_button_role_capture.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_original_button_role.dart';
import '../../src/web/client_box_source_protocol.dart';
import '../../src/web/client_docs_button_paint_source.dart';
import '../../src/web/runtime_capture_entry.dart' show runtimeCaptureApp;

@JS('Function')
external JSFunction _function(String parameter, String body);

// Literal original Button documentation inputs, parsed by the normal parser.
// These focused fixtures do not claim the complete manifest or actual capture.
const _markdown = '''
<SizeSpec component="button" label="버튼" />

<Cards columns="3">
<Card component="button" props="shape=rectangle" label="저장하기" title="rectangle">

기본 모양입니다. 라벨이 있는 모든 버튼에 씁니다.

</Card>
</Cards>
''';

DocsScene _scene(String tag) => visibleDocsScenes(
  _markdown,
  sourcePath: 'docs_core/content/components/button.md',
).singleWhere((scene) => scene.tag == tag);

Map<String, Object?> _config(String tag, {bool requested = true}) {
  final scene = _scene(tag);
  final key = 'button-${scene.reference}-light-defaultStyle';
  final source = tag == 'SizeSpec'
      ? BoxObservationSourceSpec.docsSizePreview
      : BoxObservationSourceSpec.wholeDocCard;
  final entry = MatrixEntry.fromJson({
    'component': 'button',
    'variant': scene.reference,
    'theme': 'light',
    'surfaceStyle': 'defaultStyle',
    'tier': 't2',
    'probes': [
      rootProbeSpec(
        key: key,
        flutterClassName: 'source-only-browser-fixture',
        boxObservationSource: source,
      ).toJson(),
    ],
  });
  return {
    'key': key,
    'component': 'button',
    'variant': scene.reference,
    'width': 800,
    'scene': scene.toJson(),
    if (requested)
      'currentClientBoxSource': clientBoxSourceDescriptor(
        entry,
        additiveBoxObservations: false,
        clientButtonPaintRoots: true,
      ),
  };
}

DocsSurfaceCaptureRequest _request(DocsScene scene) {
  final entry = MatrixEntry(
    component: 'button',
    variant: scene.reference,
    theme: ParityTheme.light,
    surfaceStyle: coui.CoreSurfaceStyleId.defaultStyle,
    tier: ParityTier.t2,
    probes: [
      rootProbeSpec(
        key: 'button-${scene.reference}-light-defaultStyle',
        flutterClassName: 'browser-fixture-not-source-authority',
        boxObservationSource: scene.tag == 'SizeSpec'
            ? BoxObservationSourceSpec.docsSizePreview
            : BoxObservationSourceSpec.wholeDocCard,
      ),
    ],
  );
  return DocsSurfaceCaptureRequest(
    captureId: 'original-role-browser-fixture',
    descriptor: entry.toJson(),
    identity: DocsSurfaceIdentity(
      quantityId: DocsCaptureSurface.quantity,
      recipeVersion: 1,
      sceneValueSha256: DocsCaptureSurface(
        scene,
        sourceComponent: 'button',
      ).sceneValueSha256,
      descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
      sourceHead: 'a' * 40,
      sourceTree: 'b' * 40,
      sharedCaseId: null,
      sharedCaseSha256: null,
    ),
    context: DocsSurfaceContext(
      themeMode: 'light',
      style: 'defaultStyle',
      interactionCase: 'initial',
      semanticCheckpoint: 'original-role-browser-fixture-ready',
      settlingPolicy: 'normal-host-fonts-finite-animations',
      constraintPolicyId: 'browser-fixture-not-paired-constraints',
      constraintParameters: {},
    ),
    dependencies: {
      for (final field in PropertyField.values)
        field: switch (field) {
          PropertyField.borderColor => {PropertyField.borderWidthPx},
          PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
          _ => {},
        },
    },
  );
}

Map<String, Object?> _roleConfig(String tag) {
  final scene = _scene(tag);
  return {
    ..._config(tag),
    'originalButtonRoleCase': DocsOriginalButtonRoleCase(
      originalRequest: _request(scene),
      scene: scene,
    ).toJson(),
  };
}

Map<String, Object?> _roleExchange(
  Map<String, Object?> config, {
  String after = '',
}) {
  final value = _function('_', '''
const capture=[...document.querySelectorAll('[data-parity-client-key]')]
  .find(n=>n.getAttribute('data-parity-key')===${jsonEncode(config['key'])});
const request=${jsonEncode(config['originalButtonRoleCase'])},exchange={request};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonConsumedRolesEvent',
  {detail:exchange,bubbles:false}));
if(exchange.error)return JSON.stringify({error:exchange.error,history:exchange.response?.capture});
const reply=exchange.response;
if(!reply)return JSON.stringify({absent:true});
const initial=reply.validateCurrentBinding(reply),history=JSON.stringify(reply.capture);
let observed=null;
$after
return JSON.stringify({initial,observed,current:reply.validateCurrentBinding(reply),
  sameHistory:JSON.stringify(reply.capture)===history,capture:reply.capture,
  replyKeys:Object.keys(reply)});
''').callAsFunction();
  return (jsonDecode(value!.dartify()! as String) as Map).cast();
}

Future<void> _ready({bool requireProducer = true}) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (DateTime.now().isBefore(deadline)) {
    final ready = _function('_', '''
const captures=Array.from(document.querySelectorAll('[data-parity-client-key]'));
if(captures.length!==1 || captures[0].querySelectorAll('#docs-shell > section.content').length!==1)return false;
const capture=captures[0],marker=capture.getAttribute('data-parity-client-button-ready');
if(marker==='failed')throw Error('Normal Button client initialization failed');
return ${requireProducer ? "marker===capture.getAttribute('data-parity-key')" : 'true'};
''').callAsFunction();
    if (ready.dartify() == true) {
      // The marker is readiness only; the first source exchange remains below.
      await Future<void>.delayed(Duration.zero);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 16));
  }
  fail('Original documentation client body did not mount');
}

Map<String, Object?> _exchange(
  Map<String, Object?> config, {
  String after = '',
}) {
  final value = _function('_', '''
const capture=Array.from(document.querySelectorAll('[data-parity-client-key]')).find(n=>n.getAttribute('data-parity-key')===${jsonEncode(config['key'])});
const request=${jsonEncode(config['currentClientBoxSource'])};
const exchange={request};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonPaintSourceEvent',{detail:exchange,bubbles:false}));
if(exchange.error)return JSON.stringify({error:exchange.error});
const reply=exchange.response;
if(!reply)return JSON.stringify({absent:true});
const initial=reply.validateCurrentBinding(reply);
let observed=null;
$after
return JSON.stringify({initial,observed,current:reply.validateCurrentBinding(reply),receipt:reply.receipt});
''').callAsFunction();
  return (jsonDecode(value!.dartify()! as String) as Map)
      .cast<String, Object?>();
}

void main() {
  testClient('root-only default has no consumed-role listener', (tester) async {
    final config = _config('Card');
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final roleConfig = _roleConfig('Card');
    expect(_roleExchange(roleConfig), {'absent': true});
    expect(_exchange(config)['current'], true);
  });
  for (final tag in ['SizeSpec', 'Card']) {
    testClient('normal $tag consumed roles use the one actual factory', (
      tester,
    ) async {
      final config = _roleConfig(tag);
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _roleExchange(config);
      expect(result['initial'], true);
      expect(result['current'], true);
      expect(result['replyKeys'], ['capture', 'validateCurrentBinding']);
      final captured = DocsOriginalButtonRoleCapture.fromJson(
        result['capture'],
        roleCase: DocsOriginalButtonRoleCase.fromJson(
          config['originalButtonRoleCase'],
        ),
        platform: 'web',
      );
      expect(captured.records, hasLength(tag == 'SizeSpec' ? 6 : 1));
      for (final record in captured.records.values) {
        expect(
          record.observation.fields.map((field) => field.field),
          PropertyField.values,
        );
        expect(record.observation.localEvidence.frameId, isNull);
        expect(record.observation.localEvidence.sourceProofId, isNull);
      }
      // The old exact5 root exchange remains available on the same factory.
      expect((_exchange(config)['receipt']! as Map)['normalFactoryCalls'], 1);
    });
    testClient(
      'normal $tag equal root clone before consumed acquisition rejects',
      (tester) async {
        final config = _roleConfig(tag);
        tester.pumpComponent(runtimeCaptureApp(config));
        await _ready();
        final changed = _function('_', '''
const capture=[...document.querySelectorAll('[data-parity-client-key]')][0];
const selected=capture.querySelector(${jsonEncode(tag == 'SizeSpec' ? '.docs-size-spec' : '.docs-card')});
const frame=${tag == 'SizeSpec' ? 'selected.children[0]' : 'selected'};
const owner=frame.children[0].children[0],parent=owner.parentNode,clone=owner.cloneNode(true);
parent.replaceChild(clone,owner);
const exchange={request:${jsonEncode(config['originalButtonRoleCase'])}};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonConsumedRolesEvent',
  {detail:exchange,bubbles:false}));
parent.replaceChild(owner,clone);
const again={request:exchange.request};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonConsumedRolesEvent',
  {detail:again,bubbles:false}));
return JSON.stringify({first:typeof exchange.error==='string',again:typeof again.error==='string'});
''').callAsFunction();
        expect(jsonDecode(changed!.dartify()! as String), {
          'first': true,
          'again': true,
        });
      },
    );
    for (final mutation in ['clone', 'reparent', 'attribute']) {
      testClient(
        'normal $tag role $mutation cannot recover after restoration',
        (tester) async {
          final config = _roleConfig(tag);
          tester.pumpComponent(runtimeCaptureApp(config));
          await _ready();
          final result = _roleExchange(
            config,
            after:
                '''
const registry=capture.querySelector('.docs-size-spec')||capture.querySelector('.docs-card');
const frame=${tag == 'SizeSpec' ? 'registry.children[0]' : 'registry'};
const owner=frame.children[0].children[0],parent=owner.parentNode,next=owner.nextSibling;
if(${jsonEncode(mutation)}==='clone'){
  const clone=owner.cloneNode(true);parent.replaceChild(clone,owner);
  observed=reply.validateCurrentBinding(reply);parent.replaceChild(owner,clone);
}else if(${jsonEncode(mutation)}==='reparent'){
  frame.appendChild(owner);observed=reply.validateCurrentBinding(reply);
  parent.insertBefore(owner,next);
}else{
  owner.setAttribute('data-test-role-mutation','changed');
  observed=reply.validateCurrentBinding(reply);owner.removeAttribute('data-test-role-mutation');
}
''',
          );
          expect(result['initial'], true);
          expect(result['observed'], false);
          expect(result['current'], false);
          expect(result['sameHistory'], true);
        },
      );
    }
    testClient(
      'normal $tag CSS-only sample change stays retired after restoration',
      (tester) async {
        final config = _roleConfig(tag);
        tester.pumpComponent(runtimeCaptureApp(config));
        await _ready();
        final result = _roleExchange(
          config,
          after: '''
const style=document.createElement('style');
style.textContent='[data-parity-client-key] button { opacity:0.375!important; }';
document.head.appendChild(style);
try{observed=reply.validateCurrentBinding(reply);}finally{style.remove();}
''',
        );
        expect(result['initial'], true);
        expect(result['observed'], false);
        expect(result['current'], false);
        expect(result['sameHistory'], true);
      },
    );
    testClient('normal $tag copied consumed-case request permanently retires', (
      tester,
    ) async {
      final config = _roleConfig(tag);
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _roleExchange(
        config,
        after:
            '''
const copied={request:JSON.parse(JSON.stringify(request))};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonConsumedRolesEvent',
  {detail:copied,bubbles:false}));observed=typeof copied.error==='string';
''',
      );
      expect(result['initial'], true);
      expect(result['observed'], true);
      expect(result['current'], false);
      expect(result['sameHistory'], true);
    });
  }

  for (final tag in ['SizeSpec', 'Card']) {
    testClient('actual normal $tag retains only original own roots', (
      tester,
    ) async {
      final config = _config(tag);
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(
        config,
        after: '''
observed=reply.roots.every((row,i)=>row.node.isConnected && row.role===reply.receipt.currentRaw.roots[i].role);
''',
      );
      expect(result['initial'], true);
      expect(result['current'], true);
      expect(result['observed'], true);
      final receipt = result['receipt']! as Map;
      expect(receipt.keys, hasLength(17));
      expect(receipt['kind'], kClientDocsButtonPaintSourceKind);
      expect(receipt['normalFactoryCalls'], 1);
      expect(receipt['runtimeGeneration'], 1);
      expect(receipt['suppliedInteriorsRead'], false);
      for (final flag in _flags) {
        expect(receipt[flag], false);
      }
      final raw = receipt['currentRaw']! as Map;
      expect(raw.keys.toSet(), {
        'kind',
        'sceneTag',
        'sceneReference',
        'component',
        'logicalUnitId',
        'frame',
        'roots',
      });
      expect(raw['sceneTag'], tag);
      expect(raw['sceneReference'], config['variant']);
      final rows = raw['roots']! as List;
      expect(rows, hasLength(tag == 'SizeSpec' ? 6 : 1));
      for (final (i, value) in rows.indexed) {
        final row = value as Map;
        expect(row.keys.toSet(), {'role', 'pathFromFrame', 'button', 'root'});
        expect(
          row['role'],
          tag == 'SizeSpec' ? 'size-row:$i.preview' : 'card-preview',
        );
        expect(row['pathFromFrame'], [if (tag == 'SizeSpec') i else 0, 0]);
        final button = row['button']! as Map;
        expect(button.keys.toSet(), {
          'variant',
          'size',
          'shape',
          'tag',
          'expanded',
          'enabled',
          'href',
          'external',
        });
        expect(button['enabled'], isNull);
        expect(button['href'], isNull);
        expect((row['root']! as Map)['localName'], button['tag']);
      }
    });
  }

  testClient('omitted opt-in keeps normal body without new listener', (
    tester,
  ) async {
    final config = _config('SizeSpec', requested: false);
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready(requireProducer: false);
    expect(
      _exchange({
        ...config,
        'currentClientBoxSource': _config('SizeSpec')['currentClientBoxSource'],
      }),
      {'absent': true},
    );
  });

  for (final (name, mutate) in <(String, String)>[
    (
      'root equal-shaped replacement',
      '''
const node=reply.roots[0].node;
node.parentNode.replaceChild(node.cloneNode(true),node);
''',
    ),
    (
      'foreign role parent',
      '''
reply.layoutRoot.appendChild(reply.roots[0].node);
''',
    ),
    (
      'owned parent roster extra',
      '''
reply.roots[0].node.parentNode.appendChild(document.createElement('div'));
''',
    ),
    ('root detached', 'reply.roots[0].node.remove();'),
    (
      'root own attribute',
      '''
reply.roots[0].node.setAttribute('data-currentness-negative','changed');
''',
    ),
    (
      'root own style',
      '''
reply.roots[0].node.style.setProperty('padding-left','99px');
''',
    ),
    ('equal reply roots array', 'reply.roots=[...reply.roots];'),
    ('equal role object', 'reply.roots[0]={...reply.roots[0]};'),
    (
      'receipt data mutation',
      'reply.receipt.currentRaw.roots[0].button.size="xl";',
    ),
  ]) {
    testClient('actual cached roots reject $name', (tester) async {
      final config = _config('SizeSpec');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(config, after: mutate);
      expect(result['initial'], true);
      expect(result['current'], false);
    });
  }

  testClient(
    'settled own root clone before acquisition is permanently refused',
    (
      tester,
    ) async {
      final config = _config('SizeSpec');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final value = _function('_', '''
const capture=document.querySelector('[data-parity-client-key]');
const selected=capture.querySelector('.docs-size-spec');
const frame=selected.children[0],parent=frame.children[0];
const node=parent.children[0],next=node.nextSibling,clone=node.cloneNode(true);
const request=${jsonEncode(config['currentClientBoxSource'])};
const exchange=()=>{const value={request};capture.dispatchEvent(new CustomEvent('$kClientDocsButtonPaintSourceEvent',{detail:value,bubbles:false}));return value;};
let first,restored;
try{parent.replaceChild(clone,node);first=exchange();}
finally{if(clone.parentNode===parent)parent.replaceChild(node,clone);else parent.insertBefore(node,next?.parentNode===parent?next:null);}
restored=exchange();
return JSON.stringify({first:first.error,restored:restored.error,original:parent.children[0]===node && node.nextSibling===next,firstReplyAbsent:first.response==null,restoredReplyAbsent:restored.response==null});
''').callAsFunction();
      final result = jsonDecode(value!.dartify()! as String) as Map;
      expect(result['first'], contains('CLIENT_DOCS_BUTTON_PAINT:'));
      expect(result['restored'], contains('CLIENT_DOCS_BUTTON_PAINT:'));
      expect(result['original'], true);
      expect(result['firstReplyAbsent'], true);
      expect(result['restoredReplyAbsent'], true);
    },
  );

  testClient('observed own-attribute drift stays retired after restoration', (
    tester,
  ) async {
    final config = _config('Card');
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final result = _exchange(
      config,
      after: '''
const node=reply.roots[0].node, original=node.getAttribute('style');
node.setAttribute('style','padding-left: 99px');
observed=reply.validateCurrentBinding(reply);
if(original===null)node.removeAttribute('style');else node.setAttribute('style',original);
''',
    );
    expect(result['initial'], true);
    expect(result['observed'], false);
    expect(result['current'], false);
  });

  testClient('root and supplied Text interiors remain opaque', (tester) async {
    final config = _config('SizeSpec');
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final result = _exchange(
      config,
      after: '''
for(const {node} of reply.roots)for(const key of ['children','childNodes','textContent','innerHTML'])Object.defineProperty(node,key,{configurable:true,get(){throw Error('opaque interior read');}});
''',
    );
    expect(result['initial'], true);
    expect(result['current'], true);
  });

  testClient('equal second request is refused and revokes retained reply', (
    tester,
  ) async {
    final config = _config('Card');
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final result = _exchange(
      config,
      after:
          '''
const repeated={request:{...request}};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonPaintSourceEvent',{detail:repeated,bubbles:false}));
observed=typeof repeated.error==='string';
''',
    );
    expect(result['initial'], true);
    expect(result['observed'], true);
    expect(result['current'], false);
  });

  testClient('validator reentry retires without reminting a reply', (
    tester,
  ) async {
    final config = _config('Card');
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final result = _exchange(
      config,
      after: '''
const held=reply.capture;
Object.defineProperty(reply,'capture',{configurable:true,get(){reply.validateCurrentBinding(reply);return held;}});
observed=reply.validateCurrentBinding(reply);
Object.defineProperty(reply,'capture',{configurable:true,value:held,writable:true});
''',
    );
    expect(result['initial'], true);
    expect(result['observed'], false);
    expect(result['current'], false);
  });

  testClient(
    'public detach retires cached reply without requiring DOM removal',
    (
      tester,
    ) async {
      final config = _config('Card');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      expect(
        _exchange(
          config,
          after: '''
globalThis.__clientButtonOldReply=reply;
''',
        )['current'],
        true,
      );
      tester.binding.detachRootComponent();
      final current = _function('_', '''
const r=globalThis.__clientButtonOldReply;
return r.validateCurrentBinding(r);
''').callAsFunction();
      expect(current!.dartify(), false);
    },
  );

  testClient('frozen config mutation revokes even after restoration', (
    tester,
  ) async {
    final config = _config('Card');
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    expect(_exchange(config)['current'], true);
    final width = config['width'];
    config['width'] = 801;
    expect(_exchange(config)['error'], isNotNull);
    config['width'] = width;
    expect(_exchange(config)['error'], isNotNull);
  });

  for (final mutation in ['equal Button', 'duplicate role', 'missing role']) {
    test('original public declaration rejects $mutation before mount', () {
      final config = _config('SizeSpec');
      final source = ClientDocsButtonPaintSource.fromConfig(config)!;
      final scene = _scene('SizeSpec');
      final content = renderWebScene(scene) as div;
      final host = docsSceneHost(scene, content) as div;
      final capture = div(
        [host],
        attributes: {
          'data-parity-key': config['key']! as String,
          'data-parity-client-key': config['key']! as String,
        },
      );
      source.recordDocumentationBuild(
        scene: scene,
        content: content,
        host: host,
        capture: capture,
      );
      final frame = content.children.first as div;
      final row = frame.children.first as figure;
      final original = row.children.first;
      switch (mutation) {
        case 'equal Button':
          row.children[0] = (original as coui.Button).copyWith();
        case 'duplicate role':
          (frame.children[1] as figure).children[0] = original;
        case 'missing role':
          frame.children.removeLast();
      }
      expect(() => source.recordBuild(host, capture), throwsStateError);
      source.dispose();
    });
  }

  test('second normal factory record permanently retires lifecycle', () {
    final config = _config('Card');
    final source = ClientDocsButtonPaintSource.fromConfig(config)!;
    final scene = _scene('Card');
    // Exactly one normal factory operation, before mounting. This is only a
    // lifecycle-negative control; the positives above use runtimeCaptureApp.
    final content = renderWebScene(scene);
    final host = docsSceneHost(scene, content) as div;
    final capture = div(
      [host],
      attributes: {
        'data-parity-key': config['key']! as String,
        'data-parity-client-key': config['key']! as String,
      },
    );
    source.recordDocumentationBuild(
      scene: scene,
      content: content,
      host: host,
      capture: capture,
    );
    expect(
      () => source.recordDocumentationBuild(
        scene: scene,
        content: content,
        host: host,
        capture: capture,
      ),
      throwsStateError,
    );
    expect(() => source.recordBuild(host, capture), throwsStateError);
    source.dispose();
  });
}

const _flags = [
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
];
