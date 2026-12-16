import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/painting.dart' show BoxDecoration, TextSpan;
import 'package:flutter/widgets.dart' show Size, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../../../tool/parity/src/manifest/capture_probes.dart';
import '../../../../tool/parity/src/model/docs_authored_case_projection.dart';
import '../../../../tool/parity/src/model/docs_authored_variant_row_case.dart';
import '../../../../tool/parity/src/model/docs_native_source_origin_projection.dart';
import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import '../../../../tool/parity/src/model/docs_scene_body_contract.dart';
import '../../../../tool/parity/src/model/docs_scene_frame_context.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_body.dart';
import '../../../../tool/parity/src/model/docs_variant_row_viewport_frame.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/docs_live_source_control.dart';
import '../../../../tool/parity/src/source/docs_native_authored_case_control.dart';
import '../../../../tool/parity/src/source/docs_native_source_origin_control.dart';
import '../../../../tool/parity/src/source/docs_original_role_source_origin_control.dart';
import '../../../../tool/parity/src/source/docs_shared_variant_row_case.dart';
import '../helpers/test_app.dart';
import 'capture_docs_variant_row_authored_case.dart'
    show requireNativeVariantAuthoredCaseEnvironment;
import 'capture_docs_variant_row_context.dart'
    show requireNativeVariantContextEnvironment;
import 'capture_docs_variant_row_live_authority.dart'
    show requireNativeVariantLiveSourceEnvironment;
import 'capture_docs_variant_row_source_origin.dart'
    show requireNativeVariantSourceOriginEnvironment;
import 'capture_docs_variant_row_surface.dart'
    show requireNativeVariantSurfaceEnvironment;
import 'capture_host.dart';
import 'capture_localizations.dart';
import 'docs_selected_root_raster.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_context.dart';
import 'docs_variant_row_live_read_authority.dart';
import 'docs_variant_row_viewport_frame.dart';
import 'native_docs_authored_case_input.dart';
import 'native_live_source_root_actor.dart';

// These real-socket controls use a same-process unit Root and synthetic request
// epochs. They do not prove the external parent's OS peer/launch admission.
// Four existing five-second readiness/control steps bound the unit lane;
// replace this sibling-based budget with actual maximum samples when qualified.
const _kUnitControlDeadline = Duration(seconds: 20);
const _kUnitCleanupDeadline = Duration(seconds: 5);

Map<String, String> _liveEnvironment() => {
  'PARITY_VARIANT_LIVE_MANIFEST': '/unit/manifest.json',
  'PARITY_VARIANT_LIVE_MANIFEST_SHA256': 'a' * 64,
  'PARITY_VARIANT_LIVE_BOOK': '/unit/body.json',
  'PARITY_VARIANT_LIVE_BOOK_SHA256': 'b' * 64,
  'PARITY_VARIANT_LIVE_SOURCE_HEAD': 'c' * 40,
  'PARITY_VARIANT_LIVE_SOURCE_TREE': 'd' * 40,
  'PARITY_VARIANT_LIVE_OUT': '/unit/output',
  'PARITY_VARIANT_LIVE_PROFILE': DocsNormalCaptureProfile.profileName,
  'PARITY_VARIANT_LIVE_ROOT_CONFIG': '/unit/root.json',
  'PARITY_VARIANT_LIVE_ROOT_CONFIG_SHA256': 'e' * 64,
};

