import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_app/src/markdown/docs_tag.dart';
import 'package:docs_core/internal/preview/flutter_stage.dart'
    show DocsStage, FlutterDocsSizeSpec;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/foundation.dart' show ValueNotifier, listEquals;
import 'package:flutter/rendering.dart' as rendering;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';

import '../../../../packages/coui_flutter/test/parity/docs_button_root_path.dart';
import '../../../../tool/parity/src/assets/local_icons.dart';
import '../../../../tool/parity/src/model/docs_scene_frame_context.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart'
    show docsSurfaceBytesSha256, docsSurfaceJsonSha256;
import '../../../../tool/parity/src/report/docs_scene_frame_pair.dart';
import 'docs_button_root_read.dart';
import 'docs_scene_frame_raster.dart';

// A separate opt-in artifact output.
// Ordinary tests retain their PNGs in memory.
// The existing producer CLI, capture directory and baselines are untouched.
const _out = String.fromEnvironment('COUI_DOCS_SCENE_FRAME_OUT');
const _ownedChildLayout = bool.fromEnvironment('COUI_DOCS_OWNED_CHILD_LAYOUT');
const _buttonPaintRoots = bool.fromEnvironment('COUI_DOCS_BUTTON_PAINT_ROOTS');
const _pairManifest = String.fromEnvironment('COUI_DOCS_SCENE_PAIR_MANIFEST');
const _pairContextName = String.fromEnvironment(
  'COUI_DOCS_SCENE_PAIR_CONTEXT_PROFILE',
);
const _pairManifestSha = String.fromEnvironment(
  'COUI_DOCS_SCENE_PAIR_MANIFEST_SHA256',
);
const _pairCapturedDir = String.fromEnvironment(
  'COUI_DOCS_SCENE_PAIR_CAPTURED_DIR',
);
const _pairSourceRoot = String.fromEnvironment(
  'COUI_DOCS_SCENE_PAIR_SOURCE_ROOT',
);
const _pairSourceHead = String.fromEnvironment(
  'COUI_DOCS_SCENE_PAIR_SOURCE_HEAD',
);
const _pairSourceTree = String.fromEnvironment(
  'COUI_DOCS_SCENE_PAIR_SOURCE_TREE',
);

// Exact text-face declarations from docs_app and coui_flutter pubspecs.
// These are normal family names and asset keys, not pixel-selected substitutes.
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

const _tags = [
  'Preview',
  'Anatomy',
  'VariantRow',
  'Playground',
  'SizeSpec',
  'Card',
];
const _units = {
  'Preview': 'registry-scene-frame',
  'Anatomy': 'registry-scene-frame',
  'VariantRow': 'registry-scene-frame',
  'Playground': 'documentation-playground-stage',
  'SizeSpec': 'documentation-size-preview-frame',
  'Card': 'whole-documentation-card',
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

DocsTag _originalTag(String name, {String component = 'button'}) {
  final source = File(
    '../../docs_core/content/components/$component.md',
  ).readAsStringSync();
  final tags = <DocsTag>[];
  void visit(String markdown) {
    for (final match in findDocsTags(markdown)) {
      tags.add(match.tag);
      final body = match.tag.innerMarkdown;
      if (body != null) visit(body);
    }
  }

  visit(source);
  return tags.singleWhere(
    (tag) =>
        tag.name == name &&
        switch (name) {
          'Anatomy' => tag.attributes['demo'] == '$component/anatomy',
          'VariantRow' =>
            tag.attributes['component'] == component &&
                tag.attributes['name'] == 'primary',
          'Card' =>
            tag.attributes['component'] == component &&
                tag.attributes['title'] == 'rectangle',
          _ => tag.attributes['component'] == component,
        },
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

List<Map<String, Object?>> _expectMountedNormalIcons(
  WidgetTester tester, {
  required bool originalPreview,
}) {
  final recorded = <Map<String, Object?>>[];
  var externalLinks = 0;
  final mounted = find.byWidgetPredicate(
    (widget) => widget is coui.Icon,
    skipOffstage: false,
  );
  for (final element in mounted.evaluate()) {
    final icon = element.widget as coui.Icon;
    final id = icon.icon.id;
    if (id == coui.LucideIcons.externalLink.id) {
      externalLinks++;
    }
    final data =
        coui.IconResolver.instance.get(id) ??
        (throw StateError('The original mounted icon is unresolved: $id'));
    // Inspect only the public return of this actual mounted Icon element.
    // Its normal source paints a child when resolved, or an empty box while
    // loading. This does not read State or substitute a glyph.
    final returned = <widgets.Element>[];
    element.visitChildElements(returned.add);
    expect(returned, hasLength(1), reason: 'Original Icon return: $id');
    final box = returned.single.widget;
    expect(box, isA<widgets.SizedBox>(), reason: 'Original Icon box: $id');
    expect(
      (box as widgets.SizedBox).child,
      isNotNull,
      reason: 'The original mounted Icon must paint its resolved child: $id',
    );
    recorded.add({
      'id': id,
      'bodySHA256': docsSurfaceBytesSha256(utf8.encode(data.body)),
      'width': data.width,
      'height': data.height,
    });
  }
  if (originalPreview) {
    expect(
      externalLinks,
      1,
      reason: 'The original Preview external-link glyph',
    );
  }
  return List<Map<String, Object?>>.unmodifiable(recorded);
}

Future<void> _mount(
  WidgetTester tester,
  NativeDocsSceneFrameMount frame, {
  bool bind = true,
  double physicalWidth = 800,
  widgets.Widget Function(widgets.Widget)? testHost,
}) async {
  final incomingPhysicalSize = tester.view.physicalSize;
  final incomingDevicePixelRatio = tester.view.devicePixelRatio;
  addTearDown(() {
    tester.view.physicalSize = incomingPhysicalSize;
    tester.view.devicePixelRatio = incomingDevicePixelRatio;
  });
  final profile = frame.contextProfile;
  if (profile != null && physicalWidth != profile.logicalWidth) {
    throw StateError('The predeclared six-scene width cannot be fitted.');
  }
  tester.view.physicalSize = profile == null
      ? widgets.Size(physicalWidth, 1200)
      : widgets.Size(
          profile.logicalWidth * profile.devicePixelRatio,
          profile.logicalHeight * profile.devicePixelRatio,
        );
  tester.view.devicePixelRatio = profile?.devicePixelRatio ?? 1;
  addTearDown(frame.close);
  await tester.pumpWidget(
    coui.CoUIApp(
      theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
      scaling: .desktop,
      locale: profile == null ? null : const widgets.Locale('ko'),
      supportedLocales: profile == null
          ? const [widgets.Locale('en', 'US')]
          : const [widgets.Locale('ko')],
      home: widgets.SingleChildScrollView(
        child: testHost?.call(frame.widget) ?? frame.widget,
      ),
    ),
  );
  if (profile == null) {
    await tester.pumpAndSettle();
  } else {
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );
  }
  if (bind) frame.bindCurrent();
}

void _writeOwnedChildLayouts(List<Map<String, Object?>> rows) {
  if (!_ownedChildLayout || _out.isEmpty) return;
  File('$_out/owned-child-layout.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'observations': rows,
      'scope': 'original-mounted-child-layout-only',
      'shapingLocaleProved': false,
      'fontIdentityProved': false,
      ...NativeDocsSceneFrameMount.unproved,
    }),
    flush: true,
  );
}

