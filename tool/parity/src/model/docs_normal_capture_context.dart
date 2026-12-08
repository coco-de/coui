import 'dart:convert';

import 'capture_surface.dart';
import 'docs_surface_capture_request.dart';
import 'docs_surface_observation.dart';

/// The additive entries consume one explicit profile flag, not ambient input.
({DocsNormalCaptureProfile profile, List<String> arguments})
parseDocsNormalCaptureArguments(List<String> args) {
  const prefix = '--context-profile=';
  final profiles = args.where((arg) => arg.startsWith(prefix)).toList();
  if (profiles.length != 1) {
    throw const FormatException('One explicit --context-profile is required.');
  }
  return (
    profile: DocsNormalCaptureProfile.fromName(
      profiles.single.substring(prefix.length),
    ),
    arguments: List.unmodifiable(
      args.where((arg) => !arg.startsWith(prefix)),
    ),
  );
}

/// Predeclared inputs for the additive normal-context producer only.
final class DocsNormalCaptureProfile {
  const DocsNormalCaptureProfile._();

  factory DocsNormalCaptureProfile.fromName(String name) {
    if (name != profileName) {
      throw const FormatException('Unknown declared normal context profile.');
    }
    return originalVariantRowV1;
  }

  factory DocsNormalCaptureProfile.fromRequest(
    DocsSurfaceCaptureRequest request,
  ) {
    final context = request.context.toJson();
    final parameters = _object(context['constraintParameters']);
    final view = _object(parameters['view']);
    if (context['constraintPolicyId'] != constraintPolicyId ||
        context['settlingPolicy'] != 'normal-renderer-finite-readiness-v1' ||
        parameters['schemaVersion'] is! int ||
        parameters['schemaVersion'] != 1 ||
        view['logicalWidth'] is! int ||
        view['logicalHeight'] is! int ||
        docsSurfaceJsonSha256(parameters) !=
            docsSurfaceJsonSha256(originalVariantRowV1.toJson())) {
      throw const FormatException('Declared normal context profile changed.');
    }
    return originalVariantRowV1;
  }

  static const profileName = 'original-normal-variant-row-v1';
  static const constraintPolicyId =
      'declared-normal-capture-context-unpaired-v1';
  static const originalVariantRowV1 = DocsNormalCaptureProfile._();

  int get logicalWidth => kCaptureAvailableWidthPx;
  String get name => profileName;
  int get logicalHeight => 1200;
  double get devicePixelRatio => 1;
  String get localeTag => 'en-US';
  String get textDirection => 'ltr';

  DocsSurfaceContext contextFor(DocsSurfaceContext original) {
    final value = original.toJson();
    return DocsSurfaceContext(
      themeMode: value['themeMode']! as String,
      style: value['style']! as String,
      interactionCase: value['interactionCase']! as String,
      semanticCheckpoint: value['semanticCheckpoint']! as String,
      settlingPolicy: 'normal-renderer-finite-readiness-v1',
      constraintPolicyId: constraintPolicyId,
      constraintParameters: toJson(),
    );
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'profile': profileName,
    'view': {
      'logicalWidth': logicalWidth,
      'logicalHeight': logicalHeight,
      'devicePixelRatio': devicePixelRatio,
    },
    'allocation': {
      'policy': 'available-inline-width-content-flow',
      'availableWidth': logicalWidth,
      'verticalCap': null,
    },
    'locale': {'kind': 'explicit', 'languageTag': localeTag},
    'direction': textDirection,
    'textScalingPolicy': 'normal-no-additional-host-override',
    'animationPolicy': 'normal-with-real-finite-animation-settlement',
  };
}

/// Actual local consumption data, not a source or pairing authenticator.
final class DocsNormalCaptureContextReceipt {
  DocsNormalCaptureContextReceipt({
    required DocsNormalCaptureProfile profile,
    required DocsSurfaceCaptureRequest request,
    required DocsSurfaceCaptureRecord sourceRecord,
    required String bodyCaseValueSha256,
    required String platform,
    required Map<String, Object?> consumed,
    required Map<String, Object?> checkpoint,
  }) : _request = request,
       _sourceRecord = sourceRecord,
       _bodyCaseValueSha256 = bodyCaseValueSha256 {
    DocsNormalCaptureProfile.fromRequest(request);
    final source = DocsSurfaceCaptureRecord.fromJson(
      sourceRecord.toJson(),
      request: request,
    );
    if (source.readEvent == null ||
        source.observation.platform != platform ||
        (platform != 'web' && platform != 'flutter') ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(bodyCaseValueSha256)) {
      throw const FormatException('Actual normal context source required.');
    }
    _closed(consumed, const {
      'host',
      'view',
      'stage',
      'roles',
      'locale',
      'direction',
      'textScaling',
    });
    if (!checkpoint.containsKey('frameId') ||
        !checkpoint.containsKey('sourceProofId') ||
        checkpoint['frameId'] != null ||
        checkpoint['sourceProofId'] != null) {
      throw const FormatException('Normal context does not prove frame IDs.');
    }
    _json = _freeze({
      'schemaVersion': 1,
      'kind': 'actual-normal-capture-context-receipt',
      'key': request.key,
      'platform': platform,
      'requestValueSha256': request.sha256,
      'sourceRecordValueSha256': docsSurfaceJsonSha256(source.toJson()),
      'readEventValueSha256': docsSurfaceJsonSha256(source.readEvent),
      'bodyCaseValueSha256': bodyCaseValueSha256,
      'declaredProfile': profile.toJson(),
      'consumed': consumed,
      'checkpoint': checkpoint,
      'sourceAuthenticated': false,
      'sharedCaseAuthenticated': false,
      'pairEligible': false,
      'sharedFrameProved': false,
      'constraintCorrespondenceProved': false,
      'textScaleEquivalenceProved': false,
      'cropCorrespondenceProved': false,
      'wholePaintExtentProved': false,
    });
  }

