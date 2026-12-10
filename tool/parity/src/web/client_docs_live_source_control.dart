import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Style, Styles, div;
import 'package:universal_web/web.dart' as web;

import '../model/capture_surface.dart';
import '../model/docs_authored_case_projection.dart';
import '../model/docs_authored_variant_row_case.dart';
import '../model/docs_normal_capture_context.dart';
import '../model/docs_source_origin_projection.dart';
import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_observation.dart';
import '../model/docs_variant_row_body.dart';
import '../model/docs_variant_row_surface_capture.dart';
import '../model/docs_variant_row_viewport_frame.dart';
import '../model/matrix_entry.dart';
import '../source/docs_live_source_control.dart';
import '../source/docs_live_source_run.dart';
import '../source/docs_shared_variant_row_case.dart';
import 'capture_settling.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_context.dart';
import 'docs_variant_row_live_read_authority.dart';
import 'docs_variant_row_surface.dart';
import 'docs_variant_row_viewport_frame.dart';

const _kBootstrapHeadId = '__COUI_DOCS_LIVE_SOURCE_INPUT_V1__';
const _kBootstrapHeadType = 'application/vnd.coui.docs-live-source+json';
const _kAuthoredCaseHeadId = '__COUI_DOCS_AUTHORED_CASE_BOOK_V1__';
const _kAuthoredCaseHeadType = 'application/vnd.coui.docs-authored-case+json';
const _kNormalReadiness = Duration(seconds: 5);
const _kEmptyRoot = Component.fragment([]);
const _kBootstrapKeys = {
  'schemaVersion',
  'namespace',
  'runId',
  'sourceHead',
  'sourceTree',
  'manifestSha256',
  'bodyBookSha256',
  'profile',
  'deadlineUnixMilliseconds',
  'cleanupMilliseconds',
  'originalKey',
  'slot',
};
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
bool _bootstrapInstalled = false;

@JS('__COUI_DOCS_LIVE_SOURCE_BOOTSTRAP_V1__')
external JSFunction? get _bootstrap;
@JS('__COUI_DOCS_LIVE_SOURCE_BOOTSTRAP_V1__')
external set _bootstrap(JSFunction? value);
@JS('__COUI_DOCS_SOURCE_ORIGIN_PROOF_BOOTSTRAP_V1__')
external JSFunction? get _originBootstrap;
@JS('__COUI_DOCS_SOURCE_ORIGIN_PROOF_BOOTSTRAP_V1__')
external set _originBootstrap(JSFunction? value);
@JS('__COUI_DOCS_AUTHORED_CASE_BOOTSTRAP_V1__')
external JSFunction? get _authoredCaseBootstrap;
@JS('__COUI_DOCS_AUTHORED_CASE_BOOTSTRAP_V1__')
external set _authoredCaseBootstrap(JSFunction? value);
@JS('Object.freeze')
external JSObject _freeze(JSObject value);

extension type _RootFacade._(JSObject _) implements JSObject {
  external factory _RootFacade({required JSFunction command});
}

extension type _RawSlotView._(JSObject _) implements JSObject {
  external factory _RawSlotView({required JSFunction takeRawSnapshot});
}

extension type _OriginRootFacade._(JSObject _) implements JSObject {
  external factory _OriginRootFacade({
    required JSFunction command,
    required JSFunction queryOriginProof,
  });
}

extension type _AuthoredCaseRootFacade._(JSObject _) implements JSObject {
  external factory _AuthoredCaseRootFacade({
    required JSFunction command,
    required JSFunction queryOriginProof,
    required JSFunction queryAuthoredCase,
    required JSFunction requireAuthoredCaseCurrent,
  });
}

extension type _SelectedRootRasterLease._(JSObject _) implements JSObject {
  external factory _SelectedRootRasterLease({
    required web.Element node,
    required JSFunction requireCurrent,
    required JSFunction finish,
  });
}

extension type _ViewportFrameLease._(JSObject _) implements JSObject {
  external factory _ViewportFrameLease({
    required JSFunction requireCurrent,
    required JSFunction finish,
  });
}

/// A separate closed transport. Neither the global nor its literals grant
/// authority; Root must retain these four actual same-session functions.
void installWebDocsAuthoredCaseBootstrap() {
  final session = _createSession(originProof: true, authoredCase: true);
  final facade = _freeze(
    _AuthoredCaseRootFacade(
      command:
          ((
                JSString literal,
              ) => session.command(literal.toDart).toJS)
              .toJS,
      queryOriginProof: (() => session.queryOriginProof().toJS).toJS,
      queryAuthoredCase: (() => session.queryAuthoredCase().toJS).toJS,
      requireAuthoredCaseCurrent:
          (([JSString? operation]) => session
                  .requireAuthoredCaseCurrent(operation: operation?.toDart)
                  .toJS)
              .toJS,
    ),
  );
  var taken = false;
  _authoredCaseBootstrap = (() {
    if (taken) throw StateError('DOCS_AUTHORED_CASE_BOOTSTRAP_ALREADY_TAKEN');
    taken = true;
    _authoredCaseBootstrap = null;
    return facade;
  }).toJS;
  runApp(session.app);
}

/// Installs one factory-free Root acquisition and mounts only an empty shell.
/// Root takes the known compiled facade before issuing open or start-case.
void installWebDocsLiveSourceControlBootstrap() {
  final session = _createSession(originProof: false);
  final facade = _freeze(
    _RootFacade(
      command:
          ((
                JSString literal,
              ) => session.command(literal.toDart).toJS)
              .toJS,
    ),
  );
  var taken = false;
  _bootstrap = (() {
    if (taken) throw StateError('DOCS_LIVE_WEB_BOOTSTRAP_ALREADY_TAKEN');
    taken = true;
    _bootstrap = null;
    return facade;
  }).toJS;
  runApp(session.app);
}

/// Acquires both closures from one private session before its sole factory.
/// The sibling capsule adds no fields or commands to the default v1 facade.
void installWebDocsSourceOriginProofBootstrap() {
  final session = _createSession(originProof: true);
  final facade = _freeze(
    _OriginRootFacade(
      command:
          ((
                JSString literal,
              ) => session.command(literal.toDart).toJS)
              .toJS,
      queryOriginProof: (() => session.queryOriginProof().toJS).toJS,
    ),
  );
  var taken = false;
  _originBootstrap = (() {
    if (taken) throw StateError('DOCS_SOURCE_ORIGIN_BOOTSTRAP_ALREADY_TAKEN');
    taken = true;
    _originBootstrap = null;
    return facade;
  }).toJS;
  runApp(session.app);
}

