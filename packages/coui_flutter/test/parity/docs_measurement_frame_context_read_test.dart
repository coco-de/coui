import 'dart:convert';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/model/docs_measurement_frame.dart';
import '../../../../tool/parity/src/model/docs_measurement_frame_context_request.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/probe_spec.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'docs_measurement_frame.dart';
import 'docs_measurement_frame_context_read.dart';

typedef _Input = ({
  NativeDocsMeasurementFrame frame,
  GlobalKey key,
  DocsMeasurementFrameContextRequest request,
});

// Real Markdown/normal factory; deliberately synthetic input source hashes.
_Input _input({bool dark = false}) {
  final scene = readDocsScenes(
    'button',
  ).firstWhere((s) => s.tag == 'Playground');
  final theme = dark ? ParityTheme.dark : ParityTheme.light;
  final entry = MatrixEntry(
    component: 'button',
    variant: scene.reference,
    theme: theme,
    surfaceStyle: coui.CoreSurfaceStyleId.defaultId,
    tier: ParityTier.t1,
    probes: [
      rootProbeSpec(
        key: 'button-${scene.reference}-${theme.name}-defaultStyle',
        flutterClassName: scene.flutterOwnerType,
      ),
    ],
  );
  final request = DocsSurfaceCaptureRequest(
    captureId: 'SYNTHETIC-original',
    descriptor: entry.toJson(),
    identity: DocsSurfaceIdentity(
      quantityId: DocsCaptureSurface.quantity,
      recipeVersion: 1,
      sceneValueSha256: docsSurfaceBytesSha256(utf8.encode(scene.identity)),
      descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
      sourceHead: 'a' * 40,
      sourceTree: 'b' * 40,
      sharedCaseId: null,
      sharedCaseSha256: null,
    ),
    context: DocsSurfaceContext(
      themeMode: theme.name,
      style: entry.surfaceStyle.name,
      interactionCase: 'original-initial-properties',
      semanticCheckpoint: 'synthetic-input',
      settlingPolicy: 'caller-frame-barrier-unpaired',
      constraintPolicyId: 'platform-documentation-host-unpaired-v1',
      constraintParameters: {},
    ),
    dependencies: {
      for (final field in PropertyField.values)
        field: switch (field) {
          PropertyField.borderColor => {PropertyField.borderWidthPx},
          PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
          _ => <PropertyField>{},
        },
    },
  );
  DocsMeasurementSource source(String symbol) => DocsMeasurementSource(
    repoPath: 'tool/synthetic/$symbol.dart',
    sha256: 'c' * 64,
    symbol: symbol,
  );
  final frames = DocsMeasurementFrameBook(
    originalBook: DocsSurfaceCaptureBook(
      manifestSha256: 'd' * 64,
      captureId: request.captureId,
      requests: [request],
    ),
    originalEntries: [entry],
    actualManifestSha256: 'd' * 64,
    scenesByVariant: {scene.reference: scene},
    recipe: DocsMeasurementFrameRecipe.closedV1(
      widthContractSource: source('width'),
      framePolicySource: source('frame'),
      backdropTokenSource: source('backdrop'),
      platformInputs: {
        for (final platform in ['flutter', 'web'])
          platform: DocsMeasurementPlatformInputs(
            selectionFactory: source('$platform-factory'),
            themeOrigin: source('$platform-theme'),
            localeOrigin: source('$platform-locale'),
            surfaceStyleOrigin: source('$platform-style'),
            backdropResolver: source('$platform-backdrop'),
          ),
      },
    ),
  );
  final companion = DocsMeasurementFrameContextBook(
    frameBook: frames,
    originalEntries: [entry],
    actualManifestSha256: 'd' * 64,
    captureId: 'SYNTHETIC-frame-context',
  );
  final key = GlobalKey();
  return (
    frame: NativeDocsMeasurementFrame.create(
      frameCase: frames.caseFor(entry),
      scene: scene,
      key: key,
    ),
    key: key,
    request: companion.requestFor(entry),
  );
}

final class _Ambient extends StatefulWidget {
  const _Ambient({required this.child, super.key});
  final Widget child;
  @override
  State<_Ambient> createState() => _AmbientState();
}

final class _AmbientState extends State<_Ambient> {
  double dpr = 1.25;
  void changeDpr(double value) => setState(() => dpr = value);
  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(devicePixelRatio: dpr),
    child: widget.child,
  );
}

