import 'dart:convert';

import 'package:jaspr/client.dart';

import '../model/docs_surface_capture_request.dart';
import '../source/docs_live_source_run.dart';
import '../source/docs_original_button_role_registry.dart';
import 'docs_original_button_role_surface.dart';

/// Proposal-only port for an already rendered original Button role.
/// Root selects this endpoint before the factory and retains its controller.
final class WebDocsOriginalButtonRoleLiveRead
    implements DocsLiveSourceEndpoint {
  WebDocsOriginalButtonRoleLiveRead(this.binding);

  final DocsOriginalButtonRoleDeclaration binding;
  DocsLiveSourceEnrollment? _enrollment;
  _OriginalRoleRead? _held;
  bool _registrationAttempted = false;
  bool _registered = false;
  bool _prepared = false;

  /// Already sealed bytes only; this never checks or reads a live owner.
  String? get retainedSourceLiteral =>
      _held?.read == null ? null : _held!._literal;
  bool get ownerRegistered => _registered;
  bool get proposalPrepared => _prepared;
  Object? _proposalFailure;
  Object? _abortFailure;

  Object? get proposalFailure => _proposalFailure;
  Object? get abortFailure => _abortFailure;

  @override
  String get platform => 'web';

  void attachEnrollment(DocsLiveSourceEnrollment enrollment) {
    if (_enrollment != null || _registrationAttempted) {
      throw StateError('DOCS_ROLE_ORIGIN_ENROLLMENT_ALREADY_ATTACHED');
    }
    enrollment.requireEndpoint(this);
    _enrollment = enrollment;
  }

  void registerOriginalOwner({
    required Object originalInput,
    required Object bodyWitness,
    required Component originalReturn,
    required WebDocsOriginalButtonRoleSurface surface,
  }) {
    if (_registrationAttempted || !identical(surface.recipe, binding.recipe)) {
      throw StateError('DOCS_ROLE_ORIGIN_FOREIGN_OR_REPEATED_OWNER');
    }
    final enrollment = _enrollment;
    if (enrollment == null) {
      throw StateError('DOCS_ROLE_ORIGIN_PREFACTORY_ENROLLMENT_REQUIRED');
    }
    _registrationAttempted = true;
    enrollment.registerOriginalOwner(
      binding: binding,
      originalInput: originalInput,
      bodyWitness: bodyWitness,
      originalReturn: originalReturn,
      owner: surface,
      request: binding.request,
    );
    _registered = true;
    _held = _OriginalRoleRead.pending(
      binding,
      originalInput,
      bodyWitness,
      originalReturn,
      surface,
    );
  }

  void retainCompletedRead(WebDocsOriginalButtonRoleSurfaceRead read) {
    final held = _held;
    if (!_registered || held == null || held.read != null) {
      throw StateError('DOCS_ROLE_ORIGIN_ONE_REGISTERED_READ_REQUIRED');
    }
    // Hold completed bytes before any fallible live guard or proposal work.
    held.retain(read);
  }

  DocsLiveSourcePendingClaim prepareClaim({
    required void Function(String) publishRawSource,
  }) {
    final held = _held;
    final enrollment = _enrollment;
    if (_prepared || held?.read == null || enrollment == null) {
      throw StateError('DOCS_ROLE_ORIGIN_ONE_COMPLETED_PROPOSAL_REQUIRED');
    }
    _prepared = true;
    try {
      publishRawSource(held!.retainedSourceLiteral);
      return enrollment.prepare(binding: binding);
    } on Object catch (error) {
      _proposalFailure = error;
      try {
        enrollment.abort(binding: binding, cause: error);
      } on Object catch (abortError) {
        _abortFailure = abortError;
      }
      rethrow;
    }
  }

  @override
  DocsOriginalLiveSourceRead resolveRead(
    DocsOriginalButtonRoleDeclaration actual,
  ) {
    if (!identical(actual, binding) || _held?.read == null) {
      throw StateError('DOCS_ROLE_ORIGIN_EXACT_RETAINED_READ_REQUIRED');
    }
    return _held!;
  }
}

final class _OriginalRoleRead implements DocsOriginalLiveSourceRead {
  _OriginalRoleRead.pending(
    this.binding,
    this.originalInput,
    this.bodyWitness,
    this.originalReturn,
    this.surface,
  );

  final DocsOriginalButtonRoleDeclaration binding;
  @override
  final Object originalInput;
  @override
  final Object bodyWitness;
  @override
  final Component originalReturn;
  final WebDocsOriginalButtonRoleSurface surface;
  WebDocsOriginalButtonRoleSurfaceRead? read;
  late final DocsSurfaceCaptureRecord _record;
  late final String _literal;

  void retain(WebDocsOriginalButtonRoleSurfaceRead actual) {
    if (read != null) {
      throw StateError('DOCS_ROLE_ORIGIN_READ_ALREADY_RETAINED');
    }
    read = actual;
    _record = actual.record;
    _literal = jsonEncode(_record.toJson());
  }

  @override
  Object get owner => surface;
  @override
  DocsSurfaceCaptureRequest get request => binding.request;
  @override
  Object get readIdentity => read!;
  @override
  DocsSurfaceCaptureRecord get retainedSourceRecord => _record;
  @override
  String get retainedSourceLiteral => _literal;

  @override
  void requireCurrent() {
    final actual = read;
    if (actual == null ||
        !identical(actual.surface, surface) ||
        !identical(actual.record, _record)) {
      throw StateError('DOCS_ROLE_ORIGIN_RETAINED_OWNER_CHANGED');
    }
    binding.requireCurrent();
    actual.requireFor(surface, binding.request);
  }
}
