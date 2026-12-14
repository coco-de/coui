import 'dart:isolate';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/web_scene.dart';
import 'package:docs_core/previews/web_registry.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:html/parser.dart' as html;
import 'package:jaspr/dom.dart' show Style, Styles, div, figure;
import 'package:jaspr/server.dart';
import 'package:test/test.dart';

import '../../src/manifest/capture_probes.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/web/docs_card_registry_ssr_source.dart';
import '../../src/web/docs_size_ssr_source.dart';
import '../../src/web/ssr_render.dart';
import '../../src/web/ssr_source_identity.dart';
import '../../src/web/web_capture_backend.dart';

const _kFlags = [
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
];

void main() {
  final scenes = readDocsScenes('button');
  final size = scenes.singleWhere((s) => s.tag == 'SizeSpec');
  final card = scenes.singleWhere(
    (s) => s.tag == 'Card' && s.attributes['title'] == 'rectangle',
  );

  for (final scene in [size, card]) {
    test('original ${scene.tag} emits only its typed Button roots', () async {
      final original = await _render(scene, enabled: false);
      final baseline = original.complete();
      expect(original.paint(), isNull);
      final actual = await _render(scene);
      final frame = actual.complete();
      final paint = actual.paint()!;
      // Independent SSR runs allocate process-local host IDs. Compare the
      // entire bodies from fresh isolates with the same initial ID state,
      // without resetting private counters or filtering any emitted markup.
      expect(
        await _bodyInFreshIsolate(scene, enabled: true),
        await _bodyInFreshIsolate(scene, enabled: false),
      );
      expect(frame, baseline);
      expect(actual.builds, 1);
      expect(paint.keys.toSet(), {
        'kind',
        'entryKey',
        'sceneTag',
        'sceneReference',
        'logicalUnitId',
        'frameKind',
        'currentFrameRaw',
        'roots',
        'suppliedInteriorsRead',
        'liveClientElementIdentityProved',
        ..._kFlags,
      });
      expect(paint['kind'], 'canonical-ssr-docs-button-paint-root-v1');
      expect(paint['currentFrameRaw'], frame['currentRaw']);
      expect(paint['frameKind'], frame['kind']);
      expect(paint['entryKey'], actual.entry.key);
      expect(paint['sceneTag'], scene.tag);
      expect(paint['sceneReference'], scene.reference);
      expect(paint['suppliedInteriorsRead'], false);
      expect(paint['liveClientElementIdentityProved'], false);
      for (final flag in _kFlags) {
        expect(paint[flag], false);
      }
      final roots = paint['roots']! as List;
      expect(roots, hasLength(scene.tag == 'SizeSpec' ? 6 : 1));
      final capture = html
          .parseFragment(actual.body)
          .querySelectorAll('[data-parity-key]')
          .single;
      var ownedFrame = capture;
      for (var depth = 0; depth < 4; depth++) {
        ownedFrame = ownedFrame.children[0];
      }
      for (final (index, value) in roots.indexed) {
        final row = value as Map;
        expect(row.keys.toSet(), {'role', 'pathFromFrame', 'button', 'root'});
        expect(row['pathFromFrame'], [
          if (scene.tag == 'SizeSpec') index else 0,
          0,
        ]);
        expect(
          row['role'],
          scene.tag == 'SizeSpec' ? 'size-row:$index.preview' : 'card-preview',
        );
        final button = row['button']! as Map;
        expect(button.keys.toSet(), {
          'variant',
          'size',
          'shape',
          'tag',
          'expanded',
          'enabled',
          'href',
          'external',
        });
        // The declaration's null is not filled from an effective DOM state.
        expect(button['enabled'], isNull);
        var ownNode = ownedFrame;
        for (final ordinal in row['pathFromFrame']! as List) {
          ownNode = ownNode.children[ordinal as int];
        }
        final root = row['root']! as Map;
        expect(root.keys.toSet(), {
          'nodeType',
          'namespaceURI',
          'localName',
          'attributes',
        });
        expect(root['nodeType'], 1);
        expect(root['namespaceURI'], 'http://www.w3.org/1999/xhtml');
        expect(root['localName'], ownNode.localName);
        expect(root['attributes'], {
          for (final attr in ownNode.attributes.entries)
            attr.key.toString(): attr.value,
        });
      }
      // Consumers receive copied data, never the cached mutable map itself.
      (paint['roots']! as List).clear();
      expect(
        actual.paint()!['roots'],
        hasLength(scene.tag == 'SizeSpec' ? 6 : 1),
      );
    });

    test('actual ${scene.tag} backend forwards a separate companion', () async {
      final frames = <Map<String, Object?>>[];
      final paints = <Map<String, Object?>>[];
      final original = kWebPreviewRegistry['button']!;
      var builds = 0;
      kWebPreviewRegistry['button'] = (context, variant) {
        builds++;
        return original(context, variant);
      };
      try {
        final body = await renderCaptureBodyHtml(
          _entry(scene),
          onCurrentBoxSource: frames.add,
          onCurrentDocsButtonPaintSource: paints.add,
        );
        expect(body, isNotEmpty);
        expect(builds, 1);
        expect(frames, hasLength(1));
        expect(paints, hasLength(1));
        expect(frames.single.containsKey('error'), false);
        expect(paints.single.containsKey('error'), false);
        expect(paints.single['currentFrameRaw'], frames.single['currentRaw']);
      } finally {
        kWebPreviewRegistry['button'] = original;
      }
    });
  }

  test('equal replacement after record is not the original Button', () async {
    await expectLater(
      _render(
        size,
        afterRecord: (registry) {
          final row = _rows(registry)[0];
          row.children[0] = (row.children[0] as coui.Button).copyWith();
        },
      ),
      throwsStateError,
    );
  });

  test(
    'one original Button cannot be duplicated into another size row',
    () async {
      await expectLater(
        _render(
          size,
          afterRecord: (registry) {
            final rows = _rows(registry);
            rows[1].children[0] = rows[0].children[0];
          },
        ),
        throwsStateError,
      );
    },
  );

  test('an unknown preview return after record is refused', () async {
    await expectLater(
      _render(
        size,
        afterRecord: (registry) {
          _rows(registry)[0].children[0] = const Component.empty();
        },
      ),
      throwsStateError,
    );
  });

  for (final field in ['attribute', 'style']) {
    test('observed root $field drift stays stale after restoration', () async {
      final actual = await _render(size);
      final render = _firstRoot(actual);
      final before = field == 'attribute' ? render.attributes : render.styles;
      try {
        if (field == 'attribute') {
          render.attributes = {...?before, 'data-negative': 'foreign'};
        } else {
          render.styles = {...?before, 'opacity': '0.25'};
        }
        expect(actual.complete, throwsStateError);
      } finally {
        if (field == 'attribute') {
          render.attributes = before;
        } else {
          render.styles = before;
        }
      }
      expect(actual.complete, throwsStateError);
      expect(actual.paint, throwsStateError);
    });
  }

  test(
    'observed render reparent cannot be restored into a fresh receipt',
    () async {
      final actual = await _render(size);
      final ownRoot = _firstRoot(actual);
      final parent = ownRoot.parent!;
      final second = _rows(actual.registry)[1].children[0];
      final foreign =
          currentSsrIdentityElement(
                actual.root,
                second,
              ).slot.target!.renderObject
              as MarkupRenderElement;
      parent.remove(ownRoot);
      foreign.attach(ownRoot);
      try {
        expect(actual.complete, throwsStateError);
      } finally {
        foreign.remove(ownRoot);
        parent.attach(ownRoot);
      }
      expect(actual.complete, throwsStateError);
      expect(actual.paint, throwsStateError);
    },
  );

  test('actual serialized body root tampering is refused', () async {
    final actual = await _render(size);
    final body = html.parseFragment(actual.body);
    final frame = body.querySelector('.docs-size-spec')!.children[0];
    frame.children[0].children[0].attributes['data-negative'] = 'foreign';
    expect(() => actual.complete(body.outerHtml), throwsStateError);
    expect(actual.complete, throwsStateError);
  });

  test(
    'unknown public slot and observed reentry close the companion',
    () async {
      final actual = await _render(size);
      expect(actual.paint, throwsStateError);
      final original = _rows(actual.registry)[0].children[0];
      final element = currentSsrIdentityElement(actual.root, original);
      final target = element.slot.target;
      try {
        element.slot.target = null;
        expect(actual.complete, throwsStateError);
      } finally {
        element.slot.target = target;
      }
      expect(actual.complete, throwsStateError);
      final second = await _render(card);
      expect(() => second.recorder.observe(second.root), throwsStateError);
      expect(second.complete, throwsStateError);
    },
  );
}

