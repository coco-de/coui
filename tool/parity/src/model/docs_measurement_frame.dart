import 'dart:convert';

import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';

import 'capture_surface.dart';
import 'docs_surface_capture_request.dart';
import 'docs_surface_observation.dart';
import 'matrix_entry.dart';
import 'property_field.dart';

/// Input provenance, not a file read, producer proof, or mounted-owner receipt.
final class DocsMeasurementSource {
  DocsMeasurementSource({
    required this.repoPath,
    required this.sha256,
    required this.symbol,
  }) {
    _text(repoPath);
    _text(symbol);
    _hash(sha256);
    if (repoPath.startsWith('/') ||
        repoPath.contains(r'\') ||
        repoPath.split('/').any((p) => p.isEmpty || p == '.' || p == '..')) {
      throw const FormatException(
        'Expected a portable repository-relative path.',
      );
    }
  }

  factory DocsMeasurementSource.fromJson(Object? value) {
    final v = _map(value);
    _keys(v, {'repoPath', 'sha256', 'symbol'});
    return DocsMeasurementSource(
      repoPath: _text(v['repoPath']),
      sha256: _hash(v['sha256']),
      symbol: _text(v['symbol']),
    );
  }

  final String repoPath;
  final String sha256;
  final String symbol;
  Map<String, Object?> toJson() => {
    'repoPath': repoPath,
    'sha256': sha256,
    'symbol': symbol,
  };
}

/// The ordinary per-platform environment is retained.
/// It is not synthesized from pixels.
final class DocsMeasurementPlatformInputs {
  DocsMeasurementPlatformInputs({
    required this.selectionFactory,
    required this.themeOrigin,
    required this.localeOrigin,
    required this.surfaceStyleOrigin,
    required this.backdropResolver,
  });

  factory DocsMeasurementPlatformInputs.fromJson(Object? value) {
    final v = _map(value);
    _keys(v, {
      'selectionFactory',
      'themeOrigin',
      'localeOrigin',
      'surfaceStyleOrigin',
      'backdropResolver',
    });
    return DocsMeasurementPlatformInputs(
      selectionFactory: DocsMeasurementSource.fromJson(v['selectionFactory']),
      themeOrigin: DocsMeasurementSource.fromJson(v['themeOrigin']),
      localeOrigin: DocsMeasurementSource.fromJson(v['localeOrigin']),
      surfaceStyleOrigin: DocsMeasurementSource.fromJson(
        v['surfaceStyleOrigin'],
      ),
      backdropResolver: DocsMeasurementSource.fromJson(v['backdropResolver']),
    );
  }

  final DocsMeasurementSource selectionFactory;
  final DocsMeasurementSource themeOrigin;
  final DocsMeasurementSource localeOrigin;
  final DocsMeasurementSource surfaceStyleOrigin;
  final DocsMeasurementSource backdropResolver;
  Map<String, Object?> toJson() => {
    'selectionFactory': selectionFactory.toJson(),
    'themeOrigin': themeOrigin.toJson(),
    'localeOrigin': localeOrigin.toJson(),
    'surfaceStyleOrigin': surfaceStyleOrigin.toJson(),
    'backdropResolver': backdropResolver.toJson(),
  };
}

/// A NEW authored tool environment. It is not the legacy docs-stage quantity.
final class DocsMeasurementFrameRecipe {
  DocsMeasurementFrameRecipe.closedV1({
    required this.widthContractSource,
    required this.framePolicySource,
    required this.backdropTokenSource,
    required Map<String, DocsMeasurementPlatformInputs> platformInputs,
  }) : platformInputs = Map.unmodifiable(platformInputs) {
    _keys(this.platformInputs, {'flutter', 'web'});
    if (kCaptureAvailableWidthPx != 800) {
      throw const FormatException('The reviewed v1 width contract changed.');
    }
  }

