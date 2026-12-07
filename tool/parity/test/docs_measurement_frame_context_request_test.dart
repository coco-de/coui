import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart'
    show CoreButtonShape, CoreSurfaceStyleId;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../docs_measurement_frame_context_request.dart';
import '../src/model/docs_measurement_frame.dart';
import '../src/model/docs_measurement_frame_context_request.dart';
import '../src/model/docs_surface_capture_request.dart';
import '../src/model/docs_surface_context_audit.dart';
import '../src/model/docs_surface_observation.dart';
import '../src/model/matrix_entry.dart';
import '../src/model/parity_theme.dart';
import '../src/model/parity_tier.dart';
import '../src/model/probe_spec.dart';
import '../src/model/property_field.dart';
import '../src/source/docs_capture_surface.dart';

// Entirely synthetic declaration inputs; no factory, mounted read or proof.
({DocsMeasurementFrameBook frames, List<MatrixEntry> entries}) _cohort({
  String selectedComponent = 'button',
  String? shape,
  bool declaresSharedCase = false,
}) {
  final scenes = [
    DocsScene(
      tag: 'Playground',
      attributes: {'component': selectedComponent},
      selections: [
        PreviewSelection.properties(selectedComponent, {
          'size': 'lg',
          'shape': ?shape,
        }, 'original label'),
      ],
      origins: ['synthetic:props'],
    ),
    for (var i = 1; i < 28; i++)
      DocsScene(
        tag: 'Preview',
        attributes: {'demo': 'synthetic/$i'},
        selections: [
          PreviewSelection.attributes({'demo': 'synthetic/$i'}),
        ],
        origins: ['synthetic:demo:$i'],
      ),
  ];
  final entries = <MatrixEntry>[];
  final requests = <DocsSurfaceCaptureRequest>[];
  for (final scene in scenes) {
    for (final theme in ParityTheme.values) {
      for (final style in CoreSurfaceStyleId.values) {
        final entry = MatrixEntry(
          component: 'button',
          variant: scene.reference,
          theme: theme,
          surfaceStyle: style,
          tier: ParityTier.t1,
          probes: [
            rootProbeSpec(
              key: 'button-${scene.reference}-${theme.name}-${style.name}',
              flutterClassName: scene.flutterOwnerType,
            ),
          ],
        );
        entries.add(entry);
        requests.add(
          DocsSurfaceCaptureRequest(
            captureId: 'SYNTHETIC-original',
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
              sharedCaseId: declaresSharedCase
                  ? 'synthetic-declared-case'
                  : null,
              sharedCaseSha256: declaresSharedCase ? 'f' * 64 : null,
            ),
            context: DocsSurfaceContext(
              themeMode: theme.name,
              style: style.name,
              interactionCase: 'original-initial-properties',
              semanticCheckpoint: 'synthetic-not-mounted',
              settlingPolicy: 'platform-original-unpaired',
              constraintPolicyId: 'platform-documentation-host-unpaired-v1',
              constraintParameters: {},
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
  DocsMeasurementSource source(String name) => DocsMeasurementSource(
    repoPath: 'tool/synthetic/$name.dart',
    sha256: 'c' * 64,
    symbol: name,
  );
  return (
    frames: DocsMeasurementFrameBook(
      originalBook: DocsSurfaceCaptureBook(
        manifestSha256: 'd' * 64,
        captureId: 'SYNTHETIC-original',
        requests: requests,
      ),
      originalEntries: entries,
      actualManifestSha256: 'd' * 64,
      scenesByVariant: {for (final scene in scenes) scene.reference: scene},
      recipe: DocsMeasurementFrameRecipe.closedV1(
        widthContractSource: source('width'),
        framePolicySource: source('frame'),
        backdropTokenSource: source('backdrop'),
        platformInputs: {
          for (final platform in ['flutter', 'web'])
            platform: DocsMeasurementPlatformInputs(
              selectionFactory: source('$platform-factory'),
              themeOrigin: source('$platform-theme'),
              localeOrigin: source('$platform-locale'),
              surfaceStyleOrigin: source('$platform-style'),
              backdropResolver: source('$platform-backdrop'),
            ),
        },
      ),
    ),
    entries: entries,
  );
}

Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();

void main() {
  test(
    'new declaration preserves complete original280/order/17 without relabel',
    () {
      final c = _cohort();
      final original = jsonEncode(c.frames.toJson());
      final book = DocsMeasurementFrameContextBook(
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'd' * 64,
        captureId: 'SYNTHETIC-companion',
      );
      final decoded = DocsMeasurementFrameContextBook.fromJson(
        book.toJson(),
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'd' * 64,
      );
      expect(decoded.requests, hasLength(280));
      expect(decoded.requests.map((r) => r.key), c.entries.map((e) => e.key));
      expect(
        decoded.requests.where((r) => r.unsupportedReason == null),
        hasLength(10),
      );
      for (var i = 0; i < c.entries.length; i++) {
        final request = decoded.requests[i];
        expect(request.surfaceRequest.descriptor, c.entries[i].toJson());
        expect(request.surfaceRequest.dependencies, hasLength(17));
        expect(
          request.surfaceRequest.dependencies,
          c.frames.originalBook.requests[i].dependencies,
        );
        expect(
          request.surfaceRequest.context.toJson()['constraintPolicyId'],
          'authored-measurement-frame-unpaired-v1',
        );
        expect(
          request.surfaceRequest.identity.toJson()['sharedCaseId'],
          isNull,
        );
      }
      expect(jsonEncode(c.frames.toJson()), original);
    },
  );

  test('changed original order, roster or manifest hash rejects', () {
    final c = _cohort();
    for (final entries in [c.entries.reversed, c.entries.skip(1)]) {
      expect(
        () => DocsMeasurementFrameContextBook(
          frameBook: c.frames,
          originalEntries: entries,
          actualManifestSha256: 'd' * 64,
          captureId: 'new',
        ),
        throwsFormatException,
      );
    }
    expect(
      () => DocsMeasurementFrameContextBook(
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'f' * 64,
        captureId: 'new',
      ),
      throwsFormatException,
    );
    expect(
      () => DocsMeasurementFrameContextBook(
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'd' * 64,
        captureId: c.frames.originalBook.captureId,
      ),
      throwsFormatException,
    );
  });

  test(
    'companion does not borrow an original shared-case declaration as proof',
    () {
      final c = _cohort(declaresSharedCase: true);
      final book = DocsMeasurementFrameContextBook(
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'd' * 64,
        captureId: 'new',
      );
      expect(c.frames.originalBook.requests.first.identity.hasSharedCase, true);
      expect(book.requests.first.surfaceRequest.identity.hasSharedCase, false);
      expect(book.toJson()['sourceAuthenticated'], false);
      expect(book.toJson()['pairEligible'], false);
      expect(book.toJson()['constraintCorrespondenceProved'], false);
      expect(
        book.requests.first.toJson()['originalRequestValueSha256'],
        c.frames.originalBook.requests.first.sha256,
      );
    },
  );

  test(
    'closed input links, descriptor, context, dependency and false '
    'flags reject forgery',
    () {
      final c = _cohort();
      final book = DocsMeasurementFrameContextBook(
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'd' * 64,
        captureId: 'new',
      );
      for (final change in [
        'original',
        'case',
        'descriptor',
        'context',
        'deps',
        'flag',
        'extra',
      ]) {
        final wire = _copy(book.toJson());
        final first = (wire['requests']! as List).first as Map;
        final request = first['surfaceRequest']! as Map;
        switch (change) {
          case 'original':
            first['originalRequestValueSha256'] = 'f' * 64;
          case 'case':
            first['frameCaseId'] = 'foreign';
          case 'descriptor':
            ((first['originalDescriptor']! as Map)['probes']! as List).clear();
          case 'context':
            (request['context']! as Map)['constraintPolicyId'] =
                'platform-documentation-host-unpaired-v1';
          case 'deps':
            (request['dependencies']! as Map)['paddingPx'] = ['widthPx'];
          case 'flag':
            wire['sourceAuthenticated'] = true;
          case 'extra':
            wire['expectedComponentStyle'] = 'forbidden';
        }
        expect(
          () => DocsMeasurementFrameContextBook.fromJson(
            wire,
            frameBook: c.frames,
            originalEntries: c.entries,
            actualManifestSha256: 'd' * 64,
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test(
    'outer and nested wire versions require exact integers and closed shapes',
    () {
      final c = _cohort();
      final book = DocsMeasurementFrameContextBook(
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'd' * 64,
        captureId: 'new',
      );
      for (final change in [
        'outer-double',
        'outer-string',
        'request-double',
        'identity-double',
        'outer-extra',
        'request-extra',
        'context-extra',
      ]) {
        final wire = _copy(book.toJson());
        final first = (wire['requests']! as List).first as Map;
        final request = first['surfaceRequest']! as Map;
        switch (change) {
          case 'outer-double':
            wire['schemaVersion'] = 1.0;
          case 'outer-string':
            wire['schemaVersion'] = '1';
          case 'request-double':
            request['schemaVersion'] = 1.0;
          case 'identity-double':
            (request['identity']! as Map)['recipeVersion'] = 1.0;
          case 'outer-extra':
            wire['unexpected'] = null;
          case 'request-extra':
            request['unexpected'] = null;
          case 'context-extra':
            (request['context']! as Map)['unexpected'] = null;
        }
        expect(
          () => DocsMeasurementFrameContextBook.fromJson(
            wire,
            frameBook: c.frames,
            originalEntries: c.entries,
            actualManifestSha256: 'd' * 64,
          ),
          throwsFormatException,
          reason: change,
        );
      }
    },
  );

  test(
    'unsupported and missing rows remain explicit with all17 references',
    () {
      final c = _cohort();
      final book = DocsMeasurementFrameContextBook(
        frameBook: c.frames,
        originalEntries: c.entries,
        actualManifestSha256: 'd' * 64,
        captureId: 'new',
      );
      final unsupported = book.requests.firstWhere(
        (r) => r.unsupportedReason != null,
      );
      final skipped = unsupported.unread(
        platform: 'flutter',
        status: DocsContextAuditStatus.unsupported,
        reason: unsupported.unsupportedReason!,
      );
      final audit = book.completeAudit(
        platform: 'flutter',
        records: {unsupported.key: skipped},
      );
      expect(audit.rows, hasLength(280));
      for (final row in audit.rows) {
        final wire = row.toJson();
        expect(wire['fields'], hasLength(17));
        expect(
          wire['sourceReadStatus'],
          row.key == unsupported.key ? 'unsupported' : 'unattempted',
        );
        expect(wire['sourceAuthenticated'], false);
        expect(wire['pairEligible'], false);
        expect(wire['contextAvailability'], 'unavailable');
      }
      expect(skipped.sourceRecord.readEvent, isNull);
      expect(
        () => book.requests.first.unread(
          platform: 'flutter',
          status: DocsContextAuditStatus.unsupported,
          reason: 'wrong skip',
        ),
        throwsFormatException,
      );
      expect(
        () => book.completeAudit(
          platform: 'flutter',
          records: {'foreign': skipped},
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'a frame-capable non-Button or icon-only return is not a context recipe',
    () {
      for (final c in [
        _cohort(selectedComponent: 'badge'),
        _cohort(shape: CoreButtonShape.square.name),
      ]) {
        final book = DocsMeasurementFrameContextBook(
          frameBook: c.frames,
          originalEntries: c.entries,
          actualManifestSha256: 'd' * 64,
          captureId: 'unsupported-companion',
        );
        final request = book.requests.first;
        expect(request.frameCase.supportsFrame, true);
        expect(request.unsupportedReason, isNotNull);
        final result = request.unread(
          platform: 'flutter',
          status: DocsContextAuditStatus.unsupported,
          reason: request.unsupportedReason!,
        );
        expect(result.sourceRecord.readEvent, isNull);
        expect(
          result.sourceRecord.observation.fields,
          everyElement(isA<DocsUnprovedField>()),
        );
        expect(result.audit.toJson()['sourceReadStatus'], 'unsupported');
        expect(result.audit.toJson()['contextAvailability'], 'unavailable');
      }
    },
  );

  test(
    'new CLI destination guard rejects source aliases and existing inputs',
    () {
      final tmp = Directory.systemTemp.createTempSync('coui-context-book-');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final source = Directory('${tmp.path}/source')..createSync();
      final manifest = File('${tmp.path}/manifest.json')
        ..writeAsStringSync('original');
      final frames = File('${tmp.path}/frames.json')
        ..writeAsStringSync('original frame book');
      File validate(String path) => newDocsMeasurementFrameContextOutput(
        sourceRoot: source,
        manifest: manifest,
        frameBook: frames,
        outputPath: path,
      );
      final good = validate('${tmp.path}/fresh/context.json');
      expect(good.existsSync(), false);
      expect(good.parent.existsSync(), false);
      final link = Link('${tmp.path}/alias')..createSync(source.path);
      for (final path in [
        manifest.path,
        frames.path,
        '${source.path}/context.json',
        '${link.path}/context.json',
        '${tmp.path}/missing/../source/context.json',
      ]) {
        expect(() => validate(path), throwsA(isA<FileSystemException>()));
      }
      expect(manifest.readAsStringSync(), 'original');
      expect(frames.readAsStringSync(), 'original frame book');
      expect(source.listSync(), isEmpty);
    },
  );
}
