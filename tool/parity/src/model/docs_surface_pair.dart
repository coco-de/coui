import 'docs_surface_observation.dart';
import 'property_field.dart';

/// Trusted predeclared request. Dependencies are explicit, never inferred.
final class DocsSurfacePairRequest {
  DocsSurfacePairRequest({
    required this.key,
    required this.identity,
    required this.context,
    required Map<PropertyField, Set<PropertyField>> dependencies,
  }) : dependencies = Map.unmodifiable({
         for (final e in dependencies.entries) e.key: Set.unmodifiable(e.value),
       }) {
    if (key.trim().isEmpty ||
        dependencies.length != PropertyField.values.length ||
        !dependencies.keys.toSet().containsAll(PropertyField.values)) {
      throw const FormatException('Request must retain all17 fields.');
    }
    if (!dependencies[PropertyField.borderColor]!.contains(
          PropertyField.borderWidthPx,
        ) ||
        !dependencies[PropertyField.outlineOffsetPx]!.contains(
          PropertyField.outlineWidthPx,
        )) {
      throw const FormatException('Missing canonical paint dependency.');
    }
    void visit(PropertyField field, Set<PropertyField> path) {
      if (path.contains(field)) {
        throw const FormatException('Dependency cycle.');
      }
      for (final d in dependencies[field]!) {
        visit(d, {...path, field});
      }
    }

    for (final f in PropertyField.values) {
      visit(f, {});
    }
  }

  final String key;
  final DocsSurfaceIdentity identity;
  final DocsSurfaceContext context;
  final Map<PropertyField, Set<PropertyField>> dependencies;
}

/// Explicit trust boundary for a future actual producer-proof implementation.
/// A sidecar's own flags or proof ID strings cannot implement authentication.
abstract interface class DocsSurfaceProofAuthenticator {
  /// Null means this actual field/absence proof and its dependencies verified.
  String? rejectionReason({
    required DocsSurfacePairRequest request,
    required DocsSurfaceObservation observation,
    required DocsFieldObservation field,
  });
}

final class DocsSurfaceFieldPair {
  DocsSurfaceFieldPair._({
    required this.field,
    required this.bothDeclareAbsence,
    required Iterable<String> structuralIssues,
    required Iterable<String> authenticationIssues,
  }) : structuralIssues = List.unmodifiable(structuralIssues),
       authenticationIssues = List.unmodifiable(authenticationIssues);

  final PropertyField field;
  final bool bothDeclareAbsence;
  final List<String> structuralIssues;
  final List<String> authenticationIssues;
  bool get structuralReady => structuralIssues.isEmpty;
  bool get sourceAuthenticatedEligible =>
      structuralReady && authenticationIssues.isEmpty;
}

/// Readiness is neither numeric equality nor a comparison PASS verdict.
final class DocsSurfacePairResult {
  DocsSurfacePairResult._(Iterable<DocsSurfaceFieldPair> fields)
    : fields = List.unmodifiable(fields);

  final List<DocsSurfaceFieldPair> fields;
  bool get structuralReady => fields.every((f) => f.structuralReady);
  bool get sourceAuthenticatedEligible =>
      fields.every((f) => f.sourceAuthenticatedEligible);
}

/// Retains the expected manifest roster even when a platform row is missing.
final class DocsSurfaceMatrixResult {
  DocsSurfaceMatrixResult._(
    Map<String, DocsSurfacePairResult> byKey,
    Iterable<String> rosterIssues,
  ) : byKey = Map.unmodifiable(byKey),
      rosterIssues = List.unmodifiable(rosterIssues);

  final Map<String, DocsSurfacePairResult> byKey;
  final List<String> rosterIssues;
  bool get structuralReady =>
      rosterIssues.isEmpty && byKey.values.every((r) => r.structuralReady);
  bool get sourceAuthenticatedEligible =>
      rosterIssues.isEmpty &&
      byKey.values.every((r) => r.sourceAuthenticatedEligible);
}