_WebRootSession _createSession({
  required bool originProof,
  bool authoredCase = false,
}) {
  if (_bootstrapInstalled ||
      _bootstrap != null ||
      (originProof && _originBootstrap != null) ||
      (authoredCase && _authoredCaseBootstrap != null)) {
    throw StateError('DOCS_LIVE_WEB_BOOTSTRAP_ALREADY_INSTALLED');
  }
  _bootstrapInstalled = true;
  final setup = _BootstrapInput.fromDocument();
  if (!authoredCase && setup.viewportFrameSpec != null) {
    throw StateError('DOCS_VIEWPORT_FRAME_AUTHORED_CASE_REQUIRED');
  }
  return _WebRootSession(
    setup,
    originProof: originProof,
    authoredCaseInput: authoredCase ? _AuthoredCaseInput.read(setup) : null,
  );
}

final class _BootstrapInput {
  _BootstrapInput._(
    this.values,
    this.head,
    this.registry,
    this.binding,
    this.profile,
    this.initialUrl,
  );

  factory _BootstrapInput.fromDocument() {
    final config = _closed(jsonDecode(Uri.decodeComponent(Uri.base.fragment)), {
      'docsLiveSourceControl',
    });
    final rawValues = _map(config['docsLiveSourceControl']);
    final hasFrame =
        rawValues.containsKey('viewportFrameSpecLiteral') ||
        rawValues.containsKey('viewportFrameSpecSha256');
    final values = _closed(rawValues, {
      ..._kBootstrapKeys,
      if (hasFrame) ...{'viewportFrameSpecLiteral', 'viewportFrameSpecSha256'},
    });
    if (hasFrame &&
        (values['viewportFrameSpecLiteral'] is! String ||
            !_hex(values['viewportFrameSpecSha256'], 64) ||
            docsSurfaceBytesSha256(
                  utf8.encode(values['viewportFrameSpecLiteral']! as String),
                ) !=
                values['viewportFrameSpecSha256'])) {
      throw const FormatException(
        'Exact predeclared whole-viewport frame literal required.',
      );
    }
    if (hasFrame) {
      DocsVariantRowViewportFrameSpec.fromLiteral(
        values['viewportFrameSpecLiteral']! as String,
      );
    }
    final head = _HeldHead.read();
    final carrier = _closed(jsonDecode(head.text), {
      'schemaVersion',
      'manifestLiteral',
      'bodyBookLiteral',
    });
    if (values['schemaVersion'] is! int ||
        values['schemaVersion'] != 1 ||
        carrier['schemaVersion'] is! int ||
        carrier['schemaVersion'] != 1 ||
        values['namespace'] != DocsLiveSourceControlCommand.namespace ||
        !_text(values['runId']) ||
        !_text(values['originalKey']) ||
        !_hex(values['sourceHead'], 40) ||
        !_hex(values['sourceTree'], 40) ||
        !_hex(values['manifestSha256'], 64) ||
        !_hex(values['bodyBookSha256'], 64) ||
        carrier['manifestLiteral'] is! String ||
        carrier['bodyBookLiteral'] is! String ||
        values['slot'] is! int ||
        (values['slot']! as int) < 0 ||
        values['deadlineUnixMilliseconds'] is! int ||
        values['cleanupMilliseconds'] is! int ||
        (values['cleanupMilliseconds']! as int) <= 0 ||
        (values['cleanupMilliseconds']! as int) > 60000) {
      throw const FormatException('Closed original Root bootstrap required.');
    }
    final deadline = values['deadlineUnixMilliseconds']! as int;
    if (deadline <= DateTime.now().millisecondsSinceEpoch ||
        deadline > 9007199254740991) {
      throw const FormatException('A future fixed Root deadline is required.');
    }
    final manifest = carrier['manifestLiteral']! as String;
    final bodyLiteral = carrier['bodyBookLiteral']! as String;
    if (docsSurfaceBytesSha256(utf8.encode(manifest)) !=
            values['manifestSha256'] ||
        docsSurfaceBytesSha256(utf8.encode(bodyLiteral)) !=
            values['bodyBookSha256']) {
      throw const FormatException('Original literal book bytes changed.');
    }
    final rawManifest = _closed(jsonDecode(manifest), {'entries'});
    final rows = rawManifest['entries'];
    if (rows is! List) {
      throw const FormatException('Whole original manifest required.');
    }
    final entries = [for (final row in rows) MatrixEntry.fromJson(_map(row))];
    final book = DocsVariantRowBodyBook.fromJson(jsonDecode(bodyLiteral))
      ..requireOriginal(
        entries: entries,
        actualManifestSha256: values['manifestSha256']! as String,
      );
    final profile = DocsNormalCaptureProfile.fromName(
      values['profile']! as String,
    );
    for (final request in book.originalBook.requests) {
      final identity = request.identity.toJson();
      if (identity['sourceHead'] != values['sourceHead'] ||
          identity['sourceTree'] != values['sourceTree'] ||
          !identical(DocsNormalCaptureProfile.fromRequest(request), profile)) {
        throw const FormatException('Original source epoch/profile changed.');
      }
    }
    final slot = values['slot']! as int;
    if (slot >= book.cases.length ||
        book.cases[slot].key != values['originalKey'] ||
        !book.cases[slot].supportsBody) {
      throw const FormatException(
        'One original supported roster slot required.',
      );
    }
    final registry = DocsSharedVariantRowCaseRegistry(
      book: book,
      scenesByVariant: {
        for (final row in book.cases)
          row.originalScene.reference: row.originalScene,
      },
    );
    final binding = registry.bindingForCase(book.cases[slot]);
    head.requireCurrent();
    return _BootstrapInput._(
      Map.unmodifiable(values),
      head,
      registry,
      binding,
      profile,
      web.window.location.href,
    );
  }

