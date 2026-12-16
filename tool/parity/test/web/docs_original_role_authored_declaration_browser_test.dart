@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:jaspr/dom.dart' show div;
import 'package:jaspr_content/jaspr_content.dart' as markdown;
import 'package:jaspr_test/client_test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_authored_button_declaration.dart' as expected;
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_live_source_run.dart';
import '../../src/source/docs_original_button_role.dart';
import '../../src/source/docs_original_button_role_registry.dart';
import '../../src/web/client_box_source_protocol.dart';
import '../../src/web/client_docs_button_paint_source.dart';
import '../../src/web/docs_authored_button_declaration.dart' as actual;
import '../../src/web/docs_original_button_role_live_read.dart';
import '../../src/web/docs_original_variant_row_factory.dart';
import '../../src/web/runtime_capture_entry.dart'
    show runtimeCaptureOriginalRoleRootApp;

@JS('Function')
external JSFunction _function(String parameter, String body);

// Synthetic provenance exercises the actual normal factory and held source.
// These data reads are not an external-parent authored-case qualification.
const _markdown = '''
<SizeSpec component="button" label="버튼" />

<Cards columns="3">
<Card component="button" props="shape=rectangle" label="저장하기" title="rectangle">

기본 모양입니다. 라벨이 있는 모든 버튼에 씁니다.

</Card>
</Cards>

<VariantRow name="primary" component="button" props="variant=primary" label="저장하기">

화면에서 가장 중요한 행동 하나에 씁니다. 저장, 제출, 다음 단계처럼 흐름을 앞으로 보내는 행동입니다.

</VariantRow>

<VariantRow name="destructive" component="button" props="variant=destructive;leading=trash-2" label="삭제">

삭제처럼 되돌리기 어려운 행동에 씁니다. 라벨에 결과를 분명히 적어 주세요.

</VariantRow>
''';

const _sourcePath = 'docs_core/content/components/button.md';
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

Map<String, Object?> _config(
  String tag, {
  String name = 'primary',
  bool origin = true,
}) {
  final scene = visibleDocsScenes(_markdown, sourcePath: _sourcePath)
      .singleWhere(
        (scene) =>
            scene.tag == tag &&
            (tag != 'VariantRow' || scene.attributes['name'] == name),
      );
  final key = 'button-${scene.reference}-light-defaultStyle';
  final entry = MatrixEntry.fromJson({
    'component': 'button',
    'variant': scene.reference,
    'theme': 'light',
    'surfaceStyle': 'defaultStyle',
    'tier': 't2',
    'probes': [
      rootProbeSpec(
        key: key,
        flutterClassName: 'local-origin-browser-fixture',
        boxObservationSource: switch (tag) {
          'SizeSpec' => BoxObservationSourceSpec.docsSizePreview,
          'VariantRow' => BoxObservationSourceSpec.docsStage,
          _ => BoxObservationSourceSpec.wholeDocCard,
        },
      ).toJson(),
    ],
  });
  final request = DocsSurfaceCaptureRequest(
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
  final config = <String, Object?>{
    'key': key,
    'component': 'button',
    'variant': scene.reference,
    'width': 800,
    'scene': scene.toJson(),
    'currentClientBoxSource': clientDocsButtonPaintSourceDescriptor(
      entry,
      originalVariantRowRoles: tag == 'VariantRow',
    ),
    'originalButtonRoleCase': DocsOriginalButtonRoleCase(
      originalRequest: request,
      scene: scene,
    ).toJson(),
    if (origin) 'originalButtonRoleSourceOrigin': true,
  };
  if (tag == 'VariantRow') {
    expect(scene.reference, kOriginalButtonVariantRowReferences[name]);
    final parsed = parseOriginalDocsScenePage(
      _markdown,
      sourcePath: _sourcePath,
    );
    final node = parsed.nodes.whereType<markdown.ElementNode>().singleWhere(
      (node) => node.tag == 'VariantRow' && node.attributes['name'] == name,
    );
    config['normalOriginalVariantRowInput'] = {
      'origin': scene.origins.single,
      'node': originalVariantRowNodeJson(node),
    };
  }
  return config;
}

Future<void> _ready() async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (DateTime.now().isBefore(deadline)) {
    final ready = _function('_', '''
const captures=[...document.querySelectorAll('[data-parity-client-key]')];
if(captures.length!==1)return false;
const capture=captures[0],marker=capture.getAttribute('data-parity-client-button-ready');
if(marker==='failed')throw Error('Normal Button client initialization failed');
return marker===capture.getAttribute('data-parity-key');
''').callAsFunction();
    if (ready.dartify() == true) {
      await Future<void>.delayed(Duration.zero);
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 16));
  }
  fail('Original Button runtime did not become ready');
}

