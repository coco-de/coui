import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:docs_core/internal/preview/web_playground_view.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Style, div;
import 'package:universal_web/web.dart' as web;

import '../../../src/model/docs_measurement_frame.dart';
import '../../../src/model/docs_surface_capture_request.dart';
import '../../../src/model/docs_surface_observation.dart';
import '../../../src/model/matrix_entry.dart';
import '../../../src/model/parity_theme.dart';
import '../../../src/model/parity_tier.dart';
import '../../../src/model/probe_spec.dart';
import '../../../src/model/property_field.dart';
import '../../../src/source/docs_capture_surface.dart';
import '../../../src/web/capture_settling.dart';
import '../../../src/web/client_docs_measurement_frame.dart';
import '../../../src/web/docs_measurement_frame.dart';
import '../../../src/web/runtime_capture_entry.dart' show runtimeCaptureApp;

const _kFixtureOrigin =
    'tool/parity/test/web/fixtures/'
    'docs_measurement_frame_controls.dart';

extension type _Exchange._(JSObject _) implements JSObject {
  external factory _Exchange({required JSObject request});
  external JSObject? get response;
  external String? get error;
}

extension type _RuntimeReply(JSObject _) implements JSObject {
  external JSObject get row;
  external set row(JSObject value);
  external web.Element get frame;
  external JSFunction get validateCurrentRead;
}

