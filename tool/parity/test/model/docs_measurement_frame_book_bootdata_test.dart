@TestOn('vm')
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

import '../../src/model/docs_measurement_frame.dart';
import '../../src/web/docs_measurement_frame_book_bootdata.dart';
import 'docs_measurement_frame_test.dart'
    as model_fixture
    show cohort, frameBook;

typedef _Input = ({
  DocsMeasurementFrameBook book,
  List<int> bytes,
  Map<String, Object?> reference,
  String encoded,
});

_Input _healthy() {
  final book = model_fixture.frameBook(model_fixture.cohort());
  // Whitespace belongs to the original raw file and must survive transport.
  final bytes = utf8.encode('\n  ${jsonEncode(book.toJson())}\n');
  final emitted = createDocsMeasurementFrameBookBootdata(bytes);
  final encoded = emitted.html.substring(
    emitted.html.indexOf('>') + 1,
    emitted.html.lastIndexOf('</script>'),
  );
  final decoded = decodeDocsMeasurementFrameBookBootdata(
    bookRef: emitted.bookRef,
    encoded: encoded,
  );
  expect(decoded.toJson(), book.toJson());
  return (
    book: book,
    bytes: bytes,
    reference: emitted.bookRef,
    encoded: encoded,
  );
}

Map<String, Object?> _referenceFor(List<int> bytes) => {
  'kind': 'embeddedBase64',
  'elementId': kDocsMeasurementFrameBookElementId,
  'sha256': sha256.convert(bytes).toString(),
  'byteLength': bytes.length,
};

void main() {
  test('whole synthetic 280-row book preserves exact raw bytes and fields', () {
    final input = _healthy();
    expect(input.book.cases, hasLength(280));
    expect(base64.decode(input.encoded), input.bytes);
    expect(input.reference['byteLength'], input.bytes.length);
    expect(input.reference['sha256'], sha256.convert(input.bytes).toString());
    expect(
      input.reference['sha256'],
      isNot(
        sha256.convert(utf8.encode(jsonEncode(input.book.toJson()))).toString(),
      ),
    );
    final decoded = decodeDocsMeasurementFrameBookBootdata(
      bookRef: input.reference,
      encoded: input.encoded,
    );
    expect(decoded.cases.map((c) => c.key), input.book.cases.map((c) => c.key));
    expect(decoded.originalBook.toJson(), input.book.originalBook.toJson());
  });

  for (final mutation in ['sha', 'length', 'unknown', 'kind', 'missing']) {
    test('closed ref rejects $mutation after a healthy decode', () {
      final input = _healthy();
      final ref = {...input.reference};
      switch (mutation) {
        case 'sha':
          ref['sha256'] = '0' * 64;
        case 'length':
          ref['byteLength'] = input.bytes.length + 1;
        case 'unknown':
          ref['url'] = 'https://foreign.invalid/book.json';
        case 'kind':
          ref['kind'] = 'http';
        case 'missing':
          ref.remove('byteLength');
      }
      expect(
        () => decodeDocsMeasurementFrameBookBootdata(
          bookRef: ref,
          encoded: input.encoded,
        ),
        throwsFormatException,
      );
    });
  }

  test('same-length raw payload mutation fails the original SHA', () {
    final input = _healthy();
    final changed = [...input.bytes];
    changed[0] = 32; // Newline -> space; valid JSON length stays unchanged.
    expect(changed, hasLength(input.bytes.length));
    expect(
      () => decodeDocsMeasurementFrameBookBootdata(
        bookRef: input.reference,
        encoded: base64.encode(changed),
      ),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'origin',
          'Whole-frame-book length or raw SHA changed.',
        ),
      ),
    );
  });

  test('non-base64 characters reject without normalization', () {
    final input = _healthy();
    expect(
      () => decodeDocsMeasurementFrameBookBootdata(
        bookRef: input.reference,
        encoded: '#${input.encoded.substring(1)}',
      ),
      throwsFormatException,
    );
  });

  test('valid byte SHA does not make malformed UTF-8 a valid book', () {
    _healthy();
    final bytes = [255];
    expect(
      () => decodeDocsMeasurementFrameBookBootdata(
        bookRef: _referenceFor(bytes),
        encoded: base64.encode(bytes),
      ),
      throwsFormatException,
    );
  });

  test('valid byte SHA does not bypass the full typed book decoder', () {
    _healthy();
    final bytes = utf8.encode('{}');
    expect(
      () => decodeDocsMeasurementFrameBookBootdata(
        bookRef: _referenceFor(bytes),
        encoded: base64.encode(bytes),
      ),
      throwsFormatException,
    );
  });

  test('declared byte cap rejects before allocation or subsetting', () {
    final input = _healthy();
    expect(
      () => decodeDocsMeasurementFrameBookBootdata(
        bookRef: {
          ...input.reference,
          'byteLength': kDocsMeasurementFrameBookMaximumBytes + 1,
        },
        encoded: input.encoded,
      ),
      throwsFormatException,
    );
  });

  test('emitter rejects invalid bytes rather than silently truncating', () {
    _healthy();
    expect(
      () => createDocsMeasurementFrameBookBootdata([256]),
      throwsFormatException,
    );
    expect(
      () => createDocsMeasurementFrameBookBootdata([]),
      throwsFormatException,
    );
  });

  test('dual inline plus ref rejects before VM-inaccessible DOM access', () {
    final input = _healthy();
    expect(
      () => resolveDocsMeasurementFrameBookBootdata({
        'docsMeasurementFrame': {
          'schemaVersion': 1,
          'bookRef': input.reference,
          'book': input.book.toJson(),
          'descriptor': input.book.cases.first.originalRequest.descriptor,
        },
      }),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'origin',
          'Unknown or dual frame bootdata fields.',
        ),
      ),
    );
  });

  test('ordinary and inline configs do not request the new main branch', () {
    final input = _healthy();
    expect(
      hasDocsMeasurementFrameBookReference({'component': 'button'}),
      false,
    );
    expect(
      hasDocsMeasurementFrameBookReference({
        'docsMeasurementFrame': {
          'schemaVersion': 1,
          'book': input.book.toJson(),
          'descriptor': <String, Object?>{},
        },
      }),
      false,
    );
    expect(
      hasDocsMeasurementFrameBookReference({
        'docsMeasurementFrame': {
          'schemaVersion': 1,
          'bookRef': input.reference,
          'descriptor': <String, Object?>{},
        },
      }),
      true,
    );
  });
}
