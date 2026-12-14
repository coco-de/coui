@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:jaspr/jaspr.dart' show Fragment;
import 'package:jaspr_test/client_test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_scene_frame_context.dart';
import '../../src/web/client_box_source_protocol.dart';
import '../../src/web/client_docs_playground_source.dart';
import '../../src/web/runtime_capture_entry.dart' show runtimeCaptureApp;

@JS('Function')
external JSFunction _function(String parameter, String body);

Map<String, Object?> _config({
  bool requested = true,
  String component = 'chat',
}) {
  // Same literal original <Playground component="chat" /> input and normal
  // selection API as scenes.dart. No observer calls a resolver or builder.
  final scene = DocsScene(
    tag: 'Playground',
    attributes: {'component': component},
    selections: [PreviewSelection.playground(component)],
    origins: ['browser-fixture-original-$component'],
  );
  final key = '$component-${scene.reference}-light-defaultStyle';
  return {
    'key': key,
    'component': component,
    'variant': scene.reference,
    'width': 800,
    'scene': scene.toJson(),
    if (requested)
      'currentClientBoxSource': {
        'kind': kClientDocsPlaygroundSourceKind,
        'entryKey': key,
        'source': BoxObservationSourceSpec.docsPlayground.toJson(),
        'renderPhase': kClientBoxSourcePhase,
      },
  };
}

Future<void> _ready() async {
  // Readiness establishes only normal mounting, never source authority.
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (DateTime.now().isBefore(deadline)) {
    final found = _function(
      '_',
      [
        "return document.querySelectorAll('[data-pari",
        "ty-client-key] .docs-playground-stage').leng",
        'th===1;',
      ].join(),
    ).callAsFunction();
    if (found.dartify() == true) {
      await Future<void>.delayed(Duration.zero);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 16));
  }
  fail('Original Playground runtime did not reach its normal stage');
}

Map<String, Object?> _exchange(
  Map<String, Object?> config, {
  String mutation = '',
  String after = '',
}) {
  final result = _function('_', '''
const captures=Array.from(document.querySelectorAll('[data-parity-client-key]'));
const capture=captures.find(n=>n.getAttribute('data-parity-key')===${jsonEncode(config['key'])});
$mutation
const request=${jsonEncode(config['currentClientBoxSource'])};
const exchange={request};
capture.dispatchEvent(new CustomEvent('$kClientDocsPlaygroundSourceEvent',{detail:exchange,bubbles:false}));
if(exchange.error)return JSON.stringify({error:exchange.error});
const reply=exchange.response;
if(!reply)return JSON.stringify({absent:true});
const initial=reply.validateCurrentBinding(reply);
$after
return JSON.stringify({initial,current:reply.validateCurrentBinding(reply),receipt:reply.receipt});
''').callAsFunction();
  return (jsonDecode(result!.dartify()! as String) as Map)
      .cast<String, Object?>();
}

