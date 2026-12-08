import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/widgets.dart'
    show Column, EdgeInsets, MainAxisSize, SizedBox;
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_scene_body_contract.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';
import '../../../../tool/parity/src/model/docs_variant_row_surface_capture.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/docs_variant_row_surface.dart';
import '../helpers/test_app.dart';
import 'capture_docs_variant_row_surface.dart' as producer;
import 'capture_host.dart';
import 'capture_localizations.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_surface.dart';
import 'docs_variant_row_surface_capture.dart';

// These are deliberately synthetic unit request epochs/manifest bytes, with
// real unfiltered Markdown and normal-origin files. The actual producer rejects
// these epochs and requires separately supplied current clean-source inputs.
final DocsVariantRowBodyBook _book = _unitBook();

DocsVariantRowBodyBook _unitBook() {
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
            captureId: 'SYNTHETIC-ordinary-Native-capture-contract',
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
              semanticCheckpoint: 'synthetic-unit-input-only',
              settlingPolicy: 'actual-widget-test-pump-and-settle',
              constraintPolicyId: 'ordinary-Native-body-unpaired',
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
      captureId: 'SYNTHETIC-ordinary-Native-capture-contract',
      requests: requests,
    ),
    originalEntries: entries,
    actualManifestSha256: 'd' * 64,
    scenesByVariant: {for (final scene in scenes) scene.reference: scene},
    sources: {
      for (final entry in kDocsVariantRowBodySourcePaths.entries)
        entry.key: _source(root, entry.value),
    },
  );
}

DocsSceneBodySource _source(Directory root, String path) {
  final bytes = File.fromUri(root.uri.resolve(path)).readAsBytesSync();
  return DocsSceneBodySource(
    repoPath: path,
    sha256: docsSurfaceBytesSha256(bytes),
    bytes: bytes.length,
  );
}

NativeDocsVariantRowBody _input() {
  final bodyCase = _book.cases.firstWhere(
    (c) =>
        c.supportsBody &&
        c.originalRequest.descriptor['theme'] == 'light' &&
        c.originalRequest.descriptor['surfaceStyle'] ==
            coui.CoreSurfaceStyleId.defaultId.name,
  );
  return NativeDocsVariantRowBody.create(
    bodyCase: bodyCase,
    scene: bodyCase.originalScene,
  );
}

