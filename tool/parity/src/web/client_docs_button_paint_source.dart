import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:coui_web/src/internal/surface_dom_owner_contract.dart'
    show SurfaceDomCommitAck;
import 'package:coui_web/src/internal/surface_dom_owner_inputs.dart';
import 'package:coui_web/src/internal/surface_dom_owner_web.dart'
    show SurfaceDomOwnerHandle, surfaceDomOwnerFor;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Styles, a, code, div, figure, section;
import 'package:universal_web/web.dart' as web;

import '../model/box_observation_source_spec.dart';
import '../model/docs_original_button_role_capture.dart';
import '../model/docs_scene_frame_context.dart';
import '../model/docs_surface_capture_request.dart';
import '../source/docs_live_source_run.dart';
import '../source/docs_original_button_role.dart';
import '../source/docs_original_button_role_registry.dart';
import 'capture_settling.dart';
import 'client_box_source_protocol.dart';
import 'current_client_box_source.dart';
import 'docs_authored_button_declaration.dart';
import 'docs_original_button_role_live_read.dart';
import 'docs_original_button_role_surface.dart';
import 'docs_original_variant_row_factory.dart';

@JS('location.href')
external String get _currentURL;

@JS('Object.keys')
external JSArray<JSString> _objectKeys(JSObject value);

extension type _Event(JSObject _) implements JSObject {
  external JSObject? get detail;
  external JSObject? get target;
}
extension type _Exchange(JSObject _) implements JSObject {
  external JSAny? get request;
  external JSObject? get response;
  external set response(JSObject? value);
  external String? get error;
  external set error(String value);
}
extension type _Reply._(JSObject _) implements JSObject {
  external factory _Reply({
    required JSObject receipt,
    required JSObject capture,
    required JSObject layoutRoot,
    required JSArray<JSObject> roots,
    required JSFunction validateCurrentBinding,
  });
  external JSObject get receipt;
  external JSObject get capture;
  external JSObject get layoutRoot;
  external JSArray<JSObject> get roots;
  external JSFunction get validateCurrentBinding;
}
extension type _Root._(JSObject _) implements JSObject {
  external factory _Root({required String role, required JSObject node});
  external String get role;
  external JSObject get node;
}

extension type _RoleReply._(JSObject _) implements JSObject {
  external factory _RoleReply({
    required JSObject capture,
    required JSFunction validateCurrentBinding,
  });
  external JSObject get capture;
  external JSFunction get validateCurrentBinding;
}

/// Separate opt-in exchange; the existing root-only reply is unchanged.
const kClientDocsButtonConsumedRolesEvent =
    'coui-parity-current-docs-button-consumed-roles';

/// Historical local-origin diagnostics; this is not an authority transport.
const kClientDocsButtonRoleSourceOriginEvent =
    'coui-parity-current-docs-button-role-source-origin';

/// Opt-in cached history only, with no live validation or source operation.
const kClientDocsButtonRoleSourceOriginHistoryEvent =
    'coui-parity-current-docs-button-role-source-origin-history';

extension type _RoleOriginHistoryReply._(JSObject _) implements JSObject {
  external factory _RoleOriginHistoryReply({required JSFunction readHistory});
}

extension type _RoleOriginReply._(JSObject _) implements JSObject {
  external factory _RoleOriginReply({
    required JSObject diagnostics,
    required JSFunction validateCurrentBinding,
  });
  external JSObject get diagnostics;
  external JSFunction get validateCurrentBinding;
}

const _kReadyAttribute = 'data-parity-client-button-ready';
const _kInitializationTimeout = Duration(seconds: 5);

const _kUnproved = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