void _writeButtonPaintRoots(List<Map<String, Object?>> rows) {
  if (!_buttonPaintRoots || _out.isEmpty) return;
  File('$_out/button-paint-roots.json')
    ..createSync(exclusive: true)
    ..writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'observations': rows,
        'scope': 'original-Button-own-render-roots-and-decoration-only',
        ...NativeDocsButtonRootRead.unproved,
      }),
      flush: true,
    );
}

List<widgets.Element> _directChildren(widgets.Element element) {
  final children = <widgets.Element>[];
  element.visitChildren(children.add);
  return children;
}

({widgets.Element padding, widgets.Element caption}) _firstSizeRoleElements(
  WidgetTester tester,
) {
  // The exact normal registry return, then its declared first row's slots.
  // This negative-control lookup does not select text by value or box size.
  final normal = tester.element(find.byType(FlutterDocsSizeSpec));
  final column = _directChildren(normal).single;
  final preview = _directChildren(column).first;
  final padding = _directChildren(preview).single;
  final wrap = _directChildren(padding).single;
  final row = _directChildren(wrap).first;
  return (padding: padding, caption: _directChildren(row)[1]);
}

({
  widgets.Element frame,
  List<({String role, widgets.Element element, coui.Button button})> roots,
})
_sizeButtonRoles(WidgetTester tester) {
  final normal = tester.element(find.byType(FlutterDocsSizeSpec));
  final column = _directChildren(normal).single;
  final frame = _directChildren(column)[0];
  final wrap = _directChildren(_directChildren(frame).single).single;
  final rows = _directChildren(wrap);
  return (
    frame: frame,
    roots: [
      for (final (index, row) in rows.indexed)
        (
          role: 'size-row:$index.preview',
          element: _directChildren(row)[0],
          button: _directChildren(row)[0].widget as coui.Button,
        ),
    ],
  );
}

