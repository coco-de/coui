import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:docs_core/internal/preview/scene_file.dart'
    show resolveDocsScene;
import 'package:docs_core/internal/preview/scenes.dart' show docsScenePrefix;
import 'package:docs_core/markdown/repo_root.dart' show findRepoRoot;

import '../model/box_observation_source_spec.dart';
import '../model/capture_surface.dart' show kCaptureAvailableWidthPx;
import '../model/docs_scene_frame_context.dart';
import '../model/matrix_entry.dart';
import '../source/playground_value_authority.dart'
    show preparePlaygroundNavigationReceipt;
import 'client_box_source_protocol.dart';
import 'docs_button_client_paint_binding.dart';
import 'docs_button_ssr_paint_binding.dart';
import 'docs_card_registry_binding.dart';
import 'docs_normal_variant_row_source.dart';
import 'docs_owned_child_layout_probe.dart';
import 'docs_playground_binding.dart';
import 'docs_size_binding.dart';
import 'docs_size_ssr_source.dart';
import 'ego_capture_backend.dart';
import 'runtime_capture.dart';
import 'web_capture_backend.dart';

/// An opt-in normal-document frame raster. This does not read the component
/// fields, reuse an inset value as pixels, or establish paired coordinates.
/// The existing normal author and binding remain the only owner resolver.
Future<Map<String, Object?>> captureEgoDocsLogicalFrame({
  required MatrixEntry entry,
  required int space,
  required String page,
  required Directory workDir,
  required ThemeConfig themeConfig,
  required String vendoredTailwindScript,
  required String fontFaceCss,
  required String iconifyHeadHtml,
  File? sourceManifest,
  int timeoutMs = 30000,
  bool normalVariantRow = false,
  bool ownedChildLayout = false,
  bool ssrButtonPaintRoots = false,
  bool clientButtonPaintRoots = false,
  DocsSceneFrameContextProfile? contextProfile,
}) async {
  if (space <= 0 ||
      page.isEmpty ||
      timeoutMs <= 0 ||
      entry.probes.length != 1 ||
      entry.probes.single.role != 'root' ||
      !entry.variant.startsWith(docsScenePrefix)) {
    throw const FormatException('One original documentation root is required.');
  }
  final source = entry.probes.single.boxObservationSource;
  final scene = resolveDocsScene(entry.component, entry.variant);
  if (ownedChildLayout && scene.tag != 'SizeSpec' && scene.tag != 'Card') {
    throw const FormatException(
      'Owned child layout supports SizeSpec/Card only.',
    );
  }
  if (ssrButtonPaintRoots &&
      (ownedChildLayout ||
          entry.component != 'button' ||
          !const {'SizeSpec', 'Card'}.contains(scene.tag))) {
    throw const FormatException(
      'Button SSR roots require a separate original SizeSpec/Card diagnostic.',
    );
  }
  if (clientButtonPaintRoots &&
      (ownedChildLayout ||
          ssrButtonPaintRoots ||
          entry.component != 'button' ||
          !const {'SizeSpec', 'Card'}.contains(scene.tag))) {
    throw const FormatException(
      'Client Button roots require a separate original SizeSpec/Card diagnostic.',
    );
  }
  if (normalVariantRow && scene.tag != 'VariantRow') {
    throw const FormatException('The normal wrapper path is VariantRow-only.');
  }
  final eligible = switch (source) {
    BoxObservationSourceSpec.docsPlayground => scene.tag == 'Playground',
    BoxObservationSourceSpec.docsStage => const [
      'Preview',
      'VariantRow',
      'Anatomy',
    ].contains(scene.tag),
    BoxObservationSourceSpec.docsSizePreview => scene.tag == 'SizeSpec',
    BoxObservationSourceSpec.wholeDocCard => scene.tag == 'Card',
    _ => false,
  };
  if (!eligible || source == null) {
    throw const FormatException('No declared normal-document frame binding.');
  }
  if (FileSystemEntity.typeSync(workDir.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw StateError('The frame work directory must be fresh.');
  }
  workDir.createSync(recursive: true);
  final client = clientButtonPaintRoots || requiresClientCapture(entry);
  final clientSource = clientBoxSourceDescriptor(
    entry,
    additiveBoxObservations: true,
    clientButtonPaintRoots: clientButtonPaintRoots,
  );
  if (clientButtonPaintRoots && clientSource == null) {
    throw StateError('The original client Button root descriptor is missing.');
  }
  Map<String, Object?>? ssrSource;
  Map<String, Object?>? buttonPaintSource;
  Map<String, String>? route;
  var requiredKind = clientButtonPaintRoots
      ? null
      : requiredDocsSizeSsrKind(entry);
  final harness = await prepareWebCaptureHarness(
    entry: entry,
    normalVariantRow: normalVariantRow,
    clientButtonPaintRoots: clientButtonPaintRoots,
    sceneFrameContext: contextProfile,
    themeConfig: themeConfig,
    vendoredTailwindScript: vendoredTailwindScript,
    fontFaceCss: fontFaceCss,
    iconifyHeadHtml: iconifyHeadHtml,
    harnessDir: workDir,
    onCurrentBoxSource: client ? null : (value) => ssrSource = value,
    onCurrentDocsButtonPaintSource: ssrButtonPaintRoots
        ? (value) => buttonPaintSource = value
        : null,
    onDocumentationSceneRoute: client
        ? null
        : (value, kind) {
            route = value;
            requiredKind = kind;
          },
  );
  if (ssrButtonPaintRoots &&
      (buttonPaintSource == null || buttonPaintSource!.containsKey('error'))) {
    throw StateError('The original Button SSR roots were not observed.');
  }
  final payload = client
      ? <String, Object?>{
          'key': entry.key,
          'component': entry.component,
          'variant': entry.variant,
          'width': kCaptureAvailableWidthPx,
          'scene': scene.toJson(),
          'currentClientBoxSource': ?clientSource,
          if (contextProfile != null)
            'sceneFrameContext': DocsSceneFrameContextProfile.name,
        }
      : null;
  final url = harness.absolute.uri.replace(
    fragment: payload == null ? null : jsonEncode(payload),
  );
  Map<String, Object?>? navigation;
  if (source == BoxObservationSourceSpec.docsPlayground) {
    if (sourceManifest == null || payload == null) {
      throw const FormatException('Actual client navigation source required.');
    }
    navigation = preparePlaygroundNavigationReceipt(
      sourceRoot: findRepoRoot(),
      manifestFile: sourceManifest,
      navigationURL: url,
      actualRuntimePayload: payload,
    );
  }
  final selector = normalVariantRow && scene.tag == 'VariantRow'
      ? docsNormalVariantRowSelector(entry)
      : entry.probes.single.webSelector;
  final request = <String, Object?>{
    'requested': true,
    'selector': selector,
    'layoutSelector': selector,
    'source': source.toJson(),
    'runtimeOperationReceipt': navigation,
    'currentSsrSource': ssrSource == null
        ? null
        : {
            ...ssrSource!,
            'harnessURL': '$url',
          },
    'requiredCurrentSsrKind': requiredKind,
    'currentClientBoxSource': clientSource,
    if (buttonPaintSource != null)
      'currentDocsButtonPaintSource': {
        ...buttonPaintSource!,
        'harnessURL': '$url',
      },
    if (route != null) ...{
      'documentationSceneTag': scene.tag,
      'documentationSceneRoute': route,
    },
  };
  final geometry = File('${workDir.path}/geometry.json');
  final clips = File('${workDir.path}/clips.json');
  final result = File('${workDir.path}/result.json');
  final cancel = File('${workDir.path}/cancel.json');
  final cleanup = File('${workDir.path}/cleanup.json');
  final deadline = DateTime.now().add(Duration(milliseconds: timeoutMs * 3));
  final instructions = File('${workDir.path}/instructions.json')
    ..writeAsStringSync(
      jsonEncode({
        'space': space,
        'page': page,
        'url': '$url',
        'entryKey': entry.key,
        'logicalUnitId': source.logicalUnitId,
        'sceneTag': scene.tag,
        if (contextProfile != null)
          'sceneFrameContext': contextProfile.toJson(),
        'timeoutMs': timeoutMs,
        'softDeadlineEpochMs': deadline.millisecondsSinceEpoch,
        'cleanupCallTimeoutMs': 2000,
        'cancelPath': cancel.absolute.path,
        'geometryPath': geometry.absolute.path,
        'clipsPath': clips.absolute.path,
        'pngPath': '${workDir.absolute.path}/frame.png',
        'resultPath': result.absolute.path,
        'cleanupPath': cleanup.absolute.path,
        'request': request,
        'binding': clientButtonPaintRoots
            ? docsButtonClientPaintRasterBindingScript
            : ssrButtonPaintRoots
            ? docsButtonSsrPaintRasterBindingScript
            : ownedChildLayout
            ? docsOwnedChildLayoutRasterBindingScript
            : docsLogicalFrameRasterBindingScript,
        // This marker is emitted by the actual client factory. The binding
        // requires its typed owner exchange after the normal asset barriers,
        // before any CSS/rectangle read; SSR markup cannot provide that lease.
        'runtimeReady': clientButtonPaintRoots
            ? '''
() => {
const nodes = [...document.querySelectorAll('[data-parity-client-key]')]
  .filter(node => node.getAttribute('data-parity-client-key') === ${jsonEncode(entry.key)});
if (nodes.length !== 1 || !nodes[0].isConnected) return false;
const readiness = nodes[0].getAttribute('data-parity-client-button-ready');
if (readiness === 'failed') throw Error('DOCS_BUTTON_CLIENT_INITIALIZATION_FAILED');
return readiness === ${jsonEncode(entry.key)};
}'''
            : client
            ? runtimeCaptureReadyPredicate(entry, kCaptureAvailableWidthPx)
            : null,
        'fonts': kCaptureFontsReadyScript,
        'images': kCaptureImageDecodeScript,
        'twoFrames': kCaptureTwoFramesScript,
      }),
      flush: true,
    );
  final worker =
      File(
        '${findRepoRoot().path}/tool/parity/src/web/'
        'ego_docs_logical_frame_raster_worker.mjs',
      ).readAsStringSync().replaceAll(
        '__INSTRUCTIONS__',
        jsonEncode(instructions.absolute.path),
      );
  final process = await Process.start('ego-browser', ['nodejs']);
  final stdout = _saveFrameLog(
    process.stdout,
    File('${workDir.path}/worker.stdout.log'),
  );
  final stderr = _saveFrameLog(
    process.stderr,
    File('${workDir.path}/worker.stderr.log'),
  );
  Object? stdinError;
  try {
    process.stdin.write(worker);
    await process.stdin.close();
  } on Object catch (error) {
    stdinError = error;
  }
  final outcome = await superviseEgoCaptureWorker(
    process: process,
    entry: entry,
    geometry: geometry,
    clips: clips,
    cancel: cancel,
    cleanup: cleanup,
    receipt: File('${workDir.path}/parent-control.json'),
    softDeadline: deadline,
    terminationMode: EgoWorkerTerminationMode.termOnly,
    geometryResponse: (actual) => egoCaptureClips(
      entry: entry,
      boxes: (actual['boxes']! as Map).cast<String, Object?>(),
    ),
  );
  final logErrors = await Future.wait([stdout, stderr]);
  final raw = result.existsSync()
      ? (jsonDecode(result.readAsStringSync()) as Map).cast<String, Object?>()
      : null;
  if (stdinError != null ||
      outcome.exitCode != 0 ||
      outcome.cancelled ||
      outcome.hardKilled ||
      raw?['captureComplete'] != true ||
      logErrors.any((error) => error != null)) {
    throw StateError(
      'Normal docs frame failed: '
      'stdin=$stdinError; worker=${raw?['failure']}; logs=$logErrors; '
      'retained raw files: ${workDir.path}',
    );
  }
  if (ownedChildLayout) {
    final before = raw!['before'];
    final diagnostic = before is Map ? before['ownedChildLayout'] : null;
    if (diagnostic is! Map) {
      throw StateError('The original owned child diagnostic is missing.');
    }
    File('${workDir.path}/owned-child-layout.json')
      ..createSync(exclusive: true)
      ..writeAsStringSync(jsonEncode(diagnostic), flush: true);
  }
  if (ssrButtonPaintRoots) {
    final before = raw!['before'];
    final diagnostic = before is Map ? before['buttonPaintRoots'] : null;
    if (diagnostic is! Map) {
      throw StateError('The original Button root diagnostic is missing.');
    }
    File('${workDir.path}/button-paint-roots.json')
      ..createSync(exclusive: true)
      ..writeAsStringSync(jsonEncode(diagnostic), flush: true);
  }
  if (clientButtonPaintRoots) {
    final before = raw!['before'];
    final diagnostic = before is Map ? before['clientButtonPaintRoots'] : null;
    if (diagnostic is! Map) {
      throw StateError(
        'The original client Button root diagnostic is missing.',
      );
    }
    File('${workDir.path}/client-button-paint-roots.json')
      ..createSync(exclusive: true)
      ..writeAsStringSync(jsonEncode(diagnostic), flush: true);
  }
  return Map.unmodifiable(raw!);
}

Future<String?> _saveFrameLog(Stream<List<int>> stream, File file) async {
  IOSink? sink;
  try {
    sink = file.openWrite();
    await for (final chunk in stream) {
      sink.add(chunk);
      await sink.flush();
    }
    await sink.close();
    return null;
  } on Object catch (error) {
    try {
      await sink?.close();
    } on Object catch (closeError) {
      return '$error; close=$closeError';
    }
    return '$error';
  }
}

/// Keep the selected real node and the original existing validator in-realm.
/// No wrapper walking, style values, marker interiors or inferred replacement.
String get docsLogicalFrameRasterBindingScript =>
    docsLogicalFrameRasterLeaseScript('''
  const binders = {
    'documentation-playground-stage': $docsPlaygroundRequestBindingScript,
    'registry-scene-frame': $docsCardRegistryRequestBindingScript,
    'documentation-size-preview-frame': $docsSizeRequestBindingScript,
    'whole-documentation-card': $docsCardRegistryRequestBindingScript
  };
  const allowed = {
    'documentation-playground-stage':['Playground'],
    'registry-scene-frame':['Preview','VariantRow','Anatomy'],
    'documentation-size-preview-frame':['SizeSpec'],
    'whole-documentation-card':['Card']
  };
  if (!Object.hasOwn(binders,logicalUnitId) ||
      !allowed[logicalUnitId].includes(sceneTag) ||
      request?.source?.logicalUnitId!==logicalUnitId)
    throw Error('DOCS_LOGICAL_FRAME_UNSUPPORTED');
  const binding=binders[logicalUnitId](request);
  if (binding.error || binding.applied!==true ||
      typeof binding.validateCurrentBinding!=='function')
    throw Error(binding.error || 'DOCS_LOGICAL_FRAME_UNPROVED');
''');

/// Shared held-root geometry/PNG guard; only the original owner resolver varies.
String docsLogicalFrameRasterLeaseScript(
  String ownerBinding, {
  String readFields = '',
  String finishBinding = '',
}) =>
    '''
(request, logicalUnitId, sceneTag, contextProfile) => {
$ownerBinding  const root=binding.frameSource;
  if (!(root instanceof Element) || root!==binding.fieldUnitElement)
    throw Error('DOCS_LOGICAL_FRAME_OWNER_REQUIRED');
  const rect=Element.prototype.getBoundingClientRect;
  const documentRoot=document.documentElement;
  const contextRead=()=>{
    if(!contextProfile)return null;
    if(document.documentElement!==documentRoot)
      throw Error('DOCS_SIX_CONTEXT_DOCUMENT_CHANGED');
    let language=null;
    for(let current=root;current;current=current.parentElement){
      const value=current.getAttribute('lang');
      if(value!==null){language=value;break;}
    }
    const direction=getComputedStyle(root).direction;
    const visual=visualViewport;
    if(innerWidth!==contextProfile.view.logicalWidth ||
       innerHeight!==contextProfile.view.logicalHeight ||
       devicePixelRatio!==contextProfile.view.devicePixelRatio ||
       !visual || visual.scale!==1 || visual.offsetLeft!==0 ||
       visual.offsetTop!==0 || language!==contextProfile.localeTag ||
       direction!==contextProfile.direction ||
       documentRoot.getAttribute('lang')!==contextProfile.localeTag ||
       documentRoot.getAttribute('dir')!==contextProfile.direction)
      throw Error('DOCS_SIX_CONTEXT_PROFILE_NOT_CONSUMED');
    return {profile:contextProfile,documentLanguage:language,direction,
      visual:{width:visual.width,height:visual.height,scale:visual.scale,
        offsetLeft:visual.offsetLeft,offsetTop:visual.offsetTop},
      usedParagraphLocaleOrScalerProved:false,
      existingAnimationAndTextScalingPoliciesUnchanged:true};
  };
  let closed=false, held;
  const read=()=>{
    if(closed || binding.frameSource!==root || binding.fieldUnitElement!==root ||
       !binding.validateCurrentBinding() || !root.isConnected)
      throw Error('DOCS_LOGICAL_FRAME_SOURCE_CHANGED');
    const r=rect.call(root);
    const value={logicalUnitId,sceneTag,$readFields
      rect:{x:r.x,y:r.y,width:r.width,height:r.height},
      scroll:{x:scrollX,y:scrollY},
      viewport:{width:innerWidth,height:innerHeight,dpr:devicePixelRatio},
      ...(contextProfile?{declaredContext:contextRead()}:{})};
    if(![r.x,r.y,r.width,r.height,scrollX,scrollY,innerWidth,innerHeight,
         devicePixelRatio].every(Number.isFinite) ||
       r.width<=0 || r.height<=0 || devicePixelRatio<=0 ||
       !binding.validateCurrentBinding() || closed)
      throw Error('DOCS_LOGICAL_FRAME_CURRENT_GEOMETRY_REQUIRED');
    const json=JSON.stringify(value);
    if(held!==undefined && json!==held)
      throw Error('DOCS_LOGICAL_FRAME_GEOMETRY_CHANGED');
    return json;
  };
  held=read();
  return Object.freeze({root,read,
    finish:()=>{try{return read();}finally{closed=true;$finishBinding}}});
}
''';
