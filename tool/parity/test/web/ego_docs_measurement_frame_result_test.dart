import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../src/model/docs_measurement_frame.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/web/ego_docs_measurement_frame_result.dart';
// Reuse the existing explicitly synthetic pure-model declaration fixture only.
// Importing its helper functions does not invoke its test main or any factory.
import '../model/docs_measurement_frame_test.dart'
    as synthetic
    show cohort, frameBook;

const _url = 'file:///SYNTHETIC/frame.html#original-input';
const _readPath = '/SYNTHETIC/frame-read.json';
const _pngPath = '/SYNTHETIC/frame.png';
const _meaning =
    'actual worker CDP handles; cleanup release outcomes recorded separately; '
    'not source authentication';
const _rect = {'x': 0, 'y': 0, 'width': 800, 'height': 200};
const _viewport = {'width': 800, 'height': 1200, 'devicePixelRatio': 1};

Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

Map<String, Object?> _packet(DocsMeasurementFrameCase frameCase) {
  final row = frameCase.read(
    platform: 'web',
    policyReadback: frameCase.recipe.policy,
    frameFacts: {'rect': _rect, 'scope': 'synthetic-only'},
    seatFacts: {'scope': 'synthetic-only'},
    factoryReturnFacts: {'scope': 'synthetic-only'},
    checkpoint: {'viewport': _viewport, 'scope': 'synthetic-only'},
  );
  return {
    'schemaVersion': 1,
    'kind': 'ego-docs-measurement-frame-read-packet',
    'key': frameCase.key,
    'quantityId': DocsMeasurementFrameRecipe.quantity,
    'caseId': frameCase.caseId,
    'caseValueSha256': frameCase.caseSha256,
    'harnessURL': _url,
    'row': row.toJson(),
    'frameRect': _rect,
    'viewport': _viewport,
    'boundary': 'same-synchronous-frame-event-and-retained-validator',
    'sourceAuthenticated': false,
    'pairEligible': false,
    'sharedFrameProved': false,
    'wholePaintExtentProved': false,
    'cropCorrespondenceProved': false,
  };
}

Map<String, Object?> _geometry(DocsMeasurementFrameCase frameCase) => {
  'schemaVersion': 1,
  'key': frameCase.key,
  'caseId': frameCase.caseId,
  'borderQuad': [0, 0, 800, 0, 800, 200, 0, 200],
  'scrollX': 0,
  'scrollY': 0,
};
Map<String, Object?> _wire(DocsMeasurementFrameCase frameCase) => {
  'schemaVersion': 1,
  'kind': 'ego-docs-measurement-frame-worker-result',
  'key': frameCase.key,
  'quantityId': DocsMeasurementFrameRecipe.quantity,
  'caseId': frameCase.caseId,
  'harnessURL': _url,
  'read': {
    'observed': true,
    'writeStatus': 'written',
    'writeError': null,
    'packet': _packet(frameCase),
    'path': _readPath,
  },
  'png': {
    'attempted': false,
    'rawWriteStatus': 'notAttempted',
    'rawWriteError': null,
    'path': null,
    'rawMetadata': null,
    'validatedCurrentBeforeAndAfterScreenshot': false,
    'clip': null,
    'geometry': null,
  },
  'retainedRemoteReferences': {
    'envelopeObjectId': 'SYNTHETIC-envelope',
    'frameObjectId': null,
    'meaning': _meaning,
  },
  'captureError': {
    'name': 'Error',
    'code': null,
    'message': 'SYNTHETIC after-read failure',
  },
  'cleanup': {'complete': true},
  'cleanupPublicationError': null,
  'sourceAuthenticated': false,
  'pairEligible': false,
  'sharedFrameProved': false,
  'wholePaintExtentProved': false,
  'cropCorrespondenceProved': false,
};
WebDocsMeasurementFrameCaptureResult _decode(
  Object? value,
  DocsMeasurementFrameCase frameCase, {
  String pngPath = _pngPath,
}) => WebDocsMeasurementFrameCaptureResult.fromJson(
  value,
  frameCase: frameCase,
  expectedHarnessURL: _url,
  expectedReadPath: _readPath,
  expectedPngPath: pngPath,
);

