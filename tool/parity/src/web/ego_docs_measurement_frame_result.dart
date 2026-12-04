import 'dart:io';
import 'dart:math' show Rectangle;
import 'dart:typed_data';

import '../model/docs_measurement_frame.dart';
import '../model/docs_surface_capture_request.dart';
import 'element_capture.dart';

/// A separate new-frame result; never a WebCaptureResult or legacy scalar read.
/// These parsed records are evidence references, not source authentication.
final class WebDocsMeasurementFrameCaptureResult {
  WebDocsMeasurementFrameCaptureResult._({
    required this.readRow,
    required this.readPacket,
    required this.readWriteStatus,
    required this.pngAttempted,
    required this.rawPngWriteStatus,
    required this.rawPngMetadata,
    required this.validatedCurrentBeforeAndAfterScreenshot,
    required this.captureError,
    required this.cleanup,
    required this.cleanupPublicationError,
    required this.rawResult,
  });

  factory WebDocsMeasurementFrameCaptureResult.fromJson(
    Object? value, {
    required DocsMeasurementFrameCase frameCase,
    required String expectedHarnessURL,
    required String expectedReadPath,
    required String expectedPngPath,
  }) {
    final v = _object(value);
    _keys(v, const {
      'schemaVersion',
      'kind',
      'key',
      'quantityId',
      'caseId',
      'harnessURL',
      'read',
      'png',
      'retainedRemoteReferences',
      'captureError',
      'cleanup',
      'cleanupPublicationError',
      'sourceAuthenticated',
      'pairEligible',
      'sharedFrameProved',
      'wholePaintExtentProved',
      'cropCorrespondenceProved',
    });
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['kind'] != 'ego-docs-measurement-frame-worker-result' ||
        !frameCase.supportsFrame ||
        v['key'] != frameCase.key ||
        v['caseId'] != frameCase.caseId ||
        v['quantityId'] != DocsMeasurementFrameRecipe.quantity ||
        v['harnessURL'] != expectedHarnessURL ||
        v['sourceAuthenticated'] != false ||
        v['pairEligible'] != false ||
        v['sharedFrameProved'] != false ||
        v['wholePaintExtentProved'] != false ||
        v['cropCorrespondenceProved'] != false) {
      throw const FormatException('Closed new-frame result required.');
    }
    final read = _object(v['read']);
    _keys(read, const {
      'observed',
      'writeStatus',
      'writeError',
      'packet',
      'path',
    });
    if (read['observed'] is! bool ||
        read['path'] != expectedReadPath ||
        !const {
          'notAttempted',
          'written',
          'failed',
        }.contains(read['writeStatus'])) {
      throw const FormatException('Invalid frame read-publication outcome.');
    }
    final packet = read['packet'] == null ? null : _object(read['packet']);
    if ((read['observed'] == true) != (packet != null) ||
        (read['writeStatus'] == 'written' && packet == null) ||
        (read['writeStatus'] == 'failed') != (read['writeError'] != null)) {
      throw const FormatException(
        'Frame read and publication are inconsistent.',
      );
    }
    DocsMeasurementFrameRow? row;
    if (packet != null) {
      row = decodeWebDocsMeasurementFrameReadPacket(
        packet,
        frameCase: frameCase,
        expectedHarnessURL: expectedHarnessURL,
      );
    }
    final png = _object(v['png']);
    _keys(png, const {
      'attempted',
      'rawWriteStatus',
      'rawWriteError',
      'path',
      'rawMetadata',
      'validatedCurrentBeforeAndAfterScreenshot',
      'clip',
      'geometry',
    });
    if (png['attempted'] is! bool ||
        png['validatedCurrentBeforeAndAfterScreenshot'] is! bool ||
        !const {
          'notAttempted',
          'written',
          'failed',
        }.contains(png['rawWriteStatus']) ||
        (png['rawWriteStatus'] == 'failed') != (png['rawWriteError'] != null) ||
        (png['rawWriteStatus'] != 'notAttempted'
            ? png['path'] != expectedPngPath
            : png['path'] != null)) {
      throw const FormatException('Invalid actual frame PNG outcome.');
    }
    final metadata = png['rawMetadata'] == null
        ? null
        : _object(png['rawMetadata']);
    if (metadata != null) {
      _keys(metadata, const {'sha256', 'bytes', 'pixelWidth', 'pixelHeight'});
      if (metadata['sha256'] is! String ||
          !RegExp(r'^[a-f0-9]{64}$').hasMatch(metadata['sha256']! as String) ||
          ['bytes', 'pixelWidth', 'pixelHeight'].any(
            (key) => metadata[key] is! int || (metadata[key]! as int) <= 0,
          )) {
        throw const FormatException('Literal raw PNG metadata required.');
      }
    }
    if (png['validatedCurrentBeforeAndAfterScreenshot'] == true &&
        (row == null ||
            read['writeStatus'] != 'written' ||
            png['attempted'] != true ||
            png['rawWriteStatus'] != 'written' ||
            metadata == null)) {
      throw const FormatException(
        'Validated PNG requires its actual durable read.',
      );
    }
    if ((png['attempted'] == true &&
            (row == null || read['writeStatus'] != 'written')) ||
        (png['attempted'] == false &&
            (metadata != null || png['rawWriteStatus'] != 'notAttempted')) ||
        (png['rawWriteStatus'] == 'written' && metadata == null)) {
      throw const FormatException(
        'PNG operation requires its actual durable read.',
      );
    }
    if (png['clip'] != null) {
      final expected = egoDocsMeasurementFrameClip(
        _object(png['geometry']),
        frameCase: frameCase,
      );
      if (docsSurfaceJsonSha256(png['clip']) !=
          docsSurfaceJsonSha256(expected['frame'])) {
        throw const FormatException('Actual held-frame clip changed.');
      }
      final clip = _object(png['clip']);
      if (png['validatedCurrentBeforeAndAfterScreenshot'] == true &&
          (metadata?['pixelWidth'] != clip['width'] ||
              metadata?['pixelHeight'] != clip['height'])) {
        throw const FormatException(
          'Actual PNG dimensions differ from its clip.',
        );
      }
    } else if (png['attempted'] == true) {
      throw const FormatException(
        'Screenshot requires the actual held-frame clip.',
      );
    }
    final retained = _object(v['retainedRemoteReferences']);
    _keys(retained, const {'envelopeObjectId', 'frameObjectId', 'meaning'});
    if ([retained['envelopeObjectId'], retained['frameObjectId']].any(
          (id) => id != null && (id is! String || id.isEmpty),
        ) ||
        (row != null && retained['envelopeObjectId'] == null) ||
        retained['meaning'] !=
            'actual worker CDP handles; '
                'cleanup release outcomes recorded separately; '
                'not source authentication') {
      throw const FormatException(
        'Actual diagnostic remote references required.',
      );
    }
    final error = v['captureError'] == null ? null : _object(v['captureError']);
    final cleanup = _object(v['cleanup']);
    if (cleanup['complete'] is! bool) {
      throw const FormatException('Separate cleanup outcome required.');
    }
    return WebDocsMeasurementFrameCaptureResult._(
      readRow: row,
      readPacket: packet,
      readWriteStatus: read['writeStatus']! as String,
      pngAttempted: png['attempted']! as bool,
      rawPngWriteStatus: png['rawWriteStatus']! as String,
      rawPngMetadata: metadata,
      validatedCurrentBeforeAndAfterScreenshot:
          png['validatedCurrentBeforeAndAfterScreenshot']! as bool,
      captureError: error,
      cleanup: cleanup,
      cleanupPublicationError: v['cleanupPublicationError'] == null
          ? null
          : _object(v['cleanupPublicationError']),
      rawResult: v,
    );
  }

  final DocsMeasurementFrameRow? readRow;
  final Map<String, Object?>? readPacket;
  final String readWriteStatus;
  final bool pngAttempted;
  final String rawPngWriteStatus;
  final Map<String, Object?>? rawPngMetadata;
  final bool validatedCurrentBeforeAndAfterScreenshot;
  final Map<String, Object?>? captureError;
  final Map<String, Object?> cleanup;
  final Map<String, Object?>? cleanupPublicationError;
  final Map<String, Object?> rawResult;

  bool get cleanupComplete =>
      cleanup['complete'] == true && cleanupPublicationError == null;

  /// Physical byte validation only. The caller publishes a model PNG artifact
  /// only when both currentness guards and its own copy/write have succeeded.
  Uint8List readOriginalRawPng(File file) {
    final metadata = rawPngMetadata;
    if (rawPngWriteStatus != 'written' ||
        metadata == null ||
        file.absolute.path != _object(rawResult['png'])['path'] ||
        FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw const FormatException('Actual raw PNG file required.');
    }
    final bytes = file.readAsBytesSync();
    if (bytes.length != metadata['bytes'] ||
        docsSurfaceBytesSha256(bytes) != metadata['sha256'] ||
        bytes.length < 33 ||
        bytes.sublist(0, 8).join(',') != '137,80,78,71,13,10,26,10') {
      throw const FormatException('Raw PNG bytes changed.');
    }
    final data = ByteData.sublistView(bytes);
    if (data.getUint32(8) != 13 ||
        String.fromCharCodes(bytes.sublist(12, 16)) != 'IHDR' ||
        data.getUint32(16) != metadata['pixelWidth'] ||
        data.getUint32(20) != metadata['pixelHeight']) {
      throw const FormatException('Actual raw PNG dimensions changed.');
    }
    return bytes;
  }
}

