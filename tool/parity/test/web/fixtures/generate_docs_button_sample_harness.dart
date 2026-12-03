import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/selection.dart';

import '../../../src/cli/flags.dart';
import '../../../src/manifest/capture_probes.dart';
import '../../../src/model/docs_surface_observation.dart';
import '../../../src/model/matrix_entry.dart';
import '../../../src/model/property_field.dart';
import '../../../src/web/local_fonts.dart';
import '../../../src/web/local_icons.dart';
import '../../../src/web/offline_tailwind_harness.dart';
import '../../../src/web/web_capture_backend.dart';

/// Generates normal assets only; retained client JS mounts its factory once.
/// No capture, browser, dependency resolution or Git operation is performed.
void main(List<String> args) {
  final flags = parseFlags(args);
  final manifest = File(_required(flags, 'manifest')).absolute;
  final manifestSha = _required(flags, 'manifest-sha256');
  final manifestHead = _required(flags, 'manifest-source-head');
  final compiled = File(_required(flags, 'compiled-js')).absolute;
  final expectedJsSha = _required(flags, 'compiled-sha256');
  final head = _required(flags, 'source-head');
  final tree = _required(flags, 'source-tree');
  if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(head) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(manifestHead) ||
      !RegExp(r'^[0-9a-f]{40}$').hasMatch(tree)) {
    throw const FormatException('Root must supply complete source head/tree.');
  }
  final out = Directory(_required(flags, 'out')).absolute;
  if (out.existsSync()) {
    throw StateError('Use a fresh owned output directory.');
  }
  final root = Directory.current.absolute;
  final sourcePaths = <File>[
    File(Platform.script.toFilePath()),
    manifest,
    compiled,
    for (final path in const [
      'docs_core/content/components/button.md',
      'docs_core/lib/site_head.dart',
      'docs_core/lib/internal/preview/scene_file.dart',
      'docs_core/lib/internal/preview/scenes.dart',
      'docs_core/lib/internal/preview/selection.dart',
      'packages/coui_web/lib/src/base/theme_config.dart',
      'docs_site/web/docs-shell.css',
      'docs_site/web/docs-shell.js',
      'tool/parity/src/web/web_capture_backend.dart',
      'tool/parity/src/web/offline_tailwind_harness.dart',
      'tool/parity/src/web/local_fonts.dart',
      'tool/parity/src/web/local_icons.dart',
      kVendoredTailwindScriptRelativePath,
      kVendoredIconifyScriptRelativePath,
      kVendoredLucideCollectionRelativePath,
      'packages/coui_web/lib/iconify_stroke.js',
    ])
      File('${root.path}/$path'),
    ...Directory(
      '${root.path}/$kLocalFontsRelativeDir',
    ).listSync().whereType<File>(),
  ];
  final before = sourcePaths.map(_ref).toList();
  final compiledRef = _ref(compiled);
  if (_ref(manifest)['sha256'] != manifestSha) {
    throw StateError('Original genuine manifest SHA mismatch.');
  }
  if (compiledRef['sha256'] != expectedJsSha) {
    throw StateError('Existing compiled JS SHA mismatch.');
  }

  // Select the semantic unit from the real parser, not from measured values.
  final scene = readDocsScenes('button')
      .where(
        (s) =>
            s.tag == 'Playground' &&
            s.selections.length == 1 &&
            s.selections.single.kind == PreviewSelectionKind.props &&
            s.selections.single.component == 'button',
      )
      .single;
  final decoded =
      jsonDecode(manifest.readAsStringSync()) as Map<String, Object?>;
  final rows = (decoded['entries']! as List<Object?>)
      .cast<Map<String, Object?>>();
  final selected = rows
      .where(
        (v) =>
            v['component'] == 'button' &&
            v['variant'] == scene.reference &&
            v['theme'] == 'light' &&
            v['surfaceStyle'] == 'defaultStyle',
      )
      .single;
  final entry = MatrixEntry.fromJson(selected);
  if (!docsSurfaceDeclarationsEqual(entry.toJson(), selected) ||
      entry.probes.length != 1 ||
      entry.probes.single.role != 'root' ||
      entry.probes.single.fields.length != PropertyField.values.length ||
      !entry.probes.single.fields.containsAll(PropertyField.values)) {
    throw StateError('Original full17 descriptor is required.');
  }
  final currentProbes = captureProbes(
    key: entry.key,
    component: entry.component,
    variant: entry.variant,
    flutterClassName: scene.flutterOwnerType,
    docsScene: scene,
  );
  if (!docsSurfaceDeclarationsEqual(
    entry.probes.map((p) => p.toJson()).toList(),
    currentProbes.map((p) => p.toJson()).toList(),
  )) {
    throw StateError('Manifest descriptor differs from current parser/probes.');
  }

  out.createSync(recursive: true);
  final scriptCopy = compiled.copySync('${out.path}/docs-button-sample.js');
  if (!docsSurfaceDeclarationsEqual(
    {..._ref(scriptCopy), 'path': compiled.path},
    compiledRef,
  )) {
    throw StateError('Retained JS was not copied byte/mode-exactly.');
  }
  final config = ThemeConfig.defaults();
  final tailwind = loadVendoredTailwindScript(repoRoot: root.path);
  final fonts = buildLocalFontFaceCss(repoRoot: root.path);
  final icons = buildLocalIconifyHeadHtml(repoRoot: root.path);
  final html = writeHarnessFile(
    entry: entry,
    bodyHtml: '<script defer src="docs-button-sample.js"></script>',
    themeConfig: config,
    vendoredTailwindScript: tailwind,
    fontFaceCss: fonts,
    iconifyHeadHtml: icons,
    harnessDir: out,
  ).renameSync('${out.path}/index.html');

  // Same standard head; only the supported package:test bootstrap differs.
  // test-1.32.0 README "Running Tests With Custom HTML" is the authority.
  final standard = html.readAsStringSync();
  const egoScript = '<script defer src="docs-button-sample.js"></script>';
  if (egoScript.allMatches(standard).length != 1) {
    throw StateError('Expected one retained fixture script.');
  }
  final withoutFixture = standard.replaceFirst(egoScript, '');
  final headEnd = withoutFixture.lastIndexOf('</head>');
  if (headEnd < 0) {
    throw StateError('Normal writer emitted no head.');
  }
  const testBootstrap =
      '<link rel="x-dart-test" href="docs_button_sample_test.dart">\n'
      '<script src="packages/test/dart.js"></script>\n';
  final browserHtml = File('${out.path}/docs_button_sample_test.html')
    ..writeAsStringSync(
      withoutFixture.replaceRange(
        headEnd,
        headEnd,
        testBootstrap,
      ),
    );
  _write(out, 'selected-original-entry.json', entry.toJson());
  _write(out, 'current-original-scene.json', scene.toJson());
  _write(out, 'normal-readiness-scripts.json', {
    'iconify': kCaptureIconifyReadyScript,
    'fonts': kCaptureFontsReadyScript,
    'images': kCaptureImageDecodeScript,
    'twoFrames': kCaptureTwoFramesScript,
    'policy':
        'Use original canonical readiness after normal page load; '
        'no field value/count is used as CSS readiness.',
  });
  final after = sourcePaths.map(_ref).toList();
  if (!docsSurfaceDeclarationsEqual(before, after)) {
    throw StateError('Normal source/asset input changed during generation.');
  }
  _write(out, 'normal-asset-generation.json', {
    'sourceRoot': root.path,
    'sourceHead': head,
    'sourceTree': tree,
    'sourceEpochAuthority':
        'Root supplied head/tree; physical inputs bookended',
    'sourcePinScope':
        'Root head/tree names the asset baseline. Physical SHA '
        'books name working files; no whole-checkout clean/equality claim.',
    'manifestInput': _ref(manifest),
    'manifestSourceHead': manifestHead,
    'selectedEntry': entry.toJson(),
    'selectedSceneIdentity': scene.identity,
    'selectedSceneSha256': _sha(utf8.encode(scene.identity)),
    'selectionScope':
        'One parser-authenticated unit descriptor; no whole-M claim',
    'compiledInput': compiledRef,
    'compiledCopy': _ref(scriptCopy),
    'compiledProvenance':
        'Existing earlier compile copied byteexact; '
        'not recompiled or relabelled as current source head',
    'normalWriter': 'writeHarnessFile -> buildOfflineTailwindHarnessHtml',
    'generatedTailwindConfigSha256': _sha(utf8.encode(config.tailwindConfig)),
    'generatedLightVariablesSha256': _sha(utf8.encode(config.cssVariables)),
    'generatedLocalFontsSha256': _sha(utf8.encode(fonts)),
    'generatedIconifyHeadSha256': _sha(utf8.encode(icons)),
    'inputsSTART': before,
    'inputsEOF': after,
    'inputsEqual': true,
    'egoHtml': _ref(html),
    'browserCustomHtml': _ref(browserHtml),
    'browserCustomHtmlPrerequisite':
        'Install GENERATED same-basename HTML '
        'next to docs_button_sample_test.dart before ordinary browser tests; '
        'do not commit the inline assets. This external artifact alone has '
        'no adjacent Dart test and is not a standalone test runner.',
    'browserOrUnitExecuted': false,
    'canonicalEligibility': false,
    'handmadeComponentCss': false,
    'factoryRenderedByGenerator': false,
  });
}

String _required(Map<String, String> flags, String name) {
  final value = flags[name];
  if (value == null || value.isEmpty) {
    throw ArgumentError('Missing --$name');
  }
  return value;
}

String _sha(List<int> bytes) => sha256.convert(bytes).toString();

Map<String, Object?> _ref(File file) {
  if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
      FileSystemEntityType.file) {
    throw StateError('Expected regular input: ${file.path}');
  }
  final s = file.statSync();
  return {
    'path': file.absolute.path,
    'sha256': _sha(file.readAsBytesSync()),
    'bytes': s.size,
    'mode': '0o${(s.mode & 0x1ff).toRadixString(8)}',
  };
}

void _write(Directory out, String name, Object value) =>
    File('${out.path}/$name').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(value),
    );
