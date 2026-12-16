import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:test/test.dart';

import '../../src/model/docs_scene_body_contract.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/docs_surface_pair.dart';
import '../../src/model/docs_variant_row_body.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_live_source_run.dart';
import '../../src/source/docs_original_button_role_registry.dart';
import '../../src/source/docs_shared_variant_row_case.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

// These port doubles test shared state/identity only, never framework origin.
// Supplied values are synthetic. Native/Web controls must exercise real reads.
DocsSharedVariantRowCaseRegistry _registry() {
  final root = findRepoRoot();
  final scenes = readDocsScenes('button');
  final entries = <MatrixEntry>[];
  final requests = <DocsSurfaceCaptureRequest>[];
  for (final scene in scenes) {
    for (final theme in ParityTheme.values) {
      for (final style in CoreSurfaceStyleId.values) {
        final key = 'button-${scene.reference}-${theme.name}-${style.name}';
        final entry = MatrixEntry(
          component: 'button',
          variant: scene.reference,
          theme: theme,
          surfaceStyle: style,
          tier: ParityTier.t1,
          probes: [
            rootProbeSpec(key: key, flutterClassName: scene.flutterOwnerType),
          ],
        );
        entries.add(entry);
        requests.add(
          DocsSurfaceCaptureRequest(
            captureId: 'unit-state-contract-not-runtime',
            descriptor: entry.toJson(),
            identity: DocsSurfaceIdentity(
              quantityId: DocsCaptureSurface.quantity,
              recipeVersion: 1,
              sceneValueSha256: docsSurfaceBytesSha256(
                utf8.encode(scene.identity),
              ),
              descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
              sourceHead: 'a' * 40,
              sourceTree: 'b' * 40,
              sharedCaseId: null,
              sharedCaseSha256: null,
            ),
            context: DocsSurfaceContext(
              themeMode: theme.name,
              style: style.name,
              interactionCase: 'original-initial-props',
              semanticCheckpoint: 'unit-state-contract-not-mounted',
              settlingPolicy: 'platform-original-unpaired',
              constraintPolicyId: 'original-normal-body',
              constraintParameters: <String, Object?>{},
            ),
            dependencies: {
              for (final field in PropertyField.values)
                field: switch (field) {
                  PropertyField.borderColor => {PropertyField.borderWidthPx},
                  PropertyField.outlineOffsetPx => {
                    PropertyField.outlineWidthPx,
                  },
                  _ => <PropertyField>{},
                },
            },
          ),
        );
      }
    }
  }
  final sources = <String, DocsSceneBodySource>{};
  for (final entry in kDocsVariantRowBodySourcePaths.entries) {
    final bytes = File('${root.path}/${entry.value}').readAsBytesSync();
    sources[entry.key] = DocsSceneBodySource(
      repoPath: entry.value,
      sha256: docsSurfaceBytesSha256(bytes),
      bytes: bytes.length,
    );
  }
  final byVariant = {for (final scene in scenes) scene.reference: scene};
  final book = DocsVariantRowBodyBook(
    originalBook: DocsSurfaceCaptureBook(
      manifestSha256: 'c' * 64,
      captureId: 'unit-state-contract-not-runtime',
      requests: requests,
    ),
    originalEntries: entries,
    actualManifestSha256: 'c' * 64,
    scenesByVariant: byVariant,
    sources: sources,
  );
  return DocsSharedVariantRowCaseRegistry(
    book: book,
    scenesByVariant: byVariant,
  );
}

final class _Endpoint implements DocsLiveSourceEndpoint {
  _Endpoint(this.binding);
  final DocsLiveSourceCaseDeclaration binding;
  _Port? held;
  void Function()? beforeResolve;

  @override
  String get platform => 'web';

  @override
  DocsOriginalLiveSourceRead resolveRead(DocsLiveSourceCaseDeclaration actual) {
    beforeResolve?.call();
    if (!identical(binding, actual) || held == null) {
      throw StateError('UNIT_HELD_READ_ABSENT');
    }
    return held!;
  }
}

final class _Port implements DocsOriginalLiveSourceRead {
  _Port(
    this.binding,
    this.originalInput,
    this.bodyWitness,
    this.originalReturn,
    Object owner, {
    Map<PropertyField, Object> values = const {},
  }) : ownerValue = owner,
       readIdentity = Object() {
    retainedSourceRecord = request.sampled(
      platform: 'web',
      values: values,
      unproved: {
        for (final field in PropertyField.values)
          if (!values.containsKey(field))
            field: 'Pure lifecycle port double; no framework value observed.',
      },
      raw: {'unitPortDoubleNotFrameworkRead': true},
      ownerEvidence: {'unitStateOnly': true},
      actualPhase: 'unit-state-contract-only',
    );
    retainedSourceLiteral = jsonEncode(retainedSourceRecord.toJson());
  }

  _Port.equalLooking(_Port other)
    : binding = other.binding,
      originalInput = other.originalInput,
      bodyWitness = other.bodyWitness,
      originalReturn = other.originalReturn,
      ownerValue = other.ownerValue,
      readIdentity = other.readIdentity {
    retainedSourceRecord = other.retainedSourceRecord;
    retainedSourceLiteral = other.retainedSourceLiteral;
  }

  final DocsLiveSourceCaseDeclaration binding;
  Object ownerValue;
  bool current = true;
  void Function()? beforeCurrent;
  @override
  final Object originalInput;
  @override
  final Object bodyWitness;
  @override
  final Object originalReturn;
  @override
  Object get owner => ownerValue;
  @override
  DocsSurfaceCaptureRequest get request => binding.request;
  @override
  final Object readIdentity;
  @override
  late DocsSurfaceCaptureRecord retainedSourceRecord;
  @override
  late String retainedSourceLiteral;

