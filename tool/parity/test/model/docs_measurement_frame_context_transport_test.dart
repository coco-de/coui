@TestOn('vm')
library;

import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_measurement_frame.dart';
import '../../src/model/docs_measurement_frame_context_request.dart';
import '../../src/model/docs_measurement_frame_context_transport.dart';
import '../../src/model/docs_surface_capture_request.dart';
import 'docs_measurement_frame_test.dart' as fixture show cohort, recipe;

typedef _Input = ({
  DocsMeasurementFrameBook frames,
  DocsMeasurementFrameContextBook companion,
  Map<String, List<int>> files,
  Map<String, Object?> config,
  Map<String, Object?> head,
  String html,
});

_Input _healthy() {
  final original = fixture.cohort();
  final manifest = utf8.encode(
    '\n ${jsonEncode({
      'entries': original.entries.map((e) => e.toJson()).toList(),
    })}\n',
  );
  final sha = docsSurfaceBytesSha256(manifest);
  final frames = DocsMeasurementFrameBook(
    originalBook: DocsSurfaceCaptureBook(
      manifestSha256: sha,
      captureId: original.book.captureId,
      requests: original.book.requests,
    ),
    originalEntries: original.entries,
    actualManifestSha256: sha,
    scenesByVariant: original.scenes,
    recipe: fixture.recipe(),
  );
  final companion = DocsMeasurementFrameContextBook(
    frameBook: frames,
    originalEntries: original.entries,
    actualManifestSha256: sha,
    captureId: 'SYNTHETIC-whole-context-transport',
  );
  final files = {
    'manifest': manifest,
    'frameBook': utf8.encode(' ${jsonEncode(frames.toJson())}\n'),
    'companionBook': utf8.encode('\n${jsonEncode(companion.toJson())} '),
  };
  final emitted = createDocsMeasurementFrameContextBooksBootdata(
    manifest: files['manifest']!,
    frameBook: files['frameBook']!,
    companionBook: files['companionBook']!,
  );
  final head =
      (jsonDecode(
                emitted.html.substring(
                  emitted.html.indexOf('>') + 1,
                  emitted.html.lastIndexOf('</script>'),
                ),
              )
              as Map)
          .cast<String, Object?>();
  final config = <String, Object?>{
    'docsMeasurementFrameContext': {
      'schemaVersion': 1,
      'books': emitted.books,
      'descriptor': original.entries.first.toJson(),
    },
  };
  final decoded = DocsMeasurementFrameContextTransport.decode(
    config: config,
    head: head,
  );
  expect(decoded.entries.map((e) => e.key), original.entries.map((e) => e.key));
  return (
    frames: frames,
    companion: companion,
    files: files,
    config: config,
    head: head,
    html: emitted.html,
  );
}

Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

void _replaceLiteral(
  Map<String, Object?> config,
  Map<String, Object?> head,
  String name,
  List<int> bytes,
) {
  final declaration = config['docsMeasurementFrameContext']! as Map;
  (declaration['books']! as Map)[name] = {
    'sha256': docsSurfaceBytesSha256(bytes),
    'bytes': bytes.length,
  };
  head['${name}Base64'] = base64.encode(bytes);
}