MatrixEntry _entry(DocsScene scene) {
  final key = 'button-${scene.reference}-light-defaultStyle';
  return MatrixEntry.fromJson({
    'component': 'button',
    'variant': scene.reference,
    'theme': 'light',
    'surfaceStyle': 'defaultStyle',
    'tier': 't2',
    'probes': captureProbes(
      key: key,
      component: 'button',
      variant: scene.reference,
      flutterClassName: scene.flutterOwnerType,
      docsScene: scene,
    ).map((p) => p.toJson()).toList(),
  });
}

List<figure> _rows(Component registry) =>
    ((registry as div).children[0] as div).children.cast<figure>();

MarkupRenderElement _firstRoot(_Fixture actual) {
  final original = _rows(actual.registry)[0].children[0];
  return currentSsrIdentityElement(
        actual.root,
        original,
      ).slot.target!.renderObject
      as MarkupRenderElement;
}

Future<String> _bodyInFreshIsolate(
  DocsScene scene, {
  required bool enabled,
}) => Isolate.run(() async {
  final fixture = await _render(scene, enabled: enabled);
  fixture.complete();
  return fixture.body;
});

Future<_Fixture> _render(
  DocsScene scene, {
  bool enabled = true,
  void Function(Component)? afterRecord,
}) async {
  final entry = _entry(scene);
  final size = scene.tag == 'SizeSpec'
      ? DocsSizeSsrSource.forEntry(entry, observeButtonPaintSource: enabled)
      : null;
  final card = scene.tag == 'Card'
      ? DocsCardRegistrySsrSource.forEntry(
          entry,
          scene,
          observeButtonPaintSource: enabled,
        )
      : null;
  final recorder = size ?? card!;
  Element? root;
  Component? registry;
  var builds = 0;
  final body = await renderComponentBodyHtml(
    _Build(entry, scene, recorder, (result) {
      builds++;
      registry = result;
      afterRecord?.call(result);
    }),
    onMountedRoot: (actual) {
      root = actual;
      recorder.observe(actual);
    },
  );
  return _Fixture(
    entry,
    body,
    root!,
    registry!,
    recorder,
    builds,
    size?.completeWithSerializedBody ?? card!.completeWithSerializedBody,
    () => size != null
        ? size.completedDocsButtonPaintSource
        : card!.completedDocsButtonPaintSource,
  );
}