void main() {
  test('original-role Root configuration pins distinct full source inputs', () {
    final directory = Directory.systemTemp.createTempSync(
      'coui-role-root-config-',
    );
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File(p.join(directory.path, 'config.json'));
    final value = <String, Object?>{
      'schemaVersion': 2,
      'namespace': DocsOriginalRoleSourceOriginCommand.namespace,
      'profile': 'original-button-role-groups-v1',
      'runId': 'synthetic-config-test-only',
      'socketPath': p.join(directory.path, 'root.sock'),
      'deadlineUnixMilliseconds': DateTime.now().millisecondsSinceEpoch + 60000,
      'cleanupMilliseconds': 5000,
      'sourceHead': 'a' * 40,
      'sourceTree': 'b' * 40,
      'manifestSha256': 'c' * 64,
      'roleCasesSha256': 'd' * 64,
      'sceneFrameContext': DocsSceneFrameContextProfile.originalNormalSixSceneV1
          .toJson(),
    };
    NativeDocsOriginalRoleRootConfiguration read(Map<String, Object?> data) {
      file.writeAsStringSync(jsonEncode(data), flush: true);
      return NativeDocsOriginalRoleRootConfiguration.read(
        path: file.path,
        sha256: docsSurfaceBytesSha256(file.readAsBytesSync()),
      );
    }

    final configuration = read(value)
      ..requireInputs(
        head: 'a' * 40,
        tree: 'b' * 40,
        manifest: 'c' * 64,
        cases: 'd' * 64,
      );
    expect(
      () => configuration.requireInputs(
        head: 'a' * 40,
        tree: 'b' * 40,
        manifest: 'd' * 64,
        cases: 'c' * 64,
      ),
      throwsStateError,
    );
    expect(
      () => read({...value, 'bodyBookSha256': 'd' * 64}),
      throwsFormatException,
    );
    expect(() => read({...value, 'schemaVersion': 1}), throwsFormatException);
    expect(
      () => read({...value, 'profile': 'original-normal-variant-row-v1'}),
      throwsFormatException,
    );
    expect(
      () => read({
        ...value,
        'sceneFrameContext': {'profile': 'guessed'},
      }),
      throwsFormatException,
    );
  });
  test(
    'CASE12 is closed, separate, and cannot nominate an admission/verifier',
    () {
      final env = {
        for (final entry in _liveEnvironment().entries)
          entry.key.replaceFirst(
            'PARITY_VARIANT_LIVE_',
            'PARITY_VARIANT_CASE_',
          ): entry.value,
        'PARITY_VARIANT_CASE_CASE_BOOK': '/unit/case-book.json',
        'PARITY_VARIANT_CASE_CASE_BOOK_SHA256': 'f' * 64,
      };
      expect(requireNativeVariantAuthoredCaseEnvironment(env), env);
      final frameInputs = {
        'PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC': '/unit/viewport-frame.json',
        'PARITY_VARIANT_CASE_VIEWPORT_FRAME_SPEC_SHA256': 'a' * 64,
      };
      expect(
        requireNativeVariantAuthoredCaseEnvironment({...env, ...frameInputs}),
        {...env, ...frameInputs},
      );
      for (final key in frameInputs.keys) {
        expect(
          () => requireNativeVariantAuthoredCaseEnvironment({
            ...env,
            key: frameInputs[key]!,
          }),
          throwsFormatException,
        );
      }
      expect(
        () => requireNativeVariantAuthoredCaseEnvironment({
          ...env,
          ...frameInputs,
          'PARITY_VARIANT_CASE_SELECTED_ROOT_RASTER': '1',
        }),
        throwsFormatException,
      );
      expect(
        requireNativeVariantAuthoredCaseEnvironment({
          ...env,
          'PARITY_VARIANT_CASE_SELECTED_ROOT_RASTER': '1',
        })['PARITY_VARIANT_CASE_SELECTED_ROOT_RASTER'],
        '1',
      );
      for (final invalid in ['', '0', 'true', 'false']) {
        expect(
          () => requireNativeVariantAuthoredCaseEnvironment({
            ...env,
            'PARITY_VARIANT_CASE_SELECTED_ROOT_RASTER': invalid,
          }),
          throwsFormatException,
        );
      }
      for (final key in env.keys) {
        expect(
          () => requireNativeVariantAuthoredCaseEnvironment(
            Map.of(env)..remove(key),
          ),
          throwsFormatException,
        );
      }
      for (final extra in ['ACCEPTED', 'VERIFIER', 'CASE_RECORD', 'FRAME_ID']) {
        expect(
          () => requireNativeVariantAuthoredCaseEnvironment({
            ...env,
            'PARITY_VARIANT_CASE_$extra': 'true',
          }),
          throwsFormatException,
        );
      }
      expect(
        () => requireNativeVariantSourceOriginEnvironment(env),
        throwsFormatException,
      );
      expect(
        () => requireNativeVariantLiveSourceEnvironment(env),
        throwsFormatException,
      );
    },
  );

  testWidgets(
    'case query before acceptance leaves the normal factory unentered',
    (tester) async {
      final scenario = await _Scenario.open(tester, (event, root) async {
        if (event['event'] == 'opened') await root.queryCase();
      }, authoredCase: true);
      await expectLater(scenario.start(tester), throwsStateError);
      expect(scenario.port.history()['visited'], isEmpty);
    },
    skip: !Platform.isMacOS,
  );

  for (final mode in [
    'viewport-frame',
    'viewport-frame-replay',
    'viewport-frame-default-off',
    'viewport-frame-spec-change',
    'viewport-frame-dispose-paint',
  ]) {
    testWidgets('actual same held whole-view command $mode', (tester) async {
      Map<String, Object?>? retained;
      final scenario = await _Scenario.open(
        tester,
        (event, root) async {
          switch (event['event']) {
            case 'opened':
              await root.command('start-case');
            case 'pending':
              await root.command('accept');
            case 'accepted':
              await root.queryOrigin();
            case 'origin-projection':
              await root.queryCase();
            case 'authored-case-projection':
              if (mode == 'viewport-frame-spec-change') {
                root.viewportFrameInput.file.writeAsStringSync(
                  '{}',
                  flush: true,
                );
              }
              await root.queryCase(frame: true);
            case 'viewport-frame':
              retained =
                  (jsonDecode(
                            (event['payload']! as Map)['frameLiteral']!
                                as String,
                          )
                          as Map)
                      .cast<String, Object?>();
              if (mode == 'viewport-frame-replay') {
                await root.queryCase(frame: true);
              } else {
                await root.command('close');
              }
          }
        },
        authoredCase: true,
        viewportFrame: mode != 'viewport-frame-default-off',
      );
      final mounted = await scenario.mount(tester);
      final original = mounted.body.originalReturn;
      final incomingDispose = ui.Image.onDispose;
      var dirtiedOnDispose = false;
      if (mode == 'viewport-frame-dispose-paint') {
        final render = tester
            .element(find.byType(NativeDocsVariantRowViewportBoundary))
            .findRenderObject()!;
        ui.Image.onDispose = (image) {
          incomingDispose?.call(image);
          if (!dirtiedOnDispose) {
            render.markNeedsPaint();
            dirtiedOnDispose = true;
          }
        };
      }
      // Intentional first-row close/replay remains an incomplete whole roster.
      try {
        await expectLater(
          scenario.port.awaitRootDecisionAndRelease(tester),
          mode == 'viewport-frame'
              ? throwsA(
                  isA<StateError>().having(
                    (error) => error.message,
                    'message',
                    'DOCS_LIVE_NATIVE_ROOT_CLOSED_INCOMPLETE_ROSTER',
                  ),
                )
              : throwsStateError,
        );
      } finally {
        ui.Image.onDispose = incomingDispose;
      }
      expect(mounted.input.sceneFactoryCalls, 1);
      expect(mounted.body.originalReturn, same(original));
      expect(
        mounted.endpoint.retainedSourceRecord!.observation.fields,
        hasLength(17),
      );
      expect(mounted.endpoint.retainedSelectedRootRaster, isNull);
      if (mode == 'viewport-frame-dispose-paint') {
        expect(dirtiedOnDispose, isTrue);
        expect(
          retained,
          isNull,
        ); // No frame ACK escaped after disposal callbacks.
        final capture = mounted.endpoint.retainedViewportFrame!;
        expect(capture['completed'], isFalse);
        expect(capture['failure'], isNotNull);
        final bitmap = (capture['retainedRaster']! as Map)['raster']! as Map;
        expect(
          img.decodePng(base64Decode(bitmap['pngBase64']! as String)),
          isNotNull,
        );
      } else if (mode == 'viewport-frame-spec-change') {
        expect(retained, isNull);
        expect(
          scenario.port.history()['terminalError'],
          contains('DOCS_VIEWPORT_FRAME_INPUT_CHANGED'),
        );
        expect(mounted.endpoint.retainedViewportFrame!['attempted'], isFalse);
      } else if (mode == 'viewport-frame-default-off') {
        expect(retained, isNull);
        expect(mounted.endpoint.retainedViewportFrame, isNull);
      } else {
        final frame = retained!['frame']! as Map;
        final raster = frame['raster']! as Map;
        final bytes = base64Decode(raster['pngBase64']! as String);
        final image = img.decodePng(bytes)!;
        expect([image.width, image.height], [800, 1200]);
        expect(raster['pngSha256'], docsSurfaceBytesSha256(bytes));
        expect(frame['frame'], {
          'x': 0,
          'y': 0,
          'width': 800.0,
          'height': 1200.0,
        });
        expect(frame['normalSceneFactoryCalls'], 1);
        for (final gate in kDocsAuthoredCaseUnprovedGates.keys) {
          expect(retained![gate], isFalse);
          expect(frame[gate], isFalse);
        }
        expect(mounted.endpoint.retainedViewportFrame!['completed'], isTrue);
      }
    }, skip: !Platform.isMacOS);
  }

  for (final mode in ['pending-paint', 'revoked']) {
    testWidgets(
      'whole-view $mode during genuine image await '
      'retains raw and disposes images',
      (tester) async {
        final scenario = await _Scenario.open(
          tester,
          (event, root) async {
            if (event['event'] == 'opened') await root.command('start-case');
          },
          authoredCase: true,
          viewportFrame: true,
        );
        final mounted = await scenario.mount(tester);
        final render = tester
            .element(find.byType(NativeDocsVariantRowViewportBoundary))
            .findRenderObject()!;
        final created = <ui.Image>[];
        final incoming = ui.Image.onCreate;
        try {
          ui.Image.onCreate = (image) {
            created.add(image);
            incoming?.call(image);
          };
          expect(
            await tester.runAsync(() async {
              final pending = mounted.endpoint.captureViewportFrame();
              scheduleMicrotask(() {
                if (mode == 'pending-paint') {
                  render.markNeedsPaint();
                } else {
                  mounted.endpoint.revoke();
                }
              });
              await expectLater(pending, throwsStateError);
              return true;
            }),
            isTrue,
          );
        } finally {
          ui.Image.onCreate = incoming;
        }
        final history = mounted.endpoint.retainedViewportFrame!;
        expect(history['completed'], isFalse);
        final bitmap = (history['retainedRaster']! as Map)['raster']! as Map;
        final bytes = base64Decode(bitmap['pngBase64']! as String);
        expect(
          [img.decodePng(bytes)!.width, img.decodePng(bytes)!.height],
          [800, 1200],
        );
        expect(bitmap['pngSha256'], docsSurfaceBytesSha256(bytes));
        expect(created.length, greaterThanOrEqualTo(2));
        expect(created.every((image) => image.debugDisposed), isTrue);
        expect(mounted.input.sceneFactoryCalls, 1);
        await expectLater(
          mounted.endpoint.captureViewportFrame(),
          throwsStateError,
        );
      },
      skip: !Platform.isMacOS,
    );
  }

  for (final mode in [
    'logical',
    'logical-replay',
    'logical-default-off',
    'logical-dispose-paint',
    'logical-dispose-text',
    'logical-source-revoke',
    'logical-dispose-throw',
  ]) {
    testWidgets('new selected logical surface keeps exact owners $mode', (
      tester,
    ) async {
      Map<String, Object?>? retained;
      final scenario = await _Scenario.open(
        tester,
        (event, root) async {
          switch (event['event']) {
            case 'opened':
              await root.command('start-case');
            case 'pending':
              await root.command('accept');
            case 'accepted':
              await root.queryOrigin();
            case 'origin-projection':
              await root.queryCase();
            case 'authored-case-projection':
              await root.queryCase(logical: true);
            case 'selected-logical-surface':
              retained =
                  (jsonDecode(
                            (event['payload']! as Map)['rasterLiteral']!
                                as String,
                          )
                          as Map)
                      .cast<String, Object?>();
              if (mode == 'logical-replay') {
                await root.queryCase(logical: true);
              } else {
                await root.command('close');
              }
          }
        },
        authoredCase: true,
        selectedRootRaster: mode != 'logical-default-off',
      );
      final mounted = await scenario.mount(tester);
      final original = mounted.body.originalReturn;
      final source = mounted.endpoint.retainedSourceRecord!;
      final literal = mounted.endpoint.retainedSourceLiteral;
      final surface = mounted.endpoint.currentSurface;
      final paint = surface.paint.decoration;
      final text = surface.text.text;
      final incomingDispose = ui.Image.onDispose;
      final incomingCreate = ui.Image.onCreate;
      final created = <ui.Image>[];
      final disposalCalls = <ui.Image>[];
      final sentinel = StateError('logical disposal first-cause sentinel');
      addTearDown(() {
        // onDispose runs before Image marks its handle disposed. The unit
        // reclaims that deliberately throwing handle after proving rejection;
        // it never claims the throwing dispose itself closed the engine handle.
        for (final image in created) {
          if (!image.debugDisposed) image.dispose();
        }
      });
      var changed = false;
      if (mode == 'logical-dispose-paint' ||
          mode == 'logical-dispose-text' ||
          mode == 'logical-source-revoke') {
        ui.Image.onDispose = (image) {
          incomingDispose?.call(image);
          if (changed) return;
          expect(
            mounted.endpoint.retainedSelectedRootRaster!['completed'],
            isFalse,
          );
          changed = true;
          if (mode == 'logical-dispose-paint') {
            final originalPaint = paint as BoxDecoration;
            final replacement = originalPaint.copyWith();
            expect(replacement, paint); // Equal paint, different actual input.
            expect(replacement, isNot(same(paint)));
            // The equal-value setter preserves its original object. Consume a
            // genuine changed value first, then retain this equal replacement.
            surface.paint.decoration = originalPaint.copyWith(
              color: originalPaint.color == const ui.Color(0x00000000)
                  ? const ui.Color(0xff000000)
                  : const ui.Color(0x00000000),
            );
            expect(surface.paint.decoration, isNot(originalPaint));
            surface.paint.decoration = replacement;
            expect(surface.paint.decoration, same(replacement));
          } else if (mode == 'logical-dispose-text') {
            final replacement = TextSpan(
              text: text.toPlainText(),
              style: text.style,
            );
            expect(replacement.toPlainText(), text.toPlainText());
            expect(replacement.style, text.style);
            expect(replacement, isNot(same(text)));
            // RenderParagraph also elides render-identical spans. Make its
            // actual text differ before installing the equal-looking owner.
            surface.text.text = TextSpan(
              text: '${text.toPlainText()}-replacement-intermediate',
              style: text.style,
            );
            expect(surface.text.text.toPlainText(), isNot(text.toPlainText()));
            surface.text.text = replacement;
            expect(surface.text.text, same(replacement));
          } else {
            mounted.endpoint.revoke();
          }
        };
      }
      if (mode == 'logical-dispose-throw') {
        ui.Image.onCreate = (image) {
          incomingCreate?.call(image);
          created.add(image);
        };
        ui.Image.onDispose = (image) {
          incomingDispose?.call(image);
          disposalCalls.add(image);
          expect(
            mounted.endpoint.retainedSelectedRootRaster!['completed'],
            isFalse,
          );
          if (!changed) {
            changed = true;
            throw sentinel;
          }
        };
      }
      try {
        await expectLater(
          scenario.port.awaitRootDecisionAndRelease(tester),
          mode == 'logical'
              ? throwsA(
                  isA<StateError>().having(
                    (error) => error.message,
                    'message',
                    'DOCS_LIVE_NATIVE_ROOT_CLOSED_INCOMPLETE_ROSTER',
                  ),
                )
              : mode == 'logical-dispose-throw'
              ? throwsA(same(sentinel))
              : throwsStateError,
        );
      } finally {
        ui.Image.onDispose = incomingDispose;
        ui.Image.onCreate = incomingCreate;
      }
      expect(mounted.input.sceneFactoryCalls, 1);
      expect(mounted.body.originalReturn, same(original));
      expect(mounted.endpoint.retainedSourceRecord, same(source));
      expect(mounted.endpoint.retainedSourceLiteral, literal);
      expect(source.observation.fields, hasLength(17));
      expect(source.observation.identity.toJson()['sharedCaseId'], isNull);
      expect(source.observation.identity.toJson()['sharedCaseSha256'], isNull);
      if (mode == 'logical' || mode == 'logical-replay') {
        expect(
          retained!['kind'],
          'historical-local-Native-selected-logical-surface',
        );
        expect(
          retained!['beforeLogicalSurface'],
          retained!['afterLogicalSurface'],
        );
        final raster = retained!['raster']! as Map;
        expect(raster['kind'], 'local-held-Native-selected-logical-surface');
        expect(raster['logicalSurface'], retained!['afterLogicalSurface']);
        final logical = raster['logicalSurface']! as Map;
        expect((logical['sourceOrigin']! as Map)['fields'], hasLength(17));
        final visited = scenario.port.history()['visited']! as Map;
        final active = visited[scenario.binding.key]! as Map;
        expect(
          logical['sourceOrigin'],
          jsonDecode(active['originProjectionLiteral']! as String),
        );
        final bitmap = raster['raster']! as Map;
        final png = base64Decode(bitmap['pngBase64']! as String);
        final image = img.decodePng(png)!;
        expect(
          [image.width, image.height],
          [bitmap['width'], bitmap['height']],
        );
        expect(bitmap['rounding'], 'ceil-width-and-height');
        expect(bitmap['pngSha256'], docsSurfaceBytesSha256(png));
        for (final gate in kDocsAuthoredCaseUnprovedGates.keys) {
          expect(logical[gate], isFalse);
          expect(raster[gate], isFalse);
          expect(retained![gate], isFalse);
        }
        expect(
          mounted.endpoint.retainedSelectedRootRaster!['completed'],
          isTrue,
        );
      } else {
        expect(retained, isNull); // No logical ACK can escape a stale owner.
        final capture = mounted.endpoint.retainedSelectedRootRaster;
        if (mode == 'logical-default-off') {
          expect(capture, isNull);
        } else {
          expect(changed, isTrue);
          expect(capture!['completed'], isFalse);
          expect(capture['failure'], isNotNull);
          if (mode == 'logical-dispose-throw') {
            expect(capture['failure'], sentinel.toString());
            expect(created, hasLength(2));
            expect(disposalCalls, hasLength(2));
            expect(disposalCalls.first, same(created.last));
            expect(disposalCalls.last, same(created.first));
            expect(created.first.debugDisposed, isTrue);
            // The original-image callback is after the codec.dispose try in
            // production source: reaching it proves that later codec/image
            // cleanup was attempted after the first decoded-image throw.
            expect(created.last.debugDisposed, isFalse);
          }
          final bitmap = (capture['retainedRaster']! as Map)['raster']! as Map;
          expect(
            img.decodePng(base64Decode(bitmap['pngBase64']! as String)),
            isNotNull,
          ); // The actual raw capture survives rejection.
          final events = scenario.root.events.length;
          await expectLater(
            scenario.port.awaitRootDecisionAndRelease(tester),
            throwsStateError,
          );
          expect(scenario.root.events, hasLength(events));
        }
      }
    }, skip: !Platform.isMacOS);
  }

  for (final mode in [
    'raster',
    'raster-replay',
    'raster-default-off',
    'raster-case-input-change',
  ]) {
    testWidgets('same held case command $mode', (tester) async {
      Map<String, Object?>? raster;
      final scenario = await _Scenario.open(
        tester,
        (event, root) async {
          switch (event['event']) {
            case 'opened':
              await root.command('start-case');
            case 'pending':
              await root.command('accept');
            case 'accepted':
              await root.queryOrigin();
            case 'origin-projection':
              await root.queryCase();
            case 'authored-case-projection':
              if (mode == 'raster-case-input-change') {
                root.authoredCaseInput.file.writeAsStringSync(
                  '{}',
                  flush: true,
                );
              }
              await root.queryCase(raster: true);
            case 'selected-root-raster':
              raster =
                  (jsonDecode(
                            (event['payload']! as Map)['rasterLiteral']!
                                as String,
                          )
                          as Map)
                      .cast<String, Object?>();
              if (mode == 'raster-replay') {
                await root.queryCase(raster: true);
              } else {
                await root.command('close');
              }
          }
        },
        authoredCase: true,
        selectedRootRaster: mode != 'raster-default-off',
      );
      final mounted = await scenario.mount(tester);
      final before = mounted.endpoint.retainedSourceLiteral;
      // An intentional first-row close is still a failed incomplete roster.
      // A successful local raster never turns this into healthy70 credit.
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        mode == 'raster-case-input-change'
            ? throwsA(
                isA<StateError>().having(
                  (error) => error.message,
                  'message',
                  'DOCS_AUTHORED_CASE_INPUT_CHANGED',
                ),
              )
            : throwsStateError,
      );
      expect(scenario.localHistory()['status'], 'accepted');
      expect(mounted.endpoint.retainedSourceLiteral, before);
      expect(mounted.input.sceneFactoryCalls, 1);
      expect(
        mounted.endpoint.retainedSourceRecord!.observation.fields,
        hasLength(17),
      );
      expect(
        mounted.endpoint.retainedSourceRecord!.observation.identity
            .toJson()['sharedCaseId'],
        isNull,
      );
      if (mode == 'raster-case-input-change') {
        // Inspect immediately, before any outer failure handler or teardown.
        // The normal testWidgets pending-timer invariant remains enabled.
        final history = scenario.port.history();
        expect(
          history['terminalError'],
          'Bad state: DOCS_AUTHORED_CASE_INPUT_CHANGED',
        );
        final visited = history['visited']! as Map;
        final active = visited[scenario.binding.key]! as Map;
        expect((active['authoredCase']! as Map)['retired'], isTrue);
        expect(active['normalOwnersRetired'], isFalse);
        final events = scenario.root.events.length;
        await expectLater(
          scenario.port.awaitRootDecisionAndRelease(tester),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'DOCS_AUTHORED_CASE_INPUT_CHANGED',
            ),
          ),
        );
        expect(scenario.root.events, hasLength(events));
        expect(mounted.input.sceneFactoryCalls, 1);
      }
      if (mode == 'raster' || mode == 'raster-replay') {
        final local = raster!['raster']! as Map;
        final bitmap = local['raster']! as Map;
        final png = base64Decode(bitmap['pngBase64']! as String);
        final decoded = img.decodePng(png)!;
        expect(
          [decoded.width, decoded.height],
          [bitmap['width'], bitmap['height']],
        );
        expect(bitmap['pngSha256'], docsSurfaceBytesSha256(png));
        for (final gate in kDocsAuthoredCaseUnprovedGates.keys) {
          expect(raster![gate], false);
          expect(local[gate], false);
        }
        final capture = mounted.endpoint.retainedSelectedRootRaster!;
        expect(capture['completed'], true);
        expect((capture['retainedRaster']! as Map)['raster'], bitmap);
      } else {
        expect(raster, isNull);
        expect(
          mounted.endpoint.retainedSelectedRootRaster?['attempted'],
          mode == 'raster-default-off' ? isNull : isFalse,
        );
      }
    }, skip: !Platform.isMacOS);
  }

  for (final mode in [
    'positive-current',
    'query-replay',
    'foreign-slot',
    'case-file-mutation',
  ]) {
    testWidgets('actual normal case held Root control $mode', (tester) async {
      Map<String, Object?>? projection;
      Map<String, Object?>? currentness;
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            root.writeNew('case-Root-raw.json', jsonEncode(event));
            await root.command('accept');
          case 'accepted':
            root.writeNew('case-Root-accepted.json', jsonEncode(event));
            await root.queryOrigin();
          case 'origin-projection':
            root.writeNew(
              'case-Root-origin.json',
              (event['payload']! as Map)['projectionLiteral']! as String,
            );
            if (mode == 'case-file-mutation') {
              root.authoredCaseInput.file.writeAsStringSync('{}', flush: true);
            }
            await root.queryCase(slot: mode == 'foreign-slot' ? 21 : null);
          case 'authored-case-projection':
            final literal =
                (event['payload']! as Map)['projectionLiteral']! as String;
            projection = (jsonDecode(literal) as Map).cast<String, Object?>();
            root.writeNew('case-Root-projection.json', literal);
            await root.queryCase(current: mode != 'query-replay');
          case 'authored-case-current':
            currentness =
                (jsonDecode(
                          (event['payload']! as Map)['currentnessLiteral']!
                              as String,
                        )
                        as Map)
                    .cast<String, Object?>();
            await root.command('close');
        }
      }, authoredCase: true);
      final mounted = await scenario.mount(tester);
      final before = mounted.endpoint.retainedSourceLiteral;
      // This is a real mounted/socket first-row control. Whole70 close remains
      // mandatory; partial close is an expected failure,
      // never a healthy prefix.
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        switch (mode) {
          'positive-current' => throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'DOCS_LIVE_NATIVE_ROOT_CLOSED_INCOMPLETE_ROSTER',
            ),
          ),
          'query-replay' => throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'DOCS_AUTHORED_CASE_QUERY_ORDER',
            ),
          ),
          _ => throwsStateError,
        },
      );
      expect(scenario.localHistory()['status'], 'accepted');
      expect(scenario.localHistory()['sourceLiteral'], before);
      if (mode == 'positive-current') {
        final row = scenario.root.authoredCaseInput.book.forOriginal(
          scenario.binding.bodyCase,
        );
        final actual = DocsAuthoredCaseProjection.fromJson(
          projection,
          authoredCase: row,
        );
        expect(actual.toJson()['semanticDeclaration'], row.semanticDeclaration);
        expect(
          currentness!['projectionLiteralSha256'],
          docsSurfaceBytesSha256(utf8.encode(jsonEncode(actual.toJson()))),
        );
        for (final gate in kDocsAuthoredCaseUnprovedGates.keys) {
          expect(projection![gate], false);
          expect(currentness![gate], false);
        }
        expect(mounted.input.sceneFactoryCalls, 1);
      } else {
        expect(currentness, isNull);
        if (mode == 'query-replay') expect(projection, isNotNull);
        if (mode != 'query-replay') expect(projection, isNull);
      }
    }, skip: !Platform.isMacOS);
  }

  test(
    'LIVE10 is closed and complete while old namespaces remain separate',
    () {
      final valid = _liveEnvironment();
      expect(requireNativeVariantLiveSourceEnvironment(valid), valid);
      for (final key in valid.keys) {
        final missing = Map<String, String>.of(valid)..remove(key);
        expect(
          () => requireNativeVariantLiveSourceEnvironment(missing),
          throwsFormatException,
          reason: key,
        );
      }
      expect(
        () => requireNativeVariantLiveSourceEnvironment({
          ...valid,
          'PARITY_VARIANT_LIVE_ACCEPTED': 'true',
        }),
        throwsFormatException,
      );
      expect(
        () => requireNativeVariantSurfaceEnvironment(valid),
        throwsFormatException,
      );
      expect(
        () => requireNativeVariantContextEnvironment(valid),
        throwsFormatException,
      );
    },
  );

  test(
    'pinned Root configuration rejects missing, extra and mistyped fields',
    () {
      final directory = Directory.systemTemp.createTempSync(
        'native-live-config-',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final file = File(p.join(directory.path, 'root.json'));
      final valid = <String, Object?>{
        'schemaVersion': 1,
        'namespace': DocsLiveSourceControlCommand.namespace,
        'runId': 'unit-config-not-a-capability',
        'socketPath': p.join(directory.path, 'root.sock'),
        'deadlineUnixMilliseconds': DateTime.now()
            .toUtc()
            .add(_kUnitControlDeadline)
            .millisecondsSinceEpoch,
        'cleanupMilliseconds': _kUnitCleanupDeadline.inMilliseconds,
        'sourceHead': 'a' * 40,
        'sourceTree': 'b' * 40,
        'manifestSha256': 'c' * 64,
        'bodyBookSha256': 'd' * 64,
        'profile': DocsNormalCaptureProfile.profileName,
      };
      NativeDocsLiveSourceRootConfiguration read(Map<String, Object?> value) {
        file.writeAsStringSync(jsonEncode(value), flush: true);
        return NativeDocsLiveSourceRootConfiguration.read(
          path: file.path,
          sha256: docsSurfaceBytesSha256(file.readAsBytesSync()),
        );
      }

      expect(read(valid).runId, valid['runId']);
      for (final key in valid.keys) {
        final missing = Map<String, Object?>.of(valid)..remove(key);
        expect(() => read(missing), throwsFormatException, reason: key);
      }
      expect(() => read({...valid, 'accepted': true}), throwsFormatException);
      for (final changed in <Map<String, Object?>>[
        {'schemaVersion': true},
        {'namespace': 'historical-live-source'},
        {'runId': ''},
        {'deadlineUnixMilliseconds': true},
        {'cleanupMilliseconds': 0},
        {'sourceHead': 'not-a-source-head'},
        {'profile': 'implicit-default'},
      ]) {
        expect(() => read({...valid, ...changed}), throwsFormatException);
      }
    },
  );

  testWidgets('foreign Root case cannot enter a normal factory', (
    tester,
  ) async {
    final scenario = await _Scenario.open(tester, (event, root) async {
      if (event['event'] == 'opened') {
        await root.command('start-case', key: 'foreign-original-key', slot: 0);
      }
    });
    await expectLater(scenario.start(tester), throwsStateError);
    expect(scenario.port.history()['visited'], isEmpty);
  }, skip: !Platform.isMacOS);

  testWidgets('premature accept revokes the lane before its factory', (
    tester,
  ) async {
    final scenario = await _Scenario.open(tester, (event, root) async {
      if (event['event'] == 'opened') {
        await root.commandBatch(['start-case', 'accept']);
      }
    });
    NativeDocsVariantRowLiveReadDelegate? endpoint;
    try {
      endpoint = await scenario.start(tester);
    } on Object catch (error) {
      expect(error, isA<StateError>());
      // Either ordering reaches the same closed enrollment before a factory.
    }
    if (endpoint != null) {
      expect(endpoint.createOriginalInput, throwsStateError);
      expect(endpoint.retainedSourceRecord, isNull);
    }
    expect(
      scenario.root.events.where((e) => e['event'] == 'accepted'),
      isEmpty,
    );
  }, skip: !Platform.isMacOS);

  testWidgets('Root close before start leaves all normal factories unentered', (
    tester,
  ) async {
    final scenario = await _Scenario.open(tester, (event, root) async {
      if (event['event'] == 'opened') await root.command('close');
    });
    await expectLater(scenario.start(tester), throwsStateError);
    expect(scenario.port.history()['visited'], isEmpty);
  }, skip: !Platform.isMacOS);

  testWidgets('changed Root config cannot recover by restoring its bytes', (
    tester,
  ) async {
    final scenario = await _Scenario.open(tester, (event, root) async {
      if (event['event'] == 'opened') await root.command('start-case');
    });
    final file = scenario.root.configuration.file;
    final original = file.readAsBytesSync();
    file.writeAsStringSync('{}', flush: true);
    await expectLater(scenario.start(tester), throwsStateError);
    file.writeAsBytesSync(original, flush: true);
    await expectLater(scenario.start(tester), throwsStateError);
    expect(scenario.port.history()['visited'], isEmpty);
  }, skip: !Platform.isMacOS);

  testWidgets(
    'pending config change fails before acceptance and stays terminal',
    (tester) async {
      List<int>? originalConfig;
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            originalConfig = root.configuration.file.readAsBytesSync();
            root.configuration.file.writeAsStringSync('{}', flush: true);
            await root.command('accept');
          case 'error':
            await root.command('abort');
          case 'aborted':
            root.configuration.file.writeAsBytesSync(
              originalConfig!,
              flush: true,
            );
            await root.command('close');
        }
      });
      final mounted = await scenario.mount(tester);
      final literal = mounted.endpoint.retainedSourceLiteral;
      addTearDown(() {
        final bytes = originalConfig;
        if (bytes != null) {
          scenario.root.configuration.file.writeAsBytesSync(bytes, flush: true);
        }
      });
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      expect(scenario.localHistory()['status'], 'failed');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      await expectLater(
        scenario.port.reportFailure(
          tester,
          StateError('pending config changed'),
        ),
        throwsStateError,
      );
      scenario.root.configuration.requireCurrent();
      expect(mounted.endpoint.requireCurrentContext, throwsStateError);
      expect(
        scenario.root.events.where((event) => event['event'] == 'accepted'),
        isEmpty,
      );
      await mounted.unmount(tester);
    },
    skip: !Platform.isMacOS,
  );

  testWidgets(
    'Root stores a real acceptance before closing an incomplete run',
    (tester) async {
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            root.writeNew('Root-raw.json', jsonEncode(event));
            await root.command('accept');
          case 'accepted':
            root.writeNew('Root-accepted.json', jsonEncode(event));
            await root.command('close');
        }
      });
      final mounted = await scenario.mount(tester);
      final literal = mounted.endpoint.retainedSourceLiteral;
      expect(
        identical(
          mounted.endpoint.completedReadForContext().selectedRead,
          mounted.endpoint.resolveRead(scenario.binding).readIdentity,
        ),
        true,
      );
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      // One real local acceptance is not a completed full-roster producer run.
      expect(scenario.localHistory()['status'], 'accepted');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      expect(
        File('${scenario.root.directory.path}/Root-accepted.json').existsSync(),
        true,
      );
      await mounted.unmount(tester);
      await scenario.port.confirmNormalUnmount(tester);
      expect(scenario.localHistory()['status'], 'accepted');
      expect(mounted.input.sceneFactoryCalls, 1);
    },
    skip: !Platform.isMacOS,
  );

  testWidgets(
    'real raw publication failure retains source and forbids accept',
    (tester) async {
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'error':
            await root.command('abort');
          case 'aborted':
            await root.command('close');
        }
      });
      final mounted = await scenario.mount(tester, prepare: false);
      final existing = scenario.root.writeNew(
        'producer-raw.json',
        'keep existing',
      );
      expect(
        () => scenario.port.preparePending(
          publishRawSource: (_) => existing.createSync(exclusive: true),
        ),
        throwsA(isA<FileSystemException>()),
      );
      final literal = mounted.endpoint.retainedSourceLiteral;
      await expectLater(
        scenario.port.reportFailure(
          tester,
          const FileSystemException('raw failed'),
        ),
        throwsStateError,
      );
      expect(scenario.localHistory()['status'], 'failed');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      expect(existing.readAsStringSync(), 'keep existing');
      expect(
        scenario.root.events.where((e) => e['event'] == 'accepted'),
        isEmpty,
      );
      await mounted.unmount(tester);
    },
    skip: !Platform.isMacOS,
  );

  testWidgets('EOF on a real pending source aborts without discarding it', (
    tester,
  ) async {
    final scenario = await _Scenario.open(tester, (event, root) async {
      if (event['event'] == 'opened') await root.command('start-case');
      if (event['event'] == 'pending') root.disconnect();
    });
    final mounted = await scenario.mount(tester);
    final literal = mounted.endpoint.retainedSourceLiteral;
    await expectLater(
      scenario.port.awaitRootDecisionAndRelease(tester),
      throwsStateError,
    );
    expect(scenario.localHistory()['status'], 'failed');
    expect(scenario.localHistory()['sourceLiteral'], literal);
    expect(
      scenario.root.events.where((e) => e['event'] == 'accepted'),
      isEmpty,
    );
    await mounted.unmount(tester);
  }, skip: !Platform.isMacOS);

  testWidgets(
    'real source mutation before Root accept cannot recover by restore',
    (tester) async {
      String? originalLabel;
      var mutated = false;
      final scenario = await _Scenario.open(tester, (event, root) async {
        final attributes = root
            .originals
            .registry
            .supportedCases
            .first
            .originalScene
            .attributes;
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            originalLabel = attributes['label'];
            attributes['label'] =
                '$originalLabel changed after the actual read';
            mutated = true;
            await root.command('accept');
          case 'error':
            await root.command('abort');
          case 'aborted':
            if (originalLabel == null) {
              attributes.remove('label');
            } else {
              attributes['label'] = originalLabel!;
            }
            await root.command('close');
        }
      });
      final mounted = await scenario.mount(tester);
      final literal = mounted.endpoint.retainedSourceLiteral;
      addTearDown(() {
        if (!mutated) return;
        final attributes = scenario.binding.originalScene.attributes;
        if (originalLabel == null) {
          attributes.remove('label');
        } else {
          attributes['label'] = originalLabel!;
        }
      });
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsA(anyOf(isA<FormatException>(), isA<StateError>())),
      );
      expect(mutated, true);
      await expectLater(
        scenario.port.reportFailure(
          tester,
          StateError('actual mutation rejected'),
        ),
        throwsStateError,
      );
      mounted.body.requireCurrent();
      expect(mounted.endpoint.requireCurrentContext, throwsStateError);
      expect(scenario.localHistory()['status'], 'failed');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      expect(
        scenario.root.events.where((e) => e['event'] == 'accepted'),
        isEmpty,
      );
      await mounted.unmount(tester);
    },
    skip: !Platform.isMacOS,
  );

  testWidgets(
    'Root journal failure preserves accepted history and fails outer IO',
    (tester) async {
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            root.writeNew('Root-accepted.json', 'keep existing Root journal');
            await root.command('start-case');
          case 'pending':
            await root.command('accept');
          case 'accepted':
            root.writeNew('Root-accepted.json', jsonEncode(event));
        }
      });
      final mounted = await scenario.mount(tester);
      final literal = mounted.endpoint.retainedSourceLiteral;
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      expect(scenario.root.errors, isNotEmpty);
      expect(scenario.localHistory()['status'], 'accepted');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      expect(
        File(
          '${scenario.root.directory.path}/Root-accepted.json',
        ).readAsStringSync(),
        'keep existing Root journal',
      );
      await mounted.unmount(tester);
    },
    skip: !Platform.isMacOS,
  );
  test(
    'ORIGIN10 stays separate and cannot nominate stored proof authority',
    () {
      final env = {
        for (final entry in _liveEnvironment().entries)
          entry.key.replaceFirst(
            'PARITY_VARIANT_LIVE_',
            'PARITY_VARIANT_ORIGIN_',
          ): entry.value,
      };
      expect(requireNativeVariantSourceOriginEnvironment(env), env);
      expect(
        () => requireNativeVariantLiveSourceEnvironment(env),
        throwsFormatException,
      );
      expect(
        () => requireNativeVariantSourceOriginEnvironment(_liveEnvironment()),
        throwsFormatException,
      );
      for (final key in env.keys) {
        expect(
          () => requireNativeVariantSourceOriginEnvironment(
            Map.of(env)..remove(key),
          ),
          throwsFormatException,
        );
      }
      expect(
        () => requireNativeVariantSourceOriginEnvironment({
          ...env,
          'PARITY_VARIANT_ORIGIN_STORED': 'true',
        }),
        throwsFormatException,
      );
    },
  );

  testWidgets('Native sibling query cannot enter a factory before acceptance', (
    tester,
  ) async {
    final scenario = await _Scenario.open(tester, (event, root) async {
      if (event['event'] == 'opened') await root.queryOrigin();
    }, sourceOrigin: true);
    await expectLater(scenario.start(tester), throwsStateError);
    expect(scenario.port.history()['visited'], isEmpty);
    expect(
      scenario.root.events.where(
        (event) => event['event'] == 'origin-projection',
      ),
      isEmpty,
    );
  }, skip: !Platform.isMacOS);

  testWidgets('legacy Native lane rejects the sibling query before a factory', (
    tester,
  ) async {
    final scenario = await _Scenario.open(tester, (event, root) async {
      if (event['event'] == 'opened') await root.queryOrigin();
    });
    await expectLater(scenario.start(tester), throwsFormatException);
    expect(scenario.port.history()['visited'], isEmpty);
  }, skip: !Platform.isMacOS);

  testWidgets('real accepted original has all17 Native dispositions '
      'and direct origin positive', (tester) async {
    DocsNativeSourceOriginProjection? actual;
    final scenario = await _Scenario.open(tester, (event, root) async {
      switch (event['event']) {
        case 'opened':
          await root.command('start-case');
        case 'pending':
          root.writeNew('Root-raw.json', jsonEncode(event));
          await root.command('accept');
        case 'accepted':
          root.writeNew('Root-accepted.json', jsonEncode(event));
          await root.queryOrigin();
        case 'origin-projection':
          final payload = event['payload']! as Map;
          actual = DocsNativeSourceOriginProjection.fromJson(
            jsonDecode(payload['projectionLiteral']! as String),
          );
          root.writeNew(
            'Root-proof.json',
            payload['projectionLiteral']! as String,
          );
          await root.command('close');
      }
    }, sourceOrigin: true);
    final mounted = await scenario.mount(tester);
    final sourceLiteral = mounted.endpoint.retainedSourceLiteral;
    // Explicit first-row unit control: normal partial-close rejection is
    // kept.
    // This is not a successful full70 external-parent collection.
    await expectLater(
      scenario.port.awaitRootDecisionAndRelease(tester),
      throwsStateError,
    );
    expect(scenario.root.errors, isEmpty);
    expect(actual, isNotNull);
    final projection = actual!;
    expect(projection.fields, hasLength(17));
    expect(projection.originalKey, scenario.binding.key);
    expect(projection.requestSha256, scenario.binding.request.sha256);
    expect(
      projection.sourceSha256,
      docsSurfaceJsonSha256(mounted.endpoint.retainedSourceRecord!.toJson()),
    );
    final font = projection.fields.singleWhere(
      (field) => field.field == PropertyField.fontSizePx,
    );
    expect(font.sourceStatus, 'observed');
    expect(font.rejectionReason, isNull);
    for (final field in projection.fields) {
      expect(
        field.dependencies,
        scenario.binding.request.dependencies[field.field],
      );
      if (field.sourceStatus != 'observed') {
        expect(field.rejectionReason, isNotNull);
      }
    }
    final local = scenario.localHistory();
    expect(local['status'], 'accepted');
    expect(local['sourceLiteral'], sourceLiteral);
    expect(mounted.input.sceneFactoryCalls, 1);
    await mounted.unmount(tester);
    await scenario.port.confirmNormalUnmount(tester);
  }, skip: !Platform.isMacOS);

  testWidgets(
    'next-start before origin query fails closed without accepted rollback',
    (tester) async {
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            await root.command('accept');
          case 'accepted':
            final next = root.originals.registry.supportedCases[1];
            await root.command(
              'start-case',
              key: next.key,
              slot: root.originals.entries.indexWhere(
                (entry) => entry.key == next.key,
              ),
            );
        }
      }, sourceOrigin: true);
      final mounted = await scenario.mount(tester);
      final literal = mounted.endpoint.retainedSourceLiteral;
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      expect(scenario.localHistory()['status'], 'accepted');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      expect(
        scenario.root.events.where(
          (event) => event['event'] == 'origin-projection',
        ),
        isEmpty,
      );
      expect(mounted.input.sceneFactoryCalls, 1);
    },
    skip: !Platform.isMacOS,
  );

  testWidgets(
    'repeated Native query is terminal and preserves accepted source',
    (tester) async {
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            await root.command('accept');
          case 'accepted':
            await root.queryOrigin();
          case 'origin-projection':
            await root.queryOrigin();
        }
      }, sourceOrigin: true);
      final mounted = await scenario.mount(tester);
      final literal = mounted.endpoint.retainedSourceLiteral;
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      expect(
        scenario.root.events.where(
          (event) => event['event'] == 'origin-projection',
        ),
        hasLength(1),
      );
      expect(scenario.localHistory()['status'], 'accepted');
      expect(scenario.localHistory()['sourceLiteral'], literal);
    },
    skip: !Platform.isMacOS,
  );

  testWidgets(
    'post-accept config mutation blocks origin and cannot recover by restore',
    (tester) async {
      List<int>? original;
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            await root.command('accept');
          case 'accepted':
            original = root.configuration.file.readAsBytesSync();
            root.configuration.file.writeAsStringSync('{}', flush: true);
            await root.queryOrigin();
        }
      }, sourceOrigin: true);
      final mounted = await scenario.mount(tester);
      final literal = mounted.endpoint.retainedSourceLiteral;
      addTearDown(() {
        if (original != null) {
          scenario.root.configuration.file.writeAsBytesSync(
            original!,
            flush: true,
          );
        }
      });
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      scenario.root.configuration.file.writeAsBytesSync(original!, flush: true);
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      expect(scenario.localHistory()['status'], 'accepted');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      expect(
        scenario.root.events.where(
          (event) => event['event'] == 'origin-projection',
        ),
        isEmpty,
      );
    },
    skip: !Platform.isMacOS,
  );

  testWidgets(
    'revoked actual mounted context cannot bind Native accepted origin',
    (tester) async {
      NativeDocsVariantRowLiveReadDelegate? actualEndpoint;
      final scenario = await _Scenario.open(tester, (event, root) async {
        switch (event['event']) {
          case 'opened':
            await root.command('start-case');
          case 'pending':
            await root.command('accept');
          case 'accepted':
            actualEndpoint!.revoke();
            await root.queryOrigin();
        }
      }, sourceOrigin: true);
      final mounted = await scenario.mount(tester);
      actualEndpoint = mounted.endpoint;
      final literal = mounted.endpoint.retainedSourceLiteral;
      await expectLater(
        scenario.port.awaitRootDecisionAndRelease(tester),
        throwsStateError,
      );
      expect(scenario.localHistory()['status'], 'accepted');
      expect(scenario.localHistory()['sourceLiteral'], literal);
      expect(
        scenario.root.events.where(
          (event) => event['event'] == 'origin-projection',
        ),
        isEmpty,
      );
    },
    skip: !Platform.isMacOS,
  );
}