  factory DocsMeasurementFrameRecipe.fromJson(Object? value) {
    final v = _map(value);
    if (v['schemaVersion'] is! int ||
        v['schemaVersion'] != 1 ||
        v['recipeVersion'] is! int ||
        v['recipeVersion'] != 1) {
      throw const FormatException('Unknown frame recipe version.');
    }
    final inputs = _map(v['platformInputs']);
    final result = DocsMeasurementFrameRecipe.closedV1(
      widthContractSource: DocsMeasurementSource.fromJson(
        v['widthContractSource'],
      ),
      framePolicySource: DocsMeasurementSource.fromJson(v['framePolicySource']),
      backdropTokenSource: DocsMeasurementSource.fromJson(
        v['backdropTokenSource'],
      ),
      platformInputs: {
        for (final e in inputs.entries)
          e.key: DocsMeasurementPlatformInputs.fromJson(e.value),
      },
    );
    _same(v, result.toJson(), 'Changed or unknown frame recipe.');
    return result;
  }

  static const quantity = 'docs-props-measurement-frame-v1';
  final DocsMeasurementSource widthContractSource;
  final DocsMeasurementSource framePolicySource;
  final DocsMeasurementSource backdropTokenSource;
  final Map<String, DocsMeasurementPlatformInputs> platformInputs;

  /// Declared inputs only. Resolved backdrop RGBA is a later observed fact.
  Map<String, Object?> get policy => {
    'logicalWidth': kCaptureAvailableWidthPx,
    'minimumNaturalHeight': 200,
    'heightPolicy': 'natural-height-with-declared-minimum',
    'alignment': 'center',
    'ownPadding': [0, 0, 0, 0],
    'ownBorder': [0, 0, 0, 0],
    'overflowClip': false,
    'backdrop': {
      'policy': 'ordinary-current-theme-semantic',
      'semanticRole': 'surfaceContainer',
    },
    'viewportPolicy': 'validate-original-capture-contract-without-repin',
    'localePolicy': 'retain-ordinary-platform-locale',
    'rasterAndSettlePolicy': 'retain-original-platform-procedure',
  };

  String get sha256 => docsSurfaceJsonSha256(toJson());
  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'quantityId': quantity,
    'recipeVersion': 1,
    'policy': policy,
    'widthContractSource': widthContractSource.toJson(),
    'framePolicySource': framePolicySource.toJson(),
    'backdropTokenSource': backdropTokenSource.toJson(),
    'platformInputs': {
      for (final e in platformInputs.entries) e.key: e.value.toJson(),
    },
    'sourceAuthenticated': false,
    'sharedFrameProved': false,
  };
}

/// Every original request stays in order.
/// This includes scenes the fixture cannot mount.
final class DocsMeasurementFrameBook {
  factory DocsMeasurementFrameBook({
    required DocsSurfaceCaptureBook originalBook,
    required Iterable<MatrixEntry> originalEntries,
    required String actualManifestSha256,
    required Map<String, DocsScene> scenesByVariant,
    required DocsMeasurementFrameRecipe recipe,
  }) {
    final original = DocsSurfaceCaptureBook.fromJson(originalBook.toJson())
      ..requireEntries(
        originalEntries,
        actualManifestSha256: actualManifestSha256,
      );
    final variants = original.requests
        .map((r) => r.descriptor['variant'])
        .toSet();
    if (scenesByVariant.length != variants.length ||
        !variants.containsAll(scenesByVariant.keys)) {
      throw const FormatException(
        'Resolved scenes must cover the exact original variants.',
      );
    }
    final cases = <DocsMeasurementFrameCase>[];
    for (final request in original.requests) {
      final fields = <String>{};
      for (final p in request.descriptor['probes']! as List) {
        fields.addAll((_map(p)['fields']! as List).cast<String>());
      }
      if (fields.length != PropertyField.values.length ||
          !fields.containsAll(PropertyField.values.map((f) => f.name))) {
        throw const FormatException(
          'The original descriptor must retain all17 fields.',
        );
      }
      cases.add(
        DocsMeasurementFrameCase._(
          request,
          scenesByVariant[request.descriptor['variant']]!,
          recipe,
        ),
      );
    }
    return DocsMeasurementFrameBook._(
      original,
      recipe,
      List.unmodifiable(cases),
    );
  }

