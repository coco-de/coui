import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../../tool/parity/src/model/docs_original_role_authored_case.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';

/// A pinned raw declaration file and its exact prefactory expected role book.
/// This data input grants no controller, endpoint or authored-case authority.
final class NativeDocsOriginalRoleAuthoredCaseInput {
  NativeDocsOriginalRoleAuthoredCaseInput._(
    this.file,
    this.sha256,
    this.literal,
    this.book,
    this._stat,
    this._resolvedPath,
  );

  factory NativeDocsOriginalRoleAuthoredCaseInput.read({
    required String path,
    required String sha256,
    required DocsOriginalRoleAuthoredCaseBook expectedBook,
  }) {
    if (!p.isAbsolute(path) ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256) ||
        FileSystemEntity.typeSync(path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw const FormatException(
        'Pinned regular authored-role input required.',
      );
    }
    final file = File(path);
    final resolved = file.resolveSymbolicLinksSync();
    final before = file.statSync();
    final bytes = file.readAsBytesSync();
    final after = file.statSync();
    if (!_sameAuthoredRoleFileStat(before, after) ||
        FileSystemEntity.typeSync(path, followLinks: false) !=
            FileSystemEntityType.file ||
        file.resolveSymbolicLinksSync() != resolved ||
        docsSurfaceBytesSha256(bytes) != sha256) {
      throw const FormatException('Authored-role input changed during read.');
    }
    final literal = utf8.decode(bytes);
    final book = DocsOriginalRoleAuthoredCaseBook.fromJson(
      jsonDecode(literal),
      expectedBook: expectedBook,
    );
    return NativeDocsOriginalRoleAuthoredCaseInput._(
      file,
      sha256,
      literal,
      book,
      after,
      resolved,
    )..requireCurrent();
  }

  final File file;

  /// SHA256 of the exact raw file bytes, separate from [book]'s semantic hash.
  final String sha256;
  final String literal;
  final DocsOriginalRoleAuthoredCaseBook book;
  final FileStat _stat;
  final String _resolvedPath;

  void requireCurrent() {
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        file.resolveSymbolicLinksSync() != _resolvedPath) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_INPUT_CHANGED');
    }
    final before = file.statSync();
    final bytes = file.readAsBytesSync();
    final after = file.statSync();
    if (!_sameAuthoredRoleFileStat(before, _stat) ||
        !_sameAuthoredRoleFileStat(after, _stat) ||
        FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        file.resolveSymbolicLinksSync() != _resolvedPath ||
        docsSurfaceBytesSha256(bytes) != sha256 ||
        utf8.decode(bytes) != literal) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_INPUT_CHANGED');
    }
  }
}

bool _sameAuthoredRoleFileStat(FileStat a, FileStat b) =>
    a.type == FileSystemEntityType.file &&
    b.type == FileSystemEntityType.file &&
    a.size == b.size &&
    a.mode == b.mode &&
    a.modified == b.modified &&
    a.changed == b.changed;