final class _Scenario {
  _Scenario(
    this.originals,
    this.root,
    this.port, {
    required this.selectedRootRaster,
    required this.viewportFrame,
  });
  final _Originals originals;
  final _UnitRoot root;
  final NativeDocsLiveSourceCapturePort port;
  final bool selectedRootRaster;
  final bool viewportFrame;

  DocsSharedVariantRowCase get binding =>
      originals.registry.supportedCases.first;
  int get ordinal => originals.entries.indexWhere((e) => e.key == binding.key);

  static Future<_Scenario> open(
    WidgetTester tester,
    Future<void> Function(Map<String, Object?> event, _UnitRoot root) action, {
    bool sourceOrigin = false,
    bool authoredCase = false,
    bool selectedRootRaster = false,
    bool viewportFrame = false,
  }) async {
    final originals = _Originals.create();
    final root = await _real(
      tester,
      () => _UnitRoot.open(
        originals,
        action,
        sourceOrigin: sourceOrigin || authoredCase,
        authoredCase: authoredCase,
        viewportFrame: viewportFrame,
      ),
    );
    addTearDown(
      () => _real(tester, () async {
        await root.close();
        return true;
      }),
    );
    final port = await _real(
      tester,
      () => authoredCase
          ? NativeDocsLiveSourceCapturePort.connectAuthoredCase(
              configuration: root.configuration,
              registry: originals.registry,
              originalEntries: originals.entries,
              authoredCaseInput: root.authoredCaseInput,
              selectedRootRaster: selectedRootRaster,
              viewportFrameInput: viewportFrame
                  ? root.viewportFrameInput
                  : null,
            )
          : sourceOrigin
          ? NativeDocsLiveSourceCapturePort.connectSourceOrigin(
              configuration: root.configuration,
              registry: originals.registry,
              originalEntries: originals.entries,
            )
          : NativeDocsLiveSourceCapturePort.connect(
              configuration: root.configuration,
              registry: originals.registry,
              originalEntries: originals.entries,
            ),
    );
    addTearDown(() => port.dispose(tester));
    return _Scenario(
      originals,
      root,
      port,
      selectedRootRaster: selectedRootRaster,
      viewportFrame: viewportFrame,
    );
  }

