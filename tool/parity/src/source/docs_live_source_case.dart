import '../model/docs_surface_capture_request.dart';

/// A retained source declaration, never a caller-supplied authority receipt.
/// Registries validate their own exact declaration objects before live use.
abstract interface class DocsLiveSourceCaseDeclaration {
  DocsLiveSourceCaseRegistry get registry;

  /// The unchanged original MatrixEntry key.
  String get key;

  /// Null for the existing whole-body declaration; selected roles keep theirs.
  String? get sourceRole;

  /// The exact request created before the normal factory is invoked.
  DocsSurfaceCaptureRequest get request;

  /// Declaration data only; equality never grants source authority.
  String get declarationSha256;

  void requireCurrent();
}

/// The controller's preselected source roster and exact declaration index.
abstract interface class DocsLiveSourceCaseRegistry {
  /// Includes unsupported original requests; this is not an execution filter.
  Iterable<DocsSurfaceCaptureRequest> get originalRequests;

  void requireBinding(covariant DocsLiveSourceCaseDeclaration binding);

  /// Historical identity checks do not reassert a retired source's currentness.
  void requireBindingIdentity(covariant DocsLiveSourceCaseDeclaration binding);
}

/// Internal transaction identity; neither part replaces the original row key.
typedef DocsLiveSourceSlotKey = (String originalKey, String? sourceRole);