Future<List<NativeDocsVariantRowBodyWitness>> _mount(
  WidgetTester tester,
  List<NativeDocsVariantRowBody> inputs,
) async {
  await tester.pumpWidget(
    captureLocalizations(
      child: buildTestApp(
        captureHost(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [for (final input in inputs) input.stage],
          ),
        ),
        theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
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

Matcher _state(String message) => throwsA(
  isA<StateError>().having((error) => error.message, 'message', message),
);

const Map<String, Object?> _kCheckpoint = {
  'phase': 'actual-default-widget-contract-after-pumpAndSettle',
  'rasterAcquisitionPerformed': false,
};

void main() {
  test('explicit producer refuses missing and partial opt-in inputs', () {
    expect(
      () => producer.requireNativeVariantSurfaceEnvironment({}),
      throwsFormatException,
    );
    expect(
      () => producer.requireNativeVariantSurfaceEnvironment({
        'PARITY_VARIANT_SURFACE_MANIFEST': '/not-enough-inputs.json',
      }),
      throwsFormatException,
    );
    final values = {
      'PARITY_VARIANT_SURFACE_MANIFEST': '/manifest.json',
      'PARITY_VARIANT_SURFACE_MANIFEST_SHA256': 'a' * 64,
      'PARITY_VARIANT_SURFACE_BOOK': '/body-book.json',
      'PARITY_VARIANT_SURFACE_BOOK_SHA256': 'b' * 64,
      'PARITY_VARIANT_SURFACE_SOURCE_HEAD': 'c' * 40,
      'PARITY_VARIANT_SURFACE_SOURCE_TREE': 'd' * 40,
      'PARITY_VARIANT_SURFACE_OUT': '/new-output',
    };
    final parsed = producer.requireNativeVariantSurfaceEnvironment(values);
    expect(parsed, values);
    expect(
      () => producer.requireNativeVariantSurfaceEnvironment({
        ...values,
        'PARITY_VARIANT_SURFACE_EXTRA': 'unknown',
      }),
      throwsFormatException,
    );
    values['PARITY_VARIANT_SURFACE_OUT'] = '/changed';
    expect(parsed['PARITY_VARIANT_SURFACE_OUT'], '/new-output');
    expect(parsed.clear, throwsUnsupportedError);
  });

  testWidgets('adoption reuses the exact completed read and wrapper cache', (
    tester,
  ) async {
    final input = _input();
    final body = (await _mount(tester, [input])).single;
    final surface = NativeDocsVariantRowSurface.bind(
      recipe: DocsVariantRowSurfaceRecipe(
        bodyCase: input.bodyCase,
        scene: input.scene,
      ),
      body: body,
    );
    final selected = surface.read(actualPhase: 'actual-Native-adopted-read');
    final literal = jsonEncode(selected.record.toJson());
    final adopted = NativeDocsVariantRowSurfaceCaptureRead.fromCompletedRead(
      body: body,
      selectedRead: selected,
    );
    expect(adopted.selectedRead, same(selected));
    expect(adopted.selectedRead.surface, same(surface));
    expect(adopted.sourceRecord, same(selected.record));
    expect(
      NativeDocsVariantRowSurfaceCaptureRead.fromCompletedRead(
        body: body,
        selectedRead: selected,
      ),
      same(adopted),
    );
    expect(
      NativeDocsVariantRowSurfaceCaptureRead.read(
        body: body,
        actualPhase: 'actual-Native-adopted-read',
      ),
      same(adopted),
    );
    final packet = adopted.readContext(checkpoint: _kCheckpoint);
    expect(packet.sourceRecord, same(selected.record));
    expect(jsonEncode(packet.sourceRecord.toJson()), literal);
    expect(input.sceneFactoryCalls, 1);
  });

  testWidgets(
    'an actual healthy foreign read cannot enter another body cache',
    (
      tester,
    ) async {
      final inputs = [_input(), _input()];
      final bodies = await _mount(tester, inputs);
      final selected = [
        for (var index = 0; index < inputs.length; index++)
          NativeDocsVariantRowSurface.bind(
            recipe: DocsVariantRowSurfaceRecipe(
              bodyCase: inputs[index].bodyCase,
              scene: inputs[index].scene,
            ),
            body: bodies[index],
          ).read(actualPhase: 'actual-healthy-foreign-adoption-control'),
      ];
      expect(
        () => NativeDocsVariantRowSurfaceCaptureRead.fromCompletedRead(
          body: bodies.first,
          selectedRead: selected.last,
        ),
        _state('DOCS_VARIANT_CAPTURE_FOREIGN_COMPLETED_READ'),
      );
      final own = NativeDocsVariantRowSurfaceCaptureRead.fromCompletedRead(
        body: bodies.first,
        selectedRead: selected.first,
      );
      expect(own.selectedRead, same(selected.first));
      for (final input in inputs) {
        expect(input.sceneFactoryCalls, 1);
      }
    },
  );

  testWidgets('unmounted completed source survives a rejected adoption', (
    tester,
  ) async {
    final input = _input();
    final body = (await _mount(tester, [input])).single;
    final surface = NativeDocsVariantRowSurface.bind(
      recipe: DocsVariantRowSurfaceRecipe(
        bodyCase: input.bodyCase,
        scene: input.scene,
      ),
      body: body,
    );
    final selected = surface.read(
      actualPhase: 'actual-before-adoption-unmount',
    );
    final literal = jsonEncode(selected.record.toJson());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(
      () => NativeDocsVariantRowSurfaceCaptureRead.fromCompletedRead(
        body: body,
        selectedRead: selected,
      ),
      throwsStateError,
    );
    expect(jsonEncode(selected.record.toJson()), literal);
    expect(input.sceneFactoryCalls, 1);
  });

  testWidgets('source is sealed before genuine partial body context', (
    tester,
  ) async {
    final input = _input();
    final body = (await _mount(tester, [input])).single;
    final read = NativeDocsVariantRowSurfaceCaptureRead.read(
      body: body,
      actualPhase: 'actual-Native-selected-contract',
    );
    final source = read.sourceRecord;
    final historical = jsonEncode(source.toJson());
    expect(source.readEvent, isNotNull);
    expect(read.retainedPacket, isNull);
    final packet = read.readContext(checkpoint: _kCheckpoint);
    expect(packet.sourceRecord, same(source));
    expect(jsonEncode(packet.sourceRecord.toJson()), historical);
    final wire = packet.audit.toJson();
    expect(wire['sourceReadStatus'], 'sampled');
    expect(wire['contextAvailability'], 'available');
    final context = wire['context']! as Map;
    expect(
      context['origin'],
      'actual-original-variant-row-body-flutter-partial-v1',
    );
    final facts = context['facts']! as Map;
    final actualBody = body.read(checkpoint: _kCheckpoint).toJson();
    final bodyEvent = actualBody['bodyReadEvent']! as Map;
    final bodyFacts = bodyEvent['bodyFacts']! as Map;
    expect(facts['stage'], bodyFacts['stage']);
    expect(facts['selectedReturn'], bodyFacts['selectedReturn']);
    expect(facts['context'], bodyFacts['context']);
    expect(facts.containsKey('frameBoundaries'), false);
    expect(facts.containsKey('incomingConstraints'), false);
    final checked = DocsSurfaceContextAuditRow.fromJson(
      wire,
      request: input.bodyCase.originalRequest,
      sourceRecord: source,
    );
    expect(checked.toJson(), wire);
    expect(source.observation.fields, hasLength(17));
    expect(source.observation.localEvidence.frameId, isNull);
    expect(source.observation.localEvidence.sourceProofId, isNull);
    expect(wire['sourceAuthenticated'], false);
    expect(wire['pairEligible'], false);
    expect(input.sceneFactoryCalls, 1);
  });

  testWidgets('equal healthy foreign owners cannot borrow a capture read', (
    tester,
  ) async {
    final inputs = [_input(), _input()];
    final bodies = await _mount(tester, inputs);
    final first = NativeDocsVariantRowSurfaceCaptureRead.read(
      body: bodies.first,
      actualPhase: 'actual-Native-selected-contract',
    );
    final foreign = NativeDocsVariantRowSurfaceCaptureRead.read(
      body: bodies.last,
      actualPhase: 'actual-Native-selected-contract',
    );
    first.requireFor(bodies.first);
    foreign.requireFor(bodies.last);
    expect(
      first.sourceRecord.readEvent!['fieldValues'],
      foreign.sourceRecord.readEvent!['fieldValues'],
    );
    expect(
      () => first.requireFor(bodies.last),
      _state('DOCS_VARIANT_CAPTURE_FOREIGN_WITNESS'),
    );
    expect(
      () => first.selectedRead.requireFor(
        foreign.selectedRead.surface,
        inputs.first.bodyCase.originalRequest,
      ),
      _state('DOCS_VARIANT_SURFACE_FOREIGN_SAMPLE'),
    );
    first.requireFor(bodies.first);
    expect(inputs.every((input) => input.sceneFactoryCalls == 1), true);
  });

  testWidgets('post-source padding failure retains unavailable context', (
    tester,
  ) async {
    final input = _input();
    final body = (await _mount(tester, [input])).single;
    final read = NativeDocsVariantRowSurfaceCaptureRead.read(
      body: body,
      actualPhase: 'actual-Native-selected-contract',
    )..requireFor(body);
    final history = jsonEncode(read.sourceRecord.toJson());
    final padding = read.selectedRead.padding.renderPadding;
    final original = padding.padding;
    final actual = read.selectedRead.padding.renderedPadding;
    NativeDocsVariantRowSurfaceContextFailure? retainedFailure;
    try {
      padding.padding = EdgeInsets.fromLTRB(
        actual.left + 1,
        actual.top,
        actual.right - 1,
        actual.bottom,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      read.selectedRead.surface.requireCurrent();
      try {
        read.readContext(checkpoint: _kCheckpoint);
        fail('Actual consumed padding mutation must reject context assembly.');
      } on NativeDocsVariantRowSurfaceContextFailure catch (error) {
        retainedFailure = error;
      }
      final failure = retainedFailure;
      expect(
        failure.cause,
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'DOCS_CAPTURE_PADDING_RENDER_VALUE_CHANGED',
        ),
      );
      expect(jsonEncode(failure.packet.sourceRecord.toJson()), history);
      final audit = failure.packet.audit.toJson();
      expect(audit['sourceReadStatus'], 'sampled');
      expect(audit['contextAvailability'], 'unavailable');
      expect(audit['context'], isNull);
    } finally {
      padding.padding = original;
      await tester.pump();
    }
    read.requireFor(body);
    expect(
      () => read.readContext(checkpoint: _kCheckpoint),
      throwsA(same(retainedFailure)),
    );
    expect(jsonEncode(read.sourceRecord.toJson()), history);
    expect(input.sceneFactoryCalls, 1);
  });

  testWidgets('cached read refuses phase and checkpoint replacement', (
    tester,
  ) async {
    final input = _input();
    final body = (await _mount(tester, [input])).single;
    final read = NativeDocsVariantRowSurfaceCaptureRead.read(
      body: body,
      actualPhase: 'actual-Native-selected-contract',
    );
    final packet = read.readContext(checkpoint: _kCheckpoint);
    read.requireFor(body);
    expect(
      NativeDocsVariantRowSurfaceCaptureRead.read(
        body: body,
        actualPhase: 'actual-Native-selected-contract',
      ),
      same(read),
    );
    expect(
      read.readContext(checkpoint: _kCheckpoint).sourceRecord,
      same(packet.sourceRecord),
    );
    expect(
      () => NativeDocsVariantRowSurfaceCaptureRead.read(
        body: body,
        actualPhase: 'replacement-phase',
      ),
      _state('DOCS_VARIANT_CAPTURE_READ_PHASE_CHANGED'),
    );
    expect(
      () => read.readContext(checkpoint: {'phase': 'replacement-checkpoint'}),
      _state('DOCS_VARIANT_CAPTURE_CHECKPOINT_CHANGED'),
    );
    expect(input.sceneFactoryCalls, 1);
  });

  testWidgets('unmount preserves history and ordered late-failure data', (
    tester,
  ) async {
    final input = _input();
    final body = (await _mount(tester, [input])).single;
    final read = NativeDocsVariantRowSurfaceCaptureRead.read(
      body: body,
      actualPhase: 'actual-Native-selected-contract',
    );
    final packet = read.readContext(checkpoint: _kCheckpoint);
    final history = jsonEncode(packet.sourceRecord.toJson());
    final auditHistory = jsonEncode(packet.audit.toJson());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(body.stageElement.mounted, false);
    expect(body.returnElement.mounted, false);
    late final StateError currentnessFailure;
    try {
      read.requireFor(body);
      fail('The actually unmounted owner must reject currentness.');
    } on Object catch (error) {
      if (error is! StateError) {
        rethrow;
      }
      expect(error, isA<StateError>());
      currentnessFailure = error;
    }
    expect(
      currentnessFailure.message,
      'DOCS_VARIANT_ROW_BODY_DECLARATION_CHANGED',
    );
    expect(jsonEncode(read.sourceRecord.toJson()), history);
    expect(jsonEncode(read.retainedPacket!.audit.toJson()), auditHistory);
    final failure = {input.bodyCase.key: '$currentnessFailure'};
    final complete = completeDocsVariantRowSurfacePackets(
      book: _book,
      platform: 'flutter',
      records: {input.bodyCase.key: packet},
      failures: failure,
    );
    expect(
      complete.map((value) => value.sourceRecord.observation.key),
      _book.cases.map((value) => value.key),
    );
    expect(complete, hasLength(_book.cases.length));
    final held = complete.singleWhere(
      (value) => value.sourceRecord.observation.key == input.bodyCase.key,
    );
    expect(jsonEncode(held.sourceRecord.toJson()), history);
    expect(failure, isNotEmpty); // Historical source does not erase failure.
    for (var index = 0; index < complete.length; index++) {
      final row = complete[index];
      expect(row.sourceRecord.observation.fields, hasLength(17));
      if (_book.cases[index].key == input.bodyCase.key) continue;
      expect(row.sourceRecord.readEvent, isNull);
      expect(
        row.sourceRecord.observation.fields.every(
          (field) => field is DocsUnprovedField,
        ),
        true,
      );
      expect(
        row.audit.toJson()['sourceReadStatus'],
        _book.cases[index].supportsBody ? 'unattempted' : 'unsupported',
      );
    }
  });
}
