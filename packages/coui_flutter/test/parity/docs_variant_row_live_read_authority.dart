import 'dart:convert';

import 'package:flutter/widgets.dart' show Element, RepaintBoundary;

import '../../../../tool/parity/src/model/docs_native_source_origin_projection.dart';
import '../../../../tool/parity/src/model/docs_source_origin_projection.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_surface_capture.dart';
import '../../../../tool/parity/src/source/docs_live_source_run.dart';
import '../../../../tool/parity/src/source/docs_shared_variant_row_case.dart';
import '../../../../tool/parity/src/source/docs_variant_row_surface.dart';
import 'docs_selected_root_raster.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_context.dart';
import 'docs_variant_row_surface.dart';
import 'docs_variant_row_surface_capture.dart';
import 'docs_variant_row_viewport_frame.dart';

/// A Native endpoint chosen by the trusted controller before a normal factory.
///
/// This endpoint can prepare a pending proposal. It has no controller, accept,
/// signing, historical-reactivation or authority-store operation. An enrollment
/// arrives from the independently configured controller, never from JSON.
final class NativeDocsVariantRowLiveReadDelegate
    implements DocsLiveSourceEndpoint {
  /// Creates only an endpoint; no normal factory or enrollment occurs here.
  NativeDocsVariantRowLiveReadDelegate({required this.binding});

  /// The exact non-JSON original source declaration selected by the controller.
  final DocsSharedVariantRowCase binding;
  DocsLiveSourceEnrollment? _enrollment;
  NativeDocsVariantRowBody? _input;
  NativeDocsVariantRowBodyWitness? _body;
  NativeDocsVariantRowSurface? _surface;
  NativeDocsSelectedRootRaster? _raster;
  DocsLiveSourceAcceptedSourceBinding? _logicalSource;
  DocsLiveSourceOriginAuthenticator? _logicalAuthenticator;
  bool _logicalBindingAttempted = false;
  NativeDocsVariantRowViewportFrame? _viewportFrame;
  NativeDocsVariantRowSurfaceRead? _read;
  NativeDocsVariantRowSurfaceCaptureRead? _contextRead;
  _NativeOriginalLiveRead? _port;
  String? _literal;
  Object? _proposalFailure;
  Object? _abortFailure;
  Object? _contextFailure;
  bool _factoryAttempted = false;
  bool _registrationAttempted = false;
  bool _ownerRegistered = false;
  bool _readAttempted = false;
  bool _proposalAttempted = false;
  bool _contextAttempted = false;
  bool _contextSucceeded = false;
  bool _revoked = false;

  @override
  String get platform => 'flutter';

  /// Actual completed source history remains available after later failure.
  DocsSurfaceCaptureRecord? get retainedSourceRecord => _read?.record;

  /// Exactly one source-only serialization, retained before proposal or IO.
  String? get retainedSourceLiteral => _literal;

  /// The actual publication/prepare failure, without replacing source history.
  Object? get retainedProposalFailure => _proposalFailure;

  /// A separate abort failure, if preserving the primary cause also failed.
  Object? get retainedAbortFailure => _abortFailure;

  /// Historical context data remains available after a failed live operation.
  DocsVariantRowSurfacePacket? get retainedContextPacket =>
      _contextRead?.retainedPacket;

  Object? get retainedContextFailure => _contextFailure;

  Map<String, Object?>? get retainedSelectedRootRaster => _raster?.history();
  Map<String, Object?>? get retainedViewportFrame => _viewportFrame?.history();

  void retireViewportFrame() => _viewportFrame?.retire();

  /// Capture/case-use guard only. Normal close retires this frame before the
  /// separate original component/context guard, so close does not call it.
  void requireViewportFrameCurrent({
    NativeDocsVariantRowViewportFrameInput? expectedInput,
  }) {
    final frame = _viewportFrame;
    if (_revoked ||
        frame == null ||
        !identical(frame.surface, _surface) ||
        (expectedInput != null && !identical(frame.input, expectedInput))) {
      throw StateError('DOCS_VIEWPORT_FRAME_OPT_IN_REQUIRED');
    }
    frame.requireCurrent();
  }

  void registerViewportFrame(NativeDocsVariantRowViewportFrame frame) {
    if (_revoked ||
        !_ownerRegistered ||
        !identical(frame.surface, _surface) ||
        _viewportFrame != null ||
        _raster != null) {
      throw StateError('DOCS_VIEWPORT_FRAME_OWNER_REQUIRED');
    }
    _viewportFrame = frame;
  }

  Future<Map<String, Object?>> captureViewportFrame() async {
    final frame = _viewportFrame;
    try {
      requireCurrentContext();
      requireViewportFrameCurrent();
      if (_revoked || frame == null || !identical(frame.surface, _surface)) {
        throw StateError('DOCS_VIEWPORT_FRAME_OPT_IN_REQUIRED');
      }
      final result = await frame.capture();
      requireViewportFrameCurrent();
      requireCurrentContext();
      if (_revoked || !identical(_viewportFrame, frame)) {
        throw StateError('DOCS_VIEWPORT_FRAME_RETIRED_DURING_CAPTURE');
      }
      requireViewportFrameCurrent();
      return result;
    } on Object catch (error) {
      frame?.rejectCapture(error);
      rethrow;
    }
  }

  NativeDocsVariantRowSurface get currentSurface {
    final surface = _surface;
    if (_revoked || !_ownerRegistered || surface == null) {
      throw StateError('DOCS_VIEWPORT_FRAME_NORMAL_SURFACE_REQUIRED');
    }
    surface.requireCurrent();
    return surface;
  }

  /// Trusted producer registration, after the sole initial normal mount.
  void registerSelectedRootRaster({
    required RepaintBoundary boundary,
    required Element boundaryElement,
  }) {
    final surface = _surface;
    if (_revoked || !_ownerRegistered || surface == null || _raster != null) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_OWNER_REQUIRED');
    }
    _raster = NativeDocsSelectedRootRaster.bind(
      surface: surface,
      boundary: boundary,
      boundaryElement: boundaryElement,
    );
  }

  Future<Map<String, Object?>> captureSelectedRootRaster() async {
    requireCurrentContext();
    final raster = _raster;
    if (_revoked || raster == null || !identical(raster.surface, _surface)) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_OPT_IN_REQUIRED');
    }
    final result = await raster.capture();
    requireCurrentContext();
    if (_revoked || !identical(_raster, raster)) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_RETIRED_DURING_CAPTURE');
    }
    return result;
  }

  /// The new logical operation retains the already accepted local objects.
  /// Neither this registration nor its historical data can mint another read.
  void bindSelectedLogicalSurfaceSource({
    required DocsLiveSourceAcceptedSourceBinding source,
    required DocsLiveSourceOriginAuthenticator authenticator,
  }) {
    if (_logicalBindingAttempted || _revoked) {
      throw StateError('DOCS_LOGICAL_SURFACE_SOURCE_ALREADY_BOUND');
    }
    _logicalBindingAttempted = true;
    _logicalSource = source;
    _logicalAuthenticator = authenticator;
    requireSelectedLogicalSurfaceCurrent();
  }

  /// A separate capture guard: normal close may have retired the controller
  /// before it checks the original body/context. Do not add this to that guard.
  void requireSelectedLogicalSurfaceCurrent() {
    final source = _logicalSource;
    final authenticator = _logicalAuthenticator;
    final read = _read;
    final surface = _surface;
    if (_revoked ||
        !_ownerRegistered ||
        source == null ||
        authenticator == null ||
        read == null ||
        surface == null ||
        !identical(source.originalCase, binding) ||
        !identical(source.originalRequest, binding.request) ||
        !identical(source.sourceRecord, read.record) ||
        !identical(source.sourceRecord, retainedSourceRecord) ||
        source.sourceLiteral != _literal) {
      throw StateError('DOCS_LOGICAL_SURFACE_SOURCE_OWNER_REQUIRED');
    }
    source.requireCurrent();
    read.requireFor(surface, binding.request);
    surface.requireCurrent();
    // The local authenticator must select these exact observation/field
    // objects, including each original unproved/absence/dependency reason.
    final request = source.originalRequest;
    final observation = source.sourceRecord.observation;
    final pair = authenticator.pairRequestFor(request);
    for (final field in observation.fields) {
      final reason = source.sourceFieldRejectionReason(
        request: request,
        observation: observation,
        field: field,
      );
      if (authenticator.rejectionReason(
            request: pair,
            observation: observation,
            field: field,
          ) !=
          reason) {
        throw StateError('DOCS_LOGICAL_SURFACE_FOREIGN_AUTHENTICATOR');
      }
    }
    source.requireCurrent();
    // All payload/role callbacks have returned before this private barrier.
    if (_revoked ||
        !identical(_logicalSource, source) ||
        !identical(_logicalAuthenticator, authenticator) ||
        !identical(_read, read) ||
        !identical(_surface, surface) ||
        !identical(read.record, source.sourceRecord)) {
      throw StateError('DOCS_LOGICAL_SURFACE_RETIRED_DURING_GUARD');
    }
  }

  /// Historical local role/disposition data; the source/read/field objects
  /// remain retained above and are never reconstructed from this result.
  Map<String, Object?> readSelectedLogicalSurface({
    required String runId,
    required int slot,
  }) {
    requireSelectedLogicalSurfaceCurrent();
    final source = _logicalSource!;
    final authenticator = _logicalAuthenticator!;
    final surface = _surface!;
    final request = source.originalRequest;
    final observation = source.sourceRecord.observation;
    final original = authenticator.pairRequestFor(request);
    final projection = DocsNativeSourceOriginProjection(
      runId: runId,
      originalKey: binding.key,
      slot: slot,
      requestSha256: request.sha256,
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
            dependencies: request.dependencies[field.field]!,
            rejectionReason: authenticator.rejectionReason(
              request: original,
              observation: observation,
              field: field,
            ),
          ),
      ],
    );
    final declaration = binding.declaration()['declaration']! as Map;
    final result = <String, Object?>{
      'schemaVersion': 1,
      'kind': 'historical-held-original-Button-logical-surface',
      'recipe': surface.recipe.declaration(),
      'roles': (declaration['roles']! as Map)['flutter'],
      'sourceOrigin': projection.toJson(),
      ...NativeDocsSelectedRootRaster.unproved,
    };
    // Serialization may run value implementations. Recheck the same retained
    // objects afterwards; no second source sampling/acceptance happens here.
    final literal = jsonEncode(result);
    requireSelectedLogicalSurfaceCurrent();
    return (jsonDecode(literal) as Map).cast<String, Object?>();
  }

  Future<Map<String, Object?>> captureSelectedLogicalSurface({
    required String runId,
    required int slot,
  }) async {
    final raster = _raster;
    try {
      requireCurrentContext();
      requireSelectedLogicalSurfaceCurrent();
      if (_revoked || raster == null || !identical(raster.surface, _surface)) {
        throw StateError('DOCS_SELECTED_ROOT_RASTER_OPT_IN_REQUIRED');
      }
      final result = await raster.captureSelectedLogicalSurface();
      requireCurrentContext();
      final logical = readSelectedLogicalSurface(runId: runId, slot: slot);
      if (_revoked || !identical(_raster, raster)) {
        throw StateError('DOCS_LOGICAL_SURFACE_RETIRED_DURING_CAPTURE');
      }
      return {
        ...result,
        'kind': 'local-held-Native-selected-logical-surface',
        'logicalSurface': logical,
      };
    } on Object catch (error) {
      raster?.rejectCapture(error);
      rethrow;
    }
  }

  void rejectSelectedLogicalSurfaceCapture(Object error) =>
      _raster?.rejectCapture(error);

  /// Uses the sole selected read held by this endpoint, never a DTO argument.
  NativeDocsVariantRowSurfaceCaptureRead completedReadForContext() {
    final body = _body;
    final selected = _read;
    if (_revoked || body == null || selected == null) {
      throw StateError('DOCS_LIVE_NATIVE_COMPLETED_READ_REQUIRED');
    }
    return _contextRead ??=
        NativeDocsVariantRowSurfaceCaptureRead.fromCompletedRead(
          body: body,
          selectedRead: selected,
        );
  }

  /// Reads context once around that same concrete protected source.
  DocsVariantRowSurfacePacket readContext({
    required Map<String, Object?> checkpoint,
    required NativeDocsNormalCaptureContext normalContext,
  }) {
    if (_contextAttempted || _revoked) {
      throw StateError('DOCS_LIVE_NATIVE_CONTEXT_ALREADY_ATTEMPTED');
    }
    _contextAttempted = true;
    try {
      final packet = completedReadForContext().readContext(
        checkpoint: checkpoint,
        normalContext: normalContext,
      );
      _contextSucceeded = true;
      return packet;
    } on Object catch (error) {
      _contextFailure = error;
      _revoked = true;
      rethrow;
    }
  }

  /// The trusted actor calls this actual guard before and after live accept.
  void requireCurrentContext() {
    final body = _body;
    final read = _contextRead;
    if (_revoked || !_contextSucceeded || body == null || read == null) {
      throw StateError('DOCS_LIVE_NATIVE_CURRENT_CONTEXT_REQUIRED');
    }
    read.requireFor(body);
    _raster?.requireCurrent();
  }

  /// Only the actual pre-factory endpoint resolves its registered normal body.
  /// This readonly data method enrolls/accepts/mints nothing.
  ({Map<String, Object?> declaration, int normalSceneFactoryCalls})
  readAuthoredButtonDeclaration() {
    requireCurrentContext();
    final body = _body;
    final input = _input;
    if (_revoked ||
        !_ownerRegistered ||
        body == null ||
        input == null ||
        !identical(body.input, input) ||
        !identical(input.bodyCase, binding.bodyCase)) {
      throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_BODY_REQUIRED');
    }
    final declaration = body.readAuthoredButtonDeclaration();
    final calls = input.sceneFactoryCalls;
    requireCurrentContext();
    if (_revoked || !identical(_body, body) || !identical(_input, input)) {
      throw StateError('DOCS_AUTHORED_CASE_BODY_RETIRED_DURING_READ');
    }
    return (declaration: declaration, normalSceneFactoryCalls: calls);
  }

  /// Checks retained normal owners directly after the producer's real unmount.
  void requireOwnersUnmounted() {
    final body = _body;
    if (body == null ||
        body.stageElement.mounted ||
        body.returnElement.mounted) {
      throw StateError('DOCS_LIVE_NATIVE_NORMAL_UNMOUNT_REQUIRED');
    }
  }

  /// Receives the retained live handle; this method does not enroll anything.
  void attachEnrollment(DocsLiveSourceEnrollment enrollment) {
    if (_enrollment != null || _factoryAttempted || _revoked) {
      throw StateError('DOCS_LIVE_NATIVE_ENROLLMENT_ALREADY_BOUND');
    }
    enrollment.requireEndpoint(this);
    _enrollment = enrollment;
  }

  /// Calls the existing normal scene entry once, after endpoint enrollment.
  NativeDocsVariantRowBody createOriginalInput() {
    final enrollment = _enrollment;
    if (enrollment == null ||
        _factoryAttempted ||
        _proposalAttempted ||
        _revoked) {
      throw StateError('DOCS_LIVE_NATIVE_FACTORY_NOT_AVAILABLE');
    }
    // The controller may have closed after attach. Check the retained live
    // handle again before entering the normal factory, not a caller Boolean.
    enrollment.requireEndpoint(this);
    _factoryAttempted = true;
    return _input = NativeDocsVariantRowBody.create(
      bodyCase: binding.bodyCase,
      scene: binding.originalScene,
    );
  }

  /// Registers actual mounted roles before acquiring the selected source.
  /// No mount, build, layout, selected-field read or factory occurs here.
  void registerMountedBody(NativeDocsVariantRowBodyWitness body) {
    if (_registrationAttempted || _proposalAttempted || _revoked) {
      throw StateError('DOCS_LIVE_NATIVE_OWNER_ALREADY_REGISTERED');
    }
    _registrationAttempted = true;
    final input = _input;
    final enrollment = _enrollment;
    if (input == null || enrollment == null || !identical(body.input, input)) {
      throw StateError('DOCS_LIVE_NATIVE_FOREIGN_BODY');
    }
    body.requireCurrent();
    final surface = NativeDocsVariantRowSurface.bind(
      recipe: DocsVariantRowSurfaceRecipe(
        bodyCase: binding.bodyCase,
        scene: input.scene,
      ),
      body: body,
    );
    _body = body;
    _surface = surface;
    enrollment.registerOriginalOwner(
      binding: binding,
      originalInput: input,
      bodyWitness: body,
      originalReturn: body.originalReturn,
      owner: surface,
      request: surface.recipe.request,
    );
    body.requireCurrent();
    _ownerRegistered = true;
  }

  /// Seals one actual protected read; failure never enables a replacement read.
  DocsSurfaceCaptureRecord readActualSource({required String actualPhase}) {
    if (_readAttempted || _proposalAttempted || _revoked) {
      throw StateError('DOCS_LIVE_NATIVE_SOURCE_ALREADY_ATTEMPTED');
    }
    _readAttempted = true;
    final surface = _surface;
    final body = _body;
    final enrollment = _enrollment;
    if (!_ownerRegistered ||
        surface == null ||
        body == null ||
        enrollment == null) {
      throw StateError('DOCS_LIVE_NATIVE_OWNER_NOT_REGISTERED');
    }
    enrollment.requireEndpoint(this);
    body.requireCurrent();
    final read = _read = surface.read(actualPhase: actualPhase);
    // Retain the actual record before serialization or any fallible proposal.
    final literal = _literal = jsonEncode(read.record.toJson());
    _port = _NativeOriginalLiveRead(this, body, surface, read, literal);
    return read.record;
  }

  /// Publishes that same source literal before the fallible pending proposal.
  ///
  /// [publishRawSource] is only an IO operation; its return cannot grant
  /// authority. The opt-in entry supplies its synchronous immutable writer.
  /// Only the separately retained controller may accept the returned proposal.
  DocsLiveSourcePendingClaim prepareClaim({
    required void Function(String sourceLiteral) publishRawSource,
  }) {
    if (_proposalAttempted || _revoked) {
      throw StateError('DOCS_LIVE_NATIVE_PROPOSAL_ALREADY_ATTEMPTED');
    }
    _proposalAttempted = true;
    final literal = _literal;
    final enrollment = _enrollment;
    if (literal == null || enrollment == null || _port == null) {
      throw StateError('DOCS_LIVE_NATIVE_SOURCE_NOT_COMPLETED');
    }
    try {
      publishRawSource(literal);
      return enrollment.prepare(binding: binding);
    } on Object catch (error) {
      _proposalFailure = error;
      try {
        enrollment.abort(binding: binding, cause: error);
      } on Object catch (abortError) {
        _abortFailure = abortError;
      } finally {
        // Even an abort-publication failure cannot make this read claimable.
        _revoked = true;
      }
      rethrow;
    }
  }

  @override
  DocsOriginalLiveSourceRead resolveRead(DocsSharedVariantRowCase actual) {
    if (!identical(actual, binding)) {
      throw StateError('DOCS_LIVE_NATIVE_FOREIGN_CASE');
    }
    final port = _port;
    if (port == null) {
      throw StateError('DOCS_LIVE_NATIVE_SOURCE_NOT_COMPLETED');
    }
    // Resolve retained history first. The controller invokes the real guards
    // after sealing this source, so a stale claim cannot erase its history.
    return port;
  }

  /// Revokes this endpoint without discarding a completed historical source.
  /// The caller still performs and verifies the real normal parent unmount.
  void revoke() {
    _revoked = true;
    _viewportFrame?.retire();
  }
}

