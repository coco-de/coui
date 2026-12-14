/// Root builds this separate entry with the normal Jaspr embedded toolchain.
library;

import 'dart:convert';
import 'dart:io';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/shared/docs_locale.dart';
import 'package:docs_core/site_head.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_content/jaspr_content.dart';

import '../layouts/manual_layout.dart';
import '../layouts/site_chrome.dart';
import 'normal_playground_capture.dart';
import 'normal_playground_capture.server.options.dart';

Future<void> main() async {
  Jaspr.initializeApp(options: defaultServerOptions);
  final inputPath = Platform.environment['COUI_NORMAL_PLAYGROUND_BUILD_INPUT'];
  if (inputPath == null || inputPath.isEmpty) {
    throw StateError('An explicit normal Playground build input is required.');
  }
  final payload = File(inputPath).readAsStringSync();
  runApp(await normalPlaygroundDocument(payload));
}

/// The normal page data loader and layout head, with the same capture body.
/// Site metadata remains owned by content/_data and the original layout.
Future<Component> normalPlaygroundDocument(String payload) async {
  final input = (jsonDecode(payload) as Map).cast<String, Object?>();
  final logical = input['sourcePath']! as String;
  final root = Directory(input['sourceRoot']! as String).absolute;
  if (logical.startsWith('/') || logical.split('/').contains('..')) {
    throw StateError('The original logical document path is required.');
  }
  final source = File(input['sourceFile']! as String).absolute;
  if (source.path != File('${root.path}/$logical').absolute.path) {
    throw StateError('The physical document must match its original logical path.');
  }
  if (source.readAsStringSync() != input['markdown']) {
    throw StateError('The original Playground document changed before build.');
  }
  final parsed = parseOriginalDocsScenePage(
    input['markdown']! as String,
    sourcePath: input['sourcePath']! as String,
  );
  await FilesystemDataLoader(
    '${root.path}/docs_core/content/_data',
  ).loadData(parsed.page);
  return Document(
      lang: docsLanguageCode,
      meta: const {},
      head: const ManualLayout().buildHead(parsed.page).toList(),
      styles: docsContentTheme().styles,
      body: siteAppRoot(
        child: Component.fragment([
          const SiteChromeHead(),
          NormalPlaygroundCapture(payload: payload),
        ]),
      ),
  );
}
