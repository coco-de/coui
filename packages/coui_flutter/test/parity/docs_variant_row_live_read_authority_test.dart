import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/widgets.dart' show Column, MainAxisSize, SizedBox;
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_scene_body_contract.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/docs_live_source_run.dart';
import '../../../../tool/parity/src/source/docs_shared_variant_row_case.dart';
import '../helpers/test_app.dart';
import 'capture_host.dart';
import 'capture_localizations.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_live_read_authority.dart';

// The request epochs and manifest digest are explicitly synthetic unit inputs.
// The full Markdown, normal-origin files, normal factory and mounted roles are
// real. These controls cannot establish a production Root launch or channel.
final DocsVariantRowBodyBook _unitBook = _deriveOriginalBook();

DocsVariantRowBodyBook _deriveOriginalBook() {
  final scenes = readDocsScenes('button');
  final entries = <MatrixEntry>[];
  final requests = <DocsSurfaceCaptureRequest>[];
  for (final scene in scenes) {
    for (final theme in ParityTheme.values) {
      for (final style in coui.CoreSurfaceStyleId.values) {
        final key = 'button-${scene.reference}-${theme.name}-${style.name}';
        final entry = MatrixEntry(
          component: 'button',
          variant: scene.reference,
          theme: theme,
          surfaceStyle: style,
          tier: ParityTier.t1,
          probes: captureProbes(
            key: key,
            component: 'button',
            variant: scene.reference,
            flutterClassName: scene.flutterOwnerType,
            docsScene: scene,
          ),
        );
        entries.add(entry);
        requests.add(
          DocsSurfaceCaptureRequest(
            captureId: 'SYNTHETIC-Native-live-read-authority-unit',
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
              semanticCheckpoint: 'synthetic-unit-request-only',
              settlingPolicy: 'actual-widget-test-pump-and-settle',
              constraintPolicyId: 'ordinary-Native-live-owner-unit-unpaired',
              constraintParameters: {},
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
  final root = findRepoRoot();
  return DocsVariantRowBodyBook(
    originalBook: DocsSurfaceCaptureBook(
      manifestSha256: 'd' * 64,
      captureId: 'SYNTHETIC-Native-live-read-authority-unit',
      requests: requests,
    ),
    originalEntries: entries,
    actualManifestSha256: 'd' * 64,
    scenesByVariant: {for (final scene in scenes) scene.reference: scene},
    sources: {
      for (final origin in kDocsVariantRowBodySourcePaths.entries)
        origin.key: _readOrigin(root, origin.value),
    },
  );
}

DocsSceneBodySource _readOrigin(Directory root, String path) {
  final bytes = File.fromUri(root.uri.resolve(path)).readAsBytesSync();
  return DocsSceneBodySource(
    repoPath: path,
    sha256: docsSurfaceBytesSha256(bytes),
    bytes: bytes.length,
  );
}

Future<List<NativeDocsVariantRowBodyWitness>> _mountOriginal(
  WidgetTester tester,
  List<NativeDocsVariantRowBody> inputs,
) async {
  final descriptor = inputs.first.bodyCase.originalRequest.descriptor;
  final style = coui.CoreSurfaceStyleId.values.byName(
    descriptor['surfaceStyle']! as String,
  );
  await tester.pumpWidget(
    captureLocalizations(
      child: buildTestApp(
        captureHost(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [for (final input in inputs) input.stage],
          ),
        ),
        theme: coui.ThemeData.fromCore(
          descriptor['theme'] == 'dark'
              ? coui.CoreThemePresets.dark
              : coui.CoreThemePresets.light,
        ),
        surfaceStyle: style,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return [
    for (final input in inputs)
      input.bind(stageElement: tester.element(find.byWidget(input.stage))),
  ];
}

Future<void> _unmountOriginal(
  WidgetTester tester,
  Iterable<NativeDocsVariantRowBodyWitness> witnesses,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  for (final witness in witnesses) {
    expect(witness.stageElement.mounted, isFalse);
    expect(witness.returnElement.mounted, isFalse);
  }
}

final DocsSharedVariantRowCaseRegistry _registry =
    DocsSharedVariantRowCaseRegistry(
      book: _unitBook,
      scenesByVariant: {
        for (final scene in readDocsScenes('button')) scene.reference: scene,
      },
    );

typedef _Run = ({
  NativeDocsVariantRowLiveReadDelegate endpoint,
  DocsLiveSourceRunController controller,
  DocsLiveSourceEnrollment enrollment,
  Object channel,
});

_Run _newRun(DocsSharedVariantRowCase binding) {
  final endpoint = NativeDocsVariantRowLiveReadDelegate(binding: binding);
  // This is an actual identity owned by the unit controller, not a claim of a
  // production process/browser channel or external Root enrollment evidence.
  final channel = Object();
  final controller = DocsLiveSourceRunController(
    registry: _registry,
    runId: 'SYNTHETIC-controller-${binding.key}',
    registrations: [
      DocsLiveSourceEndpointRegistration(
        endpoint: endpoint,
        ownedChannel: channel,
      ),
    ],
  );
  final enrollment = controller.enrollmentFor(
    endpoint: endpoint,
    ownedChannel: channel,
  );
  endpoint.attachEnrollment(enrollment);
  return (
    endpoint: endpoint,
    controller: controller,
    enrollment: enrollment,
    channel: channel,
  );
}

const _kFalseGates = {
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
};

void _expectUnpromoted(DocsLiveSourceHistory history) {
  final value = history.toJson();
  for (final gate in _kFalseGates) {
    expect(value[gate], isFalse, reason: gate);
  }
}

Matcher _state(String message) => throwsA(
  isA<StateError>().having((error) => error.message, 'message', message),
);

DocsLiveSourceAcceptedSourceBinding _acceptOriginalSource(_Run run) {
  run.endpoint.readActualSource(actualPhase: 'logical-surface-original-read');
  final claim = run.endpoint.prepareClaim(publishRawSource: (_) {});
  final accepted = run.controller.accept(
    claim: claim,
    endpoint: run.endpoint,
    ownedChannel: run.channel,
  );
  return run.controller.bindAcceptedSource(accepted);
}

void main() {
  for (final mode in ['original', 'foreign-owner', 'foreign-authenticator']) {
    testWidgets('logical surface retains exact accepted objects $mode', (
      tester,
    ) async {
      final binding = _registry.supportedCases.first;
      final actual = _newRun(binding);
      final foreign = _newRun(binding);
      final inputs = [
        actual.endpoint.createOriginalInput(),
        foreign.endpoint.createOriginalInput(),
      ];
      final bodies = await _mountOriginal(tester, inputs);
      actual.endpoint.registerMountedBody(bodies.first);
      foreign.endpoint.registerMountedBody(bodies.last);
      final source = _acceptOriginalSource(actual);
      final other = _acceptOriginalSource(foreign);
      final retained = actual.endpoint.retainedSourceLiteral;
      // Both normal constructors/renderers are healthy and have equal public
      // declarations. Equal appearance does not replace the retained owner.
      expect(
        bodies.first.readAuthoredButtonDeclaration(),
        bodies.last.readAuthoredButtonDeclaration(),
      );
      expect(source.originalRequest, same(other.originalRequest));
      expect(source.sourceRecord, isNot(same(other.sourceRecord)));
      if (mode != 'original') {
        expect(
          () => actual.endpoint.bindSelectedLogicalSurfaceSource(
            source: mode == 'foreign-owner' ? other : source,
            authenticator: mode == 'foreign-authenticator'
                ? foreign.controller.originAuthenticator
                : actual.controller.originAuthenticator,
          ),
          _state(
            mode == 'foreign-owner'
                ? 'DOCS_LOGICAL_SURFACE_SOURCE_OWNER_REQUIRED'
                : 'DOCS_LOGICAL_SURFACE_FOREIGN_AUTHENTICATOR',
          ),
        );
        expect(
          () => actual.endpoint.bindSelectedLogicalSurfaceSource(
            source: source,
            authenticator: actual.controller.originAuthenticator,
          ),
          _state('DOCS_LOGICAL_SURFACE_SOURCE_ALREADY_BOUND'),
        );
      } else {
        actual.endpoint.bindSelectedLogicalSurfaceSource(
          source: source,
          authenticator: actual.controller.originAuthenticator,
        );
        final logical = actual.endpoint.readSelectedLogicalSurface(
          runId: 'SYNTHETIC-logical-surface-local-unit',
          slot: 20,
        );
        final origin = logical['sourceOrigin']! as Map;
        final fields = origin['fields']! as List;
        expect(fields, hasLength(17));
        for (final (index, field)
            in source.sourceRecord.observation.fields.indexed) {
          final row = fields[index] as Map;
          expect(row['field'], field.field.name);
          expect(
            row['dependencies'],
            source.originalRequest.dependencies[field.field]!
                .map((value) => value.name)
                .toList(),
          );
          expect(
            row['rejectionReason'],
            source.sourceFieldRejectionReason(
              request: source.originalRequest,
              observation: source.sourceRecord.observation,
              field: field,
            ),
          );
        }
        for (final gate in _kFalseGates) {
          expect(logical[gate], isFalse);
          expect(origin[gate], isFalse);
        }
        actual.controller.close();
        expect(
          actual.endpoint.requireSelectedLogicalSurfaceCurrent,
          throwsStateError,
        );
        expect(
          () => actual.endpoint.readSelectedLogicalSurface(
            runId: 'SYNTHETIC-logical-surface-local-unit',
            slot: 20,
          ),
          throwsStateError,
        );
      }
      expect(actual.endpoint.retainedSourceLiteral, retained);
      expect(actual.endpoint.retainedSourceRecord, same(source.sourceRecord));
      expect(inputs.map((value) => value.sceneFactoryCalls), [1, 1]);
      await _unmountOriginal(tester, bodies);
      actual.endpoint.revoke();
      foreign.endpoint.revoke();
    });
  }

  test('a delegate cannot start its factory without a live enrollment', () {
    final endpoint = NativeDocsVariantRowLiveReadDelegate(
      binding: _registry.supportedCases.first,
    );
    expect(
      endpoint.createOriginalInput,
      _state('DOCS_LIVE_NATIVE_FACTORY_NOT_AVAILABLE'),
    );
    expect(endpoint.retainedSourceRecord, isNull);
    expect(endpoint.retainedSourceLiteral, isNull);
  });

  testWidgets('all original selections keep one normal factory and live read', (
    tester,
  ) async {
    final originalOrder = _unitBook.cases
        .where((bodyCase) => bodyCase.supportsBody)
        .map((bodyCase) => bodyCase.key)
        .toList();
    expect(
      _registry.supportedCases.map((binding) => binding.key),
      originalOrder,
    );
    for (final binding in _registry.supportedCases) {
      final run = _newRun(binding);
      final input = run.endpoint.createOriginalInput();
      final witnesses = await _mountOriginal(tester, [input]);
      final body = witnesses.single;
      run.endpoint.registerMountedBody(body);
      body.requireCurrent();
      final source = run.endpoint.readActualSource(
        actualPhase: 'actual-normal-Native-source-before-live-proposal',
      );
      final literal = run.endpoint.retainedSourceLiteral!;
      String? published;
      final proposal = run.endpoint.prepareClaim(
        publishRawSource: (value) {
          expect(
            run.enrollment.historyFor(binding).toJson()['status'],
            'registered',
          );
          expect(value, literal);
          published = value;
        },
      );
      expect(published, literal);
      expect(proposal.history.toJson()['status'], 'pending');
      _expectUnpromoted(proposal.history);
      final accepted = run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      );
      expect(identical(accepted.sourceRecord, source), isTrue);
      expect(accepted.sourceLiteral, literal);
      expect(jsonDecode(literal), source.toJson());
      expect(source.observation.fields.length, 17);
      expect(input.sceneFactoryCalls, 1);
      expect(source.observation.identity.toJson()['sharedCaseId'], isNull);
      expect(source.observation.identity.toJson()['sharedCaseSha256'], isNull);
      _expectUnpromoted(accepted.history);
      expect(
        () => run.endpoint.readActualSource(
          actualPhase: 'forbidden-second-selected-read',
        ),
        _state('DOCS_LIVE_NATIVE_SOURCE_ALREADY_ATTEMPTED'),
      );
      await _unmountOriginal(tester, witnesses);
      run.endpoint.revoke();
      expect(run.endpoint.retainedSourceLiteral, literal);
      expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    }
  });

  testWidgets('healthy equal-valued foreign endpoint is not enrolled', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final actual = _newRun(binding);
    final foreign = _newRun(binding);
    final first = actual.endpoint.createOriginalInput();
    final second = foreign.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [first, second]);
    actual.endpoint.registerMountedBody(bodies.first);
    foreign.endpoint.registerMountedBody(bodies.last);
    actual.endpoint.readActualSource(actualPhase: 'healthy-original-read');
    foreign.endpoint.readActualSource(actualPhase: 'healthy-foreign-read');
    for (final body in bodies) {
      body.requireCurrent();
    }
    expect(
      () => actual.controller.enrollmentFor(
        endpoint: foreign.endpoint,
        ownedChannel: foreign.channel,
      ),
      _state('DOCS_LIVE_SOURCE_ENDPOINT_NOT_ENROLLED'),
    );
    expect(
      () => actual.controller.enrollmentFor(
        endpoint: actual.endpoint,
        ownedChannel: Object(),
      ),
      _state('DOCS_LIVE_SOURCE_ENDPOINT_NOT_ENROLLED'),
    );
    expect(identical(first, second), isFalse);
    expect(
      identical(bodies.first.originalReturn, bodies.last.originalReturn),
      isFalse,
    );
    await _unmountOriginal(tester, bodies);
    actual.endpoint.revoke();
    foreign.endpoint.revoke();
  });

  testWidgets('wrong live lane is terminal and preserves source', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'normal-live-read',
    );
    final proposal = run.endpoint.prepareClaim(publishRawSource: (_) {});
    bodies.single.requireCurrent();
    expect(
      () => run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: Object(),
      ),
      _state('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT_OR_CHANNEL'),
    );
    expect(proposal.history.toJson()['status'], 'failed');
    expect(
      proposal.history.toJson()['sourceLiteral'],
      run.endpoint.retainedSourceLiteral,
    );
    expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    expect(
      () => run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      ),
      _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
    );
    _expectUnpromoted(proposal.history);
    await _unmountOriginal(tester, bodies);
    run.endpoint.revoke();
  });

  testWidgets('normal unmount after source retains failed proposal history', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'before-unmount',
    );
    final literal = run.endpoint.retainedSourceLiteral!;
    await _unmountOriginal(tester, bodies);
    String? published;
    expect(
      () => run.endpoint.prepareClaim(
        publishRawSource: (value) => published = value,
      ),
      _state('DOCS_VARIANT_ROW_BODY_DECLARATION_CHANGED'),
    );
    expect(published, literal);
    final history = run.enrollment.historyFor(binding);
    expect(history.toJson()['status'], 'failed');
    expect(history.toJson()['sourceLiteral'], literal);
    expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    _expectUnpromoted(history);
    expect(
      () => run.endpoint.prepareClaim(publishRawSource: (_) {}),
      _state('DOCS_LIVE_NATIVE_PROPOSAL_ALREADY_ATTEMPTED'),
    );
    run.endpoint.revoke();
  });

  testWidgets('normal unmount after prepare prevents live acceptance', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'before-prepare',
    );
    final proposal = run.endpoint.prepareClaim(publishRawSource: (_) {});
    await _unmountOriginal(tester, bodies);
    expect(
      () => run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      ),
      _state('DOCS_VARIANT_ROW_BODY_DECLARATION_CHANGED'),
    );
    expect(proposal.history.toJson()['status'], 'failed');
    expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    _expectUnpromoted(proposal.history);
    run.endpoint.revoke();
  });

  testWidgets('historical data cannot reactivate a live channel', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    run.endpoint.readActualSource(actualPhase: 'normal-read-before-accept');
    final proposal = run.endpoint.prepareClaim(publishRawSource: (_) {});
    final accepted = run.controller.accept(
      claim: proposal,
      endpoint: run.endpoint,
      ownedChannel: run.channel,
    );
    final history = DocsLiveSourceHistory.fromJson(accepted.history.toJson());
    expect(history.toJson()['status'], 'accepted');
    for (final untrusted in <Object>[
      history,
      history.toJson(),
      binding.declarationSha256,
      true,
      () => true,
    ]) {
      expect(
        () => run.controller.enrollmentFor(
          endpoint: run.endpoint,
          ownedChannel: untrusted,
        ),
        _state('DOCS_LIVE_SOURCE_ENDPOINT_NOT_ENROLLED'),
      );
    }
    expect(
      () => run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      ),
      _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
    );
    _expectUnpromoted(history);
    run.controller.close();
    expect(accepted.history.toJson()['status'], 'accepted');
    expect(
      () => run.controller.enrollmentFor(
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      ),
      _state('DOCS_LIVE_SOURCE_RUN_CLOSED'),
    );
    await _unmountOriginal(tester, bodies);
    run.endpoint.revoke();
  });

  testWidgets('raw publication failure cannot prepare or replace the source', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'before-IO-failure',
    );
    final literal = run.endpoint.retainedSourceLiteral!;
    final output = Directory.systemTemp.createTempSync('native-live-source-');
    try {
      // A real directory at the target path causes actual file IO to fail.
      final target = Directory('${output.path}/raw-source')..createSync();
      expect(
        () => run.endpoint.prepareClaim(
          publishRawSource: (value) => File(target.path).writeAsStringSync(
            value,
            flush: true,
          ),
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(run.endpoint.retainedProposalFailure, isA<FileSystemException>());
      expect(run.endpoint.retainedSourceLiteral, literal);
      expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
      final failed = run.enrollment.historyFor(binding);
      expect(failed.toJson()['status'], 'failed');
      expect(failed.toJson()['sourceLiteral'], literal);
      expect(run.endpoint.retainedAbortFailure, isNull);
      bodies.single.requireCurrent();
      expect(
        () => run.endpoint.resolveRead(binding).requireCurrent(),
        _state('DOCS_LIVE_NATIVE_OWNER_CHANGED'),
      );
      _expectUnpromoted(failed);
      expect(
        () => run.enrollment.prepare(binding: binding),
        _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
      );
      expect(
        () => run.endpoint.prepareClaim(publishRawSource: (_) {}),
        _state('DOCS_LIVE_NATIVE_PROPOSAL_ALREADY_ATTEMPTED'),
      );
    } finally {
      output.deleteSync(recursive: true);
      await _unmountOriginal(tester, bodies);
      run.endpoint.revoke();
    }
  });

  testWidgets('actual scene mutation consumes prepare and keeps history', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'healthy-original',
    );
    bodies.single.requireCurrent();
    final literal = run.endpoint.retainedSourceLiteral!;
    final attributes = binding.originalScene.attributes;
    final label = attributes['label']!;
    try {
      attributes['label'] = '$label actual authored-input mutation';
      expect(binding.requireCurrent, throwsFormatException);
      String? published;
      expect(
        () => run.endpoint.prepareClaim(
          publishRawSource: (value) => published = value,
        ),
        throwsFormatException,
      );
      expect(published, literal);
      // Historical lookup is intentionally usable while the live scene is bad.
      final history = run.enrollment.historyFor(binding);
      expect(history.toJson()['status'], 'failed');
      expect(history.toJson()['sourceLiteral'], literal);
      _expectUnpromoted(history);
    } finally {
      attributes['label'] = label;
    }
    bodies.single.requireCurrent();
    expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    expect(
      () => run.enrollment.prepare(binding: binding),
      _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
    );
    expect(
      () => run.endpoint.readActualSource(actualPhase: 'forbidden-rebaseline'),
      _state('DOCS_LIVE_NATIVE_SOURCE_ALREADY_ATTEMPTED'),
    );
    await _unmountOriginal(tester, bodies);
    run.endpoint.revoke();
  });

  testWidgets('normal inherited-theme rebuild invalidates the held claim', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'before-rebuild',
    );
    final proposal = run.endpoint.prepareClaim(publishRawSource: (_) {});
    bodies.single.requireCurrent();
    // Rebuild only the real normal parent. Retain the exact stage/input and do
    // not call a scene/selection factory or replay a selected source read.
    await tester.pumpWidget(
      captureLocalizations(
        child: buildTestApp(
          captureHost(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [input.stage],
            ),
          ),
          theme: coui.ThemeData.fromCore(coui.CoreThemePresets.dark),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // This is an existing body-guard rejection, never context-only credit.
    expect(bodies.single.requireCurrent, throwsStateError);
    expect(
      () => run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      ),
      throwsStateError,
    );
    expect(proposal.history.toJson()['status'], 'failed');
    expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    expect(input.sceneFactoryCalls, 1);
    _expectUnpromoted(proposal.history);
    await _unmountOriginal(tester, bodies);
    run.endpoint.revoke();
  });

  testWidgets('real raw source file closes before a pending claim', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'before-raw-file',
    );
    final directory = Directory.systemTemp.createTempSync('native-live-raw-');
    try {
      final file = File('${directory.path}/source.json');
      expect(file.existsSync(), isFalse);
      final proposal = run.endpoint.prepareClaim(
        publishRawSource: (literal) {
          file
            ..createSync(exclusive: true)
            ..writeAsStringSync(literal, flush: true);
          expect(file.readAsStringSync(), literal);
          expect(
            run.enrollment.historyFor(binding).toJson()['status'],
            'registered',
          );
        },
      );
      expect(proposal.history.toJson()['status'], 'pending');
      expect(file.readAsStringSync(), run.endpoint.retainedSourceLiteral);
      expect(jsonDecode(file.readAsStringSync()), source.toJson());
      final accepted = run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      );
      expect(accepted.sourceLiteral, file.readAsStringSync());
      _expectUnpromoted(accepted.history);
    } finally {
      directory.deleteSync(recursive: true);
      await _unmountOriginal(tester, bodies);
      run.endpoint.revoke();
    }
  });

  test('foreign and closed enrollment reject before the body factory', () {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final foreign = NativeDocsVariantRowLiveReadDelegate(binding: binding);
    expect(
      () => foreign.attachEnrollment(run.enrollment),
      _state('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT'),
    );
    expect(
      foreign.createOriginalInput,
      _state('DOCS_LIVE_NATIVE_FACTORY_NOT_AVAILABLE'),
    );
    run.controller.close();
    expect(
      run.endpoint.createOriginalInput,
      _state('DOCS_LIVE_SOURCE_RUN_CLOSED'),
    );
    expect(run.endpoint.retainedSourceRecord, isNull);
    expect(foreign.retainedSourceRecord, isNull);
    expect(
      () => run.endpoint.resolveRead(binding),
      _state('DOCS_LIVE_NATIVE_SOURCE_NOT_COMPLETED'),
    );
  });

  testWidgets('a healthy original read cannot enroll in another live run', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'healthy-read-before-foreign-run',
    );
    final literal = run.endpoint.retainedSourceLiteral!;
    bodies.single.requireCurrent();
    run.endpoint.resolveRead(binding).requireCurrent();
    expect(
      () => DocsLiveSourceRunController(
        registry: _registry,
        runId: 'SYNTHETIC-foreign-new-run-with-old-healthy-endpoint',
        registrations: [
          DocsLiveSourceEndpointRegistration(
            endpoint: run.endpoint,
            ownedChannel: Object(),
          ),
        ],
      ),
      _state('DOCS_LIVE_SOURCE_ENDPOINT_ALREADY_ENROLLED'),
    );
    bodies.single.requireCurrent();
    expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    expect(run.endpoint.retainedSourceLiteral, literal);
    expect(input.sceneFactoryCalls, 1);
    // A rejected new controller does not poison the original enrolled run.
    final proposal = run.endpoint.prepareClaim(publishRawSource: (_) {});
    final accepted = run.controller.accept(
      claim: proposal,
      endpoint: run.endpoint,
      ownedChannel: run.channel,
    );
    expect(identical(accepted.sourceRecord, source), isTrue);
    expect(accepted.sourceLiteral, literal);
    _expectUnpromoted(accepted.history);
    await _unmountOriginal(tester, bodies);
    run.endpoint.revoke();
  });

  testWidgets('Root close after source keeps history and prevents acceptance', (
    tester,
  ) async {
    final binding = _registry.supportedCases.first;
    final run = _newRun(binding);
    final input = run.endpoint.createOriginalInput();
    final bodies = await _mountOriginal(tester, [input]);
    run.endpoint.registerMountedBody(bodies.single);
    final source = run.endpoint.readActualSource(
      actualPhase: 'healthy-source-before-controller-close',
    );
    final literal = run.endpoint.retainedSourceLiteral!;
    final proposal = run.endpoint.prepareClaim(publishRawSource: (_) {});
    bodies.single.requireCurrent();
    run.controller.close();
    // The actual body remains healthy; authority fails because its Root run
    // closed, without pretending a DOM/layout failure or creating another read.
    bodies.single.requireCurrent();
    expect(
      () => run.controller.accept(
        claim: proposal,
        endpoint: run.endpoint,
        ownedChannel: run.channel,
      ),
      _state('DOCS_LIVE_SOURCE_RUN_CLOSED'),
    );
    expect(
      () => run.enrollment.prepare(binding: binding),
      _state('DOCS_LIVE_SOURCE_RUN_CLOSED'),
    );
    final history = run.enrollment.historyFor(binding);
    expect(history.toJson()['status'], 'pending');
    expect(history.toJson()['sourceLiteral'], literal);
    expect(identical(run.endpoint.retainedSourceRecord, source), isTrue);
    final decoded = DocsLiveSourceHistory.fromJson(history.toJson());
    expect(decoded.toJson(), history.toJson());
    _expectUnpromoted(decoded);
    await _unmountOriginal(tester, bodies);
    run.endpoint.revoke();
  });
}