/// Synthetic input metadata; the mounted normal registry return is genuine.
/// This fixture is not a full-manifest, source-authentication or pairing test.
final class DocsMeasurementFrameFixture {
  DocsMeasurementFrameFixture({
    bool tall = false,
    this.runtimeBranch = true,
    this.runtimeConfigTransform,
  }) {
    final component = tall ? 'text-area' : 'button';
    scene = DocsScene(
      tag: 'Playground',
      attributes: {'component': component},
      selections: [
        PreviewSelection.playground(
          component,
          props: tall ? {'rows': '20'} : null,
        ),
      ],
      origins: [_kFixtureOrigin],
    );
    final key = '$component-${scene.reference}-light-defaultStyle';
    final entry = MatrixEntry(
      component: component,
      variant: scene.reference,
      theme: ParityTheme.light,
      surfaceStyle: coui.CoreSurfaceStyleId.defaultStyle,
      tier: ParityTier.t1,
      probes: [
        rootProbeSpec(key: key, flutterClassName: scene.flutterOwnerType),
      ],
    );
    final request = DocsSurfaceCaptureRequest(
      captureId: 'SYNTHETIC-normal-factory-frame-controls',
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
        themeMode: 'light',
        style: 'defaultStyle',
        interactionCase: 'original-initial-props',
        semanticCheckpoint: 'synthetic-inputs-genuine-client-mount',
        settlingPolicy:
            'normal-web-fonts-two-frames-and-finite-animation-completion',
        constraintPolicyId: 'new-declared-frame',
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
    final book = DocsMeasurementFrameBook(
      originalBook: DocsSurfaceCaptureBook(
        manifestSha256: 'e' * 64,
        captureId: 'SYNTHETIC-normal-factory-frame-controls',
        requests: [request],
      ),
      originalEntries: [entry],
      actualManifestSha256: 'e' * 64,
      scenesByVariant: {scene.reference: scene},
      recipe: _recipe(),
    );
    final Component originalApp;
    if (runtimeBranch) {
      final config = <String, Object?>{
        'key': entry.key,
        'component': entry.component,
        'variant': entry.variant,
        'width': 800,
        'scene': scene.toJson(),
        'docsMeasurementFrame': {
          'schemaVersion': 1,
          'book': book.toJson(),
          'descriptor': entry.toJson(),
        },
      };
      originalApp = runtimeCaptureApp(
        runtimeConfigTransform == null
            ? config
            : runtimeConfigTransform!(config),
      );
    } else {
      _input = WebDocsMeasurementFrameInput(
        frameCase: book.caseFor(entry),
        scene: scene,
      );
      _stage = WebDocsMeasurementFrame(input: input);
      originalApp = _app(stage);
    }
    app = _MountHost(child: originalApp, control: _mounts);
  }

  final bool runtimeBranch;
  final Map<String, Object?> Function(Map<String, Object?>)?
  runtimeConfigTransform;
  late final DocsScene scene;
  WebDocsMeasurementFrameInput? _input;
  WebDocsMeasurementFrame? _stage;
  WebDocsMeasurementFrameInput get input =>
      _input ?? (throw StateError('Mounted runtime input is not ready'));
  WebDocsMeasurementFrame get stage =>
      _stage ?? (throw StateError('Mounted runtime stage is not ready'));
  late final Component app;
  late final AppBinding binding;
  WebDocsMeasurementFrameWitness? _witness;
  _RuntimeReply? _runtimeReply;
  final _MountControl _mounts = _MountControl();

  Component _app(Component child) => Component.fragment([
    Style(styles: docsContentTheme().styles),
    coui.CoUIWeb(theme: .coui, child: buildWebPlaygroundRoot(child)),
  ]);

  Future<Map<String, Object?>> ready() async {
    // Keep normal font/two-frame readiness, then settle actual finite motion
    // before the first fixture read. The canonical producer is unchanged.
    await web.document.fonts.ready.toDart;
    await _frames();
    await settleFiniteCaptureAnimations(timeout: const Duration(seconds: 3));
    if (runtimeBranch) {
      final adapters = <ClientDocsMeasurementFrame>[];
      void visit(Element element) {
        final component = element.component;
        if (component is ClientDocsMeasurementFrame) adapters.add(component);
        element.visitChildren(visit);
      }

      final root = binding.rootElement;
      if (root == null) throw StateError('Actual runtime root required');
      visit(root);
      if (adapters.length != 1) {
        throw StateError('One actual new runtime adapter required');
      }
      final actualInput = adapters.single.input;
      actualInput.frameCase.requireScene(scene);
      if (_input != null && !identical(_input, actualInput)) {
        throw StateError('Original runtime input changed');
      }
      _input = actualInput;
    }
    final elements = _mountedStages();
    if (elements.length != 1) {
      throw StateError('One actual original frame stage is required');
    }
    final actualStage = elements.single.component as WebDocsMeasurementFrame;
    if (_stage != null && !identical(_stage, actualStage)) {
      throw StateError('Original runtime frame declaration changed');
    }
    _stage = actualStage;
    final witness = WebDocsMeasurementFrameWitness.bind(
      input: input,
      frameElement: elements.single,
    );
    _witness = witness;
    final row = runtimeBranch ? _readRuntime(witness) : witness.read().toJson();
    return {
      'normalSelectionFactoryCalls': input.normalSelectionFactoryCalls,
      'originalSelection': scene.selections.single.toJson(),
      'frameRow': row,
      'normalDocsEnvironmentRootReused': true,
      'actualRuntimeCaptureAppBranch': runtimeBranch,
      'fullManifestOrAuthenticationControl': false,
    };
  }

  /// Test controls may consume the same genuine mounted return without replay.
  WebDocsMeasurementFrameWitness get currentWitness {
    final witness = _witness;
    if (witness == null) throw StateError('Healthy ready must precede access');
    witness.requireCurrent();
    return witness;
  }

  Map<String, Object?> _readRuntime(WebDocsMeasurementFrameWitness witness) {
    final frameCase = input.frameCase;
    final exchange = _Exchange(
      request:
          {
                'schemaVersion': 1,
                'quantityId': DocsMeasurementFrameRecipe.quantity,
                'key': frameCase.key,
                'caseId': frameCase.caseId,
                'caseValueSha256': frameCase.caseSha256,
              }.jsify()!
              as JSObject,
    );
    witness.frame.node.dispatchEvent(
      web.CustomEvent(
        kDocsMeasurementFrameEvent,
        web.CustomEventInit(detail: exchange),
      ),
    );
    if (exchange.error != null || exchange.response == null) {
      throw StateError('Actual runtime exchange failed: ${exchange.error}');
    }
    final reply = _RuntimeReply(exchange.response!);
    if (!identical(reply.frame, witness.frame.node) || !_valid(reply)) {
      throw StateError('Actual runtime returned a foreign/stale frame');
    }
    _runtimeReply = reply;
    return DocsMeasurementFrameRow.fromJson(
      reply.row.dartify(),
      frameCase: frameCase,
      expectedPlatform: 'web',
    ).toJson();
  }

  bool _valid(_RuntimeReply reply) {
    final value = reply.validateCurrentRead.callAsFunction();
    return value != null &&
        value.isA<JSBoolean>() &&
        (value as JSBoolean).toDart;
  }

  List<Element> _mountedStages() {
    final root = binding.rootElement;
    if (root == null) throw StateError('A genuine client mount is required');
    final found = <Element>[];
    void visit(Element element) {
      final component = element.component;
      if (component is WebDocsMeasurementFrame &&
          identical(component.input, input)) {
        found.add(element);
      }
      element.visitChildren(visit);
    }

    visit(root);
    return found;
  }

  Future<Map<String, Object?>> mutateAndReject(String mutation) async {
    final witness = _witness;
    if (witness == null) {
      throw StateError('Healthy ready must precede mutation');
    }
    // A spontaneous stale baseline is never classified as mutation evidence.
    witness.requireCurrent();
    final runtimeReply = _runtimeReply;
    if (runtimeReply != null && !_valid(runtimeReply)) {
      throw StateError('Actual runtime baseline was already stale');
    }
    if (mutation == 'foreign-runtime-row' || mutation == 'root-theme') {
      if (runtimeReply == null) {
        throw StateError('These controls require the actual runtime exchange');
      }
      final originalRow = runtimeReply.row;
      final root = web.document.documentElement;
      if (root == null) throw StateError('Actual document root required');
      final originalTheme = root.getAttribute('data-theme');
      var rejected = false;
      try {
        if (mutation == 'foreign-runtime-row') {
          runtimeReply.row = originalRow.dartify().jsify()! as JSObject;
        } else {
          root.setAttribute(
            'data-theme',
            originalTheme == 'dark' ? 'light' : 'dark',
          );
        }
        rejected = !_valid(runtimeReply);
      } finally {
        runtimeReply.row = originalRow;
        if (originalTheme == null) {
          root.removeAttribute('data-theme');
        } else {
          root.setAttribute('data-theme', originalTheme);
        }
      }
      witness.requireCurrent();
      if (!rejected ||
          !_valid(runtimeReply) ||
          !identical(runtimeReply.row, originalRow) ||
          root.getAttribute('data-theme') != originalTheme) {
        throw StateError('Runtime mutation rejection/restoration failed');
      }
      return {
        'mutation': mutation,
        'healthyCachedBaselineBeforeMutation': true,
        'runtimeCachedReadRejected': true,
        'exactOriginalReferenceAndThemeRestored': true,
        'runtimeValidAfterRestoration': true,
        'metadataOrEnvironmentOnly': true,
        'normalSelectionFactoryCalls': input.normalSelectionFactoryCalls,
      };
    }
    final originalStyle = witness.frame.node.getAttribute('style');
    switch (mutation) {
      case 'width':
        witness.frame.node.setAttribute(
          'style',
          '$originalStyle; width: 799px;',
        );
      case 'minimum-height':
        witness.frame.node.setAttribute(
          'style',
          '$originalStyle; min-height: 201px;',
        );
      case 'alignment':
        witness.frame.node.setAttribute(
          'style',
          '$originalStyle; align-items: flex-start;',
        );
      case 'padding':
        witness.frame.node.setAttribute(
          'style',
          '$originalStyle; padding: 1px;',
        );
      case 'border':
        witness.frame.node.setAttribute(
          'style',
          '$originalStyle; border: 1px solid;',
        );
      case 'overflow-clip':
        witness.frame.node.setAttribute(
          'style',
          '$originalStyle; overflow: hidden;',
        );
      case 'same-valued-return':
        final original = input.originalReturn;
        if (original is! coui.Button) {
          throw StateError(
            'This authored mutation requires its original Button',
          );
        }
        witness.returnElement.update(original.copyWith());
      case 'same-valued-frame':
        final original = witness.frameWrapperElement.component;
        if (original is! div) {
          throw StateError('Original public div wrapper required');
        }
        witness.frameWrapperElement.update(
          div(
            original.children,
            styles: original.styles,
            attributes: original.attributes,
            classes: original.classes,
            id: original.id,
          ),
        );
      case 'cloned-frame':
        final node = witness.frame.node;
        node.parentNode!.replaceChild(node.cloneNode(true), node);
      case 'reparent-seat':
        witness.frame.node.parentNode!.appendChild(witness.seat.node);
      case 'duplicate-mount':
        _mounts.add(WebDocsMeasurementFrame(input: input));
        await _frames();
        if (_mountedStages().length != 2) {
          throw StateError('Two actual new-frame mounts were not established');
        }
      default:
        throw ArgumentError.value(mutation);
    }
    String reject(void Function() operation) {
      try {
        operation();
      } on Object catch (error) {
        if (error is! StateError ||
            !error.message.startsWith('DOCS_MEASUREMENT_FRAME_')) {
          rethrow;
        }
        return error.message;
      }
      throw StateError('An actual foreign mutation remained accepted');
    }

    final cachedReason = reject(witness.requireCurrent);
    final freshReason = reject(() {
      WebDocsMeasurementFrameWitness.bind(
        input: input,
        frameElement: witness.frameElement,
      ).read();
    });
    final runtimeRejected = runtimeReply == null || !_valid(runtimeReply);
    if (!runtimeRejected) {
      throw StateError(
        'Actual runtime validator accepted the foreign mutation',
      );
    }
    return {
      'mutation': mutation,
      'healthyCachedBaselineBeforeMutation': true,
      'cachedRejected': true,
      'cachedReason': cachedReason,
      'freshBindRejected': true,
      'freshReason': freshReason,
      'runtimeCachedReadRejected': runtimeReply == null ? null : true,
      'normalSelectionFactoryCalls': input.normalSelectionFactoryCalls,
    };
  }
}

/// Test-owned state adds a sibling without resetting/rebootstrapping a binding
/// or inspecting any production State. The original runtime child is retained.
final class _MountControl {
  void Function(Component)? _addDuplicate;