  Future<NativeDocsVariantRowLiveReadDelegate> start(WidgetTester tester) =>
      port.startCase(tester, originalKey: binding.key, slot: ordinal);

  Map<String, Object?> localHistory() {
    final visited = port.history()['visited']! as Map;
    final snapshot = visited[binding.key]! as Map;
    return (snapshot['localHistory']! as Map).cast<String, Object?>();
  }

  Future<_Mounted> mount(WidgetTester tester, {bool prepare = true}) async {
    final incomingSize = tester.view.physicalSize;
    final incomingDpr = tester.view.devicePixelRatio;
    addTearDown(() {
      tester.view
        ..physicalSize = incomingSize
        ..devicePixelRatio = incomingDpr;
      expect(tester.view.physicalSize, incomingSize);
      expect(tester.view.devicePixelRatio, incomingDpr);
    });
    tester.view
      ..physicalSize = const Size(800, 1200)
      ..devicePixelRatio = 1;
    final endpoint = await start(tester);
    final input = endpoint.createOriginalInput();
    final boundary = selectedRootRaster
        ? NativeDocsSelectedRootRasterBoundary(child: input.stage)
        : null;
    final content = captureHost(child: boundary ?? input.stage);
    final host = NativeDocsNormalCaptureHost(
      profile: DocsNormalCaptureProfile.originalVariantRowV1,
      child: content,
    );
    final originalApp = captureLocalizations(
      child: buildTestApp(
        host,
        theme: coui.ThemeData.fromCore(
          binding.request.descriptor['theme'] == 'dark'
              ? coui.CoreThemePresets.dark
              : coui.CoreThemePresets.light,
        ),
        surfaceStyle: coui.CoreSurfaceStyleId.values.byName(
          binding.request.descriptor['surfaceStyle']! as String,
        ),
      ),
    );
    final frameBoundary = viewportFrame
        ? NativeDocsVariantRowViewportBoundary(child: originalApp)
        : null;
    await tester.pumpWidget(frameBoundary ?? originalApp);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final body = input.bind(
      stageElement: tester.element(find.byWidget(input.stage)),
    );
    final context = NativeDocsNormalCaptureContext.bind(
      host: host,
      hostElement: tester.element(find.byWidget(host)),
      body: body,
    );
    endpoint.registerMountedBody(body);
    if (frameBoundary != null) {
      endpoint.registerViewportFrame(
        NativeDocsVariantRowViewportFrame.bind(
          input: root.viewportFrameInput,
          surface: endpoint.currentSurface,
          boundary: frameBoundary,
          boundaryElement: tester.element(find.byWidget(frameBoundary)),
        ),
      );
    }
    if (boundary != null) {
      endpoint.registerSelectedRootRaster(
        boundary: boundary,
        boundaryElement: tester.element(find.byWidget(boundary)),
      );
    }
    endpoint.readActualSource(actualPhase: 'unit-real-socket-before-proposal');
    final mounted = _Mounted(endpoint, input, body);
    addTearDown(() => mounted.unmount(tester));
    if (prepare) {
      port.preparePending(
        publishRawSource: (literal) =>
            root.writeNew('producer-raw.json', literal),
      );
      endpoint.readContext(
        normalContext: context,
        checkpoint: {
          'phase': 'unit-real-normal-mount-before-Root-pending',
          'sceneFactoryCalls': input.sceneFactoryCalls,
          'rasterAcquisitionPerformed': false,
        },
      );
    }
    return mounted;
  }
}