final class _RootFixture {
  _RootFixture(String tag, {String name = 'primary'}) {
    config = _config(tag, name: name, origin: false);
    roleCase = DocsOriginalButtonRoleCase.fromJson(
      config['originalButtonRoleCase'],
    );
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    bindings = registry.bindingsForCase(roleCase);
    endpoints = [
      for (final binding in bindings)
        WebDocsOriginalButtonRoleLiveRead(binding),
    ];
    final channels = [for (final _ in endpoints) Object()];
    controller = DocsLiveSourceRunController(
      registry: registry,
      runId: 'authored-constructor-browser-control',
      registrations: [
        for (final (index, endpoint) in endpoints.indexed)
          DocsLiveSourceEndpointRegistration(
            endpoint: endpoint,
            ownedChannel: channels[index],
          ),
      ],
    );
    for (final (index, endpoint) in endpoints.indexed) {
      endpoint.attachEnrollment(
        controller.enrollmentFor(
          endpoint: endpoint,
          ownedChannel: channels[index],
        ),
      );
    }
    producer = ClientDocsButtonPaintSource.forRoot(
      config: config,
      roleCase: roleCase,
      endpoints: endpoints,
    );
  }

  late final Map<String, Object?> config;
  late final DocsOriginalButtonRoleCase roleCase;
  late final List<DocsOriginalButtonRoleDeclaration> bindings;
  late final List<WebDocsOriginalButtonRoleLiveRead> endpoints;
  late final DocsLiveSourceRunController controller;
  late final ClientDocsButtonPaintSource producer;
}

