import 'dart:io';

import 'package:test/test.dart';

import '../../src/cli/docs_surface_output.dart';

void main() {
  late Directory root;
  late Directory source;
  late Directory canonical;
  late File book;
  setUp(() {
    root = Directory.systemTemp.createTempSync('docs-surface-output-test-');
    source = Directory('${root.path}/source')..createSync();
    canonical = Directory('${root.path}/captured');
    book = File('${root.path}/book.json')..writeAsStringSync('{}');
  });
  tearDown(() => root.deleteSync(recursive: true));
  Directory prepare(String path) => prepareDocsSurfaceOutputDirectory(
    output: Directory(path),
    canonicalOutput: canonical,
    sourceRoot: source,
    requestBook: book,
  );

  test('fresh separate output is created and cannot be reused even empty', () {
    final path = '${root.path}/new/sidecars';
    final output = prepare(path);
    expect(output.existsSync(), true);
    expect(output.listSync(), isEmpty);
    expect(() => prepare(path), throwsA(isA<FileSystemException>()));
  });
  test('nonempty and final symlink outputs fail without changing files', () {
    final occupied = Directory('${root.path}/occupied')..createSync();
    final original = File('${occupied.path}/old.json')
      ..writeAsStringSync('old');
    expect(() => prepare(occupied.path), throwsA(isA<FileSystemException>()));
    final link = Link('${root.path}/linked')..createSync(occupied.path);
    expect(() => prepare(link.path), throwsA(isA<FileSystemException>()));
    final dangling = Link('${root.path}/dangling')
      ..createSync('${root.path}/absent');
    expect(() => prepare(dangling.path), throwsA(isA<FileSystemException>()));
    expect(original.readAsStringSync(), 'old');
  });
  test('source/canonical overlap fails before any directory is created', () {
    for (final path in [
      '${source.path}/sidecars',
      '${canonical.path}/sidecars',
      canonical.path,
    ]) {
      expect(() => prepare(path), throwsA(isA<FileSystemException>()));
      expect(Directory(path).existsSync(), false);
    }
  });
  test('parent of canonical output is rejected', () {
    final separate = Directory('${root.path}/newParent');
    // Test the opposite overlap direction with two future output paths.
    expect(
      () => prepareDocsSurfaceOutputDirectory(
        output: separate,
        canonicalOutput: Directory('${separate.path}/captured'),
        sourceRoot: source,
        requestBook: book,
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(separate.existsSync(), false);
  });
  test('existing book cannot become sidecar output', () {
    expect(() => prepare(book.path), throwsA(isA<FileSystemException>()));
    expect(book.readAsStringSync(), '{}');
  });
  test('additional surface/work outputs are disjoint before creation', () {
    final work = Directory('${root.path}/work');
    final surface = Directory('${root.path}/surface')..createSync();
    for (final forbidden in [
      Directory('${work.path}/context'),
      Directory('${surface.path}/context'),
    ]) {
      expect(
        () => prepareDocsSurfaceOutputDirectory(
          output: forbidden,
          canonicalOutput: canonical,
          sourceRoot: source,
          requestBook: book,
          additionalDisjointDirectories: [work, surface],
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(forbidden.existsSync(), false);
    }
  });
  test('resolved ancestor aliases work but cannot bypass source overlap', () {
    final physical = Directory('${root.path}/physical')..createSync();
    final alias = Link('${root.path}/alias')..createSync(physical.path);
    final result = prepare('${alias.path}/fresh');
    expect(result.path, '${physical.resolveSymbolicLinksSync()}/fresh');
    final sourceAlias = Link('${root.path}/sourceAlias')
      ..createSync(source.path);
    expect(
      () => prepare('${sourceAlias.path}/fresh'),
      throwsA(isA<FileSystemException>()),
    );
    expect(Directory('${source.path}/fresh').existsSync(), false);
  });
}