final class _Mounted {
  _Mounted(this.endpoint, this.input, this.body);
  final NativeDocsVariantRowLiveReadDelegate endpoint;
  final NativeDocsVariantRowBody input;
  final NativeDocsVariantRowBodyWitness body;
  bool _unmounted = false;

  Future<void> unmount(WidgetTester tester) async {
    if (_unmounted) return;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(body.stageElement.mounted, false);
    expect(body.returnElement.mounted, false);
    _unmounted = true;
  }
}

Future<T> _real<T>(WidgetTester tester, Future<T> Function() operation) async {
  final result = await tester.runAsync(operation);
  if (result == null) {
    final Object? error = tester.takeException();
    if (error != null) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    throw StateError('Unit real IO returned no result.');
  }
  return result;
}

final class _UnitRoot {
  _UnitRoot(this.directory, this.server, this.originals, this.action);
  final Directory directory;
  final ServerSocket server;
  final _Originals originals;
  final Future<void> Function(Map<String, Object?> event, _UnitRoot root)
  action;
  final events = <Map<String, Object?>>[];
  final errors = <String>[];
  Socket? _client;
  StreamSubscription<Socket>? _serverSubscription;
  StreamSubscription<String>? _clientSubscription;
  late final NativeDocsLiveSourceRootConfiguration configuration;
  late final NativeDocsAuthoredCaseInput authoredCaseInput;
  late final NativeDocsVariantRowViewportFrameInput viewportFrameInput;