  factory DocsMeasurementFrameBook.fromJson(Object? value) {
    final v = _map(value);
    if (v['schemaVersion'] is! int || v['schemaVersion'] != 1) {
      throw const FormatException('Unknown frame book version.');
    }
    final original = DocsSurfaceCaptureBook.fromJson(v['originalRequestBook']);
    final rawCases = v['cases'];
    if (rawCases is! List || rawCases.length != original.requests.length) {
      throw const FormatException('Missing original measurement cases.');
    }
    final scenes = <String, DocsScene>{};
    for (var i = 0; i < rawCases.length; i++) {
      final c = _map(rawCases[i]);
      final request = original.requests[i];
      if (c['key'] != request.key) {
        throw const FormatException('Original case order changed.');
      }
      final scene = DocsScene.fromJson(_map(c['originalScene']));
      final previous = scenes[scene.reference];
      if (previous != null) {
        _same(
          previous.toJson(),
          scene.toJson(),
          'Conflicting original scene inputs.',
        );
      }
      scenes[scene.reference] = scene;
    }
    final result = DocsMeasurementFrameBook(
      originalBook: original,
      originalEntries: original.requests.map(
        (r) => MatrixEntry.fromJson(r.descriptor),
      ),
      actualManifestSha256: original.manifestSha256,
      scenesByVariant: scenes,
      recipe: DocsMeasurementFrameRecipe.fromJson(v['recipe']),
    );
    _same(
      v,
      result.toJson(),
      'Changed, omitted or forged measurement-book input.',
    );
    return result;
  }

  DocsMeasurementFrameBook._(this.originalBook, this.recipe, this.cases);
  final DocsSurfaceCaptureBook originalBook;
  final DocsMeasurementFrameRecipe recipe;
  final List<DocsMeasurementFrameCase> cases;

  void requireOriginal({
    required Iterable<MatrixEntry> entries,
    required String actualManifestSha256,
  }) {
    originalBook.requireEntries(
      entries,
      actualManifestSha256: actualManifestSha256,
    );
  }

  DocsMeasurementFrameCase caseFor(MatrixEntry entry) {
    final found = cases.where((c) => c.key == entry.key).toList();
    if (found.length != 1) {
      throw const FormatException('Unknown original case.');
    }
    found.single.originalRequest.requireEntry(entry);
    return found.single;
  }

  /// Frame read and later capture/PNG failure are separate dimensions.
  List<DocsMeasurementFrameRow> completeRows({
    required String platform,
    required Map<String, DocsMeasurementFrameRow> rows,
    required Map<String, String> captureFailures,
  }) {
    _platform(platform);
    final keys = cases.map((c) => c.key).toSet();
    if (!keys.containsAll(rows.keys) ||
        !keys.containsAll(captureFailures.keys)) {
      throw const FormatException('Foreign frame ledger key.');
    }
    return List.unmodifiable([
      for (final c in cases)
        (rows.containsKey(c.key)
                ? DocsMeasurementFrameRow.fromJson(
                    rows[c.key]!.toJson(),
                    frameCase: c,
                    expectedPlatform: platform,
                  )
                : c.unread(
                    platform: platform,
                    status: captureFailures.containsKey(c.key)
                        ? DocsMeasurementFrameReadStatus.notCompleted
                        : DocsMeasurementFrameReadStatus.unattempted,
                    reason:
                        captureFailures[c.key] ??
                        'Original row was not attempted.',
                  ))
            ._withCaptureFailure(captureFailures[c.key]),
    ]);
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'docs-measurement-frame-book',
    'originalRequestBook': originalBook.toJson(),
    'originalRequestBookValueSha256': docsSurfaceJsonSha256(
      originalBook.toJson(),
    ),
    'recipe': recipe.toJson(),
    'cases': cases.map((c) => c.toJson()).toList(),
    'sourceAuthenticated': false,
    'pairEligible': false,
  };
}

final class DocsMeasurementFrameCase {
  DocsMeasurementFrameCase._(
    this.originalRequest,
    DocsScene originalScene,
    this.recipe,
  ) : _scene = _freezeMap(originalScene.toJson()) {
    requireScene(originalScene);
  }

  final DocsSurfaceCaptureRequest originalRequest;
  final DocsMeasurementFrameRecipe recipe;
  final Map<String, Object?> _scene;
  String get key => originalRequest.key;
  bool get supportsFrame =>
      _scene['tag'] == 'Playground' &&
      (_scene['selections']! as List).length == 1 &&
      _map((_scene['selections']! as List).single)['kind'] ==
          PreviewSelectionKind.props.name;
  String? get unsupportedReason => supportsFrame
      ? null
      : 'No singleton original Playground props return exists '
            'for this frame recipe.';

