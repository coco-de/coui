import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/flutter_stage.dart'
    show FlutterDocsSizeSpec;
import 'package:docs_core/internal/preview/native_docs_tag.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart'
    show
        RenderConstrainedBox,
        RenderDecoratedBox,
        RenderPadding,
        RenderProxyBox;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';

import '../../../../packages/coui_flutter/test/parity/docs_button_consumed_surface.dart';
import '../../../../packages/coui_flutter/test/parity/docs_original_button_role_surface.dart';
import '../../../../packages/coui_flutter/test/parity/native_live_source_root_actor.dart';
import '../../../../packages/coui_flutter/test/parity/native_original_role_authored_case_input.dart';
import '../../../../tool/parity/src/assets/local_icons.dart';
import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_authored_button_declaration.dart';
import '../../../../tool/parity/src/model/docs_native_source_origin_projection.dart';
import '../../../../tool/parity/src/model/docs_original_button_role_capture.dart';
import '../../../../tool/parity/src/model/docs_original_role_authored_case.dart';
import '../../../../tool/parity/src/model/docs_original_role_source_origin_group.dart';
import '../../../../tool/parity/src/model/docs_scene_frame_context.dart';
import '../../../../tool/parity/src/model/docs_source_origin_projection.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/docs_live_source_run.dart';
import '../../../../tool/parity/src/source/docs_original_button_role.dart';
import '../../../../tool/parity/src/source/docs_original_button_role_registry.dart';
import '../../../../tool/parity/src/source/docs_original_native_variant_row.dart';
import '../../../../tool/parity/src/source/docs_original_role_source_origin_control.dart';
import 'docs_scene_frame_raster.dart';

// Separate opt-in field-status output. No default PNG producer is changed.
const _casesPath = String.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_CASES',
);
const _outPath = String.fromEnvironment('COUI_DOCS_ORIGINAL_BUTTON_ROLE_OUT');
const _captureLiveOrigin = bool.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_SOURCE_ORIGIN',
);
const _rootConfigPath = String.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_ROOT_CONFIG',
);
const _rootConfigSha = String.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_ROOT_CONFIG_SHA256',
);
const _manifestPath = String.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_MANIFEST',
);
const _manifestSha = String.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_MANIFEST_SHA256',
);
const _authoredCaseBookPath = String.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_AUTHORED_CASE_BOOK',
);
const DocsSceneFrameContextProfile _profile =
    DocsSceneFrameContextProfile.originalNormalSixSceneV1;

// Exact normal asset validation/loading reused from the existing frame fixture.
// No fallback face, synthetic test font, style or family is selected by pixels.
const _normalDocsFonts = <String, List<({String asset, int weight})>>{
  'Pretendard': [
    (asset: 'fonts/Pretendard-Thin.otf', weight: 100),
    (asset: 'fonts/Pretendard-ExtraLight.otf', weight: 200),
    (asset: 'fonts/Pretendard-Light.otf', weight: 300),
    (asset: 'fonts/Pretendard-Regular.otf', weight: 400),
    (asset: 'fonts/Pretendard-Medium.otf', weight: 500),
    (asset: 'fonts/Pretendard-SemiBold.otf', weight: 600),
    (asset: 'fonts/Pretendard-Bold.otf', weight: 700),
    (asset: 'fonts/Pretendard-ExtraBold.otf', weight: 800),
    (asset: 'fonts/Pretendard-Black.otf', weight: 900),
  ],
  'packages/coui_flutter/GeistSans': [
    (
      asset: 'packages/coui_flutter/lib/fonts/Geist-Regular.otf',
      weight: 400,
    ),
    (
      asset: 'packages/coui_flutter/lib/fonts/Geist-Medium.otf',
      weight: 500,
    ),
    (
      asset: 'packages/coui_flutter/lib/fonts/Geist-SemiBold.otf',
      weight: 600,
    ),
    (
      asset: 'packages/coui_flutter/lib/fonts/Geist-Bold.otf',
      weight: 700,
    ),
  ],
  'packages/coui_flutter/GeistMono': [
    (
      asset: 'packages/coui_flutter/lib/fonts/GeistMono-Regular.otf',
      weight: 400,
    ),
    (
      asset: 'packages/coui_flutter/lib/fonts/GeistMono-Medium.otf',
      weight: 500,
    ),
    (
      asset: 'packages/coui_flutter/lib/fonts/GeistMono-SemiBold.otf',
      weight: 600,
    ),
    (
      asset: 'packages/coui_flutter/lib/fonts/GeistMono-Bold.otf',
      weight: 700,
    ),
  ],
};

typedef _NormalDocsFontReadiness = ({
  List<Map<String, Object?>> sourceFaces,
  List<Map<String, Object?>> aliases,
});

Future<_NormalDocsFontReadiness> _loadNormalDocsFonts() async {
  final manifest =
      jsonDecode(
            await rootBundle.loadString('FontManifest.json'),
          )
          as List<Object?>;
  final loaders = <FontLoader>[];
  final readiness = <Map<String, Object?>>[];
  final aliases = <Map<String, Object?>>[];
  // Match the normal mono fallback's exact faces under its logical family.
  // TestFontManager can otherwise resolve that primary to a synthetic font.
  final monoAlias = FontLoader(coui.CoreFontFamily.mono);
  for (final entry in _normalDocsFonts.entries) {
    final family = entry.key;
    final declared = manifest
        .cast<Map<String, Object?>>()
        .where(
          (row) => row['family'] == family,
        )
        .toList(growable: false);
    expect(declared, hasLength(1), reason: 'Original normal family: $family');
    final faces = (declared.single['fonts']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(
      faces.map(
        (face) => (
          asset: face['asset']! as String,
          weight: face['weight']! as int,
        ),
      ),
      unorderedEquals(entry.value),
      reason: 'Exact original normal assets and weights: $family',
    );
    final loader = FontLoader(family);
    for (final face in entry.value) {
      final bundled = await rootBundle.load(face.asset);
      final bundledBytes = bundled.buffer.asUint8List(
        bundled.offsetInBytes,
        bundled.lengthInBytes,
      );
      final sourcePath = family == 'Pretendard'
          ? face.asset
          : '../../${face.asset}';
      final sourceBytes = await File(sourcePath).readAsBytes();
      expect(
        listEquals(bundledBytes, sourceBytes),
        true,
        reason:
            'Bundled face must equal its normal declared source: '
            '${face.asset}',
      );
      loader.addFont(Future.value(bundled));
      if (family == coui.kCoreMonoFontFallback.first) {
        monoAlias.addFont(Future.value(bundled));
        aliases.add({
          'family': coui.CoreFontFamily.mono,
          'sourceFamily': family,
          'asset': face.asset,
          'weight': face.weight,
          'bytes': bundledBytes.length,
        });
      }
      readiness.add({
        'family': family,
        'asset': face.asset,
        'weight': face.weight,
        'bytes': bundledBytes.length,
      });
    }
    loaders.add(loader);
  }
  // Preserve17 distinct declared faces; the four aliases reuse those bytes.
  expect(readiness, hasLength(17));
  expect(readiness.map((face) => face['asset']).toSet(), hasLength(17));
  expect(aliases, hasLength(4));
  loaders.add(monoAlias);
  // Validate every asset first, then finish all engine loads before mounting.
  for (final loader in loaders) {
    await loader.load();
  }
  return (
    sourceFaces: List<Map<String, Object?>>.unmodifiable(readiness),
    aliases: List<Map<String, Object?>>.unmodifiable(aliases),
  );
}

Map<String, Object?> _loadNormalDocsIcons() {
  final bytes = loadVendoredLucideCollectionBytes(
    repoRoot: findRepoRoot().path,
  );
  final digest = docsSurfaceBytesSha256(bytes);
  expect(digest, kVendoredLucideCollectionSha256);
  final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  expect(json['prefix'], 'lucide');
  final collection = coui.IconifyJson.fromJson(json);
  final resolved = <String, coui.IconSvgData>{};
  // Validate every original name/alias before registering any missing icon.
  for (final name in collection.names) {
    resolved['lucide:$name'] =
        collection.resolve(name) ??
        (throw StateError('The original Lucide name cannot resolve: $name'));
  }
  expect(resolved, isNotEmpty);
  final resolver = coui.IconResolver.instance;
  var registered = 0;
  for (final entry in resolved.entries) {
    final previous = resolver.get(entry.key);
    if (previous == null) {
      resolver.register(entry.key, entry.value);
      expect(resolver.get(entry.key), same(entry.value));
      registered++;
    } else {
      // Bundled and previously resolved data retain their exact identities.
      expect(resolver.get(entry.key), same(previous));
    }
  }
  return Map<String, Object?>.unmodifiable({
    'asset': kVendoredLucideCollectionRelativePath,
    'sha256': digest,
    'bytes': bytes.length,
    'prefix': 'lucide',
    'resolvedNamesAndAliases': resolved.length,
    'registeredMissing': registered,
    'preservedExisting': resolved.length - registered,
  });
}

DocsOriginalButtonRoleCase _unitCase(
  String tag, {
  bool dark = false,
  String variantName = 'primary',
  coui.CoreSurfaceStyleId style = coui.CoreSurfaceStyleId.defaultId,
}) {
  final scene = readDocsScenes('button').singleWhere(
    (scene) =>
        scene.tag == tag &&
        (tag != 'Card' || scene.attributes['title'] == 'rectangle') &&
        (tag != 'VariantRow' ||
            scene.reference ==
                kOriginalButtonVariantRowReferences[variantName]),
  );
  final theme = dark ? ParityTheme.dark : ParityTheme.light;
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
  return DocsOriginalButtonRoleCase(
    scene: scene,
    originalRequest: DocsSurfaceCaptureRequest(
      captureId: 'SYNTHETIC-original-Native-role-caller',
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
        themeMode: theme.name,
        style: style.name,
        interactionCase: 'original-initial-props',
        semanticCheckpoint: 'synthetic-unit-input-only',
        settlingPolicy: 'normal-renderer-finite-readiness-v1',
        constraintPolicyId: 'declared-original-six-scene-context-unpaired-v1',
        constraintParameters: _profile.toJson(),
      ),
      dependencies: {
        for (final field in PropertyField.values)
          field: switch (field) {
            PropertyField.borderColor => {PropertyField.borderWidthPx},
            PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
            _ => <PropertyField>{},
          },
      },
    ),
  );
}

DocsTag _tag(DocsOriginalButtonRoleCase roleCase) => DocsTag(
  name: roleCase.scene.tag,
  attributes: roleCase.scene.nativeCardAttributes ?? roleCase.scene.attributes,
  innerMarkdown: roleCase.scene.nativeCardBody,
);

Future<Map<String, Object?>> _restoreView(
  WidgetTester tester,
  widgets.Size physicalSize,
  double dpr,
) async {
  Object? primary;
  StackTrace? primaryStack;
  void retain(Object error, StackTrace stack) {
    primary ??= error;
    primaryStack ??= stack;
  }

  try {
    await tester.pumpWidget(const widgets.SizedBox.shrink());
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );
    final error = tester.takeException();
    if (error != null) throw StateError('Normal role unmount failed: $error');
  } on Object catch (error, stack) {
    retain(error, stack);
  }
  try {
    tester.view.physicalSize = physicalSize;
  } on Object catch (error, stack) {
    retain(error, stack);
  }
  try {
    tester.view.devicePixelRatio = dpr;
  } on Object catch (error, stack) {
    retain(error, stack);
  }
  try {
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );
    final error = tester.takeException();
    if (error != null) {
      throw StateError('Native role view restore failed: $error');
    }
    if (tester.view.physicalSize != physicalSize ||
        tester.view.devicePixelRatio != dpr) {
      throw StateError(
        'Incoming observable Native role view was not restored.',
      );
    }
  } on Object catch (error, stack) {
    retain(error, stack);
  }
  if (primary != null) Error.throwWithStackTrace(primary!, primaryStack!);
  return {
    'physicalSize': {
      'width': physicalSize.width,
      'height': physicalSize.height,
    },
    'devicePixelRatio': dpr,
    'incomingObservableViewRestored': true,
    'hiddenOverrideIdentityProved': false,
    'fontRegistryRestorationClaimed': false,
  };
}

final class _Mount {
  _Mount(
    this.tester,
    this.frame,
    this.incomingSize,
    this.incomingDpr,
    this.origin,
  );
  final WidgetTester tester;
  final NativeDocsSceneFrameMount frame;
  final widgets.Size incomingSize;
  final double incomingDpr;
  final _OriginalRoleRoot? origin;
  Map<String, Object?>? _restoration;

  Future<Map<String, Object?>> close() async {
    final held = _restoration;
    if (held != null) return held;
    origin?.controller.close();
    frame.close();
    return _restoration = await _restoreView(tester, incomingSize, incomingDpr);
  }
}

/// The compiled producer retains Root's controller and channel separately from
/// its known frame endpoint. This local authority makes no OS parent claim.
final class _OriginalRoleRoot {
  _OriginalRoleRoot({
    required this.frame,
    required this.declarations,
    required DocsOriginalButtonRoleRegistry registry,
  }) {
    controller = DocsLiveSourceRunController(
      registry: registry,
      runId: '${declarations.first.request.captureId}:original-Native-role',
      registrations: [
        DocsLiveSourceEndpointRegistration(
          endpoint: frame,
          ownedChannel: channel,
        ),
      ],
    );
    enrollment = controller.enrollmentFor(
      endpoint: frame,
      ownedChannel: channel,
    );
    frame.attachOriginalRoleEnrollment(enrollment);
  }

