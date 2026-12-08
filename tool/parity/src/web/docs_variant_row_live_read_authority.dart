import 'dart:convert';

import '../model/docs_surface_capture_request.dart';
import '../source/docs_live_source_run.dart';
import '../source/docs_shared_variant_row_case.dart';
import '../source/docs_variant_row_surface.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_surface.dart';

/// An opt-in proposal delegate around the existing actual normal Web helpers.
/// It has no controller, acceptance/store, wire decoder or authority flag.
final class WebDocsVariantRowLiveReadAuthority {
  /// Create the endpoint before Root enrollment and before the sole factory.
  WebDocsVariantRowLiveReadAuthority({
    required DocsSharedVariantRowCase binding,
  }) : _endpoint = _WebEndpoint(binding);

  final _WebEndpoint _endpoint;

  /// Root independently selects this compiled endpoint for its owned lane.
  DocsLiveSourceEndpoint get endpoint => _endpoint;

  /// Root passes only its opaque proposal enrollment, never the controller.
  void attachEnrollment(DocsLiveSourceEnrollment enrollment) =>
      _endpoint.attach(enrollment);

  /// Constructs the original normal input exactly once, after enrollment.
  WebDocsVariantRowBodyInput createNormalInput() => _endpoint.createInput();

  /// Bind the actual already-mounted original owner before the selected read.
  WebDocsVariantRowSurface bindOriginalOwner({
    required WebDocsVariantRowBodyWitness body,
    required Object normalHostSettlement,
  }) => _endpoint.bind(body, normalHostSettlement);

  /// Retains the completed protected read without reading again.
  /// Its raw source must precede fallible proposal IO.
  void retainCompletedRead(WebDocsVariantRowSurfaceRead read) =>
      _endpoint.retain(read);

  /// Completed source bytes remain available after a later guard/claim failure.
  String? get retainedSourceLiteral => _endpoint.held?.retainedSourceLiteral;

  /// Publishes held raw source before the fallible, proposal-only operation.
  /// Publication failure is terminal in both the private delegate and core.
  DocsLiveSourcePendingClaim prepareClaim({
    required void Function(String sourceLiteral) publishRawSource,
  }) => _endpoint.prepare(publishRawSource);

  /// Publication failure revokes the proposal without discarding its source.
  void abort(Object cause) => _endpoint.abort(cause);
}

final class _WebEndpoint implements DocsLiveSourceEndpoint {
  _WebEndpoint(this.binding);
  final DocsSharedVariantRowCase binding;
  DocsLiveSourceEnrollment? _enrollment;
  WebDocsVariantRowBodyInput? _input;
  WebDocsVariantRowBodyWitness? _body;
  WebDocsVariantRowSurface? _surface;
  _WebOriginalRead? held;
  bool _factoryAttempted = false;
  bool _bindingAttempted = false;
  bool _readRetained = false;
  bool _proposalAttempted = false;
  Object? _failure;
  late StackTrace _failureStack;

  @override
  String get platform => 'web';

  void checkFailure() {
    final failure = _failure;
    if (failure != null) Error.throwWithStackTrace(failure, _failureStack);
  }

  Never fail(Object error, StackTrace stack) {
    _failure ??= error;
    _failureStack = stack;
    Error.throwWithStackTrace(error, stack);
  }

  void attach(DocsLiveSourceEnrollment enrollment) {
    checkFailure();
    if (_enrollment != null || _factoryAttempted) {
      throw StateError('DOCS_LIVE_WEB_ENROLLMENT_CHANGED');
    }
    enrollment.requireEndpoint(this);
    _enrollment = enrollment;
  }

  WebDocsVariantRowBodyInput createInput() {
    checkFailure();
    if (_enrollment == null) {
      throw StateError('DOCS_LIVE_WEB_ROOT_ENROLLMENT_REQUIRED');
    }
    _enrollment!.requireEndpoint(this);
    if (_factoryAttempted) {
      throw StateError('DOCS_LIVE_WEB_FACTORY_ALREADY_ATTEMPTED');
    }
    _factoryAttempted = true;
    try {
      binding.requireCurrent();
      return _input = WebDocsVariantRowBodyInput(
        bodyCase: binding.bodyCase,
        scene: binding.originalScene,
      );
    } on Object catch (error, stack) {
      fail(error, stack);
    }
  }