  void requireScene(DocsScene actual) {
    if (actual.reference != originalRequest.descriptor['variant'] ||
        docsSurfaceBytesSha256(utf8.encode(actual.identity)) !=
            originalRequest.identity.toJson()['sceneValueSha256']) {
      throw const FormatException('Original resolved scene/selection changed.');
    }
    _same(_scene, actual.toJson(), 'Original scene source inputs changed.');
    if (actual.tag == 'Playground' &&
        actual.selections.length == 1 &&
        actual.selections.single.kind == PreviewSelectionKind.props) {
      _text(actual.selections.single.component);
    }
  }

  Map<String, Object?> get _inputs => {
    'quantityId': DocsMeasurementFrameRecipe.quantity,
    'recipeVersion': 1,
    'recipeValueSha256': recipe.sha256,
    'originalRequestValueSha256': originalRequest.sha256,
    'originalScene': _scene,
  };
  String get caseSha256 => docsSurfaceJsonSha256(_inputs);
  String get caseId => 'docs-measurement-frame-v1:$caseSha256';

  DocsMeasurementFrameRow unread({
    required String platform,
    required DocsMeasurementFrameReadStatus status,
    required String reason,
  }) {
    if (status == DocsMeasurementFrameReadStatus.read ||
        (status == DocsMeasurementFrameReadStatus.unsupported &&
            supportsFrame)) {
      throw const FormatException('Frame support/read status is inconsistent.');
    }
    return DocsMeasurementFrameRow._(
      this,
      _platform(platform),
      status,
      null,
      _text(reason),
      DocsMeasurementFramePngStatus.notAttempted,
      null,
      null,
      null,
    );
  }

  /// Called only after a genuine synchronous frame/seat/return fact read.
  /// The caller guards real mounted edges; this pure model authenticates none.
  DocsMeasurementFrameRow read({
    required String platform,
    required Map<String, Object?> policyReadback,
    required Map<String, Object?> frameFacts,
    required Map<String, Object?> seatFacts,
    required Map<String, Object?> factoryReturnFacts,
    required Map<String, Object?> checkpoint,
  }) {
    if (!supportsFrame) {
      throw const FormatException('Unsupported original frame case.');
    }
    _same(
      policyReadback,
      recipe.policy,
      'Actual frame policy differs from predeclared case.',
    );
    for (final facts in [
      frameFacts,
      seatFacts,
      factoryReturnFacts,
      checkpoint,
    ]) {
      if (facts.isEmpty) {
        throw const FormatException('A frame read needs actual facts.');
      }
      _rejectProofClaims(facts);
    }
    final event = _freezeMap({
      'schemaVersion': 1,
      'kind': 'docs-measurement-frame-read-event',
      'key': key,
      'platform': _platform(platform),
      'caseId': caseId,
      'caseValueSha256': caseSha256,
      'recipeValueSha256': recipe.sha256,
      'originalRequestValueSha256': originalRequest.sha256,
      'policyReadback': policyReadback,
      'frameFacts': frameFacts,
      'seatFacts': seatFacts,
      'factoryReturnFacts': factoryReturnFacts,
      'checkpoint': checkpoint,
    });
    return DocsMeasurementFrameRow._(
      this,
      platform,
      DocsMeasurementFrameReadStatus.read,
      event,
      null,
      DocsMeasurementFramePngStatus.notAttempted,
      null,
      null,
      null,
    );
  }

  Map<String, Object?> toJson() => {
    'key': key,
    'caseId': caseId,
    'caseValueSha256': caseSha256,
    'originalRequestValueSha256': originalRequest.sha256,
    'originalDescriptor': originalRequest.descriptor,
    'originalScene': _copyMap(_scene),
    'supportsFrame': supportsFrame,
    'unsupportedReason': unsupportedReason,
    'sourceAuthenticated': false,
    'sharedFrameProved': false,
  };
}

/// These are NEW frame facts, never legacy v1 source/scalar-read statuses.
enum DocsMeasurementFrameReadStatus {
  unattempted,
  unsupported,
  notCompleted,
  read,
}

enum DocsMeasurementFramePngStatus { notAttempted, written, failed }