  final NativeDocsSceneFrameMount frame;
  final List<DocsOriginalButtonRoleDeclaration> declarations;
  final Object channel = Object();
  late final DocsLiveSourceRunController controller;
  late final DocsLiveSourceEnrollment enrollment;
  final acceptedSources =
      Map<
        DocsOriginalButtonRoleDeclaration,
        DocsLiveSourceAcceptedSourceBinding
      >.identity();
  final acceptedReads =
      Map<
        DocsOriginalButtonRoleDeclaration,
        DocsLiveSourceAcceptedRead
      >.identity();
  final publishedLiterals =
      Map<DocsOriginalButtonRoleDeclaration, String>.identity();
  final _diagnostics =
      Map<DocsOriginalButtonRoleDeclaration, Map<String, Object?>>.identity();
  final _failures = Map<DocsOriginalButtonRoleDeclaration, Object>.identity();
  bool _groupAttempted = false;
  bool _groupCompleted = false;

  /// Accepts each original role independently, then validates the whole group.
  Map<String, Object?> acceptOrigin({required int slot}) {
    if (_groupAttempted) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_GROUP_ALREADY_ATTEMPTED');
    }
    _groupAttempted = true;
    try {
      for (final declaration in declarations) {
        if (!_diagnostics.containsKey(declaration)) {
          acceptRoleOrigin(declaration, slot: slot);
        }
      }
      requireOriginsCurrent();
      _groupCompleted = true;
      final result = history();
      jsonEncode(result);
      requireOriginsCurrent();
      return result;
    } on Object {
      _groupCompleted = false;
      frame.close();
      rethrow;
    }
  }

  Map<String, Object?> acceptRoleOrigin(
    DocsOriginalButtonRoleDeclaration declaration, {
    required int slot,
  }) {
    if (!declarations.any((value) => identical(value, declaration)) ||
        acceptedReads.containsKey(declaration)) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_OR_ACCEPTED_ROLE');
    }
    try {
      final pending = frame.prepareOriginalRoleClaim(
        declaration: declaration,
        publishRawSource: (literal) => publishedLiterals[declaration] = literal,
      );
      final accepted = controller.accept(
        claim: pending,
        endpoint: frame,
        ownedChannel: channel,
      );
      // Acceptance remains historical if a later role or diagnostic fails.
      acceptedReads[declaration] = accepted;
      final source = controller.bindAcceptedSource(accepted);
      acceptedSources[declaration] = source;
      source.requireCurrent();
      final read = frame.resolveRead(declaration);
      expect(source.sourceRecord, same(read.retainedSourceRecord));
      expect(source.originalRequest, same(declaration.recipe.request));
      expect(source.sourceLiteral, publishedLiterals[declaration]);
      final request = source.originalRequest;
      final observation = source.sourceRecord.observation;
      final pair = controller.originAuthenticator.pairRequestFor(request);
      final projection = DocsNativeSourceOriginProjection(
        runId: controller.runId,
        originalKey: declaration.key,
        slot: slot,
        requestSha256: request.sha256,
        sourceSha256: docsSurfaceJsonSha256(source.sourceRecord.toJson()),
        fields: [
          for (final field in observation.fields)
            DocsSourceOriginFieldResult(
              field: field.field,
              sourceStatus: switch (field) {
                DocsObservedField() => 'observed',
                DocsAbsentField() => 'verifiedAbsent',
                DocsUnprovedField() => 'unproved',
              },
              dependencies: request.dependencies[field.field]!,
              rejectionReason: controller.originAuthenticator.rejectionReason(
                request: pair,
                observation: observation,
                field: field,
              ),
            ),
        ],
      );
      final data = <String, Object?>{
        'sourceRole': declaration.sourceRole,
        'status': 'accepted-live-origin',
        'sourceLiteral': source.sourceLiteral,
        'transaction': accepted.history.toJson(),
        'projection': projection.toJson(),
      };
      final literal = jsonEncode(data);
      source.requireCurrent();
      return _diagnostics[declaration] = (jsonDecode(literal) as Map)
          .cast<String, Object?>();
    } on Object catch (error) {
      _failures[declaration] = error;
      frame.close();
      rethrow;
    }
  }

  void requireOriginsCurrent() {
    try {
      if (acceptedSources.length != declarations.length ||
          _diagnostics.length != declarations.length) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_COMPLETE_ORIGINS_REQUIRED');
      }
      for (final declaration in declarations) {
        acceptedSources[declaration]!.requireCurrent();
      }
    } on Object {
      _groupCompleted = false;
      frame.close();
      rethrow;
    }
  }

  Map<String, Object?>? _transactionHistory(
    DocsOriginalButtonRoleDeclaration declaration,
  ) {
    if (!frame.originalButtonRoleRecordsHistory.containsKey(
      declaration.sourceRole,
    )) {
      return null;
    }
    // Every completed read was preceded by this enrollment's owner register.
    return enrollment.historyFor(declaration).toJson();
  }

  String? _retainedLiteral(DocsOriginalButtonRoleDeclaration declaration) =>
      publishedLiterals[declaration] ??
      frame.originalRoleSourceLiteral(declaration);

  /// Data only, including accepted transactions preceding a later failure.
  Map<String, Object?> history({Object? failure}) => {
    'originalEntryKey': declarations.first.key,
    'status': _groupCompleted && failure == null
        ? 'accepted-live-origin'
        : 'incomplete-origin',
    'complete': _groupCompleted && failure == null,
    if (failure != null) 'failure': failure.toString(),
    'roles': [
      for (final declaration in declarations)
        _diagnostics[declaration] ??
            {
              'sourceRole': declaration.sourceRole,
              'status': acceptedReads.containsKey(declaration)
                  ? 'accepted-origin-diagnostic-failed'
                  : _failures.containsKey(declaration)
                  ? 'failed-origin'
                  : 'not-attempted-origin',
              'transaction': _transactionHistory(declaration),
              'sourceLiteral': _retainedLiteral(declaration),
              'failure': _failures[declaration]?.toString(),
              'proposalFailure': frame
                  .originalRoleProposalFailure(declaration)
                  ?.toString(),
              'abortFailure': frame
                  .originalRoleAbortFailure(declaration)
                  ?.toString(),
            },
    ],
  };
}

/// Trusted setup creates either local Root ownership or this external owner
/// before mounting. An external owner never constructs a local controller.
final class _ExternalOriginalRoleOwner {
  _ExternalOriginalRoleOwner(this.setup, this.slot, this.frame);
  final _ExternalOriginalRoleSetup setup;
  final int slot;
  final NativeDocsSceneFrameMount frame;
  bool finishReceived = false;
}

final class _ExternalOriginalRoleSetup {
  _ExternalOriginalRoleSetup({
    required this.configuration,
    required this.registry,
    required this.manifest,
    required this.manifestBytes,
    String? authoredCaseBookPath,
  }) : frames = List.unmodifiable([
         for (final roleCase in registry.cases)
           _createOriginalRoleFrame(roleCase, registry),
       ]),
       groups = List.unmodifiable([
         for (final (slot, roleCase) in registry.cases.indexed)
           DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: slot),
       ]) {
    final pin = configuration.originalRoleAuthoredCaseBookSha256;
    if ((pin == null) != (authoredCaseBookPath == null)) {
      throw const FormatException('Fixed authored-role book and pin required.');
    }
    authoredCaseInput = pin == null
        ? null
        : NativeDocsOriginalRoleAuthoredCaseInput.read(
            path: authoredCaseBookPath!,
            sha256: pin,
            expectedBook: DocsOriginalRoleAuthoredCaseBook(
              originalGroups: groups,
            ),
          );
  }

  final NativeDocsOriginalRoleRootConfiguration configuration;
  final DocsOriginalButtonRoleRegistry registry;
  final File manifest;
  final List<int> manifestBytes;
  final List<NativeDocsSceneFrameMount> frames;
  final List<DocsOriginalRoleSourceOriginGroup> groups;
  late final NativeDocsOriginalRoleAuthoredCaseInput? authoredCaseInput;
  late final NativeDocsOriginalRoleCapturePort port;

  Future<void> connect(WidgetTester tester) async {
    requireInputsCurrent();
    final selected = await tester.runAsync(
      () => NativeDocsOriginalRoleCapturePort.connect(
        configuration: configuration,
        registry: registry,
        lifecycles: frames,
        authoredCaseInput: authoredCaseInput,
      ),
    );
    if (selected == null) {
      final Object? error = tester.takeException();
      if (error != null) Error.throwWithStackTrace(error, StackTrace.current);
      throw StateError('Canonical original-role Root did not connect.');
    }
    port = selected;
  }

  void requireInputsCurrent() {
    configuration.requireCurrent();
    authoredCaseInput?.requireCurrent();
    if (FileSystemEntity.typeSync(manifest.path, followLinks: false) !=
            FileSystemEntityType.file ||
        !listEquals(manifest.readAsBytesSync(), manifestBytes)) {
      throw StateError('Original full manifest changed during Root execution.');
    }
  }

  Future<_ExternalOriginalRoleOwner> start(
    WidgetTester tester,
    int slot,
  ) async {
    requireInputsCurrent();
    final selected = await port.startGroup(tester, slot: slot);
    if (!identical(selected, frames[slot])) {
      throw StateError('Canonical Root selected a foreign normal frame.');
    }
    return _ExternalOriginalRoleOwner(this, slot, frames[slot]);
  }

  Map<String, Object?> groupHistory(int slot) {
    final group = groups[slot];
    final data = ((port.history()['groups']! as List)[slot] as Map)
        .cast<String, Object?>();
    final sourceLiteral = data['sourcesLiteral'] as String?;
    final projectionLiteral = data['projectionLiteral'] as String?;
    final sources = sourceLiteral == null
        ? null
        : DocsOriginalRoleSourceOriginSources.fromJson(
            jsonDecode(sourceLiteral),
            expectedGroup: group,
          );
    final projection = projectionLiteral == null
        ? null
        : DocsOriginalRoleSourceOriginProjection.fromJson(
            jsonDecode(projectionLiteral),
            expectedGroup: group,
          );
    return {
      'originalEntryKey': group.originalKey,
      'status': data['complete'] == true
          ? 'accepted-live-origin'
          : 'incomplete-origin',
      'complete': data['complete'],
      'roles': [
        for (final (index, role) in group.roles.indexed)
          {
            'sourceRole': role.sourceRole,
            'status': sources?.roles[index].status,
            'sourceLiteral': sources?.roles[index].sourceLiteral,
            'transaction': sources?.roles[index].history,
            'projection': projection?.roles[index].toJson(),
          },
      ],
      'failure': data['failure'],
    };
  }
}

enum _AuthoredSocketControl {
  complete,
  finishBeforeQuery,
  finishBeforeCurrent,
  staleQuery,
  staleCurrent,
  callerFacts,
  floatingSelector,
}

/// A real same-process unit parent, without an OS-parent qualification claim.
/// Every lifecycle is the actual compiled frame, never a supplied fact port.
final class _AuthoredSocketHarness {
  _AuthoredSocketHarness(this.control)
    : cases = [
        for (final name in [
          'SizeSpec',
          'Card',
          ...kOriginalButtonVariantRowReferences.keys,
        ])
          for (final dark in [false, true])
            for (final style in coui.CoreSurfaceStyleId.values)
              _unitCase(
                name == 'SizeSpec' || name == 'Card' ? name : 'VariantRow',
                variantName: name,
                dark: dark,
                style: style,
              ),
      ];

  static const runId = 'synthetic-authored-socket-real-Native-owners';
  final _AuthoredSocketControl control;
  final List<DocsOriginalButtonRoleCase> cases;
  late final DocsOriginalButtonRoleRegistry registry;
  late final _ExternalOriginalRoleSetup setup;
  late final Directory directory;
  late final File bookFile;
  late final Completer<Map<String, Object?>> groupClosed;
  late final Completer<String> casePacket;
  ServerSocket? _server;
  Socket? _parent;
  StreamSubscription<Socket>? _listener;
  StreamSubscription<String>? _reader;
  NativeDocsOriginalButtonRoleSurface? _changedOwner;
  late widgets.InlineSpan _originalText;
  bool _connected = false;
  bool _createdDirectory = false;
  Object? readerFailure;
  final rawReplies = <String>[];
  final rawCaseLiterals = <String>[];