  @override
  void requireCurrent() {
    beforeCurrent?.call();
    if (!current) throw StateError('UNIT_CURRENTNESS_REJECTED');
  }
}

final class _Harness<T extends DocsLiveSourceCaseDeclaration> {
  _Harness(this.binding, {Map<PropertyField, Object> values = const {}}) {
    endpoint = _Endpoint(binding);
    controller = DocsLiveSourceRunController(
      registry: binding.registry,
      runId: 'unit-root-run',
      registrations: [
        DocsLiveSourceEndpointRegistration(
          endpoint: endpoint,
          ownedChannel: channel,
        ),
      ],
    );
    enrollment = controller.enrollmentFor(
      endpoint: endpoint,
      ownedChannel: channel,
    );
    final input = Object();
    final body = Object();
    final returned = Object();
    final owner = Object();
    enrollment.registerOriginalOwner(
      binding: binding,
      originalInput: input,
      bodyWitness: body,
      originalReturn: returned,
      owner: owner,
      request: binding.request,
    );
    // This unit read is created only after the original-owner registration.
    port = _Port(binding, input, body, returned, owner, values: values);
    endpoint.held = port;
  }

  final T binding;
  final Object channel = Object();
  late final _Endpoint endpoint;
  late final DocsLiveSourceRunController controller;
  late final DocsLiveSourceEnrollment enrollment;
  late final _Port port;

  DocsLiveSourcePendingClaim prepare() => enrollment.prepare(binding: binding);

  DocsLiveSourceAcceptedRead accept(DocsLiveSourcePendingClaim claim) =>
      controller.accept(
        claim: claim,
        endpoint: endpoint,
        ownedChannel: channel,
      );
}

Matcher _error(String marker) => throwsA(
  isA<StateError>().having((error) => error.message, 'marker', marker),
);

DocsOriginalButtonRoleDeclaration _roleBinding() {
  final roleCase = originalRoleFixture('VariantRow');
  return DocsOriginalButtonRoleRegistry(
    cases: [roleCase],
  ).bindingForCase(roleCase);
}