DocsSurfaceMatrixResult docsSurfaceMatrixPairGate({
  required List<DocsSurfacePairRequest> expected,
  required Iterable<DocsSurfaceObservation> flutter,
  required Iterable<DocsSurfaceObservation> web,
  DocsSurfaceProofAuthenticator? authenticator,
}) {
  final keys = expected.map((r) => r.key).toSet();
  if (expected.isEmpty || keys.length != expected.length) {
    throw const FormatException('Expected a nonempty unique manifest roster.');
  }
  final issues = <String>[];
  Map<String, List<DocsSurfaceObservation>> index(
    Iterable<DocsSurfaceObservation> observations,
    String platform,
  ) {
    final result = <String, List<DocsSurfaceObservation>>{};
    for (final o in observations) {
      (result[o.key] ??= []).add(o);
      if (!keys.contains(o.key)) {
        issues.add('$platform:UNEXPECTED_KEY:${o.key}');
      }
    }
    return result;
  }

  final nativeRows = index(flutter, 'flutter');
  final webRows = index(web, 'web');
  final result = <String, DocsSurfacePairResult>{};
  for (final request in expected) {
    final n = nativeRows[request.key] ?? const [];
    final w = webRows[request.key] ?? const [];
    if (n.length == 1 && w.length == 1) {
      result[request.key] = docsSurfacePairGate(
        expected: request,
        flutter: n.single,
        web: w.single,
        authenticator: authenticator,
      );
    } else {
      final problem = 'MISSING_OR_DUPLICATE_PLATFORM_ROW:${request.key}';
      issues.add(problem);
      result[request.key] = DocsSurfacePairResult._([
        for (final f in PropertyField.values)
          DocsSurfaceFieldPair._(
            field: f,
            bothDeclareAbsence: false,
            structuralIssues: [problem],
            authenticationIssues: ['NO_AUTHENTICATED_PLATFORM_PAIR'],
          ),
      ]);
    }
  }
  return DocsSurfaceMatrixResult._(result, issues);
}

DocsSurfacePairResult docsSurfacePairGate({
  required DocsSurfacePairRequest expected,
  required DocsSurfaceObservation flutter,
  required DocsSurfaceObservation web,
  DocsSurfaceProofAuthenticator? authenticator,
}) {
  final contextIssues = <String>[];
  if (flutter.platform != 'flutter' || web.platform != 'web') {
    contextIssues.add('PLATFORM_PAIR_MISMATCH');
  }
  if (!expected.identity.hasSharedCase) {
    contextIssues.add('UNPROVED_SHARED_AUTHORED_CASE');
  }
  for (final observation in [flutter, web]) {
    if (observation.key != expected.key ||
        !docsSurfaceDeclarationsEqual(
          observation.identity.toJson(),
          expected.identity.toJson(),
        )) {
      contextIssues.add('${observation.platform}:IDENTITY_MISMATCH');
    }
    if (!docsSurfaceDeclarationsEqual(
      observation.context.toJson(),
      expected.context.toJson(),
    )) {
      contextIssues.add('${observation.platform}:SEMANTIC_CONTEXT_MISMATCH');
    }
    if (!observation.localEvidence.hasReferences) {
      contextIssues.add(
        '${observation.platform}:MISSING_LOCAL_PROOF_REFERENCES',
      );
    }
  }
  final structural = <PropertyField, List<String>>{};
  final authenticated = <PropertyField, List<String>>{};
  for (final f in PropertyField.values) {
    final issues = <String>[...contextIssues];
    for (final o in [flutter, web]) {
      final field = o[f];
      if (field is DocsUnprovedField) {
        issues.add('${o.platform}:UNPROVED:${field.reason}');
      } else if (field.dependencies.length !=
              expected.dependencies[f]!.length ||
          !field.dependencies.containsAll(expected.dependencies[f]!)) {
        issues.add('${o.platform}:DEPENDENCY_DECLARATION_MISMATCH');
      }
    }
    if ((flutter[f] is DocsAbsentField) != (web[f] is DocsAbsentField)) {
      issues.add('PRESENCE_MISMATCH');
    }
    structural[f] = issues;
    authenticated[f] = [];
  }
  final resolved = <PropertyField>{};
  void resolve(PropertyField f) {
    if (!resolved.add(f)) {
      return;
    }
    for (final dependency in expected.dependencies[f]!) {
      resolve(dependency);
      if (structural[dependency]!.isNotEmpty) {
        structural[f]!.add('UNPROVED_DEPENDENCY:${dependency.name}');
      }
    }
  }

  PropertyField.values.forEach(resolve);
  for (final f in PropertyField.values) {
    if (authenticator == null) {
      authenticated[f]!.add('MISSING_SOURCE_AUTHENTICATOR');
    } else if (structural[f]!.isEmpty) {
      for (final o in [flutter, web]) {
        final reason = authenticator.rejectionReason(
          request: expected,
          observation: o,
          field: o[f],
        );
        if (reason != null) {
          authenticated[f]!.add('${o.platform}:$reason');
        }
      }
    }
  }
  final resolvedAuthentication = <PropertyField>{};
  void resolveAuthentication(PropertyField f) {
    if (!resolvedAuthentication.add(f)) {
      return;
    }
    for (final dependency in expected.dependencies[f]!) {
      resolveAuthentication(dependency);
      if (authenticated[dependency]!.isNotEmpty) {
        authenticated[f]!.add('UNAUTHENTICATED_DEPENDENCY:${dependency.name}');
      }
    }
  }

  PropertyField.values.forEach(resolveAuthentication);
  return DocsSurfacePairResult._([
    for (final f in PropertyField.values)
      DocsSurfaceFieldPair._(
        field: f,
        bothDeclareAbsence:
            flutter[f] is DocsAbsentField && web[f] is DocsAbsentField,
        structuralIssues: structural[f]!,
        authenticationIssues: authenticated[f]!,
      ),
  ]);
}
