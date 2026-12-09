@TestOn('browser')
library;

import 'dart:convert';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/docs_source_origin_projection.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_variant_row_body.dart';
import '../../src/model/property_field.dart';
import 'fixtures/docs_source_origin_proof_controls.dart';

void main() {
  testClient('actual accepted original fields have a same-session origin query', (
    _,
  ) async {
    final control = DocsSourceOriginProofControl.acquire();
    addTearDown(control.closeIfNeeded);
    final opened = await control.open();
    expect(opened['factoryCalls'], 0);
    expect(opened['state'], 'open');
    final raw = await control.start();
    expect(raw['state'], 'pending');
    final sourceLiteral = raw['sourceLiteral']! as String;
    final source = (jsonDecode(sourceLiteral) as Map).cast<String, Object?>();
    final accepted = await control.accept();
    expect(accepted['state'], 'accepted');
    expect(accepted['factoryCalls'], 1);
    final history = accepted['history'];
    final carrier = web.document.getElementById(
      '__COUI_DOCS_LIVE_SOURCE_INPUT_V1__',
    )!;
    final head = (jsonDecode(carrier.textContent!) as Map)
        .cast<String, Object?>();
    final book = DocsVariantRowBodyBook.fromJson(
      jsonDecode(head['bodyBookLiteral']! as String),
    );
    final request = book.cases[control.slot].originalRequest;

    // This is an in-browser origin-positive. External store/close qualification
    // belongs to the real Root worker, not a browser test's local data map.
    final proofData = await control.query();
    final proof = DocsSourceOriginProjection.fromJson(proofData);
    expect(proof.runId, control.runId);
    expect(proof.originalKey, control.key);
    expect(proof.slot, control.slot);
    expect(proof.requestSha256, request.sha256);
    expect(proof.sourceSha256, docsSurfaceJsonSha256(source));
    expect(proof.fields, hasLength(17));
    expect(
      proof.fields[PropertyField.fontFamily.index].rejectionReason,
      isNull,
    );
    expect(
      proof.fields[PropertyField.borderColor.index].rejectionReason,
      isNull,
    );
    expect(
      proof.fields[PropertyField.borderColor.index].dependencies,
      {PropertyField.borderWidthPx},
    );
    for (final field in proof.fields) {
      expect(field.dependencies, request.dependencies[field.field]);
      if (field.sourceStatus != 'observed') {
        expect(field.rejectionReason, isNotNull);
      }
    }
    for (final key in _kGates) {
      expect(proofData[key], false, reason: key);
      expect(accepted[key], false, reason: key);
    }
    final observation = (source['observation']! as Map).cast<String, Object?>();
    final evidence = (observation['localEvidence']! as Map)
        .cast<String, Object?>();
    expect(evidence['frameId'], isNull);
    expect(evidence['sourceProofId'], isNull);

    Object? replayError;
    try {
      await control.query();
    } on Object catch (error) {
      replayError = error;
    }
    expect(replayError, isNotNull);
    final closed = await control.close();
    expect(closed['state'], 'failed');
    expect(closed['primaryError'], 'Bad state: DOCS_SOURCE_ORIGIN_QUERY_ORDER');
    expect(closed['history'], history);
    expect(closed['factoryCalls'], 1);
    expect(closed['cleanupError'], isNull);
    expect(
      web.document.querySelectorAll('[data-docs-live-source-capture]').length,
      0,
    );
  });
}

const _kGates = [
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
];