void main() {
  test(
    'whole synthetic roster and exact literal bytes survive the data carrier',
    () {
      final input = _healthy();
      final decoded = DocsMeasurementFrameContextTransport.decode(
        config: input.config,
        head: input.head,
      );
      expect(decoded.entries, hasLength(280));
      expect(decoded.companionBook.toJson(), input.companion.toJson());
      for (final file in input.files.entries) {
        expect(decoded.literalBytes[file.key], file.value);
        expect(
          base64.decode(input.head['${file.key}Base64']! as String),
          file.value,
        );
        expect(
          decoded.literalBytes[file.key],
          isNot(
            utf8.encode(
              jsonEncode(
                jsonDecode(utf8.decode(file.value)),
              ),
            ),
          ),
        );
      }
      for (final request in decoded.companionBook.requests) {
        expect(request.surfaceRequest.dependencies, hasLength(17));
        expect(
          request.surfaceRequest.identity.toJson()['sharedCaseId'],
          isNull,
        );
      }
      expect(decoded.companionBook.toJson()['sourceAuthenticated'], false);
      expect(decoded.companionBook.toJson()['pairEligible'], false);
      expect(
        input.html,
        startsWith('<script id="$kDocsFrameContextBooksElementId" '),
      );
      expect(input.html, contains('type="$kDocsFrameContextBooksPayloadType"'));
      expect(input.html, isNot(contains('<style')));
    },
  );

  test(
    'root and declaration reject dual old modes and unknown/missing fields',
    () {
      final input = _healthy();
      for (final change in [
        'root-old-frame',
        'root-ordinary',
        'missing',
        'extra',
        'double',
      ]) {
        final config = _copy(input.config);
        final declaration = config['docsMeasurementFrameContext']! as Map;
        switch (change) {
          case 'root-old-frame':
            config['docsMeasurementFrame'] = {};
          case 'root-ordinary':
            config['component'] = 'button';
          case 'missing':
            declaration.remove('descriptor');
          case 'extra':
            declaration['inlineBook'] = input.companion.toJson();
          case 'double':
            declaration['schemaVersion'] = 1.0;
        }
        expect(
          () => DocsMeasurementFrameContextTransport.decode(
            config: config,
            head: input.head,
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test('head rejects wrong version, unknown/missing payload and nonbase64', () {
    final input = _healthy();
    for (final change in ['double', 'extra', 'missing', 'string', 'base64']) {
      final head = _copy(input.head);
      switch (change) {
        case 'double':
          head['schemaVersion'] = 1.0;
        case 'extra':
          head['url'] = 'https://foreign.invalid/book';
        case 'missing':
          head.remove('manifestBase64');
        case 'string':
          head['frameBookBase64'] = 3;
        case 'base64':
          final raw = head['companionBookBase64']! as String;
          head['companionBookBase64'] = '#${raw.substring(1)}';
      }
      expect(
        () => DocsMeasurementFrameContextTransport.decode(
          config: input.config,
          head: head,
        ),
        throwsFormatException,
        reason: change,
      );
    }
  });

  test(
    'closed raw references reject SHA, length, type, cap and extra fields',
    () {
      final input = _healthy();
      for (final change in [
        'sha',
        'length',
        'double',
        'cap',
        'extra',
        'missing',
      ]) {
        final config = _copy(input.config);
        final declaration = config['docsMeasurementFrameContext']! as Map;
        final reference = (declaration['books']! as Map)['manifest']! as Map;
        switch (change) {
          case 'sha':
            reference['sha256'] = 'f' * 64;
          case 'length':
            reference['bytes'] = input.files['manifest']!.length + 1;
          case 'double':
            reference['bytes'] = input.files['manifest']!.length.toDouble();
          case 'cap':
            reference['bytes'] = kDocsFrameContextMaximumFileBytes + 1;
          case 'extra':
            reference['url'] = '/replacement.json';
          case 'missing':
            reference.remove('sha256');
        }
        expect(
          () => DocsMeasurementFrameContextTransport.decode(
            config: config,
            head: input.head,
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test(
    'equal-length literal mutation rejects original raw SHA before parsing',
    () {
      final input = _healthy();
      final head = _copy(input.head);
      final changed = [...input.files['manifest']!];
      changed[0] = 32;
      expect(changed, hasLength(input.files['manifest']!.length));
      head['manifestBase64'] = base64.encode(changed);
      expect(
        () => DocsMeasurementFrameContextTransport.decode(
          config: input.config,
          head: head,
        ),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'origin',
            'Literal context input length/SHA changed: manifest',
          ),
        ),
      );
    },
  );

  test(
    'correct byte refs do not bypass UTF8, full manifest '
        'or typed book validation',
    () {
      final input = _healthy();
      for (final change in [
        'utf8',
        'empty',
        'duplicate',
        'envelope',
        'book-version',
        'flag',
      ]) {
        final config = _copy(input.config);
        final head = _copy(input.head);
        var name = 'manifest';
        List<int> bytes;
        switch (change) {
          case 'utf8':
            bytes = [255];
          case 'empty':
            bytes = utf8.encode('{"entries":[]}');
          case 'duplicate':
            final entry = input.frames.cases.first.originalRequest.descriptor;
            bytes = utf8.encode(
              jsonEncode({
                'entries': [entry, entry],
              }),
            );
          case 'envelope':
            final value = _copy(
              jsonDecode(utf8.decode(input.files['manifest']!)),
            );
            value['extra'] = null;
            bytes = utf8.encode(jsonEncode(value));
          case 'book-version':
            name = 'companionBook';
            final value = _copy(input.companion.toJson())
              ..['schemaVersion'] = 1.0;
            bytes = utf8.encode(jsonEncode(value));
          case 'flag':
            name = 'companionBook';
            final value = _copy(input.companion.toJson())
              ..['sourceAuthenticated'] = true;
            bytes = utf8.encode(jsonEncode(value));
          default:
            throw StateError('Unknown authored mutation');
        }
        _replaceLiteral(config, head, name, bytes);
        expect(
          () => DocsMeasurementFrameContextTransport.decode(
            config: config,
            head: head,
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test(
    'raw rehashing cannot replace full manifest roster/order or frame links',
    () {
      final input = _healthy();
      for (final change in [
        'subset',
        'order',
        'descriptor',
        'frame-link',
        'companion-link',
      ]) {
        final config = _copy(input.config);
        final head = _copy(input.head);
        var name = 'manifest';
        Map<String, Object?> value;
        switch (change) {
          case 'subset':
            value = _copy(jsonDecode(utf8.decode(input.files['manifest']!)));
            (value['entries']! as List).removeLast();
          case 'order':
            value = _copy(jsonDecode(utf8.decode(input.files['manifest']!)));
            value['entries'] = (value['entries']! as List).reversed.toList();
          case 'descriptor':
            value = _copy(jsonDecode(utf8.decode(input.files['manifest']!)));
            ((value['entries']! as List).first as Map)['unknown'] = true;
          case 'frame-link':
            name = 'frameBook';
            value = _copy(input.frames.toJson());
            value['originalRequestBookValueSha256'] = 'f' * 64;
          case 'companion-link':
            name = 'companionBook';
            value = _copy(input.companion.toJson());
            value['originalFrameBookValueSha256'] = 'f' * 64;
          default:
            throw StateError('Unknown authored mutation');
        }
        _replaceLiteral(config, head, name, utf8.encode(jsonEncode(value)));
        expect(
          () => DocsMeasurementFrameContextTransport.decode(
            config: config,
            head: head,
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test(
    'descriptor must be complete exact member, '
        'not a reduced entry or foreign key',
    () {
      final input = _healthy();
      for (final change in ['extra', 'probes', 'variant']) {
        final config = _copy(input.config);
        final declaration = config['docsMeasurementFrameContext']! as Map;
        final descriptor = declaration['descriptor']! as Map;
        switch (change) {
          case 'extra':
            descriptor['unknown'] = true;
          case 'probes':
            descriptor['probes'] = <Object?>[];
          case 'variant':
            descriptor['variant'] = 'foreign';
        }
        expect(
          () => DocsMeasurementFrameContextTransport.decode(
            config: config,
            head: input.head,
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test(
    'event request has a separate closed whole-book '
        'and selected-request binding',
    () {
      final input = _healthy();
      final decoded = DocsMeasurementFrameContextTransport.decode(
        config: input.config,
        head: input.head,
      );
      decoded.requireEventRequest(decoded.eventRequest);
      for (final change in [
        'extra',
        'version',
        'quantity',
        'key',
        'book',
        'request',
      ]) {
        final request = {...decoded.eventRequest};
        switch (change) {
          case 'extra':
            request['caseId'] = decoded.request.frameCase.caseId;
          case 'version':
            request['schemaVersion'] = 1.0;
          case 'quantity':
            request['quantityId'] = DocsMeasurementFrameRecipe.quantity;
          case 'key':
            request['key'] = 'foreign';
          case 'book':
            request['companionBookValueSha256'] = 'f' * 64;
          case 'request':
            request['companionRequestValueSha256'] = 'f' * 64;
        }
        expect(
          () => decoded.requireEventRequest(request),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test(
    'whole book retains unsupported requests and raw byte arrays are immutable',
    () {
      final input = _healthy();
      final config = _copy(input.config);
      final declaration = config['docsMeasurementFrameContext']! as Map;
      final unsupported = input.companion.requests.firstWhere(
        (r) => r.unsupportedReason != null,
      );
      declaration['descriptor'] = unsupported.surfaceRequest.descriptor;
      final decoded = DocsMeasurementFrameContextTransport.decode(
        config: config,
        head: input.head,
      );
      expect(decoded.request.unsupportedReason, isNotNull);
      expect(decoded.entries, hasLength(input.companion.requests.length));
      expect(decoded.request.surfaceRequest.dependencies, hasLength(17));
      expect(
        () => decoded.literalBytes['manifest']![0] = 0,
        throwsUnsupportedError,
      );
      expect(decoded.literalBytes.clear, throwsUnsupportedError);
      // Pure decode never mounts or produces an observed field/event/PNG.
    },
  );
}