  static Future<_UnitRoot> open(
    _Originals originals,
    Future<void> Function(Map<String, Object?> event, _UnitRoot root) action, {
    bool sourceOrigin = false,
    bool authoredCase = false,
    bool viewportFrame = false,
  }) async {
    // Darwin sockaddr_un is short. Record the exact owned temporary resource
    // before creating it; normal/error teardown removes only this directory.
    final directory = Directory(
      '/tmp/coui-native-live-unit-$pid-${DateTime.now().microsecondsSinceEpoch}',
    );
    if (directory.existsSync()) {
      throw StateError('Unit resource already exists.');
    }
    debugPrintSynchronously(
      jsonEncode({
        'kind': 'Native-live-unit-resource-claim',
        'path': directory.path,
        'ownerPID': pid,
        'soleReclaimOwner': 'Root',
      }),
    );
    directory.createSync();
    final address = '${directory.path}/root.sock';
    ServerSocket? server;
    try {
      server = await ServerSocket.bind(
        InternetAddress(address, type: InternetAddressType.unix),
        0,
      );
      final root = _UnitRoot(directory, server, originals, action);
      final config = root.writeNew(
        'root.json',
        jsonEncode({
          'schemaVersion': 1,
          'namespace': sourceOrigin
              ? DocsNativeSourceOriginQuery.namespace
              : DocsLiveSourceControlCommand.namespace,
          'runId': 'same-process-unit-Root-not-independent-peer-proof',
          'socketPath': address,
          'deadlineUnixMilliseconds': DateTime.now()
              .toUtc()
              .add(_kUnitControlDeadline)
              .millisecondsSinceEpoch,
          'cleanupMilliseconds': _kUnitCleanupDeadline.inMilliseconds,
          'sourceHead': 'a' * 40,
          'sourceTree': 'b' * 40,
          'manifestSha256': 'd' * 64,
          'bodyBookSha256': 'e' * 64,
          'profile': DocsNormalCaptureProfile.profileName,
        }),
      );
      root.configuration = sourceOrigin
          ? NativeDocsLiveSourceRootConfiguration.readSourceOrigin(
              path: config.path,
              sha256: docsSurfaceBytesSha256(config.readAsBytesSync()),
            )
          : NativeDocsLiveSourceRootConfiguration.read(
              path: config.path,
              sha256: docsSurfaceBytesSha256(config.readAsBytesSync()),
            );
      if (authoredCase) {
        final file = root.writeNew(
          'case-book.json',
          jsonEncode(
            DocsAuthoredVariantRowCaseBook(
              original: originals.registry.book,
            ).toJson(),
          ),
        );
        root.authoredCaseInput = NativeDocsAuthoredCaseInput.read(
          path: file.path,
          sha256: docsSurfaceBytesSha256(file.readAsBytesSync()),
          original: originals.registry.book,
        );
      }
      if (viewportFrame) {
        final file = root.writeNew(
          'viewport-frame.json',
          jsonEncode(DocsVariantRowViewportFrameSpec.originalNormalV1.toJson()),
        );
        root.viewportFrameInput = NativeDocsVariantRowViewportFrameInput.read(
          path: file.path,
          sha256: docsSurfaceBytesSha256(file.readAsBytesSync()),
        );
      }
      root._serverSubscription = server.listen((client) {
        if (root._client != null) {
          client.destroy();
          return;
        }
        root._client = client;
        unawaited(
          client.done.then<void>(
            (_) {},
            onError: (Object error) {
              root.errors.add('$error');
            },
          ),
        );
        root._clientSubscription = client
            .cast<List<int>>()
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .listen(
              (literal) {
                unawaited(root._receive(literal));
              },
              onError: (Object error) {
                root.errors.add('$error');
              },
            );
        unawaited(root.command('open'));
      });
      return root;
    } on Object {
      await server?.close();
      if (directory.existsSync()) directory.deleteSync(recursive: true);
      rethrow;
    }
  }