/// One original normal client factory operation with an unchanged root-only
/// default. Separate opt-in role reads use the selected Button/plain Text
/// adapter; supplied leading/trailing slots and private State remain opaque.
final class ClientDocsButtonPaintSource
    implements CurrentDocumentationClientSource {
  ClientDocsButtonPaintSource._(
    this.config,
    this.descriptor,
    this.scene, {
    DocsOriginalVariantRowFactory? normalVariantRowFactory,
    DocsOriginalButtonRoleCase? rootRoleCase,
    List<WebDocsOriginalButtonRoleLiveRead>? rootEndpoints,
  }) : _normalVariantRowFactory = normalVariantRowFactory,
       _rootRoleCase = rootRoleCase,
       _rootEndpoints = Map.identity()
         ..addEntries([
           for (final endpoint
               in rootEndpoints ?? const <WebDocsOriginalButtonRoleLiveRead>[])
             MapEntry(endpoint.binding.recipe, endpoint),
         ]),
       _configBytes = jsonEncode(config),
       _descriptorBytes = jsonEncode(descriptor);

  static ClientDocsButtonPaintSource? fromConfig(Map<String, Object?> config) =>
      _fromConfig(config);

  /// The compiled Root supplies exact prefactory objects and proposal ports.
  /// No controller, acceptance function or serialized authority enters here.
  static ClientDocsButtonPaintSource forRoot({
    required Map<String, Object?> config,
    required DocsOriginalButtonRoleCase roleCase,
    required List<WebDocsOriginalButtonRoleLiveRead> endpoints,
  }) {
    roleCase.requireCurrent();
    if (config['originalButtonRoleSourceOrigin'] == true ||
        endpoints.length != roleCase.roles.length ||
        endpoints.indexed.any(
          (item) =>
              !identical(item.$2.binding.roleCase, roleCase) ||
              !identical(item.$2.binding.recipe, roleCase.roles[item.$1]),
        )) {
      throw _changed('exact Root-selected prefactory role proposal ports');
    }
    final source = _fromConfig(
      config,
      rootRoleCase: roleCase,
      rootEndpoints: endpoints,
    );
    if (source == null) throw _changed('normal original Root source required');
    return source;
  }

  static ClientDocsButtonPaintSource? _fromConfig(
    Map<String, Object?> config, {
    DocsOriginalButtonRoleCase? rootRoleCase,
    List<WebDocsOriginalButtonRoleLiveRead>? rootEndpoints,
  }) {
    final raw = config['currentClientBoxSource'];
    if (raw is! Map || raw['kind'] != kClientDocsButtonPaintSourceKind) {
      return null;
    }
    const keys = {'kind', 'entryKey', 'source', 'renderPhase'};
    final sceneRaw = config['scene'];
    if (raw.length != keys.length ||
        !keys.every(raw.containsKey) ||
        raw['entryKey'] != config['key'] ||
        raw['renderPhase'] != kClientBoxSourcePhase ||
        config['component'] != 'button' ||
        sceneRaw is! Map) {
      throw _changed('closed original descriptor');
    }
    final scene = rootRoleCase?.scene ?? DocsScene.fromJson(sceneRaw.cast());
    if (docsSurfaceJsonSha256(sceneRaw) !=
        docsSurfaceJsonSha256(scene.toJson())) {
      throw _changed('same Root-selected normal scene');
    }
    final source = _sourceFor(scene);
    if (scene.reference != config['variant'] ||
        scene.attributes['component'] != 'button' ||
        scene.selections.length != (scene.tag == 'SizeSpec' ? 6 : 1) ||
        jsonEncode(raw['source']) != jsonEncode(source.toJson())) {
      throw _changed('exact original scene and source tuple');
    }
    if (config.containsKey('sceneFrameContext')) {
      final profile = config['sceneFrameContext'];
      if (profile is! String) throw _changed('closed scene profile');
      DocsSceneFrameContextProfile.fromName(profile);
    }
    if (config.containsKey('originalButtonRoleCase')) {
      final roleCase = DocsOriginalButtonRoleCase.fromJson(
        config['originalButtonRoleCase'],
      );
      if (roleCase.originalKey != config['key'] ||
          docsSurfaceJsonSha256(roleCase.scene.toJson()) !=
              docsSurfaceJsonSha256(scene.toJson())) {
        throw _changed('original role case and normal scene correspondence');
      }
    }
    final origin = config['originalButtonRoleSourceOrigin'];
    if ((origin != null && origin is! bool) ||
        (origin == true && !config.containsKey('originalButtonRoleCase'))) {
      throw _changed('closed opt-in original role origin configuration');
    }
    if (scene.tag == 'VariantRow' &&
        !config.containsKey('originalButtonRoleCase')) {
      throw _changed(
        'original row roles require their separate internal entry',
      );
    }
    if (scene.tag != 'VariantRow' &&
        config.containsKey('normalOriginalVariantRowInput')) {
      throw _changed('foreign original row AST');
    }
    return ClientDocsButtonPaintSource._(
      config,
      raw.cast<String, Object?>(),
      scene,
      rootRoleCase: rootRoleCase,
      rootEndpoints: rootEndpoints,
      normalVariantRowFactory: scene.tag == 'VariantRow'
          ? DocsOriginalVariantRowFactory.fromConfig(config, scene)
          : null,
    );
  }

  final DocsOriginalVariantRowFactory? _normalVariantRowFactory;
  final DocsOriginalButtonRoleCase? _rootRoleCase;
  final Map<DocsOriginalButtonRoleRecipe, WebDocsOriginalButtonRoleLiveRead>
  _rootEndpoints;
  final _rootArmed = Completer<void>();
  late final void Function() _rootReadOperation;
  late final void Function() _rootCurrentOperation;
  bool _rootReadAttempted = false;
  final _rootRoleFailures =
      Map<DocsOriginalButtonRoleRecipe, String>.identity();

  /// Only the typed Root path shares its actual parsed scene with the factory.
  DocsScene? get rootSelectedScene => _rootRoleCase?.scene;
  int get normalFactoryCalls => _recordedBuild ? 1 : 0;

  Future<void> readRootRoleGroup() async {
    if (_rootRoleCase == null) throw _changed('Root proposal source required');
    await _rootArmed.future;
    await _initialization!;
    _rootReadOperation();
  }

  void requireRootCurrent() {
    if (_rootRoleCase == null) throw _changed('Root proposal source required');
    _rootCurrentOperation();
  }

  /// Constructor facts from the exact completed normal role selected by Root.
  /// This returns data only and never performs another factory or source read.
  Map<String, Object?> readRootRoleAuthoredButtonDeclaration(
    DocsOriginalButtonRoleDeclaration binding,
  ) {
    if (_busy) {
      _retired = true;
      throw _changed('non-reentrant Root authored declaration');
    }
    _busy = true;
    try {
      return _guard(() {
        final endpoint = _rootEndpoints[binding.recipe];
        if (_rootRoleCase == null ||
            !_rootReadAttempted ||
            !identical(binding.roleCase, _rootRoleCase) ||
            endpoint == null ||
            !identical(endpoint.binding, binding) ||
            !endpoint.ownerRegistered) {
          throw _changed('exact completed Root-selected role declaration');
        }
        final read = endpoint.resolveRead(binding);
        final readIdentity = read.readIdentity;
        final surface = read.owner;
        if (surface is! WebDocsOriginalButtonRoleSurface ||
            !identical(surface.recipe, binding.recipe) ||
            !identical(read.request, binding.request)) {
          throw _changed('exact held Root role surface and request');
        }
        final button = surface.button;
        void current() {
          requireRootCurrent();
          if (!identical(_rootEndpoints[binding.recipe], endpoint) ||
              !identical(endpoint.resolveRead(binding), read) ||
              !identical(read.readIdentity, readIdentity) ||
              !identical(read.owner, surface) ||
              !identical(surface.button, button) ||
              !identical(surface.componentElement.component, button)) {
            throw _changed('same held Root role Button and completed read');
          }
          read.requireCurrent();
          _requireActive();
        }

        current();
        final child = button.child;
        final literal = jsonEncode(webAuthoredButtonConstructorFacts(button));
        current();
        if (!identical(button.child, child)) {
          throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_RETURN_CHANGED');
        }
        return (jsonDecode(literal) as Map).cast<String, Object?>();
      });
    } finally {
      _busy = false;
    }
  }

  String? retainedRootRoleFailure(DocsOriginalButtonRoleRecipe recipe) =>
      _rootRoleFailures[recipe];

  /// Internal normal-AST factory, not a replacement renderer or style bridge.
  Component buildOriginalVariantRow(DocsScene actualScene) => _guard(() {
    final factory = _normalVariantRowFactory;
    if (factory == null || actualScene.tag != 'VariantRow') {
      throw _changed('one original normal VariantRow factory required');
    }
    return factory.build(actualScene);
  });

  final Map<String, Object?> config;
  final Map<String, Object?> descriptor;
  final DocsScene scene;
  final String _configBytes;
  final String _descriptorBytes;
  _Input? _input;
  DocsOriginalButtonRoleCase? _roleCase;
  DocsLiveSourceRunController? _roleOriginController;
  final _roleOriginSlots =
      Map<DocsOriginalButtonRoleRecipe, _RoleOriginSlot>.identity();
  Map<String, Object?>? _roleOriginDiagnostics;
  String? _roleOriginHistoryLiteral;
  bool get _originEnabled => config['originalButtonRoleSourceOrigin'] == true;
  bool _recordedBuild = false;
  bool _armed = false;
  bool _retired = false;
  bool _busy = false;
  Future<void>? _initialization;
  void Function()? _remove;

  void _requireActive() {
    if (_retired ||
        jsonEncode(config) != _configBytes ||
        jsonEncode(config['currentClientBoxSource']) != _descriptorBytes) {
      throw _changed('retired observer or changed frozen input');
    }
  }

  T _guard<T>(T Function() action) {
    try {
      _requireActive();
      return action();
    } on Object {
      _retired = true;
      rethrow;
    }
  }

  /// The normal harness calls this before its single documentation factory.
  /// The retained recipe/request is later used by the mounted role read.
  void prepareDocumentationBuild(DocsScene actualScene) => _guard(() {
    final rootCase = _rootRoleCase;
    if (rootCase != null) {
      if (_roleCase != null ||
          _input != null ||
          _recordedBuild ||
          !identical(actualScene, rootCase.scene)) {
        throw _changed('one exact Root-selected normal factory');
      }
      rootCase.requireCurrent();
      _roleCase = rootCase;
      return;
    }
    if (!_originEnabled) return;
    if (_roleCase != null || _input != null || _recordedBuild) {
      throw _changed('one prefactory original role declaration');
    }
    _roleCase = DocsOriginalButtonRoleCase.fromJson(
      config['originalButtonRoleCase'],
    ).forActualScene(actualScene);
    final registry = DocsOriginalButtonRoleRegistry(cases: [_roleCase!]);
    for (final binding in registry.bindingsForCase(_roleCase!)) {
      _roleOriginSlots[binding.recipe] = _RoleOriginSlot(binding);
    }
    final controller = DocsLiveSourceRunController(
      registry: registry,
      runId: 'original-role:${_roleCase!.originalKey}',
      registrations: [
        for (final slot in _roleOriginSlots.values)
          DocsLiveSourceEndpointRegistration(
            endpoint: slot.endpoint,
            ownedChannel: slot.channel,
          ),
      ],
    );
    for (final slot in _roleOriginSlots.values) {
      slot.endpoint.attachEnrollment(
        controller.enrollmentFor(
          endpoint: slot.endpoint,
          ownedChannel: slot.channel,
        ),
      );
    }
    _roleOriginController = controller;
    _sealRoleOriginHistory();
  });

  void _sealRoleOriginHistory() {
    // Only cached dictionaries and strings are serialized here. No source,
    // currentness, controller acceptance or field-origin operation may enter.
    _roleOriginHistoryLiteral = jsonEncode({
      'schemaVersion': 2,
      'kind': 'original-Button-role-source-origin-history',
      'originalKey': _roleCase!.originalKey,
      'historicalOnly': true,
      'groupComplete': false,
      'roles': [for (final slot in _roleOriginSlots.values) slot.diagnostics],
      'scope': 'cached-completed-read-data-only',
      'externalParentAuthorityProved': false,
      ..._kUnproved,
    });
  }

  @override
  void recordDocumentationBuild({
    required DocsScene scene,
    required Component content,
    required div host,
    required div capture,
  }) => _guard(() {
    if (_input != null ||
        _recordedBuild ||
        jsonEncode(scene.toJson()) != jsonEncode(this.scene.toJson())) {
      throw _changed('one actual original documentation factory operation');
    }
    if (config.containsKey('originalButtonRoleCase')) {
      if (_originEnabled || _rootRoleCase != null) {
        if (_roleCase == null || !identical(_roleCase!.scene, scene)) {
          throw _changed('same prefactory original scene and role request');
        }
      } else {
        _roleCase = DocsOriginalButtonRoleCase.fromJson(
          config['originalButtonRoleCase'],
        ).forActualScene(scene);
      }
    }
    _input = _Input(
      scene,
      content,
      host,
      capture,
      normalVariantRowFactory: _normalVariantRowFactory,
    );
  });

  @override
  void recordBuild(Component registryResult, div capture) => _guard(() {
    final input = _input;
    if (_recordedBuild ||
        input == null ||
        !identical(input.host, registryResult) ||
        !identical(input.capture, capture) ||
        capture.attributes?['data-parity-key'] != descriptor['entryKey'] ||
        capture.attributes?['data-parity-client-key'] !=
            descriptor['entryKey']) {
      throw _changed('same original normal host and capture, once');
    }
    input.requireCurrentDeclarations();
    _recordedBuild = true;
  });

  @override
  void arm(Element root, {required bool Function() isMounted}) => _guard(() {
    if (_armed || _initialization != null || !_recordedBuild || !isMounted()) {
      throw _changed('one actual mounted generation');
    }
    _armed = true;
    final baseline = _input!.read(root);
    final capture = baseline.capture.node;
    final url = _currentURL;
    _Read? initial;
    Object? settlement;
    Object? initializationFailure;
    StackTrace? initializationStack;
    var ready = false;

    void requireInitializingMount({bool marked = false}) {
      _requireActive();
      if (!isMounted() ||
          _currentURL != url ||
          !capture.isConnected ||
          capture.getAttribute(_kReadyAttribute) !=
              (marked ? descriptor['entryKey'] : null)) {
        throw _changed('original initializing mount or readiness marker');
      }
      final current = _input!.read(root);
      if (!baseline.sameInitializingMount(current)) {
        throw _changed(
          'original factory/Element/render/node initialization: '
          '${baseline.initializingChangeSummary(current)}',
        );
      }
    }

    void failInitialization(Object error, StackTrace stack) {
      final firstFailure = initializationFailure == null;
      initializationFailure ??= error;
      initializationStack ??= stack;
      _retired = true;
      if (firstFailure) {
        try {
          web.console.error('CLIENT_DOCS_BUTTON_INITIALIZATION: $error'.toJS);
        } on Object {
          // Failure-only logging cannot replace the original failure.
        }
      }
      // Only our retained harness node can publish the failure sentinel.
      // Error details never enter DOM attributes, and disposal writes nothing.
      try {
        if (isMounted() &&
            _currentURL == url &&
            capture.isConnected &&
            capture.getAttribute('data-parity-key') == descriptor['entryKey'] &&
            capture.getAttribute('data-parity-client-key') ==
                descriptor['entryKey']) {
          capture.setAttribute(_kReadyAttribute, 'failed');
        }
      } on Object {
        // Preserve the original initialization failure if publication fails.
      }
    }

    void requireReady() {
      if (initializationFailure != null) {
        Error.throwWithStackTrace(initializationFailure!, initializationStack!);
      }
      _requireActive();
      if (!ready || initial == null || settlement == null) {
        throw _changed('normal initialization has not completed');
      }
      if (!SurfaceRefractionHost.isCurrentSettlement(settlement!)) {
        throw _changed('normal initialization settlement changed');
      }
    }

    Future<void> initialize() async {
      try {
        final clock = Stopwatch()..start();
        Duration remaining() {
          final value = _kInitializationTimeout - clock.elapsed;
          if (value <= Duration.zero) {
            throw TimeoutException(
              'CLIENT_DOCS_BUTTON_INITIALIZATION_TIMEOUT',
              _kInitializationTimeout,
            );
          }
          return value;
        }

        requireInitializingMount();
        await web.document.fonts.ready.toDart.timeout(remaining());
        requireInitializingMount();
        await _twoFrames().timeout(remaining());
        requireInitializingMount();
        while (true) {
          final checkpoint = await SurfaceRefractionHost.whenSettled(
            timeout: remaining(),
          ).timeout(remaining());
          requireInitializingMount();
          await settleFiniteCaptureAnimations().timeout(remaining());
          remaining();
          requireInitializingMount();
          if (!SurfaceRefractionHost.isCurrentSettlement(checkpoint)) continue;
          settlement = checkpoint;
          // A normal managed commit may replace only its generated own-root
          // DomComponent during startup. Freeze every full reference only now.
          remaining();
          capture.setAttribute(
            _kReadyAttribute,
            descriptor['entryKey']! as String,
          );
          requireInitializingMount(marked: true);
          final settled = _input!.read(root);
          if (!baseline.sameInitializingMount(settled) ||
              !SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
            throw _changed('initialization changed before full snapshot');
          }
          remaining();
          initial = settled;
          ready = true;
          return;
        }
      } on Object catch (error, stack) {
        failInitialization(error, stack);
      }
    }

    _Reply? cached;
    JSObject? request;
    JSObject? receipt;
    String? receiptBytes;
    JSArray<JSObject>? rootRows;
    List<_Root>? rowObjects;
    JSFunction? validator;
    _Read? first;

    bool current(_Reply reply) {
      if (_busy) {
        _retired = true;
        return false;
      }
      _busy = true;
      try {
        requireReady();
        final settled = initial!;
        if (!isMounted() ||
            _currentURL != url ||
            !identical(reply, cached) ||
            !identical(reply.receipt, receipt) ||
            jsonEncode(reply.receipt.dartify()) != receiptBytes ||
            !identical(reply.capture, capture) ||
            !identical(reply.layoutRoot, settled.frame.node) ||
            !identical(reply.roots, rootRows) ||
            !identical(reply.validateCurrentBinding, validator) ||
            rootRows == null ||
            rowObjects == null ||
            rootRows!.length != settled.roles.length ||
            settled.roles.indexed.any(
              (p) =>
                  !identical(rootRows![p.$1], rowObjects![p.$1]) ||
                  rowObjects![p.$1].role != p.$2.name ||
                  !identical(rowObjects![p.$1].node, settled.nodes[p.$1].node),
            )) {
          throw _changed('original reply, root references and generation');
        }
        final now = _input!.read(root);
        if (!settled.same(now) || first == null || !first!.same(now)) {
          throw _changed('held original route and own-root data');
        }
        requireReady();
        return true;
      } on Object {
        _retired = true;
        return false;
      } finally {
        _busy = false;
      }
    }

    late final JSFunction listener;
    listener = ((JSObject raw) {
      final event = _Event(raw);
      final detail = event.detail;
      if (detail == null) return;
      final exchange = _Exchange(detail);
      if (_busy) {
        _retired = true;
        exchange.error = '${_changed('reentrant request')}';
        return;
      }
      _busy = true;
      try {
        requireReady();
        final settled = initial!;
        if (!isMounted() ||
            _currentURL != url ||
            !identical(event.target, capture) ||
            jsonEncode(exchange.request.dartify()) != _descriptorBytes) {
          throw _changed('exact current synchronous request');
        }
        if (cached != null) {
          if (!identical(request, exchange.request)) {
            throw _changed('original request identity');
          }
          _busy = false;
          if (!current(cached!)) throw _changed('cached binding changed');
          _busy = true;
          exchange.response = cached;
          return;
        }
        final before = _input!.read(root);
        final after = _input!.read(root);
        if (!settled.same(before) || !before.same(after)) {
          throw _changed(
            'unchanged armed owner and synchronous double read; '
            'armed=${settled.changeSummary(before)}; '
            'synchronous=${before.changeSummary(after)}',
          );
        }
        first = before;
        final data = <String, Object?>{
          ...descriptor,
          'harnessURL': url,
          'runtimeGeneration': 1,
          'normalFactoryCalls': 1,
          'currentRaw': {
            'kind': 'current-client-docs-button-paint-roots-v1',
            'sceneTag': scene.tag,
            'sceneReference': scene.reference,
            'component': config['component'],
            'logicalUnitId': _sourceFor(scene).logicalUnitId,
            'frame': before.frameRaw,
            'roots': before.rows,
          },
          'suppliedInteriorsRead': false,
          ..._kUnproved,
        };
        request = exchange.request! as JSObject;
        receipt = data.jsify()! as JSObject;
        receiptBytes = jsonEncode(receipt!.dartify());
        rowObjects = [
          for (final (i, role) in before.roles.indexed)
            _Root(role: role.name, node: before.nodes[i].node),
        ];
        rootRows = rowObjects!.map<JSObject>((r) => r).toList().toJS;
        validator = current.toJS;
        cached = _Reply(
          receipt: receipt!,
          capture: capture,
          layoutRoot: before.frame.node,
          roots: rootRows!,
          validateCurrentBinding: validator!,
        );
        _busy = false;
        if (!current(cached!)) throw _changed('first reply changed');
        _busy = true;
        exchange.response = cached;
      } on Object catch (error, stack) {
        if (!ready) failInitialization(error, stack);
        _retired = true;
        exchange.error = '$error';
      } finally {
        _busy = false;
      }
    }).toJS;
    // This guard is internal: adapter calls must not re-enter the public
    // root validator while the shared exchange is already busy.
    void requireRoleRoute() {
      try {
        requireReady();
        if (!isMounted() ||
            _currentURL != url ||
            !initial!.same(_input!.read(root))) {
          throw _changed('same settled original role route');
        }
        _roleCase!.requireCurrent();
        requireReady();
      } on Object {
        _retired = true;
        rethrow;
      }
    }

    _RoleReply? roleReply;
    JSObject? roleRequest;
    JSObject? roleCapture;
    String? roleCaptureBytes;
    JSFunction? roleValidator;
    final roleSurfaces = <WebDocsOriginalButtonRoleSurface>[];
    final originReads = <WebDocsOriginalButtonRoleSurfaceRead>[];
    final roleRecords = <String, DocsSurfaceCaptureRecord>{};
    final roleFailures = <String, String>{};
    // A distinct, closed transport snapshot is used only to serialize history.
    // Actual recipes above remain bound to the recorded normal factory scene.
    final transportCase = _roleCase == null
        ? null
        : DocsOriginalButtonRoleCase.fromJson(config['originalButtonRoleCase']);

    // Freeze completed DTO history after each role. No later live read is
    // required to expose this already-sealed literal after a failure.
    void sealRoleHistory() {
      final value = DocsOriginalButtonRoleCapture.complete(
        roleCase: transportCase!,
        platform: 'web',
        records: roleRecords,
        failures: roleFailures,
      ).toJson();
      roleCapture = value.jsify()! as JSObject;
      roleCaptureBytes = jsonEncode(roleCapture!.dartify());
    }

    bool roleCurrent(_RoleReply reply) {
      if (_busy) {
        _retired = true;
        return false;
      }
      _busy = true;
      try {
        requireRoleRoute();
        if (!identical(reply, roleReply) ||
            !identical(reply.capture, roleCapture) ||
            jsonEncode(reply.capture.dartify()) != roleCaptureBytes ||
            !identical(reply.validateCurrentBinding, roleValidator)) {
          throw _changed('original consumed-role reply identity');
        }
        for (final surface in roleSurfaces) {
          surface
              .read(actualPhase: kClientBoxSourcePhase)
              .requireFor(surface, surface.recipe.request);
        }
        requireRoleRoute();
        return true;
      } on Object {
        _retired = true;
        return false;
      } finally {
        _busy = false;
      }
    }

    void acquireRoles(DocsOriginalButtonRoleCase roleCase) {
      final actual = _input!.read(root);
      if (!initial!.same(actual)) throw _changed('original role owners');
      for (final (index, recipe) in roleCase.roles.indexed) {
        final originSlot = _originEnabled ? _roleOriginSlots[recipe] : null;
        try {
          requireRoleRoute();
          if (_originEnabled && originSlot == null) {
            throw _changed('exact prefactory original role endpoint');
          }
          final role = actual.roles[index];
          recipe.requireFor(_input!.scene, role.name);
          if (jsonEncode(recipe.pathFromFrame) != jsonEncode(role.path)) {
            throw _changed('original role path');
          }
          try {
            final surface = WebDocsOriginalButtonRoleSurface.bind(
              recipe: recipe,
              originalButtonElement: actual.buttonElements[index],
              originalButton: role.button,
              requireOriginalRoleCurrent: requireRoleRoute,
              normalHostSettlement: settlement!,
            );
            roleSurfaces.add(surface);
            final originEndpoint =
                originSlot?.endpoint ?? _rootEndpoints[recipe];
            if (_rootRoleCase != null && originEndpoint == null) {
              throw _changed('exact Root-enrolled role endpoint');
            }
            originEndpoint?.registerOriginalOwner(
              originalInput: _input!,
              bodyWitness: initial!,
              originalReturn: _input!.content,
              surface: surface,
            );
            final read = surface.read(actualPhase: kClientBoxSourcePhase);
            roleRecords[role.name] = read.record;
            if (_originEnabled) originReads.add(read);
            originEndpoint?.retainCompletedRead(read);
            if (originSlot != null) {
              originSlot.diagnostics = {
                ...originSlot.diagnostics,
                'status': 'completed',
                'retainedSourceLiteral': originEndpoint!.retainedSourceLiteral,
              };
              _sealRoleOriginHistory();
            }
          } on Object catch (error) {
            // Only an unsupported value path becomes an unproved row. Owner,
            // phase, stale or reentrant failures stop the live operation.
            if (error is! UnsupportedError ||
                error.message !=
                    'DOCS_ORIGINAL_BUTTON_ROLE_NON_PLAIN_TEXT_CHILD') {
              rethrow;
            }
            roleFailures[role.name] = '$error';
            if (originSlot != null) {
              originSlot.diagnostics = {
                ...originSlot.diagnostics,
                'status': 'unsupported',
                'failure': '$error',
              };
              _sealRoleOriginHistory();
            }
          }
          sealRoleHistory();
          if (originSlot != null &&
              originSlot.endpoint.retainedSourceLiteral != null) {
            final originEndpoint = originSlot.endpoint;
            String? sourceLiteral;
            try {
              final claim = originEndpoint.prepareClaim(
                publishRawSource: (literal) => sourceLiteral = literal,
              );
              final controller = _roleOriginController!;
              final accepted = controller.accept(
                claim: claim,
                endpoint: originEndpoint,
                ownedChannel: originSlot.channel,
              );
              final binding = controller.bindAcceptedSource(accepted);
              originSlot.acceptedBinding = binding;
              binding.requireCurrent();
              final request = controller.originAuthenticator.pairRequestFor(
                binding.originalRequest,
              );
              final fields = [
                for (final field in binding.sourceRecord.observation.fields)
                  {
                    'field': field.field.name,
                    'rejectionReason': controller.originAuthenticator
                        .rejectionReason(
                          request: request,
                          observation: binding.sourceRecord.observation,
                          field: field,
                        ),
                  },
              ];
              binding.requireCurrent();
              originSlot.diagnostics = {
                'sourceRole': originEndpoint.binding.sourceRole,
                'status': 'accepted',
                'samePrefactoryRequestAndProtectedRead': true,
                'retainedSourceLiteral': sourceLiteral,
                'fieldOrigins': fields,
                ..._kUnproved,
              };
              _sealRoleOriginHistory();
            } on Object catch (error) {
              originSlot.diagnostics = {
                ...originSlot.diagnostics,
                'status': 'failed',
                'failure': '$error',
                'retainedSourceLiteral':
                    sourceLiteral ?? originEndpoint.retainedSourceLiteral,
              };
              _sealRoleOriginHistory();
              rethrow;
            }
          }
          requireRoleRoute();
        } on Object catch (error) {
          if (_rootRoleCase != null) _rootRoleFailures[recipe] = '$error';
          if (originSlot != null) {
            originSlot.diagnostics = {
              ...originSlot.diagnostics,
              'status': 'failed',
              'failure': '$error',
            };
            _sealRoleOriginHistory();
          }
          rethrow;
        }
      }
      if (_originEnabled) {
        _roleOriginDiagnostics = {
          'schemaVersion': 2,
          'kind': 'original-Button-role-local-source-origins',
          'originalKey': roleCase.originalKey,
          'groupComplete': _roleOriginSlots.values.every(
            (slot) => slot.diagnostics['status'] == 'accepted',
          ),
          'roles': [
            for (final slot in _roleOriginSlots.values) slot.diagnostics,
          ],
          'scope': 'compiled-producer-Root-controller-only',
          'externalParentAuthorityProved': false,
          ..._kUnproved,
        };
      }
    }

    if (_rootRoleCase != null) {
      _rootCurrentOperation = () {
        requireRoleRoute();
        for (final endpoint in _rootEndpoints.values) {
          endpoint.resolveRead(endpoint.binding).requireCurrent();
        }
        requireRoleRoute();
      };
      _rootReadOperation = () {
        if (_busy || _rootReadAttempted) {
          _retired = true;
          throw _changed('one non-reentrant Root role acquisition');
        }
        _rootReadAttempted = true;
        _busy = true;
        try {
          requireRoleRoute();
          acquireRoles(_rootRoleCase);
          requireRoleRoute();
        } on Object {
          _retired = true;
          rethrow;
        } finally {
          _busy = false;
        }
      };
    }

    late final JSFunction roleListener;
    roleListener = ((JSObject raw) {
      final event = _Event(raw);
      final detail = event.detail;
      if (detail == null) return;
      final exchange = _Exchange(detail);
      if (_busy) {
        _retired = true;
        exchange.error = '${_changed('reentrant consumed-role request')}';
        return;
      }
      _busy = true;
      try {
        final roleCase = _roleCase;
        if (roleCase == null) {
          throw _changed('consumed roles were not requested');
        }
        requireRoleRoute();
        if (!identical(event.target, capture) ||
            docsSurfaceJsonSha256(exchange.request.dartify()) !=
                docsSurfaceJsonSha256(roleCase.toJson())) {
          throw _changed('closed original consumed-role case');
        }
        // Validate the complete request grammar as well as its correspondence.
        DocsOriginalButtonRoleCase.fromJson(exchange.request.dartify());
        if (roleReply != null) {
          if (!identical(roleRequest, exchange.request)) {
            throw _changed('original consumed-role request identity');
          }
          _busy = false;
          if (!roleCurrent(roleReply!)) throw _changed('cached roles changed');
          _busy = true;
          exchange.response = roleReply;
          return;
        }
        roleRequest = exchange.request! as JSObject;
        roleValidator = roleCurrent.toJS;
        acquireRoles(roleCase);
        roleReply = _RoleReply(
          capture: roleCapture!,
          validateCurrentBinding: roleValidator!,
        );
        _busy = false;
        if (!roleCurrent(roleReply!)) throw _changed('first roles changed');
        _busy = true;
        exchange.response = roleReply;
      } on Object catch (error, stack) {
        if (!ready) failInitialization(error, stack);
        _retired = true;
        // Preserve previously sealed roles, but the error and false validator
        // prevent this historical DTO from qualifying as a completed capture.
        if (roleCapture != null && roleValidator != null) {
          roleReply ??= _RoleReply(
            capture: roleCapture!,
            validateCurrentBinding: roleValidator!,
          );
          exchange.response = roleReply;
        }
        exchange.error = '$error';
      } finally {
        _busy = false;
      }
    }).toJS;

    _RoleOriginReply? originReply;
    JSObject? originRequest;
    JSObject? originDiagnostics;
    JSFunction? originValidator;
    String? originBytes;
    bool originCurrent(_RoleOriginReply candidate) {
      if (_busy) {
        _retired = true;
        return false;
      }
      _busy = true;
      try {
        requireRoleRoute();
        if (!identical(candidate, originReply) ||
            _objectKeys(candidate).length != 2 ||
            !identical(candidate.diagnostics, originDiagnostics) ||
            jsonEncode(candidate.diagnostics.dartify()) != originBytes ||
            !identical(candidate.validateCurrentBinding, originValidator)) {
          throw _changed('original source-origin diagnostic identity');
        }
        for (final read in originReads) {
          read.requireFor(read.surface, read.surface.recipe.request);
        }
        for (final slot in _roleOriginSlots.values) {
          final binding = slot.acceptedBinding;
          if (binding == null || slot.diagnostics['status'] != 'accepted') {
            throw _changed('complete accepted original role group');
          }
          binding.requireCurrent();
        }
        requireRoleRoute();
        return true;
      } on Object {
        _retired = true;
        return false;
      } finally {
        _busy = false;
      }
    }

    final originListener = ((JSObject raw) {
      final event = _Event(raw);
      final detail = event.detail;
      if (detail == null) return;
      final exchange = _Exchange(detail);
      if (_busy) {
        _retired = true;
        exchange.error =
            '${_changed('reentrant original source-origin query')}';
        return;
      }
      _busy = true;
      try {
        if (!_originEnabled ||
            roleReply == null ||
            _roleOriginDiagnostics == null) {
          throw _changed('completed opt-in original source-origin required');
        }
        if (!identical(event.target, capture) ||
            exchange.request == null ||
            !exchange.request!.isA<JSObject>() ||
            _objectKeys(exchange.request! as JSObject).length != 3 ||
            docsSurfaceJsonSha256(exchange.request.dartify()) !=
                docsSurfaceJsonSha256({
                  'schemaVersion': 1,
                  'kind': 'original-Button-role-source-origin-query',
                  'originalKey': _roleCase!.originalKey,
                })) {
          throw _changed('closed original source-origin query');
        }
        if (originReply == null) {
          originRequest = exchange.request! as JSObject;
          originDiagnostics = _roleOriginDiagnostics!.jsify()! as JSObject;
          originBytes = jsonEncode(originDiagnostics!.dartify());
          originValidator = originCurrent.toJS;
          originReply = _RoleOriginReply(
            diagnostics: originDiagnostics!,
            validateCurrentBinding: originValidator!,
          );
        } else if (!identical(originRequest, exchange.request)) {
          throw _changed('same original source-origin request identity');
        }
        exchange.response = originReply;
        _busy = false;
        if (!originCurrent(originReply!)) {
          throw _changed('current original source-origin required');
        }
        _busy = true;
      } on Object catch (error) {
        _retired = true;
        if (originReply != null) exchange.response = originReply;
        exchange.error = '$error';
      } finally {
        _busy = false;
      }
    }).toJS;
    final historyReply = _RoleOriginHistoryReply(
      // This held function remains usable after retirement and disposal. It
      // returns cached bytes only and deliberately supplies no live validator.
      readHistory: (() => _roleOriginHistoryLiteral).toJS,
    );
    final originHistoryListener = ((JSObject raw) {
      final event = _Event(raw);
      final detail = event.detail;
      if (detail == null) return;
      final exchange = _Exchange(detail);
      try {
        if (!_originEnabled ||
            _roleOriginHistoryLiteral == null ||
            !identical(event.target, capture) ||
            exchange.request == null ||
            !exchange.request!.isA<JSObject>() ||
            _objectKeys(exchange.request! as JSObject).length != 3 ||
            docsSurfaceJsonSha256(exchange.request.dartify()) !=
                docsSurfaceJsonSha256({
                  'schemaVersion': 1,
                  'kind': 'original-Button-role-source-origin-history-query',
                  'originalKey': _roleCase!.originalKey,
                })) {
          throw _changed(
            'closed data-only original source-origin history query',
          );
        }
        exchange.response = historyReply;
      } on Object catch (error) {
        exchange.error = '$error';
      }
    }).toJS;
    _remove = () {
      capture.removeEventListener(kClientDocsButtonPaintSourceEvent, listener);
      if (_roleCase != null && _rootRoleCase == null) {
        capture.removeEventListener(
          kClientDocsButtonConsumedRolesEvent,
          roleListener,
        );
      }
      if (_originEnabled) {
        capture
          ..removeEventListener(
            kClientDocsButtonRoleSourceOriginEvent,
            originListener,
          )
          ..removeEventListener(
            kClientDocsButtonRoleSourceOriginHistoryEvent,
            originHistoryListener,
          );
      }
    };
    capture.addEventListener(kClientDocsButtonPaintSourceEvent, listener);
    if (_roleCase != null && _rootRoleCase == null) {
      capture.addEventListener(
        kClientDocsButtonConsumedRolesEvent,
        roleListener,
      );
    }
    if (_originEnabled) {
      capture
        ..addEventListener(
          kClientDocsButtonRoleSourceOriginEvent,
          originListener,
        )
        ..addEventListener(
          kClientDocsButtonRoleSourceOriginHistoryEvent,
          originHistoryListener,
        );
    }
    final initialization = initialize();
    _initialization = initialization;
    if (_rootRoleCase != null && !_rootArmed.isCompleted) _rootArmed.complete();
    unawaited(initialization);
  });

  @override
  void dispose() {
    _retired = true;
    _roleOriginController?.close();
    _normalVariantRowFactory?.close();
    _remove?.call();
    _remove = null;
  }
}

