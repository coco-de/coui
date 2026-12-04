import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../docs_measurement_frame_request.dart';

void main() {
  late Directory temporary;
  late Directory source;
  late File manifest;
  late File book;

  setUp(() {
    temporary = Directory.systemTemp.createTempSync('coui-frame-output-test-');
    source = Directory(p.join(temporary.path, 'source'))..createSync();
    manifest = File(p.join(temporary.path, 'manifest.json'))
      ..writeAsStringSync('original manifest');
    book = File(p.join(temporary.path, 'book.json'))
      ..writeAsStringSync('original request book');
  });
  tearDown(() => temporary.deleteSync(recursive: true));

  File validate(String output) => newDocsMeasurementFrameOutput(
    sourceRoot: source,
    manifest: manifest,
    originalBook: book,
    outputPath: output,
  );

  test('a new outside destination is validated without creating it', () {
    final path = p.join(temporary.path, 'new-output', 'frame-book.json');
    expect(validate(path).path, p.normalize(p.absolute(path)));
    expect(Directory(p.dirname(path)).existsSync(), isFalse);
    expect(manifest.readAsStringSync(), 'original manifest');
    expect(book.readAsStringSync(), 'original request book');
  });

  test('missing sibling followed by .. cannot enter the source tree', () {
    final missing = p.join(temporary.path, 'missing-sibling');
    final path = '$missing/../source/new-output/frame-book.json';
    expect(() => validate(path), throwsA(isA<FileSystemException>()));
    expect(Directory(missing).existsSync(), isFalse);
    expect(source.listSync(), isEmpty);
  });

  test('a symlink ancestor cannot redirect output into source', () {
    final link = Link(p.join(temporary.path, 'source-alias'))
      ..createSync(source.path);
    final path = p.join(link.path, 'new-output', 'frame-book.json');
    expect(() => validate(path), throwsA(isA<FileSystemException>()));
    expect(source.listSync(), isEmpty);
  });

  test('existing inputs, output and broken symlinks are never overwritten', () {
    final output = File(p.join(temporary.path, 'output.json'))
      ..writeAsStringSync('previous result');
    final broken = Link(p.join(temporary.path, 'broken-output'))
      ..createSync(p.join(temporary.path, 'absent'));
    for (final path in [manifest.path, book.path, output.path, broken.path]) {
      expect(() => validate(path), throwsA(isA<FileSystemException>()));
    }
    expect(manifest.readAsStringSync(), 'original manifest');
    expect(book.readAsStringSync(), 'original request book');
    expect(output.readAsStringSync(), 'previous result');
    expect(broken.targetSync(), p.join(temporary.path, 'absent'));
  });
}
