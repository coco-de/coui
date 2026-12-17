import '../../../../tool/parity/src/source/docs_live_source_run.dart';
import '../../../../tool/parity/src/source/docs_original_button_role.dart';
import '../../../../tool/parity/src/source/docs_original_button_role_registry.dart';

/// A compiled Native documentation lifecycle selected in trusted Root setup.
/// Implementing this interface does not enroll an endpoint or grant authority.
/// The fixed docs_app entry supplies its actual frame; wire data supplies none.
abstract interface class NativeDocsOriginalRoleLifecycle
    implements DocsLiveSourceEndpoint {
  DocsOriginalButtonRoleCase get roleCase;
  List<DocsOriginalButtonRoleDeclaration> get originalRoleDeclarations;
  int get normalFactoryCalls;
  String? originalRoleSourceLiteral(
    DocsOriginalButtonRoleDeclaration declaration,
  );
  bool originalRoleOwnerRegistered(
    DocsOriginalButtonRoleDeclaration declaration,
  );

  void requireUnstarted();
  void attachOriginalRoleEnrollment(DocsLiveSourceEnrollment enrollment);
  DocsLiveSourcePendingClaim prepareOriginalRoleClaim({
    required DocsOriginalButtonRoleDeclaration declaration,
    required void Function(String sourceLiteral) publishRawSource,
  });
  void requireOriginalRoleCurrent(
    DocsOriginalButtonRoleDeclaration declaration,
  );

  /// Actual constructor data from this exact completed normal role owner.
  /// Root separately retains acceptance and the same-session current guard.
  Map<String, Object?> readOriginalRoleAuthoredButtonDeclaration(
    DocsOriginalButtonRoleDeclaration declaration,
  );
  void requireOwnersUnmounted();
  void revoke();
}