/// A port, not a transferable brand. Only this endpoint resolves this instance.
/// Its record comes from the concrete protected Native read, never a DTO input.
final class _NativeOriginalLiveRead implements DocsOriginalLiveSourceRead {
  _NativeOriginalLiveRead(
    this.delegate,
    this.body,
    this.surface,
    this.read,
    this.retainedSourceLiteral,
  );

  final NativeDocsVariantRowLiveReadDelegate delegate;
  final NativeDocsVariantRowBodyWitness body;
  final NativeDocsVariantRowSurface surface;
  final NativeDocsVariantRowSurfaceRead read;

  @override
  Object get originalInput => body.input;

  @override
  Object get bodyWitness => body;

  @override
  Object get originalReturn => body.originalReturn;

  @override
  Object get owner => surface;

  @override
  DocsSurfaceCaptureRequest get request => surface.recipe.request;

  @override
  Object get readIdentity => read;

  @override
  DocsSurfaceCaptureRecord get retainedSourceRecord => read.record;

  @override
  final String retainedSourceLiteral;

  @override
  void requireCurrent() {
    if (delegate._revoked ||
        !delegate._ownerRegistered ||
        !identical(delegate._port, this) ||
        !identical(delegate._input, body.input) ||
        !identical(delegate._body, body) ||
        !identical(delegate._surface, surface) ||
        !identical(delegate._read, read) ||
        !identical(body.input.bodyCase, delegate.binding.bodyCase)) {
      throw StateError('DOCS_LIVE_NATIVE_OWNER_CHANGED');
    }
    body.requireCurrent();
    read.requireFor(surface, delegate.binding.request);
    body.requireCurrent();
  }
}