  Future<void> open(WidgetTester tester) async {
    registry = DocsOriginalButtonRoleRegistry(cases: cases);
    await tester.runAsync(() async {
      groupClosed = Completer<Map<String, Object?>>();
      casePacket = Completer<String>();
      directory = await Directory.systemTemp.createTemp('coui-role-case-');
      _createdDirectory = true;
      final address = '${directory.path}/root.sock';
      final input = File('${directory.path}/unit-input.json')
        ..writeAsStringSync('{"kind":"synthetic-unit-pin-not-a-manifest"}');
      final bytes = input.readAsBytesSync();
      final book = DocsOriginalRoleAuthoredCaseBook(
        originalGroups: [
          for (final (slot, roleCase) in cases.indexed)
            DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: slot),
        ],
      );
      bookFile = File('${directory.path}/authored-book.json')
        ..writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert(
            book.toJson(),
          ),
        );
      final config = File('${directory.path}/root-config.json')
        ..writeAsStringSync(
          jsonEncode({
            'schemaVersion': 2,
            'namespace': DocsOriginalRoleSourceOriginCommand.namespace,
            'profile': DocsOriginalRoleSourceOriginGroup.profile,
            'runId': runId,
            'socketPath': address,
            'deadlineUnixMilliseconds':
                DateTime.now().millisecondsSinceEpoch + 180000,
            'cleanupMilliseconds': 5000,
            'sourceHead': 'a' * 40,
            'sourceTree': 'b' * 40,
            'manifestSha256': docsSurfaceBytesSha256(bytes),
            'roleCasesSha256': 'c' * 64,
            'sceneFrameContext': _profile.toJson(),
            'originalRoleAuthoredCaseBookSha256': docsSurfaceBytesSha256(
              bookFile.readAsBytesSync(),
            ),
          }),
        );
      setup = _ExternalOriginalRoleSetup(
        configuration: NativeDocsOriginalRoleRootConfiguration.read(
          path: config.path,
          sha256: docsSurfaceBytesSha256(config.readAsBytesSync()),
        ),
        registry: registry,
        manifest: input,
        manifestBytes: bytes,
        authoredCaseBookPath: bookFile.path,
      );
      final server = _server = await ServerSocket.bind(
        InternetAddress(address, type: InternetAddressType.unix),
        0,
      );
      _listener = server.listen((socket) {
        _parent = socket;
        _reader = socket
            .cast<List<int>>()
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .listen(
              _receive,
              onError: (Object error, StackTrace stack) {
                readerFailure ??= error;
                socket.destroy();
              },
            );
        _sourceCommand(DocsOriginalRoleSourceOriginOperation.open);
      });
      return true;
    });
    await setup.connect(tester);
    _connected = true;
  }

  void _sourceCommand(DocsOriginalRoleSourceOriginOperation operation) {
    final run = operation == DocsOriginalRoleSourceOriginOperation.open;
    _parent!.writeln(
      jsonEncode(
        DocsOriginalRoleSourceOriginCommand(
          operation: operation,
          runId: runId,
          originalKey: run ? null : cases.first.originalKey,
          slot: run ? null : 0,
        ).toJson(),
      ),
    );
  }

  void _caseCommand(String operation) => _parent!.writeln(
    jsonEncode({
      'schemaVersion': 1,
      'namespace': DocsOriginalRoleAuthoredCaseBook.namespace,
      'operation': operation,
      'runId': runId,
      'originalKey': cases.first.originalKey,
      if (control == _AuthoredSocketControl.floatingSelector)
        'slot': 0.0
      else
        'slot': 0,
      if (control == _AuthoredSocketControl.callerFacts)
        'semanticDeclaration': <String, Object?>{},
    }),
  );

  void _staleLastOwner() {
    final declaration = registry.bindingsForCase(cases.first).last;
    final owner =
        setup.frames.first.resolveRead(declaration).owner
            as NativeDocsOriginalButtonRoleSurface;
    _changedOwner = owner;
    _originalText = owner.text.text;
    owner.text.text = const widgets.TextSpan(text: 'changed real role owner');
  }

  void _receive(String literal) {
    // Preserve each actual wire literal before parsing in this unit parent.
    rawReplies.add(literal);
    try {
      final event = (jsonDecode(literal) as Map).cast<String, Object?>();
      final payload = (event['payload']! as Map).cast<String, Object?>();
      switch (event['event']) {
        case 'opened':
          _sourceCommand(DocsOriginalRoleSourceOriginOperation.startGroup);
        case 'pending':
          _sourceCommand(DocsOriginalRoleSourceOriginOperation.acceptGroup);
        case 'accepted':
          _sourceCommand(DocsOriginalRoleSourceOriginOperation.queryOrigin);
        case 'origin-projection':
          _sourceCommand(DocsOriginalRoleSourceOriginOperation.requireCurrent);
        case 'current':
          if (control == _AuthoredSocketControl.finishBeforeQuery) {
            _sourceCommand(DocsOriginalRoleSourceOriginOperation.finishGroup);
          } else {
            if (control == _AuthoredSocketControl.staleQuery) _staleLastOwner();
            _caseCommand('query-authored-case');
          }
        case 'authored-case-projection':
          final raw = payload['authoredCaseLiteral']! as String;
          rawCaseLiterals.add(raw);
          if (!casePacket.isCompleted) casePacket.complete(raw);
          if (control != _AuthoredSocketControl.staleQuery) {
            if (control == _AuthoredSocketControl.finishBeforeCurrent) {
              _sourceCommand(DocsOriginalRoleSourceOriginOperation.finishGroup);
            } else {
              if (control == _AuthoredSocketControl.staleCurrent) {
                _staleLastOwner();
              }
              _caseCommand('require-case-current');
            }
          }
        case 'authored-case-current':
          rawCaseLiterals.add(payload['authoredCaseLiteral']! as String);
          _sourceCommand(DocsOriginalRoleSourceOriginOperation.finishGroup);
        case 'group-closed':
          if (!groupClosed.isCompleted) groupClosed.complete(event);
      }
    } on Object catch (error) {
      readerFailure ??= error;
      _parent?.destroy();
    }
  }

  void restoreOwner() {
    final owner = _changedOwner;
    if (owner != null) owner.text.text = _originalText;
    _changedOwner = null;
  }

  Future<void> close(WidgetTester tester) async {
    if (_connected) await setup.port.dispose(tester);
    await tester.runAsync(() async {
      await _reader?.cancel();
      _parent?.destroy();
      await _listener?.cancel();
      await _server?.close();
      if (_createdDirectory) await directory.delete(recursive: true);
      return true;
    });
  }
}

NativeDocsSceneFrameMount _createOriginalRoleFrame(
  DocsOriginalButtonRoleCase roleCase,
  DocsOriginalButtonRoleRegistry? registry,
) {
  final originalRow = roleCase.scene.tag == 'VariantRow'
      ? DocsOriginalNativeVariantRowSource.read(roleCase.scene)
      : null;
  return NativeDocsSceneFrameMount(
    originalTag: originalRow?.tag ?? _tag(roleCase),
    originalVariantRowSource: originalRow,
    contextProfile: _profile,
    originalRoleDeclarations: registry?.bindingsForCase(roleCase),
  );
}

Future<_Mount> _mount(
  WidgetTester tester,
  DocsOriginalButtonRoleCase roleCase, {
  double? availableWidth,
  DocsOriginalButtonRoleRegistry? originRegistry,
  _ExternalOriginalRoleOwner? externalOwner,
}) async {
  final descriptor = roleCase.originalRequest.descriptor;
  final themeMode = switch (descriptor['theme']) {
    'light' => coui.CoreThemeMode.light,
    'dark' => coui.CoreThemeMode.dark,
    _ => throw const FormatException('Original light/dark theme required.'),
  };
  final surfaceStyle = coui.CoreSurfaceStyleId.values.singleWhere(
    (style) => style.name == descriptor['surfaceStyle'],
  );
  final frame =
      externalOwner?.frame ??
      _createOriginalRoleFrame(roleCase, originRegistry);
  if (externalOwner != null && !identical(frame.roleCase, roleCase)) {
    throw StateError('Original-role external owner has a foreign input.');
  }
  final _OriginalRoleRoot? origin;
  if (externalOwner != null) {
    origin = null;
  } else if (originRegistry != null) {
    origin = _OriginalRoleRoot(
      frame: frame,
      declarations: frame.originalRoleDeclarations,
      registry: originRegistry,
    );
  } else {
    origin = null;
  }
  final mount = _Mount(
    tester,
    frame,
    tester.view.physicalSize,
    tester.view.devicePixelRatio,
    origin,
  );
  addTearDown(mount.close);
  tester.view.physicalSize = widgets.Size(
    _profile.logicalWidth * _profile.devicePixelRatio,
    _profile.logicalHeight * _profile.devicePixelRatio,
  );
  tester.view.devicePixelRatio = _profile.devicePixelRatio;
  await tester.pumpWidget(
    coui.CoUIApp(
      theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
      darkTheme: coui.ThemeData.fromCore(coui.CoreThemePresets.dark),
      themeMode: themeMode,
      surfaceStyle: surfaceStyle,
      scaling: .desktop,
      locale: const widgets.Locale('ko'),
      supportedLocales: const [widgets.Locale('ko')],
      home: widgets.SingleChildScrollView(
        child: availableWidth == null
            ? frame.widget
            : widgets.Align(
                alignment: widgets.Alignment.topLeft,
                child: widgets.SizedBox(
                  width: availableWidth,
                  child: frame.widget,
                ),
              ),
      ),
    ),
  );
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 3),
  );
  expect(tester.takeException(), isNull);
  frame.bindCurrent();
  return mount;
}

void _requireCompleted(
  DocsOriginalButtonRoleCapture capture,
  DocsOriginalButtonRoleCase roleCase,
) {
  expect(capture.platform, 'flutter');
  expect(capture.records.keys, roleCase.roles.map((role) => role.role));
  for (final role in roleCase.roles) {
    final record = capture.records[role.role]!;
    expect(record.readEvent, isNotNull);
    expect(
      record.observation.fields.map((field) => field.field),
      orderedEquals(PropertyField.values),
    );
    expect(record.observation.identity.hasSharedCase, false);
    expect(record.observation.localEvidence.frameId, isNull);
    expect(record.observation.localEvidence.sourceProofId, isNull);
    expect(record.observation.key, roleCase.originalKey);
    final evidence = record.readEvent!['ownerEvidence']! as Map;
    expect(evidence['sourceRole'], role.role);
    expect(evidence['selectionIndex'], role.selectionIndex);
    for (final flag in NativeDocsSceneFrameMount.unproved.keys) {
      expect(evidence[flag], false);
    }
  }
  expect(
    DocsOriginalButtonRoleCapture.fromJson(
      capture.toJson(),
      roleCase: roleCase,
      platform: 'flutter',
    ).toJson(),
    capture.toJson(),
  );
}

// Exact original catalog roster (full manifest fa61ce0c, not new entries).
const _originalThemeStyle20Keys = <String>[
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-light-defaultStyle',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-light-liquidGlass',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-light-neoBrutalism',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-light-claymorphism',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-light-neumorphism',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-dark-defaultStyle',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-dark-liquidGlass',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-dark-neoBrutalism',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-dark-claymorphism',
  'button-docs-v2-46269d9ade25d02d3b65b1a8f35b3b70-dark-neumorphism',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-light-defaultStyle',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-light-liquidGlass',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-light-neoBrutalism',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-light-claymorphism',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-light-neumorphism',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-dark-defaultStyle',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-dark-liquidGlass',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-dark-neoBrutalism',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-dark-claymorphism',
  'button-docs-v2-a37bdf19d0d983e7c0027788f76202f1-dark-neumorphism',
];

List<DocsOriginalButtonRoleCase> _readCases(File file) {
  final raw = jsonDecode(file.readAsStringSync());
  if (raw is! List || !const {2, 10, 20, 30, 90}.contains(raw.length)) {
    throw const FormatException(
      'Original legacy2, full20, primary10, expanded30 or allVariant90 '
      'case array required.',
    );
  }
  final cases = raw.map(DocsOriginalButtonRoleCase.fromJson).toList();
  requireOriginalVariantRowRoleCohort(cases);
  final originalExpanded =
      (cases.length == 10 || cases.length == 30 || cases.length == 90) &&
      cases.any((roleCase) => roleCase.scene.tag == 'VariantRow');
  final originalPair =
      cases.length == 2 &&
      cases[0].scene.tag == 'SizeSpec' &&
      cases[1].scene.tag == 'Card' &&
      cases.every(
        (roleCase) =>
            roleCase.originalRequest.descriptor['theme'] == 'light' &&
            roleCase.originalRequest.descriptor['surfaceStyle'] ==
                coui.CoreSurfaceStyleId.defaultId.name,
      );
  final originalFullAxes =
      cases.length == _originalThemeStyle20Keys.length &&
      cases.indexed.every(
        (row) =>
            row.$2.originalKey == _originalThemeStyle20Keys[row.$1] &&
            row.$2.scene.tag == (row.$1 < 10 ? 'SizeSpec' : 'Card'),
      );
  if ((!originalPair && !originalFullAxes && !originalExpanded) ||
      cases.map((roleCase) => roleCase.originalKey).toSet().length !=
          cases.length ||
      cases
              .map((roleCase) => roleCase.originalRequest.captureId)
              .toSet()
              .length !=
          1 ||
      cases
              .map(
                (roleCase) =>
                    roleCase.originalRequest.identity.toJson()['sourceHead'],
              )
              .toSet()
              .length !=
          1 ||
      cases
              .map(
                (roleCase) =>
                    roleCase.originalRequest.identity.toJson()['sourceTree'],
              )
              .toSet()
              .length !=
          1) {
    throw const FormatException(
      'Exact original case roster and one epoch required.',
    );
  }
  return List.unmodifiable(cases);
}

void _writeFresh(File file, Object? value) {
  file
    ..createSync(exclusive: true)
    ..writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(value),
      flush: true,
    );
}