final class _RoleOriginSlot {
  _RoleOriginSlot(DocsOriginalButtonRoleDeclaration binding)
    : endpoint = WebDocsOriginalButtonRoleLiveRead(binding),
      diagnostics = {
        'sourceRole': binding.sourceRole,
        'status': 'pending',
        'retainedSourceLiteral': null,
        'fieldOrigins': <Object?>[],
        ..._kUnproved,
      };

  final WebDocsOriginalButtonRoleLiveRead endpoint;
  final Object channel = Object();
  DocsLiveSourceAcceptedSourceBinding? acceptedBinding;
  Map<String, Object?> diagnostics;
}

BoxObservationSourceSpec _sourceFor(DocsScene scene) => switch (scene.tag) {
  'SizeSpec' => BoxObservationSourceSpec.docsSizePreview,
  'Card' => BoxObservationSourceSpec.wholeDocCard,
  'VariantRow' when originalButtonVariantRowName(scene) != null =>
    BoxObservationSourceSpec.docsOriginalVariantRow,
  _ => throw _changed(
    'Button SizeSpec, Card or original declared VariantRow only',
  ),
};

final class _Role {
  const _Role(this.name, this.path, this.parent, this.button);
  final String name;
  final List<int> path;
  final Component parent;
  final coui.Button button;
}