void main() {
  for (final (tag, name) in [
    ('SizeSpec', 'primary'),
    ('Card', 'primary'),
    ('VariantRow', 'primary'),
    ('VariantRow', 'destructive'),
  ]) {
    testClient('actual $tag/$name facts use completed normal role owners', (
      tester,
    ) async {
      final fixture = _RootFixture(tag, name: name);
      addTearDown(fixture.controller.close);
      tester.pumpComponent(
        runtimeCaptureOriginalRoleRootApp(
          fixture.config,
          fixture.producer,
        ),
      );
      await _ready();
      await fixture.producer.readRootRoleGroup();
      expect(fixture.bindings, hasLength(tag == 'SizeSpec' ? 6 : 1));
      for (final (index, binding) in fixture.bindings.indexed) {
        final endpoint = fixture.endpoints[index];
        final read = endpoint.resolveRead(binding);
        final readIdentity = read.readIdentity;
        final literal = endpoint.retainedSourceLiteral;
        final facts = fixture.producer.readRootRoleAuthoredButtonDeclaration(
          binding,
        );
        expect(
          facts,
          expected.docsAuthoredButtonDeclaration(
            binding.recipe.selection,
          ),
        );
        expect(_flags.any(facts.containsKey), false);
        expect(
          facts['leadingIconId'],
          name == 'destructive' ? 'lucide:trash-2' : null,
        );
        facts['variant'] = 'caller mutation';
        (facts['childDeclaredInputs']! as Map)['maxLines'] = 99;
        expect(
          fixture.producer.readRootRoleAuthoredButtonDeclaration(binding),
          expected.docsAuthoredButtonDeclaration(binding.recipe.selection),
        );
        expect(endpoint.resolveRead(binding), same(read));
        expect(read.readIdentity, same(readIdentity));
        expect(endpoint.retainedSourceLiteral, literal);
        expect(endpoint.proposalPrepared, false);
      }
      expect(fixture.producer.normalFactoryCalls, 1);
    });
  }

  testClient('equal foreign registry binding is rejected terminally', (
    tester,
  ) async {
    final fixture = _RootFixture('Card');
    addTearDown(fixture.controller.close);
    tester.pumpComponent(
      runtimeCaptureOriginalRoleRootApp(
        fixture.config,
        fixture.producer,
      ),
    );
    await _ready();
    await fixture.producer.readRootRoleGroup();
    final foreign = DocsOriginalButtonRoleRegistry(
      cases: [fixture.roleCase],
    ).bindingForCase(fixture.roleCase);
    expect(foreign.recipe, same(fixture.bindings.single.recipe));
    expect(
      () => fixture.producer.readRootRoleAuthoredButtonDeclaration(foreign),
      throwsStateError,
    );
    expect(
      () => fixture.producer.readRootRoleAuthoredButtonDeclaration(
        fixture.bindings.single,
      ),
      throwsStateError,
    );
    expect(fixture.producer.normalFactoryCalls, 1);
  });

  testClient('cloned normal owner cannot supply authored constructor facts', (
    tester,
  ) async {
    final fixture = _RootFixture('SizeSpec');
    addTearDown(fixture.controller.close);
    tester.pumpComponent(
      runtimeCaptureOriginalRoleRootApp(
        fixture.config,
        fixture.producer,
      ),
    );
    await _ready();
    await fixture.producer.readRootRoleGroup();
    _function(
      '_',
      "const b=document.querySelector('[data-parity-client-key] button'); "
          'b.parentNode.replaceChild(b.cloneNode(true),b);',
    ).callAsFunction();
    expect(
      () => fixture.producer.readRootRoleAuthoredButtonDeclaration(
        fixture.bindings.last,
      ),
      throwsStateError,
    );
    expect(fixture.producer.normalFactoryCalls, 1);
  });

  testClient('normal unmount revokes facts while preserving source bytes', (
    tester,
  ) async {
    final fixture = _RootFixture('Card');
    addTearDown(fixture.controller.close);
    tester.pumpComponent(
      runtimeCaptureOriginalRoleRootApp(
        fixture.config,
        fixture.producer,
      ),
    );
    await _ready();
    await fixture.producer.readRootRoleGroup();
    final literal = fixture.endpoints.single.retainedSourceLiteral;
    tester.binding.detachRootComponent();
    expect(
      () => fixture.producer.readRootRoleAuthoredButtonDeclaration(
        fixture.bindings.single,
      ),
      throwsStateError,
    );
    expect(fixture.endpoints.single.retainedSourceLiteral, literal);
    expect(fixture.producer.normalFactoryCalls, 1);
  });

  testClient('caught source-guard reentry retires the declaration operation', (
    tester,
  ) async {
    final fixture = _RootFixture('Card');
    addTearDown(fixture.controller.close);
    tester.pumpComponent(
      runtimeCaptureOriginalRoleRootApp(
        fixture.config,
        fixture.producer,
      ),
    );
    await _ready();
    await fixture.producer.readRootRoleGroup();
    final binding = fixture.bindings.single;
    final callback = (() {
      fixture.producer.readRootRoleAuthoredButtonDeclaration(binding);
    }).toJS;
    final restore =
        _function('reenter', '''
const original=window.getComputedStyle;let entered=false;
window.getComputedStyle=function(...args){
  if(!entered){entered=true;try{reenter();}catch(_){}}
  return original.apply(this,args);
};
return ()=>{window.getComputedStyle=original;};
''').callAsFunction(null, callback)!
            as JSFunction;
    try {
      expect(
        () => fixture.producer.readRootRoleAuthoredButtonDeclaration(binding),
        throwsStateError,
      );
    } finally {
      restore.callAsFunction();
    }
    expect(
      () => fixture.producer.readRootRoleAuthoredButtonDeclaration(binding),
      throwsStateError,
    );
  });

  test('non-Text child preserves the existing authored declaration error', () {
    final button = coui.Button(child: const div([]));
    expect(
      () => actual.webAuthoredButtonConstructorFacts(button),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'DOCS_AUTHORED_CASE_ORIGINAL_TEXT_REQUIRED',
        ),
      ),
    );
  });

  test(
    'actual Text overrides and supplied icon interiors stay unsupported',
    () {
      expect(
        () => actual.webAuthoredButtonConstructorFacts(
          coui.Button(
            child: const coui.Text('label', maxLines: 1),
          ),
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'DOCS_AUTHORED_CASE_TEXT_OVERRIDE_UNSUPPORTED',
          ),
        ),
      );
      expect(
        () => actual.webAuthoredButtonConstructorFacts(
          coui.Button(
            child: const coui.Text('label'),
            leading: const div([]),
          ),
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'DOCS_AUTHORED_CASE_ORIGINAL_ICON_REQUIRED',
          ),
        ),
      );
    },
  );
}
