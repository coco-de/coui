import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/markdown/repo_root.dart';
import 'package:docs_core/previews/flutter_registry.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show Element, GlobalKey, KeyedSubtree, RepaintBoundary, ValueKey, Widget;
import 'package:flutter_test/flutter_test.dart';

import '../../../../tool/parity/src/model/box_observation_source_spec.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_surface_pair.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/model/parity_theme.dart';
import '../../../../tool/parity/src/model/parity_tier.dart';
import '../../../../tool/parity/src/model/probe_spec.dart';
import '../../../../tool/parity/src/model/property_field.dart';
import '../../../../tool/parity/src/source/docs_capture_surface.dart';
import '../../../../tool/parity/src/source/playground_value_authority.dart';
import '../helpers/test_app.dart';
import 'box_padding_preview_receipts.dart';
import 'docs_surface_sidecar.dart';
import 'integer_capture.dart';
import 'parity_matrix_entry.dart';

final class _Fixture {
  _Fixture(this.root) {
    final scenes = readDocsScenes('button');
    final playground = scenes.firstWhere((s) => s.tag == 'Playground');
    final opaque = scenes.firstWhere(
      (s) => s.attributes['demo'] == 'button/states',
    );
    final inputs = [
      (playground, ParityTheme.light),
      (playground, ParityTheme.dark),
      (opaque, ParityTheme.light),
    ];
    final requests = <DocsSurfaceCaptureRequest>[];
    for (final (scene, theme) in inputs) {
      final key = 'button-${scene.reference}-${theme.name}-defaultStyle';
      final entry = MatrixEntry(
        component: 'button',
        variant: scene.reference,
        theme: theme,
        surfaceStyle: coui.CoreSurfaceStyleId.defaultStyle,
        tier: ParityTier.t2,
        probes: [
          rootProbeSpec(
            key: key,
            flutterClassName: scene.flutterOwnerType,
            boxObservationSource: scene.tag == 'Playground'
                ? BoxObservationSourceSpec.docsPlayground
                : BoxObservationSourceSpec.docsStage,
          ),
        ],
      );
      requests.add(
        DocsSurfaceCaptureRequest(
          captureId: 'native-sidecar-mechanics',
          descriptor: entry.toJson(),
          identity: DocsSurfaceIdentity(
            quantityId: DocsCaptureSurface.quantity,
            recipeVersion: 1,
            sceneValueSha256: DocsCaptureSurface(
              scene,
              sourceComponent: 'button',
            ).sceneValueSha256,
            descriptorSha256: docsSurfaceJsonSha256(entry.toJson()),
            // Synthetic Git IDs exercise the additive wire shape only. Neither
            // this unit test nor the book authenticates an actual source epoch.
            sourceHead: 'a' * 40,
            sourceTree: 'b' * 40,
            sharedCaseId: null,
            sharedCaseSha256: null,
          ),
          context: DocsSurfaceContext(
            themeMode: theme.name,
            style: 'defaultStyle',
            interactionCase: 'initial',
            semanticCheckpoint: 'unit-final-mounted-read',
            settlingPolicy: 'unit-settled',
            constraintPolicyId: 'unit-correspondence-unproved',
            constraintParameters: {},
          ),
          dependencies: {
            for (final field in PropertyField.values)
              field: switch (field) {
                PropertyField.borderColor => {PropertyField.borderWidthPx},
                PropertyField.outlineOffsetPx => {PropertyField.outlineWidthPx},
                _ => {},
              },
          },
        ),
      );
    }
    manifest = File('${root.path}/manifest.json')
      ..writeAsStringSync(
        jsonEncode({
          'entries': requests.map((r) => r.descriptor).toList(),
        }),
      );
    book = DocsSurfaceCaptureBook(
      manifestSha256: docsSurfaceBytesSha256(manifest.readAsBytesSync()),
      captureId: 'native-sidecar-mechanics',
      requests: requests,
    );
    bookFile = File('${root.path}/book.json')
      ..writeAsStringSync(jsonEncode(book.toJson()));
    entries = parseParityManifest(manifest);
  }

  final Directory root;
  late final File manifest;
  late final File bookFile;
  late final DocsSurfaceCaptureBook book;
  late final List<ParityMatrixEntry> entries;