final class _Input {
  _Input(
    this.scene,
    this.content,
    this.host,
    this.capture, {
    this.normalVariantRowFactory,
  }) {
    _initial = declarations();
  }
  final DocsOriginalVariantRowFactory? normalVariantRowFactory;
  final DocsScene scene;
  final Component content;
  final div host;
  final div capture;
  late final _Declaration _initial;

  _Declaration declarations() {
    normalVariantRowFactory?.requireCurrent(
      result: content,
      actualScene: scene,
    );
    final held = <Object?>[scene, content, host, capture];
    if (scene.attributes['component'] != 'button' ||
        capture.children.length != 1 ||
        !identical(capture.children.single, host) ||
        host.children.length != 1 ||
        host.id != 'docs-shell' ||
        host.classes != 'docs manual' ||
        host.attributes?['data-docs-scene'] != scene.reference ||
        host.children.single is! InheritedComponent ||
        content.runtimeType != div) {
      throw _changed('original normal scene/content/host/capture');
    }
    final registry = _children(content, held);
    final roles = <_Role>[];
    late final Component frame;
    void role(String name, List<int> path, Component parent, Component button) {
      if (button.runtimeType != coui.Button) {
        throw _changed('exact original public Button declaration');
      }
      roles.add(_Role(name, path, parent, button as coui.Button));
    }

    if (scene.tag == 'VariantRow') {
      if (normalVariantRowFactory == null ||
          registry.length != 2 ||
          (content as div).classes !=
              (scene.attributes.containsKey('wide')
                  ? 'docs-variant-row docs-variant-row--wide not-content'
                  : 'docs-variant-row not-content')) {
        throw _changed('whole original normal VariantRow declaration');
      }
      frame = content;
      final stage = registry[0];
      final text = registry[1];
      if (stage is! div ||
          text is! div ||
          text.classes != 'docs-variant-text') {
        throw _changed('original stage and caption/body remain siblings');
      }
      final height = scene.attributes['height'];
      final heightClass = const {'140', '240', '340', 'hug'}.contains(height)
          ? ' docs-stage--$height'
          : '';
      if (stage.classes !=
              'docs-stage docs-stage--compact$heightClass not-content' ||
          stage.id != null ||
          stage.styles != null ||
          stage.attributes != null ||
          stage.events != null) {
        throw _changed('unchanged original normal compact stage declaration');
      }
      final preview = _children(stage, held);
      if (preview.length != 1) {
        throw _changed('one original declared Button preview');
      }
      role(
        'variant-${originalButtonVariantRowName(scene)!}.preview',
        [0, 0],
        stage,
        preview.single,
      );
      final caption = _children(text, held);
      final hasName = scene.attributes['name'] != null;
      final hasBody =
          normalVariantRowFactory!.node.children?.isNotEmpty == true;
      if (caption.length != (hasName ? 1 : 0) + (hasBody ? 1 : 0) ||
          (hasName &&
              (caption.first is! code ||
                  (caption.first as code).classes != 'docs-variant-name')) ||
          (hasBody &&
              (caption.last is! div ||
                  (caption.last as div).classes !=
                      'docs-variant-body content'))) {
        throw _changed(
          'whole original caption and Markdown declaration roster',
        );
      }
    } else if (scene.tag == 'SizeSpec') {
      if (registry.length != 2) throw _changed('preview and excluded table');
      frame = registry.first;
      final figures = _children(frame, held);
      if (figures.length != 6) throw _changed('all six original size rows');
      for (final (i, row) in figures.indexed) {
        if (row.runtimeType != figure) throw _changed('original size figure');
        final parts = _children(row, held);
        if (parts.length != 2) throw _changed('preview then caption');
        role('size-row:$i.preview', [i, 0], row, parts.first);
      }
    } else if (scene.tag == 'Card') {
      if (registry.length != 1) throw _changed('one original Card');
      frame = registry.single;
      final card = _children(frame, held);
      if (card.isEmpty || card.first.runtimeType != div) {
        throw _changed('original Card preview stage');
      }
      final preview = _children(card.first, held);
      if (preview.length != 1) throw _changed('one original Card preview');
      role('card-preview', [0, 0], card.first, preview.single);
    } else {
      throw _changed('original SizeSpec, Card or declared VariantRow');
    }
    final distinct = Set<Component>.identity();
    for (final r in roles) {
      if (!distinct.add(r.button)) throw _changed('distinct original Buttons');
      _retainButton(r.button, held);
    }
    _children(host, held);
    _children(capture, held);
    return _Declaration(
      frame,
      roles,
      held,
      jsonEncode({
        'scene': scene.toJson(),
        'host': _declarationData(host),
        'capture': _declarationData(capture),
        'declarations': [
          for (final c in held.whereType<Component>())
            if (c is div ||
                c is figure ||
                c is a ||
                c is section ||
                (scene.tag == 'VariantRow' && c is code))
              _declarationData(c),
        ],
        'buttons': [
          for (final r in roles)
            {
              ..._buttonData(r.button),
              'attributes': r.button.userAttributes,
              'css': r.button.css?.properties,
            },
        ],
      }),
    );
  }

