import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart'
    show
        Column,
        Directionality,
        Element,
        Locale,
        Localizations,
        MainAxisSize,
        MediaQuery,
        MediaQueryData,
        RenderObjectElement,
        RichText,
        Size,
        SizedBox,
        StateSetter,
        StatefulBuilder,
        TextDirection,
        TextScaler;
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import '../../../../tool/parity/src/model/docs_scene_body_contract.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'capture_docs_variant_row_context.dart' as context_producer;
import 'capture_docs_variant_row_surface.dart' as surface_producer;
import 'capture_host.dart';
import 'capture_localizations.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_context.dart';
import 'docs_variant_row_surface_capture.dart';

const DocsNormalCaptureProfile _kProfile =
    DocsNormalCaptureProfile.originalVariantRowV1;
const Map<String, Object?> _kCheckpoint = {
  'phase': 'actual-normal-context-widget-contract',
};

// Synthetic unit epochs and manifest bytes; every scene and normal origin is
// read from the actual repository. Explicit producers still require genuine
// current clean-source books, never these synthetic contract fixtures.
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
            captureId: 'SYNTHETIC-declared-normal-context-contract',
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
            context: _kProfile.contextFor(
              DocsSurfaceContext(
                themeMode: theme.name,
                style: style.name,
                interactionCase: 'original-initial-props',
                semanticCheckpoint: 'synthetic-unit-input-only',
                settlingPolicy: 'actual-widget-test-pump-and-settle',
                constraintPolicyId: 'ordinary-Native-body-unpaired',
                constraintParameters: {},
              ),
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
      captureId: 'SYNTHETIC-declared-normal-context-contract',
      requests: requests,
    ),
    originalEntries: entries,
    actualManifestSha256: 'd' * 64,
    scenesByVariant: {for (final scene in scenes) scene.reference: scene},
    sources: {
      for (final entry in kDocsVariantRowBodySourcePaths.entries)
        entry.key: _originSource(root, entry.value),
    },
  );
}

DocsSceneBodySource _originSource(Directory root, String path) {
  final bytes = File.fromUri(root.uri.resolve(path)).readAsBytesSync();
  return DocsSceneBodySource(
    repoPath: path,
    sha256: docsSurfaceBytesSha256(bytes),
    bytes: bytes.length,
  );
}

NativeDocsVariantRowBody _input([DocsVariantRowBodyCase? selected]) {
  final bodyCase =
      selected ??
      _book.cases.firstWhere(
        (value) =>
            value.supportsBody &&
            value.originalRequest.descriptor['theme'] == 'light' &&
            value.originalRequest.descriptor['surfaceStyle'] ==
                coui.CoreSurfaceStyleId.defaultId.name,
      );
  return NativeDocsVariantRowBody.create(
    bodyCase: bodyCase,
    scene: bodyCase.originalScene,
  );
}

typedef _Mounted = ({
  NativeDocsVariantRowBody input,
  NativeDocsVariantRowBodyWitness body,
  NativeDocsNormalCaptureHost host,
  NativeDocsNormalCaptureContext context,
});

Future<void> _withProfileView(
  WidgetTester tester,
  Future<void> Function() operation,
) async {
  final originalSize = tester.view.physicalSize;
  final originalDpr = tester.view.devicePixelRatio;
  try {
    tester.view
      ..physicalSize = Size(
        _kProfile.logicalWidth * _kProfile.devicePixelRatio,
        _kProfile.logicalHeight * _kProfile.devicePixelRatio,
      )
      ..devicePixelRatio = _kProfile.devicePixelRatio;
    await operation();
  } finally {
    try {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    } finally {
      tester.view
        ..physicalSize = originalSize
        ..devicePixelRatio = originalDpr;
      await tester.pump();
      expect(tester.view.physicalSize, originalSize);
      expect(tester.view.devicePixelRatio, originalDpr);
    }
  }
}

