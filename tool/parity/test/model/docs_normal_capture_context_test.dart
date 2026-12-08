import 'package:test/test.dart';

import '../../capture_docs_variant_row_surface.dart'
    show parseDocsVariantRowSurfaceArguments;
import '../../docs_surface_request.dart' show parseDocsSurfaceRequestArguments;
import '../../src/model/docs_normal_capture_context.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/property_field.dart';
import '../fixtures/docs_surface_capture_fixture.dart';

// Synthetic codec/link controls only; no mounted context or proof is supplied.
DocsSurfaceCaptureRequest _request({Map<String, Object?>? parameters}) {
  final original = syntheticCaptureRequest();
  const profile = DocsNormalCaptureProfile.originalVariantRowV1;
  final context = profile.contextFor(original.context);
  return DocsSurfaceCaptureRequest(
    captureId: original.captureId,
    descriptor: original.descriptor,
    identity: original.identity,
    context: parameters == null
        ? context
        : DocsSurfaceContext.fromJson({
            ...context.toJson(),
            'constraintParameters': parameters,
          }),
    dependencies: original.dependencies,
  );
}

DocsSurfaceCaptureRecord _source(DocsSurfaceCaptureRequest request) =>
    request.sampled(
      platform: 'web',
      values: {},
      unproved: {for (final field in PropertyField.values) field: 'unit only'},
      raw: {'synthetic': true},
      ownerEvidence: {'synthetic': true},
      actualPhase: 'synthetic-model-only',
    );

Map<String, Object?> _consumed() => {
  'host': {'synthetic': true},
  'view': {'synthetic': true},
  'stage': {'synthetic': true},
  'roles': {'synthetic': true},
  'locale': {'actualTag': null},
  'direction': {'synthetic': true},
  'textScaling': {'declaredScaler': null},
};

DocsNormalCaptureContextReceipt _receipt(
  DocsSurfaceCaptureRequest request,
  DocsSurfaceCaptureRecord source, {
  Map<String, Object?>? consumed,
  Map<String, Object?>? checkpoint,
}) => DocsNormalCaptureContextReceipt(
  profile: DocsNormalCaptureProfile.originalVariantRowV1,
  request: request,
  sourceRecord: source,
  bodyCaseValueSha256: 'c' * 64,
  platform: 'web',
  consumed: consumed ?? _consumed(),
  checkpoint: checkpoint ?? {'frameId': null, 'sourceProofId': null},
);