  void requireCurrentDeclarations() {
    if (!_initial.same(declarations())) {
      throw _changed('original declarations before actual mount');
    }
  }

  _Read read(Element root) {
    final source = declarations();
    if (!_initial.same(source)) throw _changed('original declarations');
    final r = _Reader([...source.held], capture);
    final captureElement = _sole(root);
    final cap = r.dom(captureElement, capture);
    final hostElements = r.ordered(captureElement, capture);
    if (hostElements.length != 1) throw _changed('one original host');
    final hostElement = hostElements.single;
    final hostRender = r.dom(hostElement, host);
    final inherited = _orderedElements(
      hostElement.slot.target!,
      host.children,
      r.held,
    ).single;
    if (inherited is! InheritedElement ||
        !identical(inherited.component, host.children.single)) {
      throw _changed('actual normal theme forwarding');
    }
    final contentElement = _sole(inherited);
    if (contentElement is! StatelessElement ||
        !identical(
          contentElement.component,
          inherited.component.child,
        )) {
      throw _changed('actual original Content return');
    }
    r
      ..retain(inherited)
      ..retain(contentElement);
    final fragment = _sole(contentElement);
    final fragmentInput = fragment.component;
    if (fragmentInput is! Fragment ||
        fragment is! RenderObjectElement ||
        fragment.renderObject is! DomRenderFragment ||
        fragmentInput.children.length != 1) {
      throw _changed('normal client Content fragment, no SSR head alias');
    }
    final sectionElement = _orderedElements(
      fragment,
      fragmentInput.children,
      r.held,
    ).single;
    if (sectionElement.component is! section ||
        (sectionElement.component as section).classes != 'content') {
      throw _changed('normal section.content');
    }
    r.retain(fragment);
    r.held.addAll([fragmentInput.children, fragment.renderObject]);
    final sectionRender = r.dom(sectionElement, sectionElement.component);
    final contentFragment = fragment.renderObject as DomRenderFragment;
    if (!identical(sectionRender.parent, contentFragment) ||
        sectionRender.node.previousSibling != null ||
        sectionRender.node.nextSibling != null ||
        !identical(contentFragment.firstChildNode, sectionRender.node) ||
        !identical(contentFragment.lastChildNode, sectionRender.node) ||
        !identical(contentFragment.parent, hostRender) ||
        hostRender.node.childNodes.length != 1 ||
        !identical(hostRender.node.childNodes.item(0), sectionRender.node) ||
        !identical(sectionRender.node.parentNode, hostRender.node)) {
      throw _changed('complete client Content fragment/physical body edge');
    }
    final sectionChildren = r.ordered(sectionElement, sectionElement.component);
    if (sectionChildren.length != 1 ||
        !identical(sectionChildren.single.component, content)) {
      throw _changed('same original normal registry result');
    }
    final registry = sectionChildren.single;
    final registryChildren = r.ordered(registry, content);
    final frameElement = scene.tag == 'VariantRow'
        ? registry
        : registryChildren.first;
    final frame = r.dom(frameElement, source.frame);
    final parents = r.ordered(frameElement, source.frame);
    if (scene.tag == 'VariantRow') {
      if (parents.length != 2) {
        throw _changed('whole mounted normal row roster');
      }
      final caption = (source.frame as div).children[1];
      final captionElement = parents[1];
      if (!identical(captionElement.component, caption)) {
        throw _changed('same original caption/body owner');
      }
      final parts = r.ordered(captionElement, caption);
      final declarations = _children(caption, r.held);
      if (parts.length != declarations.length) {
        throw _changed('original caption/body mounted roster');
      }
      for (final (i, part) in parts.indexed) {
        // Keep each original wrapper root.
        // Text and Markdown interiors stay opaque.
        r.dom(part, declarations[i]);
      }
    }
    final nodes = <DomRenderElement>[];
    final buttonElements = <Element>[];
    final rows = <Map<String, Object?>>[];
    final used = Set<Object>.identity();
    for (final role in source.roles) {
      final parent = parents[role.path.first];
      if (!identical(parent.component, role.parent)) {
        throw _changed('original exact declared role parent');
      }
      final children = r.ordered(parent, role.parent);
      final buttonElement = children[role.path.last];
      final own = r.dom(
        buttonElement,
        role.button,
        normalButtonRoot: true,
        forbidden: [
          role.button.child,
          role.button.leading,
          role.button.trailing,
        ],
      );
      if (!used.add(own.node) ||
          own.node.localName != role.button.tag ||
          !const {'button', 'a'}.contains(own.node.localName)) {
        throw _changed('one distinct production Button own root');
      }
      nodes.add(own);
      buttonElements.add(buttonElement);
      rows.add({
        'role': role.name,
        'pathFromFrame': role.path,
        'button': _buttonData(role.button),
        'root': _rootData(own),
      });
    }
    return _Read(
      r.held,
      cap,
      frame,
      source.roles,
      buttonElements,
      nodes,
      rows,
      _rootData(frame),
      r.values,
      r.initializingValues,
      r.normalDeclarationIndices,
      r.initializingNormalRoots,
    );
  }
}