Future<List<_Mounted>> _mount(
  WidgetTester tester,
  List<NativeDocsVariantRowBody> inputs, {
  TextScaler? ambientScaler,
}) async {
  final hosts = [
    for (final input in inputs)
      NativeDocsNormalCaptureHost(
        profile: _kProfile,
        child: captureHost(child: input.stage),
      ),
  ];
  coui.Widget content = Column(
    mainAxisSize: MainAxisSize.min,
    children: hosts,
  );
  if (ambientScaler != null) {
    content = MediaQuery(
      data: MediaQueryData(textScaler: ambientScaler),
      child: content,
    );
  }
  final descriptor = inputs.first.bodyCase.originalRequest.descriptor;
  await tester.pumpWidget(
    captureLocalizations(
      child: buildTestApp(
        content,
        theme: coui.ThemeData.fromCore(
          descriptor['theme'] == 'dark'
              ? coui.CoreThemePresets.dark
              : coui.CoreThemePresets.light,
        ),
        surfaceStyle: coui.CoreSurfaceStyleId.values.byName(
          descriptor['surfaceStyle']! as String,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return [
    for (var index = 0; index < inputs.length; index++)
      _bind(tester, inputs[index], hosts[index]),
  ];
}

_Mounted _bind(
  WidgetTester tester,
  NativeDocsVariantRowBody input,
  NativeDocsNormalCaptureHost host,
) {
  final body = input.bind(
    stageElement: tester.element(find.byWidget(input.stage)),
  );
  return (
    input: input,
    body: body,
    host: host,
    context: NativeDocsNormalCaptureContext.bind(
      host: host,
      hostElement: tester.element(find.byWidget(host)),
      body: body,
    ),
  );
}

NativeDocsVariantRowSurfaceCaptureRead _selectedSource(_Mounted mounted) =>
    NativeDocsVariantRowSurfaceCaptureRead.read(
      body: mounted.body,
      actualPhase: 'actual-Native-normal-context-contract',
    );

Matcher _state(String message) => throwsA(
  isA<StateError>().having((error) => error.message, 'message', message),
);

void main() {
  test('separate eight-input namespace never loosens the original seven', () {
    final values = <String, String>{
      'PARITY_VARIANT_CONTEXT_MANIFEST': '/manifest.json',
      'PARITY_VARIANT_CONTEXT_MANIFEST_SHA256': 'a' * 64,
      'PARITY_VARIANT_CONTEXT_BOOK': '/book.json',
      'PARITY_VARIANT_CONTEXT_BOOK_SHA256': 'b' * 64,
      'PARITY_VARIANT_CONTEXT_SOURCE_HEAD': 'c' * 40,
      'PARITY_VARIANT_CONTEXT_SOURCE_TREE': 'd' * 40,
      'PARITY_VARIANT_CONTEXT_OUT': '/fresh',
      'PARITY_VARIANT_CONTEXT_PROFILE': DocsNormalCaptureProfile.profileName,
    };
    expect(
      () => context_producer.requireNativeVariantContextEnvironment({}),
      throwsFormatException,
    );
    for (final name in values.keys) {
      final incomplete = Map<String, String>.of(values)..remove(name);
      expect(
        () => context_producer.requireNativeVariantContextEnvironment(
          incomplete,
        ),
        throwsFormatException,
      );
    }
    final parsed = context_producer.requireNativeVariantContextEnvironment(
      values,
    );
    expect(parsed, values);
    expect(parsed.clear, throwsUnsupportedError);
    expect(
      () => context_producer.requireNativeVariantContextEnvironment({
        ...values,
        'PARITY_VARIANT_CONTEXT_EXTRA': 'not-a-mode',
      }),
      throwsFormatException,
    );
    expect(
      () => context_producer.requireNativeVariantContextEnvironment({
        ...values,
        'PARITY_VARIANT_CONTEXT_PROFILE': 'unknown',
      }),
      throwsFormatException,
    );
    final original = <String, String>{
      for (final entry in values.entries)
        if (!entry.key.endsWith('_PROFILE'))
          entry.key.replaceFirst('_CONTEXT_', '_SURFACE_'): entry.value,
    };
    expect(
      surface_producer.requireNativeVariantSurfaceEnvironment(original),
      original,
    );
    expect(
      () => surface_producer.requireNativeVariantSurfaceEnvironment({
        ...original,
        'PARITY_VARIANT_SURFACE_PROFILE': DocsNormalCaptureProfile.profileName,
      }),
      throwsFormatException,
    );
    values['PARITY_VARIANT_CONTEXT_OUT'] = '/changed';
    expect(parsed['PARITY_VARIANT_CONTEXT_OUT'], '/fresh');
  });

  testWidgets('whole supported family consumes real normal context once', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      final completed = <String>{};
      for (final bodyCase in _book.cases) {
        expect(
          DocsNormalCaptureProfile.fromRequest(bodyCase.originalRequest),
          same(_kProfile),
        );
        if (!bodyCase.supportsBody) {
          expect(bodyCase.unsupportedReason, isNotNull);
          continue;
        }
        final input = _input(bodyCase);
        final mounted = (await _mount(tester, [input])).single;
        final read = _selectedSource(mounted);
        final historical = jsonEncode(read.sourceRecord.toJson());
        expect(mounted.context.retainedReceipt, isNull);
        final packet = read.readContext(
          checkpoint: _kCheckpoint,
          normalContext: mounted.context,
        );
        final receipt = mounted.context.retainedReceipt!
          ..requireFor(
            request: bodyCase.originalRequest,
            sourceRecord: read.sourceRecord,
            bodyCaseValueSha256: bodyCase.caseSha256,
          );
        final wire = receipt.toJson();
        final consumed = wire['consumed']! as Map;
        expect(consumed.keys.toSet(), {
          'host',
          'view',
          'stage',
          'roles',
          'locale',
          'direction',
          'textScaling',
        });
        final stage = consumed['stage']! as Map;
        final incoming = stage['incomingConstraints']! as Map;
        expect(incoming['maxHeight'], {'kind': 'unbounded'});
        expect(
          double.parse(
            (incoming['maxWidth']! as Map)['valueDecimal']! as String,
          ),
          _kProfile.logicalWidth,
        );
        expect((consumed['locale']! as Map)['usedParagraph'], 'en-US');
        expect((consumed['direction']! as Map)['usedParagraph'], 'ltr');
        expect((consumed['roles']! as Map).keys.toSet(), {
          'geometry',
          'paint',
          'text',
        });
        expect(packet.sourceRecord, same(read.sourceRecord));
        expect(jsonEncode(packet.sourceRecord.toJson()), historical);
        expect(packet.sourceRecord.observation.fields, hasLength(17));
        expect(packet.sourceRecord.observation.localEvidence.frameId, isNull);
        expect(
          packet.sourceRecord.observation.localEvidence.sourceProofId,
          isNull,
        );
        expect(packet.audit.toJson()['sourceAuthenticated'], false);
        expect(packet.audit.toJson()['pairEligible'], false);
        expect(input.sceneFactoryCalls, 1);
        final cached = read.readContext(
          checkpoint: _kCheckpoint,
          normalContext: mounted.context,
        );
        expect(cached.sourceRecord, same(packet.sourceRecord));
        expect(cached.audit, same(packet.audit));
        mounted.context.requireCurrent();
        completed.add(bodyCase.key);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(mounted.body.stageElement.mounted, false);
        expect(mounted.body.returnElement.mounted, false);
        expect(jsonEncode(read.sourceRecord.toJson()), historical);
      }
      expect(
        completed,
        _book.cases.where((c) => c.supportsBody).map((c) => c.key).toSet(),
      );
    });
  });

  testWidgets('shadowed profile data cannot qualify from matching view size', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      final input = _input();
      final host = NativeDocsNormalCaptureHost(
        profile: _kProfile,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: captureHost(child: input.stage),
        ),
      );
      await tester.pumpWidget(
        captureLocalizations(
          child: buildTestApp(host),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final body = input.bind(
        stageElement: tester.element(find.byWidget(input.stage)),
      )..requireCurrent();
      final source = NativeDocsVariantRowSurfaceCaptureRead.read(
        body: body,
        actualPhase: 'actual-shadowed-MediaQuery-source',
      )..requireFor(body);
      expect(source.sourceRecord.readEvent, isNotNull);
      expect(
        () => NativeDocsNormalCaptureContext.bind(
          host: host,
          hostElement: tester.element(find.byWidget(host)),
          body: body,
        ),
        _state('DOCS_NORMAL_CONTEXT_PROFILE_NOT_CONSUMED'),
      );
      source.requireFor(body);
      expect(input.sceneFactoryCalls, 1);
    });
  });

  testWidgets('equal healthy foreign owners cannot lend a context receipt', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      final mounted = await _mount(tester, [_input(), _input()]);
      final first = _selectedSource(mounted.first);
      final foreign = _selectedSource(mounted.last);
      for (var index = 0; index < mounted.length; index++) {
        (index == 0 ? first : foreign)
          ..readContext(
            checkpoint: _kCheckpoint,
            normalContext: mounted[index].context,
          )
          ..requireFor(mounted[index].body);
        mounted[index].context.requireCurrent();
      }
      expect(
        first.sourceRecord.readEvent!['fieldValues'],
        foreign.sourceRecord.readEvent!['fieldValues'],
      );
      final receipt = mounted.first.context.retainedReceipt!;
      final history = jsonEncode(receipt.toJson());
      expect(
        () => mounted.first.context.requireFor(
          actualBody: mounted.last.body,
          selectedRead: foreign.selectedRead,
        ),
        _state('DOCS_NORMAL_CONTEXT_FOREIGN_OWNER'),
      );
      expect(
        () => receipt.requireFor(
          request: mounted.first.input.bodyCase.originalRequest,
          sourceRecord: foreign.sourceRecord,
          bodyCaseValueSha256: mounted.first.input.bodyCase.caseSha256,
        ),
        _state('DOCS_NORMAL_CONTEXT_FOREIGN_ACQUISITION'),
      );
      final equalRequest = DocsSurfaceCaptureRequest.fromJson(
        mounted.first.input.bodyCase.originalRequest.toJson(),
      );
      expect(
        () => receipt.requireFor(
          request: equalRequest,
          sourceRecord: first.sourceRecord,
          bodyCaseValueSha256: mounted.first.input.bodyCase.caseSha256,
        ),
        _state('DOCS_NORMAL_CONTEXT_FOREIGN_ACQUISITION'),
      );
      expect(jsonEncode(receipt.toJson()), history);
      first.requireFor(mounted.first.body);
      foreign.requireFor(mounted.last.body);
    });
  });

  testWidgets('actual ambient mutation retains the earliest body guard', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      final input = _input();
      var media = MediaQueryData.fromView(tester.view);
      final original = media;
      late StateSetter update;
      final content = captureHost(child: input.stage);
      final host = NativeDocsNormalCaptureHost(
        profile: _kProfile,
        child: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return MediaQuery(data: media, child: content);
          },
        ),
      );
      await tester.pumpWidget(
        captureLocalizations(
          child: buildTestApp(host),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final mounted = _bind(tester, input, host);
      final read = _selectedSource(mounted)..requireFor(mounted.body);
      final history = jsonEncode(read.sourceRecord.toJson());
      mounted.context.requireCurrent();
      update(() {
        media = media.copyWith(size: const Size(799, 1200));
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // This normal inherited update rebuilt a retained body declaration.
      // The earlier body guard rejects; this is not context-only detection.
      expect(
        mounted.body.requireCurrent,
        _state('DOCS_VARIANT_ROW_BODY_CHANGED'),
      );
      expect(
        () => read.selectedRead.requireFor(
          read.selectedRead.surface,
          input.bodyCase.originalRequest,
        ),
        _state('DOCS_VARIANT_ROW_BODY_CHANGED'),
      );
      late final NativeDocsVariantRowSurfaceContextFailure failure;
      try {
        read.readContext(
          checkpoint: _kCheckpoint,
          normalContext: mounted.context,
        );
        fail('A changed actual ambient size must reject the receipt.');
      } on NativeDocsVariantRowSurfaceContextFailure catch (error) {
        failure = error;
      }
      expect(
        failure.cause,
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'DOCS_VARIANT_ROW_BODY_CHANGED',
        ),
      );
      expect(jsonEncode(failure.packet.sourceRecord.toJson()), history);
      expect(
        failure.packet.audit.toJson()['contextAvailability'],
        'unavailable',
      );
      expect(mounted.context.retainedReceipt, isNull);
      update(() {
        media = original;
      });
      await tester.pumpAndSettle();
      expect(
        () => read.readContext(
          checkpoint: _kCheckpoint,
          normalContext: mounted.context,
        ),
        throwsA(same(failure)),
      );
      expect(jsonEncode(read.sourceRecord.toJson()), history);
      expect(input.sceneFactoryCalls, 1);
    });
  });

  testWidgets('actual nonunit scaler remains explicit and text-unproved', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      final mounted = (await _mount(tester, [
        _input(),
      ], ambientScaler: const TextScaler.linear(1.25))).single;
      final read = _selectedSource(mounted)
        ..readContext(
          checkpoint: _kCheckpoint,
          normalContext: mounted.context,
        );
      final textFields = {
        PropertyField.fontFamily,
        PropertyField.fontWeight,
        PropertyField.fontSizePx,
        PropertyField.lineHeightPx,
        PropertyField.letterSpacingPx,
        PropertyField.color,
      };
      for (final field in read.sourceRecord.observation.fields) {
        if (textFields.contains(field.field)) {
          expect(field, isA<DocsUnprovedField>());
        }
      }
      final receipt = mounted.context.retainedReceipt!.toJson();
      final scaling = (receipt['consumed']! as Map)['textScaling']! as Map;
      expect(
        (scaling['usedParagraph']! as Map)['publicNoScalingConstant'],
        false,
      );
      expect(receipt['textScaleEquivalenceProved'], false);
      expect(mounted.input.sceneFactoryCalls, 1);
    });
  });

  testWidgets(
    'generic missing locale stays null, explicit profile rejects it',
    (
      tester,
    ) async {
      await _withProfileView(tester, () async {
        final input = _input();
        final host = NativeDocsNormalCaptureHost(
          profile: _kProfile,
          child: captureHost(child: input.stage),
        );
        await tester.pumpWidget(buildTestApp(host));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final body = input.bind(
          stageElement: tester.element(find.byWidget(input.stage)),
        );
        final row = body.read(checkpoint: _kCheckpoint).toJson();
        final event = row['bodyReadEvent']! as Map;
        final facts = event['bodyFacts']! as Map;
        expect((facts['context']! as Map)['locale'], isNull);
        expect(
          () => NativeDocsNormalCaptureContext.bind(
            host: host,
            hostElement: tester.element(find.byWidget(host)),
            body: body,
          ),
          _state('DOCS_NORMAL_CONTEXT_PROFILE_NOT_CONSUMED'),
        );
        body.requireCurrent();
      });
    },
  );

  testWidgets('real unmount preserves receipt and rejects cached currentness', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      final mounted = (await _mount(tester, [_input()])).single;
      final read = _selectedSource(mounted)
        ..readContext(
          checkpoint: _kCheckpoint,
          normalContext: mounted.context,
        );
      final receipt = mounted.context.retainedReceipt!;
      final history = jsonEncode(receipt.toJson());
      final sourceHistory = jsonEncode(read.sourceRecord.toJson());
      final consumed = receipt.toJson()['consumed']! as Map;
      (consumed['host']! as Map).clear();
      expect(jsonEncode(receipt.toJson()), history);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(mounted.body.stageElement.mounted, false);
      expect(mounted.body.returnElement.mounted, false);
      expect(
        mounted.context.requireCurrent,
        _state('DOCS_VARIANT_ROW_BODY_DECLARATION_CHANGED'),
      );
      expect(jsonEncode(mounted.context.retainedReceipt!.toJson()), history);
      expect(jsonEncode(read.sourceRecord.toJson()), sourceHistory);
      expect(mounted.input.sceneFactoryCalls, 1);
    });
  });

  testWidgets('actual view mutation cannot relabel the completed source', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      final mounted = (await _mount(tester, [_input()])).single;
      final read = _selectedSource(mounted)..requireFor(mounted.body);
      final history = jsonEncode(read.sourceRecord.toJson());
      mounted.context.requireCurrent();
      tester.view.devicePixelRatio = 2;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.view.devicePixelRatio, 2);
      late final NativeDocsVariantRowSurfaceContextFailure failure;
      try {
        read.readContext(
          checkpoint: _kCheckpoint,
          normalContext: mounted.context,
        );
        fail('The actual changed view must not qualify the original read.');
      } on NativeDocsVariantRowSurfaceContextFailure catch (error) {
        failure = error;
      }
      expect(
        failure.cause,
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'DOCS_VARIANT_ROW_BODY_CHANGED',
        ),
      );
      expect(jsonEncode(failure.packet.sourceRecord.toJson()), history);
      expect(
        failure.packet.audit.toJson()['contextAvailability'],
        'unavailable',
      );
      expect(mounted.input.sceneFactoryCalls, 1);
    });
  });

  testWidgets(
    'normal GlobalKey reparent preserves history and rejects staleness',
    (
      tester,
    ) async {
      await _withProfileView(tester, () async {
        final input = _input();
        final host = NativeDocsNormalCaptureHost(
          profile: _kProfile,
          child: captureHost(child: input.stage),
        );
        final held = coui.KeyedSubtree(key: coui.GlobalKey(), child: host);
        late StateSetter update;
        var moved = false;
        await tester.pumpWidget(
          captureLocalizations(
            child: buildTestApp(
              StatefulBuilder(
                builder: (context, setState) {
                  update = setState;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      coui.Padding(
                        key: const coui.ValueKey('first-seat'),
                        padding: coui.EdgeInsets.zero,
                        child: moved ? const SizedBox.shrink() : held,
                      ),
                      coui.Padding(
                        key: const coui.ValueKey('second-seat'),
                        padding: coui.EdgeInsets.zero,
                        child: moved ? held : const SizedBox.shrink(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final mounted = _bind(tester, input, host);
        final originalHost = tester.element(find.byWidget(host));
        final originalStage = mounted.body.stageElement;
        final read = _selectedSource(mounted)
          ..readContext(
            checkpoint: _kCheckpoint,
            normalContext: mounted.context,
          );
        final sourceHistory = jsonEncode(read.sourceRecord.toJson());
        final receiptHistory = jsonEncode(
          mounted.context.retainedReceipt!.toJson(),
        );
        final previousAncestors = <Element>[];
        originalStage.visitAncestorElements((element) {
          previousAncestors.add(element);
          return true;
        });
        update(() {
          moved = true;
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.element(find.byWidget(host)), same(originalHost));
        expect(tester.element(find.byWidget(input.stage)), same(originalStage));
        final actualAncestors = <Element>[];
        originalStage.visitAncestorElements((element) {
          actualAncestors.add(element);
          return true;
        });
        expect(
          actualAncestors.any(
            (ancestor) => !previousAncestors.contains(ancestor),
          ),
          true,
        );
        // A framework rebuild may invalidate an earlier
        // body/sample guard first.
        // This control claims stale-chain rejection.
        // It does not claim context-only detection.
        expect(() => read.requireFor(mounted.body), throwsA(isA<StateError>()));
        expect(jsonEncode(read.sourceRecord.toJson()), sourceHistory);
        expect(
          jsonEncode(mounted.context.retainedReceipt!.toJson()),
          receiptHistory,
        );
        expect(input.sceneFactoryCalls, 1);
      });
    },
  );

  testWidgets(
    'declared normal Text overrides cannot claim the v1 used profile',
    (
      tester,
    ) async {
      await _withProfileView(tester, () async {
        const overrides = [
          (locale: Locale('en', 'US'), direction: TextDirection.rtl),
          (locale: Locale('en', 'GB'), direction: TextDirection.ltr),
        ];
        for (final override in overrides) {
          final original = coui.Text(
            'Actual original text override',
            textDirection: override.direction,
            locale: override.locale,
          );
          final host = NativeDocsNormalCaptureHost(
            profile: _kProfile,
            child: captureHost(child: original),
          );
          await tester.pumpWidget(
            captureLocalizations(
              child: buildTestApp(host),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byWidget(original), findsOneWidget);
          final originalElement = tester.element(find.byWidget(original));
          final actualOwnerFinder = find.descendant(
            of: find.byWidget(original),
            matching: find.byType(RichText),
          );
          expect(actualOwnerFinder, findsOneWidget);
          final actualOwner =
              tester.element(actualOwnerFinder) as RenderObjectElement;
          final paragraph = actualOwner.renderObject as RenderParagraph;
          final declaration = actualOwner.widget as RichText;
          // Genuine normal host and declaration/used consistency
          // are established
          // outside the expected strict-profile rejection.
          expect(Directionality.of(actualOwner), TextDirection.ltr);
          expect(
            Localizations.maybeLocaleOf(actualOwner)?.toLanguageTag(),
            _kProfile.localeTag,
          );
          expect(declaration.textDirection, override.direction);
          expect(declaration.locale, override.locale);
          expect(paragraph.textDirection, override.direction);
          expect(paragraph.locale, override.locale);
          expect(
            () => requireNativeDocsNormalTextProfile(
              profile: _kProfile,
              textOwner: actualOwner,
              paragraph: paragraph,
            ),
            _state('DOCS_NORMAL_CONTEXT_USED_PROFILE_NOT_CONSUMED'),
          );
          expect(tester.widget(find.byWidget(original)), same(original));
          expect(original.textDirection, override.direction);
          expect(original.locale, override.locale);
          // Overlay.initialEntries belongs to one mount. Remove it normally
          // before the next independent input rather than reusing its state.
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(originalElement.mounted, false);
          expect(actualOwner.mounted, false);
          expect(paragraph.attached, false);
        }
      });
    },
  );

  testWidgets('used paragraph mutations retain the already sealed source', (
    tester,
  ) async {
    await _withProfileView(tester, () async {
      for (final channel in ['locale', 'direction']) {
        final mounted = (await _mount(tester, [_input()])).single;
        final read = _selectedSource(mounted)..requireFor(mounted.body);
        mounted.context.requireCurrent();
        final history = jsonEncode(read.sourceRecord.toJson());
        final paragraph = read.selectedRead.surface.text;
        final originalLocale = paragraph.locale;
        final originalDirection = paragraph.textDirection;
        late final NativeDocsVariantRowSurfaceContextFailure failure;
        try {
          if (channel == 'locale') {
            paragraph.locale = const Locale('en', 'GB');
          } else {
            paragraph.textDirection = TextDirection.rtl;
          }
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            channel == 'locale'
                ? paragraph.locale != originalLocale
                : paragraph.textDirection != originalDirection,
            true,
          );
          // The old body and source guards are independently healthy first.
          mounted.body.requireCurrent();
          read.selectedRead.requireFor(
            read.selectedRead.surface,
            mounted.input.bodyCase.originalRequest,
          );
          try {
            read.readContext(
              checkpoint: _kCheckpoint,
              normalContext: mounted.context,
            );
            fail('Actual used/declaration mismatch must reject context.');
          } on NativeDocsVariantRowSurfaceContextFailure catch (error) {
            failure = error;
          }
          expect(
            failure.cause,
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'DOCS_NORMAL_CONTEXT_USED_TEXT_CHANGED',
            ),
          );
          expect(jsonEncode(failure.packet.sourceRecord.toJson()), history);
          expect(
            failure.packet.audit.toJson()['contextAvailability'],
            'unavailable',
          );
          expect(mounted.context.retainedReceipt, isNull);
        } finally {
          paragraph
            ..locale = originalLocale
            ..textDirection = originalDirection;
          await tester.pumpAndSettle();
        }
        read.selectedRead.requireFor(
          read.selectedRead.surface,
          mounted.input.bodyCase.originalRequest,
        );
        expect(
          () => read.readContext(
            checkpoint: _kCheckpoint,
            normalContext: mounted.context,
          ),
          throwsA(same(failure)),
        );
        expect(jsonEncode(read.sourceRecord.toJson()), history);
        expect(mounted.input.sceneFactoryCalls, 1);
        // A new independent original input needs a new normal Overlay mount.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(mounted.body.stageElement.mounted, false);
        expect(mounted.body.returnElement.mounted, false);
        expect(paragraph.attached, false);
      }
    });
  });
}