  NativeDocsSurfaceSidecars open({String name = 'out', bool context = false}) =>
      NativeDocsSurfaceSidecars.fromEnvironment(
        manifestFile: manifest,
        sourceRoot: findRepoRoot(),
        canonicalOutput: Directory('${root.path}/canonical'),
        environment: {
          'PARITY_DOCS_SURFACE_OBSERVATIONS_OUT': '${root.path}/$name',
          'PARITY_DOCS_SURFACE_REQUEST_BOOK': bookFile.path,
          if (context)
            'PARITY_DOCS_SURFACE_CONTEXT_OUT': '${root.path}/$name-context',
        },
      )!;

  SceneValueAuthority authority(ParityMatrixEntry entry) =>
      SceneValueAuthority.fromJson(
        readPlaygroundValueAuthority(
          sourceRoot: findRepoRoot(),
          manifestFile: manifest,
          entryKey: entry.key,
          component: entry.component,
          reference: entry.variant,
        ),
      );

  File record(NativeDocsSurfaceSidecars writer, ParityMatrixEntry entry) =>
      File('${writer.output.path}/${entry.key}.flutter.docs-surface.v1.json');

  Map<String, Object?> status(
    NativeDocsSurfaceSidecars writer,
    ParityMatrixEntry entry,
  ) =>
      jsonDecode(
            File(
              '${writer.output.path}/${entry.key}.flutter.docs-surface-status.v1.json',
            ).readAsStringSync(),
          )
          as Map<String, Object?>;

  DocsSurfaceCaptureRecord read(
    NativeDocsSurfaceSidecars writer,
    ParityMatrixEntry entry,
  ) => DocsSurfaceCaptureRecord.fromJson(
    jsonDecode(record(writer, entry).readAsStringSync()),
    request: writer.requestFor(entry),
  );
}

Future<void> _capture(
  WidgetTester tester,
  _Fixture fixture,
  NativeDocsSurfaceSidecars writer,
  ParityMatrixEntry entry, {
  bool omitAuthority = false,
  bool omitReceipts = false,
  void Function()? beforeRead,
  bool comparePixelsAfterRead = false,
}) async {
  final needsReceipt = writer.needsReceipt(entry);
  final authority = needsReceipt ? fixture.authority(entry) : null;
  final manager = needsReceipt
      ? OfficialPreviewReceipts.capture(
          registry: kFlutterPreviewRegistry,
          epoch: 'unit-three-normal-builds',
        )
      : null;
  final rootKey = GlobalKey();
  final boundaryKey = GlobalKey();
  final builder = kFlutterPreviewRegistry[entry.component]!;
  final builtResults = <Widget>[];
  final builtHandles = <KeyedSubtree>[];
  var builds = 0;
  Widget build(PinnedWidth? pin) {
    final token = manager?.authorize(
      entryKey: entry.key,
      component: entry.component,
      variant: entry.variant,
      builder: builder,
      sceneValueAuthority: authority!,
    );
    builds++;
    final result = builder(entry.variant);
    final keyed = KeyedSubtree(key: rootKey, child: result);
    builtResults.add(result);
    builtHandles.add(keyed);
    if (token != null) {
      manager!.record(token: token, keyedHandle: keyed, result: result);
    }
    // Match the matrix's pinned Overlay lifecycle. buildTestApp's initial
    // OverlayEntry otherwise keeps its first child closure across rebuilds.
    return KeyedSubtree(
      key: ValueKey(pin?.width),
      child: buildTestApp(
        RepaintBoundary(
          key: boundaryKey,
          child: pin == null ? keyed : pinnedWidthBox(pin, child: keyed),
        ),
        theme: coui.ThemeData.fromCore(
          entry.dark ? coui.CoreThemePresets.dark : coui.CoreThemePresets.light,
        ),
      ),
    );
  }

  writer.started(entry);
  await tester.pumpWidget(build(null));
  await tester.pumpAndSettle();
  final image = await captureAtIntegerWidth(
    tester,
    buildApp: build,
    content: find.byKey(rootKey),
    boundaryKey: boundaryKey,
  );
  try {
    // This is the same final-return boundary used by the production matrix.
    // No intervening await/pump may borrow the first/second build's receipt.
    final mounted = rootKey.currentContext! as Element;
    expect(identical(mounted.widget, builtHandles.last), true);
    final children = <Element>[];
    mounted.visitChildren(children.add);
    expect(children, hasLength(1));
    expect(identical(children.single.widget, builtResults.last), true);
    if (manager != null) {
      final finalReceipt = manager.requireMounted(
        captureRoot: mounted,
        entryKey: entry.key,
        component: entry.component,
        variant: entry.variant,
        epoch: manager.epoch,
        sceneValueAuthority: authority!,
      )..requireCurrent();
      expect(identical(finalReceipt.result, builtResults.last), true);
      expect(identical(finalReceipt.result, builtResults.first), false);
    }
    beforeRead?.call();
    writer.captured(
      entry: entry,
      captureRoot: rootKey.currentContext! as Element,
      receipts: omitReceipts ? null : manager,
      authority: omitAuthority ? null : authority,
      sourceError: null,
      actualPhase: 'settled-runtime',
    );
    expect(builds, 3, reason: 'The observer must not replay the registry.');
    if (comparePixelsAfterRead) {
      final after = await tester.runAsync(
        () => rasterizeAtChromeHeight(
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary,
        ),
      );
      try {
        final beforeBytes = await tester.runAsync(
          () => image.toByteData(format: ui.ImageByteFormat.png),
        );
        final afterBytes = await tester.runAsync(
          () => after!.toByteData(format: ui.ImageByteFormat.png),
        );
        expect(
          afterBytes!.buffer.asUint8List(),
          beforeBytes!.buffer.asUint8List(),
        );
      } finally {
        after!.dispose();
      }
    }
  } finally {
    image.dispose();
  }
}