final class _Declaration {
  const _Declaration(this.frame, this.roles, this.held, this.literal);
  final Component frame;
  final List<_Role> roles;
  final List<Object?> held;
  final String literal;
  bool same(_Declaration other) =>
      identical(frame, other.frame) &&
      literal == other.literal &&
      _same(held, other.held);
}

final class _Read {
  _Read(
    this.held,
    this.capture,
    this.frame,
    this.roles,
    this.buttonElements,
    this.nodes,
    this.rows,
    this.frameRaw,
    List<Object?> values,
    List<Object?> initializingValues,
    this.normalDeclarationIndices,
    this.initializingNormalRoots,
  ) : literal = jsonEncode([frameRaw, rows, values]),
      initializingLiteral = jsonEncode([frameRaw, rows, initializingValues]);
  final List<Object?> held;
  final DomRenderElement capture;
  final DomRenderElement frame;
  final List<_Role> roles;
  final List<Element> buttonElements;
  final List<DomRenderElement> nodes;
  final List<Map<String, Object?>> rows;
  final Map<String, Object?> frameRaw;
  final String literal;
  final String initializingLiteral;
  final Set<int> normalDeclarationIndices;
  final List<_InitializingNormalRoot> initializingNormalRoots;

  // This is used only before the first cache exists. Original declarations,
  // every Element/slot/render/node/parent and all observed values stay held.
  // Only selected Button own-root generated DomComponent objects may change.
  bool sameInitializingMount(_Read other) {
    if (held.length != other.held.length ||
        normalDeclarationIndices.length !=
            other.normalDeclarationIndices.length ||
        !normalDeclarationIndices.every(
          other.normalDeclarationIndices.contains,
        )) {
      return false;
    }
    bool originalReference(int i) =>
        identical(held[i], other.held[i]) ||
        (normalDeclarationIndices.contains(i) &&
            held[i] is DomComponent &&
            other.held[i] is DomComponent);
    if (initializingLiteral == other.initializingLiteral &&
        held.indexed.every((p) => originalReference(p.$1))) {
      return true;
    }
    if (initializingNormalRoots.length !=
            other.initializingNormalRoots.length ||
        initializingNormalRoots.length != roles.length) {
      return false;
    }
    final normalReferences = <int>{};
    final normalPaths = <List<Object>>[];
    for (final (i, before) in initializingNormalRoots.indexed) {
      final after = other.initializingNormalRoots[i];
      if (before.heldIndex != after.heldIndex ||
          before.valueIndex != after.valueIndex) {
        return false;
      }
      final ownedChannelsChanged =
          [1, 3, 4].any(
            (offset) => !identical(
              held[before.heldIndex + offset],
              other.held[after.heldIndex + offset],
            ),
          ) ||
          jsonEncode(before.actualAttributes) !=
              jsonEncode(after.actualAttributes);
      if (!ownedChannelsChanged) continue;
      if (!before.permitsCurrentCommit(after)) return false;
      normalReferences.addAll([
        before.heldIndex + 1, // Normal generated ID.
        before.heldIndex + 3, // Same authored Styles.properties.
        before.heldIndex + 4, // Actual SurfacePatchedAttributes.
      ]);
      normalPaths.addAll([
        [1, i, 'root', 'attributes'],
        [2, before.valueIndex, 'id'],
        [2, before.valueIndex, 'attributes'],
        [2, before.valueIndex + 1, 'attributes'],
      ]);
    }
    // Compare without changing any observed data or the strict ready snapshot.
    return held.indexed.every(
          (p) => originalReference(p.$1) || normalReferences.contains(p.$1),
        ) &&
        _sameInitializingData(
          jsonDecode(initializingLiteral),
          jsonDecode(other.initializingLiteral),
          const [],
          normalPaths,
        );
  }

