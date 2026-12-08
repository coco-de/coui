import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Style;
import 'package:universal_web/web.dart' as web;

import '../../../src/model/docs_surface_capture_request.dart';
import '../../../src/model/docs_variant_row_body.dart';
import '../../../src/model/matrix_entry.dart';
import '../../../src/web/capture_settling.dart';
import '../../../src/web/docs_variant_row_body.dart';

const _kNormalLifecycleDeadline = Duration(seconds: 5);
const _kEmptyFixtureApp = Component.fragment([]);

const kDocsVariantRowBodyFixtureHeadId =
    '__COUI_DOCS_VARIANT_ROW_BODY_INPUT_V1__';
const kDocsVariantRowBodyFixtureHeadType =
    'application/vnd.coui.docs-variant-row-body+json';

/// Actual whole-book fixture inputs, without a synthetic/Playground fallback.
/// The external normal emitter supplies normal CSS, fonts and the original
/// viewport.
final class DocsVariantRowBodyFixtureInput {
  DocsVariantRowBodyFixtureInput._(
    this.book,
    this.entry,
    this._head,
    this._text,
  );

  factory DocsVariantRowBodyFixtureInput.fromDocument() {
    final matches = web.document.querySelectorAll(
      '[id="$kDocsVariantRowBodyFixtureHeadId"]',
    );
    if (matches.length != 1) {
      throw StateError('VARIANT_BODY_FIXTURE_ONE_HEAD_REQUIRED');
    }
    final head = web.document.getElementById(kDocsVariantRowBodyFixtureHeadId);
    if (head == null || !identical(matches.item(0), head)) {
      throw StateError('VARIANT_BODY_FIXTURE_ONE_HEAD_REQUIRED');
    }
    if (!identical(head.parentNode, web.document.head) ||
        head.localName != 'script' ||
        head.getAttribute('type') != kDocsVariantRowBodyFixtureHeadType ||
        head.attributes.length != 2) {
      throw StateError('VARIANT_BODY_FIXTURE_NONEXECUTABLE_HEAD_REQUIRED');
    }
    final text = head.textContent;
    if (text == null) {
      throw const FormatException('Literal whole body book text required.');
    }
    final value = jsonDecode(text);
    if (value is! Map ||
        value.length != 3 ||
        !value.containsKey('schemaVersion') ||
        !value.containsKey('book') ||
        !value.containsKey('descriptor') ||
        value['schemaVersion'] is! int ||
        value['schemaVersion'] != 1) {
      throw const FormatException('Unknown VariantRow fixture input.');
    }
    final book = DocsVariantRowBodyBook.fromJson(value['book']);
    final descriptor = Map<String, Object?>.from(value['descriptor']! as Map);
    final entry = MatrixEntry.fromJson(descriptor);
    final bodyCase = book.caseFor(entry);
    if (!bodyCase.supportsBody ||
        docsSurfaceJsonSha256(descriptor) !=
            docsSurfaceJsonSha256(entry.toJson())) {
      throw const FormatException(
        'Original normal VariantRow descriptor required.',
      );
    }
    return DocsVariantRowBodyFixtureInput._(book, entry, head, text)
      ..requireCurrent();
  }

  final DocsVariantRowBodyBook book;
  final MatrixEntry entry;
  final web.Element _head;
  final String _text;

  void requireCurrent() {
    final matches = web.document.querySelectorAll(
      '[id="$kDocsVariantRowBodyFixtureHeadId"]',
    );
    if (matches.length != 1 ||
        !identical(matches.item(0), _head) ||
        !identical(_head.parentNode, web.document.head) ||
        _head.textContent != _text ||
        _head.attributes.length != 2 ||
        _head.getAttribute('type') != kDocsVariantRowBodyFixtureHeadType) {
      throw StateError('VARIANT_BODY_FIXTURE_HEAD_CHANGED');
    }
    book.caseFor(entry);
  }
}