Future<Map<String, Object?>> _restoreDeclaredSceneView(
  WidgetTester tester,
  widgets.Size incomingPhysicalSize,
  double incomingDevicePixelRatio, {
  List<String>? cleanupErrors,
}) async {
  Object? primary;
  StackTrace? primaryStack;
  void retain(Object error, StackTrace stack) {
    cleanupErrors?.add(error.toString());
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
    if (error != null) throw StateError('Normal unmount failed: $error');
  } on Object catch (error, stack) {
    retain(error, stack);
  }
  // A failed unmount or setter must not prevent later restoration attempts.
  try {
    tester.view.physicalSize = incomingPhysicalSize;
  } on Object catch (error, stack) {
    retain(error, stack);
  }
  try {
    tester.view.devicePixelRatio = incomingDevicePixelRatio;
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
      throw StateError('Native view restoration failed: $error');
    }
    if (tester.view.physicalSize != incomingPhysicalSize ||
        tester.view.devicePixelRatio != incomingDevicePixelRatio) {
      throw StateError('Incoming observable Native view was not restored.');
    }
  } on Object catch (error, stack) {
    retain(error, stack);
  }
  if (primary != null) Error.throwWithStackTrace(primary!, primaryStack!);
  return {
    'physicalSize': {
      'width': incomingPhysicalSize.width,
      'height': incomingPhysicalSize.height,
    },
    'devicePixelRatio': incomingDevicePixelRatio,
    'incomingObservableViewRestored': true,
    'hiddenOverrideIdentityProved': false,
    'fontRegistryRestorationClaimed': false,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (_pairContextName.isNotEmpty && _pairManifest.isEmpty) {
    throw ArgumentError('Six-scene context requires the original pair entry.');
  }
  if (const [
    _pairManifest,
    _pairManifestSha,
    _pairCapturedDir,
    _pairSourceRoot,
    _pairSourceHead,
    _pairSourceTree,
  ].any((value) => value.isNotEmpty)) {
    _registerOriginalPairCaptures();
    return;
  }
  _NormalDocsFontReadiness? normalFontReadiness;
  Map<String, Object?>? normalIconReadiness;
  setUpAll(() async {
    normalFontReadiness = await _loadNormalDocsFonts();
    normalIconReadiness = _loadNormalDocsIcons();
  });
  final recorded = <Map<String, Object?>>[];
  final ownedChildLayouts = <Map<String, Object?>>[];
  final buttonPaintRoots = <Map<String, Object?>>[];
  setUpAll(() {
    if (_out.isEmpty) return;
    if (!_out.startsWith('/') ||
        _out.split('/').contains('..') ||
        FileSystemEntity.typeSync(_out, followLinks: false) !=
            FileSystemEntityType.notFound) {
      throw StateError(
        'Opt-in scene-frame output must be a fresh absolute path.',
      );
    }
    Directory(_out).createSync(recursive: true);
  });
  tearDownAll(() {
    final fonts = normalFontReadiness;
    final icons = normalIconReadiness;
    if (_out.isEmpty || fonts == null || icons == null) return;
    File('$_out/index.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'normalIconsResolvedBeforeFirstMount': true,
        'normalIconReadiness': icons,
        'normalFontsLoadedBeforeFirstMount': true,
        'normalFontReadiness': fonts.sourceFaces,
        'normalFontAliasReadiness': fonts.aliases,
        'normalDistinctSourceFaceCount': fonts.sourceFaces.length,
        'normalFontRegistrationCount':
            fonts.sourceFaces.length + fonts.aliases.length,
        'implementedTags': _tags,
        'completedLocalPngs': recorded.length,
        'captures': recorded,
        if (_buttonPaintRoots) 'buttonPaintRootsDiagnosticRequested': true,
        'wholeSixTagCaptureClaimed': false,
        ...NativeDocsSceneFrameMount.unproved,
      }),
    );
    _writeOwnedChildLayouts(ownedChildLayouts);
    _writeButtonPaintRoots(buttonPaintRoots);
  });

  for (final tag in _tags) {
    testWidgets('normal $tag frame owns its actual original PNG', (
      tester,
    ) async {
      final frame = NativeDocsSceneFrameMount(originalTag: _originalTag(tag));
      await _mount(tester, frame);
      final childLayout =
          _ownedChildLayout && const {'SizeSpec', 'Card'}.contains(tag)
          ? frame.bindOwnedChildLayout()
          : null;
      final paintRoots =
          _buttonPaintRoots && const {'SizeSpec', 'Card'}.contains(tag)
          ? frame.bindButtonPaintRoots()
          : null;
      if (paintRoots != null) addTearDown(paintRoots.close);
      final mountedIcons = _expectMountedNormalIcons(
        tester,
        originalPreview: tag == 'Preview',
      );
      if (tag == 'Anatomy') {
        // The normal app body, unlike the old capture fallback, keeps these.
        expect(find.text('Container', findRichText: true), findsOneWidget);
        expect(find.text('leading', findRichText: true), findsOneWidget);
        expect(find.text('child', findRichText: true), findsOneWidget);
        expect(find.text('trailing', findRichText: true), findsOneWidget);
      }
      final maybeCapture = await tester.runAsync(frame.capture);
      expect(maybeCapture, isNotNull);
      final capture = maybeCapture!;
      final png = capture.pngBytes;
      expect(png.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      final header = png.buffer.asByteData();
      final facts = capture.facts;
      expect(header.getUint32(16), facts['pixelWidth']);
      expect(header.getUint32(20), facts['pixelHeight']);
      expect(facts['sceneTag'], tag);
      expect(facts['logicalUnitId'], _units[tag]);
      expect(facts['wholeNormalBodyRemainsMounted'], true);
      final route = facts['declaredNormalRoute']! as Map;
      if (tag == 'VariantRow') {
        expect(route['captionAndMarkdownRemainMounted'], true);
        expect(route['variantLayout'], 'normal-wide-row');
        expect(find.text('primary', findRichText: true), findsOneWidget);
        expect(
          find.textContaining('화면에서 가장 중요한 행동 하나', findRichText: true),
          findsOneWidget,
        );
      }
      if (tag == 'SizeSpec') {
        final normal = tester.widget<FlutterDocsSizeSpec>(
          find.byType(FlutterDocsSizeSpec),
        );
        expect(route['allSizePreviewsAndCaptions'], true);
        expect(route['fullTableRemainsMountedOutsideUnit'], true);
        expect(
          (route['originalSizeRows']! as List).length,
          normal.spec.rows.length,
        );
        for (final row in normal.spec.rows) {
          expect(
            find.text(row.size.name, findRichText: true),
            findsNWidgets(2),
          );
        }
        expect(find.text('64 · 28', findRichText: true), findsOneWidget);
      }
      if (tag == 'Playground') {
        expect(route['controlsAndCodeRemainMounted'], true);
        expect(find.byType(coui.CodeSnippet), findsOneWidget);
      }
      if (tag == 'Card') {
        expect(route['wholeOriginalCardIncludingCaptionAndBody'], true);
        expect(find.text('rectangle', findRichText: true), findsOneWidget);
        expect(
          find.textContaining('기본 모양입니다.', findRichText: true),
          findsOneWidget,
        );
      }
      expect(facts['normalFactoryCalls'], 1);
      expect(facts['paintAndTextChannelsRead'], false);
      expect(frame.normalFactoryCalls, 1);
      for (final gate in NativeDocsSceneFrameMount.unproved.keys) {
        expect(facts[gate], false);
      }
      // Data getters return copies and cannot mutate the retained cached read.
      final firstByte = png.first;
      png[0] = 0;
      expect(capture.pngBytes.first, firstByte);
      (facts['unitBoundsInBoundary']! as Map)['width'] = -1;
      expect(
        (capture.facts['unitBoundsInBoundary']! as Map)['width'],
        greaterThan(0),
      );
      frame.requireCurrent();
      if (childLayout != null) ownedChildLayouts.add(childLayout.read());
      if (paintRoots != null) buttonPaintRoots.add(paintRoots.read());
      expect(frame.history()['completed'], true);
      await expectLater(frame.capture(), throwsStateError);
      if (_out.isNotEmpty) {
        final file = File('$_out/${tag.toLowerCase()}.png')
          ..writeAsBytesSync(capture.pngBytes, flush: true);
        recorded.add({
          'sceneTag': tag,
          'normalMountedIcons': mountedIcons,
          'png': file.path,
          'pngBytes': file.lengthSync(),
          'facts': capture.facts,
        });
      }
    });
  }

  for (final tag in ['SizeSpec', 'Card']) {
    testWidgets('original $tag Button own roots stay separate from frame PNG', (
      tester,
    ) async {
      final frame = NativeDocsSceneFrameMount(originalTag: _originalTag(tag));
      await _mount(tester, frame);
      final read = frame.bindButtonPaintRoots();
      addTearDown(read.close);
      final data = read.read();
      final rows = data['roots']! as List;
      expect(data['kind'], 'canonical-native-docs-button-paint-root-v1');
      expect(data['sceneTag'], tag);
      expect(rows, hasLength(tag == 'SizeSpec' ? 6 : 1));
      for (final (index, value) in rows.indexed) {
        final row = value as Map;
        expect(
          row['role'],
          tag == 'SizeSpec' ? 'size-row:$index.preview' : 'card-preview',
        );
        expect(row['pathFromFrame'], isNotEmpty);
        final button = row['button']! as Map;
        expect(button.keys.toSet(), {
          'variant',
          'size',
          'shape',
          'role',
          'expanded',
          'enabled',
          'href',
          'external',
        });
        expect(button['enabled'], isNull);
        expect(button['href'], isNull);
        expect(button.containsKey('tag'), false);
        expect(row['paint'], isA<Map<Object?, Object?>>());
        for (final name in ['componentRoot', 'paintRoot']) {
          final rect = (row[name]! as Map)['rectInFrame']! as Map;
          expect(rect.values.every((v) => v is double && v.isFinite), true);
          expect(rect['width'], greaterThan(0));
          expect(rect['height'], greaterThan(0));
        }
      }
      expect(data['suppliedInteriorsRead'], false);
      expect(data['textOrGlyphProved'], false);
      for (final flag in NativeDocsButtonRootRead.unproved.keys) {
        expect(data[flag], false);
      }
      rows.clear();
      expect(read.read()['roots'], hasLength(tag == 'SizeSpec' ? 6 : 1));
      final capture = await tester.runAsync(frame.capture);
      expect(capture, isNotNull);
      expect(capture!.facts['logicalUnitId'], _units[tag]);
      expect(read.read()['roots'], hasLength(tag == 'SizeSpec' ? 6 : 1));
      frame.requireCurrent();
      read.close();
      expect(read.read, throwsStateError);
    });
  }

  testWidgets('Button root binder rejects missing and duplicate actual roles', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('SizeSpec'),
    );
    await _mount(tester, frame);
    final actual = _sizeButtonRoles(tester);
    NativeDocsButtonRootRead bind(
      List<({String role, widgets.Element element, coui.Button button})> roots,
    ) => NativeDocsButtonRootRead.bind(
      sceneTag: 'SizeSpec',
      logicalUnitId: frame.logicalUnitId,
      frame: actual.frame,
      requireFrameCurrent: frame.requireCurrent,
      roots: roots,
    );
    expect(() => bind(actual.roots.take(5).toList()), throwsStateError);
    final duplicate = [...actual.roots];
    duplicate[1] = (
      role: 'size-row:1.preview',
      element: duplicate[0].element,
      button: duplicate[0].button,
    );
    expect(() => bind(duplicate), throwsStateError);
    frame.requireCurrent();
  });

  testWidgets(
    'equal mounted Button replacement permanently retires root read',
    (
      tester,
    ) async {
      final frame = NativeDocsSceneFrameMount(
        originalTag: _originalTag('SizeSpec'),
      );
      await _mount(tester, frame);
      final read = frame.bindButtonPaintRoots();
      addTearDown(read.close);
      final first = _sizeButtonRoles(tester).roots[0];
      try {
        first.element.owner!.buildScope(first.element, () {
          first.element.update(first.button.copyWith());
        });
        expect(read.read, throwsStateError);
      } finally {
        first.element.owner!.buildScope(first.element, () {
          first.element.update(first.button);
        });
        await tester.pump();
      }
      expect(read.read, throwsStateError);
    },
  );

  testWidgets(
    'observed actual paint decoration drift cannot revive by restore',
    (
      tester,
    ) async {
      final frame = NativeDocsSceneFrameMount(
        originalTag: _originalTag('SizeSpec'),
      );
      await _mount(tester, frame);
      final read = frame.bindButtonPaintRoots();
      addTearDown(read.close);
      final first = _sizeButtonRoles(tester).roots[0];
      final owner = nativeButtonRootPaint(first.element, first.button);
      final paint = owner.findRenderObject()! as rendering.RenderDecoratedBox;
      final original = paint.decoration as widgets.BoxDecoration;
      try {
        paint.decoration = original.copyWith(
          color: const widgets.Color(0xFF123456),
        );
        expect(read.read, throwsStateError);
      } finally {
        paint.decoration = original;
      }
      await tester.pumpAndSettle();
      expect(read.read, throwsStateError);
    },
  );

  for (final dirty in ['layout', 'paint']) {
    testWidgets('pending Button $dirty rejects the cached root diagnostic', (
      tester,
    ) async {
      final frame = NativeDocsSceneFrameMount(
        originalTag: _originalTag('SizeSpec'),
      );
      await _mount(tester, frame);
      final read = frame.bindButtonPaintRoots();
      addTearDown(read.close);
      final first = _sizeButtonRoles(tester).roots[0];
      final box = first.element.findRenderObject()!;
      if (dirty == 'layout') {
        box.markNeedsLayout();
      } else {
        box.markNeedsPaint();
      }
      expect(read.read, throwsStateError);
      await tester.pumpAndSettle();
      expect(read.read, throwsStateError);
    });
  }

  testWidgets(
    'reparented same normal Button roots stay revoked after restore',
    (
      tester,
    ) async {
      final frame = NativeDocsSceneFrameMount(
        originalTag: _originalTag('SizeSpec'),
      );
      final left = ValueNotifier(true);
      addTearDown(left.dispose);
      final retained = widgets.KeyedSubtree(
        key: widgets.GlobalKey(),
        child: frame.widget,
      );
      await _mount(
        tester,
        frame,
        testHost: (_) => widgets.ValueListenableBuilder<bool>(
          valueListenable: left,
          builder: (context, isLeft, child) => widgets.Column(
            children: [
              widgets.Padding(
                padding: widgets.EdgeInsets.zero,
                child: isLeft ? retained : const widgets.SizedBox(),
              ),
              widgets.Padding(
                padding: widgets.EdgeInsets.zero,
                child: isLeft ? const widgets.SizedBox() : retained,
              ),
            ],
          ),
        ),
      );
      final read = frame.bindButtonPaintRoots();
      addTearDown(read.close);
      final original = _sizeButtonRoles(tester).roots[0].element;
      left.value = false;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_sizeButtonRoles(tester).roots[0].element, same(original));
      expect(read.read, throwsStateError);
      left.value = true;
      await tester.pumpAndSettle();
      expect(read.read, throwsStateError);
      expect(frame.normalFactoryCalls, 1);
    },
  );

  testWidgets('detached normal Card cannot supply cached Button roots', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(originalTag: _originalTag('Card'));
    await _mount(tester, frame);
    final read = frame.bindButtonPaintRoots();
    addTearDown(read.close);
    await tester.pumpWidget(const widgets.SizedBox.shrink());
    expect(read.read, throwsStateError);
  });

  testWidgets('root path excludes caller supplied DecoratedBox slots', (
    tester,
  ) async {
    // Negative-control content only; this is not an original-doc capture proof.
    final supplied = [
      for (var i = 0; i < 3; i++)
        widgets.DecoratedBox(
          decoration: const widgets.BoxDecoration(
            color: widgets.Color(0xFF123456),
          ),
          child: widgets.Text('opaque $i'),
        ),
    ];
    final button = coui.Button(
      onPressed: () {},
      leading: supplied[1],
      trailing: supplied[2],
      child: supplied[0],
    );
    await tester.pumpWidget(
      coui.CoUIApp(
        theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
        home: button,
      ),
    );
    await tester.pumpAndSettle();
    final element = tester.element(find.byWidget(button));
    final paint = nativeButtonRootPaint(element, button);
    expect(supplied.any((input) => identical(input, paint.widget)), false);
    expect(paint.findRenderObject(), isA<rendering.RenderDecoratedBox>());
  });

  testWidgets('owned SizeSpec read retains real rows and caption paragraphs', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('SizeSpec'),
    );
    await _mount(tester, frame);
    final observation = frame.bindOwnedChildLayout();
    final data = observation.read();
    final rows = data['rows']! as List;
    final normal = tester.widget<FlutterDocsSizeSpec>(
      find.byType(FlutterDocsSizeSpec),
    );
    expect(rows, hasLength(normal.spec.rows.length));
    for (final (index, row) in rows.cast<Map<Object?, Object?>>().indexed) {
      expect(row['index'], index);
      final text = row['text']! as Map;
      expect(text['observed'], true);
      expect(text['text'], normal.spec.rows[index].size.name);
      expect(text['fragmentBoxesInFrame'], isNotEmpty);
      expect(text['engineLineMetricsProved'], false);
      expect(text['shapingLocaleProved'], false);
    }
    final roles = _firstSizeRoleElements(tester);
    final padding =
        roles.padding.findRenderObject()! as rendering.RenderPadding;
    final raw =
        (data['previewPadding']! as Map)['currentRenderPadding']! as Map;
    expect(raw['top'], padding.padding.resolve(padding.textDirection).top);
    expect(data['tableRead'], false);
    for (final key in NativeDocsSceneFrameMount.unproved.keys) {
      expect(data[key], false);
    }
    ((rows.first as Map)['text']! as Map)['text'] = 'changed data copy';
    final freshRows = observation.read()['rows']! as List;
    final freshText = (freshRows.first as Map)['text']! as Map;
    expect(freshText['text'], normal.spec.rows.first.size.name);
    expect(frame.history()['attempted'], false);
    observation.requireCurrent();
    frame.close();
    expect(observation.read, throwsStateError);
  });

  testWidgets('owned Card read keeps public slots and paragraph opaque', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(originalTag: _originalTag('Card'));
    await _mount(tester, frame);
    final observation = frame.bindOwnedChildLayout();
    final data = observation.read();
    expect(data['media'], isA<Map<Object?, Object?>>());
    expect(data['body'], isA<Map<Object?, Object?>>());
    expect(data['bodyPaddingPath'], isNotEmpty);
    expect(data['captionChildren'], hasLength(2));
    expect((data['paragraph']! as Map)['observed'], false);
    expect(data['shapingLocaleProved'], false);
    expect(frame.normalFactoryCalls, 1);
    expect(frame.history()['attempted'], false);
    observation.requireCurrent();
  });

  testWidgets('equal caption replacement cannot reuse a cached child read', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('SizeSpec'),
    );
    await _mount(tester, frame);
    final observation = frame.bindOwnedChildLayout();
    final element = _firstSizeRoleElements(tester).caption;
    final original = element.widget as coui.WrappedText;
    final equal = coui.WrappedText(
      hasRole: original.hasRole,
      lineHeightPx: original.lineHeightPx,
      style: original.style,
      child: original.child,
    );
    try {
      element.owner!.buildScope(element, () => element.update(equal));
      await tester.pumpAndSettle();
      expect(observation.read, throwsStateError);
    } finally {
      element.owner!.buildScope(element, () => element.update(original));
      await tester.pumpAndSettle();
    }
    expect(observation.read, throwsStateError);
    expect(frame.normalFactoryCalls, 1);
  });

  testWidgets('keyed ancestor reparenting rejects the same child identities', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('SizeSpec'),
    );
    final left = ValueNotifier(true);
    addTearDown(left.dispose);
    final retained = widgets.KeyedSubtree(
      key: widgets.GlobalKey(),
      child: frame.widget,
    );
    await _mount(
      tester,
      frame,
      testHost: (_) => widgets.ValueListenableBuilder<bool>(
        valueListenable: left,
        builder: (context, isLeft, child) => widgets.Column(
          children: [
            widgets.Padding(
              padding: widgets.EdgeInsets.zero,
              child: isLeft ? retained : const widgets.SizedBox(),
            ),
            widgets.Padding(
              padding: widgets.EdgeInsets.zero,
              child: isLeft ? const widgets.SizedBox() : retained,
            ),
          ],
        ),
      ),
    );
    final observation = frame.bindOwnedChildLayout();
    final original = _firstSizeRoleElements(tester).caption;
    left.value = false;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_firstSizeRoleElements(tester).caption, same(original));
    expect(original.mounted, true);
    expect(observation.read, throwsStateError);
    left.value = true;
    await tester.pumpAndSettle();
    expect(observation.read, throwsStateError);
    expect(frame.normalFactoryCalls, 1);
  });

  testWidgets('observed padding drift stays stale after restoration', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('SizeSpec'),
    );
    await _mount(tester, frame);
    final observation = frame.bindOwnedChildLayout();
    final box =
        _firstSizeRoleElements(tester).padding.findRenderObject()!
            as rendering.RenderPadding;
    final original = box.padding;
    try {
      box.padding = const widgets.EdgeInsets.all(53);
      expect(observation.read, throwsStateError);
    } finally {
      box.padding = original;
      await tester.pumpAndSettle();
    }
    expect(observation.read, throwsStateError);
    expect(frame.history()['attempted'], false);
  });

  testWidgets('observed paragraph scaler drift cannot rebaseline', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('SizeSpec'),
    );
    await _mount(tester, frame);
    final observation = frame.bindOwnedChildLayout();
    final caption =
        _firstSizeRoleElements(tester).caption.widget as coui.WrappedText;
    final element = tester.element(find.byWidget(caption.child));
    final paragraph = element.findRenderObject()! as rendering.RenderParagraph;
    final original = paragraph.textScaler;
    try {
      paragraph.textScaler = const widgets.TextScaler.linear(2);
      expect(observation.read, throwsStateError);
    } finally {
      paragraph.textScaler = original;
      await tester.pumpAndSettle();
    }
    expect(observation.read, throwsStateError);
    expect(frame.history()['attempted'], false);
  });

  testWidgets('paragraph locale drift is separate from frame currentness', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('SizeSpec'),
    );
    await _mount(tester, frame);
    final observation = frame.bindOwnedChildLayout();
    final caption =
        _firstSizeRoleElements(tester).caption.widget as coui.WrappedText;
    final element = tester.element(find.byWidget(caption.child));
    final paragraph = element.findRenderObject()! as rendering.RenderParagraph;
    final original = paragraph.locale;
    try {
      paragraph.locale = const widgets.Locale('ja');
      await tester.pumpAndSettle();
      // The old raster quantity does not claim to read paragraph locale.
      frame.requireCurrent();
      expect(observation.read, throwsStateError);
    } finally {
      paragraph.locale = original;
      await tester.pumpAndSettle();
    }
    frame.requireCurrent();
    expect(observation.read, throwsStateError);
    expect(frame.normalFactoryCalls, 1);
  });

  for (final tagName in ['VariantRow', 'Playground', 'SizeSpec', 'Card']) {
    testWidgets(
      'changed original $tagName input cannot borrow its cached unit',
      (tester) async {
        final tag = _originalTag(tagName);
        final frame = NativeDocsSceneFrameMount(originalTag: tag);
        await _mount(tester, frame);
        final key = switch (tagName) {
          'VariantRow' => 'name',
          'Card' => 'title',
          _ => 'component',
        };
        final before = tag.attributes[key];
        try {
          tag.attributes[key] = tagName == 'Card' || tagName == 'VariantRow'
              ? 'changed-original-input'
              : 'toggle';
          expect(frame.requireCurrent, throwsStateError);
        } finally {
          if (before == null) {
            tag.attributes.remove(key);
          } else {
            tag.attributes[key] = before;
          }
        }
        expect(frame.requireCurrent, throwsStateError);
        expect(frame.history()['attempted'], false);
        expect(frame.history()['completed'], false);
      },
    );
  }

  testWidgets(
    'normal narrow VariantRow keeps its original caption outside the PNG',
    (tester) async {
      final frame = NativeDocsSceneFrameMount(
        originalTag: _originalTag('VariantRow'),
      );
      await _mount(tester, frame, physicalWidth: 480);
      expect(find.text('primary', findRichText: true), findsOneWidget);
      expect(
        find.textContaining('화면에서 가장 중요한 행동 하나', findRichText: true),
        findsOneWidget,
      );
      final capture = await tester.runAsync(frame.capture);
      expect(capture, isNotNull);
      expect(
        (capture!.facts['declaredNormalRoute']! as Map)['variantLayout'],
        'normal-narrow-column',
      );
      expect(
        (capture.facts['declaredNormalRoute']!
            as Map)['captionAndMarkdownRemainMounted'],
        true,
      );
      expect(frame.normalFactoryCalls, 1);
      frame.requireCurrent();
    },
  );

  testWidgets(
    'actual normal Playground control invalidates the retained stage '
    'and keeps code',
    (tester) async {
      final frame = NativeDocsSceneFrameMount(
        originalTag: _originalTag('Playground', component: 'mockup'),
      );
      await _mount(tester, frame);
      final before = tester
          .widget<coui.CodeSnippet>(find.byType(coui.CodeSnippet))
          .code;
      final select = tester
          .widgetList<coui.Select<String>>(find.byType(coui.Select<String>))
          .singleWhere((field) => field.label == '프레임');
      select.onChanged!('foldable');
      await tester.pumpAndSettle();
      final after = tester
          .widget<coui.CodeSnippet>(find.byType(coui.CodeSnippet))
          .code;
      expect(after, isNot(before));
      expect(find.byType(coui.Select<String>), findsWidgets);
      expect(frame.requireCurrent, throwsStateError);
      expect(frame.normalFactoryCalls, 1);
      expect(frame.history()['attempted'], false);
      expect(frame.history()['completed'], false);
    },
  );

  testWidgets('changed original tag cannot borrow the cached normal frame', (
    tester,
  ) async {
    final tag = _originalTag('Preview');
    final frame = NativeDocsSceneFrameMount(originalTag: tag);
    await _mount(tester, frame);
    final before = tag.attributes['height'];
    try {
      tag.attributes['height'] = '340';
      expect(frame.requireCurrent, throwsStateError);
    } finally {
      if (before == null) {
        tag.attributes.remove('height');
      } else {
        tag.attributes['height'] = before;
      }
    }
    expect(frame.requireCurrent, throwsStateError);
    expect(frame.history()['attempted'], false);
    expect(frame.history()['completed'], false);
  });

  testWidgets('initial dirty frame cannot rebaseline after layout settles', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('Preview'),
    );
    await _mount(tester, frame, bind: false);
    final stage = tester.element(find.byType(DocsStage));
    final box = stage.findRenderObject()! as rendering.RenderConstrainedBox;
    final before = box.additionalConstraints;
    try {
      box.additionalConstraints = const widgets.BoxConstraints(minHeight: 340);
      expect(frame.bindCurrent, throwsStateError);
    } finally {
      box.additionalConstraints = before;
      await tester.pumpAndSettle();
    }
    expect(frame.bindCurrent, throwsStateError);
    expect(frame.requireCurrent, throwsStateError);
    expect(frame.history()['attempted'], false);
  });

  testWidgets('unmounted normal return cannot become a capture owner', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('Anatomy'),
    );
    await _mount(tester, frame);
    await tester.pumpWidget(const widgets.SizedBox.shrink());
    expect(frame.requireCurrent, throwsStateError);
    expect(frame.history()['completed'], false);
  });

  testWidgets('close during actual image await prevents late completion', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('Preview'),
    );
    await _mount(tester, frame);
    await tester.runAsync(() async {
      final pending = frame.capture();
      frame.close();
      await expectLater(pending, throwsStateError);
    });
    expect(frame.history()['attempted'], true);
    expect(frame.history()['completed'], false);
    expect(frame.history()['retired'], true);
    await expectLater(frame.capture(), throwsStateError);
  });

  testWidgets('declared frame context consumes view and original raster', (
    tester,
  ) async {
    const profile = DocsSceneFrameContextProfile.originalNormalSixSceneV1;
    final incomingSize = tester.view.physicalSize;
    final incomingDpr = tester.view.devicePixelRatio;
    addTearDown(() {
      tester.view.physicalSize = incomingSize;
      tester.view.devicePixelRatio = incomingDpr;
    });
    tester.view.physicalSize = const widgets.Size(1110, 2220);
    tester.view.devicePixelRatio = 1.5;
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('Preview'),
      contextProfile: profile,
    );
    try {
      await _mount(tester, frame);
      final image = await tester.runAsync(frame.capture);
      expect(image, isNotNull);
      final facts = image!.facts;
      final context = facts['declaredContext']! as Map;
      expect(context['profile'], profile.toJson());
      expect(context['viewDevicePixelRatio'], 1);
      expect(context['ambientLocaleAtFrame'], 'ko');
      expect(context['ambientDirectionAtFrame'], 'ltr');
      expect(facts['pixelRatio'], 1);
      expect(frame.normalFactoryCalls, 1);
      frame.close();
      final restored = await _restoreDeclaredSceneView(
        tester,
        const widgets.Size(1110, 2220),
        1.5,
      );
      expect(restored['incomingObservableViewRestored'], true);
      expect(tester.view.devicePixelRatio, 1.5);
      expect(frame.requireCurrent, throwsStateError);
    } finally {
      frame.close();
      await _restoreDeclaredSceneView(tester, incomingSize, incomingDpr);
    }
  });

  testWidgets('profile mutation retires the owner despite equal restoration', (
    tester,
  ) async {
    const profile = DocsSceneFrameContextProfile.originalNormalSixSceneV1;
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('Preview'),
      contextProfile: profile,
    );
    await _mount(tester, frame);
    tester.view.devicePixelRatio = 2;
    expect(frame.requireCurrent, throwsStateError);
    tester.view.devicePixelRatio = 1;
    expect(frame.requireCurrent, throwsStateError);
    expect(frame.history()['completed'], false);
  });

  testWidgets('unconsumed context fails binding without a replacement owner', (
    tester,
  ) async {
    const profile = DocsSceneFrameContextProfile.originalNormalSixSceneV1;
    final frame = NativeDocsSceneFrameMount(
      originalTag: _originalTag('Preview'),
      contextProfile: profile,
    );
    await _mount(tester, frame, bind: false);
    tester.view.physicalSize = const widgets.Size(900, 1200);
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 3),
    );
    expect(tester.takeException(), isNull);
    expect(
      frame.bindCurrent,
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'DOCS_SIX_CONTEXT_PROFILE_NOT_CONSUMED',
        ),
      ),
    );
    expect(frame.history()['retired'], true);
    tester.view.physicalSize = const widgets.Size(800, 1200);
    expect(frame.bindCurrent, throwsStateError);
  });
}