  bool same(_Read other) => literal == other.literal && _same(held, other.held);

  // Failure-only differences from the two already compared snapshots.
  // Paths contain field names/indices only, never live reads or raw values.
  String initializingChangeSummary(_Read other) {
    try {
      final paths = <List<Object>>[];
      void collect(Object? before, Object? after, List<Object> path) {
        if (before is Map && after is Map) {
          final keys = <String>{
            ...before.keys.cast<String>(),
            ...after.keys.cast<String>(),
          }.toList()..sort();
          for (final key in keys) {
            final next = <Object>[...path, key];
            if (!before.containsKey(key) || !after.containsKey(key)) {
              paths.add(next);
            } else {
              collect(before[key], after[key], next);
            }
          }
        } else if (before is List && after is List) {
          final count = before.length > after.length
              ? before.length
              : after.length;
          for (var i = 0; i < count; i++) {
            final next = <Object>[...path, i];
            if (i >= before.length || i >= after.length) {
              paths.add(next);
            } else {
              collect(before[i], after[i], next);
            }
          }
        } else if (jsonEncode(before) != jsonEncode(after)) {
          paths.add(path);
        }
      }

      collect(
        jsonDecode(initializingLiteral),
        jsonDecode(other.initializingLiteral),
        const [],
      );
      return jsonEncode({
        ...((jsonDecode(changeSummary(other)) as Map).cast<String, Object?>()),
        'initializingLiteralEqual':
            initializingLiteral == other.initializingLiteral,
        'initializingLiteralLayout': const [
          'frameRaw',
          'rootRows',
          'domInitializingValues',
        ],
        'initializingChangedPaths': paths,
        'normalDeclarationIndicesBefore': normalDeclarationIndices.toList()
          ..sort(),
        'normalDeclarationIndicesAfter': other.normalDeclarationIndices.toList()
          ..sort(),
      });
    } on Object {
      // Diagnostic serialization cannot replace the original rejection.
      return '{"initializingDiagnosticsFailed":true}';
    }
  }

  // Failure-only summaries of the two snapshots already compared above.
  // Never re-read, rebaseline or accept a changed owner to obtain diagnostics.
  String changeSummary(_Read other) => jsonEncode({
    'literalEqual': literal == other.literal,
    'heldCounts': [held.length, other.held.length],
    'changedReferences': [
      for (var i = 0; i < held.length && i < other.held.length; i++)
        if (!identical(held[i], other.held[i]))
          {
            'index': i,
            'beforeType': held[i].runtimeType.toString(),
            'afterType': other.held[i].runtimeType.toString(),
          },
    ],
  });
}

// A comparison witness only; never emitted as sampled data or a receipt.
// Every public widget/Element/slot/render/node path remains in the held roster.
final class _InitializingNormalRoot {
  _InitializingNormalRoot(
    this.element,
    this.render,
    this.declaration,
    this.heldIndex,
    this.valueIndex,
  ) : owner = surfaceDomOwnerFor(render.node),
      authored = SurfaceAuthoredInputs(declaration),
      source = declaration.attributes is SurfacePatchedAttributes
          ? (declaration.attributes! as SurfacePatchedAttributes).source
          : declaration.attributes,
      sourceLiteral = jsonEncode(
        declaration.attributes is SurfacePatchedAttributes
            ? (declaration.attributes! as SurfacePatchedAttributes).source
            : declaration.attributes,
      ),
      stylesLiteral = jsonEncode(declaration.styles?.properties),
      actualAttributes = Map<String, String>.unmodifiable(
        (_rootData(render)['attributes']! as Map).cast<String, String>(),
      ) {
    // No pending acknowledgment is accepted. A baseline without a completed
    // normal registration cannot authorize a later generated channel change.
    acknowledged = _completedCommit();
  }

  final DomElement element;
  final DomRenderElement render;
  final DomComponent declaration;
  final int heldIndex;
  final int valueIndex;
  final SurfaceDomOwnerHandle? owner;
  final SurfaceAuthoredInputs authored;
  final Map<String, String>? source;
  final String sourceLiteral;
  final String stylesLiteral;
  final Map<String, String> actualAttributes;
  late final SurfaceDomCommitAck? acknowledged;

  SurfaceDomCommitAck? _completedCommit() {
    final currentOwner = owner;
    if (currentOwner == null) return null;
    try {
      final ack = currentOwner.readCurrent();
      ack.requireCurrent();
      if (!identical(ack.declaration, declaration) ||
          !identical(ack.element, element) ||
          !identical(ack.render, render) ||
          jsonEncode(ack.actualAttributes) != jsonEncode(actualAttributes)) {
        return null;
      }
      return ack;
    } on Object {
      // Retain no authority from an absent/pending/stale registration.
      return null;
    }
  }

  bool permitsCurrentCommit(_InitializingNormalRoot other) {
    if (heldIndex != other.heldIndex ||
        valueIndex != other.valueIndex ||
        !identical(element, other.element) ||
        !identical(render, other.render) ||
        !identical(render.node, other.render.node) ||
        !authored.matches(declaration) ||
        !identical(source, other.source) ||
        sourceLiteral != other.sourceLiteral ||
        stylesLiteral != other.stylesLiteral) {
      return false;
    }
    final beforeAck = acknowledged;
    final afterAck = other.acknowledged;
    final attributes = other.declaration.attributes;
    if (beforeAck == null ||
        afterAck == null ||
        attributes is! SurfacePatchedAttributes ||
        !identical(attributes.source, source) ||
        !identical(beforeAck.sourceEpoch, afterAck.sourceEpoch)) {
      return false;
    }
    attributes.requireCurrentAuthoredInputs();
    final currentOwner = surfaceDomOwnerFor(other.render.node);
    if (currentOwner == null ||
        !identical(currentOwner, other.owner) ||
        !identical(owner, currentOwner)) {
      return false;
    }
    // The callback alone also permits retired diff views. Only this exact
    // current normal declaration/renderer acknowledgment supplies authority.
    final ack = currentOwner.readCurrent();
    ack.requireCurrent();
    if (!identical(ack.sourceEpoch, beforeAck.sourceEpoch) ||
        !identical(ack.declaration, other.declaration) ||
        !identical(ack.element, other.element) ||
        !identical(ack.render, other.render) ||
        jsonEncode(ack.actualAttributes) !=
            jsonEncode(other.actualAttributes)) {
      return false;
    }
    final beforeKeys = actualAttributes.keys
        .where((key) => key != 'id' && key != 'style')
        .toList();
    final afterKeys = other.actualAttributes.keys
        .where((key) => key != 'id' && key != 'style')
        .toList();
    if (jsonEncode(beforeKeys) != jsonEncode(afterKeys) ||
        beforeKeys.any(
          (key) => actualAttributes[key] != other.actualAttributes[key],
        )) {
      return false;
    }
    if (attributes.id == null
        ? declaration.id != other.declaration.id ||
              actualAttributes['id'] != other.actualAttributes['id']
        : other.declaration.id != attributes.id ||
              other.actualAttributes['id'] != attributes.id) {
      return false;
    }
    if (attributes.style == null
        ? actualAttributes['style'] != other.actualAttributes['style']
        : other.actualAttributes['style'] != attributes.style) {
      return false;
    }
    return true;
  }
}

bool _sameInitializingData(
  Object? before,
  Object? after,
  List<Object> path,
  List<List<Object>> normalPaths,
) {
  if (normalPaths.any(
    (candidate) => jsonEncode(candidate) == jsonEncode(path),
  )) {
    return true;
  }
  if (jsonEncode(before) == jsonEncode(after)) return true;
  if (before is Map && after is Map) {
    if (jsonEncode(before.keys.toList()) != jsonEncode(after.keys.toList())) {
      return false;
    }
    return before.keys.cast<String>().every(
      (key) => _sameInitializingData(before[key], after[key], [
        ...path,
        key,
      ], normalPaths),
    );
  }
  if (before is List && after is List && before.length == after.length) {
    return before.indexed.every(
      (p) => _sameInitializingData(p.$2, after[p.$1], [
        ...path,
        p.$1,
      ], normalPaths),
    );
  }
  return false;
}