final class DocsMeasurementFrameRow {
  DocsMeasurementFrameRow._(
    this.frameCase,
    this.platform,
    this.frameReadStatus,
    this.frameReadEvent,
    this.reason,
    this.framePngStatus,
    this.pngReason,
    this.captureFailure,
    this.framePngArtifact,
  );
  factory DocsMeasurementFrameRow.fromJson(
    Object? value, {
    required DocsMeasurementFrameCase frameCase,
    required String expectedPlatform,
  }) {
    final v = _map(value);
    if (v['schemaVersion'] is! int || v['schemaVersion'] != 1) {
      throw const FormatException('Unknown frame row version.');
    }
    final status = DocsMeasurementFrameReadStatus.values.singleWhere(
      (s) => s.name == v['frameReadStatus'],
      orElse: () => throw const FormatException('Unknown frame read status.'),
    );
    DocsMeasurementFrameRow row;
    if (status == DocsMeasurementFrameReadStatus.read) {
      final event = _map(v['frameReadEvent']);
      row = frameCase.read(
        platform: expectedPlatform,
        policyReadback: _map(event['policyReadback']),
        frameFacts: _map(event['frameFacts']),
        seatFacts: _map(event['seatFacts']),
        factoryReturnFacts: _map(event['factoryReturnFacts']),
        checkpoint: _map(event['checkpoint']),
      );
    } else {
      row = frameCase.unread(
        platform: expectedPlatform,
        status: status,
        reason: _text(v['reason']),
      );
    }
    final png = DocsMeasurementFramePngStatus.values.singleWhere(
      (s) => s.name == v['framePngStatus'],
      orElse: () => throw const FormatException('Unknown frame PNG status.'),
    );
    row = row
        .withPngOutcome(
          status: png,
          reason: v['pngReason'] == null ? null : _text(v['pngReason']),
          artifact: v['framePngArtifact'] == null
              ? null
              : _map(v['framePngArtifact']),
        )
        ._withCaptureFailure(
          v['captureFailure'] == null ? null : _text(v['captureFailure']),
        );
    _same(v, row.toJson(), 'Changed/forged frame row or event reference.');
    return row;
  }

  final DocsMeasurementFrameCase frameCase;
  final String platform;
  final DocsMeasurementFrameReadStatus frameReadStatus;
  final Map<String, Object?>? frameReadEvent;
  final String? reason;
  final DocsMeasurementFramePngStatus framePngStatus;
  final String? pngReason;
  final String? captureFailure;
  final Map<String, Object?>? framePngArtifact;

  DocsMeasurementFrameRow withPngOutcome({
    required DocsMeasurementFramePngStatus status,
    required String? reason,
    Map<String, Object?>? artifact,
  }) {
    if ((status == DocsMeasurementFramePngStatus.written &&
            frameReadStatus != DocsMeasurementFrameReadStatus.read) ||
        (status == DocsMeasurementFramePngStatus.failed && reason == null) ||
        (status != DocsMeasurementFramePngStatus.failed && reason != null)) {
      throw const FormatException(
        'PNG progress contradicts actual frame read.',
      );
    }
    if ((status == DocsMeasurementFramePngStatus.written) !=
        (artifact != null)) {
      throw const FormatException(
        'Written frame PNG requires actual artifact metadata.',
      );
    }
    if (reason != null) _text(reason);
    final checked = artifact == null ? null : _pngArtifact(artifact);
    return DocsMeasurementFrameRow._(
      frameCase,
      platform,
      frameReadStatus,
      frameReadEvent,
      this.reason,
      status,
      reason,
      captureFailure,
      checked,
    );
  }