// Explicit opt-in only. The original sixteen test bodies and tag-named output
// retain their fixture, fonts and capture behavior.
// Context controls are separate.
void _registerOriginalPairCaptures() {
  final contextProfile = _pairContextName.isEmpty
      ? null
      : DocsSceneFrameContextProfile.fromName(_pairContextName);
  if (const [
        _out,
        _pairManifest,
        _pairManifestSha,
        _pairCapturedDir,
        _pairSourceRoot,
        _pairSourceHead,
        _pairSourceTree,
      ].any((value) => value.isEmpty) ||
      !_pairManifest.startsWith('/') ||
      !_pairSourceRoot.startsWith('/') ||
      !RegExp(r'^[0-9a-f]{64}$').hasMatch(_pairManifestSha) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(_pairSourceHead) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(_pairSourceTree)) {
    throw ArgumentError(
      'All seven explicit Native pair definitions are required.',
    );
  }
  final root = Directory(_pairSourceRoot).resolveSymbolicLinksSync();
  final manifest = File(_pairManifest);
  final originalSource = File('$root/docs_core/content/components/button.md');
  final sourceBytes = originalSource.readAsBytesSync();
  void requireInputs() {
    String git(List<String> args) {
      final result = Process.runSync('git', ['-C', root, ...args]);
      if (result.exitCode != 0) {
        throw StateError(
          'Native pair source observation failed: ${result.stderr}',
        );
      }
      return (result.stdout as String).trim();
    }

    if (findRepoRoot().resolveSymbolicLinksSync() != root ||
        Directory.current.resolveSymbolicLinksSync() !=
            Directory('$root/app/docs_app').resolveSymbolicLinksSync() ||
        git(['rev-parse', 'HEAD']) != _pairSourceHead ||
        git(['rev-parse', 'HEAD^{tree}']) != _pairSourceTree ||
        git(['status', '--porcelain']).isNotEmpty ||
        docsSurfaceBytesSha256(manifest.readAsBytesSync()) !=
            _pairManifestSha ||
        !listEquals(originalSource.readAsBytesSync(), sourceBytes)) {
      throw StateError('Native pair source or original manifest changed.');
    }
  }

  requireInputs();
  final decoded = jsonDecode(manifest.readAsStringSync());
  if (decoded is! Map || decoded.length != 1 || decoded['entries'] is! List) {
    throw const FormatException('The complete original manifest is required.');
  }
  final plan = prepareDocsSceneFramePairPlan(
    manifest: decoded.cast<String, Object?>(),
    buttonScenes: readDocsScenes('button'),
  );
  final tags = <DocsTag>[
    for (final originalCase in plan.cases)
      _originalPairTag(
        originalCase.originalScene,
        originalSource.readAsStringSync(),
      ),
  ];
  for (final originalCase in plan.cases) {
    final current = resolveDocsScene(
      'button',
      originalCase.originalEntry.variant,
    );
    if (docsSurfaceJsonSha256(current.toJson()) !=
        docsSurfaceJsonSha256(originalCase.originalScene.toJson())) {
      throw StateError(
        'fixtureMismatch: full original Native scene/body changed.',
      );
    }
  }
  bool within(String parent, String child) =>
      parent == child || child.startsWith('$parent/');
  final requestedCaptured = Directory(_pairCapturedDir);
  if (!_out.startsWith('/') ||
      !_pairCapturedDir.startsWith('/') ||
      _out.split('/').contains('..') ||
      _pairCapturedDir.split('/').contains('..') ||
      FileSystemEntity.typeSync(_out, followLinks: false) !=
          FileSystemEntityType.notFound ||
      FileSystemEntity.typeSync(_pairCapturedDir, followLinks: false) !=
          FileSystemEntityType.directory) {
    throw StateError(
      'A fresh Native raw path and existing shared PNG directory are required.',
    );
  }
  final captured = Directory(requestedCaptured.resolveSymbolicLinksSync());
  final out = Directory(_out);
  final physicalOut =
      '${out.parent.resolveSymbolicLinksSync()}/'
      '${out.uri.pathSegments.where((part) => part.isNotEmpty).last}';
  if (within(root, captured.path) ||
      within(captured.path, root) ||
      within(root, physicalOut) ||
      within(physicalOut, root) ||
      within(captured.path, physicalOut) ||
      within(physicalOut, captured.path)) {
    throw StateError(
      'Native raw, shared PNG and source paths must be separate.',
    );
  }
  final records = <Map<String, Object?>>[];
  final ownedChildLayouts = <Map<String, Object?>>[];
  final buttonPaintRoots = <Map<String, Object?>>[];
  _NormalDocsFontReadiness? normalFontReadiness;
  Map<String, Object?>? normalIconReadiness;
  setUpAll(() async {
    requireInputs();
    normalFontReadiness = await _loadNormalDocsFonts();
    normalIconReadiness = _loadNormalDocsIcons();
    requireInputs();
    out.createSync();
  });
  tearDownAll(() {
    final fonts = normalFontReadiness;
    final icons = normalIconReadiness;
    if (fonts == null || icons == null || !out.existsSync()) return;
    requireInputs();
    final allCompleted =
        records.length == plan.cases.length &&
        records.every((row) => row['completed'] == true);
    File('${out.path}/index.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'sourceHead': _pairSourceHead,
        'sourceTree': _pairSourceTree,
        'manifestSHA256': _pairManifestSha,
        'manifestEntries': plan.originalEntries.length,
        if (contextProfile != null)
          'declaredSceneFrameContext': contextProfile.toJson(),
        'predeclaredCases': [
          for (final c in plan.cases)
            {
              'descriptor': c.originalEntry.toJson(),
              'scene': c.originalScene.toJson(),
              'probeRole': c.probeRole,
              'logicalUnitId': c.logicalUnitId,
            },
        ],
        'entryKeysAndProbeRolesAreCorrelationOnly': true,
        'normalIconsResolvedBeforeFirstMount': true,
        'normalIconReadiness': icons,
        'normalFontsLoadedBeforeFirstMount': true,
        'normalFontReadiness': fonts.sourceFaces,
        'normalFontAliasReadiness': fonts.aliases,
        'normalDistinctSourceFaceCount': fonts.sourceFaces.length,
        'normalFontRegistrationCount':
            fonts.sourceFaces.length + fonts.aliases.length,
        'completedLocalPngs': records
            .where((row) => row['completed'] == true)
            .length,
        'failure': allCompleted
            ? null
            : 'The original Native run did not complete.',
        'cleanupErrors': [
          for (final row in records) ...(row['cleanupErrors']! as List<String>),
        ],
        'captures': records,
        if (_buttonPaintRoots) 'buttonPaintRootsDiagnosticRequested': true,
        'wholeSixTagCaptureClaimed': false,
        ...NativeDocsSceneFrameMount.unproved,
      }),
      flush: true,
    );
    _writeOwnedChildLayouts(ownedChildLayouts);
    _writeButtonPaintRoots(buttonPaintRoots);
  });
  for (final (index, originalCase) in plan.cases.indexed) {
    testWidgets(
      'opt-in original ${originalCase.sceneTag} canonical Native PNG',
      (
        tester,
      ) async {
        NativeDocsSceneFrameMount? frame;
        NativeDocsOwnedChildLayoutRead? childLayout;
        NativeDocsButtonRootRead? paintRoots;
        Map<String, Object?>? paintCandidate;
        var paintRootsClosed = false;
        Map<String, Object?>? childCandidate;
        Map<String, Object?>? candidate;
        Map<String, Object?>? closedHistory;
        Object? primary;
        StackTrace? primaryStack;
        final cleanupErrors = <String>[];
        var frameClosed = false;
        var postExportCurrentObserved = false;
        final incomingPhysicalSize = tester.view.physicalSize;
        final incomingDevicePixelRatio = tester.view.devicePixelRatio;
        Map<String, Object?>? contextRestoration;
        try {
          requireInputs();
          frame = NativeDocsSceneFrameMount(
            originalTag: tags[index],
            contextProfile: contextProfile,
          );
          await _mount(tester, frame);
          if (_ownedChildLayout &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag)) {
            childLayout = frame.bindOwnedChildLayout();
          }
          if (_buttonPaintRoots &&
              const {'SizeSpec', 'Card'}.contains(originalCase.sceneTag)) {
            paintRoots = frame.bindButtonPaintRoots();
          }
          final mountedIcons = _expectMountedNormalIcons(
            tester,
            originalPreview: originalCase.sceneTag == 'Preview',
          );
          final capture = await tester.runAsync(frame.capture);
          if (capture == null) {
            throw StateError('The actual Native capture did not complete.');
          }
          final facts = capture.facts;
          if (facts['sceneTag'] != originalCase.sceneTag ||
              facts['logicalUnitId'] != originalCase.logicalUnitId ||
              facts['normalFactoryCalls'] != 1 ||
              facts['wholeNormalBodyRemainsMounted'] != true ||
              NativeDocsSceneFrameMount.unproved.keys.any(
                (key) => facts[key] != false,
              )) {
            throw StateError(
              'fixtureMismatch: the actual Native frame differs from '
              'the original case.',
            );
          }
          frame.requireCurrent();
          requireInputs();
          final exported = plan.exportOriginalPng(
            originalCase: originalCase,
            platform: .flutter,
            entryKey: originalCase.originalEntry.key,
            probeRole: originalCase.probeRole,
            actualSceneTag: facts['sceneTag']! as String,
            actualLogicalUnitId: facts['logicalUnitId']! as String,
            pngBytes: capture.pngBytes,
            capturedDir: captured,
          );
          final exportedBytes = exported.readAsBytesSync();
          if (!listEquals(exportedBytes, capture.pngBytes)) {
            throw StateError('The exclusive export changed the original PNG.');
          }
          frame.requireCurrent();
          requireInputs();
          postExportCurrentObserved = true;
          childCandidate = childLayout?.read();
          paintCandidate = paintRoots?.read();
          candidate = {
            'normalMountedIcons': mountedIcons,
            'png': exported.path,
            'pngBytes': exportedBytes.length,
            'pngSHA256': docsSurfaceBytesSha256(exportedBytes),
            'facts': facts,
          };
        } on Object catch (error, stack) {
          primary = error;
          primaryStack = stack;
        } finally {
          try {
            if (paintRoots != null) {
              paintRoots.close();
              paintRootsClosed = true;
            }
            final mounted = frame;
            if (mounted != null) {
              mounted.close();
              closedHistory = mounted.history();
              frameClosed = closedHistory['retired'] == true;
              if (!frameClosed) {
                throw StateError('The actual Native frame did not close.');
              }
            }
          } on Object catch (error, stack) {
            cleanupErrors.add(error.toString());
            primary ??= error;
            primaryStack ??= stack;
          }
          if (contextProfile != null) {
            try {
              contextRestoration = await _restoreDeclaredSceneView(
                tester,
                incomingPhysicalSize,
                incomingDevicePixelRatio,
                cleanupErrors: cleanupErrors,
              );
              requireInputs();
            } on Object catch (error, stack) {
              if (!cleanupErrors.contains(error.toString())) {
                cleanupErrors.add(error.toString());
              }
              primary ??= error;
              primaryStack ??= stack;
            }
          }
          records.add({
            'entryKey': originalCase.originalEntry.key,
            'probeRole': originalCase.probeRole,
            'sceneTag': originalCase.sceneTag,
            'logicalUnitId': originalCase.logicalUnitId,
            ...?candidate,
            'completed':
                primary == null &&
                candidate != null &&
                postExportCurrentObserved &&
                frameClosed &&
                (contextProfile == null ||
                    contextRestoration?['incomingObservableViewRestored'] ==
                        true) &&
                cleanupErrors.isEmpty &&
                closedHistory?['attempted'] == true &&
                closedHistory?['completed'] == true &&
                closedHistory?['failure'] == null,
            'failure': primary?.toString(),
            'frameClosed': frameClosed,
            'postExportCurrentObserved': postExportCurrentObserved,
            if (paintRoots != null) 'buttonPaintRootsClosed': paintRootsClosed,
            'cleanupErrors': cleanupErrors,
            'history': closedHistory,
            if (contextProfile != null)
              'declaredContextRestoration': contextRestoration,
            ...NativeDocsSceneFrameMount.unproved,
          });
          if (records.last['completed'] == true &&
              paintCandidate != null &&
              paintRootsClosed) {
            buttonPaintRoots.add({
              'entryKey': originalCase.originalEntry.key,
              'probeRole': originalCase.probeRole,
              ...paintCandidate,
            });
          }
          if (records.last['completed'] == true && childCandidate != null) {
            ownedChildLayouts.add({
              'entryKey': originalCase.originalEntry.key,
              'probeRole': originalCase.probeRole,
              ...childCandidate,
            });
          }
        }
        if (primary != null) Error.throwWithStackTrace(primary, primaryStack!);
      },
    );
  }
}

DocsTag _originalPairTag(DocsScene scene, String source) {
  final matching = <DocsTag>[];
  void visit(String markdown) {
    for (final match in findDocsTags(markdown)) {
      final tag = match.tag;
      if (tag.name == scene.tag) {
        final fragment = markdown.substring(match.start, match.end);
        final parsed = visibleDocsScenes(
          fragment,
          sourcePath: 'original-button-fragment.md',
        );
        if (parsed.any(
          (candidate) =>
              candidate.reference == scene.reference &&
              candidate.identity == scene.identity,
        )) {
          matching.add(tag);
        }
      }
      final body = tag.innerMarkdown;
      if (body != null) visit(body);
    }
  }

  visit(source);
  if (matching.length != 1) {
    throw StateError(
      'fixtureMismatch: missing or ambiguous original ${scene.tag} full body.',
    );
  }
  return matching.single;
}
