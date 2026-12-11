import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../helpers/test_app.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_capture_context.dart';
import 'docs_capture_padding.dart';
import 'docs_capture_sample.dart';
import 'docs_capture_surface.dart';

final class _Ambient extends StatefulWidget {
  const _Ambient({
    required this.initialDpr,
    required this.scaler,
    required this.child,
    super.key,
  });

  final double initialDpr;
  final TextScaler scaler;
  final Widget child;

  @override
  State<_Ambient> createState() => _AmbientState();
}

final class _AmbientState extends State<_Ambient> {
  late double _dpr = widget.initialDpr;

  void changeDpr(double actual) => setState(() => _dpr = actual);

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(devicePixelRatio: _dpr, textScaler: widget.scaler),
    child: widget.child,
  );
}

Future<List<NativeDocsCaptureSample>> _mount(
  WidgetTester tester, {
  bool dark = false,
  bool pair = false,
  double ambientDpr = 1.25,
  TextScaler scaler = TextScaler.noScaling,
  GlobalKey<_AmbientState>? ambientKey,
  void Function(NativeDocsCaptureSample Function())? onRebind,
}) async {
  final scene = readDocsScenes(
    'button',
  ).firstWhere((candidate) => candidate.tag == 'Playground');
  final contract = DocsCaptureSurface(scene, sourceComponent: 'button');
  // Synthetic hashes exercise receipt mechanics, not source authentication.
  final authority = SceneValueAuthority(
    component: 'button',
    reference: scene.reference,
    tag: scene.tag,
    documentPath: 'context-witness-mechanics/button.md',
    documentSha256: 'a'.padLeft(64, 'a'),
    sourceClosureSha256: 'b'.padLeft(64, 'b'),
    manifestSha256: 'c'.padLeft(64, 'c'),
    sceneValueSha256: contract.sceneValueSha256,
  );
  final receipts = OfficialPreviewReceipts.capture(
    registry: kFlutterPreviewRegistry,
    epoch: 'button-context-test',
  );
  final builder = kFlutterPreviewRegistry['button']!;
  final keys = <GlobalKey>[];
  final mounts = <Widget>[];
  for (var index = 0; index < (pair ? 2 : 1); index++) {
    final token = receipts.authorize(
      entryKey: 'normal-context-button-$index',
      component: 'button',
      variant: scene.reference,
      builder: builder,
      sceneValueAuthority: authority,
    );
    final actualReturn = builder(scene.reference);
    final key = GlobalKey();
    final keyed = KeyedSubtree(key: key, child: actualReturn);
    receipts.record(token: token, keyedHandle: keyed, result: actualReturn);
    keys.add(key);
    mounts.add(keyed);
  }
  await tester.pumpWidget(
    buildTestApp(
      _Ambient(
        key: ambientKey,
        initialDpr: ambientDpr,
        scaler: scaler,
        child: pair
            ? Row(
                children: [
                  for (final mount in mounts) Expanded(child: mount),
                ],
              )
            : mounts.single,
      ),
      theme: coui.ThemeData.fromCore(
        dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  List<NativeDocsCaptureSample> bindCurrent() => [
    for (var index = 0; index < keys.length; index++)
      (() {
        final receipt = receipts.requireMounted(
          captureRoot: keys[index].currentContext! as Element,
          entryKey: 'normal-context-button-$index',
          component: 'button',
          variant: scene.reference,
          epoch: 'button-context-test',
          sceneValueAuthority: authority,
        );
        final surface = NativeDocsCaptureSurface.bind(
          contract: contract,
          receipt: receipt,
        );
        return NativeDocsCaptureSample.read(
          surface,
          padding: NativeDocsCapturePadding.bind(surface: surface),
        );
      })(),
  ];
  // Re-authenticate actual mounted returns; never call a registry factory here.
  onRebind?.call(() => bindCurrent().single);
  return bindCurrent();
}

Map<String, Object?> _object(Object? value) =>
    (value! as Map).cast<String, Object?>();

Map<String, Object?> _facts(NativeDocsCaptureContext context) =>
    _object(context.raw['facts']);

Map<String, Object?> _role(NativeDocsCaptureContext context, String name) =>
    _object(_object(_facts(context)['roles'])[name]);

Map<String, Object?> _bounds(BoxConstraints constraints) {
  Map<String, Object?> bound(double value) => value == double.infinity
      ? const DocsContextBound.unbounded().toJson()
      : DocsContextBound.finite(value).toJson();
  return {
    'minWidth': bound(constraints.minWidth),
    'maxWidth': bound(constraints.maxWidth),
    'minHeight': bound(constraints.minHeight),
    'maxHeight': bound(constraints.maxHeight),
  };
}

void _reject(String code, void Function() read) {
  expect(
    read,
    throwsA(isA<StateError>().having((error) => error.message, 'code', code)),
  );
  debugPrint('NATIVE_CONTEXT_REJECTION $code');
}

String? _stateGuard(void Function() read) {
  try {
    read();
    return null;
  } on Object catch (error) {
    if (error is! StateError) rethrow;
    return error.message;
  }
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('normal receipt reads actual role contexts dark=$dark', (
      tester,
    ) async {
      final sample = (await _mount(tester, dark: dark)).single;
      final viewport = tester.view.physicalSize;
      final dpr = tester.view.devicePixelRatio;
      final context = NativeDocsCaptureContext.read(sample);
      final surface = sample.surface;
      for (final role in <String, RenderBox>{
        'geometry': surface.geometry,
        'paint': surface.paint,
        'text': surface.text,
      }.entries) {
        final observed = _role(context, role.key);
        expect(
          observed['incomingConstraints'],
          _bounds(role.value.constraints),
        );
        expect(observed['renderViewReached'], isTrue);
        expect(
          _object(observed['ambientMediaQuery'])['devicePixelRatio'],
          1.25,
        );
      }
      final paragraph = _object(_facts(context)['usedParagraph']);
      expect(paragraph['direction'], surface.text.textDirection.name);
      expect(
        _object(paragraph['textScaler'])['publicNoScalingConstant'],
        identical(surface.text.textScaler, TextScaler.noScaling),
      );
      final view = _object(_facts(context)['renderView']);
      expect(
        _object(view['physicalView'])['devicePixelRatio'],
        tester.view.devicePixelRatio,
      );
      final inputs = _object(_facts(context)['producerInputs']);
      expect(_object(inputs['integerWidthPin'])['available'], isFalse);
      expect(_object(inputs['rasterPixelRatio'])['available'], isFalse);
      final checkpoint = _object(context.raw['checkpoint']);
      expect(checkpoint['frameId'], isNull);
      expect(checkpoint['sourceProofId'], isNull);
      expect(checkpoint['schedulerPhase'], SchedulerPhase.idle.name);
      context.requireFor(sample);
      expect(tester.view.physicalSize, viewport);
      expect(tester.view.devicePixelRatio, dpr);
      final detachedCopy = context.raw;
      _object(detachedCopy['facts']).clear();
      expect(_facts(context), isNotEmpty);
      expect(
        DocsSurfaceContextFacts.fromJson(context.raw).toJson(),
        context.raw,
      );
    });
  }

  testWidgets(
    'actual finite to unbounded constraints invalidate same-size read',
    (
      tester,
    ) async {
      final sample = (await _mount(tester)).single;
      final surface = sample.surface;
      final component = surface.componentElement;
      final button = surface.button;
      final box = surface.geometry;
      final original = box.constraints;
      final size = box.size;
      final finite = BoxConstraints(
        minWidth: original.minWidth,
        minHeight: original.minHeight,
        maxWidth: size.width + 64,
        maxHeight: size.height + 64,
      );
      try {
        box.layout(finite, parentUsesSize: true);
        expect(
          box.size,
          size,
          reason: 'The owner and measured size must survive.',
        );
        _reject('DOCS_OPACITY_PATH_CHANGED', sample.requireCurrent);
        tester.binding.rootPipelineOwner
          ..flushLayout()
          ..flushCompositingBits()
          ..flushPaint();
        expect(sample.surface, same(surface));
        expect(component.widget, same(button));
        expect(component.findRenderObject(), same(box));
        expect(box.constraints, finite);
        expect(box.size, size);
        sample.requireCurrent();
        final context = NativeDocsCaptureContext.read(sample);
        final unbounded = finite.copyWith(maxWidth: double.infinity);
        box.layout(unbounded, parentUsesSize: true);
        expect(box.size, size);
        _reject('DOCS_OPACITY_PATH_CHANGED', sample.requireCurrent);
        tester.binding.rootPipelineOwner
          ..flushLayout()
          ..flushCompositingBits()
          ..flushPaint();
        expect(sample.surface, same(surface));
        expect(component.widget, same(button));
        expect(component.findRenderObject(), same(box));
        expect(box.constraints, unbounded);
        expect(box.size, size);
        sample.requireCurrent();
        _reject('DOCS_CAPTURE_CONTEXT_CHANGED', context.requireCurrent);
        final fresh = NativeDocsCaptureContext.read(sample);
        expect(
          _object(_role(fresh, 'geometry')['incomingConstraints'])['maxWidth'],
          {'kind': 'unbounded'},
        );
      } finally {
        box.layout(original, parentUsesSize: true);
      }
    },
  );

  testWidgets('ambient DPR mutation rejects cache without inventing view DPR', (
    tester,
  ) async {
    final key = GlobalKey<_AmbientState>();
    late NativeDocsCaptureSample Function() rebind;
    final sample = (await _mount(
      tester,
      ambientKey: key,
      onRebind: (current) => rebind = current,
    )).single;
    // This healthy baseline and the normal lifecycle update are outside the
    // guard-catching code: setup/notification errors cannot count as rejection.
    final context = NativeDocsCaptureContext.read(sample)..requireCurrent();
    sample.requireCurrent();
    final physicalDpr = tester.view.devicePixelRatio;
    final physicalSize = tester.view.physicalSize;
    key.currentState!.changeDpr(3.125);
    await tester.pump();
    expect(tester.takeException(), isNull);
    final sourceGuard = _stateGuard(sample.requireCurrent);
    final contextGuard = _stateGuard(context.requireCurrent);
    expect(
      contextGuard,
      anyOf(
        'DOCS_CAPTURE_SURFACE_STALE',
        'DOCS_CAPTURE_PADDING_STALE',
        'DOCS_CAPTURE_SAMPLE_CHANGED',
        'DOCS_CAPTURE_CONTEXT_CHANGED',
      ),
    );
    expect(contextGuard, sourceGuard ?? 'DOCS_CAPTURE_CONTEXT_CHANGED');
    debugPrint(
      'NATIVE_AMBIENT_DPR_REJECTION '
      'origin=${sourceGuard == null ? 'context' : 'existing-source'} '
      'code=$contextGuard',
    );
    final freshSample = rebind();
    expect(
      identical(
        freshSample.surface.receipt.result,
        sample.surface.receipt.result,
      ),
      isTrue,
      reason: 'The once-authored normal registry return must remain identical.',
    );
    final fresh = NativeDocsCaptureContext.read(freshSample);
    expect(
      _object(
        _role(fresh, 'geometry')['ambientMediaQuery'],
      )['devicePixelRatio'],
      3.125,
    );
    expect(
      _object(
        _object(_facts(fresh)['renderView'])['physicalView'],
      )['devicePixelRatio'],
      physicalDpr,
    );
    expect(tester.view.devicePixelRatio, physicalDpr);
    expect(tester.view.physicalSize, physicalSize);
    fresh.requireCurrent();
  });

  testWidgets(
    'actual physical view DPR changes reject an otherwise-current read',
    (
      tester,
    ) async {
      final sample = (await _mount(tester)).single;
      final context = NativeDocsCaptureContext.read(sample);
      final original = tester.view.devicePixelRatio;
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = original + 0.5;
      sample.requireCurrent();
      _reject('DOCS_CAPTURE_CONTEXT_CHANGED', context.requireCurrent);
      final fresh = NativeDocsCaptureContext.read(sample);
      expect(
        _object(
          _object(_facts(fresh)['renderView'])['physicalView'],
        )['devicePixelRatio'],
        original + 0.5,
      );
      expect(
        _object(
          _role(fresh, 'geometry')['ambientMediaQuery'],
        )['devicePixelRatio'],
        1.25,
      );
    },
  );

  testWidgets('changed used direction rejects actual declaration incoherence', (
    tester,
  ) async {
    final sample = (await _mount(tester)).single;
    final context = NativeDocsCaptureContext.read(sample);
    final surface = sample.surface;
    final component = surface.componentElement;
    final button = surface.button;
    final geometry = surface.geometry;
    final geometrySize = geometry.size;
    final paragraph = surface.text;
    final original = paragraph.textDirection;
    final changed = original == TextDirection.ltr
        ? TextDirection.rtl
        : TextDirection.ltr;
    final constraints = paragraph.constraints;
    final paragraphSize = paragraph.size;
    final span = paragraph.text;
    final declarationElement = tester.element(
      find.byElementPredicate(
        (element) =>
            element.widget is RichText &&
            identical(element.findRenderObject(), paragraph),
      ),
    );
    final declaration = declarationElement.widget as RichText;
    final declaredDirection =
        declaration.textDirection ?? Directionality.of(declarationElement);
    expect(declaredDirection, original);
    try {
      paragraph
        ..textDirection = changed
        ..layout(constraints, parentUsesSize: true);
      _reject('DOCS_OPACITY_PATH_CHANGED', sample.requireCurrent);
      tester.binding.rootPipelineOwner
        ..flushLayout()
        ..flushCompositingBits()
        ..flushPaint();
      expect(sample.surface, same(surface));
      expect(component.widget, same(button));
      expect(component.findRenderObject(), same(geometry));
      expect(geometry.size, geometrySize);
      expect(surface.text, same(paragraph));
      expect(paragraph.constraints, constraints);
      expect(paragraph.size, paragraphSize);
      expect(paragraph.text, same(span));
      expect(paragraph.textDirection, changed);
      expect(declarationElement.widget, same(declaration));
      expect(
        declaration.textDirection ?? Directionality.of(declarationElement),
        declaredDirection,
      );
      // Paint has completed without rebuilding the original declaration. The
      // actual used direction alone remains incoherent with that declaration.
      sample.requireCurrent();
      _reject(
        'DOCS_CAPTURE_CONTEXT_TEXT_DECLARATION_CHANGED',
        context.requireCurrent,
      );
    } finally {
      paragraph
        ..textDirection = original
        ..layout(constraints, parentUsesSize: true);
    }
  });

  testWidgets('actual nonidentity scaler mapping remains explicitly unproved', (
    tester,
  ) async {
    final sample = (await _mount(
      tester,
      scaler: const TextScaler.linear(1.2),
    )).single;
    final context = NativeDocsCaptureContext.read(sample);
    expect(sample.surface.text.textScaler, isNot(TextScaler.noScaling));
    expect(
      _object(_object(_facts(context)['usedParagraph'])['textScaler']),
      {
        'publicNoScalingConstant': false,
        'mapping': 'unproved-arbitrary-scaling-function',
      },
    );
    context.requireCurrent();
  });

  testWidgets('equal-sized foreign actual sample cannot supply context', (
    tester,
  ) async {
    final samples = await _mount(tester, pair: true);
    final context = NativeDocsCaptureContext.read(samples.first);
    expect(
      samples.first.surface.geometry.size,
      samples.last.surface.geometry.size,
    );
    samples.last.requireCurrent();
    _reject(
      'DOCS_CAPTURE_CONTEXT_FOREIGN_SAMPLE',
      () => context.requireFor(samples.last),
    );
    context.requireFor(samples.first);
  });

  testWidgets('scheduler changes are volatile observations, not frame proof', (
    tester,
  ) async {
    final sample = (await _mount(tester)).single;
    final context = NativeDocsCaptureContext.read(sample);
    final checkpoint = _object(context.raw['checkpoint']);
    expect(checkpoint['hasScheduledFrame'], isFalse);
    SchedulerBinding.instance.scheduleFrame();
    expect(SchedulerBinding.instance.hasScheduledFrame, isTrue);
    context.requireCurrent();
    expect(context.raw['checkpoint'], checkpoint);
    expect(checkpoint['frameId'], isNull);
    await tester.pump();
  });
}
