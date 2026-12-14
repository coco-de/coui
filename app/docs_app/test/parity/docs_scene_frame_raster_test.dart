import 'dart:convert';
import 'dart:io';

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_app/src/markdown/docs_tag.dart';
import 'package:docs_core/internal/preview/flutter_stage.dart' show DocsStage;
import 'package:flutter/rendering.dart' as rendering;
import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_test/flutter_test.dart';

import 'docs_scene_frame_raster.dart';

// A separate opt-in artifact output; ordinary tests retain their PNGs in memory.
// The existing producer CLI, capture directory and baselines are untouched.
const _out = String.fromEnvironment('COUI_DOCS_SCENE_FRAME_OUT');

DocsTag _originalTag(String name) {
  final source = File('../../docs_core/content/components/button.md')
      .readAsStringSync();
  return findDocsTags(source).map((match) => match.tag).singleWhere(
    (tag) => tag.name == name &&
        (name == 'Preview'
            ? tag.attributes['component'] == 'button'
            : tag.attributes['demo'] == 'button/anatomy'),
  );
}

Future<void> _mount(
  WidgetTester tester,
  NativeDocsSceneFrameMount frame, {
  bool bind = true,
}) async {
  final incomingPhysicalSize = tester.view.physicalSize;
  final incomingDevicePixelRatio = tester.view.devicePixelRatio;
  addTearDown(() {
    tester.view.physicalSize = incomingPhysicalSize;
    tester.view.devicePixelRatio = incomingDevicePixelRatio;
  });
  tester.view.physicalSize = const widgets.Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(frame.close);
  await tester.pumpWidget(
    coui.CoUIApp(
      theme: coui.ThemeData.fromCore(coui.CoreThemePresets.light),
      scaling: .desktop,
      home: widgets.SingleChildScrollView(child: frame.widget),
    ),
  );
  await tester.pumpAndSettle();
  if (bind) frame.bindCurrent();
}

void main() {
  final recorded = <Map<String, Object?>>[];
  setUpAll(() {
    if (_out.isEmpty) return;
    if (!_out.startsWith('/') || _out.split('/').contains('..') ||
        FileSystemEntity.typeSync(_out, followLinks: false) !=
            FileSystemEntityType.notFound) {
      throw StateError('Opt-in scene-frame output must be a fresh absolute path.');
    }
    Directory(_out).createSync(recursive: true);
  });
  tearDownAll(() {
    if (_out.isEmpty) return;
    File('$_out/index.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'implementedTags': ['Preview', 'Anatomy'],
        'completedLocalPngs': recorded.length,
        'captures': recorded,
        'wholeSixTagCaptureClaimed': false,
        ...NativeDocsSceneFrameMount.unproved,
      }),
    );
  });

  for (final tag in ['Preview', 'Anatomy']) {
    testWidgets('normal $tag frame owns its actual original PNG', (tester) async {
      final frame = NativeDocsSceneFrameMount(originalTag: _originalTag(tag));
      await _mount(tester, frame);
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
      expect(facts['logicalUnitId'], 'registry-scene-frame');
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
      expect(frame.history()['completed'], true);
      await expectLater(frame.capture(), throwsStateError);
      if (_out.isNotEmpty) {
        final file = File('$_out/${tag.toLowerCase()}.png');
        file.writeAsBytesSync(capture.pngBytes, flush: true);
        recorded.add({
          'sceneTag': tag,
          'png': file.path,
          'pngBytes': file.lengthSync(),
          'facts': capture.facts,
        });
      }
    });
  }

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
    final frame = NativeDocsSceneFrameMount(originalTag: _originalTag('Preview'));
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
    final frame = NativeDocsSceneFrameMount(originalTag: _originalTag('Anatomy'));
    await _mount(tester, frame);
    await tester.pumpWidget(const widgets.SizedBox.shrink());
    expect(frame.requireCurrent, throwsStateError);
    expect(frame.history()['completed'], false);
  });

  testWidgets('close during actual image await prevents late completion', (
    tester,
  ) async {
    final frame = NativeDocsSceneFrameMount(originalTag: _originalTag('Preview'));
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
}
