import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart' show CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:test/test.dart';

import '../../src/model/docs_scene_body_contract.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/docs_variant_row_body.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_live_source_run.dart';
import '../../src/source/docs_shared_variant_row_case.dart';

// These port doubles test shared state/identity only, never framework origin.
// Source values are all unproved. Native/Web controls must exercise real reads.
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
  final DocsSharedVariantRowCase binding;
  _Port? held;

  @override
  String get platform => 'web';

  @override
  DocsOriginalLiveSourceRead resolveRead(DocsSharedVariantRowCase actual) {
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
    Object owner,
  ) : ownerValue = owner,
      readIdentity = Object() {
    retainedSourceRecord = request.sampled(
      platform: 'web',
      values: {},
      unproved: {
        for (final field in PropertyField.values)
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

  final DocsSharedVariantRowCase binding;
  Object ownerValue;
  bool current = true;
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
  late final DocsSurfaceCaptureRecord retainedSourceRecord;
  @override
  late final String retainedSourceLiteral;

  @override
  void requireCurrent() {
    if (!current) throw StateError('UNIT_CURRENTNESS_REJECTED');
  }
}

final class _Harness {
  _Harness(this.binding) {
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
    port = _Port(binding, input, body, returned, owner);
    endpoint.held = port;
  }

  final DocsSharedVariantRowCase binding;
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

void main() {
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