  Future<void> _receive(String literal) async {
    try {
      final event = (jsonDecode(literal) as Map).cast<String, Object?>();
      events.add(event);
      await action(event, this);
    } on Object catch (error) {
      errors.add('$error');
      disconnect();
    }
  }

  Future<void> command(String operation, {String? key, int? slot}) async {
    final client = _client;
    if (client == null) throw StateError('Unit Root client has not connected.');
    client.writeln(jsonEncode(_wire(operation, key: key, slot: slot)));
    await client.flush();
  }

  Future<void> queryOrigin({String? key, int? slot}) async {
    final client = _client;
    if (client == null) throw StateError('Unit Root client has not connected.');
    final binding = originals.registry.supportedCases.first;
    client.writeln(
      jsonEncode(
        DocsNativeSourceOriginQuery(
          runId: configuration.runId,
          originalKey: key ?? binding.key,
          slot:
              slot ??
              originals.entries.indexWhere((entry) => entry.key == binding.key),
        ).toJson(),
      ),
    );
    await client.flush();
  }

  Future<void> queryCase({
    bool current = false,
    bool raster = false,
    bool frame = false,
    bool logical = false,
    String? key,
    int? slot,
  }) async {
    final client = _client;
    if (client == null) throw StateError('Unit Root client has not connected.');
    final binding = originals.registry.supportedCases.first;
    client.writeln(
      jsonEncode(
        DocsNativeAuthoredCaseCommand(
          operation: logical
              ? DocsNativeAuthoredCaseOperation.captureSelectedLogicalSurface
              : frame
              ? DocsNativeAuthoredCaseOperation.captureViewportFrame
              : raster
              ? DocsNativeAuthoredCaseOperation.captureSelectedRootRaster
              : current
              ? DocsNativeAuthoredCaseOperation.requireCurrent
              : DocsNativeAuthoredCaseOperation.query,
          runId: configuration.runId,
          originalKey: key ?? binding.key,
          slot:
              slot ??
              originals.entries.indexWhere((entry) => entry.key == binding.key),
        ).toJson(),
      ),
    );
    await client.flush();
  }