  DocsMeasurementFrameRow _withCaptureFailure(String? failure) {
    if (failure != null) _text(failure);
    return DocsMeasurementFrameRow._(
      frameCase,
      platform,
      frameReadStatus,
      frameReadEvent,
      reason,
      framePngStatus,
      pngReason,
      failure ?? captureFailure,
      framePngArtifact,
    );
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': 1,
    'kind': 'docs-measurement-frame-row',
    'key': frameCase.key,
    'platform': platform,
    'quantityId': DocsMeasurementFrameRecipe.quantity,
    'caseId': frameCase.caseId,
    'caseValueSha256': frameCase.caseSha256,
    'originalRequestValueSha256': frameCase.originalRequest.sha256,
    'frameReadStatus': frameReadStatus.name,
    'frameReadEvent': frameReadEvent == null ? null : _copyMap(frameReadEvent!),
    'frameReadEventValueSha256': frameReadEvent == null
        ? null
        : docsSurfaceJsonSha256(frameReadEvent),
    'reason': reason,
    'framePngStatus': framePngStatus.name,
    'pngReason': pngReason,
    'captureFailure': captureFailure,
    'framePngArtifact': framePngArtifact == null
        ? null
        : _copyMap(framePngArtifact!),
    'componentFields': [
      for (final f in PropertyField.values)
        DocsUnprovedField(
          f,
          'Frame-only quantity does not read selected-component channels.',
        ).toJson(),
    ],
    'sourceAuthenticated': false,
    'pairEligible': false,
    'sharedFrameProved': false,
    'wholePaintExtentProved': false,
    'cropCorrespondenceProved': false,
    'frameId': null,
    'sourceProofId': null,
    'pngBoundaryMeaning':
        'finite-authored-frame-boundary; exterior-paint-completeness-unproved',
  };
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map || value.keys.any((k) => k is! String)) {
    throw const FormatException('Expected string-keyed JSON object.');
  }
  return Map<String, Object?>.from(value);
}

void _keys(Map<Object?, Object?> value, Set<String> expected) {
  if (value.length != expected.length || !expected.containsAll(value.keys)) {
    throw const FormatException('Unexpected object keys.');
  }
}

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Expected a nonempty declaration/reason.');
  }
  return value;
}

String _hash(Object? value) {
  final text = _text(value);
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(text)) {
    throw const FormatException('Expected SHA256.');
  }
  return text;
}

String _platform(String value) {
  if (value != 'flutter' && value != 'web') {
    throw const FormatException('Unknown frame platform.');
  }
  return value;
}

void _same(Object? a, Object? b, String reason) {
  if (docsSurfaceJsonSha256(a) != docsSurfaceJsonSha256(b)) {
    throw FormatException(reason);
  }
}

Map<String, Object?> _freezeMap(Map<String, Object?> value) {
  docsSurfaceJsonSha256(value); // Same reviewed VM/JS exact-number wire domain.
  Object? freeze(Object? v) {
    if (v is Map) {
      return Map<String, Object?>.unmodifiable(
        _map(v).map((k, v) => MapEntry(k, freeze(v))),
      );
    }
    if (v is List) return List<Object?>.unmodifiable(v.map(freeze));
    return v;
  }

  return freeze(value)! as Map<String, Object?>;
}

Map<String, Object?> _copyMap(Map<String, Object?> value) =>
    _map(jsonDecode(jsonEncode(value)));
void _rejectProofClaims(Object? value) {
  const reserved = {
    'sourceAuthenticated',
    'pairEligible',
    'sharedFrameProved',
    'wholePaintExtentProved',
    'cropCorrespondenceProved',
    'frameId',
    'sourceProofId',
    'proofId',
    'sourceReadStatus',
    'readEvent',
  };
  if (value is Map) {
    final object = _map(value);
    if (object.keys.any(reserved.contains)) {
      throw const FormatException(
        'Frame facts cannot contain legacy/proof claims.',
      );
    }
    object.values.forEach(_rejectProofClaims);
  } else if (value is List) {
    value.forEach(_rejectProofClaims);
  }
}

Map<String, Object?> _pngArtifact(Map<String, Object?> value) {
  _keys(value, {
    'relativePath',
    'sha256',
    'bytes',
    'pixelWidth',
    'pixelHeight',
  });
  final path = _text(value['relativePath']);
  if (path.startsWith('/') ||
      path.contains(r'\') ||
      path.split('/').any((p) => p.isEmpty || p == '.' || p == '..')) {
    throw const FormatException('Expected a relative frame PNG artifact path.');
  }
  _hash(value['sha256']);
  for (final key in ['bytes', 'pixelWidth', 'pixelHeight']) {
    final number = value[key];
    if (number is! int || number <= 0 || number > 9007199254740991) {
      throw const FormatException(
        'Expected positive exact PNG artifact metadata.',
      );
    }
  }
  return _freezeMap(value);
}