void main() {
  late Directory directory;
  late _Fixture fixture;
  setUp(() {
    directory = Directory.systemTemp.createTempSync('native-docs-sidecar-');
    fixture = _Fixture(directory);
  });
  tearDown(() => directory.deleteSync(recursive: true));

  test('off and legacy-only flags produce no additive output', () {
    for (final env in [
      <String, String>{},
      {'PARITY_PAIRED_BOX_OBSERVATIONS_OUT': '${directory.path}/legacy'},
    ]) {
      expect(
        NativeDocsSurfaceSidecars.fromEnvironment(
          manifestFile: fixture.manifest,
          sourceRoot: findRepoRoot(),
          environment: env,
        ),
        isNull,
      );
    }
    expect(Directory('${directory.path}/legacy').existsSync(), false);
  });

  test('full ordered original roster starts with explicit17-unproved rows', () {
    final writer = fixture.open();
    for (final entry in fixture.entries) {
      final row = fixture.read(writer, entry);
      expect(row.observation.fields, hasLength(17));
      expect(row.observation.fields.every((f) => f is DocsUnprovedField), true);
      expect(row.readEvent, null);
      expect(row.observation.localEvidence.hasReferences, false);
    }
    expect(() => fixture.open(), throwsA(isA<FileSystemException>()));
  });

  test('context-only opt-in cannot silently use the legacy skip path', () {
    final environment = {
      'PARITY_DOCS_SURFACE_CONTEXT_OUT': '${directory.path}/context-only',
    };
    expect(
      NativeDocsSurfaceSidecars.isRequested(environment: environment),
      isTrue,
    );
    expect(
      () => NativeDocsSurfaceSidecars.requireManifestForOptIn(
        null,
        environment: environment,
      ),
      throwsFormatException,
    );
    expect(
      () => NativeDocsSurfaceSidecars.fromEnvironment(
        manifestFile: fixture.manifest,
        sourceRoot: findRepoRoot(),
        environment: environment,
      ),
      throwsFormatException,
    );
  });

  test(
    'attempted failure before a read never becomes unattempted/unsupported',
    () {
      final writer = fixture.open(context: true);
      final entry = fixture.entries.first;
      // Ledger mechanics only: the stopped entry never reached sampling.
      writer
        ..started(entry)
        ..failed(entry, StateError('injected-before-source-read'));
      final context = DocsSurfaceContextAuditRow.fromJson(
        jsonDecode(
          File(
            '${directory.path}/out-context/'
            '${entry.key}.flutter.docs-context.v1.json',
          ).readAsStringSync(),
        ),
        request: writer.requestFor(entry),
        sourceRecord: fixture.read(writer, entry),
      );
      expect(context.toJson()['sourceReadStatus'], 'notCompleted');
      expect(context.toJson()['contextAvailability'], 'unavailable');
    },
  );

  testWidgets(
    'context companion preserves v1 bytes and the original full roster',
    (
      tester,
    ) async {
      final off = fixture.open(name: 'off');
      final entry = fixture.entries.first;
      await _capture(tester, fixture, off, entry);
      final originalBytes = fixture.record(off, entry).readAsBytesSync();
      final writer = fixture.open(name: 'with-context', context: true);
      await _capture(
        tester,
        fixture,
        writer,
        entry,
        comparePixelsAfterRead: true,
      );
      expect(fixture.record(writer, entry).readAsBytesSync(), originalBytes);
      final records = {
        for (final entry in fixture.entries)
          entry.key: fixture.read(writer, entry),
      };
      final rows = [
        for (final entry in fixture.entries)
          DocsSurfaceContextAuditRow.fromJson(
            jsonDecode(
              File(
                '${directory.path}/with-context-context/'
                '${entry.key}.flutter.docs-context.v1.json',
              ).readAsStringSync(),
            ),
            request: writer.requestFor(entry),
            sourceRecord: records[entry.key],
          ),
      ];
      final all = DocsSurfaceContextAuditBook(
        requests: writer.book,
        platform: 'flutter',
        rows: rows,
      );
      expect(
        DocsSurfaceContextAuditBook.fromJson(
          all.toJson(),
          requests: writer.book,
          sourceRecords: records,
        ).toJson(),
        all.toJson(),
      );
      expect(rows.first.toJson()['sourceReadStatus'], 'sampled');
      expect(rows.first.toJson()['contextAvailability'], 'available');
      final facts = rows.first.toJson()['context']! as Map<String, Object?>;
      expect(facts['platform'], 'flutter');
      expect(rows.first.toJson()['sourceAuthenticated'], isFalse);
      expect(rows.first.toJson()['pairEligible'], isFalse);
      for (final row in rows.skip(1)) {
        expect(row.toJson()['sourceReadStatus'], 'unattempted');
        expect(row.toJson()['context'], isNull);
        expect(row.toJson()['fields']! as List, hasLength(17));
      }
    },
  );

  test('missing book and mismatched full descriptor fail before capture', () {
    expect(
      () => NativeDocsSurfaceSidecars.fromEnvironment(
        manifestFile: fixture.manifest,
        sourceRoot: findRepoRoot(),
        environment: {
          'PARITY_DOCS_SURFACE_OBSERVATIONS_OUT': '${directory.path}/missing',
        },
      ),
      throwsFormatException,
    );
    final wire = fixture.book.toJson();
    (wire['requests']! as List<Object?>).removeLast();
    fixture.bookFile.writeAsStringSync(jsonEncode(wire));
    expect(() => fixture.open(), throwsFormatException);
  });

  test('explicit opt-in cannot escape through legacy missing/empty skips', () {
    final environment = {
      'PARITY_DOCS_SURFACE_OBSERVATIONS_OUT': '${directory.path}/out',
      'PARITY_DOCS_SURFACE_REQUEST_BOOK': fixture.bookFile.path,
    };
    expect(
      () => NativeDocsSurfaceSidecars.requireManifestForOptIn(
        null,
        environment: environment,
      ),
      throwsFormatException,
    );
    expect(
      () => NativeDocsSurfaceSidecars.requireManifestForOptIn(
        File('${directory.path}/missing.json'),
        environment: environment,
      ),
      throwsFormatException,
    );
    final empty = File('${directory.path}/empty.json')
      ..writeAsStringSync('{"entries":[]}');
    expect(
      () => NativeDocsSurfaceSidecars.requireManifestForOptIn(
        empty,
        environment: environment,
      ),
      throwsFormatException,
    );
    NativeDocsSurfaceSidecars.requireManifestForOptIn(null, environment: {});
  });

  for (final index in [0, 1]) {
    testWidgets(
      'independent flag records final actual normal Button, index=$index',
      (tester) async {
        final writer = fixture.open();
        final entry = fixture.entries[index];
        await _capture(
          tester,
          fixture,
          writer,
          entry,
          comparePixelsAfterRead: true,
        );
        final record = fixture.read(writer, entry);
        expect(record.readEvent, isNotNull);
        expect(record.observation.fields, hasLength(17));
        final readRaw = record.readEvent!['raw']! as Map<String, Object?>;
        final widthField = record.observation[PropertyField.outlineWidthPx];
        final offsetField = record.observation[PropertyField.outlineOffsetPx];
        debugPrint(
          'SIDECAR_FOCUS ${jsonEncode({
            'key': entry.key,
            'width': widthField.toJson(),
            'offset': offsetField.toJson(),
            'hasFocusRaw': readRaw.containsKey('exteriorFocusRing'),
            'focusRaw': readRaw['exteriorFocusRing'],
          })}',
        );
        expect(
          record.observation[PropertyField.fontSizePx],
          isA<DocsObservedField>(),
        );
        expect(
          record.observation[PropertyField.outlineWidthPx],
          isA<DocsObservedField>().having((field) => field.value, 'width', 0.0),
        );
        expect(
          record.observation[PropertyField.outlineOffsetPx],
          isA<DocsObservedField>().having(
            (field) => field.value,
            'offset',
            2.0,
          ),
        );
        expect(record.observation.localEvidence.frameId, null);
        expect(record.observation.localEvidence.sourceProofId, null);
        final request = writer.requestFor(entry);
        final gate = docsSurfacePairGate(
          expected: DocsSurfacePairRequest(
            key: request.key,
            identity: request.identity,
            context: request.context,
            dependencies: request.dependencies,
          ),
          flutter: record.observation,
          web: request
              .unproved(platform: 'web', reason: 'No Web read')
              .observation,
        );
        expect(gate.sourceAuthenticatedEligible, false);
      },
    );
  }

  testWidgets(
    'unsupported opaque scene stays unproved without source fabrication',
    (tester) async {
      final writer = fixture.open(context: true);
      final entry = fixture.entries.last;
      expect(writer.needsReceipt(entry), false);
      await _capture(tester, fixture, writer, entry);
      final record = fixture.read(writer, entry);
      expect(record.readEvent, null);
      expect(
        record.observation.fields.every((f) => f is DocsUnprovedField),
        true,
      );
      final context = DocsSurfaceContextAuditRow.fromJson(
        jsonDecode(
          File(
            '${directory.path}/out-context/'
            '${entry.key}.flutter.docs-context.v1.json',
          ).readAsStringSync(),
        ),
        request: writer.requestFor(entry),
        sourceRecord: record,
      );
      expect(context.toJson()['sourceReadStatus'], 'unsupported');
      expect(context.toJson()['context'], isNull);
    },
  );

  for (final omitAuthority in [true, false]) {
    testWidgets('supported missing source/receipt is infra ($omitAuthority)', (
      tester,
    ) async {
      final writer = fixture.open(context: true);
      final entry = fixture.entries.first;
      try {
        await _capture(
          tester,
          fixture,
          writer,
          entry,
          omitAuthority: omitAuthority,
          omitReceipts: !omitAuthority,
        );
        fail('Missing supported source must not become canonical success.');
      } on Object catch (error) {
        expect(
          error,
          isA<StateError>().having(
            (e) => e.message,
            'code',
            'DOCS_SURFACE_MISSING_SOURCE_AUTHORITY_OR_RECEIPT',
          ),
        );
        final beforeFailureCallback =
            jsonDecode(
                  File(
                    '${directory.path}/out-context/'
                    '${entry.key}.flutter.docs-context.v1.json',
                  ).readAsStringSync(),
                )
                as Map<String, Object?>;
        expect(beforeFailureCallback['sourceReadStatus'], 'notCompleted');
        writer.failed(entry, error);
      }
      expect(
        fixture
            .read(writer, entry)
            .observation
            .fields
            .every((f) => f is DocsUnprovedField),
        true,
      );
      final status = fixture.status(writer, entry);
      expect(status['sourceReadFailure'], isNotNull);
      expect(status['sidecarWriteFailure'], null);
      expect(status['canonicalCaptureOrArtifactFailure'], null);
      final context = DocsSurfaceContextAuditRow.fromJson(
        jsonDecode(
          File(
            '${directory.path}/out-context/'
            '${entry.key}.flutter.docs-context.v1.json',
          ).readAsStringSync(),
        ),
        request: writer.requestFor(entry),
        sourceRecord: fixture.read(writer, entry),
      );
      expect(context.toJson()['sourceReadStatus'], 'notCompleted');
      expect(context.toJson()['context'], isNull);
    });
  }

  testWidgets('later real canonical write failure does not erase a real read', (
    tester,
  ) async {
    final writer = fixture.open();
    final entry = fixture.entries.first;
    await _capture(tester, fixture, writer, entry);
    final original = fixture.record(writer, entry).readAsBytesSync();
    final blocked = Directory('${directory.path}/canonical.json')..createSync();
    try {
      File(blocked.path).writeAsStringSync('canonical output');
      fail('The directory must block the file write.');
    } on FileSystemException catch (error) {
      writer.failed(entry, error);
    }
    expect(fixture.record(writer, entry).readAsBytesSync(), original);
    expect(fixture.status(writer, entry)['state'], 'failed');
    expect(fixture.status(writer, entry)['actualReadExists'], true);
    expect(fixture.status(writer, entry)['primaryReadDurablyWritten'], true);
    expect(
      fixture.status(writer, entry)['canonicalCaptureOrArtifactFailure'],
      isNotNull,
    );
    expect(fixture.status(writer, entry)['sourceReadFailure'], null);
    final untouched = fixture.read(writer, fixture.entries[1]);
    expect(untouched.readEvent, null);
    expect(
      (untouched.observation.fields.first as DocsUnprovedField).reason,
      contains('Unattempted'),
    );
  });

  testWidgets(
    'a companion I/O failure preserves the already-written actual v1 read',
    (tester) async {
      final writer = fixture.open(context: true);
      final entry = fixture.entries.first;
      final path =
          '${directory.path}/out-context/'
          '${entry.key}.flutter.docs-context.v1.json';
      try {
        await _capture(
          tester,
          fixture,
          writer,
          entry,
          beforeRead: () {
            File(path).deleteSync();
            Directory(path).createSync();
          },
        );
        fail('The directory must block only the companion write.');
      } on FileSystemException catch (error) {
        writer.failed(entry, error);
      }
      final record = fixture.read(writer, entry);
      expect(record.readEvent, isNotNull);
      final stage = DocsSurfaceContextAuditRow.fromJson(
        jsonDecode(File('$path.writing').readAsStringSync()),
        request: writer.requestFor(entry),
        sourceRecord: record,
      );
      expect(stage.toJson()['sourceReadStatus'], 'sampled');
      expect(stage.toJson()['context'], isNotNull);
      final status = fixture.status(writer, entry);
      expect(status['actualReadExists'], isTrue);
      expect(status['primaryReadDurablyWritten'], isTrue);
      expect(status['sidecarWriteFailure'], isNotNull);
      expect(status['sourceReadFailure'], isNull);
    },
  );

  testWidgets(
    'failed primary sidecar write retains actual event in stage/status',
    (tester) async {
      final writer = fixture.open();
      final entry = fixture.entries.first;
      try {
        await _capture(
          tester,
          fixture,
          writer,
          entry,
          beforeRead: () {
            fixture.record(writer, entry).deleteSync();
            Directory(fixture.record(writer, entry).path).createSync();
          },
        );
        fail('The directory must block the atomic replacement.');
      } on FileSystemException catch (error) {
        writer.failed(entry, error);
      }
      final stage = File('${fixture.record(writer, entry).path}.writing');
      final retained = DocsSurfaceCaptureRecord.fromJson(
        jsonDecode(stage.readAsStringSync()),
        request: writer.requestFor(entry),
      );
      expect(retained.readEvent, isNotNull);
      final status = fixture.status(writer, entry);
      expect(status['actualReadExists'], true);
      expect(status['primaryReadDurablyWritten'], false);
      expect(status['readEventRetainedAfterPrimaryWriteFailure'], isNotNull);
      expect(status['sidecarWriteFailure'], isNotNull);
      expect(status['sourceReadFailure'], null);
      expect(status['canonicalCaptureOrArtifactFailure'], null);
    },
  );
}