void main() {
  test('explicit profile flag preserves all original arguments in order', () {
    final selected = parseDocsNormalCaptureArguments([
      '--out=/owned/new',
      '--context-profile=${DocsNormalCaptureProfile.profileName}',
      '--manifest=/owned/original',
    ]);
    expect(selected.profile.logicalWidth, 800);
    expect(selected.profile.logicalHeight, 1200);
    expect(selected.profile.devicePixelRatio, 1);
    expect(selected.arguments, [
      '--out=/owned/new',
      '--manifest=/owned/original',
    ]);
    expect(() => selected.arguments.add('foreign'), throwsUnsupportedError);
  });

  test('profile is never implicit, duplicated or an unknown name', () {
    for (final args in <List<String>>[
      [],
      ['--context-profile=foreign'],
      [
        '--context-profile=${DocsNormalCaptureProfile.profileName}',
        '--context-profile=${DocsNormalCaptureProfile.profileName}',
      ],
    ]) {
      expect(
        () => parseDocsNormalCaptureArguments(args),
        throwsFormatException,
      );
    }
  });

  test('old strict author and eleven-flag parser reject profile extras', () {
    const profile = '--context-profile=original-normal-variant-row-v1';
    final author = [
      '--manifest=/original',
      '--manifest-sha256=hash',
      '--capture-id=unit',
      '--source-head=head',
      '--source-tree=tree',
      '--out=/new',
    ];
    final producer = [
      '--manifest=/original',
      '--manifest-sha256=hash',
      '--body-book=/book',
      '--body-book-sha256=hash',
      '--source-head=head',
      '--source-tree=tree',
      '--out=/new',
      '--work=/work',
      '--compiler-out=/compiler',
      '--space=1',
      '--page=p1',
    ];
    expect(parseDocsSurfaceRequestArguments(author), hasLength(6));
    expect(parseDocsVariantRowSurfaceArguments(producer), hasLength(11));
    expect(
      () => parseDocsSurfaceRequestArguments([...author, profile]),
      throwsArgumentError,
    );
    expect(
      () => parseDocsVariantRowSurfaceArguments([...producer, profile]),
      throwsArgumentError,
    );
  });

  test('profile retains descriptor intent and rejects old unpaired input', () {
    final old = syntheticCaptureRequest();
    final request = _request();
    expect(request.descriptor, old.descriptor);
    expect(request.identity.toJson(), old.identity.toJson());
    expect(request.dependencies, old.dependencies);
    expect(DocsNormalCaptureProfile.fromRequest(request).localeTag, 'en-US');
    expect(
      () => DocsNormalCaptureProfile.fromRequest(old),
      throwsFormatException,
    );
  });

  test('closed profile rejects fractional version and integer dimensions', () {
    const profile = DocsNormalCaptureProfile.originalVariantRowV1;
    expect(
      () => DocsNormalCaptureProfile.fromRequest(
        _request(parameters: {...profile.toJson(), 'schemaVersion': 1.0}),
      ),
      throwsFormatException,
    );
    expect(
      () => DocsNormalCaptureProfile.fromRequest(
        _request(
          parameters: {
            ...profile.toJson(),
            'view': {
              'logicalWidth': 800.0,
              'logicalHeight': 1200,
              'devicePixelRatio': 1,
            },
          },
        ),
      ),
      throwsFormatException,
    );
    expect(
      () => DocsNormalCaptureProfile.fromRequest(
        _request(parameters: {...profile.toJson(), 'unexpected': true}),
      ),
      throwsFormatException,
    );
  });

  test('receipt preserves actual nullable facts and false proof gates', () {
    final request = _request();
    final source = _source(request);
    final raw = _receipt(request, source).toJson();
    expect((raw['consumed']! as Map)['locale'], {'actualTag': null});
    for (final name in [
      'sourceAuthenticated',
      'sharedCaseAuthenticated',
      'pairEligible',
      'sharedFrameProved',
      'constraintCorrespondenceProved',
      'textScaleEquivalenceProved',
      'cropCorrespondenceProved',
      'wholePaintExtentProved',
    ]) {
      expect(raw[name], false);
    }
    expect(source.observation.fields, hasLength(17));
    expect(source.observation.localEvidence.frameId, isNull);
    expect(source.observation.localEvidence.sourceProofId, isNull);
  });

  test(
    'receipt requires the retained request and source, not equal copies',
    () {
      final request = _request();
      final source = _source(request);
      final receipt = _receipt(request, source);
      void require(DocsSurfaceCaptureRequest r, DocsSurfaceCaptureRecord s) =>
          receipt.requireFor(
            request: r,
            sourceRecord: s,
            bodyCaseValueSha256: 'c' * 64,
          );
      require(request, source);
      expect(
        () => require(
          DocsSurfaceCaptureRequest.fromJson(request.toJson()),
          source,
        ),
        throwsStateError,
      );
      expect(
        () => require(
          request,
          DocsSurfaceCaptureRecord.fromJson(source.toJson(), request: request),
        ),
        throwsStateError,
      );
    },
  );

  test('receipt makes defensive copies and refuses promoted local IDs', () {
    final request = _request();
    final source = _source(request);
    final consumed = _consumed();
    final receipt = _receipt(request, source, consumed: consumed);
    consumed['locale'] = {'actualTag': 'foreign'};
    final copy = receipt.toJson();
    (copy['consumed']! as Map)['locale'] = {'actualTag': 'foreign'};
    expect(
      (receipt.toJson()['consumed']! as Map)['locale'],
      {'actualTag': null},
    );
    expect(
      () => _receipt(
        request,
        source,
        checkpoint: {'frameId': 'invented', 'sourceProofId': null},
      ),
      throwsFormatException,
    );
  });

  test('historical codec rejects changed source links and proof claims', () {
    final request = _request();
    final source = _source(request);
    final receipt = _receipt(request, source);
    DocsNormalCaptureContextReceipt decode(Map<String, Object?> raw) =>
        DocsNormalCaptureContextReceipt.fromJson(
          raw,
          profile: DocsNormalCaptureProfile.originalVariantRowV1,
          request: request,
          sourceRecord: source,
          bodyCaseValueSha256: 'c' * 64,
          platform: 'web',
        );
    final historical = decode(receipt.toJson());
    expect(historical.toJson(), receipt.toJson());
    expect(
      () => historical.requireFor(
        request: request,
        sourceRecord: source,
        bodyCaseValueSha256: 'c' * 64,
      ),
      throwsStateError,
    );
    for (final replacement in <Map<String, Object?>>[
      {'schemaVersion': 1.0},
      {'sourceRecordValueSha256': 'd' * 64},
      {'sourceAuthenticated': true},
      {'unexpected': true},
    ]) {
      expect(
        () => decode({...receipt.toJson(), ...replacement}),
        throwsFormatException,
      );
    }
  });
}