final class _Fixture {
  const _Fixture(
    this.entry,
    this.body,
    this.root,
    this.registry,
    this.recorder,
    this.builds,
    this._complete,
    this.paint,
  );
  final MatrixEntry entry;
  final String body;
  final Element root;
  final Component registry;
  final CurrentSsrBoxSource recorder;
  final int builds;
  final Map<String, Object?> Function(String) _complete;
  final Map<String, Object?>? Function() paint;

  Map<String, Object?> complete([String? changedBody]) =>
      _complete(changedBody ?? body);
}

final class _Build extends StatelessComponent {
  const _Build(this.entry, this.scene, this.recorder, this.afterRecord);
  final MatrixEntry entry;
  final DocsScene scene;
  final CurrentSsrBoxSource recorder;
  final void Function(Component) afterRecord;

  @override
  Component build(BuildContext context) {
    final result = kWebPreviewRegistry['button']!(context, entry.variant);
    final capture = div(
      [docsSceneHost(scene, result)],
      styles: const Styles(raw: {'display': 'inline-block', 'width': '800px'}),
      attributes: {'data-parity-key': entry.key},
    );
    final source = recorder;
    if (source is DocsSizeSsrSource) source.recordScene(scene);
    recorder.recordBuild(result, capture);
    afterRecord(result);
    return Component.fragment([
      Style(styles: docsContentTheme().styles),
      coui.CoUIWeb(theme: coui.ThemeData.coui, child: capture),
    ]);
  }
}
