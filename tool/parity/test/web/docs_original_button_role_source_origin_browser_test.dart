@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:jaspr_content/jaspr_content.dart' as markdown;
import 'package:jaspr_test/client_test.dart';

import '../../src/model/box_observation_source_spec.dart';
import '../../src/model/docs_original_button_role_capture.dart';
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
import '../../src/web/docs_original_button_role_live_read.dart';
import '../../src/web/docs_original_variant_row_factory.dart';
import '../../src/web/runtime_capture_entry.dart'
    show runtimeCaptureApp, runtimeCaptureOriginalRoleRootApp;

@JS('Function')
external JSFunction _function(String parameter, String body);

// Original declarations and paragraph bodies use the normal Markdown parser
// and runtime factory. Synthetic provenance tests local Root acceptance only.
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

Map<String, Object?> _javascript(String script) {
  final value = _function('_', script).callAsFunction();
  return (jsonDecode(value!.dartify()! as String) as Map).cast();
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

Map<String, Object?> _exchange(
  Map<String, Object?> config, {
  String beforeRoles = '',
  String afterRoles = '',
  String beforeOrigin = '',
  String after = '',
}) => _javascript('''
const capture=[...document.querySelectorAll('[data-parity-client-key]')]
  .find(node=>node.getAttribute('data-parity-key')===${jsonEncode(config['key'])});
const roots={request:${jsonEncode(config['currentClientBoxSource'])}};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonPaintSourceEvent',
  {detail:roots,bubbles:false}));
if(roots.error)return JSON.stringify({error:roots.error});
const rootReply=roots.response;
const historyExchange={request:{schemaVersion:1,
  kind:'original-Button-role-source-origin-history-query',
  originalKey:${jsonEncode(config['key'])}}};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonRoleSourceOriginHistoryEvent',
  {detail:historyExchange,bubbles:false}));
const historyReader=historyExchange.response;
const initialHistory=historyReader?.readHistory();
const roles={request:${jsonEncode(config['originalButtonRoleCase'])}};
$beforeRoles
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonConsumedRolesEvent',
  {detail:roles,bubbles:false}));
$afterRoles
if(roles.error)return JSON.stringify({error:roles.error,capture:roles.response?.capture,
  initialHistory,history:historyReader?JSON.parse(historyReader.readHistory()):null});
const roleReply=roles.response,roleLiteral=JSON.stringify(roleReply.capture);
const request={schemaVersion:1,kind:'original-Button-role-source-origin-query',
  originalKey:${jsonEncode(config['key'])}};
$beforeOrigin
const origin={request};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonRoleSourceOriginEvent',
  {detail:origin,bubbles:false}));
const legacy={rootKeys:Object.keys(rootReply),roleKeys:Object.keys(roleReply),
  factoryCalls:rootReply.receipt.normalFactoryCalls,capture:roleReply.capture};
if(origin.error)return JSON.stringify({...legacy,error:origin.error});
if(!origin.response)return JSON.stringify({...legacy,absent:true,
  historyAbsent:!historyReader});
const reply=origin.response,validate=reply.validateCurrentBinding;
const initial=validate(reply),history=JSON.stringify(reply.diagnostics);
let observed=null,sameReply=null;
$after
return JSON.stringify({...legacy,initial,observed,sameReply,current:validate(reply),
  sameHistory:JSON.stringify(reply.diagnostics)===history,
  sameCapture:JSON.stringify(roleReply.capture)===roleLiteral,
  roleCurrent:roleReply.validateCurrentBinding(roleReply),
  initialHistory,history:historyReader?JSON.parse(historyReader.readHistory()):null,
  replyKeys:Object.keys(reply),diagnostics:reply.diagnostics});
''');

void _legacy(Map<String, Object?> result, Map<String, Object?> config) {
  expect(result['error'], isNull);
  expect((result['rootKeys']! as List).toSet(), {
    'receipt',
    'capture',
    'layoutRoot',
    'roots',
    'validateCurrentBinding',
  });
  expect(result['roleKeys'], ['capture', 'validateCurrentBinding']);
  expect(result['factoryCalls'], 1);
  final captured = DocsOriginalButtonRoleCapture.fromJson(
    result['capture'],
    roleCase: DocsOriginalButtonRoleCase.fromJson(
      config['originalButtonRoleCase'],
    ),
    platform: 'web',
  );
  for (final record in captured.records.values) {
    expect(
      record.observation.fields.map((field) => field.field),
      PropertyField.values,
    );
    expect(record.observation.localEvidence.frameId, isNull);
    expect(record.observation.localEvidence.sourceProofId, isNull);
  }
}

void main() {
  testClient('late Root registration retains failure without owner history', (
    tester,
  ) async {
    final config = _config('SizeSpec', origin: false);
    final roleCase = DocsOriginalButtonRoleCase.fromJson(
      config['originalButtonRoleCase'],
    );
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final endpoints = [
      for (final binding in registry.bindingsForCase(roleCase))
        WebDocsOriginalButtonRoleLiveRead(binding),
    ];
    final channels = [for (final _ in endpoints) Object()];
    final controller = DocsLiveSourceRunController(
      registry: registry,
      runId: 'late-registration-browser-control',
      registrations: [
        for (final (index, endpoint) in endpoints.indexed)
          DocsLiveSourceEndpointRegistration(
            endpoint: endpoint,
            ownedChannel: channels[index],
          ),
      ],
    );
    final enrollments = [
      for (final (index, endpoint) in endpoints.indexed)
        controller.enrollmentFor(
          endpoint: endpoint,
          ownedChannel: channels[index],
        ),
    ];
    for (final (index, endpoint) in endpoints.indexed) {
      endpoint.attachEnrollment(enrollments[index]);
    }
    final producer = ClientDocsButtonPaintSource.forRoot(
      config: config,
      roleCase: roleCase,
      endpoints: endpoints,
    );
    tester.pumpComponent(runtimeCaptureOriginalRoleRootApp(config, producer));
    await _ready();
    controller.close();
    await expectLater(
      producer.readRootRoleGroup(),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'DOCS_LIVE_SOURCE_RUN_CLOSED',
        ),
      ),
    );
    expect(producer.normalFactoryCalls, 1);
    expect(
      producer.retainedRootRoleFailure(roleCase.roles.first),
      contains('DOCS_LIVE_SOURCE_RUN_CLOSED'),
    );
    for (final (index, endpoint) in endpoints.indexed) {
      expect(endpoint.ownerRegistered, false);
      expect(endpoint.proposalPrepared, false);
      expect(endpoint.retainedSourceLiteral, isNull);
      expect(
        () => enrollments[index].historyFor(endpoint.binding),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'DOCS_LIVE_SOURCE_OWNER_NOT_REGISTERED',
          ),
        ),
      );
    }
    await expectLater(producer.readRootRoleGroup(), throwsStateError);
    expect(endpoints.first.ownerRegistered, false);
  });

  for (final name in ['primary', 'destructive']) {
    testClient('actual $name VariantRow accepts local Root origin only', (
      tester,
    ) async {
      final config = _config('VariantRow', name: name);
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(
        config,
        after:
            '''
const again={request};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonRoleSourceOriginEvent',
  {detail:again,bubbles:false}));
sameReply=again.response===reply && !again.error;
''',
      );
      _legacy(result, config);
      expect(result['initial'], true);
      expect(result['current'], true);
      expect(result['roleCurrent'], true);
      expect(result['sameReply'], true);
      expect(result['sameCapture'], true);
      expect(result['sameHistory'], true);
      expect(result['replyKeys'], ['diagnostics', 'validateCurrentBinding']);
      final diagnostics = result['diagnostics']! as Map;
      expect(diagnostics['schemaVersion'], 2);
      expect(diagnostics['groupComplete'], true);
      final origin = (diagnostics['roles']! as List).single as Map;
      expect(origin['status'], 'accepted');
      expect(origin['sourceRole'], 'variant-$name.preview');
      expect(diagnostics['scope'], 'compiled-producer-Root-controller-only');
      expect(diagnostics['externalParentAuthorityProved'], false);
      expect(origin['samePrefactoryRequestAndProtectedRead'], true);
      for (final flag in _flags) {
        expect(diagnostics[flag], false);
      }
      final capture = result['capture']! as Map;
      final record =
          ((capture['records']! as List).single as Map)['record']! as Map;
      expect(
        docsSurfaceJsonSha256(
          jsonDecode(origin['retainedSourceLiteral']! as String),
        ),
        docsSurfaceJsonSha256(record),
      );
      final fields = (record['observation']! as Map)['fields']! as List;
      final dispositions = origin['fieldOrigins']! as List;
      expect(
        dispositions.map((value) => (value as Map)['field']),
        PropertyField.values.map((field) => field.name),
      );
      const numericFields = {
        'fontWeight',
        'fontSizePx',
        'lineHeightPx',
        'letterSpacingPx',
        'borderWidthPx',
        'outlineWidthPx',
        'outlineOffsetPx',
        'opacity',
        'widthPx',
        'heightPx',
      };
      expect(
        fields.where(
          (value) => numericFields.contains((value as Map)['field']),
        ),
        hasLength(10),
      );
      for (final (index, value) in fields.indexed) {
        final field = value as Map;
        final disposition = dispositions[index] as Map;
        if (numericFields.contains(field['field']) &&
            field['status'] == 'observed') {
          expect(field['value'], isA<num>());
        }
        if (field['status'] == 'unproved') {
          expect(
            disposition['rejectionReason'],
            contains('SOURCE_FIELD_UNPROVED'),
          );
        } else if (field['status'] == 'verifiedAbsent') {
          expect(
            disposition['rejectionReason'],
            contains('SOURCE_ABSENCE_CHANNEL_UNPROVED'),
          );
        } else {
          expect(disposition['rejectionReason'], isNull);
        }
      }
    });
  }

  testClient('default consumed-role runtime has no origin listener', (
    tester,
  ) async {
    final config = _config('VariantRow', origin: false);
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final result = _exchange(config);
    _legacy(result, config);
    expect(result['absent'], true);
    expect(result['historyAbsent'], true);
  });

  testClient(
    'history exchange is closed and reads cached data without source guards',
    (tester) async {
      final config = _config('Card');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _javascript('''
const capture=document.querySelector('[data-parity-client-key]');
const request={schemaVersion:1,kind:'original-Button-role-source-origin-history-query',
  originalKey:${jsonEncode(config['key'])}};
const bad={request:{...request,extra:true}};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonRoleSourceOriginHistoryEvent',
  {detail:bad,bubbles:false}));
const good={request};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonRoleSourceOriginHistoryEvent',
  {detail:good,bubbles:false}));
const originalStyle=window.getComputedStyle;window.getComputedStyle=()=>{throw Error('HISTORY_READ_SOURCE');};
let history;try{history=JSON.parse(good.response.readHistory());}
finally{window.getComputedStyle=originalStyle;}
return JSON.stringify({badError:typeof bad.error==='string',badAbsent:!bad.response,
  replyKeys:Object.keys(good.response),history});
''');
      expect(result['badError'], true);
      expect(result['badAbsent'], true);
      expect(result['replyKeys'], ['readHistory']);
      final history = result['history']! as Map;
      expect(history['historicalOnly'], true);
      expect(history['groupComplete'], false);
      expect(((history['roles']! as List).single as Map)['status'], 'pending');
      _legacy(_exchange(config), config);
    },
  );

  for (final tag in ['SizeSpec', 'Card']) {
    testClient('actual $tag accepts every exact prefactory original role', (
      tester,
    ) async {
      final config = _config(tag);
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(config);
      _legacy(result, config);
      expect(result['initial'], true);
      expect(result['current'], true);
      final diagnostics = result['diagnostics']! as Map;
      expect(diagnostics['schemaVersion'], 2);
      expect(diagnostics['groupComplete'], true);
      final origins = diagnostics['roles']! as List;
      final records = (result['capture']! as Map)['records']! as List;
      expect(origins, hasLength(tag == 'SizeSpec' ? 6 : 1));
      expect(
        origins.map((row) => (row as Map)['sourceRole']),
        records.map((row) => (row as Map)['sourceRole']),
      );
      for (final (index, value) in origins.indexed) {
        final origin = value as Map;
        expect(origin['status'], 'accepted');
        expect(origin['samePrefactoryRequestAndProtectedRead'], true);
        expect(
          docsSurfaceJsonSha256(
            jsonDecode(origin['retainedSourceLiteral']! as String),
          ),
          docsSurfaceJsonSha256((records[index] as Map)['record']),
        );
        expect(
          (origin['fieldOrigins']! as List).map((row) => (row as Map)['field']),
          PropertyField.values.map((field) => field.name),
        );
        final record = (records[index] as Map)['record']! as Map;
        final fields = (record['observation']! as Map)['fields']! as List;
        final dispositions = origin['fieldOrigins']! as List;
        for (final (fieldIndex, value) in fields.indexed) {
          final field = value as Map;
          final disposition = dispositions[fieldIndex] as Map;
          if (field['status'] == 'unproved') {
            expect(
              disposition['rejectionReason'],
              contains('SOURCE_FIELD_UNPROVED'),
            );
          } else if (field['status'] == 'observed') {
            expect(disposition['rejectionReason'], isNull);
          }
        }
        for (final flag in _flags) {
          expect(origin[flag], false);
        }
      }
      final history = result['history']! as Map;
      expect(history['historicalOnly'], true);
      expect(history['groupComplete'], false);
      expect(
        (history['roles']! as List).map((row) => (row as Map)['status']),
        everyElement('accepted'),
      );
      for (final flag in _flags) {
        expect(diagnostics[flag], false);
      }
      expect(
        (result['capture']! as Map)['records'],
        hasLength(tag == 'SizeSpec' ? 6 : 1),
      );
    });
  }

  for (final control in <String, String>{
    'equal request replacement':
        '''
const repeated={request:{...request}};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonRoleSourceOriginEvent',
  {detail:repeated,bubbles:false}));observed=typeof repeated.error==='string';
''',
    'equal reply replacement': 'observed=validate({...reply});',
    'equal diagnostics replacement': '''
const held=reply.diagnostics;reply.diagnostics=JSON.parse(JSON.stringify(held));
observed=validate(reply);reply.diagnostics=held;
''',
    'diagnostic data mutation': '''
const held=reply.diagnostics.groupComplete;reply.diagnostics.groupComplete=false;
observed=validate(reply);reply.diagnostics.groupComplete=held;
''',
    'validator replacement': '''
const held=reply.validateCurrentBinding;reply.validateCurrentBinding=()=>true;
observed=validate(reply);reply.validateCurrentBinding=held;
''',
    'extra reply key':
        'reply.extra=true;observed=validate(reply);delete reply.extra;',
    'CSS sample drift': '''
const style=document.createElement('style');
style.textContent='[data-parity-client-key] button { opacity:0.375!important; }';
document.head.appendChild(style);
try{observed=validate(reply);}finally{style.remove();}
''',
    'equal owned root clone': '''
const owner=rootReply.roots[0].node,parent=owner.parentNode,clone=owner.cloneNode(true);
parent.replaceChild(clone,owner);
try{observed=validate(reply);}finally{parent.replaceChild(owner,clone);}
''',
    'validator reentry': '''
const held=reply.diagnostics;
Object.defineProperty(reply,'diagnostics',{configurable:true,get(){validate(reply);return held;}});
observed=validate(reply);
Object.defineProperty(reply,'diagnostics',{configurable:true,writable:true,value:held});
''',
  }.entries) {
    testClient('origin ${control.key} permanently retires retained data', (
      tester,
    ) async {
      final config = _config('VariantRow');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(config, after: control.value);
      _legacy(result, config);
      expect(result['initial'], true);
      expect(result['observed'], control.key == 'equal request replacement');
      expect(result['current'], false);
      expect(result['roleCurrent'], false);
      expect(result['sameHistory'], true);
      expect(result['sameCapture'], true);
    });
  }

  for (final mutation in [
    'request.extra=true;',
    "request.kind='foreign';",
    "request.originalKey='foreign';",
  ]) {
    testClient('origin refuses a changed closed query $mutation', (
      tester,
    ) async {
      final config = _config('VariantRow');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(config, beforeOrigin: mutation);
      expect(result['error'], isNotNull);
      expect(result['capture'], isNotNull);
    });
  }

  testClient(
    'SizeSpec sibling owners cannot replace accepted role identities',
    (tester) async {
      final config = _config('SizeSpec');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(
        config,
        after: '''
const first=rootReply.roots[0].node,second=rootReply.roots[1].node;
const firstParent=first.parentNode,secondParent=second.parentNode;
const marker=document.createComment('held-size-role');
firstParent.replaceChild(marker,first);secondParent.replaceChild(first,second);
firstParent.replaceChild(second,marker);
try{observed=validate(reply);}finally{
  firstParent.replaceChild(marker,second);secondParent.replaceChild(second,first);
  firstParent.replaceChild(first,marker);
}
''',
      );
      _legacy(result, config);
      expect(result['initial'], true);
      expect(result['observed'], false);
      expect(result['current'], false);
      expect(result['sameHistory'], true);
      expect(result['sameCapture'], true);
    },
  );

  for (final late in [false, true]) {
    testClient(
      'SizeSpec ${late ? 'completed-read' : 'early'} failure retains '
      'ordered partial data only',
      (tester) async {
        final config = _config('SizeSpec');
        tester.pumpComponent(runtimeCaptureApp(config));
        await _ready();
        final result = _exchange(
          config,
          beforeRoles:
              '''
const originalStyle=window.getComputedStyle,target=rootReply.roots[2].node;
window.getComputedStyle=function(node,...rest){
  if(node===target && (${!late} ||
      JSON.parse(historyReader.readHistory()).roles[2].status==='completed'))
    throw Error('ACTUAL_SIZE_ROLE_LATE_FAILURE');
  return originalStyle.call(this,node,...rest);
};
''',
          afterRoles: 'window.getComputedStyle=originalStyle;',
        );
        expect(result['error'], contains('ACTUAL_SIZE_ROLE_LATE_FAILURE'));
        final initial = jsonDecode(result['initialHistory']! as String) as Map;
        expect(
          (initial['roles']! as List).map((row) => (row as Map)['status']),
          everyElement('pending'),
        );
        final history = result['history']! as Map;
        expect(history['historicalOnly'], true);
        expect(history['groupComplete'], false);
        final roles = history['roles']! as List;
        expect(roles.map((row) => (row as Map)['sourceRole']), [
          for (var index = 0; index < 6; index++) 'size-row:$index.preview',
        ]);
        expect(
          roles.take(2).map((row) => (row as Map)['status']),
          everyElement('accepted'),
        );
        expect((roles[2] as Map)['status'], 'failed');
        expect(
          (roles[2] as Map)['retainedSourceLiteral'],
          late ? isA<String>() : isNull,
        );
        expect(
          roles.skip(3).map((row) => (row as Map)['status']),
          everyElement('pending'),
        );
        for (final flag in _flags) {
          expect(history[flag], false);
        }
      },
    );
  }

  testClient(
    'copied SizeSpec case retires live group while cached history survives',
    (tester) async {
      final config = _config('SizeSpec');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final result = _exchange(
        config,
        after:
            '''
const copied={request:JSON.parse(JSON.stringify(roles.request))};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonConsumedRolesEvent',
  {detail:copied,bubbles:false}));observed=typeof copied.error==='string';
''',
      );
      _legacy(result, config);
      expect(result['observed'], true);
      expect(result['current'], false);
      expect(result['sameHistory'], true);
      expect(result['sameCapture'], true);
      expect((result['history']! as Map)['groupComplete'], false);
    },
  );

  testClient('dispose revokes origin while both literals remain history', (
    tester,
  ) async {
    final config = _config('VariantRow');
    tester.pumpComponent(runtimeCaptureApp(config));
    await _ready();
    final initial = _exchange(
      config,
      after: '''
globalThis.__originalRoleOriginHeld={reply,validate,roleReply,history,roleLiteral,
  historyReader,cachedHistory:historyReader.readHistory()};
''',
    );
    _legacy(initial, config);
    expect(initial['current'], true);
    tester.binding.detachRootComponent();
    final result = _javascript('''
const held=globalThis.__originalRoleOriginHeld;delete globalThis.__originalRoleOriginHeld;
return JSON.stringify({current:held.validate(held.reply),
  roleCurrent:held.roleReply.validateCurrentBinding(held.roleReply),
  sameHistory:JSON.stringify(held.reply.diagnostics)===held.history,
  sameCapture:JSON.stringify(held.roleReply.capture)===held.roleLiteral,
  sameCachedHistory:held.historyReader.readHistory()===held.cachedHistory});
''');
    expect(result, {
      'current': false,
      'roleCurrent': false,
      'sameHistory': true,
      'sameCapture': true,
      'sameCachedHistory': true,
    });
  });

  testClient(
    'held pending history remains data after disposal '
    'before source acquisition',
    (tester) async {
      final config = _config('SizeSpec');
      tester.pumpComponent(runtimeCaptureApp(config));
      await _ready();
      final initial = _javascript('''
const capture=document.querySelector('[data-parity-client-key]');
const exchange={request:{schemaVersion:1,
  kind:'original-Button-role-source-origin-history-query',
  originalKey:${jsonEncode(config['key'])}}};
capture.dispatchEvent(new CustomEvent('$kClientDocsButtonRoleSourceOriginHistoryEvent',
  {detail:exchange,bubbles:false}));
const read=exchange.response.readHistory,literal=read();
globalThis.__pendingOriginalRoleHistory={read,literal};
return literal;
''');
      tester.binding.detachRootComponent();
      final retained = _javascript('''
const held=globalThis.__pendingOriginalRoleHistory;delete globalThis.__pendingOriginalRoleHistory;
const literal=held.read();return JSON.stringify({same:literal===held.literal,history:JSON.parse(literal)});
''');
      expect(retained['same'], true);
      expect((retained['history']! as Map)['roles'], initial['roles']);
      expect((retained['history']! as Map)['groupComplete'], false);
    },
  );
}
