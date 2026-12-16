import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/native_docs_tag.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';

import '../../../../packages/coui_flutter/test/parity/docs_original_button_role_surface.dart';
import '../../../../tool/parity/src/assets/local_icons.dart';
import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_native_source_origin_projection.dart';
import '../../../../tool/parity/src/model/docs_original_button_role_capture.dart';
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
import 'docs_scene_frame_raster.dart';

// Separate opt-in field-status output. No default PNG producer is changed.
const _casesPath = String.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_CASES',
);
const _outPath = String.fromEnvironment('COUI_DOCS_ORIGINAL_BUTTON_ROLE_OUT');
const _captureLiveOrigin = bool.fromEnvironment(
  'COUI_DOCS_ORIGINAL_BUTTON_ROLE_SOURCE_ORIGIN',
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
    required this.declaration,
    required DocsOriginalButtonRoleRegistry registry,
  }) {
    controller = DocsLiveSourceRunController(
      registry: registry,
      runId: '${declaration.request.captureId}:original-Native-role',
      registrations: [
        DocsLiveSourceEndpointRegistration(
          endpoint: frame,
          ownedChannel: channel,
        ),
      ],
    );
    frame.attachOriginalRoleEnrollment(
      controller.enrollmentFor(endpoint: frame, ownedChannel: channel),
    );
  }

  final NativeDocsSceneFrameMount frame;
  final DocsOriginalButtonRoleDeclaration declaration;
  final Object channel = Object();
  late final DocsLiveSourceRunController controller;
  DocsLiveSourceAcceptedSourceBinding? acceptedSource;
  String? publishedLiteral;

  Map<String, Object?> acceptOrigin({required int slot}) {
    final pending = frame.prepareOriginalRoleClaim(
      publishRawSource: (literal) => publishedLiteral = literal,
    );
    final accepted = controller.accept(
      claim: pending,
      endpoint: frame,
      ownedChannel: channel,
    );
    final source = acceptedSource = controller.bindAcceptedSource(accepted)
      ..requireCurrent();
    final read = frame.resolveRead(declaration);
    expect(source.sourceRecord, same(read.retainedSourceRecord));
    expect(source.originalRequest, same(declaration.recipe.request));
    expect(source.sourceLiteral, publishedLiteral);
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
      'originalEntryKey': declaration.key,
      'sourceRole': declaration.sourceRole,
      'status': 'accepted-live-origin',
      'sourceLiteral': source.sourceLiteral,
      'transaction': accepted.history.toJson(),
      'projection': projection.toJson(),
    };
    // Serialization can call model values. Revalidate after it, before dispose.
    final literal = jsonEncode(data);
    source.requireCurrent();
    return (jsonDecode(literal) as Map).cast<String, Object?>();
  }
}

Future<_Mount> _mount(
  WidgetTester tester,
  DocsOriginalButtonRoleCase roleCase, {
  double? availableWidth,
  DocsOriginalButtonRoleRegistry? originRegistry,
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
  final originalRow = roleCase.scene.tag == 'VariantRow'
      ? DocsOriginalNativeVariantRowSource.read(roleCase.scene)
      : null;
  final declaration = originRegistry != null && originalRow != null
      ? originRegistry.bindingForCase(roleCase)
      : null;
  final frame = NativeDocsSceneFrameMount(
    originalTag: originalRow?.tag ?? _tag(roleCase),
    originalVariantRowSource: originalRow,
    contextProfile: _profile,
    originalRoleDeclaration: declaration,
  );
  final origin = declaration == null
      ? null
      : _OriginalRoleRoot(
          frame: frame,
          declaration: declaration,
          registry: originRegistry!,
        );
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
        final captures = <DocsOriginalButtonRoleCapture>[];
        final closed = <Map<String, Object?>>[];
        final origins = <Map<String, Object?>>[];
        Object? primary;
        StackTrace? primaryStack;
        final cleanupErrors = <String>[];
        for (final (caseIndex, roleCase) in cases.indexed) {
          if (primary != null) break;
          _Mount? mounted;
          DocsOriginalButtonRoleCapture? candidate;
          Map<String, Object?>? restoration;
          Map<String, Object?>? origin;
          try {
            if (!listEquals(input.readAsBytesSync(), originalInput)) {
              throw StateError('Original role input bytes changed.');
            }
            mounted = await _mount(
              tester,
              roleCase,
              originRegistry: originRegistry,
            );
            candidate = mounted.frame.bindOriginalButtonRoles(
              roleCase,
            );
            _requireCompleted(candidate, roleCase);
            expect(mounted.frame.normalFactoryCalls, 1);
            mounted.frame.requireCurrent();
            if (originRegistry != null) {
              origin =
                  mounted.origin?.acceptOrigin(slot: caseIndex) ??
                  {
                    'originalEntryKey': roleCase.originalKey,
                    'sourceRoles': roleCase.roles
                        .map((role) => role.role)
                        .toList(),
                    'status': 'unsupported-origin',
                    'reason': 'ORIGINAL_SIZE_SPEC_CARD_ORIGIN_UNSUPPORTED',
                    'completedOriginalRoles': candidate.records.length,
                  };
              mounted.origin?.acceptedSource?.requireCurrent();
            }
          } on Object catch (error, stack) {
            primary = error;
            primaryStack = stack;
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
                  {
                    'originalEntryKey': roleCase.originalKey,
                    'sourceRoles': roleCase.roles
                        .map((role) => role.role)
                        .toList(),
                    'status': 'failed-origin',
                    'failure': primary?.toString(),
                    'sourceLiteral': mounted?.origin?.publishedLiteral,
                    'proposalFailure': mounted
                        ?.frame
                        .originalRoleProposalFailure
                        ?.toString(),
                    'abortFailure': mounted?.frame.originalRoleAbortFailure
                        ?.toString(),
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
                'schemaVersion': 1,
                'kind': 'historical-original-Native-Button-role-source-origin',
                'scope': 'compiled-producer-Root-controller-only',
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
                      'sourceRoles': cases[index].roles
                          .map((role) => role.role)
                          .toList(),
                      'status': 'not-attempted-origin',
                      'failure': primary?.toString(),
                    },
                ],
                ...NativeDocsSceneFrameMount.unproved,
              },
            );
          } on Object catch (error, stack) {
            retainPublicationFailure(error, stack);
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
  testWidgets('live role requires Root enrollment before the normal factory', (
    tester,
  ) async {
    final roleCase = _unitCase('VariantRow');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final source = DocsOriginalNativeVariantRowSource.read(roleCase.scene);
    final frame = NativeDocsSceneFrameMount(
      originalTag: source.tag,
      originalVariantRowSource: source,
      originalRoleDeclaration: registry.bindingForCase(roleCase),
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
        originalRoleDeclaration: registry.bindingForCase(roleCase),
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
        expect(mounted.frame.originalRoleDeclaration, same(declaration));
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
        final source = root.acceptedSource!;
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
          diagnostic['projection'],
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
          () =>
              mounted.frame.prepareOriginalRoleClaim(publishRawSource: (_) {}),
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
    final source = mounted.origin!.acceptedSource!;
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