final class _Reader {
  _Reader(this.held, this.harnessCapture);
  final List<Object?> held;
  final Component harnessCapture;
  final List<Object?> values = [];
  final List<Object?> initializingValues = [];
  final Set<int> normalDeclarationIndices = {};
  final List<_InitializingNormalRoot> initializingNormalRoots = [];
  void retain(Element e, {bool normalButtonRoot = false}) {
    if (!e.mounted) throw _changed('actual mounted public Element');
    if (normalButtonRoot && e is DomElement) {
      normalDeclarationIndices.add(held.length + 1);
    }
    held.addAll([
      e,
      e.component,
      e.parent,
      e.slot,
      e.slot.target,
      e.slot.previousSibling,
    ]);
    values.add(e.slot.index);
    initializingValues.add(e.slot.index);
  }

  DomRenderElement dom(
    Element original,
    Component expected, {
    List<Component?> forbidden = const [],
    bool normalButtonRoot = false,
  }) {
    if (!identical(original.component, expected)) {
      throw _changed('same originally returned public component');
    }
    var e = original;
    final visited = Set<Element>.identity();
    while (true) {
      if (!visited.add(e) ||
          forbidden.any((c) => c != null && identical(c, e.component))) {
        throw _changed('sole original return, before supplied slot interiors');
      }
      retain(e, normalButtonRoot: normalButtonRoot);
      if (e is RenderObjectElement) {
        final render = e.renderObject;
        if (e is! DomElement ||
            render is! DomRenderElement ||
            !identical(original.slot.target, e)) {
          throw _changed('first actual DOM render target of original return');
        }
        final dom = e.component;
        if (!render.node.isConnected ||
            render.node.namespaceURI != 'http://www.w3.org/1999/xhtml' ||
            render.node.localName != dom.tag) {
          throw _changed('actual connected production own DOM node');
        }
        if (normalButtonRoot) {
          normalDeclarationIndices.add(held.length);
          initializingNormalRoots.add(
            _InitializingNormalRoot(
              e,
              render,
              dom,
              held.length,
              initializingValues.length,
            ),
          );
        }
        held.addAll([
          dom,
          dom.id,
          dom.classes,
          dom.styles,
          dom.attributes,
          dom.events,
          ...?dom.events?.keys,
          ...?dom.events?.values,
          render,
          render.parent,
          render.node,
          render.node.parentNode,
        ]);
        // Root inputs and attributes only. Never read root children or Text.
        final declarationData = _declarationData(dom);
        final rootData = _rootData(render);
        values
          ..add(declarationData)
          ..add(rootData);
        final initializingRoot = <String, Object?>{...rootData};
        if (identical(expected, harnessCapture)) {
          final attrs = Map<String, String>.of(
            (rootData['attributes']! as Map).cast<String, String>(),
          )..remove(_kReadyAttribute);
          initializingRoot['attributes'] = attrs;
        }
        initializingValues
          ..add(declarationData)
          ..add(initializingRoot);
        return render;
      }
      e = _sole(e);
    }
  }

  List<Element> ordered(Element original, Component declaration) {
    final render = dom(original, declaration);
    final target = original.slot.target!;
    final domInput = target.component as DomComponent;
    final declared = _children(declaration, held);
    if (!_same(domInput.children ?? const <Component>[], declared)) {
      throw _changed('public original child forwarding');
    }
    held.addAll([domInput.children, ...declared]);
    // The complete public Element roster and physical DOM are observable.
    // Jaspr does not expose an internal render-child roster as a public API.
    final elements = _orderedElements(target, declared, held);
    if (render.node.childNodes.length != elements.length) {
      throw _changed('whole public Element and physical parent roster');
    }
    for (final (i, child) in elements.indexed) {
      final childRender = child.slot.target?.renderObject;
      if (childRender is! DomRenderElement ||
          !identical(childRender.parent, render) ||
          !identical(
            childRender.node.previousSibling,
            i == 0 ? null : render.node.childNodes.item(i - 1),
          ) ||
          !identical(
            childRender.node.nextSibling,
            i + 1 == elements.length
                ? null
                : render.node.childNodes.item(i + 1),
          ) ||
          !identical(childRender.node.parentNode, render.node) ||
          !identical(render.node.childNodes.item(i), childRender.node)) {
        throw _changed('exact immediate Element/render/DOM edge');
      }
      held.addAll([childRender, childRender.node]);
    }
    return elements;
  }
}

Element _sole(Element parent) {
  if (!parent.mounted) throw _changed('current mounted parent');
  final children = <Element>[];
  parent.visitChildren(children.add);
  if (children.length != 1 || !identical(children.single.parent, parent)) {
    throw _changed('one actual returned public Element');
  }
  return children.single;
}

List<Element> _orderedElements(
  Element parent,
  List<Component> declared,
  List<Object?> held,
) {
  final children = <Element>[];
  parent.visitChildren(children.add);
  children.sort((left, right) => left.slot.index.compareTo(right.slot.index));
  if (children.length != declared.length) {
    throw _changed('complete declared public child roster');
  }
  for (final (i, child) in children.indexed) {
    if (!child.mounted ||
        !identical(child.parent, parent) ||
        child.slot.index != i ||
        !identical(child.component, declared[i]) ||
        !identical(
          child.slot.previousSibling,
          i == 0 ? null : children[i - 1],
        )) {
      throw _changed('original public slot ordinal and predecessor');
    }
    held.addAll([
      child,
      child.component,
      child.parent,
      child.slot,
      child.slot.target,
      child.slot.previousSibling,
    ]);
  }
  return children;
}

List<Component> _children(Component c, List<Object?> held) {
  final children = switch (c) {
    final div p => p.children,
    final figure p => p.children,
    final a p => p.children,
    final section p => p.children,
    _ => throw _changed('original public declaration children'),
  };
  held.addAll([c, children, ...children]);
  return children;
}

Map<String, Object?> _declarationData(Component c) {
  final (
    String? id,
    String? classes,
    Styles? styles,
    Map<String, String>? attrs,
  ) = switch (c) {
    final div p => (p.id, p.classes, p.styles, p.attributes),
    final figure p => (p.id, p.classes, p.styles, p.attributes),
    final a p => (p.id, p.classes, p.styles, p.attributes),
    final section p => (p.id, p.classes, p.styles, p.attributes),
    final code p => (p.id, p.classes, p.styles, p.attributes),
    final DomComponent p => (p.id, p.classes, p.styles, p.attributes),
    _ => throw _changed('public own DOM declaration'),
  };
  return {
    'id': id,
    'classes': classes,
    'styles': styles?.properties,
    'attributes': attrs,
  };
}

Map<String, Object?> _rootData(DomRenderElement r) => {
  'nodeType': 1,
  'namespaceURI': r.node.namespaceURI,
  'localName': r.node.localName,
  'attributes': {
    for (var i = 0; i < r.node.attributes.length; i++)
      r.node.attributes.item(i)!.name: r.node.attributes.item(i)!.value,
  },
};
Map<String, Object?> _buttonData(coui.Button b) => {
  'variant': b.variant.name,
  'size': b.size.name,
  'shape': b.shape.name,
  'tag': b.tag,
  'expanded': b.expanded,
  'enabled': b.enabled,
  'href': b.href,
  'external': b.external,
};
void _retainButton(coui.Button b, List<Object?> held) {
  held.addAll([
    b,
    b.key,
    b.variant,
    b.size,
    b.shape,
    b.role,
    b.child,
    b.leading,
    b.trailing,
    b.onPressed,
    b.enabled,
    b.href,
    b.external,
    b.buttonStyle,
    b.alignment,
    b.marginAlignment,
    b.expanded,
    b.focusNode,
    b.statesController,
    b.disableTransition,
    b.disableFocusOutline,
    b.disableHoverEffect,
    b.enableFeedback,
    b.onFocus,
    b.onHover,
    b.onTapDown,
    b.onTapUp,
    b.onTapCancel,
    b.onSecondaryTapDown,
    b.onSecondaryTapUp,
    b.onSecondaryTapCancel,
    b.onTertiaryTapDown,
    b.onTertiaryTapUp,
    b.onTertiaryTapCancel,
    b.onLongPressStart,
    b.onLongPressUp,
    b.onLongPressMoveUpdate,
    b.onLongPressEnd,
    b.onSecondaryLongPress,
    b.onTertiaryLongPress,
    b.classes,
    b.css,
    b.id,
    b.userAttributes,
    b.eventHandlers,
    ...b.eventHandlers.keys,
    for (final handlers in b.eventHandlers.values) ...[handlers, ...handlers],
  ]);
}

bool _same(List<Object?> a, List<Object?> b) =>
    a.length == b.length && a.indexed.every((p) => identical(p.$2, b[p.$1]));
StateError _changed(String reason) =>
    StateError('CLIENT_DOCS_BUTTON_PAINT: $reason');

Future<void> _twoFrames() async {
  for (var i = 0; i < 2; i++) {
    final frame = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => frame.complete()).toJS);
    await frame.future;
  }
}
