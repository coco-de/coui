import 'dart:convert';
import 'dart:io';

import 'package:coui_core/coui_core.dart' show CoreSurfaceStyleId;
import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../../src/model/capture_motion.dart';
import '../../src/model/docs_normal_capture_context.dart';
import '../../src/model/docs_scene_body_contract.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/model/docs_variant_row_body.dart';
import '../../src/model/docs_variant_row_surface_capture.dart';
import '../../src/model/docs_variant_row_surface_transport.dart';
import '../../src/model/matrix_entry.dart';
import '../../src/model/parity_theme.dart';
import '../../src/model/parity_tier.dart';
import '../../src/model/probe_spec.dart';
import '../../src/model/property_field.dart';
import '../../src/source/docs_capture_surface.dart';
import '../../src/source/docs_variant_row_surface.dart';
import '../../src/web/ego_docs_variant_row_surface_backend.dart';
import '../../src/web/offline_tailwind_harness.dart';
import '../../src/web/web_capture_backend.dart';

// Synthetic model data only; these tests cannot establish a mounted body.
typedef _Inputs = ({
  DocsSurfaceCaptureBook book,
  List<MatrixEntry> entries,
  Map<String, DocsScene> scenes,
});

_Inputs _inputs({DocsNormalCaptureProfile? contextProfile}) {
  DocsSurfaceContext context(DocsSurfaceContext original) =>
      contextProfile?.contextFor(original) ?? original;
  final scenes = [
    for (final variant in [
      'primary',
      'secondary',
      'tonal',
      'outline',
      'ghost',
      'plain',
      'destructive',
    ])
      DocsScene(
        tag: 'VariantRow',
        attributes: {
          'component': 'button',
          'name': variant,
          'props': 'variant=$variant',
          'label': 'label-$variant',
        },
        selections: [
          PreviewSelection.properties('button', {
            'variant': variant,
          }, 'label-$variant'),
        ],
        origins: ['synthetic:VariantRow/$variant'],
      ),
    DocsScene(
      tag: 'Playground',
      attributes: {'component': 'button'},
      selections: [PreviewSelection.playground('button')],
      origins: ['synthetic:Playground'],
    ),
    DocsScene(
      tag: 'Preview',
      attributes: {'demo': 'button/states'},
      selections: [
        PreviewSelection.attributes({'demo': 'button/states'}),
      ],
      origins: ['synthetic:Preview'],
    ),
  ];
  final entries = <MatrixEntry>[];
  final requests = <DocsSurfaceCaptureRequest>[];
  for (final scene in scenes) {
    for (final theme in ParityTheme.values) {
      for (final style in CoreSurfaceStyleId.values) {
        final key = 'button-${scene.reference}-${theme.name}-${style.name}';
        final entry = MatrixEntry(
          component: 'button',
          variant: scene.reference,
          theme: theme,
          surfaceStyle: style,
          tier: ParityTier.t1,
          probes: [
            rootProbeSpec(key: key, flutterClassName: scene.flutterOwnerType),
          ],
        );
        entries.add(entry);
        requests.add(
          DocsSurfaceCaptureRequest(
            captureId: 'SYNTHETIC-original-body',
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
            context: context(
              DocsSurfaceContext(
                themeMode: theme.name,
                style: style.name,
                interactionCase: 'original-initial-props',
                semanticCheckpoint: 'synthetic-not-mounted',
                settlingPolicy: 'platform-original-unpaired',
                constraintPolicyId: 'original-normal-body',
                constraintParameters: {},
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
  return (
    book: DocsSurfaceCaptureBook(
      manifestSha256: docsSurfaceBytesSha256(
        utf8.encode(
          jsonEncode({
            'entries': entries.map((entry) => entry.toJson()).toList(),
          }),
        ),
      ),
      captureId: 'SYNTHETIC-original-body',
      requests: requests,
    ),
    entries: entries,
    scenes: {for (final scene in scenes) scene.reference: scene},
  );
}

Map<String, DocsSceneBodySource> _sources() => {
  for (final entry in kDocsVariantRowBodySourcePaths.entries)
    entry.key: DocsSceneBodySource(
      repoPath: entry.value,
      sha256: 'd' * 64,
      bytes: 1,
    ),
};
DocsVariantRowBodyBook _book(_Inputs input) => DocsVariantRowBodyBook(
  originalBook: input.book,
  originalEntries: input.entries,
  actualManifestSha256: input.book.manifestSha256,
  scenesByVariant: input.scenes,
  sources: _sources(),
);
Map<String, Object?> _copy(Object? value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, Object?>();
Map<String, Object?> _facts(DocsVariantRowBodyCase bodyCase) => {
  'normalEntry': 'renderWebScene',
  'sceneFactoryCalls': 1,
  'retainedBodyMounted': true,
  'retainedSelectionMounted': true,
  'originalSelection': bodyCase.originalScene.selections.single.toJson(),
  'stage': {'scope': 'synthetic-not-mounted'},
  'selectedReturn': {},
  'context': {},
};
DocsVariantRowBodyRow _read(DocsVariantRowBodyCase bodyCase) => bodyCase.read(
  platform: 'web',
  bodyFacts: _facts(bodyCase),
  checkpoint: {'scope': 'synthetic-not-mounted'},
);

({
  DocsVariantRowBodyBook book,
  Map<String, Object?> config,
  Map<String, Object?> head,
})
_transport({DocsNormalCaptureProfile? contextProfile}) {
  final input = _inputs(contextProfile: contextProfile);
  final book = _book(input);
  final boot = createDocsVariantRowSurfaceBootdata(
    manifest: utf8.encode(
      jsonEncode({
        'entries': input.entries.map((entry) => entry.toJson()).toList(),
      }),
    ),
    bodyBook: utf8.encode(jsonEncode(book.toJson())),
  );
  final start = boot.html.indexOf('>') + 1;
  final end = boot.html.lastIndexOf('</script>');
  return (
    book: book,
    config: {
      (contextProfile == null
          ? 'docsVariantRowSurface'
          : 'docsVariantRowContext'): {
        'schemaVersion': 1,
        'books': boot.books,
        'descriptor': input.entries.first.toJson(),
        'harnessPolicy': kDocsVariantRowSurfaceHarnessPolicy,
        'contextProfile': ?contextProfile?.name,
      },
    },
    head: _copy(jsonDecode(boot.html.substring(start, end))),
  );
}

Map<String, Object?> _packet(DocsVariantRowBodyCase bodyCase) {
  final recipe = DocsVariantRowSurfaceRecipe(
    bodyCase: bodyCase,
    scene: bodyCase.originalScene,
  );
  final source = bodyCase.originalRequest.sampled(
    platform: 'web',
    values: {PropertyField.fontSizePx: 16.25},
    unproved: {
      for (final field in PropertyField.values)
        if (field != PropertyField.fontSizePx) field: 'Synthetic wire only.',
    },
    raw: {'synthetic': true},
    ownerEvidence: {
      ...recipe.declaration(),
      'entry': 'actual-original-VariantRow-return',
    },
    actualPhase: 'ordinary-runtime-after-real-normal-readiness',
  );
  final audit = docsVariantRowSurfaceContextAudit(
    bodyCase: bodyCase,
    sourceRecord: source,
    bodyRow: null,
    platform: 'web',
    reason: 'Synthetic post-source context failure.',
  );
  return {
    'schemaVersion': 1,
    'sourceRecord': source.toJson(),
    'audit': audit.toJson(),
    'error': 'Synthetic post-source context failure.',
  };
}

void main() {
  test(
    'explicit context route retains whole roster and old route stays strict',
    () {
      final old = _transport();
      final input = _transport(
        contextProfile: DocsNormalCaptureProfile.originalVariantRowV1,
      );
      final decoded = DocsVariantRowSurfaceTransport.decodeContext(
        config: input.config,
        head: input.head,
      );
      expect(decoded.book.cases.length, old.book.cases.length);
      expect(
        decoded.book.cases.map((row) => row.originalRequest.descriptor),
        old.book.cases.map((row) => row.originalRequest.descriptor),
      );
      expect(
        decoded.book.cases.where((row) => row.supportsBody),
        hasLength(70),
      );
      expect(decoded.eventRequest.keys, hasLength(5));
      expect(
        () => DocsVariantRowSurfaceTransport.decode(
          config: input.config,
          head: input.head,
        ),
        throwsFormatException,
      );
      expect(
        () => DocsVariantRowSurfaceTransport.decodeContext(
          config: old.config,
          head: old.head,
        ),
        throwsFormatException,
      );
    },
  );

  test('decoded historical context cannot become a live consumed audit', () {
    final input = _transport(
      contextProfile: DocsNormalCaptureProfile.originalVariantRowV1,
    );
    final bodyCase = input.book.cases.firstWhere((row) => row.supportsBody);
    final literal = _packet(bodyCase);
    final source = DocsSurfaceCaptureRecord.fromJson(
      literal['sourceRecord'],
      request: bodyCase.originalRequest,
    );
    final live = DocsNormalCaptureContextReceipt(
      profile: DocsNormalCaptureProfile.originalVariantRowV1,
      request: bodyCase.originalRequest,
      sourceRecord: source,
      bodyCaseValueSha256: bodyCase.caseSha256,
      platform: 'web',
      consumed: {
        for (final key in [
          'host',
          'view',
          'stage',
          'roles',
          'locale',
          'direction',
          'textScaling',
        ])
          key: {'scope': 'synthetic-codec-only'},
      },
      checkpoint: {'frameId': null, 'sourceProofId': null},
    );
    final bodyRow = _read(bodyCase);
    final actualAudit = docsVariantRowSurfaceContextAudit(
      bodyCase: bodyCase,
      sourceRecord: source,
      bodyRow: bodyRow,
      platform: 'web',
      consumedContext: live,
    );
    expect(
      (actualAudit.toJson()['context']! as Map)['origin'],
      'actual-original-variant-row-body-web-consumed-context-v1',
    );
    literal['audit'] = actualAudit.toJson();
    literal['error'] = null;
    expect(
      decodeWebVariantRowContextLiteral(
        jsonEncode(literal),
        bodyCase: bodyCase,
        contextProfile: DocsNormalCaptureProfile.originalVariantRowV1,
      ),
      isNotNull,
    );
    expect(
      () => decodeWebVariantRowSurfaceLiteral(
        jsonEncode(literal),
        bodyCase: bodyCase,
      ),
      throwsFormatException,
    );
    final historical = DocsNormalCaptureContextReceipt.fromJson(
      live.toJson(),
      profile: DocsNormalCaptureProfile.originalVariantRowV1,
      request: bodyCase.originalRequest,
      sourceRecord: source,
      bodyCaseValueSha256: bodyCase.caseSha256,
      platform: 'web',
    );
    expect(historical.toJson(), live.toJson());
    expect(
      () => docsVariantRowSurfaceContextAudit(
        bodyCase: bodyCase,
        sourceRecord: source,
        bodyRow: bodyRow,
        platform: 'web',
        consumedContext: historical,
      ),
      throwsStateError,
    );
    final forged = live.toJson();
    forged['consumed'] = {
      for (final key in [
        'host',
        'view',
        'stage',
        'roles',
        'locale',
        'direction',
        'textScaling',
      ])
        key: {'scope': 'changed-historical-codec-only'},
    };
    final changedHistory = DocsNormalCaptureContextReceipt.fromJson(
      forged,
      profile: DocsNormalCaptureProfile.originalVariantRowV1,
      request: bodyCase.originalRequest,
      sourceRecord: source,
      bodyCaseValueSha256: bodyCase.caseSha256,
      platform: 'web',
    );
    expect(
      () => changedHistory.requireFor(
        request: bodyCase.originalRequest,
        sourceRecord: source,
        bodyCaseValueSha256: bodyCase.caseSha256,
      ),
      throwsStateError,
    );
  });

  test('normal emitter omits only canonical animation and caret overrides', () {
    final directory = Directory.systemTemp.createTempSync('normal-policy-');
    addTearDown(() => directory.deleteSync(recursive: true));
    const body = '<button data-normal-policy="original">body</button>';
    const fonts = 'font-face-policy-control';
    const icons = '<meta name="icon-policy-control">';
    const caret =
        '<style>:focus { caret-color: transparent !important; }</style>';
    final theme = ThemeConfig.defaults();
    for (final component in ['button', kFixedTimeCaptureComponents.first]) {
      final entry = MatrixEntry(
        component: component,
        variant: 'policy-control',
        theme: ParityTheme.light,
        surfaceStyle: CoreSurfaceStyleId.defaultStyle,
        tier: ParityTier.t1,
        probes: [],
      );
      final canonical = writeHarnessFile(
        entry: entry,
        bodyHtml: body,
        themeConfig: theme,
        vendoredTailwindScript: 'window.tailwind={};',
        fontFaceCss: fonts,
        iconifyHeadHtml: icons,
        harnessDir: Directory('${directory.path}/canonical-$component'),
      ).readAsStringSync();
      final normal = writeNormalDocsSurfaceHarnessFile(
        entry: entry,
        bodyHtml: body,
        themeConfig: theme,
        vendoredTailwindScript: 'window.tailwind={};',
        fontFaceCss: fonts,
        iconifyHeadHtml: icons,
        harnessDir: Directory('${directory.path}/normal-$component'),
      ).readAsStringSync();
      final freeze = kFixedTimeCaptureComponents.contains(component)
          ? kCaptureInitialAnimationCss
          : kCaptureAnimationFreezeCss;
      expect(canonical, contains('<style>$freeze</style>'));
      expect(canonical, contains(caret));
      expect(normal, isNot(contains(caret)));
      expect(normal, isNot(contains(kCaptureAnimationFreezeCss)));
      expect(normal, isNot(contains(kCaptureInitialAnimationCss)));
      expect(normal, contains(body));
      expect(normal, contains('<style>$fonts</style>\n$icons'));
      expect(
        canonical
            .replaceFirst('<style>$freeze</style>', '<style></style>')
            .replaceFirst(caret, ''),
        normal,
      );
    }
  });

  test(
    'whole raw transport preserves original descriptors and unsupported order',
    () {
      final input = _transport();
      final transport = DocsVariantRowSurfaceTransport.decode(
        config: input.config,
        head: input.head,
      );
      expect(transport.book.toJson(), input.book.toJson());
      expect(
        transport.book.cases.map((row) => row.key),
        input.book.cases.map((row) => row.key),
      );
      expect(
        transport.book.cases.where((row) => row.supportsBody),
        hasLength(70),
      );
      transport.requireEventRequest({...transport.eventRequest});
      expect(transport.eventRequest.keys, hasLength(5));
    },
  );

  test(
    'wrong namespace unknown config and foreign equal-shaped request reject',
    () {
      final input = _transport();
      final transport = DocsVariantRowSurfaceTransport.decode(
        config: input.config,
        head: input.head,
      );
      for (final field in transport.eventRequest.keys) {
        final request = {...transport.eventRequest, field: 'foreign'};
        expect(
          () => transport.requireEventRequest(request),
          throwsFormatException,
        );
      }
      expect(
        () => transport.requireEventRequest({
          ...transport.eventRequest,
          'extra': null,
        }),
        throwsFormatException,
      );
      for (final value in ['canonical-freeze', 'hide-caret']) {
        final foreignPolicy = _copy(input.config);
        final ordinary = foreignPolicy['docsVariantRowSurface']! as Map;
        final policy = _copy(ordinary['harnessPolicy']);
        policy[value == 'canonical-freeze'
                ? 'animationFreezeCss'
                : 'caretStyle'] =
            value;
        ordinary['harnessPolicy'] = policy;
        expect(
          () => DocsVariantRowSurfaceTransport.decode(
            config: foreignPolicy,
            head: input.head,
          ),
          throwsFormatException,
        );
      }
      final doublePolicyVersion = _copy(input.config);
      final doublePolicy =
          (doublePolicyVersion['docsVariantRowSurface']!
                  as Map)['harnessPolicy']
              as Map;
      doublePolicy['schemaVersion'] = 1.0;
      expect(
        () => DocsVariantRowSurfaceTransport.decode(
          config: doublePolicyVersion,
          head: input.head,
        ),
        throwsFormatException,
      );
      final head = _copy(input.head)..['quantityId'] = 'docs-frame-context-v1';
      expect(
        () => DocsVariantRowSurfaceTransport.decode(
          config: input.config,
          head: head,
        ),
        throwsFormatException,
      );
      expect(
        () => DocsVariantRowSurfaceTransport.decode(
          config: {...input.config, 'docsMeasurementFrame': {}},
          head: input.head,
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'raw byte corruption and reordered whole manifest are not normalized',
    () {
      final input = _transport();
      final head = _copy(input.head);
      (head['bodyBook']! as Map)['base64'] = base64Encode(utf8.encode('{}'));
      expect(
        () => DocsVariantRowSurfaceTransport.decode(
          config: input.config,
          head: head,
        ),
        throwsFormatException,
      );
      final nonInteger = _copy(input.config);
      final nonIntegerBooks =
          (nonInteger['docsVariantRowSurface']! as Map)['books']! as Map;
      final ref = nonIntegerBooks['manifest']! as Map;
      ref['byteLength'] = (ref['byteLength']! as int).toDouble();
      expect(
        () => DocsVariantRowSurfaceTransport.decode(
          config: nonInteger,
          head: input.head,
        ),
        throwsFormatException,
      );
      final config = _copy(input.config);
      final books = (config['docsVariantRowSurface']! as Map)['books']! as Map;
      (books['manifest']! as Map)['sha256'] = 'f' * 64;
      expect(
        () => DocsVariantRowSurfaceTransport.decode(
          config: config,
          head: input.head,
        ),
        throwsFormatException,
      );
      expect(
        () => input.book.requireOriginal(
          entries: input.book.cases.reversed.map(
            (row) => MatrixEntry.fromJson(row.originalRequest.descriptor),
          ),
          actualManifestSha256: input.book.originalBook.manifestSha256,
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'post-source context failure retains source and all17 without success',
    () {
      final input = _transport();
      final bodyCase = input.book.cases.first;
      final envelope = _packet(bodyCase);
      final packet = decodeWebVariantRowSurfaceLiteral(
        jsonEncode(envelope),
        bodyCase: bodyCase,
      )!;
      expect(packet.sourceRecord.toJson(), envelope['sourceRecord']);
      expect(packet.audit.toJson()['contextAvailability'], 'unavailable');
      expect(packet.audit.toJson()['sourceReadStatus'], 'sampled');
      expect(packet.audit.toJson()['fields'], hasLength(17));
      final failure = <String, String>{
        bodyCase.key: envelope['error']! as String,
      };
      final complete = completeDocsVariantRowSurfacePackets(
        book: input.book,
        platform: 'web',
        records: {bodyCase.key: packet},
        failures: failure,
      );
      expect(complete.first.sourceRecord.toJson(), envelope['sourceRecord']);
      expect(failure, isNotEmpty); // The outer terminal status remains failed.
      expect(complete.first.audit.toJson()['sourceAuthenticated'], false);
      expect(complete.first.audit.toJson()['pairEligible'], false);
      expect(complete, hasLength(input.book.cases.length));
    },
  );

  test('foreign source and context identities cannot enter ordinary audit', () {
    final input = _transport();
    final bodyCase = input.book.cases.first;
    final packet = _packet(bodyCase);
    final other = input.book.cases[1];
    final recipe = DocsVariantRowSurfaceRecipe(
      bodyCase: bodyCase,
      scene: bodyCase.originalScene,
    );
    final equalRequest = DocsSurfaceCaptureRequest.fromJson(
      bodyCase.originalRequest.toJson(),
    );
    expect(equalRequest.toJson(), bodyCase.originalRequest.toJson());
    expect(() => recipe.requireRequest(equalRequest), throwsStateError);

    expect(
      () => decodeWebVariantRowSurfaceLiteral(
        jsonEncode(packet),
        bodyCase: other,
      ),
      throwsFormatException,
    );
    final source = DocsSurfaceCaptureRecord.fromJson(
      packet['sourceRecord'],
      request: bodyCase.originalRequest,
    );
    expect(
      () => docsVariantRowSurfaceContextAudit(
        bodyCase: bodyCase,
        sourceRecord: source,
        bodyRow: _read(other),
        platform: 'web',
      ),
      throwsStateError,
    );
    final forged = _copy(packet);
    final event = (forged['sourceRecord']! as Map)['readEvent']! as Map;
    (event['ownerEvidence']! as Map)['recipe'] = 'authored-frame';
    expect(
      () => decodeWebVariantRowSurfaceLiteral(
        jsonEncode(forged),
        bodyCase: bodyCase,
      ),
      throwsFormatException,
    );
  });

  test('pre-source error has no fabricated record or partial null packet', () {
    final input = _transport();
    final bodyCase = input.book.cases.first;
    expect(
      decodeWebVariantRowSurfaceLiteral(
        jsonEncode({
          'schemaVersion': 1,
          'sourceRecord': null,
          'audit': null,
          'error': 'Actual source guard failure.',
        }),
        bodyCase: bodyCase,
      ),
      isNull,
    );
    for (final error in [null, '']) {
      expect(
        () => decodeWebVariantRowSurfaceLiteral(
          jsonEncode({
            'schemaVersion': 1,
            'sourceRecord': null,
            'audit': null,
            'error': error,
          }),
          bodyCase: bodyCase,
        ),
        throwsFormatException,
      );
    }
    final envelope = _packet(bodyCase)..['audit'] = null;
    expect(
      () => decodeWebVariantRowSurfaceLiteral(
        jsonEncode(envelope),
        bodyCase: bodyCase,
      ),
      throwsFormatException,
    );
  });
}