  WebDocsVariantRowSurface bind(
    WebDocsVariantRowBodyWitness body,
    Object normalHostSettlement,
  ) {
    checkFailure();
    if (_bindingAttempted) {
      throw StateError('DOCS_LIVE_WEB_OWNER_ALREADY_REGISTERED');
    }
    _bindingAttempted = true;
    try {
      final input = _input;
      if (input == null || !identical(body.input, input)) {
        throw StateError('DOCS_LIVE_WEB_FOREIGN_ORIGINAL_INPUT');
      }
      final surface = WebDocsVariantRowSurface.bind(
        recipe: DocsVariantRowSurfaceRecipe(
          bodyCase: binding.bodyCase,
          scene: binding.originalScene,
        ),
        body: body,
        normalHostSettlement: normalHostSettlement,
      );
      _enrollment!.registerOriginalOwner(
        binding: binding,
        originalInput: input,
        bodyWitness: body,
        originalReturn: input.originalReturn,
        owner: surface,
        request: binding.request,
      );
      _body = body;
      return _surface = surface;
    } on Object catch (error, stack) {
      fail(error, stack);
    }
  }

  void retain(WebDocsVariantRowSurfaceRead read) {
    checkFailure();
    if (_readRetained) {
      throw StateError('DOCS_LIVE_WEB_READ_ALREADY_RETAINED');
    }
    _readRetained = true;
    try {
      final input = _input;
      final body = _body;
      final surface = _surface;
      if (input == null || body == null || surface == null) {
        throw StateError('DOCS_LIVE_WEB_ORIGINAL_OWNER_NOT_REGISTERED');
      }
      // Store completed source without a fallible live-currentness precheck.
      // Core prepare seals these bytes before invoking this port's real guards.
      held = _WebOriginalRead(binding, input, body, surface, read);
    } on Object catch (error, stack) {
      fail(error, stack);
    }
  }

  DocsLiveSourcePendingClaim prepare(void Function(String) publishRawSource) {
    checkFailure();
    final enrollment = _enrollment;
    final completed = held;
    if (enrollment == null || completed == null) {
      throw StateError('DOCS_LIVE_WEB_COMPLETED_SOURCE_REQUIRED');
    }
    if (_proposalAttempted) {
      throw StateError('DOCS_LIVE_WEB_PROPOSAL_ALREADY_ATTEMPTED');
    }
    _proposalAttempted = true;
    try {
      // No live guard may erase a completed source before raw publication.
      publishRawSource(completed.retainedSourceLiteral);
      return enrollment.prepare(binding: binding);
    } on Object catch (error) {
      abort(error);
      rethrow;
    }
  }

  void abort(Object cause) {
    try {
      _enrollment?.abort(binding: binding, cause: cause);
    } finally {
      _failure ??= cause;
      _failureStack = StackTrace.current;
    }
  }

  @override
  DocsOriginalLiveSourceRead resolveRead(DocsSharedVariantRowCase actual) {
    // Do not hide a held source behind a currentness check on a stale owner.
    if (!identical(actual, binding) || held == null) {
      throw StateError('DOCS_LIVE_WEB_ORIGINAL_READ_NOT_RETAINED');
    }
    return held!;
  }
}

final class _WebOriginalRead implements DocsOriginalLiveSourceRead {
  _WebOriginalRead(
    this.binding,
    this.input,
    this.body,
    this.surface,
    this.read,
  ) : retainedSourceRecord = read.record,
      retainedSourceLiteral = jsonEncode(read.record.toJson());

  final DocsSharedVariantRowCase binding;
  final WebDocsVariantRowBodyInput input;
  final WebDocsVariantRowBodyWitness body;
  final WebDocsVariantRowSurface surface;
  final WebDocsVariantRowSurfaceRead read;

  @override
  Object get originalInput => input;
  @override
  Object get bodyWitness => body;
  @override
  Object get originalReturn => input.originalReturn;
  @override
  Object get owner => surface;
  @override
  DocsSurfaceCaptureRequest get request => binding.request;
  @override
  Object get readIdentity => read;
  @override
  final DocsSurfaceCaptureRecord retainedSourceRecord;
  @override
  final String retainedSourceLiteral;

  @override
  void requireCurrent() {
    binding.requireCurrent();
    input.requireCurrent();
    body.requireCurrent();
    read.requireFor(surface, binding.request);
  }
}
