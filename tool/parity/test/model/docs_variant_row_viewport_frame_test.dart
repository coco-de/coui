import 'dart:convert';

import 'package:test/test.dart';

import '../../src/model/docs_normal_capture_context.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_variant_row_viewport_frame.dart';
import '../fixtures/docs_surface_capture_fixture.dart';

void main() {
  const spec = DocsVariantRowViewportFrameSpec.originalNormalV1;
  test(
    'whole viewport is closed predeclared data with all proof gates false',
    () {
      final raw = spec.toJson();
      expect(
        DocsVariantRowViewportFrameSpec.fromLiteral(jsonEncode(raw)),
        same(spec),
      );
      expect(raw['frame'], {
        'x': 0,
        'y': 0,
        'width': 800,
        'height': 1200,
        'pixelRatio': 1,
      });
      for (final gate in DocsVariantRowViewportFrameSpec.unproved.keys) {
        expect(raw[gate], isFalse);
        expect(
          () => DocsVariantRowViewportFrameSpec.fromJson({...raw, gate: true}),
          throwsFormatException,
        );
      }
      for (final change in <Map<String, Object?>>[
        {'schemaVersion': 1.0},
        {
          'frame': {...(raw['frame']! as Map), 'x': 1},
        },
        {
          'frame': {...(raw['frame']! as Map), 'width': 800.0},
        },
        {'extent': 'whole-paint'},
        {'extra': true},
      ]) {
        expect(
          () => DocsVariantRowViewportFrameSpec.fromJson({...raw, ...change}),
          throwsFormatException,
        );
      }
      (raw['frame']! as Map)['width'] = 1;
      expect((spec.toJson()['frame']! as Map)['width'], 800);
    },
  );

  test(
    'declaration consumes only the unchanged explicit normal request profile',
    () {
      final old = syntheticCaptureRequest();
      expect(() => spec.requireRequest(old), throwsFormatException);
      final normal = DocsSurfaceCaptureRequest(
        captureId: old.captureId,
        descriptor: old.descriptor,
        identity: old.identity,
        context: DocsNormalCaptureProfile.originalVariantRowV1.contextFor(
          old.context,
        ),
        dependencies: old.dependencies,
      );
      spec.requireRequest(normal);
      expect(normal.identity.toJson()['sharedCaseId'], isNull);
      expect(normal.dependencies, hasLength(17));
    },
  );
}