String _futureDirectoryPath(Directory directory) {
  final missing = <String>[];
  var existing = directory;
  while (!existing.existsSync()) {
    if (FileSystemEntity.typeSync(existing.path, followLinks: false) !=
            FileSystemEntityType.notFound ||
        _sameDirectory(existing.path, existing.parent.path)) {
      throw const FormatException('Regular directory ancestry required.');
    }
    missing.add(
      existing.uri.pathSegments.where((part) => part.isNotEmpty).last,
    );
    existing = existing.parent;
  }
  return Directory(existing.resolveSymbolicLinksSync()).uri
      .resolveUri(Uri(pathSegments: [...missing.reversed, '']))
      .normalizePath()
      .toFilePath();
}

bool _sameDirectory(String first, String second) =>
    Directory(first).absolute.uri.normalizePath() ==
    Directory(second).absolute.uri.normalizePath();

bool _withinDirectory(String parent, String child) {
  final root = Directory(parent).absolute.uri.normalizePath().path;
  final nested = Directory(child).absolute.uri.normalizePath().path;
  return nested != root && nested.startsWith(root);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (_casesPath.isEmpty != _outPath.isEmpty) {
    throw const FormatException(
      'Both original role input/output defines are required.',
    );
  }
  final externalTuple = [
    _rootConfigPath,
    _rootConfigSha,
    _manifestPath,
    _manifestSha,
  ];
  if (externalTuple.any((value) => value.isNotEmpty) &&
      (!_captureLiveOrigin ||
          _casesPath.isEmpty ||
          externalTuple.any((value) => value.isEmpty))) {
    throw const FormatException(
      'Complete fixed original-role external Root inputs required.',
    );
  }
  if (_authoredCaseBookPath.isNotEmpty &&
      externalTuple.any((value) => value.isEmpty)) {
    throw const FormatException(
      'Authored-role book requires the complete external Root input tuple.',
    );
  }
  late _NormalDocsFontReadiness fonts;
  late Map<String, Object?> icons;
  setUpAll(() async {
    fonts = await _loadNormalDocsFonts();
    icons = _loadNormalDocsIcons();
  });
  if (_casesPath.isNotEmpty) {
    final input = File(_casesPath).absolute;
    final originalInput = input.readAsBytesSync();
    final declaredCases = _readCases(input);
    // Correspondence is established against the actual parsed source before
    // Root chooses its registry, recipes, endpoints or ordinary factories.
    final cases = _captureLiveOrigin
        ? List<DocsOriginalButtonRoleCase>.unmodifiable([
            for (final roleCase in declaredCases)
              roleCase.forActualScene(
                resolveDocsScene(
                  'button',
                  roleCase.originalRequest.descriptor['variant']! as String,
                ),
              ),
          ])
        : declaredCases;
    // Resolve the whole declared roster before any ordinary scene factory.
    final originRegistry = _captureLiveOrigin
        ? DocsOriginalButtonRoleRegistry(cases: cases)
        : null;
    _ExternalOriginalRoleSetup? external;
    if (_rootConfigPath.isNotEmpty) {
      final configuration = NativeDocsOriginalRoleRootConfiguration.read(
        path: _rootConfigPath,
        sha256: _rootConfigSha,
      );
      final manifest = File(_manifestPath).absolute;
      if (FileSystemEntity.typeSync(manifest.path, followLinks: false) !=
          FileSystemEntityType.file) {
        throw const FormatException('Full original manifest must be regular.');
      }
      final bytes = manifest.readAsBytesSync();
      if (docsSurfaceBytesSha256(bytes) != _manifestSha) {
        throw const FormatException(
          'Full original manifest byte hash changed.',
        );
      }
      final value = jsonDecode(utf8.decode(bytes)) as Map;
      final entries = (value['entries']! as List).cast<Map<String, Object?>>();
      if (entries.length != 20430 || cases.length != 90) {
        throw const FormatException(
          'Full original manifest and 90 role groups required.',
        );
      }
      final byKey = {for (final entry in entries) entry['key']: entry};
      for (final roleCase in cases) {
        final declared = byKey[roleCase.originalKey];
        if (declared == null ||
            docsSurfaceJsonSha256(declared) !=
                docsSurfaceJsonSha256(roleCase.originalRequest.descriptor)) {
          throw const FormatException(
            'Original role descriptor differs from full manifest.',
          );
        }
      }
      final epoch = cases.first.originalRequest.identity.toJson();
      configuration.requireInputs(
        head: epoch['sourceHead']! as String,
        tree: epoch['sourceTree']! as String,
        manifest: _manifestSha,
        cases: docsSurfaceBytesSha256(originalInput),
      );
      external = _ExternalOriginalRoleSetup(
        configuration: configuration,
        registry: originRegistry!,
        manifest: manifest,
        manifestBytes: List.unmodifiable(bytes),
        authoredCaseBookPath: _authoredCaseBookPath.isEmpty
            ? null
            : _authoredCaseBookPath,
      );
    }
    // Closed transport objects do not share the mutable actual mounted scene.
    // They are only for preserving already-sealed records after a live failure.
    final transportCases = cases
        .map(
          (roleCase) => DocsOriginalButtonRoleCase.fromJson(roleCase.toJson()),
        )
        .toList(growable: false);
    final out = Directory(_outPath).absolute;
    final root = findRepoRoot().resolveSymbolicLinksSync();
    final resolvedOut = _futureDirectoryPath(out);
    if (_sameDirectory(resolvedOut, root) ||
        _withinDirectory(root, resolvedOut) ||
        _withinDirectory(resolvedOut, root) ||
        _withinDirectory(resolvedOut, input.resolveSymbolicLinksSync()) ||
        FileSystemEntity.typeSync(out.path, followLinks: false) ==
            FileSystemEntityType.link ||
        (out.existsSync() && out.listSync(followLinks: false).isNotEmpty)) {
      throw const FormatException(
        'Fresh disjoint original-role output directory required.',
      );
    }
    out.createSync(recursive: true);
    testWidgets(
      'opt-in original Native declared Button consumed role capture',
      (tester) async {
        if (external != null) await external.connect(tester);
        final captures = <DocsOriginalButtonRoleCapture>[];
        final closed = <Map<String, Object?>>[];
        final origins = <Map<String, Object?>>[];
        Object? primary;
        StackTrace? primaryStack;
        final cleanupErrors = <String>[];
        for (final (caseIndex, roleCase) in cases.indexed) {
          if (primary != null) break;
          _Mount? mounted;
          final incomingSize = tester.view.physicalSize;
          final incomingDpr = tester.view.devicePixelRatio;
          _ExternalOriginalRoleOwner? externalOwner;
          DocsOriginalButtonRoleCapture? candidate;
          Map<String, Object?>? restoration;
          Map<String, Object?>? origin;
          try {
            if (!listEquals(input.readAsBytesSync(), originalInput)) {
              throw StateError('Original role input bytes changed.');
            }
            externalOwner = external == null
                ? null
                : await external.start(tester, caseIndex);
            mounted = await _mount(
              tester,
              roleCase,
              originRegistry: originRegistry,
              externalOwner: externalOwner,
            );
            candidate = mounted.frame.bindOriginalButtonRoles(
              roleCase,
            );
            _requireCompleted(candidate, roleCase);
            expect(mounted.frame.normalFactoryCalls, 1);
            mounted.frame.requireCurrent();
            if (externalOwner != null) {
              final selected = externalOwner;
              selected.setup.port.prepareGroup(
                publishRawSource: (declaration, literal) {
                  final roleSlot = roleCase.roles.indexWhere(
                    (recipe) => identical(recipe, declaration.recipe),
                  );
                  File.fromUri(
                      out.uri.resolve(
                        'raw-source-$caseIndex-$roleSlot.json',
                      ),
                    )
                    ..createSync(exclusive: true)
                    ..writeAsStringSync(literal, flush: true);
                },
              );
              await selected.setup.port.awaitRootDecisionAndRelease(tester);
              selected.finishReceived = true;
              origin = selected.setup.groupHistory(caseIndex);
            } else if (originRegistry != null) {
              origin = mounted.origin!.acceptOrigin(slot: caseIndex);
              mounted.origin!.requireOriginsCurrent();
            }
          } on Object catch (error, stack) {
            origin = null;
            primary = error;
            primaryStack = stack;
            if (external != null) {
              try {
                await external.port.reportFailure(tester, error);
              } on Object catch (controlError) {
                cleanupErrors.add(controlError.toString());
              }
            }
            final history = mounted?.frame.originalButtonRoleRecordsHistory;
            if (candidate == null && history != null && history.isNotEmpty) {
              try {
                candidate = DocsOriginalButtonRoleCapture.complete(
                  roleCase: transportCases[caseIndex],
                  platform: 'flutter',
                  records: history,
                  failures: {
                    for (final role in roleCase.roles)
                      if (!history.containsKey(role.role))
                        role.role: error.toString(),
                  },
                );
              } on Object catch (historyError) {
                cleanupErrors.add(
                  'Retained role envelope failed: $historyError',
                );
              }
            }
          } finally {
            if (mounted != null) {
              try {
                restoration = await mounted.close();
                if (externalOwner?.finishReceived == true) {
                  await externalOwner!.setup.port.confirmNormalUnmount(tester);
                }
              } on Object catch (error, stack) {
                cleanupErrors.add(error.toString());
                primary ??= error;
                primaryStack ??= stack;
              }
            }
            if (mounted == null && externalOwner != null) {
              try {
                externalOwner.frame.revoke();
                restoration = await _restoreView(
                  tester,
                  incomingSize,
                  incomingDpr,
                );
              } on Object catch (error, stack) {
                cleanupErrors.add(error.toString());
                primary ??= error;
                primaryStack ??= stack;
              }
            }
          }
          if (candidate != null) captures.add(candidate);
          if (originRegistry != null) {
            origins.add(
              origin ??
                  external?.groupHistory(caseIndex) ??
                  mounted?.origin?.history(failure: primary) ??
                  {
                    'originalEntryKey': roleCase.originalKey,
                    'status': 'incomplete-origin',
                    'complete': false,
                    'failure': primary?.toString(),
                    'roles': [
                      for (final role in roleCase.roles)
                        {
                          'sourceRole': role.role,
                          'status': 'not-attempted-origin',
                        },
                    ],
                  },
            );
          }
          closed.add({
            'originalEntryKey': roleCase.originalKey,
            'normalFactoryCalls': mounted?.frame.normalFactoryCalls,
            'frameClosed': mounted?.frame.history()['retired'] == true,
            'restoration': restoration,
            'complete': primary == null,
          });
        }
        void retainPublicationFailure(Object error, StackTrace stack) {
          cleanupErrors.add(error.toString());
          primary ??= error;
          primaryStack ??= stack;
        }

        // A failed post-input check stays a failure, while sealed DTO history
        // is still attempted at its distinct external artifact path.
        try {
          if (!listEquals(input.readAsBytesSync(), originalInput)) {
            throw StateError(
              'Original role input bytes changed before output.',
            );
          }
        } on Object catch (error, stack) {
          retainPublicationFailure(error, stack);
        }
        List<DocsOriginalButtonRoleCapture>? complete;
        try {
          complete = <DocsOriginalButtonRoleCapture>[
            for (final (index, roleCase) in transportCases.indexed)
              if (index < captures.length)
                captures[index]
              else
                DocsOriginalButtonRoleCapture.complete(
                  roleCase: roleCase,
                  platform: 'flutter',
                  records: {},
                  failures: {
                    for (final role in roleCase.roles)
                      role.role:
                          primary?.toString() ??
                          'Original role case was not attempted.',
                  },
                ),
          ];
        } on Object catch (error, stack) {
          retainPublicationFailure(error, stack);
        }
        try {
          _writeFresh(
            File.fromUri(out.uri.resolve('readiness-and-closure.json')),
            {
              'scope':
                  'actual-original-Native-Button-role-consumed-fields-only',
              'normalFontReadiness': fonts.sourceFaces,
              'normalFontAliasReadiness': fonts.aliases,
              'normalDistinctSourceFaceCount': fonts.sourceFaces.length,
              'normalFontRegistrationCount':
                  fonts.sourceFaces.length + fonts.aliases.length,
              'normalIconReadiness': icons,
              'declaredSceneFrameContext': _profile.toJson(),
              'inputSHA256': docsSurfaceBytesSha256(originalInput),
              'closedCases': closed,
              'failure': primary?.toString(),
              'cleanupErrors': cleanupErrors,
              'completedOriginalRoles': (complete ?? captures)
                  .expand((capture) => capture.records.values)
                  .where((record) => record.readEvent != null)
                  .length,
              'sourceImmutableProofClaimed': false,
              'wholeFramePngCaptured': false,
              ...NativeDocsSceneFrameMount.unproved,
            },
          );
        } on Object catch (error, stack) {
          retainPublicationFailure(error, stack);
        }
        // Diagnostic publication above cannot gate a separate history write.
        try {
          _writeFresh(
            File.fromUri(out.uri.resolve('captures.json')),
            (complete ?? captures).map((capture) => capture.toJson()).toList(),
          );
        } on Object catch (error, stack) {
          retainPublicationFailure(error, stack);
        }
        if (originRegistry != null) {
          try {
            _writeFresh(
              File.fromUri(out.uri.resolve('source-origin.json')),
              {
                'schemaVersion': 2,
                'kind': 'historical-original-Native-Button-role-source-origin',
                'scope': external == null
                    ? 'compiled-producer-Root-controller-only'
                    : 'canonical-Native-Root-controlled-source-origin-only',
                'externalParentAuthorityProved': false,
                'cases': [
                  ...origins,
                  for (
                    var index = origins.length;
                    index < cases.length;
                    index++
                  )
                    {
                      'originalEntryKey': cases[index].originalKey,
                      'status': 'not-attempted-origin',
                      'complete': false,
                      'failure': primary?.toString(),
                      'roles': [
                        for (final role in cases[index].roles)
                          {
                            'sourceRole': role.role,
                            'status': 'not-attempted-origin',
                          },
                      ],
                    },
                ],
                ...NativeDocsSceneFrameMount.unproved,
              },
            );
          } on Object catch (error, stack) {
            retainPublicationFailure(error, stack);
          }
        }
        final selectedExternal = external;
        if (selectedExternal != null) {
          try {
            selectedExternal.requireInputsCurrent();
            await selectedExternal.port.finishAfterCleanup(
              tester,
              producerEOF: {
                'terminal': primary == null ? 'completed' : 'failed',
                'failure': primary?.toString(),
                'completedGroups': closed.length,
                'completedOriginalRoles': captures
                    .expand((capture) => capture.records.values)
                    .length,
                'incomingObservableViewRestored': closed.every(
                  (row) =>
                      (row['restoration']
                          as Map?)?['incomingObservableViewRestored'] ==
                      true,
                ),
              },
            );
          } on Object catch (error, stack) {
            retainPublicationFailure(error, stack);
          } finally {
            try {
              await selectedExternal.port.dispose(tester, cause: primary);
            } on Object catch (error, stack) {
              retainPublicationFailure(error, stack);
            }
          }
        }
        if (primary != null) Error.throwWithStackTrace(primary!, primaryStack!);
        expect(captures, hasLength(cases.length));
      },
    );
    return;
  }

  // Normal inputs with synthetic request IDs exercise the caller contract.
  // No producer/source/viewport/font or cross-platform proof is inferred.
  test('authored role input pins raw bytes and its actual prefactory book', () {
    final roleCase = _unitCase('SizeSpec');
    final book = DocsOriginalRoleAuthoredCaseBook(
      originalGroups: [
        DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: 0),
      ],
    );
    final directory = Directory.systemTemp.createTempSync('coui-role-input-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/book.json')
      ..writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(
          book.toJson(),
        ),
      );
    final bytes = file.readAsBytesSync();
    final pin = docsSurfaceBytesSha256(bytes);
    expect(pin, isNot(book.sha256));
    NativeDocsOriginalRoleAuthoredCaseInput read({
      String? path,
      String? sha256,
      DocsOriginalRoleAuthoredCaseBook? expected,
    }) => NativeDocsOriginalRoleAuthoredCaseInput.read(
      path: path ?? file.path,
      sha256: sha256 ?? pin,
      expectedBook: expected ?? book,
    );
    final input = read()..requireCurrent();
    expect(input.literal, utf8.decode(bytes));
    expect(input.sha256, pin);
    expect(input.book.sha256, book.sha256);
    expect(input.book.groups.first.original.originalCase, same(roleCase));
    expect(() => read(sha256: book.sha256), throwsFormatException);
    expect(() => read(path: 'relative.json'), throwsFormatException);
    final foreign = DocsOriginalRoleAuthoredCaseBook(
      originalGroups: [
        DocsOriginalRoleSourceOriginGroup.fromCase(_unitCase('Card'), slot: 0),
      ],
    );
    expect(() => read(expected: foreign), throwsFormatException);
    final link = Link('${directory.path}/book-link.json')
      ..createSync(file.path);
    expect(() => read(path: link.path), throwsFormatException);
    file.writeAsStringSync('${utf8.decode(bytes)}\n');
    expect(input.requireCurrent, throwsStateError);
    file.writeAsBytesSync(bytes);
    final replaced = read();
    file
      ..renameSync('${directory.path}/old-book.json')
      ..writeAsBytesSync(bytes)
      ..setLastModifiedSync(DateTime(2000));
    expect(replaced.requireCurrent, throwsStateError);
    final missing = read();
    file.deleteSync();
    expect(missing.requireCurrent, throwsStateError);
  });
  testWidgets(
    'authored changed raw book retires before any normal factory',
    (
      tester,
    ) async {
      final harness = _AuthoredSocketHarness(_AuthoredSocketControl.complete);
      try {
        await harness.open(tester);
        harness.bookFile.writeAsStringSync(
          '${harness.bookFile.readAsStringSync()}\n',
        );
        Object? failure;
        try {
          await harness.setup.port.startGroup(tester, slot: 0);
        } on Object catch (error) {
          failure = error;
        }
        expect(failure, isStateError);
        expect(harness.setup.port.history()['closed'], true);
        expect(
          harness.setup.frames.map((frame) => frame.normalFactoryCalls),
          everyElement(0),
        );
      } finally {
        await harness.close(tester);
      }
    },
    skip: !Platform.isMacOS,
    timeout: const Timeout(Duration(minutes: 3)),
  );
  for (final control in _AuthoredSocketControl.values) {
    testWidgets(
      'authored real Socket control ${control.name}',
      (tester) async {
        final harness = _AuthoredSocketHarness(control);
        _Mount? mounted;
        try {
          await harness.open(tester);
          final setup = harness.setup;
          final owner = await setup.start(tester, 0);
          mounted = await _mount(
            tester,
            harness.cases.first,
            originRegistry: harness.registry,
            externalOwner: owner,
          );
          final capture = mounted.frame.bindOriginalButtonRoles(
            harness.cases.first,
          );
          final captureLiteral = jsonEncode(capture.toJson());
          final sourceLiterals = <String, String>{};
          setup.port.prepareGroup(
            publishRawSource: (declaration, literal) {
              sourceLiterals[declaration.sourceRole] = literal;
            },
          );
          Object? failure;
          try {
            await setup.port.awaitRootDecisionAndRelease(tester);
          } on Object catch (error) {
            failure = error;
          }
          expect(harness.readerFailure, isNull);
          final success = control == _AuthoredSocketControl.complete;
          final malformed = const {
            _AuthoredSocketControl.callerFacts,
            _AuthoredSocketControl.floatingSelector,
          }.contains(control);
          expect(
            failure,
            success
                ? isNull
                : malformed
                ? isA<FormatException>()
                : isStateError,
          );
          expect(mounted.origin, isNull);
          expect(setup.frames.first.normalFactoryCalls, 1);
          expect(
            setup.frames.skip(1).map((frame) => frame.normalFactoryCalls),
            everyElement(0),
          );
          expect(sourceLiterals, hasLength(6));
          expect(jsonEncode(capture.toJson()), captureLiteral);
          final sourceHistory = setup.port.history();
          expect(
            sourceHistory.keys,
            orderedEquals([
              'schemaVersion',
              'profile',
              'runId',
              'phase',
              'closed',
              'completedGroups',
              'failure',
              'errors',
              'groups',
              ...kDocsOriginalRoleSourceOriginUnprovedGates.keys,
            ]),
          );
          final sourceGroup = (sourceHistory['groups']! as List).first as Map;
          final sourceEnvelope = DocsOriginalRoleSourceOriginSources.fromJson(
            jsonDecode(sourceGroup['sourcesLiteral']! as String),
            expectedGroup: setup.groups.first,
          );
          expect(
            sourceEnvelope.roles.map((role) => role.history!['status']),
            everyElement('accepted'),
          );
          expect(
            sourceEnvelope.roles.map((role) => role.sourceLiteral),
            orderedEquals(sourceLiterals.values),
          );
          final caseHistory = setup.port.authoredCaseHistory()!;
          final caseGroup = (caseHistory['groups']! as List).first as Map;
          if (control == _AuthoredSocketControl.finishBeforeQuery ||
              malformed) {
            expect(caseGroup['queryAttempted'], false);
            expect(caseGroup['authoredCaseLiteral'], isNull);
          } else {
            final raw = await tester.runAsync(
              () => harness.casePacket.future.timeout(
                const Duration(seconds: 20),
              ),
            );
            expect(raw, isNotNull);
            // Decode only after this actual raw response is retained in memory.
            final projection =
                DocsOriginalRoleAuthoredCaseProjectionGroup.fromJson(
                  jsonDecode(raw!),
                  expectedGroup: setup.authoredCaseInput!.book.groups.first,
                );
            expect(projection.roles, hasLength(6));
            if (control == _AuthoredSocketControl.staleQuery) {
              expect(projection.roles.first.status, 'failed');
              expect(projection.roles.first.failure, isNotEmpty);
              expect(
                projection.roles.skip(1).map((role) => role.status),
                everyElement('not-attempted'),
              );
              expect(projection.failure, isNotEmpty);
              expect(caseGroup['queryCompleted'], false);
            } else {
              expect(
                projection.roles.map((role) => role.status),
                everyElement('completed'),
              );
              for (final (index, result) in projection.roles.indexed) {
                final role = harness.registry.bindingsForCase(
                  harness.cases.first,
                )[index];
                final value = result.projection!.toJson();
                expect(
                  value['semanticDeclaration'],
                  docsAuthoredButtonDeclaration(role.recipe.selection),
                );
                expect(value['normalSceneFactoryCalls'], 1);
                expect(
                  value['sourceSha256'],
                  docsSurfaceJsonSha256(
                    jsonDecode(sourceLiterals[role.sourceRole]!),
                  ),
                );
                for (final flag in NativeDocsSceneFrameMount.unproved.keys) {
                  expect(value[flag], false);
                }
              }
              expect(caseGroup['queryCompleted'], true);
              expect(caseGroup['successfulQueryLiteral'], raw);
              expect(caseGroup['authoredCaseLiteral'], raw);
            }
            if (success) {
              expect(harness.rawCaseLiterals, [raw, raw]);
              expect(caseGroup['currentGuards'], 1);
            } else {
              expect(harness.rawCaseLiterals, [raw]);
              expect(caseGroup['currentGuards'], 0);
            }
          }
          for (final literal in harness.rawReplies) {
            final event = (jsonDecode(literal) as Map).cast<String, Object?>();
            if (event['namespace'] ==
                DocsOriginalRoleSourceOriginCommand.namespace) {
              expect(
                event.keys,
                orderedEquals([
                  'namespace',
                  'event',
                  'runId',
                  'originalKey',
                  'slot',
                  'payload',
                ]),
              );
              final expectedKeys = switch (event['event']) {
                'opened' => [
                  'schemaVersion',
                  'profile',
                  'sourceHead',
                  'sourceTree',
                  'manifestSha256',
                  'roleCasesSha256',
                  'groups',
                ],
                'origin-projection' || 'current' => ['projectionLiteral'],
                _ => ['sourcesLiteral', 'complete', 'normalOwnersRetired'],
              };
              expect(
                (event['payload']! as Map).keys,
                orderedEquals([
                  ...expectedKeys,
                  ...kDocsOriginalRoleSourceOriginUnprovedGates.keys,
                ]),
              );
            }
          }
          harness.restoreOwner();
          expect(mounted.frame.requireOwnersUnmounted, throwsStateError);
          await mounted.close();
          mounted.frame.requireOwnersUnmounted();
          if (success) {
            await setup.port.confirmNormalUnmount(tester);
            final closed = await tester.runAsync(
              () => harness.groupClosed.future.timeout(
                const Duration(seconds: 20),
              ),
            );
            expect((closed!['payload']! as Map)['normalOwnersRetired'], true);
            expect(setup.port.history()['completedGroups'], 1);
          } else {
            expect(setup.port.history()['closed'], true);
          }
          // Retired snapshots remain data. Constructor reads cannot revive.
          expect(jsonEncode(capture.toJson()), captureLiteral);
          expect(
            () => mounted!.frame.readOriginalRoleAuthoredButtonDeclaration(
              harness.registry.bindingsForCase(harness.cases.first).first,
            ),
            throwsStateError,
          );
        } finally {
          harness.restoreOwner();
          if (mounted != null) await mounted.close();
          await harness.close(tester);
        }
      },
      skip: !Platform.isMacOS,
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }
  for (final (tag, variant) in [
    ('SizeSpec', 'primary'),
    ('Card', 'primary'),
    for (final variant in kOriginalButtonVariantRowReferences.keys)
      ('VariantRow', variant),
  ]) {
    testWidgets(
      'authored normal $tag $variant retains exact constructor facts',
      (
        tester,
      ) async {
        final roleCase = _unitCase(tag, variantName: variant);
        final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
        final mounted = await _mount(
          tester,
          roleCase,
          originRegistry: registry,
        );
        final declarations = registry.bindingsForCase(roleCase);
        try {
          final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
          final captured = jsonEncode(capture.toJson());
          for (final declaration in declarations) {
            final read = mounted.frame.resolveRead(declaration);
            final owner = read.owner as NativeDocsOriginalButtonRoleSurface;
            final source = read.retainedSourceRecord;
            final literal = read.retainedSourceLiteral;
            final child = owner.button.child as coui.Text;
            final facts = mounted.frame
                .readOriginalRoleAuthoredButtonDeclaration(
                  declaration,
                );
            expect(
              facts,
              docsAuthoredButtonDeclaration(declaration.recipe.selection),
            );
            expect(facts, hasLength(21));
            expect(facts['size'], owner.button.size.name);
            expect(facts['childText'], child.data);
            expect(
              facts['leadingIconId'],
              variant == 'destructive' ? 'lucide:trash-2' : null,
            );
            final textInputs = (facts['childDeclaredInputs']! as Map)
                .cast<String, Object?>();
            expect(textInputs, hasLength(10));
            expect(textInputs.values, everyElement(isNull));
            facts['childText'] = 'changed returned data only';
            textInputs['style'] = 'changed returned data only';
            expect(child.data, declaration.recipe.selection.label);
            expect(child.style, isNull);
            expect(mounted.frame.resolveRead(declaration), same(read));
            expect(read.retainedSourceRecord, same(source));
            expect(read.retainedSourceLiteral, literal);
            expect(mounted.frame.normalFactoryCalls, 1);
          }
          expect(
            mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
              declarations.first,
            ),
            docsAuthoredButtonDeclaration(declarations.first.recipe.selection),
          );
          expect(jsonEncode(capture.toJson()), captured);
          mounted.frame.revoke();
          expect(
            () => mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
              declarations.first,
            ),
            throwsStateError,
          );
          expect(mounted.frame.requireOwnersUnmounted, throwsStateError);
        } finally {
          await mounted.close();
        }
        mounted.frame.requireOwnersUnmounted();
        expect(
          () => mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
            declarations.first,
          ),
          throwsStateError,
        );
        expect(mounted.frame.normalFactoryCalls, 1);
      },
    );
  }
  for (final tag in ['SizeSpec', 'Card', 'VariantRow']) {
    testWidgets('authored $tag requires the completed normal role read', (
      tester,
    ) async {
      final roleCase = _unitCase(tag);
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final declaration = registry.bindingsForCase(roleCase).first;
      final mounted = await _mount(tester, roleCase, originRegistry: registry);
      try {
        expect(mounted.frame.originalRoleOwnerRegistered(declaration), false);
        expect(mounted.frame.originalRoleSourceLiteral(declaration), isNull);
        expect(
          () => mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
            declaration,
          ),
          throwsStateError,
        );
        expect(mounted.frame.normalFactoryCalls, 1);
      } finally {
        await mounted.close();
      }
    });
    testWidgets('authored $tag rejects a copied equal declaration', (
      tester,
    ) async {
      final roleCase = _unitCase(tag);
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final mounted = await _mount(tester, roleCase, originRegistry: registry);
      try {
        final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
        final history = jsonEncode(capture.toJson());
        final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
        final foreign = DocsOriginalButtonRoleRegistry(
          cases: [copy],
        ).bindingsForCase(copy).first;
        expect(
          () =>
              mounted.frame.readOriginalRoleAuthoredButtonDeclaration(foreign),
          throwsStateError,
        );
        expect(
          () => mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
            registry.bindingsForCase(roleCase).first,
          ),
          throwsStateError,
        );
        expect(jsonEncode(capture.toJson()), history);
        expect(mounted.frame.normalFactoryCalls, 1);
      } finally {
        await mounted.close();
      }
    });
  }
  testWidgets('later authored SizeSpec owner failure retains prior history', (
    tester,
  ) async {
    final roleCase = _unitCase('SizeSpec');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final declarations = registry.bindingsForCase(roleCase);
    final mounted = await _mount(tester, roleCase, originRegistry: registry);
    final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
    final captureHistory = jsonEncode(capture.toJson());
    final root = mounted.origin!..acceptRoleOrigin(declarations.first, slot: 0);
    final accepted = root.acceptedReads[declarations.first]!;
    final literal = accepted.sourceLiteral;
    final firstFacts = mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
      declarations.first,
    );
    final firstFactsLiteral = jsonEncode(firstFacts);
    final lastRead = mounted.frame.resolveRead(declarations.last);
    final lastOwner = lastRead.owner as NativeDocsOriginalButtonRoleSurface;
    final originalText = lastOwner.text.text;
    try {
      // Change the last owner's real paragraph after the earlier accepted read.
      lastOwner.text.text = const widgets.TextSpan(text: 'stale last owner');
      await tester.pumpAndSettle();
      expect(
        () => mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
          declarations.last,
        ),
        throwsStateError,
      );
      lastOwner.text.text = originalText;
      await tester.pumpAndSettle();
      expect(
        () => mounted.frame.readOriginalRoleAuthoredButtonDeclaration(
          declarations.first,
        ),
        throwsStateError,
      );
      expect(accepted.history.toJson()['status'], 'accepted');
      expect(accepted.sourceLiteral, literal);
      expect(jsonEncode(firstFacts), firstFactsLiteral);
      expect(
        firstFacts,
        docsAuthoredButtonDeclaration(declarations.first.recipe.selection),
      );
      expect(jsonEncode(capture.toJson()), captureHistory);
      expect(mounted.frame.originalButtonRoleRecordsHistory, hasLength(6));
      expect(mounted.frame.normalFactoryCalls, 1);
    } finally {
      lastOwner.text.text = originalText;
      await mounted.close();
    }
  });
  for (final tag in ['SizeSpec', 'Card', 'VariantRow']) {
    testWidgets(
      'compiled $tag lifecycle checks actual unmount after revocation',
      (
        tester,
      ) async {
        final roleCase = _unitCase(tag);
        final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
        final unstarted = _createOriginalRoleFrame(roleCase, registry)
          ..requireUnstarted()
          ..revoke();
        expect(unstarted.requireUnstarted, throwsStateError);
        final mounted = await _mount(
          tester,
          roleCase,
          originRegistry: registry,
        );
        mounted.frame.bindOriginalButtonRoles(roleCase);
        final declaration = registry.bindingsForCase(roleCase).first;
        mounted.frame.requireOriginalRoleCurrent(declaration);
        expect(mounted.frame.requireUnstarted, throwsStateError);
        expect(mounted.frame.requireOwnersUnmounted, throwsStateError);
        mounted.frame.revoke();
        expect(
          () => mounted.frame.requireOriginalRoleCurrent(declaration),
          throwsStateError,
        );
        expect(mounted.frame.requireOwnersUnmounted, throwsStateError);
        await mounted.close();
        mounted.frame.requireOwnersUnmounted();
        expect(mounted.frame.normalFactoryCalls, 1);
      },
    );
  }
  for (final tag in ['SizeSpec', 'Card']) {
    testWidgets('prefactory $tag Root accepts every exact original role', (
      tester,
    ) async {
      final roleCase = _unitCase(tag);
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final declarations = registry.bindingsForCase(roleCase);
      final mounted = await _mount(tester, roleCase, originRegistry: registry);
      final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
      _requireCompleted(capture, roleCase);
      final captureHistory = jsonEncode(capture.toJson());
      final ports = [
        for (final declaration in declarations)
          mounted.frame.resolveRead(declaration),
      ];
      final count = tag == 'SizeSpec' ? 6 : 1;
      expect(declarations, hasLength(count));
      expect(
        mounted.frame.originalRoleDeclarations.clear,
        throwsUnsupportedError,
      );
      expect(
        Set<Object>.identity()..addAll(ports.map((port) => port.owner)),
        hasLength(count),
      );
      expect(
        Set<Object>.identity()..addAll(ports.map((port) => port.readIdentity)),
        hasLength(count),
      );
      expect(
        Set<Object>.identity()..addAll(ports.map((port) => port.request)),
        hasLength(count),
      );
      for (final (index, declaration) in declarations.indexed) {
        final port = ports[index];
        final surface = port.owner as NativeDocsOriginalButtonRoleSurface;
        final read =
            port.readIdentity as NativeDocsOriginalButtonRoleSurfaceRead;
        expect(port.originalInput, same(mounted.frame.originalTag));
        expect(port.originalReturn, same(ports.first.originalReturn));
        expect(port.bodyWitness, same(ports.first.bodyWitness));
        expect(surface.recipe, same(roleCase.roles[index]));
        expect(port.request, same(declaration.request));
        expect(read.surface, same(surface));
        expect(port.retainedSourceRecord, same(read.record));
        expect(
          capture.records[declaration.sourceRole]!.toJson(),
          read.record.toJson(),
        );
        expect(
          surface.read(
            actualPhase: 'actual-original-Native-docs-Button-role-read',
            request: declaration.request,
          ),
          same(read),
        );
      }
      final root = mounted.origin!;
      final diagnostic = root.acceptOrigin(slot: 0);
      expect(diagnostic['complete'], true);
      final rows = (diagnostic['roles']! as List).cast<Map<String, Object?>>();
      expect(
        rows.map((row) => row['sourceRole']),
        declarations.map((declaration) => declaration.sourceRole),
      );
      expect(root.acceptedSources, hasLength(count));
      for (final (index, declaration) in declarations.indexed) {
        final source = root.acceptedSources[declaration]!;
        expect(source.sourceRecord, same(ports[index].retainedSourceRecord));
        expect(source.originalRequest, same(declaration.request));
        expect(
          (rows[index]['transaction']! as Map)['sourceRole'],
          declaration.sourceRole,
        );
        expect(
          DocsNativeSourceOriginProjection.fromJson(
            rows[index]['projection'],
          ).fields,
          hasLength(PropertyField.values.length),
        );
      }
      root.requireOriginsCurrent();
      expect(mounted.frame.bindOriginalButtonRoles(roleCase), same(capture));
      expect(jsonEncode(capture.toJson()), captureHistory);
      expect(mounted.frame.normalFactoryCalls, 1);
      await mounted.close();
      expect(root.requireOriginsCurrent, throwsStateError);
      for (final port in ports) {
        expect(port.requireCurrent, throwsStateError);
      }
      expect(jsonEncode(capture.toJson()), captureHistory);
      expect(root.history()['complete'], false);
      expect(
        root.acceptedReads.values.map(
          (accepted) => accepted.history.toJson()['status'],
        ),
        everyElement('accepted'),
      );
    });
  }
  for (final invalid in [
    'empty',
    'missing',
    'reordered',
    'duplicate',
    'foreign',
  ]) {
    test('prefactory SizeSpec rejects $invalid declaration roster', () {
      final roleCase = _unitCase('SizeSpec');
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final declarations = registry.bindingsForCase(roleCase);
      final foreignRegistry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final foreign = foreignRegistry.bindingsForCase(roleCase);
      final invalidDeclarations = switch (invalid) {
        'empty' => <DocsOriginalButtonRoleDeclaration>[],
        'missing' => declarations.sublist(0, declarations.length - 1),
        'reordered' => declarations.reversed.toList(),
        'duplicate' => [declarations.first, ...declarations.take(5)],
        _ => [declarations.first, foreign[1], ...declarations.skip(2)],
      };
      expect(
        () => NativeDocsSceneFrameMount(
          originalTag: _tag(roleCase),
          originalRoleDeclarations: invalidDeclarations,
        ),
        throwsStateError,
      );
    });
  }
  for (final tag in ['SizeSpec', 'Card']) {
    test('prefactory $tag rejects copied equal source declarations', () {
      final roleCase = _unitCase(tag);
      final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
      final foreignRegistry = DocsOriginalButtonRoleRegistry(cases: [copy]);
      expect(
        () => NativeDocsSceneFrameMount(
          originalTag: _tag(roleCase),
          originalRoleDeclarations: foreignRegistry.bindingsForCase(copy),
        ),
        throwsStateError,
      );
    });
  }
  testWidgets(
    'SizeSpec sibling request failure retains earlier accepted history',
    (
      tester,
    ) async {
      final roleCase = _unitCase('SizeSpec');
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final declarations = registry.bindingsForCase(roleCase);
      final mounted = await _mount(tester, roleCase, originRegistry: registry);
      final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
      final captureHistory = jsonEncode(capture.toJson());
      final first = mounted.frame.resolveRead(declarations.first);
      final second = mounted.frame.resolveRead(declarations[1]);
      final firstRead =
          first.readIdentity as NativeDocsOriginalButtonRoleSurfaceRead;
      final secondSurface = second.owner as NativeDocsOriginalButtonRoleSurface;
      expect(
        () => firstRead.requireFor(secondSurface, declarations.first.request),
        throwsStateError,
      );
      first.requireCurrent();
      second.requireCurrent();
      final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
      final foreign = DocsOriginalButtonRoleRegistry(
        cases: [copy],
      ).bindingsForCase(copy).first;
      expect(() => mounted.frame.resolveRead(foreign), throwsStateError);
      expect(
        () => mounted.frame.prepareOriginalRoleClaim(
          declaration: foreign,
          publishRawSource: (_) {},
        ),
        throwsStateError,
      );
      final root = mounted.origin!
        ..acceptRoleOrigin(declarations.first, slot: 0);
      final accepted = root.acceptedReads[declarations.first]!;
      final literal = accepted.sourceLiteral;
      expect(
        () => secondSurface.read(
          actualPhase: 'actual-original-Native-docs-Button-role-read',
          request: declarations.first.request,
        ),
        throwsStateError,
      );
      expect(() => root.acceptOrigin(slot: 0), throwsStateError);
      expect(
        root.acceptedSources[declarations.first]!.requireCurrent,
        throwsStateError,
      );
      expect(accepted.history.toJson()['status'], 'accepted');
      expect(accepted.sourceLiteral, literal);
      final history = root.history();
      expect(history['complete'], false);
      final rows = (history['roles']! as List).cast<Map<String, Object?>>();
      expect(rows, hasLength(6));
      expect(rows.first['status'], 'accepted-live-origin');
      expect(rows[1]['status'], 'failed-origin');
      expect((rows[1]['transaction']! as Map)['status'], 'failed');
      expect(rows[1]['sourceLiteral'], second.retainedSourceLiteral);
      expect(
        rows.skip(2).map((row) => row['sourceLiteral']),
        everyElement(isNotNull),
      );
      expect(jsonEncode(capture.toJson()), captureHistory);
      expect(mounted.frame.originalButtonRoleRecordsHistory, hasLength(6));
      expect(mounted.frame.normalFactoryCalls, 1);
    },
  );
  testWidgets(
    'socket actor retains a registered role whose actual padding read failed',
    (tester) async {
      // Real socket and normal frames; this same-process unit parent does not
      // establish the external canonical parent's kernel/launch qualification.
      final cases = <DocsOriginalButtonRoleCase>[
        for (final name in [
          'SizeSpec',
          'Card',
          ...kOriginalButtonVariantRowReferences.keys,
        ])
          for (final dark in [false, true])
            for (final style in coui.CoreSurfaceStyleId.values)
              _unitCase(
                name == 'SizeSpec' || name == 'Card' ? name : 'VariantRow',
                variantName: name,
                dark: dark,
                style: style,
              ),
      ];
      final registry = DocsOriginalButtonRoleRegistry(cases: cases);
      const runId = 'synthetic-socket-contract-with-real-Native-owners';
      late final Completer<String> rawFailure;
      Directory? directory;
      ServerSocket? server;
      Socket? parent;
      StreamSubscription<Socket>? listener;
      StreamSubscription<String>? reader;
      _ExternalOriginalRoleSetup? external;
      NativeDocsOriginalRoleCapturePort? connectedPort;
      _Mount? mounted;
      RenderPadding? changedPadding;
      widgets.EdgeInsetsGeometry? originalPadding;
      try {
        await tester.runAsync(() async {
          // This completion belongs to the same real IO zone as the socket.
          rawFailure = Completer<String>();
          final owned = directory = await Directory.systemTemp.createTemp(
            'coui-role-socket-',
          );
          final address = '${owned.path}/root.sock';
          final input = File('${owned.path}/unit-input.json')
            ..writeAsStringSync('{"kind":"synthetic-unit-pin-not-a-manifest"}');
          final bytes = input.readAsBytesSync();
          final file = File('${owned.path}/root-config.json')
            ..writeAsStringSync(
              jsonEncode({
                'schemaVersion': 2,
                'namespace': DocsOriginalRoleSourceOriginCommand.namespace,
                'profile': DocsOriginalRoleSourceOriginGroup.profile,
                'runId': runId,
                'socketPath': address,
                'deadlineUnixMilliseconds':
                    DateTime.now().millisecondsSinceEpoch + 180000,
                'cleanupMilliseconds': 5000,
                'sourceHead': 'a' * 40,
                'sourceTree': 'b' * 40,
                'manifestSha256': docsSurfaceBytesSha256(bytes),
                'roleCasesSha256': 'c' * 64,
                'sceneFrameContext': _profile.toJson(),
              }),
            );
          external = _ExternalOriginalRoleSetup(
            configuration: NativeDocsOriginalRoleRootConfiguration.read(
              path: file.path,
              sha256: docsSurfaceBytesSha256(file.readAsBytesSync()),
            ),
            registry: registry,
            manifest: input,
            manifestBytes: bytes,
          );
          final selected = server = await ServerSocket.bind(
            InternetAddress(address, type: InternetAddressType.unix),
            0,
          );
          listener = selected.listen((socket) {
            parent = socket;
            void command(DocsOriginalRoleSourceOriginOperation operation) {
              final run =
                  operation == DocsOriginalRoleSourceOriginOperation.open;
              socket.writeln(
                jsonEncode(
                  DocsOriginalRoleSourceOriginCommand(
                    operation: operation,
                    runId: runId,
                    originalKey: run ? null : cases.first.originalKey,
                    slot: run ? null : 0,
                  ).toJson(),
                ),
              );
            }

            reader = socket
                .cast<List<int>>()
                .transform(utf8.decoder)
                .transform(const LineSplitter())
                .listen(
                  (literal) {
                    final event = (jsonDecode(literal) as Map)
                        .cast<String, Object?>();
                    if (event['event'] == 'opened') {
                      command(DocsOriginalRoleSourceOriginOperation.startGroup);
                    } else if (event['event'] == 'error') {
                      // Retain the actual reply before sources decoding.
                      final actual =
                          (event['payload']! as Map)['sourcesLiteral']!
                              as String;
                      if (!rawFailure.isCompleted) rawFailure.complete(actual);
                    }
                  },
                  onError: (Object error, StackTrace stack) {
                    if (!rawFailure.isCompleted) {
                      rawFailure.completeError(error, stack);
                    }
                  },
                );
            command(DocsOriginalRoleSourceOriginOperation.open);
          });
          return true;
        });
        final setup = external!;
        await setup.connect(tester);
        connectedPort = setup.port;
        final owner = await setup.start(tester, 0);
        mounted = await _mount(
          tester,
          cases.first,
          originRegistry: registry,
          externalOwner: owner,
        );
        expect(mounted.origin, isNull);
        List<widgets.Element> children(widgets.Element element) {
          final result = <widgets.Element>[];
          element.visitChildren(result.add);
          return result;
        }

        final normal = tester.element(find.byType(FlutterDocsSizeSpec));
        final preview = children(children(normal).single).first;
        final wrap = children(children(preview).single).single;
        final last = children(children(wrap).last).first;
        final paint =
            nativeButtonProductionPaint(
                  last,
                  last.widget as coui.Button,
                ).findRenderObject()!
                as RenderDecoratedBox;
        final padding = changedPadding = paint.child! as RenderPadding;
        originalPadding = padding.padding;
        final resolved = padding.padding.resolve(padding.textDirection);
        padding.padding = widgets.EdgeInsets.fromLTRB(
          resolved.left + 1,
          resolved.top,
          resolved.right - 1,
          resolved.bottom,
        );
        await tester.pumpAndSettle();
        Object? failure;
        try {
          mounted.frame.bindOriginalButtonRoles(cases.first);
        } on Object catch (error) {
          failure = error;
        }
        expect(failure, isStateError);
        final declarations = registry.bindingsForCase(cases.first);
        expect(mounted.frame.originalButtonRoleRecordsHistory, hasLength(5));
        expect(
          mounted.frame.originalRoleOwnerRegistered(declarations.last),
          true,
        );
        expect(
          mounted.frame.originalRoleSourceLiteral(declarations.last),
          isNull,
        );
        expect(
          () => mounted!.frame.readOriginalRoleAuthoredButtonDeclaration(
            declarations.last,
          ),
          throwsStateError,
        );
        await setup.port.reportFailure(tester, failure!);
        final literal = await tester.runAsync(
          () => rawFailure.future.timeout(
            const Duration(seconds: 20),
          ),
        );
        if (literal == null) {
          final Object? error = tester.takeException();
          Error.throwWithStackTrace(
            error ?? StateError('Actual Root error reply did not arrive.'),
            StackTrace.current,
          );
        }
        final sources = DocsOriginalRoleSourceOriginSources.fromJson(
          jsonDecode(literal),
          expectedGroup: setup.groups.first,
        );
        expect(
          sources.roles.take(5).map((role) => role.status),
          everyElement('completed'),
        );
        expect(
          sources.roles.take(5).map((role) => role.sourceLiteral),
          everyElement(isNotNull),
        );
        final lastSource = sources.roles.last;
        expect(lastSource.status, 'failed');
        expect(lastSource.history!['status'], 'registered');
        expect(lastSource.sourceLiteral, isNull);
        expect(lastSource.failure, isNotEmpty);
        expect(sources.failure, isNotEmpty);
        expect(setup.port.history()['closed'], true);
        expect(setup.frames.first.normalFactoryCalls, 1);
        expect(
          setup.frames.skip(1).map((frame) => frame.normalFactoryCalls),
          everyElement(0),
        );
      } finally {
        if (changedPadding != null && originalPadding != null) {
          changedPadding.padding = originalPadding;
          await tester.pumpAndSettle();
        }
        if (mounted != null) {
          await mounted.close();
          mounted.frame.requireOwnersUnmounted();
        }
        if (connectedPort != null) await connectedPort.dispose(tester);
        await tester.runAsync(() async {
          await reader?.cancel();
          parent?.destroy();
          await listener?.cancel();
          await server?.close();
          await directory?.delete(recursive: true);
          return true;
        });
      }
    },
    skip: !Platform.isMacOS,
    timeout: const Timeout(Duration(minutes: 3)),
  );
  testWidgets('later SizeSpec owner failure retains the five completed reads', (
    tester,
  ) async {
    final roleCase = _unitCase('SizeSpec');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final declarations = registry.bindingsForCase(roleCase);
    final mounted = await _mount(tester, roleCase, originRegistry: registry);
    List<widgets.Element> children(widgets.Element element) {
      final result = <widgets.Element>[];
      element.visitChildren(result.add);
      return result;
    }

    // Mutation fixture follows the normal SizeSpec return's declared edges.
    final normal = tester.element(find.byType(FlutterDocsSizeSpec));
    final column = children(normal).single;
    final preview = children(column).first;
    final padding = children(preview).single;
    final wrap = children(padding).single;
    final rows = children(wrap);
    expect(rows, hasLength(6));
    final last = children(rows.last).first;
    final button = last.widget as coui.Button;
    final paintElement = nativeButtonProductionPaint(last, button);
    final paint = paintElement.findRenderObject()! as RenderDecoratedBox;
    final parent = paint.parent! as RenderProxyBox;
    expect(parent.child, same(paint));
    // Substitute a foreign owner with the same extent through the real render
    // parent's setter. It never supplies any selected read or source evidence.
    final replacement = RenderConstrainedBox(
      additionalConstraints: widgets.BoxConstraints.tight(paint.size),
    );
    try {
      parent.child = replacement;
      await tester.pumpAndSettle();
      expect(
        () => mounted.frame.bindOriginalButtonRoles(roleCase),
        throwsStateError,
      );
    } finally {
      parent.child = paint;
      replacement.dispose();
      await tester.pumpAndSettle();
    }
    final history = mounted.frame.originalButtonRoleRecordsHistory;
    expect(
      history.keys,
      declarations.take(5).map((declaration) => declaration.sourceRole),
    );
    for (final declaration in declarations.take(5)) {
      final port = mounted.frame.resolveRead(declaration);
      expect(port.retainedSourceRecord, same(history[declaration.sourceRole]));
      expect(port.requireCurrent, throwsStateError);
    }
    expect(
      () => mounted.frame.resolveRead(declarations.last),
      throwsStateError,
    );
    expect(mounted.origin!.history()['complete'], false);
    expect(mounted.frame.normalFactoryCalls, 1);
  });
  testWidgets('live role requires Root enrollment before the normal factory', (
    tester,
  ) async {
    final roleCase = _unitCase('VariantRow');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final source = DocsOriginalNativeVariantRowSource.read(roleCase.scene);
    final frame = NativeDocsSceneFrameMount(
      originalTag: source.tag,
      originalVariantRowSource: source,
      originalRoleDeclarations: registry.bindingsForCase(roleCase),
    );
    addTearDown(frame.close);
    await tester.pumpWidget(
      coui.CoUIApp(
        theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
        scaling: .desktop,
        home: frame.widget,
      ),
    );
    expect(tester.takeException(), isStateError);
    expect(frame.normalFactoryCalls, 0);
    expect(frame.originalButtonRoleRecordsHistory, isEmpty);
    await tester.pumpWidget(const widgets.SizedBox.shrink());
  });
  test('prefactory declaration refuses an equal foreign parsed source', () {
    final roleCase = _unitCase('VariantRow');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
    final source = DocsOriginalNativeVariantRowSource.read(copy.scene);
    addTearDown(source.close);
    expect(
      () => NativeDocsSceneFrameMount(
        originalTag: source.tag,
        originalVariantRowSource: source,
        originalRoleDeclarations: registry.bindingsForCase(roleCase),
      ),
      throwsStateError,
    );
  });
  for (final variant in ['primary', 'destructive']) {
    testWidgets(
      'prefactory $variant role Root accepts the same real held normal read',
      (tester) async {
        final roleCase = _unitCase('VariantRow', variantName: variant);
        final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
        final declaration = registry.bindingForCase(roleCase);
        final mounted = await _mount(
          tester,
          roleCase,
          originRegistry: registry,
        );
        final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
        _requireCompleted(capture, roleCase);
        final port = mounted.frame.resolveRead(declaration);
        final surface = port.owner as NativeDocsOriginalButtonRoleSurface;
        final read =
            port.readIdentity as NativeDocsOriginalButtonRoleSurfaceRead;
        expect(port.originalInput, same(mounted.frame.originalTag));
        expect(
          find.byWidget(port.originalReturn as widgets.Widget),
          findsOneWidget,
        );
        expect(
          mounted.frame.originalRoleDeclarations.single,
          same(declaration),
        );
        expect(surface.recipe, same(roleCase.roles.single));
        expect(port.request, same(declaration.request));
        expect(port.request, same(roleCase.roles.single.request));
        expect(read.surface, same(surface));
        expect(port.retainedSourceRecord, same(read.record));
        expect(
          mounted.frame.originalButtonRoleRecordsHistory[declaration
              .sourceRole],
          same(read.record),
        );
        expect(
          surface.read(
            actualPhase: 'actual-original-Native-docs-Button-role-read',
            request: declaration.request,
          ),
          same(read),
        );
        final root = mounted.origin!;
        final diagnostic = root.acceptOrigin(slot: 0);
        final source = root.acceptedSources[declaration]!;
        final observation = read.record.observation;
        final width = observation.fields[PropertyField.widthPx.index];
        expect(width, isA<DocsObservedField>());
        expect(
          source.sourceFieldRejectionReason(
            request: declaration.request,
            observation: observation,
            field: width,
          ),
          isNull,
        );
        final projection = DocsNativeSourceOriginProjection.fromJson(
          ((diagnostic['roles']! as List).single as Map)['projection'],
        );
        expect(projection.fields, hasLength(PropertyField.values.length));
        for (final field in projection.fields) {
          expect(
            field.rejectionReason,
            source.sourceFieldRejectionReason(
              request: declaration.request,
              observation: observation,
              field: observation.fields[field.field.index],
            ),
          );
        }
        expect(mounted.frame.bindOriginalButtonRoles(roleCase), same(capture));
        expect(mounted.frame.resolveRead(declaration), same(port));
        expect(mounted.frame.normalFactoryCalls, 1);
        expect(
          () => mounted.frame.prepareOriginalRoleClaim(
            declaration: declaration,
            publishRawSource: (_) {},
          ),
          throwsStateError,
        );
        final history = jsonEncode(read.record.toJson());
        await mounted.close();
        expect(source.requireCurrent, throwsStateError);
        expect(port.requireCurrent, throwsStateError);
        expect(mounted.frame.resolveRead(declaration), same(port));
        expect(jsonEncode(port.retainedSourceRecord.toJson()), history);
      },
    );
  }
  testWidgets('prefactory role rejects equal case and foreign declaration', (
    tester,
  ) async {
    final roleCase = _unitCase('VariantRow');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final mounted = await _mount(tester, roleCase, originRegistry: registry);
    final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
    final foreignRegistry = DocsOriginalButtonRoleRegistry(cases: [copy]);
    final foreign = foreignRegistry.bindingForCase(copy);
    expect(() => mounted.frame.resolveRead(foreign), throwsStateError);
    expect(
      () => mounted.frame.bindOriginalButtonRoles(copy),
      throwsStateError,
    );
    expect(mounted.frame.originalButtonRoleRecordsHistory, isEmpty);
    expect(
      () => mounted.frame.bindOriginalButtonRoles(roleCase),
      throwsStateError,
    );
    expect(mounted.frame.normalFactoryCalls, 1);
  });
  testWidgets(
    'copied prefactory request prevents acceptance of held real read',
    (
      tester,
    ) async {
      final roleCase = _unitCase('VariantRow');
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final declaration = registry.bindingForCase(roleCase);
      final mounted = await _mount(tester, roleCase, originRegistry: registry);
      mounted.frame.bindOriginalButtonRoles(roleCase);
      final port = mounted.frame.resolveRead(declaration);
      final literal = port.retainedSourceLiteral;
      final pending = mounted.frame.prepareOriginalRoleClaim(
        declaration: declaration,
        publishRawSource: (_) {},
      );
      final surface = port.owner as NativeDocsOriginalButtonRoleSurface;
      final copy = DocsSurfaceCaptureRequest.fromJson(
        declaration.request.toJson(),
      );
      expect(
        () => surface.read(
          actualPhase: 'actual-original-Native-docs-Button-role-read',
          request: copy,
        ),
        throwsStateError,
      );
      expect(
        () => mounted.origin!.controller.accept(
          claim: pending,
          endpoint: mounted.frame,
          ownedChannel: mounted.origin!.channel,
        ),
        throwsStateError,
      );
      expect(pending.history.toJson()['status'], 'failed');
      expect(pending.history.toJson()['sourceLiteral'], literal);
      expect(port.retainedSourceLiteral, literal);
      expect(mounted.frame.normalFactoryCalls, 1);
    },
  );
  testWidgets('equal normal Button replacement retires accepted live origin', (
    tester,
  ) async {
    final roleCase = _unitCase('VariantRow');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final mounted = await _mount(tester, roleCase, originRegistry: registry);
    mounted.frame.bindOriginalButtonRoles(roleCase);
    mounted.origin!.acceptOrigin(slot: 0);
    final source = mounted.origin!.acceptedSources.values.single;
    final port = mounted.frame.resolveRead(registry.bindingForCase(roleCase));
    final surface = port.owner as NativeDocsOriginalButtonRoleSurface;
    final literal = port.retainedSourceLiteral;
    final element = surface.componentElement;
    try {
      element.owner!.buildScope(element, () {
        element.update(surface.button.copyWith());
      });
      expect(source.requireCurrent, throwsStateError);
    } finally {
      element.owner!.buildScope(element, () {
        element.update(surface.button);
      });
      await tester.pumpAndSettle();
    }
    expect(source.requireCurrent, throwsStateError);
    expect(port.requireCurrent, throwsStateError);
    expect(port.retainedSourceLiteral, literal);
    expect(mounted.frame.normalFactoryCalls, 1);
  });
  testWidgets('actual normal unmount prevents pending role acceptance', (
    tester,
  ) async {
    final roleCase = _unitCase('VariantRow');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final mounted = await _mount(tester, roleCase, originRegistry: registry);
    mounted.frame.bindOriginalButtonRoles(roleCase);
    final pending = mounted.frame.prepareOriginalRoleClaim(
      declaration: registry.bindingsForCase(roleCase).single,
      publishRawSource: (_) {},
    );
    final literal = pending.history.toJson()['sourceLiteral'];
    await tester.pumpWidget(const widgets.SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(
      () => mounted.origin!.controller.accept(
        claim: pending,
        endpoint: mounted.frame,
        ownedChannel: mounted.origin!.channel,
      ),
      throwsStateError,
    );
    expect(pending.history.toJson()['status'], 'failed');
    expect(pending.history.toJson()['sourceLiteral'], literal);
    expect(mounted.frame.normalFactoryCalls, 1);
  });
  for (final tag in ['SizeSpec', 'Card']) {
    testWidgets(
      'original $tag normal caller collects field17 '
      'without changing root diagnostic',
      (tester) async {
        final roleCase = _unitCase(tag);
        final mounted = await _mount(tester, roleCase);
        final roots = mounted.frame.bindButtonPaintRoots();
        addTearDown(roots.close);
        final before = jsonEncode(roots.read());
        final capture = mounted.frame.bindOriginalButtonRoles(
          roleCase,
        );
        _requireCompleted(capture, roleCase);
        expect(jsonEncode(roots.read()), before);
        expect(
          mounted.frame.bindOriginalButtonRoles(roleCase),
          same(capture),
        );
        expect(mounted.frame.normalFactoryCalls, 1);
        final history = capture.records.map(
          (role, record) => MapEntry(role, record.toJson()),
        );
        await mounted.close();
        expect(
          () => mounted.frame.bindOriginalButtonRoles(
            roleCase,
          ),
          throwsStateError,
        );
        expect(
          capture.records.map(
            (role, record) => MapEntry(role, record.toJson()),
          ),
          history,
        );
      },
    );
  }
  for (final variantName in kOriginalButtonVariantRowReferences.keys) {
    for (final width in [480.0, 800.0]) {
      testWidgets(
        'original $variantName VariantRow normal responsive $width '
        'caller keeps whole body and field17',
        (tester) async {
          final roleCase = _unitCase('VariantRow', variantName: variantName);
          final mounted = await _mount(tester, roleCase, availableWidth: width);
          expect(
            mounted.frame.originalTag,
            same(mounted.frame.originalVariantRowSource!.tag),
          );
          final body = mounted.frame.originalTag.innerMarkdown!;
          expect(body.trim(), isNotEmpty);
          // Source-owned caption/body assertions, never owner selection.
          expect(find.text(variantName, findRichText: true), findsOneWidget);
          expect(
            find.textContaining(body.trim(), findRichText: true),
            findsOneWidget,
          );
          expect(mounted.frame.bindButtonPaintRoots, throwsUnsupportedError);
          final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
          _requireCompleted(capture, roleCase);
          expect(capture.records.keys, ['variant-$variantName.preview']);
          // Assertions on the one normal factory return, never owner selection.
          final actualButton = tester.widget<coui.Button>(
            find.byType(coui.Button),
          );
          expect(actualButton.child, isA<coui.Text>());
          expect(actualButton.trailing, isNull);
          if (variantName == 'destructive') {
            expect(actualButton.leading, isNotNull);
          } else {
            expect(actualButton.leading, isNull);
          }
          expect(
            roleCase.roles.single.selection.props['leading'],
            variantName == 'destructive' ? 'trash-2' : isNull,
          );
          expect(
            mounted.frame.bindOriginalButtonRoles(roleCase),
            same(capture),
          );
          expect(mounted.frame.normalFactoryCalls, 1);
          final history = capture.toJson();
          await mounted.close();
          expect(
            () => mounted.frame.bindOriginalButtonRoles(roleCase),
            throwsStateError,
          );
          expect(capture.toJson(), history);
        },
      );
    }
  }
  testWidgets(
    'primary normal role rejects an equal foreign case and stays retired',
    (tester) async {
      final roleCase = _unitCase('VariantRow');
      final mounted = await _mount(tester, roleCase);
      final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
      final history = capture.toJson();
      final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
      expect(
        () => mounted.frame.bindOriginalButtonRoles(copy),
        throwsStateError,
      );
      expect(
        () => mounted.frame.bindOriginalButtonRoles(roleCase),
        throwsStateError,
      );
      expect(capture.toJson(), history);
    },
  );
  testWidgets(
    'primary original caption declaration drift and restoration stay retired',
    (tester) async {
      final roleCase = _unitCase('VariantRow');
      final mounted = await _mount(tester, roleCase);
      final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
      final history = capture.toJson();
      final attrs = mounted.frame.originalTag.attributes;
      final name = attrs['name'];
      try {
        attrs['name'] = 'observed source declaration change';
        expect(
          () => mounted.frame.bindOriginalButtonRoles(roleCase),
          throwsStateError,
        );
      } finally {
        if (name == null) {
          attrs.remove('name');
        } else {
          attrs['name'] = name;
        }
      }
      expect(
        () => mounted.frame.bindOriginalButtonRoles(roleCase),
        throwsStateError,
      );
      expect(capture.toJson(), history);
    },
  );
  testWidgets(
    'primary original source witness closes live reads but preserves history',
    (tester) async {
      final roleCase = _unitCase('VariantRow');
      final mounted = await _mount(tester, roleCase);
      final capture = mounted.frame.bindOriginalButtonRoles(roleCase);
      final history = capture.toJson();
      mounted.frame.originalVariantRowSource!.close();
      expect(
        () => mounted.frame.bindOriginalButtonRoles(roleCase),
        throwsStateError,
      );
      expect(capture.toJson(), history);
    },
  );
  testWidgets('crossed SizeSpec and Card original cases are rejected', (
    tester,
  ) async {
    final mounted = await _mount(tester, _unitCase('SizeSpec'));
    expect(
      () => mounted.frame.bindOriginalButtonRoles(_unitCase('Card')),
      throwsStateError,
    );
    expect(mounted.frame.normalFactoryCalls, 1);
  });
  testWidgets('normal mounted theme must equal original role descriptor', (
    tester,
  ) async {
    final mounted = await _mount(tester, _unitCase('SizeSpec'));
    expect(
      () => mounted.frame.bindOriginalButtonRoles(
        _unitCase('SizeSpec', dark: true),
      ),
      throwsStateError,
    );
    expect(mounted.frame.normalFactoryCalls, 1);
  });
  testWidgets('equal foreign case cannot replace completed caller binding', (
    tester,
  ) async {
    final roleCase = _unitCase('Card');
    final mounted = await _mount(tester, roleCase);
    final capture = mounted.frame.bindOriginalButtonRoles(
      roleCase,
    );
    final history = capture.records.values.single.toJson();
    final foreign = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
    expect(
      () => mounted.frame.bindOriginalButtonRoles(foreign),
      throwsStateError,
    );
    expect(
      () => mounted.frame.bindOriginalButtonRoles(roleCase),
      throwsStateError,
    );
    expect(capture.records.values.single.toJson(), history);
  });
  testWidgets(
    'observed normal declaration mutation stays retired after restoration',
    (tester) async {
      final roleCase = _unitCase('SizeSpec');
      final mounted = await _mount(tester, roleCase);
      final capture = mounted.frame.bindOriginalButtonRoles(
        roleCase,
      );
      final history = capture.records.values
          .map((record) => record.toJson())
          .toList();
      final completedRows = mounted.frame.originalButtonRoleRecordsHistory;
      expect(completedRows.clear, throwsUnsupportedError);
      final attributes = mounted.frame.originalTag.attributes;
      final original = attributes['label'];
      try {
        attributes['label'] = 'observed changed source';
        expect(
          () => mounted.frame.bindOriginalButtonRoles(
            roleCase,
          ),
          throwsStateError,
        );
      } finally {
        if (original == null) {
          attributes.remove('label');
        } else {
          attributes['label'] = original;
        }
      }
      expect(
        () => mounted.frame.bindOriginalButtonRoles(
          roleCase,
        ),
        throwsStateError,
      );
      expect(
        capture.records.values.map((record) => record.toJson()).toList(),
        history,
      );
      expect(
        mounted.frame.originalButtonRoleRecordsHistory.values
            .map((record) => record.toJson())
            .toList(),
        history,
      );
      expect(mounted.frame.normalFactoryCalls, 1);
    },
  );
}