void main() {
  // The common transaction must retain its lifecycle barriers for both source
  // declarations. These are port doubles; platform tests own framework origin.
  for (final (kind, bindingForTest)
      in <(String, DocsLiveSourceCaseDeclaration Function())>[
        ('body', () => _registry().supportedCases.first),
        ('original role', _roleBinding),
      ]) {
    test(
      '$kind preparation cannot commit after its last guard closes Root',
      () {
        final h = _Harness(bindingForTest());
        var guards = 0;
        h.port.beforeCurrent = () {
          if (++guards == 2) h.controller.close();
        };
        expect(h.prepare, _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
        expect(guards, 2);
        final history = h.enrollment.historyFor(h.binding).toJson();
        expect(history['status'], 'failed');
        expect(history['sourceLiteral'], h.port.retainedSourceLiteral);
      },
    );

    test(
      '$kind acceptance cannot commit after its last resolve closes Root',
      () {
        final h = _Harness(bindingForTest());
        final claim = h.prepare();
        var resolves = 0;
        h.endpoint.beforeResolve = () {
          if (++resolves == 3) h.controller.close();
        };
        expect(() => h.accept(claim), _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
        expect(resolves, 3);
        expect(claim.history.toJson()['status'], 'failed');
        expect(
          claim.history.toJson()['sourceLiteral'],
          h.port.retainedSourceLiteral,
        );
      },
    );

    test('$kind preparation cannot overwrite an abort from a public guard', () {
      final h = _Harness(bindingForTest());
      var guards = 0;
      h.port.beforeCurrent = () {
        if (++guards == 2) {
          h.enrollment.abort(
            binding: h.binding,
            cause: StateError('unit abort'),
          );
        }
      };
      expect(
        h.prepare,
        _error('DOCS_LIVE_SOURCE_CHANGED_DURING_PREPARE_GUARD'),
      );
      expect(guards, 2);
      final history = h.enrollment.historyFor(h.binding).toJson();
      expect(history['status'], 'failed');
      expect(history['failure'], contains('unit abort'));
      expect(history['sourceLiteral'], h.port.retainedSourceLiteral);
      expect(h.prepare, _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'));
    });

    test('$kind acceptance cannot overwrite an abort from a public guard', () {
      final h = _Harness(bindingForTest());
      final claim = h.prepare();
      var guards = 0;
      h.port.beforeCurrent = () {
        if (++guards == 2) {
          h.enrollment.abort(
            binding: h.binding,
            cause: StateError('unit abort'),
          );
        }
      };
      expect(
        () => h.accept(claim),
        _error('DOCS_LIVE_SOURCE_CHANGED_DURING_ACCEPT_GUARD'),
      );
      expect(guards, 2);
      expect(claim.history.toJson()['status'], 'failed');
      expect(claim.history.toJson()['failure'], contains('unit abort'));
      expect(
        claim.history.toJson()['sourceLiteral'],
        h.port.retainedSourceLiteral,
      );
      expect(
        () => h.accept(claim),
        _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
      );
    });

    test(
      '$kind wrong channel consumes the attempt and keeps completed bytes',
      () {
        final h = _Harness(bindingForTest());
        final claim = h.prepare();
        expect(
          () => h.controller.accept(
            claim: claim,
            endpoint: h.endpoint,
            ownedChannel: Object(),
          ),
          _error('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT_OR_CHANNEL'),
        );
        expect(
          () => h.accept(claim),
          _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
        );
        expect(
          claim.history.toJson()['sourceLiteral'],
          h.port.retainedSourceLiteral,
        );
      },
    );
  }

  test(
    'original role uses its exact prefactory request and once-only binding',
    () {
      final h = _Harness(
        _roleBinding(),
        values: {
          PropertyField.widthPx: 120.0,
          PropertyField.borderWidthPx: 1.0,
          PropertyField.borderColor: {'r': 1, 'g': 2, 'b': 3, 'a': 1.0},
        },
      );
      final verifier = h.controller.originAuthenticator;
      final request = h.binding.recipe.request;
      final pairRequest = verifier.pairRequestFor(request);
      expect(request, same(h.binding.request));
      expect(pairRequest.key, h.binding.roleCase.originalKey);
      final accepted = h.accept(h.prepare());
      final binding = h.controller.bindAcceptedSource(accepted)
        ..requireCurrent();
      final observation = binding.sourceRecord.observation;
      expect(binding.originalCase, same(h.binding));
      expect(binding.originalRequest, same(request));
      expect(binding.sourceRecord, same(h.port.retainedSourceRecord));
      expect(binding.sourceLiteral, h.port.retainedSourceLiteral);
      expect(accepted.history.toJson()['key'], h.binding.roleCase.originalKey);
      expect(accepted.history.toJson()['sourceRole'], h.binding.recipe.role);
      expect(
        DocsLiveSourceHistory.fromJson(accepted.history.toJson()).toJson(),
        accepted.history.toJson(),
      );
      for (final field in [PropertyField.widthPx, PropertyField.borderColor]) {
        expect(
          verifier.rejectionReason(
            request: pairRequest,
            observation: observation,
            field: observation[field],
          ),
          isNull,
        );
      }
      final native = DocsSurfaceObservation(
        key: observation.key,
        platform: 'flutter',
        identity: observation.identity,
        context: observation.context,
        localEvidence: observation.localEvidence,
        fields: observation.fields,
      );
      final pair = docsSurfacePairGate(
        expected: pairRequest,
        flutter: native,
        web: observation,
        authenticator: verifier,
      );
      expect(pair.sourceAuthenticatedEligible, false);
      expect(
        pair.fields.first.structuralIssues,
        contains('UNPROVED_SHARED_AUTHORED_CASE'),
      );
      expect(accepted.history.toJson()['sharedCaseAuthenticated'], false);
      expect(accepted.history.toJson()['sharedFrameProved'], false);
      expect(accepted.history.toJson()['pairEligible'], false);
      expect(
        () => h.controller.bindAcceptedSource(accepted),
        _error('DOCS_SOURCE_BINDING_ALREADY_MINTED'),
      );
      final before = accepted.history.toJson();
      h.controller.close();
      expect(binding.requireCurrent, _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
      expect(
        verifier.rejectionReason(
          request: pairRequest,
          observation: observation,
          field: observation[PropertyField.widthPx],
        ),
        'DOCS_SOURCE_ORIGIN_RUN_CLOSED',
      );
      expect(accepted.history.toJson(), before);
    },
  );

  test(
    'original role rejects foreign runs, equal reads and decoded objects',
    () {
      final original = _roleBinding();
      final h = _Harness(original, values: {PropertyField.widthPx: 120.0});
      final other = _Harness(original, values: {PropertyField.widthPx: 120.0});
      final claim = h.prepare();
      expect(
        () => other.accept(claim),
        _error('DOCS_LIVE_SOURCE_FOREIGN_RUN'),
      );
      final accepted = h.accept(claim);
      final binding = h.controller.bindAcceptedSource(accepted);
      final foreign = other.controller.bindAcceptedSource(
        other.accept(other.prepare()),
      );
      final verifier = h.controller.originAuthenticator;
      final pairRequest = verifier.pairRequestFor(original.request);
      final observation = binding.sourceRecord.observation;
      final copy = DocsSurfaceObservation.fromJson(observation.toJson());
      for (final candidate in [copy, foreign.sourceRecord.observation]) {
        expect(
          verifier.rejectionReason(
            request: pairRequest,
            observation: candidate,
            field: candidate[PropertyField.widthPx],
          ),
          'DOCS_SOURCE_ORIGIN_UNBOUND_OBSERVATION',
        );
      }
      final copyRequest = DocsSurfaceCaptureRequest.fromJson(
        original.request.toJson(),
      );
      expect(
        () => verifier.pairRequestFor(copyRequest),
        _error('DOCS_SOURCE_ORIGIN_FOREIGN_REQUEST'),
      );
      final fieldCopy = DocsFieldObservation.fromJson(
        observation[PropertyField.widthPx].toJson(),
      );
      expect(
        verifier.rejectionReason(
          request: pairRequest,
          observation: observation,
          field: fieldCopy,
        ),
        'FOREIGN_ACCEPTED_SOURCE_OBJECT',
      );
      final replaced = _Harness(_roleBinding());
      final pending = replaced.prepare();
      replaced.endpoint.held = _Port.equalLooking(replaced.port);
      expect(
        () => replaced.accept(pending),
        _error('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED'),
      );
      replaced.endpoint.held = replaced.port;
      expect(
        () => replaced.accept(pending),
        _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
      );
    },
  );

  test(
    'foreign registry and body declarations cannot alias an original role',
    () {
      final original = _roleBinding();
      final h = _Harness(original);
      final foreign = DocsOriginalButtonRoleRegistry(
        cases: [original.roleCase],
      ).bindingForCase(original.roleCase);
      var resolves = 0;
      h.endpoint.beforeResolve = () => resolves++;
      expect(
        () => h.enrollment.prepare(binding: foreign),
        _error('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_REGISTRY'),
      );
      final body = _registry().supportedCases.firstWhere(
        (candidate) => candidate.key == original.key,
      );
      expect(body.key, original.key);
      expect(
        () => h.enrollment.prepare(binding: body),
        throwsA(isA<TypeError>()),
      );
      final bodyHarness = _Harness(body);
      expect(
        () => bodyHarness.enrollment.prepare(binding: original),
        throwsA(isA<TypeError>()),
      );
      expect(resolves, 0);
      expect(h.accept(h.prepare()).history.toJson()['status'], 'accepted');
    },
  );

  test('original role origin rejects an unproved actual dependency', () {
    final h = _Harness(
      _roleBinding(),
      values: {
        PropertyField.borderColor: {'r': 1, 'g': 2, 'b': 3, 'a': 1.0},
      },
    );
    final accepted = h.accept(h.prepare());
    final binding = h.controller.bindAcceptedSource(accepted);
    final observation = binding.sourceRecord.observation;
    expect(
      h.controller.originAuthenticator.rejectionReason(
        request: h.controller.originAuthenticator.pairRequestFor(
          h.binding.request,
        ),
        observation: observation,
        field: observation[PropertyField.borderColor],
      ),
      startsWith(
        'UNPROVED_SOURCE_DEPENDENCY:borderColor:'
        'SOURCE_FIELD_UNPROVED:borderWidthPx:',
      ),
    );
  });

  test(
    'original role binding guards cannot mint or stay current after reentry',
    () {
      final h = _Harness(_roleBinding());
      final accepted = h.accept(h.prepare());
      final before = accepted.history.toJson();
      var resolves = 0;
      h.endpoint.beforeResolve = () {
        if (++resolves == 3) h.controller.close();
      };
      expect(
        () => h.controller.bindAcceptedSource(accepted),
        _error('DOCS_LIVE_SOURCE_RUN_CLOSED'),
      );
      expect(resolves, 3);
      expect(accepted.history.toJson(), before);

      final current = _Harness(_roleBinding());
      final currentAccepted = current.accept(current.prepare());
      final binding = current.controller.bindAcceptedSource(currentAccepted);
      var guards = 0;
      current.port.beforeCurrent = () {
        if (++guards == 2) current.controller.close();
      };
      expect(binding.requireCurrent, _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
      expect(guards, 2);
      expect(binding.sourceLiteral, currentAccepted.sourceLiteral);
    },
  );

  test(
    'whole original source declarations preserve labels, props and all rows',
    () {
      final registry = _registry();
      final scenes = readDocsScenes('button');
      expect(
        registry.book.cases,
        hasLength(scenes.length * 2 * CoreSurfaceStyleId.values.length),
      );
      expect(
        registry.supportedCases,
        hasLength(7 * 2 * CoreSurfaceStyleId.values.length),
      );
      expect(
        registry.supportedCases.map((value) => value.declarationSha256).toSet(),
        hasLength(7),
      );
      for (final binding in registry.supportedCases) {
        final scene = binding.originalScene;
        final selection = scene.selections.single;
        expect(selection.label, scene.attributes['label']);
        expect(selection.name, isNull);
        expect(selection.props['href'], isNull);
        expect(binding.declaration()['sourceAuthenticated'], false);
        if (selection.props['variant'] == 'destructive') {
          expect(selection.props['leading'], 'trash-2');
          expect(selection.label, '삭제');
        }
      }
      final unsupported = registry.book.cases.firstWhere(
        (value) => !value.supportsBody,
      );
      expect(
        () => registry.forKey(unsupported.key),
        _error('DOCS_SHARED_VARIANT_ROW_UNSUPPORTED'),
      );
    },
  );

  test('equal decoded body cases cannot replace registry object identity', () {
    final registry = _registry();
    final foreign = DocsVariantRowBodyBook.fromJson(registry.book.toJson());
    final actual = registry.supportedCases.first;
    final other = foreign.cases.firstWhere((value) => value.key == actual.key);
    expect(other.toJson(), actual.bodyCase.toJson());
    expect(
      () => registry.bindingForCase(other),
      _error('DOCS_SHARED_VARIANT_ROW_FOREIGN_CASE'),
    );
  });

  test(
    'known endpoint and opaque owned channel are selected before source',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final foreign = _Endpoint(h.binding);
      expect(
        () => h.controller.enrollmentFor(
          endpoint: foreign,
          ownedChannel: h.channel,
        ),
        _error('DOCS_LIVE_SOURCE_ENDPOINT_NOT_ENROLLED'),
      );
      expect(
        () => h.enrollment.requireEndpoint(foreign),
        _error('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT'),
      );
      for (final value in <Object>[
        'nonce',
        true,
        () => true,
        <String, Object?>{},
      ]) {
        expect(
          () => DocsLiveSourceEndpointRegistration(
            endpoint: foreign,
            ownedChannel: value,
          ),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'controller accepts held endpoint read once without changing raw v1',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final literal = h.port.retainedSourceLiteral;
      final accepted = h.accept(h.prepare());
      expect(
        identical(accepted.sourceRecord, h.port.retainedSourceRecord),
        true,
      );
      expect(accepted.sourceLiteral, literal);
      final history = accepted.history.toJson();
      expect(history['status'], 'accepted');
      expect(history['sourceAuthenticated'], false);
      expect(history['pairEligible'], false);
      expect(h.port.retainedSourceRecord.toJson()['readEvent'], isNotNull);
      expect(
        () => h.enrollment.prepare(binding: h.binding),
        _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
      );
    },
  );

  // Actual controller/state controls with port doubles, not platform origin.
  test(
    'held accepted binding currentness mints nothing and keeps accepted past',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final accepted = h.accept(h.prepare());
      final before = accepted.history.toJson();
      final binding = h.controller.bindAcceptedSource(accepted)
        ..requireCurrent()
        ..requireCurrent();
      expect(accepted.history.toJson(), before);
      expect(identical(binding.sourceRecord, accepted.sourceRecord), true);
      expect(
        () => h.controller.bindAcceptedSource(accepted),
        _error('DOCS_SOURCE_BINDING_ALREADY_MINTED'),
      );
    },
  );

  test(
    'pending or decoded history cannot create a current accepted binding',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final claim = h.prepare();
      final bindAcceptedSource = h.controller.bindAcceptedSource;
      expect(
        () => Function.apply(bindAcceptedSource, <Object?>[claim]),
        throwsA(isA<TypeError>()),
      );
      final historical = DocsLiveSourceHistory.fromJson(claim.history.toJson());
      expect(
        () => Function.apply(bindAcceptedSource, <Object?>[historical]),
        throwsA(isA<TypeError>()),
      );
      final accepted = h.accept(claim);
      h.controller.bindAcceptedSource(accepted).requireCurrent();
      expect(accepted.history.toJson()['status'], 'accepted');
    },
  );

  test(
    'retired current read is rejected without rewriting accepted history',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final accepted = h.accept(h.prepare());
      final before = accepted.history.toJson();
      final binding = h.controller.bindAcceptedSource(accepted);
      h.port.current = false;
      expect(binding.requireCurrent, _error('UNIT_CURRENTNESS_REJECTED'));
      expect(accepted.history.toJson(), before);
      expect(binding.sourceLiteral, accepted.sourceLiteral);
    },
  );

  test(
    'controller close rejects currentness before invoking public guards',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final accepted = h.accept(h.prepare());
      final before = accepted.history.toJson();
      final binding = h.controller.bindAcceptedSource(accepted);
      var callbacks = 0;
      h.endpoint.beforeResolve = () => callbacks++;
      h.port.beforeCurrent = () => callbacks++;
      h.controller.close();
      expect(binding.requireCurrent, _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
      expect(callbacks, 0);
      expect(accepted.history.toJson(), before);
    },
  );

  test('changed context owner fails a previously bound currentness check', () {
    final h = _Harness(_registry().supportedCases.first);
    final accepted = h.accept(h.prepare());
    final before = accepted.history.toJson();
    final binding = h.controller.bindAcceptedSource(accepted);
    h.port.ownerValue = Object();
    expect(
      binding.requireCurrent,
      _error('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED'),
    );
    expect(accepted.history.toJson(), before);
  });

  test('source-record replacement cannot reactivate an accepted binding', () {
    final h = _Harness(_registry().supportedCases.first);
    final accepted = h.accept(h.prepare());
    final before = accepted.history.toJson();
    final binding = h.controller.bindAcceptedSource(accepted);
    h.port.retainedSourceRecord = DocsSurfaceCaptureRecord.fromJson(
      binding.sourceRecord.toJson(),
      request: h.binding.request,
    );
    expect(
      binding.requireCurrent,
      _error('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED'),
    );
    expect(accepted.history.toJson(), before);
    expect(identical(binding.sourceRecord, accepted.sourceRecord), true);
  });

  test('changed exact source literal cannot pass currentness', () {
    final h = _Harness(_registry().supportedCases.first);
    final accepted = h.accept(h.prepare());
    final before = accepted.history.toJson();
    final binding = h.controller.bindAcceptedSource(accepted);
    h.port.retainedSourceLiteral = ' ${h.port.retainedSourceLiteral}';
    expect(
      binding.requireCurrent,
      _error('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED'),
    );
    expect(accepted.history.toJson(), before);
    expect(binding.sourceLiteral, accepted.sourceLiteral);
  });

  test('last currentness resolve closing Root fails after all callbacks', () {
    final h = _Harness(_registry().supportedCases.first);
    final accepted = h.accept(h.prepare());
    final binding = h.controller.bindAcceptedSource(accepted);
    final before = accepted.history.toJson();
    var resolves = 0;
    h.endpoint.beforeResolve = () {
      if (++resolves == 3) h.controller.close();
    };
    expect(binding.requireCurrent, _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
    expect(resolves, 3);
    expect(accepted.history.toJson(), before);
    expect(binding.sourceLiteral, accepted.sourceLiteral);
  });

  test(
    'last currentness public guard invalidating Root cannot return current',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final accepted = h.accept(h.prepare());
      final binding = h.controller.bindAcceptedSource(accepted);
      final before = accepted.history.toJson();
      var guards = 0;
      h.port.beforeCurrent = () {
        if (++guards == 2) h.controller.close();
      };
      expect(binding.requireCurrent, _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
      expect(guards, 2);
      expect(accepted.history.toJson(), before);
      expect(binding.sourceLiteral, accepted.sourceLiteral);
    },
  );

  // These binding controls remain lifecycle/identity units with fake ports.
  // A genuine Root-selected normal endpoint is required for origin credit.
  test(
    'accepted source binding retains unit originals without proof promotion',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final accepted = h.accept(h.prepare());
      final before = accepted.history.toJson();
      final binding = h.controller.bindAcceptedSource(accepted);
      expect(identical(binding.originalRequest, h.binding.request), true);
      expect(identical(binding.sourceRecord, accepted.sourceRecord), true);
      expect(binding.sourceLiteral, accepted.sourceLiteral);
      expect(accepted.history.toJson(), before);
      expect(before['sourceAuthenticated'], false);
      expect(before['pairEligible'], false);
    },
  );

  test('last endpoint guard closing Root prevents a new source binding', () {
    final h = _Harness(_registry().supportedCases.first);
    final accepted = h.accept(h.prepare());
    final before = accepted.history.toJson();
    var resolveCalls = 0;
    h.endpoint.beforeResolve = () {
      if (++resolveCalls == 3) h.controller.close();
    };
    expect(
      () => h.controller.bindAcceptedSource(accepted),
      _error('DOCS_LIVE_SOURCE_RUN_CLOSED'),
    );
    expect(resolveCalls, 3);
    expect(accepted.history.toJson(), before);
    expect(identical(accepted.sourceRecord, h.port.retainedSourceRecord), true);
    expect(accepted.sourceLiteral, h.port.retainedSourceLiteral);
  });

  test('last currentness guard closing Root prevents a new source binding', () {
    final h = _Harness(_registry().supportedCases.first);
    final accepted = h.accept(h.prepare());
    final before = accepted.history.toJson();
    var currentCalls = 0;
    h.port.beforeCurrent = () {
      if (++currentCalls == 2) h.controller.close();
    };
    expect(
      () => h.controller.bindAcceptedSource(accepted),
      _error('DOCS_LIVE_SOURCE_RUN_CLOSED'),
    );
    expect(currentCalls, 2);
    expect(accepted.history.toJson(), before);
    expect(identical(accepted.sourceRecord, h.port.retainedSourceRecord), true);
    expect(accepted.sourceLiteral, h.port.retainedSourceLiteral);
  });

  test('controller retains exact pair requests before source or factory', () {
    final h = _Harness(_registry().supportedCases.first);
    final verifier = h.controller.originAuthenticator;
    final original = h.binding.request;
    final expected = verifier.pairRequestFor(original);
    expect(identical(verifier, h.controller.originAuthenticator), true);
    expect(identical(verifier.pairRequestFor(original), expected), true);
    expect(expected.key, original.key);
    expect(expected.dependencies, original.dependencies);
    final clone = DocsSurfaceCaptureRequest.fromJson(original.toJson());
    expect(
      () => verifier.pairRequestFor(clone),
      _error('DOCS_SOURCE_ORIGIN_FOREIGN_REQUEST'),
    );
  });

  test(
    'exact accepted unit fields resolve origin while raw pair gate rejects',
    () {
      final h = _Harness(
        _registry().supportedCases.first,
        values: {
          PropertyField.widthPx: 120.0,
          PropertyField.fontFamily: 'Inter',
        },
      );
      final verifier = h.controller.originAuthenticator;
      final expected = verifier.pairRequestFor(h.binding.request);
      final accepted = h.accept(h.prepare());
      final binding = h.controller.bindAcceptedSource(accepted);
      final observation = binding.sourceRecord.observation;
      for (final field in [PropertyField.widthPx, PropertyField.fontFamily]) {
        expect(
          verifier.rejectionReason(
            request: expected,
            observation: observation,
            field: observation[field],
          ),
          isNull,
        );
      }
      expect(observation.fields, hasLength(17));
      expect(observation.localEvidence.frameId, isNull);
      expect(observation.localEvidence.sourceProofId, isNull);
      final native = DocsSurfaceObservation(
        key: observation.key,
        platform: 'flutter',
        identity: observation.identity,
        context: observation.context,
        localEvidence: observation.localEvidence,
        fields: observation.fields,
      );
      final pair = docsSurfacePairGate(
        expected: expected,
        flutter: native,
        web: observation,
        authenticator: verifier,
      );
      expect(pair.sourceAuthenticatedEligible, false);
      expect(
        pair.fields.first.structuralIssues,
        contains('UNPROVED_SHARED_AUTHORED_CASE'),
      );
      expect(
        pair.fields.first.structuralIssues,
        contains('web:MISSING_LOCAL_PROOF_REFERENCES'),
      );
      expect(accepted.history.toJson()['sourceAuthenticated'], false);
    },
  );

  test(
    'foreign and equal-valued query objects cannot extend Root verifier',
    () {
      final registry = _registry();
      final h = _Harness(
        registry.supportedCases.first,
        values: {PropertyField.widthPx: 120.0},
      );
      final other = _Harness(
        registry.supportedCases.first,
        values: {PropertyField.widthPx: 120.0},
      );
      final accepted = h.accept(h.prepare());
      final otherAccepted = other.accept(other.prepare());
      final binding = h.controller.bindAcceptedSource(accepted);
      final foreign = other.controller.bindAcceptedSource(otherAccepted);
      final verifier = h.controller.originAuthenticator;
      final expected = verifier.pairRequestFor(h.binding.request);
      final observation = binding.sourceRecord.observation;
      final pairClone = DocsSurfacePairRequest(
        key: expected.key,
        identity: expected.identity,
        context: expected.context,
        dependencies: expected.dependencies,
      );
      expect(
        verifier.rejectionReason(
          request: pairClone,
          observation: observation,
          field: observation[PropertyField.widthPx],
        ),
        'DOCS_SOURCE_ORIGIN_FOREIGN_PAIR_REQUEST',
      );
      expect(
        verifier.rejectionReason(
          request: expected,
          observation: foreign.sourceRecord.observation,
          field: foreign.sourceRecord.observation[PropertyField.widthPx],
        ),
        'DOCS_SOURCE_ORIGIN_UNBOUND_OBSERVATION',
      );
      final clone = DocsSurfaceObservation.fromJson(observation.toJson());
      expect(
        verifier.rejectionReason(
          request: expected,
          observation: clone,
          field: clone[PropertyField.widthPx],
        ),
        'DOCS_SOURCE_ORIGIN_UNBOUND_OBSERVATION',
      );
      final fieldClone = DocsFieldObservation.fromJson(
        observation[PropertyField.widthPx].toJson(),
      );
      expect(
        verifier.rejectionReason(
          request: expected,
          observation: observation,
          field: fieldClone,
        ),
        'FOREIGN_ACCEPTED_SOURCE_OBJECT',
      );
      expect(
        () => h.controller.bindAcceptedSource(otherAccepted),
        _error('DOCS_SOURCE_BINDING_FOREIGN_OR_INCOMPLETE_ACCEPTANCE'),
      );
    },
  );

  test('origin query propagates actual unproved canonical dependency', () {
    final h = _Harness(
      _registry().supportedCases.first,
      values: {
        PropertyField.borderColor: {'r': 1, 'g': 2, 'b': 3, 'a': 1.0},
      },
    );
    final accepted = h.accept(h.prepare());
    final binding = h.controller.bindAcceptedSource(accepted);
    final observation = binding.sourceRecord.observation;
    final verifier = h.controller.originAuthenticator;
    final expected = verifier.pairRequestFor(h.binding.request);
    expect(
      verifier.rejectionReason(
        request: expected,
        observation: observation,
        field: observation[PropertyField.borderColor],
      ),
      startsWith(
        'UNPROVED_SOURCE_DEPENDENCY:borderColor:'
        'SOURCE_FIELD_UNPROVED:borderWidthPx:',
      ),
    );
    final changedDependencies = DocsObservedField(
      PropertyField.borderColor,
      value:
          (observation[PropertyField.borderColor] as DocsObservedField).value,
      proofId: observation[PropertyField.borderColor].proofId!,
      dependencies: {},
    );
    expect(
      verifier.rejectionReason(
        request: expected,
        observation: observation,
        field: changedDependencies,
      ),
      'FOREIGN_ACCEPTED_SOURCE_OBJECT',
    );
  });

  test('origin query verifies the original observed dependency closure', () {
    final h = _Harness(
      _registry().supportedCases.first,
      values: {
        PropertyField.borderColor: {'r': 1, 'g': 2, 'b': 3, 'a': 1.0},
        PropertyField.borderWidthPx: 1.0,
      },
    );
    final accepted = h.accept(h.prepare());
    final binding = h.controller.bindAcceptedSource(accepted);
    final observation = binding.sourceRecord.observation;
    expect(
      h.controller.originAuthenticator.rejectionReason(
        request: h.controller.originAuthenticator.pairRequestFor(
          h.binding.request,
        ),
        observation: observation,
        field: observation[PropertyField.borderColor],
      ),
      isNull,
    );
  });

  test(
    'retained source tampering before binding rejects '
    'without acceptance rollback',
    () {
      final h = _Harness(
        _registry().supportedCases.first,
        values: {PropertyField.widthPx: 120.0},
      );
      final accepted = h.accept(h.prepare());
      final before = accepted.history.toJson();
      h.port.retainedSourceLiteral += ' ';
      expect(
        () => h.controller.bindAcceptedSource(accepted),
        _error('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED'),
      );
      expect(accepted.history.toJson(), before);
    },
  );

  test('accepted state alone cannot populate the private origin verifier', () {
    final h = _Harness(
      _registry().supportedCases.first,
      values: {PropertyField.widthPx: 120.0},
    );
    final accepted = h.accept(h.prepare());
    final observation = accepted.sourceRecord.observation;
    expect(
      h.controller.originAuthenticator.rejectionReason(
        request: h.controller.originAuthenticator.pairRequestFor(
          h.binding.request,
        ),
        observation: observation,
        field: observation[PropertyField.widthPx],
      ),
      'DOCS_SOURCE_ORIGIN_UNBOUND_OBSERVATION',
    );
  });

  test('changed retained field payload cannot mint from the accepted read', () {
    final h = _Harness(
      _registry().supportedCases.first,
      values: {PropertyField.widthPx: 120.0},
    );
    final accepted = h.accept(h.prepare());
    final before = accepted.history.toJson();
    final changed = h.binding.request.sampled(
      platform: 'web',
      values: {PropertyField.widthPx: 999.0},
      unproved: {
        for (final field in PropertyField.values)
          if (field != PropertyField.widthPx) field: 'Unit altered payload.',
      },
      raw: {'unitPortDoubleNotFrameworkRead': true},
      ownerEvidence: {'unitStateOnly': true},
      actualPhase: 'unit-state-contract-only',
    );
    h.port.retainedSourceRecord = changed;
    h.port.retainedSourceLiteral = jsonEncode(changed.toJson());
    expect(
      () => h.controller.bindAcceptedSource(accepted),
      _error('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED'),
    );
    expect(accepted.history.toJson(), before);
  });

  test('binding replay and closed origin query retain accepted past', () {
    final h = _Harness(
      _registry().supportedCases.first,
      values: {PropertyField.widthPx: 120.0},
    );
    final accepted = h.accept(h.prepare());
    final before = accepted.history.toJson();
    final binding = h.controller.bindAcceptedSource(accepted);
    expect(
      () => h.controller.bindAcceptedSource(accepted),
      _error('DOCS_SOURCE_BINDING_ALREADY_MINTED'),
    );
    h.controller.close();
    final observation = binding.sourceRecord.observation;
    expect(
      h.controller.originAuthenticator.rejectionReason(
        request: h.controller.originAuthenticator.pairRequestFor(
          h.binding.request,
        ),
        observation: observation,
        field: observation[PropertyField.widthPx],
      ),
      'DOCS_SOURCE_ORIGIN_RUN_CLOSED',
    );
    expect(accepted.history.toJson(), before);
    expect(binding.sourceLiteral, accepted.sourceLiteral);
  });

  test('equal-looking no-op port cannot replace the enrolled held wrapper', () {
    final h = _Harness(_registry().supportedCases.first);
    final claim = h.prepare();
    h.endpoint.held = _Port.equalLooking(h.port);
    expect(
      () => h.accept(claim),
      _error('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED'),
    );
    h.endpoint.held = h.port;
    expect(() => h.accept(claim), _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'));
    expect(
      claim.history.toJson()['sourceLiteral'],
      h.port.retainedSourceLiteral,
    );
  });

  test(
    'wrong owned channel consumes the pending attempt and preserves source',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final claim = h.prepare();
      expect(
        () => h.controller.accept(
          claim: claim,
          endpoint: h.endpoint,
          ownedChannel: Object(),
        ),
        _error('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT_OR_CHANNEL'),
      );
      expect(
        () => h.accept(claim),
        _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
      );
      expect(
        claim.history.toJson()['sourceLiteral'],
        h.port.retainedSourceLiteral,
      );
    },
  );

  test(
    'held endpoint cannot be reenrolled retroactively under a new root run',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final claim = h.prepare();
      expect(
        () => DocsLiveSourceRunController(
          registry: h.binding.registry,
          runId: 'foreign-new-run',
          registrations: [
            DocsLiveSourceEndpointRegistration(
              endpoint: h.endpoint,
              ownedChannel: Object(),
            ),
          ],
        ),
        _error('DOCS_LIVE_SOURCE_ENDPOINT_ALREADY_ENROLLED'),
      );
      expect(h.accept(claim).sourceLiteral, h.port.retainedSourceLiteral);
    },
  );

  test(
    'source mutation failure is terminal and historical lookup stays readable',
    () {
      final registry = _registry();
      final h = _Harness(registry.supportedCases.first);
      final attributes = h.binding.originalScene.attributes;
      final original = attributes['label'];
      attributes['label'] = 'changed after completed unit read';
      try {
        expect(h.prepare, throwsFormatException);
        final history = h.enrollment.historyFor(h.binding).toJson();
        expect(history['status'], 'failed');
        expect(history['sourceLiteral'], h.port.retainedSourceLiteral);
      } finally {
        if (original == null) {
          attributes.remove('label');
        } else {
          attributes['label'] = original;
        }
      }
      h.binding.requireCurrent();
      expect(h.prepare, _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'));
    },
  );

  test('live guard failure preserves completed source and cannot recache', () {
    final h = _Harness(_registry().supportedCases.first);
    final claim = h.prepare();
    h.port.current = false;
    expect(() => h.accept(claim), _error('UNIT_CURRENTNESS_REJECTED'));
    h.port.current = true;
    expect(() => h.accept(claim), _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'));
    expect(
      claim.history.toJson()['sourceLiteral'],
      h.port.retainedSourceLiteral,
    );
  });

  test(
    'raw publication abort revokes direct core entry and retains source bytes',
    () {
      final h = _Harness(_registry().supportedCases.first);
      h.enrollment.abort(
        binding: h.binding,
        cause: const FileSystemException('unit raw IO failure'),
      );
      expect(h.prepare, _error('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'));
      final history = h.enrollment.historyFor(h.binding).toJson();
      expect(history['status'], 'failed');
      expect(history['sourceLiteral'], h.port.retainedSourceLiteral);
      expect(history['failure'], contains('unit raw IO failure'));
    },
  );

  test(
    'Root close blocks healthy pending acceptance without rewriting history',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final claim = h.prepare();
      final before = claim.history.toJson();
      h.controller.close();
      h.port.requireCurrent();
      expect(() => h.accept(claim), _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
      expect(h.prepare, _error('DOCS_LIVE_SOURCE_RUN_CLOSED'));
      expect(claim.history.toJson(), before);
    },
  );

  test(
    'decoded history is defensive data and refuses proof-gate promotion',
    () {
      final h = _Harness(_registry().supportedCases.first);
      final wire = h.accept(h.prepare()).history.toJson();
      final decoded = DocsLiveSourceHistory.fromJson(wire);
      final copy = decoded.toJson()..['status'] = 'failed';
      expect(copy['status'], 'failed');
      expect(decoded.toJson()['status'], 'accepted');
      wire['sourceAuthenticated'] = true;
      expect(() => DocsLiveSourceHistory.fromJson(wire), throwsFormatException);
      expect(
        () => Function.apply(h.enrollment.prepare, [], {
          #binding: h.binding,
          #candidate: decoded,
        }),
        throwsA(isA<NoSuchMethodError>()),
      );
      expect(h.enrollment.historyFor(h.binding).toJson()['status'], 'accepted');
    },
  );
}