/// Two independent, equal-input normal scene mounts; one scene call per input.
/// Exercises real normal factories with supplied metadata.
/// This is not runtime main.
final class DocsVariantRowBodyFixture {
  DocsVariantRowBodyFixture(this.declaration) {
    final bodyCase = declaration.book.caseFor(declaration.entry);
    input = WebDocsVariantRowBodyInput(
      bodyCase: bodyCase,
      scene: bodyCase.originalScene,
    );
    foreignInput = WebDocsVariantRowBodyInput(
      bodyCase: bodyCase,
      scene: bodyCase.originalScene,
    );
    final normalApp = Component.fragment([
      Style(styles: docsContentTheme().styles),
      coui.CoUIWeb(theme: .coui, child: _FixtureHost(this)),
    ]);
    app = StatefulBuilder(
      builder: (context, setter) {
        _setAppState = setter;
        return _appVisible ? normalApp : _kEmptyFixtureApp;
      },
    );
  }

  final DocsVariantRowBodyFixtureInput declaration;
  late final WebDocsVariantRowBodyInput input;
  late final WebDocsVariantRowBodyInput foreignInput;
  late final Component app;
  late final ClientAppBinding binding;
  late void Function(void Function()) _setState;
  late StateSetter _setAppState;
  bool _appVisible = true;
  bool _readyAttempted = false;
  Object? _normalHostSettlement;
  final _originalReturnNodes = <web.Node>[];
  Future<Map<String, Object?>>? _cleanup;
  bool _replaceHost = false;
  bool _duplicate = false;
  WebDocsVariantRowBodyWitness? _witness;
  WebDocsVariantRowBodyWitness? _foreignWitness;
  DocsVariantRowBodyRow? _row;
  DocsVariantRowBodyRow? _foreignRow;

  WebDocsVariantRowBodyWitness get witness =>
      _witness ?? (throw StateError('Healthy ready required'));
  WebDocsVariantRowBodyWitness get foreignWitness =>
      _foreignWitness ?? (throw StateError('Healthy foreign ready required'));

  /// The same actual host checkpoint used before the initial body witnesses.
  Object get normalHostSettlement {
    _requireNormalHostCurrent();
    return _normalHostSettlement!;
  }

  Map<String, Object?>? get retainedBodyRow => _row?.toJson();
  Map<String, Object?>? get retainedForeignBodyRow => _foreignRow?.toJson();

  Future<Map<String, Object?>> ready() async {
    if (_readyAttempted) {
      throw StateError('Fixture ready is one-shot; no recache');
    }
    _readyAttempted = true;
    declaration.requireCurrent();
    if (web.window.innerWidth != 800 ||
        web.window.innerHeight != 1200 ||
        web.window.devicePixelRatio != 1) {
      throw StateError('VARIANT_BODY_FIXTURE_ORIGINAL_VIEWPORT_REQUIRED');
    }
    await _prepareNormalHost();
    declaration.requireCurrent();
    _requireNormalHostCurrent();
    _witness = WebDocsVariantRowBodyWitness.bind(
      input: input,
      hostElement: _element(input.host),
    );
    _foreignWitness = WebDocsVariantRowBodyWitness.bind(
      input: foreignInput,
      hostElement: _element(foreignInput.host),
    );
    witness.requireCurrent();
    foreignWitness.requireCurrent();
    _originalReturnNodes.addAll([
      witness.returnRender.node,
      foreignWitness.returnRender.node,
    ]);
    _requireNormalHostCurrent();
    final row = witness.read(
      checkpoint: {
        'phase':
            'fixture-after-normal-fonts-two-frames-host-and-finite-settlement',
        'ordinaryNormalHostCheckpointCurrentBeforeRead': true,
        'actualRuntimeCaptureAppBranch': false,
      },
    );
    // Retain each actual returned read before a later currentness operation.
    _row = row;
    _requireNormalHostCurrent();
    final foreign = foreignWitness.read(
      checkpoint: {
        'ordinaryNormalHostCheckpointCurrentBeforeRead': true,
      },
    );
    _foreignRow = foreign;
    _requireNormalHostCurrent();
    return {
      'bodyRow': row.toJson(),
      'foreignBodyRow': foreign.toJson(),
      'independentHealthyMounts':
          !identical(witness.bodyElement, foreignWitness.bodyElement) &&
          !identical(witness.returnElement, foreignWitness.returnElement) &&
          !identical(
            witness.returnRender.node,
            foreignWitness.returnRender.node,
          ),
      'equalOriginalSelection':
          docsSurfaceJsonSha256(input.scene.selections.single.toJson()) ==
          docsSurfaceJsonSha256(foreignInput.scene.selections.single.toJson()),
      'sceneFactoryCalls': input.sceneFactoryCalls,
      'foreignSceneFactoryCalls': foreignInput.sceneFactoryCalls,
      'actualRuntimeCaptureAppBranch': false,
      'metadataSource': 'supplied-whole-original-book-no-fixture-fallback',
      'normalHostSettledBeforeInitialWitness': true,
      'normalHostCheckpointCurrentAfterInitialReads': true,
    };
  }