  void add(Component frame) {
    final add = _addDuplicate;
    if (add == null) {
      throw StateError('A current test host is required');
    }
    add(frame);
  }
}

final class _MountHost extends StatefulComponent {
  const _MountHost({required this.child, required this.control});
  final Component child;
  final _MountControl control;

  @override
  State<_MountHost> createState() => _MountHostState();
}

final class _MountHostState extends State<_MountHost> {
  Component? _duplicate;

  @override
  void initState() {
    super.initState();
    component.control._addDuplicate = _handleDuplicate;
  }

  void _handleDuplicate(Component frame) {
    if (_duplicate != null) {
      throw StateError('Only one duplicate is declared');
    }
    setState(() => _duplicate = frame);
  }

  @override
  Component build(BuildContext context) => Component.fragment([
    component.child,
    if (_duplicate != null) buildWebPlaygroundRoot(_duplicate!),
  ]);

  @override
  void dispose() {
    component.control._addDuplicate = null;
    super.dispose();
  }
}

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final complete = Completer<void>();
    web.window.requestAnimationFrame(
      ((JSNumber _) => complete.complete()).toJS,
    );
    await complete.future;
  }
}

DocsMeasurementSource _source(String symbol) => DocsMeasurementSource(
  repoPath: _kFixtureOrigin,
  sha256: 'a' * 64,
  symbol: 'SYNTHETIC-input-only-$symbol',
);

DocsMeasurementFrameRecipe _recipe() => DocsMeasurementFrameRecipe.closedV1(
  widthContractSource: _source('width'),
  framePolicySource: _source('frame-policy'),
  backdropTokenSource: _source('semantic-backdrop'),
  platformInputs: {
    for (final platform in ['flutter', 'web'])
      platform: DocsMeasurementPlatformInputs(
        selectionFactory: _source('$platform-factory'),
        themeOrigin: _source('$platform-theme'),
        localeOrigin: _source('$platform-locale'),
        surfaceStyleOrigin: _source('$platform-material'),
        backdropResolver: _source('$platform-resolver'),
      ),
  },
);
