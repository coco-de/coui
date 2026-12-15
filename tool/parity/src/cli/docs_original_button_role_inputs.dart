import '../model/matrix_entry.dart';
import '../source/docs_original_button_role.dart';

/// Select original descriptors from the byte-hash-bound complete manifest.
/// The selected roles never become new manifest entries or replacement keys.
List<MatrixEntry> originalButtonRoleEntries({
  required List<DocsOriginalButtonRoleCase> cases,
  required Object? manifest,
}) {
  if (manifest is! Map ||
      manifest['entries'] is! List ||
      cases.isEmpty ||
      cases.map((c) => c.originalKey).toSet().length != cases.length) {
    throw const FormatException(
      'Complete manifest and unique original cases required.',
    );
  }
  requireOriginalVariantRowRoleCohort(cases);
  final entries = <String, MatrixEntry>{};
  for (final value in manifest['entries']! as List) {
    if (value is! Map) {
      throw const FormatException('Original manifest entry object required.');
    }
    final entry = MatrixEntry.fromJson(value.cast<String, Object?>());
    if (entries.containsKey(entry.key)) {
      throw const FormatException('Duplicate key in original full manifest.');
    }
    entries[entry.key] = entry;
  }
  return List.unmodifiable([
    for (final roleCase in cases)
      (() {
        roleCase.requireCurrent();
        final entry = entries[roleCase.originalKey];
        if (entry == null) {
          throw const FormatException(
            'Original role case absent from full manifest.',
          );
        }
        roleCase.originalRequest.requireEntry(entry);
        return entry;
      })(),
  ]);
}