  Future<Map<String, Object?>> mutateAndReject(String command) async {
    _requireNormalHostCurrent();
    declaration.requireCurrent();
    witness.requireCurrent();
    foreignWitness.requireCurrent();
    final before = jsonEncode(_row?.toJson());
    String expected;
    void Function()? restore;
    var guarded = witness.requireCurrent;
    switch (command) {
      case 'foreign-input':
        expected = 'DOCS_VARIANT_BODY_FOREIGN_INPUT';
        guarded = () => witness.requireFor(foreignInput);
      case 'same-valued-return':
        expected = 'DOCS_VARIANT_BODY_SINGLE_MOUNT_REQUIRED';
        final originalElement = witness.returnElement;
        if (identical(input.originalReturn, foreignInput.originalReturn)) {
          throw StateError('Independent original returns required');
        }
        originalElement.update(foreignInput.originalReturn);
        await _frames();
      case 'foreign-body':
        expected = 'DOCS_VARIANT_BODY_NORMAL_MOUNT_REQUIRED';
        _setState(() {
          _replaceHost = true;
        });
        await _frames();
        if (!binding.isClient ||
            !identical(witness.hostElement.component, foreignInput.host) ||
            [input.host, input.body, input.originalReturn].any(
              (declaration) => _elements(declaration).isNotEmpty,
            ) ||
            [
              foreignInput.host,
              foreignInput.body,
              foreignInput.originalReturn,
            ].any((declaration) => _elements(declaration).length != 2)) {
          throw StateError(
            'Foreign body must replace the original normal mount',
          );
        }
      case 'clone-render-node':
        expected = 'DOCS_VARIANT_BODY_CONNECTED_DOM_REQUIRED';
        final node = witness.returnRender.node;
        final parent = node.parentNode!;
        final clone = node.cloneNode(true);
        parent.replaceChild(clone, node);
        restore = () => parent.replaceChild(node, clone);
      case 'reparent-return-node':
        expected = 'DOCS_VARIANT_BODY_RENDER_EDGE_CHANGED';
        final node = witness.returnRender.node;
        final parent = node.parentNode!;
        final next = node.nextSibling;
        foreignWitness.bodyRender.node.appendChild(node);
        restore = () => parent.insertBefore(node, next);
      case 'duplicate-mount':
        expected = 'DOCS_VARIANT_BODY_SINGLE_MOUNT_REQUIRED';
        _setState(() {
          _duplicate = true;
        });
        await _frames();
      case 'rebuild-stage':
        expected = 'DOCS_VARIANT_BODY_STALE';
        witness.bodyElement.markNeedsBuild();
        await _frames();
      case 'changed-original-label':
        expected = 'Original normal body scene or metadata changed.';
        final old = input.scene.attributes['label'];
        input.scene.attributes['label'] = '${old ?? ''} changed';
        restore = () {
          if (old == null) {
            input.scene.attributes.remove('label');
          } else {
            input.scene.attributes['label'] = old;
          }
        };
      default:
        throw ArgumentError.value(command, 'command', 'Unknown body control');
    }
    Object? rejection;
    try {
      try {
        guarded();
      } on Object catch (error) {
        if (error is StateError) {
          if (error.message != expected) {
            rethrow;
          }
        } else if (error is FormatException) {
          if (command != 'changed-original-label' ||
              error.message != expected) {
            rethrow;
          }
        } else {
          rethrow;
        }
        rejection = error;
      }
      if (rejection == null) {
        throw StateError('Original body guard unexpectedly accepted $command');
      }
      if (command == 'rebuild-stage') {
        _rejectState(
          () => WebDocsVariantRowBodyWitness.bind(
            input: input,
            hostElement: witness.hostElement,
          ),
          expected,
        );
      }
    } finally {
      restore?.call();
    }
    if (jsonEncode(_row?.toJson()) != before ||
        input.sceneFactoryCalls != 1 ||
        foreignInput.sceneFactoryCalls != 1) {
      throw StateError('Historical row or scene-entry call count changed');
    }
    return {
      'command': command,
      'healthyBaselineBeforeMutation': true,
      'normalHostCheckpointCurrentBeforeMutation': true,
      'guardRejected': true,
      'reason': '$rejection',
      'historicalBodyRowUnchanged': true,
      'sceneFactoryCalls': input.sceneFactoryCalls,
      'foreignSceneFactoryCalls': foreignInput.sceneFactoryCalls,
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }

  Future<void> _prepareNormalHost() async {
    final clock = Stopwatch()..start();
    Duration remaining() {
      final left = _kNormalLifecycleDeadline - clock.elapsed;
      if (left <= Duration.zero) {
        throw TimeoutException(
          'VARIANT_BODY_FIXTURE_NORMAL_READINESS_TIMED_OUT',
          _kNormalLifecycleDeadline,
        );
      }
      return left;
    }

    // Ordinary CoUIWeb also installs this host. Its public internal entry is
    // idempotent; no fixture-specific renderer or selector ownership is added.
    SurfaceRefractionHost.install();
    await web.document.fonts.ready.toDart.timeout(remaining());
    declaration.requireCurrent();
    await _frames().timeout(remaining());
    declaration.requireCurrent();
    while (true) {
      final checkpoint = await SurfaceRefractionHost.whenSettled(
        timeout: remaining(),
      ).timeout(remaining());
      declaration.requireCurrent();
      await settleFiniteCaptureAnimations().timeout(remaining());
      declaration.requireCurrent();
      if (SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
        _normalHostSettlement = checkpoint;
        return;
      }
      // Only real pre-cache lifecycle work is awaited under the one deadline.
      // No witness, body read, factory return or cached sample is replaced.
    }
  }

  void _requireNormalHostCurrent() {
    final checkpoint = _normalHostSettlement;
    if (checkpoint == null ||
        !SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
      throw StateError('VARIANT_BODY_FIXTURE_NORMAL_HOST_CHANGED');
    }
  }

  /// One terminal cleanup result, retained separately from any body read.
  Future<Map<String, Object?>> cleanup() => _cleanup ??= _cleanupNormalApp();

  Future<Map<String, Object?>> _cleanupNormalApp() async {
    final historical = jsonEncode([retainedBodyRow, retainedForeignBodyRow]);
    final errors = <String>[];
    final observedNodes = List<web.Node>.of(_originalReturnNodes);
    var normalTreeEmpty = false;
    var returnsDisconnected = false;
    var hostSettled = false;
    var bindingDetached = false;
    try {
      final root = binding.rootElement;
      if (root == null) {
        throw StateError('Normal cleanup requires the retained root binding.');
      }
      void visit(Element element) {
        if (identical(element.component, input.originalReturn) ||
            identical(element.component, foreignInput.originalReturn)) {
          final render = element.slot.target?.renderObject;
          if (render is! DomRenderElement) {
            throw StateError('Normal cleanup return node is unavailable.');
          }
          if (!observedNodes.any((node) => identical(node, render.node))) {
            observedNodes.add(render.node);
          }
        }
        element.visitChildren(visit);
      }

      visit(root);
    } on Object catch (error) {
      errors.add('observe-normal-returns: $error');
    }
    try {
      _setAppState(() => _appVisible = false);
      await _frames().timeout(_kNormalLifecycleDeadline);
      final appElement = _element(app);
      final direct = <Element>[];
      appElement.visitChildElements(direct.add);
      if (direct.length != 1 ||
          !identical(direct.single.component, _kEmptyFixtureApp)) {
        throw StateError('Normal parent did not commit its empty app.');
      }
      final remaining = <Element>[];
      direct.single.visitChildElements(remaining.add);
      if (remaining.isNotEmpty) {
        throw StateError('Normal parent removal left mounted app children.');
      }
      normalTreeEmpty = true;
      if (observedNodes.isEmpty ||
          observedNodes.any((node) => node.isConnected)) {
        throw StateError('Observed normal returns remain connected.');
      }
      returnsDisconnected = true;
    } on Object catch (error) {
      errors.add('normal-parent-removal: $error');
    }
    try {
      SurfaceRefractionHost.uninstall();
      final checkpoint = await SurfaceRefractionHost.whenSettled(
        timeout: _kNormalLifecycleDeadline,
      ).timeout(_kNormalLifecycleDeadline);
      if (!SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
        throw StateError('Normal cleanup host settlement is not current.');
      }
      hostSettled = true;
    } on Object catch (error) {
      errors.add('normal-host-shutdown: $error');
    }
    if (normalTreeEmpty) {
      try {
        binding.detachRootComponent();
        bindingDetached = true;
      } on Object catch (error) {
        errors.add('detach-empty-binding: $error');
      }
    }
    final historyUnchanged =
        historical == jsonEncode([retainedBodyRow, retainedForeignBodyRow]);
    if (!historyUnchanged) errors.add('Historical body row changed.');
    return {
      'cleanupComplete':
          normalTreeEmpty &&
          returnsDisconnected &&
          hostSettled &&
          bindingDetached &&
          historyUnchanged &&
          errors.isEmpty,
      'normalRendererAppEmptied': normalTreeEmpty,
      'observedReturnNodes': observedNodes.length,
      'observedReturnNodesDisconnected': returnsDisconnected,
      'normalHostCleanupCheckpointCurrent': hostSettled,
      'emptyBindingDetached': bindingDetached,
      'historicalBodyRowUnchanged': historyUnchanged,
      'retainedBodyRow': retainedBodyRow,
      'retainedForeignBodyRow': retainedForeignBodyRow,
      'cleanupErrors': errors,
      'cleanupDirectDOMErasurePerformed': false,
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }

  Element _element(Component declaration) {
    final found = _elements(declaration);
    if (found.length != 1) {
      throw StateError('Exactly one normal declaration mount required');
    }
    return found.single;
  }

  List<Element> _elements(Component declaration) {
    final found = <Element>[];
    void visit(Element e) {
      if (identical(e.component, declaration)) {
        found.add(e);
      }
      e.visitChildren(visit);
    }

    final root = binding.rootElement;
    if (root == null) {
      throw StateError('Actual client root required');
    }
    visit(root);
    return found;
  }
}

final class _FixtureHost extends StatefulComponent {
  const _FixtureHost(this.fixture);
  final DocsVariantRowBodyFixture fixture;
  @override
  State<_FixtureHost> createState() => _FixtureHostState();
}

final class _FixtureHostState extends State<_FixtureHost> {
  @override
  Component build(BuildContext context) {
    final fixture = component.fixture.._setState = setState;
    return Component.fragment([
      if (fixture._replaceHost)
        fixture.foreignInput.host
      else
        fixture.input.host,
      fixture.foreignInput.host,
      if (fixture._duplicate) fixture.input.host,
    ]);
  }
}

void _rejectState(void Function() read, String expected) {
  try {
    read();
  } on Object catch (error) {
    if (error is! StateError || error.message != expected) {
      rethrow;
    }
    return;
  }
  throw StateError('Expected exact rejection: $expected');
}

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(
      (num _) {
        done.complete();
      }.toJS,
    );
    await done.future;
  }
}