void main() {
  late DocsMeasurementFrameCase frameCase;
  setUp(() {
    frameCase = synthetic.frameBook(synthetic.cohort()).cases.first;
  });

  test(
    'standalone read survives absent final result; all17 remain unproved',
    () {
      final row = decodeWebDocsMeasurementFrameReadPacket(
        _packet(frameCase),
        frameCase: frameCase,
        expectedHarnessURL: _url,
      );
      expect(row.frameReadStatus, DocsMeasurementFrameReadStatus.read);
      final wire = row.toJson();
      expect(wire['componentFields'], hasLength(17));
      for (final field in wire['componentFields']! as List) {
        expect((field as Map)['status'], 'unproved');
        expect(field.containsKey('value'), false);
      }
      expect(wire['sourceAuthenticated'], false);
      expect(wire['pairEligible'], false);
    },
  );

  test('PNG failure preserves actual read and primary error separately', () {
    final wire = _wire(frameCase);
    final png = wire['png']! as Map;
    png['attempted'] = true;
    png['geometry'] = _geometry(frameCase);
    png['clip'] = egoDocsMeasurementFrameClip(
      _geometry(frameCase),
      frameCase: frameCase,
    )['frame'];
    final result = _decode(wire, frameCase);
    expect(
      result.readRow!.frameReadStatus,
      DocsMeasurementFrameReadStatus.read,
    );
    expect(result.validatedCurrentBeforeAndAfterScreenshot, false);
    expect(result.captureError!['message'], 'SYNTHETIC after-read failure');
    expect(result.cleanupComplete, true);
  });

  test('cleanup publication failure retains primary capture error', () {
    final wire = _wire(frameCase);
    wire['cleanupPublicationError'] = {
      'name': 'Error',
      'code': 'EACCES',
      'message': 'SYNTHETIC cleanup IO',
    };
    final result = _decode(wire, frameCase);
    expect(result.cleanup['complete'], true);
    expect(result.cleanupComplete, false);
    expect(result.captureError!['message'], 'SYNTHETIC after-read failure');
    expect(result.readRow, isNotNull);
  });

  test(
    'changed row, raw rectangle, unavailable read and true-auth copies reject',
    () {
      final wires = <Map<String, Object?>>[];
      final auth = _wire(frameCase)..['sourceAuthenticated'] = true;
      wires.add(auth);
      final rect = _copy(_wire(frameCase));
      (((rect['read']! as Map)['packet']! as Map)['frameRect']!
              as Map)['width'] =
          799;
      wires.add(rect);
      final changed = _copy(_wire(frameCase));
      ((((changed['read']! as Map)['packet']! as Map)['row']!
                  as Map)['frameReadEvent']!
              as Map)['foreign'] =
          true;
      wires.add(changed);
      final unavailable = _copy(_wire(frameCase));
      final read = unavailable['read']! as Map;
      read['observed'] = false;
      read['packet'] = null;
      wires.add(unavailable);
      for (final wire in wires) {
        expect(() => _decode(wire, frameCase), throwsFormatException);
      }
    },
  );

  test(
    'reported validated PNG cannot omit its current read '
    'or use wrong dimensions',
    () {
      final wire = _wire(frameCase);
      final png = wire['png']! as Map;
      png['attempted'] = true;
      png['rawWriteStatus'] = 'written';
      png['path'] = _pngPath;
      png['rawMetadata'] = {
        'sha256': 'f' * 64,
        'bytes': 100,
        'pixelWidth': 1,
        'pixelHeight': 1,
      };
      png['validatedCurrentBeforeAndAfterScreenshot'] = true;
      png['geometry'] = _geometry(frameCase);
      png['clip'] = egoDocsMeasurementFrameClip(
        _geometry(frameCase),
        frameCase: frameCase,
      )['frame'];
      expect(() => _decode(wire, frameCase), throwsFormatException);
    },
  );

  test(
    'raw PNG byte/IHDR validation is separate from screenshot currentness',
    () {
      final directory = Directory.systemTemp.createTempSync(
        'SYNTHETIC-frame-raw-',
      );
      try {
        final bytes = base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+c85kAAAAASUVORK5CYII=',
        );
        final file = File('${directory.path}/frame.png')
          ..writeAsBytesSync(bytes);
        final wire = _wire(frameCase);
        final png = wire['png']! as Map;
        png['attempted'] = true;
        png['rawWriteStatus'] = 'written';
        png['path'] = file.absolute.path;
        png['rawMetadata'] = {
          'sha256': docsSurfaceBytesSha256(bytes),
          'bytes': bytes.length,
          'pixelWidth': 1,
          'pixelHeight': 1,
        };
        png['geometry'] = _geometry(frameCase);
        png['clip'] = egoDocsMeasurementFrameClip(
          _geometry(frameCase),
          frameCase: frameCase,
        )['frame'];
        final result = _decode(wire, frameCase, pngPath: file.absolute.path);
        expect(result.readOriginalRawPng(file), bytes);
        expect(result.validatedCurrentBeforeAndAfterScreenshot, false);
        file.writeAsBytesSync([...bytes.take(bytes.length - 1), 1]);
        expect(() => result.readOriginalRawPng(file), throwsFormatException);
      } finally {
        directory.deleteSync(recursive: true);
      }
    },
  );

  test(
    'frame clip keeps existing Dart negative-half rounding; rejects nonfinite/foreign',
    () {
      final raw = _geometry(frameCase);
      raw['borderQuad'] = [-0.5, -0.5, 799.5, -0.5, 799.5, 199.5, -0.5, 199.5];
      expect(egoDocsMeasurementFrameClip(raw, frameCase: frameCase)['frame'], {
        'x': -1,
        'y': -1,
        'width': 801,
        'height': 201,
        'scale': 1,
      });
      expect(
        () => egoDocsMeasurementFrameClip(
          _geometry(frameCase)..['key'] = 'foreign',
          frameCase: frameCase,
        ),
        throwsFormatException,
      );
      expect(
        () => egoDocsMeasurementFrameClip(
          _geometry(frameCase)..['scrollX'] = double.nan,
          frameCase: frameCase,
        ),
        throwsFormatException,
      );
    },
  );
}