  final Map<String, Object?> values;
  final _HeldHead head;
  final DocsSharedVariantRowCaseRegistry registry;
  final DocsSharedVariantRowCase binding;
  final DocsNormalCaptureProfile profile;
  final String initialUrl;
  DocsVariantRowViewportFrameSpec? get viewportFrameSpec =>
      values.containsKey('viewportFrameSpecLiteral')
      ? DocsVariantRowViewportFrameSpec.fromLiteral(
          values['viewportFrameSpecLiteral']! as String,
        )
      : null;
  String get runId => values['runId']! as String;
  int get slot => values['slot']! as int;
  int get deadline => values['deadlineUnixMilliseconds']! as int;
  Duration get cleanup =>
      Duration(milliseconds: values['cleanupMilliseconds']! as int);

  void requireCurrent() {
    head.requireCurrent();
    binding.requireCurrent();
    if (web.window.location.href != initialUrl) {
      throw StateError('DOCS_LIVE_WEB_DOCUMENT_CHANGED');
    }
  }
}

final class _AuthoredCaseInput {
  _AuthoredCaseInput._(this.head, this.book, this.row);
  factory _AuthoredCaseInput.read(_BootstrapInput setup) {
    final head = _HeldHead.read(
      id: _kAuthoredCaseHeadId,
      type: _kAuthoredCaseHeadType,
    );
    final book = DocsAuthoredVariantRowCaseBook.fromJson(
      jsonDecode(head.text),
      original: setup.registry.book,
    )..requireOriginal(setup.registry.book);
    final row = book.forOriginal(setup.binding.bodyCase);
    if (row.slot != setup.slot) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_SLOT_CHANGED');
    }
    head.requireCurrent();
    return _AuthoredCaseInput._(head, book, row);
  }
  final _HeldHead head;
  final DocsAuthoredVariantRowCaseBook book;
  final DocsAuthoredVariantRowCase row;
}

final class _WebRootSession {
  _WebRootSession(
    this.setup, {
    required this.originProof,
    this.authoredCaseInput,
  }) {
    binding = ClientAppBinding.ensureInitialized();
    app = StatefulBuilder(
      builder: (context, setter) {
        _setState = setter;
        if (!_emptyReady.isCompleted) _emptyReady.complete();
        return _visible ? _normalApp : _kEmptyRoot;
      },
    );
    _deadline = Timer(
      Duration(
        milliseconds: setup.deadline - DateTime.now().millisecondsSinceEpoch,
      ),
      () {
        _revoke(TimeoutException('DOCS_LIVE_WEB_ROOT_DEADLINE'));
        unawaited(_finishClose());
      },
    );
  }

  final _BootstrapInput setup;
  final bool originProof;
  final _AuthoredCaseInput? authoredCaseInput;
  DocsLiveSourceAcceptedSourceBinding? _caseSource;
  DocsAuthoredCaseProjection? _caseProjection;
  bool _caseQueryAttempted = false;
  bool _caseRetired = false;
  bool _selectedRootRasterAttempted = false;
  Completer<void>? _selectedRootRasterScope;
  bool _viewportFrameAttempted = false;
  Completer<void>? _viewportFrameScope;
  WebDocsVariantRowViewportFrame? _viewportFrame;
  final Object _ownedChannel = Object();
  final _emptyReady = Completer<void>();
  late final ClientAppBinding binding;
  late final Component app;
  late StateSetter _setState;
  late final Timer _deadline;
  DocsLiveSourceRunController? _controller;
  late final DocsLiveSourceEnrollment _enrollment;
  late final WebDocsVariantRowLiveReadAuthority _delegate;
  WebDocsVariantRowBodyInput? _input;
  late final WebDocsVariantRowBodyWitness _body;
  late final WebDocsVariantRowSurfaceRead _read;
  late final WebDocsNormalCaptureContext _normalContext;
  DocsLiveSourcePendingClaim? _pending;
  DocsLiveSourceAcceptedRead? _accepted;
  late final Component _normalApp;
  _LiveCaptureStage? _stage;
  Element? _stageElement;
  bool _visible = false;
  bool _ownerRegistered = false;
  bool _closed = false;
  bool _originQueryAttempted = false;
  bool _aborted = false;
  String _state = 'created';
  String? _sourceLiteral;
  String? _auditLiteral;
  String? _primaryError;
  String? _contextError;
  String? _abortError;
  String? _cleanupError;
  String? _lifetimeError;
  Completer<void>? _active;
  Future<void>? _closing;
  final _ownedNodes = <web.Node>[];

  Future<JSAny?> command(String literal) async {
    DocsLiveSourceControlCommand command;
    try {
      command = DocsLiveSourceControlCommand.fromLiteral(literal);
      if (command.runId != setup.runId ||
          (!command.isRunLevel &&
              (command.originalKey != setup.binding.key ||
                  command.slot != setup.slot))) {
        throw StateError('DOCS_LIVE_WEB_FOREIGN_COMMAND');
      }
    } on Object catch (error) {
      _revoke(error);
      await _finishClose();
      return _reply('invalid-command').toJS;
    }
    if (command.operation == DocsLiveSourceControlOperation.close) {
      final checkAcceptedOwners =
          _accepted != null && _state == 'accepted' && !_closed;
      _revoke(null);
      if (checkAcceptedOwners) {
        try {
          _requireRetainedOwners();
        } on Object catch (error) {
          _revoke(error);
        }
      }
      await _finishClose();
      return _reply('close').toJS;
    }
    if (_active != null) {
      _revoke(StateError('DOCS_LIVE_WEB_CONCURRENT_COMMAND'));
      await _finishClose();
      return _reply(command.operation.wireName).toJS;
    }
    final active = _active = Completer<void>();
    JSObject? snapshot;
    try {
      _requireOpen();
      switch (command.operation) {
        case DocsLiveSourceControlOperation.open:
          _open();
        case DocsLiveSourceControlOperation.startCase:
          if (_state != 'open') throw StateError('DOCS_LIVE_WEB_START_ORDER');
          _state = 'starting';
          try {
            await _start();
          } on Object catch (error) {
            _revoke(error);
          }
          snapshot = _snapshotView();
        case DocsLiveSourceControlOperation.accept:
          _accept();
        case DocsLiveSourceControlOperation.abort:
          _revoke(StateError('DOCS_LIVE_WEB_ROOT_ABORT'));
        case DocsLiveSourceControlOperation.close:
          throw StateError('DOCS_LIVE_WEB_CLOSE_DISPATCH');
      }
    } on Object catch (error) {
      _revoke(error);
    } finally {
      _active = null;
      active.complete();
    }
    if (_closed) await _finishClose();
    return snapshot ?? _reply(command.operation.wireName).toJS;
  }