  Future<void> commandBatch(List<String> operations) async {
    final client = _client;
    if (client == null) throw StateError('Unit Root client has not connected.');
    client.write(
      operations.map((operation) => '${jsonEncode(_wire(operation))}\n').join(),
    );
    await client.flush();
  }

  Map<String, Object?> _wire(String operation, {String? key, int? slot}) {
    final runLevel = operation == 'open' || operation == 'close';
    final binding = originals.registry.supportedCases.first;
    final ordinal = originals.entries.indexWhere((e) => e.key == binding.key);
    return {
      'namespace': DocsLiveSourceControlCommand.namespace,
      'operation': operation,
      'runId': configuration.runId,
      'originalKey': runLevel ? null : key ?? binding.key,
      'slot': runLevel ? null : slot ?? ordinal,
    };
  }

  File writeNew(String name, String literal) {
    final file = File('${directory.path}/$name')
      ..createSync(exclusive: true)
      ..writeAsStringSync(literal, flush: true);
    return file;
  }

  void disconnect() => _client?.destroy();

  Future<void> close() async {
    disconnect();
    await _clientSubscription?.cancel();
    await _serverSubscription?.cancel();
    await server.close();
    if (directory.existsSync()) directory.deleteSync(recursive: true);
    debugPrintSynchronously(
      jsonEncode({
        'kind': 'Native-live-unit-resource-closed',
        'path': directory.path,
        'ownerPID': pid,
        'directoryAbsent': !directory.existsSync(),
      }),
    );
  }
}

final class _Originals {
  _Originals(this.entries, this.registry);
  factory _Originals.create() {
    final scenes = readDocsScenes('button');
    final entries = <MatrixEntry>[];
    final requests = <DocsSurfaceCaptureRequest>[];
    for (final scene in scenes) {
      for (final theme in ParityTheme.values) {
        for (final style in coui.CoreSurfaceStyleId.values) {
          final key = 'button-${scene.reference}-${theme.name}-${style.name}';
          final entry = MatrixEntry(
            component: 'button',
            variant: scene.reference,
            theme: theme,
            surfaceStyle: style,
            tier: ParityTier.t1,
            probes: captureProbes(
              key: key,
              component: 'button',
              variant: scene.reference,
              flutterClassName: scene.flutterOwnerType,
              docsScene: scene,
            ),
          );
          entries.add(entry);
          requests.add(
            DocsSurfaceCaptureRequest(
              captureId: 'SYNTHETIC-same-process-Native-Root-unit',
              descriptor: entry.toJson(),
              identity: DocsSurfaceIdentity(
                quantityId: DocsCaptureSurface.quantity,
                recipeVersion: 1,
                sceneValueSha256: docsSurfaceBytesSha256(
                  utf8.encode(scene.identity),
                ),
                descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
                sourceHead: 'a' * 40,
                sourceTree: 'b' * 40,
                sharedCaseId: null,
                sharedCaseSha256: null,
              ),
              context: DocsNormalCaptureProfile.originalVariantRowV1.contextFor(
                DocsSurfaceContext(
                  themeMode: theme.name,
                  style: style.name,
                  interactionCase: 'original-initial-props',
                  semanticCheckpoint: 'unit-original-normal-context',
                  settlingPolicy: 'original-normal',
                  constraintPolicyId: 'unit-original-normal',
                  constraintParameters: <String, Object?>{},
                ),
              ),
              dependencies: {
                for (final field in PropertyField.values)
                  field: switch (field) {
                    PropertyField.borderColor => {PropertyField.borderWidthPx},
                    PropertyField.outlineOffsetPx => {
                      PropertyField.outlineWidthPx,
                    },
                    _ => <PropertyField>{},
                  },
              },
            ),
          );
        }
      }
    }
    final root = findRepoRoot();
    final book = DocsVariantRowBodyBook(
      originalBook: DocsSurfaceCaptureBook(
        manifestSha256: 'd' * 64,
        captureId: 'SYNTHETIC-same-process-Native-Root-unit',
        requests: requests,
      ),
      originalEntries: entries,
      actualManifestSha256: 'd' * 64,
      scenesByVariant: {for (final scene in scenes) scene.reference: scene},
      sources: {
        for (final origin in kDocsVariantRowBodySourcePaths.entries)
          origin.key: _readOrigin(root, origin.value),
      },
    );
    return _Originals(
      List.unmodifiable(entries),
      DocsSharedVariantRowCaseRegistry(
        book: book,
        scenesByVariant: {for (final scene in scenes) scene.reference: scene},
      ),
    );
  }

  final List<MatrixEntry> entries;
  final DocsSharedVariantRowCaseRegistry registry;
}

DocsSceneBodySource _readOrigin(Directory root, String name) {
  final bytes = File.fromUri(root.uri.resolve(name)).readAsBytesSync();
  return DocsSceneBodySource(
    repoPath: name,
    sha256: docsSurfaceBytesSha256(bytes),
    bytes: bytes.length,
  );
}