/// Recovery seam when later PNG/process/cleanup work failed or result is absent.
/// Decode the already durable actual read packet; never repeat the event/factory.
DocsMeasurementFrameRow decodeWebDocsMeasurementFrameReadPacket(
  Object? value, {
  required DocsMeasurementFrameCase frameCase,
  required String expectedHarnessURL,
}) {
  final packet = _object(value);
  _keys(packet, const {
    'schemaVersion',
    'kind',
    'key',
    'quantityId',
    'caseId',
    'caseValueSha256',
    'harnessURL',
    'row',
    'frameRect',
    'viewport',
    'boundary',
    'sourceAuthenticated',
    'pairEligible',
    'sharedFrameProved',
    'wholePaintExtentProved',
    'cropCorrespondenceProved',
  });
  if (packet['schemaVersion'] is! int ||
      packet['schemaVersion'] != 1 ||
      packet['kind'] != 'ego-docs-measurement-frame-read-packet' ||
      packet['key'] != frameCase.key ||
      packet['caseId'] != frameCase.caseId ||
      packet['caseValueSha256'] != frameCase.caseSha256 ||
      packet['quantityId'] != DocsMeasurementFrameRecipe.quantity ||
      packet['harnessURL'] != expectedHarnessURL ||
      packet['boundary'] !=
          'same-synchronous-frame-event-and-retained-validator' ||
      packet['sourceAuthenticated'] != false ||
      packet['pairEligible'] != false ||
      packet['sharedFrameProved'] != false ||
      packet['wholePaintExtentProved'] != false ||
      packet['cropCorrespondenceProved'] != false) {
    throw const FormatException('Original frame read packet required.');
  }
  final rect = _object(packet['frameRect']);
  _keys(rect, const {'x', 'y', 'width', 'height'});
  rect.values.forEach(_finite);
  if (_finite(rect['width']) <= 0 || _finite(rect['height']) <= 0) {
    throw const FormatException('Finite positive frame rectangle required.');
  }
  final viewport = _object(packet['viewport']);
  _keys(viewport, const {'width', 'height', 'devicePixelRatio'});
  if (viewport['width'] != 800 ||
      viewport['height'] != 1200 ||
      viewport['devicePixelRatio'] != 1) {
    throw const FormatException('Original Web viewport required.');
  }
  final row = DocsMeasurementFrameRow.fromJson(
    packet['row'],
    frameCase: frameCase,
    expectedPlatform: 'web',
  );
  if (row.frameReadStatus != DocsMeasurementFrameReadStatus.read ||
      row.framePngStatus != DocsMeasurementFramePngStatus.notAttempted) {
    throw const FormatException('Original synchronous pre-PNG read required.');
  }
  final event = row.frameReadEvent!;
  if (docsSurfaceJsonSha256(_object(event['frameFacts'])['rect']) !=
          docsSurfaceJsonSha256(rect) ||
      docsSurfaceJsonSha256(_object(event['checkpoint'])['viewport']) !=
          docsSurfaceJsonSha256(viewport)) {
    throw const FormatException(
      'Packet rectangle/viewport must retain the actual row facts.',
    );
  }
  return row;
}