void main() {
  for (final invalidProfile in <Object?>[
    null,
    42,
    'unknown',
    {'profile': DocsSceneFrameContextProfile.name},
  ]) {
    testClient('closed scene profile rejects $invalidProfile', (tester) async {
      expect(
        () => ClientDocsPlaygroundSource.fromConfig({
          ..._config(),
          'sceneFrameContext': invalidProfile,
        }),
        throwsStateError,
      );
    });
  }
  testClient('closed scene profile rejects an additional key', (tester) async {
    expect(
      () => ClientDocsPlaygroundSource.fromConfig({
        ..._config(),
        'sceneFrameContext': DocsSceneFrameContextProfile.name,
        'extra': true,
      }),
      throwsStateError,
    );
  });
  testClient('declared profile retains original config currentness', (
    tester,
  ) async {
    final config = {
      ..._config(),
      'sceneFrameContext': DocsSceneFrameContextProfile.name,
    };
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    expect(_exchange(config)['current'], true);
    config['sceneFrameContext'] = 'unknown';
    expect(_exchange(config)['error'], isNotNull);
  });

  testClient('declared scene locale reaches the mounted public root', (
    tester,
  ) async {
    final config = _config();
    final natural = runtimeCaptureApp(config) as Fragment;
    expect(
      natural.children.whereType<coui.CoUIWeb>().single.locale,
      isNull,
    );
    expect(
      () => runtimeCaptureApp({...config, 'sceneFrameContext': 'unknown'}),
      throwsFormatException,
    );
    final app =
        runtimeCaptureApp({
              ...config,
              'sceneFrameContext': DocsSceneFrameContextProfile.name,
            })
            as Fragment;
    expect(
      app.children.whereType<coui.CoUIWeb>().single.locale,
      const coui.Locale('ko'),
    );
    tester.pumpComponent(app);
    await _ready();
    expect(
      _function(
        '_',
        'return document.documentElement.lang;',
      ).callAsFunction()!.dartify(),
      'ko',
    );
    expect(
      _function(
        '_',
        'return document.documentElement.dir;',
      ).callAsFunction()!.dartify(),
      'ltr',
    );
  });

  testClient('actual public normal route retains complete source prefix', (
    tester,
  ) async {
    final config = _config();
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final before = _function(
      '_',
      "return document.querySelector('[data-parity-client-key]').outerHTML;",
    ).callAsFunction()!.dartify();
    final result = _exchange(config);
    final after = _function(
      '_',
      "return document.querySelector('[data-parity-client-key]').outerHTML;",
    ).callAsFunction()!.dartify();
    expect(
      after,
      before,
      reason: 'same response remains byte-exact; no observer serialization',
    );
    expect(result['initial'], true);
    expect(result['current'], true);
    final receipt = result['receipt']! as Map;
    final raw = receipt['currentRaw']! as Map;
    expect(receipt['completeRawSlotCount'], 13);
    expect(raw['factoryOrCallbackReplayed'], false);
    expect(raw['opaqueInteriorsRead'], false);
    expect(raw['sceneReference'], config['variant']);
  });
  for (final (name, mutation) in <(String, String)>[
    (
      'opaque product interior',
      [
        "const pane=capture.querySelector('.docs-play",
        "ground-pane');pane.firstChild.appendChild(do",
        "cument.createTextNode('opaque-interior-posit",
        "ive'));",
      ].join(),
    ),
    (
      'opaque controls interior',
      [
        "capture.querySelector('.docs-playground-cont",
        "rols')?.appendChild(document.createTextNode(",
        "'opaque-control-positive'));",
      ].join(),
    ),
  ]) {
    testClient('actual route permits $name', (tester) async {
      final config = _config();
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      expect(_exchange(config, mutation: mutation)['current'], true);
    });
  }
  for (final (name, mutation) in <(String, String)>[
    (
      'owned stage padding',
      [
        "capture.querySelector('.docs-playground-stag",
        "e').setAttribute('style','padding: 91px');",
      ].join(),
    ),
    (
      'outer preview replacement',
      [
        "const pane=capture.querySelector('.docs-play",
        "ground-pane');pane.replaceChild(pane.firstCh",
        'ild.cloneNode(true),pane.firstChild);',
      ].join(),
    ),
    (
      'owned roster extra',
      [
        "capture.querySelector('.docs-playground-stag",
        "e').appendChild(document.createElement('div'",
        '));',
      ].join(),
    ),
    (
      'slot reorder',
      [
        "const s=capture.querySelector('.docs-playgro",
        "und-stage');s.appendChild(s.firstChild);",
      ].join(),
    ),
  ]) {
    testClient('actual current source rejects $name after arm', (tester) async {
      final config = _config();
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      expect(_exchange(config, mutation: mutation)['error'], isNotNull);
    });
  }
  testClient('held typed route rejects body replacement after exchange', (
    tester,
  ) async {
    final config = _config();
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final result = _exchange(
      config,
      after: [
        "const pane=capture.querySelector('.docs-play",
        "ground-pane');pane.replaceChild(pane.firstCh",
        'ild.cloneNode(true),pane.firstChild);',
      ].join(),
    );
    expect(result['initial'], true);
    expect(result['current'], false);
  });
  testClient('held typed route rejects nested receipt replacement', (
    tester,
  ) async {
    final config = _config();
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final result = _exchange(
      config,
      after: 'reply.ownedNodes=[...reply.ownedNodes];',
    );
    expect(result['initial'], true);
    expect(result['current'], false);
  });
  testClient(
    'omitted request mounts unchanged route without observer exchange',
    (tester) async {
      final config = _config(requested: false);
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      expect(
        _exchange({
          ...config,
          'currentClientBoxSource': _config()['currentClientBoxSource'],
        }),
        {'absent': true},
      );
    },
  );
  testClient('normal parent rebuild discards stale mounted reply', (
    tester,
  ) async {
    final generation = coui.ValueNotifier<int>(0);
    addTearDown(generation.dispose);
    final config = _config();
    tester.pumpComponent(
      coui.ListenableBuilder(
        listenable: generation,
        builder: (_) =>
            runtimeCaptureApp({...config, 'width': 800 + generation.value}),
      ),
    );
    await _ready();
    _function('_', '''
const capture=document.querySelector('[data-parity-client-key]');const exchange={request:${jsonEncode(config['currentClientBoxSource'])}};
capture.dispatchEvent(new CustomEvent('$kClientDocsPlaygroundSourceEvent',{detail:exchange,bubbles:false}));
globalThis.__playgroundOldReply=exchange.response;
''').callAsFunction();
    generation.value++;
    await _ready();
    final old = _function(
      '_',
      [
        'return globalThis.__playgroundOldReply.valid',
        'ateCurrentBinding(globalThis.__playgroundOld',
        'Reply);',
      ].join(),
    ).callAsFunction();
    expect(old!.dartify(), false);
    expect(_exchange(config)['current'], true);
  });
}
