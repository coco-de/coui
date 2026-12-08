import 'dart:io';

import 'package:path/path.dart' as p;

/// Reserves a fresh, separate opt-in sidecar directory before capture starts.
/// Resolve normal host aliases (for example /var -> /private/var), rather than
/// rejecting every symlink ancestor. Existing final paths are never reused.
Directory prepareDocsSurfaceOutputDirectory({
  required Directory output,
  required Directory canonicalOutput,
  required Directory sourceRoot,
  required File requestBook,
  Iterable<Directory> additionalDisjointDirectories = const [],
}) {
  final directory = validateDocsSurfaceOutputDirectory(
    output: output,
    canonicalOutput: canonicalOutput,
    sourceRoot: sourceRoot,
    requestBook: requestBook,
    additionalDisjointDirectories: additionalDisjointDirectories,
  )..createSync(recursive: true);
  return directory;
}

/// Performs the same fresh/disjoint checks without creating a destination.
Directory validateDocsSurfaceOutputDirectory({
  required Directory output,
  required Directory canonicalOutput,
  required Directory sourceRoot,
  required File requestBook,
  Iterable<Directory> additionalDisjointDirectories = const [],
}) {
  final candidate = p.normalize(output.absolute.path);
  if (FileSystemEntity.typeSync(candidate, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw FileSystemException(
      'Docs surface output must be a new path.',
      candidate,
    );
  }
  final resolved = _resolveFuture(candidate);
  final source = sourceRoot.resolveSymbolicLinksSync();
  final canonical = _resolveFuture(canonicalOutput.absolute.path);
  final book = requestBook.resolveSymbolicLinksSync();
  bool overlaps(String other) =>
      p.equals(resolved, other) ||
      p.isWithin(resolved, other) ||
      p.isWithin(other, resolved);
  if (overlaps(source) ||
      overlaps(canonical) ||
      overlaps(book) ||
      additionalDisjointDirectories.any(
        (directory) => overlaps(_resolveFuture(directory.absolute.path)),
      )) {
    throw FileSystemException(
      'Docs surface output overlaps capture inputs/output.',
      candidate,
    );
  }
  return Directory(resolved);
}

String _resolveFuture(String path) {
  var existing = Directory(p.normalize(p.absolute(path)));
  final suffix = <String>[];
  while (FileSystemEntity.typeSync(existing.path, followLinks: false) ==
      FileSystemEntityType.notFound) {
    suffix.insert(0, p.basename(existing.path));
    final parent = existing.parent;
    if (p.equals(parent.path, existing.path)) {
      throw FileSystemException('No existing parent for capture output.', path);
    }
    existing = parent;
  }
  if (!existing.existsSync()) {
    throw FileSystemException(
      'Capture output parent is not a directory.',
      existing.path,
    );
  }
  return p.normalize(
    p.joinAll([existing.resolveSymbolicLinksSync(), ...suffix]),
  );
}