Future<List<NativeDocsMeasurementFrameWitness>> _mount(
  WidgetTester tester,
  List<_Input> inputs, {
  bool dark = false,
  GlobalKey<_AmbientState>? ambientKey,
}) async {
  final originalSize = tester.view.physicalSize;
  final dpr = tester.view.devicePixelRatio;
  expect(originalSize.width / dpr, 800);
  tester.view.physicalSize = Size(originalSize.width, 1200 * dpr);
  addTearDown(() => tester.view.physicalSize = originalSize);
  final child = Column(
    mainAxisSize: MainAxisSize.min,
    children: [for (final input in inputs) input.frame.widget],
  );
  await tester.pumpWidget(
    buildTestApp(
      ambientKey == null ? child : _Ambient(key: ambientKey, child: child),
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return [
    for (final input in inputs)
      input.frame.bind(hostElement: input.key.currentContext! as Element),
  ];
}

NativeDocsMeasurementFrameContextRead _read(
  _Input input,
  NativeDocsMeasurementFrameWitness witness,
) => NativeDocsMeasurementFrameContextRead.read(
  request: input.request,
  witness: witness,
  actualPhase: 'actual-widget-fixture-after-pumpAndSettle',
);

String? _stateCode(void Function() read) {
  try {
    read();
  } on Object catch (error) {
    if (error is! StateError) rethrow;
    return error.message;
  }
  return null;
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('normal frame assembles actual selected context, dark=$dark', (
      tester,
    ) async {
      final input = _input(dark: dark);
      final witness = (await _mount(tester, [input], dark: dark)).single;
      final viewSize = tester.view.physicalSize;
      final dpr = tester.view.devicePixelRatio;
      final read = _read(input, witness)..requireFor(witness);
      expect(read.surface.componentElement, same(witness.returnElement));
      expect(read.surface.button, same(input.frame.originalReturn));
      expect(input.frame.normalFactoryCalls, 1);
      expect(read.record.sourceRecord.readEvent, isNotNull);
      expect(read.sample.values.length + read.sample.unproved.length, 17);
      final audit = DocsSurfaceContextAuditRow.fromJson(
        read.record.audit.toJson(),
        request: input.request.surfaceRequest,
        sourceRecord: read.record.sourceRecord,
      ).toJson();
      expect(audit['fields'], hasLength(17));
      expect(audit['sourceReadStatus'], 'sampled');
      expect(audit['contextAvailability'], 'available');
      expect(audit['sourceAuthenticated'], false);
      expect(audit['pairEligible'], false);
      expect(
        read.record.sourceRecord.observation.localEvidence.frameId,
        isNull,
      );
      expect(
        read.record.sourceRecord.observation.localEvidence.sourceProofId,
        isNull,
      );
      expect(tester.view.devicePixelRatio, dpr);
      expect(tester.view.physicalSize, viewSize);
      read.requireCurrent();
    });
  }

  testWidgets('foreign current mounted frame cannot consume a retained read', (
    tester,
  ) async {
    final original = _input();
    final foreign = _input();
    final witnesses = await _mount(tester, [original, foreign]);
    final read = _read(original, witnesses.first)..requireCurrent();
    final other = _read(foreign, witnesses.last)..requireCurrent();
    witnesses.first.requireCurrent();
    witnesses.last.requireCurrent();
    other.requireCurrent();
    expect(
      witnesses.first.returnElement,
      isNot(same(witnesses.last.returnElement)),
    );
    // Establish equal public values without treating them as owner identity.
    expect(read.surface.button.variant, other.surface.button.variant);
    expect(read.surface.button.size, other.surface.button.size);
    expect(
      (read.surface.button.child as coui.Text).data,
      (other.surface.button.child as coui.Text).data,
    );
    expect(read.surface.geometry.size, other.surface.geometry.size);
    expect(
      _stateCode(() => read.requireFor(witnesses.last)),
      'DOCS_FRAME_CONTEXT_FOREIGN_WITNESS',
    );
    expect(
      _stateCode(() => read.context.requireFor(other.sample)),
      'DOCS_CAPTURE_CONTEXT_FOREIGN_SAMPLE',
    );
    expect(original.frame.normalFactoryCalls, 1);
    expect(foreign.frame.normalFactoryCalls, 1);
  });

  testWidgets(
    'actual consumed padding change rejects without rewriting past read',
    (tester) async {
      final input = _input();
      final read = _read(input, (await _mount(tester, [input])).single)
        ..requireCurrent();
      final oldRecord = jsonEncode(read.record.sourceRecord.toJson());
      final padding = read.padding.renderPadding;
      final before = padding.padding.resolve(read.padding.textDirection);
      expect(before.bottom, greaterThan(1));
      padding.padding = EdgeInsets.fromLTRB(
        before.left,
        before.top + 1,
        before.right,
        before.bottom - 1,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      read.surface.requireCurrent();
      expect(
        padding.padding.resolve(read.padding.textDirection),
        isNot(before),
      );
      // The consumed render value now differs from its mounted declaration.
      expect(
        _stateCode(read.requireCurrent),
        'DOCS_CAPTURE_PADDING_RENDER_VALUE_CHANGED',
      );
      expect(jsonEncode(read.record.sourceRecord.toJson()), oldRecord);
    },
  );

  testWidgets('real ambient context change records the actual '
      'rejection origin', (
    tester,
  ) async {
    final input = _input();
    final key = GlobalKey<_AmbientState>();
    final witness = (await _mount(tester, [input], ambientKey: key)).single;
    final read = _read(input, witness)..requireCurrent();
    final physicalDpr = tester.view.devicePixelRatio;
    final physicalSize = tester.view.physicalSize;
    key.currentState!.changeDpr(3.125);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(MediaQuery.of(witness.returnElement).devicePixelRatio, 3.125);
    final sourceCode = _stateCode(() {
      witness.requireCurrent();
      read.sample.requireCurrent();
    });
    final code = _stateCode(read.requireCurrent);
    expect(code, sourceCode ?? 'DOCS_CAPTURE_CONTEXT_CHANGED');
    expect(code, isNotNull);
    final origin = sourceCode == null ? 'context' : 'upstream-owner/sample';
    debugPrint('FRAME_CONTEXT_MUTATION origin=$origin code=$code');
    expect(tester.view.devicePixelRatio, physicalDpr);
    expect(tester.view.physicalSize, physicalSize);
    expect(input.frame.normalFactoryCalls, 1);
  });
}