  Future<JSAny?> queryOriginProof() async {
    Object? failure;
    StackTrace? failureStack;
    String? literal;
    Completer<void>? active;
    try {
      if (!originProof || _originQueryAttempted || _active != null) {
        throw StateError('DOCS_SOURCE_ORIGIN_QUERY_ORDER');
      }
      _originQueryAttempted = true;
      active = Completer<void>();
      _active = active;
      _requireOpen();
      final accepted = _accepted;
      if (_state != 'accepted' || accepted == null) {
        throw StateError('DOCS_SOURCE_ORIGIN_ACCEPTED_READ_REQUIRED');
      }
      _requireLive();
      final controller = _controller!;
      final source = controller.bindAcceptedSource(accepted);
      _requireLive();
      if (!identical(source.sourceRecord, _read.record) ||
          !identical(source.originalRequest, setup.binding.request) ||
          source.sourceLiteral != _sourceLiteral) {
        throw StateError('DOCS_SOURCE_ORIGIN_ORIGINAL_SOURCE_CHANGED');
      }
      final verifier = controller.originAuthenticator;
      final request = verifier.pairRequestFor(source.originalRequest);
      final observation = source.sourceRecord.observation;
      final projection = DocsSourceOriginProjection(
        runId: setup.runId,
        originalKey: setup.binding.key,
        slot: setup.slot,
        requestSha256: source.originalRequest.sha256,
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
              dependencies: source.originalRequest.dependencies[field.field]!,
              rejectionReason: verifier.rejectionReason(
                request: request,
                observation: observation,
                field: field,
              ),
            ),
        ],
      );
      _requireLive();
      literal = jsonEncode(projection.toJson());
      if (authoredCaseInput != null) _caseSource = source;
    } on Object catch (error, stack) {
      failure = error;
      failureStack = stack;
      _revoke(error);
    } finally {
      if (active != null) {
        _active = null;
        active.complete();
      }
    }
    if (_closed) await _finishClose();
    if (failure != null) Error.throwWithStackTrace(failure, failureStack!);
    return literal!.toJS;
  }

  void _requireOpen() {
    if (_closed || DateTime.now().millisecondsSinceEpoch >= setup.deadline) {
      throw StateError('DOCS_LIVE_WEB_RUN_CLOSED');
    }
    setup.requireCurrent();
  }

  Future<JSAny?> queryAuthoredCase() => _caseOperation(query: true);
  Future<JSAny?> requireAuthoredCaseCurrent({String? operation}) {
    if (operation == null) return _caseOperation(query: false);
    if (operation == 'capture-viewport-frame') return _beginViewportFrame();
    return _beginSelectedRootRaster(operation);
  }

  Future<JSAny?> _beginViewportFrame() async {
    Completer<void>? active;
    try {
      final spec = setup.viewportFrameSpec;
      if (spec == null ||
          _viewportFrameAttempted ||
          _caseProjection == null ||
          _active != null) {
        throw StateError('DOCS_VIEWPORT_FRAME_ORDER');
      }
      _viewportFrameAttempted = true;
      final scope = Completer<void>();
      active = scope;
      _active = scope;
      _viewportFrameScope = scope;
      final frame = _viewportFrame = WebDocsVariantRowViewportFrame.bind(
        spec: spec,
        read: _read,
      );
      var finished = false;
      String current() {
        if (finished || !identical(_active, scope)) {
          throw StateError('DOCS_VIEWPORT_FRAME_RETIRED');
        }
        _requireAuthoredCaseLive();
        final facts = frame.requireCurrent();
        final literal = jsonEncode({
          'currentness': _caseProjection!.currentnessAcknowledgment(),
          'frameSpecLiteralSha256': setup.values['viewportFrameSpecSha256'],
          ...facts,
        });
        _requireAuthoredCaseLive();
        _requireAuthoredCaseBarrier();
        return literal;
      }

      current();
      return _freeze(
        _ViewportFrameLease(
          requireCurrent: (() {
            try {
              return current().toJS;
            } on Object catch (error) {
              _revoke(error);
              rethrow;
            }
          }).toJS,
          finish: ((JSBoolean completed) {
            try {
              final literal = current();
              if (!completed.toDart) {
                throw StateError('DOCS_VIEWPORT_FRAME_INCOMPLETE');
              }
              return literal.toJS;
            } on Object catch (error) {
              _revoke(error);
              rethrow;
            } finally {
              finished = true;
              frame.retire();
              if (identical(_active, scope)) _active = null;
              if (identical(_viewportFrameScope, scope)) {
                _viewportFrameScope = null;
              }
              if (!scope.isCompleted) scope.complete();
              if (_closed) unawaited(_finishClose());
            }
          }).toJS,
        ),
      );
    } on Object catch (error, stack) {
      if (active != null) {
        if (identical(_active, active)) _active = null;
        if (identical(_viewportFrameScope, active)) _viewportFrameScope = null;
        if (!active.isCompleted) active.complete();
      }
      _revoke(error);
      await _finishClose();
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// The sole normal return is already bound and read. This temporary local
  /// node/command scope is not encoded in a projection or reconstructed later.
  /// Keep _active until the fixed native consumer finishes, including on error.
  Future<JSAny?> _beginSelectedRootRaster(String operation) async {
    Completer<void>? active;
    try {
      final logicalSurface = operation == 'capture-selected-logical-surface';
      if ((!logicalSurface && operation != 'capture-selected-root-raster') ||
          setup.viewportFrameSpec != null ||
          _selectedRootRasterAttempted ||
          _caseProjection == null ||
          _active != null) {
        throw StateError('DOCS_SELECTED_ROOT_RASTER_ORDER');
      }
      _selectedRootRasterAttempted = true;
      final operationScope = Completer<void>();
      active = operationScope;
      _active = operationScope;
      _selectedRootRasterScope = operationScope;
      final read = _read;
      final surface = read.surface;
      // These remain the already-accepted local objects. The optional data
      // projection below does not mint a second source or enroll a new read.
      final source = logicalSurface ? _caseSource! : null;
      final controller = logicalSurface ? _controller! : null;
      final verifier = controller?.originAuthenticator;
      final request = source?.originalRequest;
      final pairRequest = request == null
          ? null
          : verifier!.pairRequestFor(request);
      final observation = source?.sourceRecord.observation;
      final node = surface.geometry.node;
      final parent = node.parentNode;
      Map<String, Object?> logicalSurfaceFacts() {
        final actualSource = source!;
        final actualRequest = request!;
        final actualObservation = observation!;
        final declaration = setup.binding.declaration()['declaration']! as Map;
        final roles = declaration['roles']! as Map;
        final origin = DocsSourceOriginProjection(
          runId: setup.runId,
          originalKey: setup.binding.key,
          slot: setup.slot,
          requestSha256: actualRequest.sha256,
          sourceSha256: docsSurfaceJsonSha256(
            actualSource.sourceRecord.toJson(),
          ),
          fields: [
            for (final field in actualObservation.fields)
              DocsSourceOriginFieldResult(
                field: field.field,
                sourceStatus: switch (field) {
                  DocsObservedField() => 'observed',
                  DocsAbsentField() => 'verifiedAbsent',
                  DocsUnprovedField() => 'unproved',
                },
                dependencies: actualRequest.dependencies[field.field]!,
                rejectionReason: verifier!.rejectionReason(
                  request: pairRequest!,
                  observation: actualObservation,
                  field: field,
                ),
              ),
          ],
        );
        return {
          'schemaVersion': 1,
          'kind': 'historical-held-original-Button-logical-surface',
          'recipe': surface.recipe.declaration(),
          'roles': roles['web'],
          'sourceOrigin': origin.toJson(),
          ..._kUnproved,
        };
      }

      Map<String, double> rootRect() {
        final rect = node.getBoundingClientRect();
        return {
          'left': rect.left,
          'top': rect.top,
          'right': rect.right,
          'bottom': rect.bottom,
          'width': rect.width,
          'height': rect.height,
        };
      }

      final originalRect = jsonEncode(rootRect());
      var finished = false;
      String current() {
        if (finished || !identical(_active, operationScope)) {
          throw StateError('DOCS_SELECTED_ROOT_RASTER_RETIRED');
        }
        _requireAuthoredCaseLive();
        if (!identical(_read.surface, surface) ||
            !identical(surface.geometry.node, node) ||
            !identical(node.parentNode, parent)) {
          throw StateError('DOCS_SELECTED_ROOT_RASTER_OWNER_CHANGED');
        }
        final rect = rootRect();
        if (jsonEncode(rect) != originalRect) {
          throw StateError('DOCS_SELECTED_ROOT_RASTER_GEOMETRY_CHANGED');
        }
        final literal = jsonEncode({
          'currentness': _caseProjection!.currentnessAcknowledgment(),
          'rootRect': rect,
          'view': {
            'logicalWidth': web.window.innerWidth,
            'logicalHeight': web.window.innerHeight,
            'devicePixelRatio': web.window.devicePixelRatio,
            'scrollX': web.window.scrollX,
            'scrollY': web.window.scrollY,
          },
          'target': 'retained-original-Button-geometry-border-box',
          if (logicalSurface) 'logicalSurface': logicalSurfaceFacts(),
          ..._kUnproved,
        });
        _requireAuthoredCaseLive();
        _requireAuthoredCaseBarrier();
        // No public port, serialization or DOM callback follows this barrier.
        // A last source/role guard may synchronously close the actual session.
        if (logicalSurface &&
            (finished ||
                _closed ||
                _caseRetired ||
                !identical(_active, operationScope) ||
                !identical(_selectedRootRasterScope, operationScope) ||
                !identical(_controller, controller) ||
                !identical(_caseSource, source) ||
                !identical(_read, read) ||
                !identical(read.surface, surface) ||
                source == null ||
                !identical(source.originalRequest, request) ||
                !identical(source.sourceRecord.observation, observation))) {
          throw StateError('DOCS_LOGICAL_SURFACE_RETIRED_DURING_CURRENT');
        }
        return literal;
      }

      current();
      return _freeze(
        _SelectedRootRasterLease(
          node: node,
          requireCurrent: (() {
            try {
              return current().toJS;
            } on Object catch (error) {
              _revoke(error);
              rethrow;
            }
          }).toJS,
          finish: ((JSBoolean completed) {
            try {
              final literal = current();
              if (!completed.toDart) {
                throw StateError('DOCS_SELECTED_ROOT_RASTER_INCOMPLETE');
              }
              return literal.toJS;
            } on Object catch (error) {
              _revoke(error);
              rethrow;
            } finally {
              finished = true;
              if (identical(_active, operationScope)) _active = null;
              if (identical(_selectedRootRasterScope, operationScope)) {
                _selectedRootRasterScope = null;
              }
              if (!operationScope.isCompleted) operationScope.complete();
              if (_closed) unawaited(_finishClose());
            }
          }).toJS,
        ),
      );
    } on Object catch (error, stack) {
      if (active != null) {
        if (identical(_active, active)) _active = null;
        if (identical(_selectedRootRasterScope, active)) {
          _selectedRootRasterScope = null;
        }
        if (!active.isCompleted) active.complete();
      }
      _revoke(error);
      await _finishClose();
      Error.throwWithStackTrace(error, stack);
    }
  }

  Future<JSAny?> _caseOperation({required bool query}) async {
    Object? failure;
    StackTrace? failureStack;
    String? literal;
    Completer<void>? active;
    try {
      if (authoredCaseInput == null ||
          _active != null ||
          (query ? _caseQueryAttempted : _caseProjection == null)) {
        throw StateError('DOCS_AUTHORED_CASE_QUERY_ORDER');
      }
      if (query) _caseQueryAttempted = true;
      active = Completer<void>();
      _active = active;
      _requireAuthoredCaseLive();
      final facts = _body.readAuthoredButtonDeclaration();
      final row = authoredCaseInput!.row..requireSemanticFacts(facts);
      final projection = query
          ? DocsAuthoredCaseProjection(
              authoredCase: row,
              runId: setup.runId,
              platform: 'web',
              sourceSha256: docsSurfaceJsonSha256(
                _caseSource!.sourceRecord.toJson(),
              ),
              actualSemanticDeclaration: facts,
              normalSceneFactoryCalls: _input!.sceneFactoryCalls,
            )
          : _caseProjection!;
      literal = jsonEncode(
        query ? projection.toJson() : projection.currentnessAcknowledgment(),
      );
      // Last public-port/DOM checks are followed by a callback-free barrier.
      _requireAuthoredCaseLive();
      _requireAuthoredCaseBarrier();
      if (query) _caseProjection = projection;
    } on Object catch (error, stack) {
      failure = error;
      failureStack = stack;
      _revoke(error);
    } finally {
      if (active != null) {
        _active = null;
        active.complete();
      }
    }
    if (_closed) await _finishClose();
    if (failure != null) Error.throwWithStackTrace(failure, failureStack!);
    return literal!.toJS;
  }

  void _requireAuthoredCaseLive() {
    _requireLive();
    authoredCaseInput?.head.requireCurrent();
    _caseSource?.requireCurrent();
    _requireAuthoredCaseBarrier();
  }

  void _requireAuthoredCaseBarrier() {
    _requireOpen();
    final source = _caseSource;
    final selected = authoredCaseInput;
    if (selected == null ||
        source == null ||
        _caseRetired ||
        _state != 'accepted' ||
        _accepted == null ||
        _primaryError != null ||
        _lifetimeError != null ||
        _contextError != null ||
        !identical(selected.book.original, setup.registry.book) ||
        !identical(selected.row.original, setup.binding.bodyCase) ||
        !identical(source.originalRequest, setup.binding.request) ||
        !identical(source.sourceRecord, _read.record) ||
        !identical(_accepted!.sourceRecord, source.sourceRecord) ||
        source.sourceLiteral != _sourceLiteral) {
      throw StateError('DOCS_AUTHORED_CASE_CURRENT_ACCEPTED_OWNER_REQUIRED');
    }
  }

  void _open() {
    if (_state != 'created') throw StateError('DOCS_LIVE_WEB_OPEN_ORDER');
    final delegate = _delegate = WebDocsVariantRowLiveReadAuthority(
      binding: setup.binding,
    );
    final controller = _controller = DocsLiveSourceRunController(
      registry: setup.registry,
      runId: setup.runId,
      registrations: [
        DocsLiveSourceEndpointRegistration(
          endpoint: delegate.endpoint,
          ownedChannel: _ownedChannel,
        ),
      ],
    );
    final enrollment = _enrollment = controller.enrollmentFor(
      endpoint: delegate.endpoint,
      ownedChannel: _ownedChannel,
    );
    delegate.attachEnrollment(enrollment);
    _state = 'open';
  }

  Future<void> _start() async {
    await _emptyReady.future.timeout(_remaining(_kNormalReadiness));
    _requireOpen();
    final input = _input = _delegate.createNormalInput();
    final capture = div(
      [input.host],
      attributes: {
        'data-parity-key': setup.binding.key,
        'data-docs-live-source-capture': 'original-normal-variant-row-v1',
      },
      styles: const Styles(
        raw: {'display': 'flex', 'width': kCaptureAvailableWidthCss},
      ),
    );
    final stage = _stage = _LiveCaptureStage(_RootMountObserver(this), capture);
    _normalApp = Component.fragment([
      Style(styles: docsContentTheme().styles),
      coui.CoUIWeb(
        theme: .coui,
        locale: const coui.Locale('en', 'US'),
        child: stage,
      ),
    ]);
    _setState(() => _visible = true);
    final clock = Stopwatch()..start();
    Duration remaining() => _remaining(_kNormalReadiness - clock.elapsed);
    await _frames().timeout(remaining());
    _requireStage();
    for (final component in [capture, input.host, input.originalReturn]) {
      final render = _element(component).slot.target?.renderObject;
      if (render is! DomRenderElement) {
        throw StateError('DOCS_LIVE_WEB_ACTUAL_DOM_REQUIRED');
      }
      _ownedNodes.add(render.node);
    }
    await web.document.fonts.ready.toDart.timeout(remaining());
    _requireStage();
    Object checkpoint;
    while (true) {
      checkpoint = await SurfaceRefractionHost.whenSettled(
        timeout: remaining(),
      ).timeout(remaining());
      _requireStage();
      await settleFiniteCaptureAnimations(
        timeout: remaining(),
      ).timeout(remaining());
      _requireStage();
      if (SurfaceRefractionHost.isCurrentSettlement(checkpoint)) break;
    }
    final captureElement = requireWebDocsVariantRowDivOutput(
      _element(capture),
      capture,
    );
    final hostElement = _element(input.host);
    _normalContext = WebDocsNormalCaptureContext.bind(
      profile: setup.profile,
      request: setup.binding.request,
      captureElement: captureElement,
      declaration: captureElement.component,
      hostElement: hostElement,
    );
    final body = _body = WebDocsVariantRowBodyWitness.bind(
      input: input,
      hostElement: hostElement,
    );
    final surface = _delegate.bindOriginalOwner(
      body: body,
      normalHostSettlement: checkpoint,
    );
    _ownerRegistered = true;
    final read = _read = surface.read(
      actualPhase: 'Root-controlled-original-normal-Web-source',
    );
    // Preserve the actual completed read before any fallible context/proposal.
    _delegate.retainCompletedRead(read);
    _sourceLiteral = _delegate.retainedSourceLiteral;
    try {
      _requireStage();
      final row = body.read(
        checkpoint: {
          'ordinaryNormalHostCheckpointCurrentBeforeRead': true,
          'scope': 'Root-controlled-normal-body-not-authored-frame',
        },
      );
      final consumed = _normalContext.read(
        selectedRead: read,
        checkpoint: {
          'origin': 'actual-Root-controlled-original-normal-Web-context',
          'normalHostSettlementCurrent':
              SurfaceRefractionHost.isCurrentSettlement(checkpoint),
        },
      );
      final audit = docsVariantRowSurfaceContextAudit(
        bodyCase: setup.binding.bodyCase,
        sourceRecord: read.record,
        bodyRow: row,
        platform: 'web',
        consumedContext: consumed,
      );
      _auditLiteral = jsonEncode(audit.toJson());
      _requireLive();
      _pending = _delegate.prepareClaim(
        publishRawSource: (literal) {
          if (_sourceLiteral != literal) {
            throw StateError('DOCS_LIVE_WEB_RETAINED_LITERAL_CHANGED');
          }
        },
      );
      _requireLive();
      _state = 'pending';
    } on Object catch (error) {
      _contextError ??= '$error';
      if (_auditLiteral == null) {
        try {
          final audit = docsVariantRowSurfaceContextAudit(
            bodyCase: setup.binding.bodyCase,
            sourceRecord: read.record,
            bodyRow: null,
            platform: 'web',
            reason: 'Context failed after source: $error',
          );
          _auditLiteral = jsonEncode(audit.toJson());
        } on Object catch (auditError) {
          _contextError = '$_contextError; unavailable audit: $auditError';
        }
      }
      rethrow;
    }
  }

  void _requireStage() {
    _requireOpen();
    _requireRetainedStage();
  }

  void _requireRetainedStage() {
    setup.requireCurrent();
    if (_lifetimeError != null ||
        _stageElement == null ||
        _stage == null ||
        !identical(_element(_stage!), _stageElement)) {
      throw StateError(_lifetimeError ?? 'DOCS_LIVE_WEB_NORMAL_STAGE_REQUIRED');
    }
    _input!.requireCurrent();
  }

  void _requireLive() {
    _requireOpen();
    _requireRetainedOwners();
  }

  void _requireRetainedOwners() {
    _requireRetainedStage();
    _body.requireCurrent();
    _read.requireFor(_read.surface, setup.binding.request);
    _normalContext.requireCurrent();
  }

  void _accept() {
    if (_state != 'pending' || _pending == null) {
      throw StateError('DOCS_LIVE_WEB_ACCEPT_ORDER');
    }
    _requireLive();
    final accepted = _accepted = _controller!.accept(
      claim: _pending!,
      endpoint: _delegate.endpoint,
      ownedChannel: _ownedChannel,
    );
    // A post-accept failure preserves core accepted history
    // as an outer failure.
    _requireLive();
    if (!identical(accepted.sourceRecord, _read.record) ||
        accepted.sourceLiteral != _sourceLiteral) {
      throw StateError('DOCS_LIVE_WEB_ACCEPTED_SOURCE_CHANGED');
    }
    _state = 'accepted';
  }

  JSObject _snapshotView() {
    final literal = jsonEncode({
      'schemaVersion': 1,
      'kind': 'historical-docs-live-source-snapshot',
      'runId': setup.runId,
      'originalKey': setup.binding.key,
      'slot': setup.slot,
      'state': _state,
      'sourceLiteral': _sourceLiteral,
      'auditLiteral': _auditLiteral,
      'primaryError': _primaryError,
      'contextError': _contextError,
      'abortError': _abortError,
      'history': _history(),
      ..._kUnproved,
    });
    var taken = false;
    return _freeze(
      _RawSlotView(
        takeRawSnapshot: (() {
          if (taken) throw StateError('DOCS_LIVE_WEB_SNAPSHOT_ALREADY_TAKEN');
          taken = true;
          return literal.toJS;
        }).toJS,
      ),
    );
  }

  Map<String, Object?>? _history() {
    if (!_ownerRegistered) return null;
    return _enrollment.historyFor(setup.binding).toJson();
  }

  String _reply(String operation) => jsonEncode({
    'schemaVersion': 1,
    'kind': 'historical-docs-live-source-command-result',
    'namespace': DocsLiveSourceControlCommand.namespace,
    'operation': operation,
    'runId': setup.runId,
    'originalKey': setup.binding.key,
    'slot': setup.slot,
    'state': _state,
    'factoryCalls': _input?.sceneFactoryCalls ?? 0,
    'primaryError': _primaryError,
    'contextError': _contextError,
    'abortError': _abortError,
    'cleanupError': _cleanupError,
    'history': _history(),
    ..._kUnproved,
  });

  void _revoke(Object? cause) {
    if (cause != null) {
      _primaryError ??= '$cause';
      _state = 'failed';
    }
    _closed = true;
    _caseRetired = true;
    _viewportFrame?.retire();
    final frameScope = _viewportFrameScope;
    if (frameScope != null) {
      _viewportFrameScope = null;
      if (identical(_active, frameScope)) _active = null;
      if (!frameScope.isCompleted) frameScope.complete();
    }
    // A native capture lease has no pending Dart work to await. Revocation
    // invalidates its local node/guards synchronously and must let normal
    // close/deadline unmount even if the native consumer never calls finish.
    final rasterScope = _selectedRootRasterScope;
    if (rasterScope != null) {
      _selectedRootRasterScope = null;
      if (identical(_active, rasterScope)) _active = null;
      if (!rasterScope.isCompleted) rasterScope.complete();
    }
    _controller?.close();
    if (_ownerRegistered && _accepted == null && !_aborted) {
      _aborted = true;
      try {
        _delegate.abort(cause ?? StateError('DOCS_LIVE_WEB_RUN_CLOSED'));
      } on Object catch (error) {
        _abortError ??= '$error';
      }
    }
  }

  Future<void> _finishClose() => _closing ??= _cleanup();

  Future<void> _cleanup() async {
    final clock = Stopwatch()..start();
    Duration remaining() {
      final firstClose = setup.cleanup - clock.elapsed;
      final absolute = Duration(
        milliseconds:
            setup.deadline +
            setup.cleanup.inMilliseconds -
            DateTime.now().millisecondsSinceEpoch,
      );
      final left = firstClose < absolute ? firstClose : absolute;
      if (left <= Duration.zero) {
        throw TimeoutException('DOCS_LIVE_WEB_CLEANUP_TIMEOUT');
      }
      return left;
    }

    try {
      final active = _active;
      if (active != null) await active.future.timeout(remaining());
      await _emptyReady.future.timeout(remaining());
      _setState(() => _visible = false);
      await _frames().timeout(remaining());
      final parent = _element(app);
      final children = <Element>[];
      parent.visitChildren(children.add);
      final empty = <Element>[];
      if (children.length != 1 ||
          !identical(children.single.component, _kEmptyRoot)) {
        throw StateError('DOCS_LIVE_WEB_NORMAL_EMPTY_PARENT_REQUIRED');
      }
      children.single.visitChildren(empty.add);
      if (empty.isNotEmpty || _ownedNodes.any((node) => node.isConnected)) {
        throw StateError('DOCS_LIVE_WEB_NORMAL_UNMOUNT_INCOMPLETE');
      }
      SurfaceRefractionHost.uninstall();
      final checkpoint = await SurfaceRefractionHost.whenSettled(
        timeout: remaining(),
      ).timeout(remaining());
      if (!SurfaceRefractionHost.isCurrentSettlement(checkpoint)) {
        throw StateError('DOCS_LIVE_WEB_NORMAL_HOST_NOT_RETIRED');
      }
      binding.detachRootComponent();
      if (_primaryError == null && _abortError == null) _state = 'closed';
    } on Object catch (error) {
      _cleanupError ??= '$error';
      _state = 'failed';
    } finally {
      _deadline.cancel();
    }
  }

  Element _element(Component declaration) {
    final found = <Element>[];
    void visit(Element element) {
      if (identical(element.component, declaration)) found.add(element);
      element.visitChildren(visit);
    }

    final root = binding.rootElement;
    if (root != null) visit(root);
    if (found.length != 1) {
      throw StateError('DOCS_LIVE_WEB_ONE_ORIGINAL_NORMAL_MOUNT_REQUIRED');
    }
    return found.single;
  }

  Duration _remaining(Duration local) {
    final global = Duration(
      milliseconds: setup.deadline - DateTime.now().millisecondsSinceEpoch,
    );
    final left = global < local ? global : local;
    if (left <= Duration.zero) {
      throw TimeoutException('DOCS_LIVE_WEB_READINESS_TIMEOUT');
    }
    return left;
  }

  void _recordStage(Element element, bool repeated) {
    if (repeated ||
        (_stageElement != null && !identical(_stageElement, element))) {
      _lifetimeError ??= 'DOCS_LIVE_WEB_NORMAL_STAGE_REBUILT';
      _revoke(StateError(_lifetimeError!));
      unawaited(_finishClose());
    } else {
      _stageElement = element;
    }
  }

  void _retireStage() {
    if (!_closed) {
      _lifetimeError ??= 'DOCS_LIVE_WEB_NORMAL_STAGE_DISPOSED';
      _revoke(StateError(_lifetimeError!));
      unawaited(_finishClose());
    }
  }
}

/// Only reports actual framework lifetime; it has no acceptance/control API.
final class _RootMountObserver {
  const _RootMountObserver(this._owner);
  final _WebRootSession _owner;
  void built(Element element, bool repeated) =>
      _owner._recordStage(element, repeated);
  void retired() => _owner._retireStage();
}

final class _LiveCaptureStage extends StatefulComponent {
  const _LiveCaptureStage(this.observer, this.capture);
  final _RootMountObserver observer;
  final div capture;
  @override
  State<_LiveCaptureStage> createState() => _LiveCaptureStageState();
}

final class _LiveCaptureStageState extends State<_LiveCaptureStage> {
  bool _built = false;
  @override
  Component build(BuildContext context) {
    component.observer.built(context as Element, _built);
    _built = true;
    return component.capture;
  }

  @override
  void didUpdateComponent(covariant _LiveCaptureStage oldComponent) {
    super.didUpdateComponent(oldComponent);
    component.observer.built(context as Element, true);
  }

  @override
  void dispose() {
    component.observer.retired();
    super.dispose();
  }
}

final class _HeldHead {
  _HeldHead._(
    this.element,
    this.textNode,
    this.text,
    this.document,
    this.head,
    this.id,
    this.type,
  );
  factory _HeldHead.read({
    String id = _kBootstrapHeadId,
    String type = _kBootstrapHeadType,
  }) {
    final element = _oneHead(id: id, type: type);
    final text = element.textContent;
    if (text == null ||
        text.length > 64 * 1024 * 1024 ||
        element.childNodes.length != 1) {
      throw const FormatException('Bounded literal whole-book HEAD required.');
    }
    return _HeldHead._(
      element,
      element.childNodes.item(0)!,
      text,
      web.document,
      web.document.head,
      id,
      type,
    )..requireCurrent();
  }
  final web.Element element;
  final web.Node textNode;
  final String text;
  final web.Document document;
  final web.HTMLHeadElement? head;
  final String id;
  final String type;
  void requireCurrent() {
    if (!identical(web.document, document) ||
        !identical(web.document.head, head) ||
        !identical(_oneHead(id: id, type: type), element) ||
        element.textContent != text ||
        element.childNodes.length != 1 ||
        !identical(element.childNodes.item(0), textNode)) {
      throw StateError('DOCS_LIVE_WEB_BOOTSTRAP_HEAD_CHANGED');
    }
  }
}

web.Element _oneHead({
  String id = _kBootstrapHeadId,
  String type = _kBootstrapHeadType,
}) {
  final matches = web.document.querySelectorAll('[id="$id"]');
  final element = web.document.getElementById(id);
  if (matches.length != 1 ||
      element == null ||
      !identical(matches.item(0), element) ||
      !identical(element.parentNode, web.document.head) ||
      element.localName != 'script' ||
      element.attributes.length != 2 ||
      element.getAttribute('type') != type) {
    throw StateError('DOCS_LIVE_WEB_ONE_INERT_BOOTSTRAP_HEAD_REQUIRED');
  }
  return element;
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('Object with string keys required.');
  }
  return value.cast<String, Object?>();
}

Map<String, Object?> _closed(Object? value, Set<String> keys) {
  final result = _map(value);
  if (result.length != keys.length || !keys.every(result.containsKey)) {
    throw const FormatException('Closed Root bootstrap fields required.');
  }
  return result;
}

bool _text(Object? value) => value is String && value.isNotEmpty;
bool _hex(Object? value, int length) =>
    value is String && RegExp('^[0-9a-f]{$length}\$').hasMatch(value);

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final frame = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => frame.complete()).toJS);
    await frame.future;
  }
}