  /// Validates historical data; this does not recreate a live host receipt.
  factory DocsNormalCaptureContextReceipt.fromJson(
    Object? value, {
    required DocsNormalCaptureProfile profile,
    required DocsSurfaceCaptureRequest request,
    required DocsSurfaceCaptureRecord sourceRecord,
    required String bodyCaseValueSha256,
    required String platform,
  }) {
    final raw = _object(value);
    if (raw['schemaVersion'] is! int || raw['schemaVersion'] != 1) {
      throw const FormatException('Unknown normal context receipt version.');
    }
    final result = DocsNormalCaptureContextReceipt(
      profile: profile,
      request: request,
      sourceRecord: sourceRecord,
      bodyCaseValueSha256: bodyCaseValueSha256,
      platform: platform,
      consumed: _object(raw['consumed']),
      checkpoint: _object(raw['checkpoint']),
    );
    if (docsSurfaceJsonSha256(raw) !=
        docsSurfaceJsonSha256(result.toJson())) {
      throw const FormatException('Normal context receipt binding changed.');
    }
    return _HistoricalNormalContextReceipt(result);
  }

  DocsNormalCaptureContextReceipt._historical(
    DocsNormalCaptureContextReceipt checked,
  ) : _request = checked._request,
      _sourceRecord = checked._sourceRecord,
      _bodyCaseValueSha256 = checked._bodyCaseValueSha256 {
    _json = checked._json;
  }

  final DocsSurfaceCaptureRequest _request;
  final DocsSurfaceCaptureRecord _sourceRecord;
  final String _bodyCaseValueSha256;
  late final Map<String, Object?> _json;

  /// Serialized equality cannot replace these retained acquisition identities.
  void requireFor({
    required DocsSurfaceCaptureRequest request,
    required DocsSurfaceCaptureRecord sourceRecord,
    required String bodyCaseValueSha256,
  }) {
    if (!identical(request, _request) ||
        !identical(sourceRecord, _sourceRecord) ||
        bodyCaseValueSha256 != _bodyCaseValueSha256) {
      throw StateError('DOCS_NORMAL_CONTEXT_FOREIGN_ACQUISITION');
    }
  }

  Map<String, Object?> toJson() => _object(jsonDecode(jsonEncode(_json)));
}

/// Only the decoder can create this origin; it never authorizes a live audit.
final class _HistoricalNormalContextReceipt
    extends DocsNormalCaptureContextReceipt {
  _HistoricalNormalContextReceipt(super.checked) : super._historical();

  @override
  void requireFor({
    required DocsSurfaceCaptureRequest request,
    required DocsSurfaceCaptureRecord sourceRecord,
    required String bodyCaseValueSha256,
  }) {
    throw StateError('DOCS_NORMAL_CONTEXT_HISTORICAL_RECEIPT');
  }
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map<Object?, Object?> || value.keys.any((k) => k is! String)) {
    throw const FormatException('Normal context object required.');
  }
  return Map<String, Object?>.from(value);
}

void _closed(Map<String, Object?> value, Set<String> keys) {
  if (value.length != keys.length || !value.keys.toSet().containsAll(keys)) {
    throw const FormatException('Unknown or missing normal context fields.');
  }
}

Map<String, Object?> _freeze(Map<String, Object?> value) {
  docsSurfaceJsonSha256(value);
  Object? freeze(Object? item) => switch (item) {
    Map<Object?, Object?> map => Map<String, Object?>.unmodifiable(
      _object(map).map((key, value) => MapEntry(key, freeze(value))),
    ),
    List<Object?> list => List<Object?>.unmodifiable(list.map(freeze)),
    _ => item,
  };
  return freeze(value)! as Map<String, Object?>;
}