/// Geometry callback for the TERM-only supervisor; uses existing rounding math.
/// No legacy root/stage probe or selected-component rectangle is consulted.
Map<String, Object?> egoDocsMeasurementFrameClip(
  Map<String, Object?> raw, {
  required DocsMeasurementFrameCase frameCase,
}) {
  _keys(raw, const {
    'schemaVersion',
    'key',
    'caseId',
    'borderQuad',
    'scrollX',
    'scrollY',
  });
  if (raw['schemaVersion'] is! int ||
      raw['schemaVersion'] != 1 ||
      raw['key'] != frameCase.key ||
      raw['caseId'] != frameCase.caseId ||
      raw['borderQuad'] is! List) {
    throw const FormatException('Original held-frame geometry required.');
  }
  final values = raw['borderQuad']! as List;
  if (values.length != 8) {
    throw const FormatException('Four actual corners required.');
  }
  final quad = [for (final value in values) _finite(value)];
  final box = captureBorderQuadBounds(quad);
  if (box.width <= 0 || box.height <= 0) {
    throw const FormatException('Positive actual frame bounds required.');
  }
  final clip = captureCdpClip(
    Rectangle<num>(
      box.left + _finite(raw['scrollX']),
      box.top + _finite(raw['scrollY']),
      box.width,
      box.height,
    ),
  );
  if (clip['width']! <= 0 || clip['height']! <= 0) {
    throw const FormatException('Positive finite rounded clip required.');
  }
  return {'frame': clip};
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw const FormatException('JSON object with String keys required.');
  }
  return Map<String, Object?>.unmodifiable({
    for (final entry in value.entries)
      entry.key as String: _freeze(entry.value),
  });
}

void _keys(Map<String, Object?> value, Set<String> keys) {
  if (value.length != keys.length || !keys.every(value.containsKey)) {
    throw const FormatException('Closed frame-transport object required.');
  }
}

num _finite(Object? value) {
  if (value is! num || !value.isFinite) {
    throw const FormatException('Finite actual coordinate required.');
  }
  return value;
}

Object? _freeze(Object? value) {
  if (value == null || value is String || value is bool) return value;
  if (value is num) return _finite(value);
  if (value is Map) return _object(value);
  if (value is List) return List<Object?>.unmodifiable(value.map(_freeze));
  throw const FormatException(
    'Only finite JSON transport facts are supported.',
  );
}
