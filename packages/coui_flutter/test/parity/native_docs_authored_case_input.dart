import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../../tool/parity/src/model/docs_authored_variant_row_case.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';

/// Pinned declaration data, not a verifier or an acceptance capability.
final class NativeDocsAuthoredCaseInput {
  NativeDocsAuthoredCaseInput._(
    this.file,
    this.sha256,
    this.literal,
    this.book,
    this._mode,
  );

  factory NativeDocsAuthoredCaseInput.read({
    required String path,
    required String sha256,
    required DocsVariantRowBodyBook original,
  }) {
    final file = File(path);
    if (!p.isAbsolute(path) ||
        FileSystemEntity.typeSync(path, followLinks: false) !=
            FileSystemEntityType.file ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256)) {
      throw const FormatException(
        'Absolute regular authored-case input required.',
      );
    }
    final raw = file.readAsBytesSync();
    if (docsSurfaceBytesSha256(raw) != sha256) {
      throw const FormatException('Authored-case literal input changed.');
    }
    final literal = utf8.decode(raw);
    final book = DocsAuthoredVariantRowCaseBook.fromJson(
      jsonDecode(literal),
      original: original,
    );
    return NativeDocsAuthoredCaseInput._(
      file,
      sha256,
      literal,
      book,
      file.statSync().mode,
    )..requireCurrent();
  }

  final File file;
  final String sha256;
  final String literal;
  final DocsAuthoredVariantRowCaseBook book;
  final int _mode;

  void requireCurrent() {
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        file.statSync().mode != _mode) {
      throw StateError('DOCS_AUTHORED_CASE_INPUT_CHANGED');
    }
    final raw = file.readAsBytesSync();
    if (docsSurfaceBytesSha256(raw) != sha256 || utf8.decode(raw) != literal) {
      throw StateError('DOCS_AUTHORED_CASE_INPUT_CHANGED');
    }
  }
}
