import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart' show ThemeConfig;
import 'package:crypto/crypto.dart';
import 'package:docs_core/internal/preview/scene_file.dart'
    show resolveDocsScene;

import '../model/capture_surface.dart' show kCaptureAvailableWidthPx;
import '../model/docs_original_button_role_capture.dart';
import '../model/docs_scene_frame_context.dart';
import '../model/matrix_entry.dart';
import '../source/docs_original_button_role.dart';
import 'client_box_source_protocol.dart';
import 'docs_normal_variant_row_source.dart';
import 'docs_original_button_role_binding.dart';
import 'ego_capture_backend.dart';
import 'web_capture_backend.dart';

/// A late source/worker/cleanup failure never discards a sealed local DTO.
/// [capture] remains historical data. This exception never represents a
/// successful read.
final class DocsOriginalButtonRoleCaptureFailure implements Exception {
  const DocsOriginalButtonRoleCaptureFailure(this.cause, this.capture);
  final Object cause;
  final DocsOriginalButtonRoleCapture? capture;
  @override
  String toString() => 'Original Button role capture failed: $cause';
}

Future<DocsOriginalButtonRoleCapture> captureDocsOriginalButtonRoles({
  required DocsOriginalButtonRoleCase roleCase,
  required MatrixEntry entry,
  required int space,
  required String page,
  required Directory workDir,
  required ThemeConfig themeConfig,
  required String vendoredTailwindScript,
  required String fontFaceCss,
  required String iconifyHeadHtml,
  required File egoHelper,
  required String egoHelperSha256,
  DocsSceneFrameContextProfile? contextProfile,
  bool originalButtonRoleSourceOrigin = false,
  int timeoutMs = 20000,
}) async {
  roleCase.requireCurrent();
  roleCase.originalRequest.requireEntry(entry);
  final scene = resolveDocsScene(entry.component, entry.variant);
  final actualCase = roleCase.forActualScene(scene);
  if (space <= 0 ||
      page.isEmpty ||
      timeoutMs <= 0 ||
      entry.component != 'button' ||
      entry.probes.length != 1 ||
      entry.probes.single.role != 'root') {
    throw const FormatException(
      'One owned original Button role capture required.',
    );
  }
  final normalRow = scene.tag == 'VariantRow'
      ? DocsNormalVariantRowSource.read(entry, scene)
      : null;
  final source = normalRow == null
      ? clientBoxSourceDescriptor(
          entry,
          additiveBoxObservations: true,
          clientButtonPaintRoots: true,
        )
      : clientDocsButtonPaintSourceDescriptor(
          entry,
          originalVariantRowRoles: true,
        );
  if (source == null) throw StateError('Original client descriptor required.');
  void requireHelper() {
    normalRow?.requireCurrent();
    if (FileSystemEntity.typeSync(egoHelper.path, followLinks: false) !=
            FileSystemEntityType.file ||
        sha256.convert(egoHelper.readAsBytesSync()).toString() !=
            egoHelperSha256) {
      throw StateError('Pinned actual Ego helper changed.');
    }
  }

  requireHelper();
  if (FileSystemEntity.typeSync(workDir.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw StateError('Original role work directory must be fresh.');
  }
  workDir.createSync(recursive: true);
  final harness = await prepareWebCaptureHarness(
    entry: entry,
    themeConfig: themeConfig,
    vendoredTailwindScript: vendoredTailwindScript,
    fontFaceCss: fontFaceCss,
    iconifyHeadHtml: iconifyHeadHtml,
    harnessDir: workDir,
    clientButtonPaintRoots: true,
    originalVariantRowRoles: normalRow != null,
    sceneFrameContext: contextProfile,
  );
  final payload = <String, Object?>{
    'key': entry.key,
    'component': entry.component,
    'variant': entry.variant,
    'width': kCaptureAvailableWidthPx,
    'scene': scene.toJson(),
    'currentClientBoxSource': source,
    'originalButtonRoleCase': actualCase.toJson(),
    if (originalButtonRoleSourceOrigin) 'originalButtonRoleSourceOrigin': true,
    if (normalRow != null)
      'normalOriginalVariantRowInput': normalRow.toOriginalClientJson(),
    if (contextProfile != null)
      'sceneFrameContext': DocsSceneFrameContextProfile.name,
  };
  final url = harness.absolute.uri.replace(fragment: jsonEncode(payload));
  final deadline = DateTime.now().add(Duration(milliseconds: timeoutMs * 3));
  final cancel = File('${workDir.path}/cancel.json');
  final cleanup = File('${workDir.path}/cleanup.json');
  final result = File('${workDir.path}/result.json');
  final instructions = File('${workDir.path}/instructions.json')
    ..createSync(exclusive: true)
    ..writeAsStringSync(
      jsonEncode({
        'space': space,
        'page': page,
        'url': '$url',
        'entryKey': entry.key,
        'timeoutMs': timeoutMs,
        'softDeadlineEpochMs': deadline.millisecondsSinceEpoch,
        'cleanupCallTimeoutMs': 2000,
        'cancelPath': cancel.absolute.path,
        'cleanupPath': cleanup.absolute.path,
        'resultPath': result.absolute.path,
        'request': actualCase.toJson(),
        'binding': docsOriginalButtonRoleBindingScript,
        if (originalButtonRoleSourceOrigin)
          'sourceOriginBinding':
              docsOriginalButtonRoleSourceOriginBindingScript,
        if (originalButtonRoleSourceOrigin)
          'sourceOriginHistoryBinding':
              docsOriginalButtonRoleSourceOriginHistoryBindingScript,
        if (contextProfile != null)
          'sceneFrameContext': contextProfile.toJson(),
        'runtimeReady':
            '''
() => {
const nodes = [...document.querySelectorAll('[data-parity-client-key]')]
  .filter(n => n.getAttribute('data-parity-client-key') === ${jsonEncode(entry.key)});
if(nodes.length!==1 || !nodes[0].isConnected)return false;
const ready=nodes[0].getAttribute('data-parity-client-button-ready');
if(ready==='failed')throw Error('DOCS_BUTTON_CLIENT_INITIALIZATION_FAILED');
return ready===${jsonEncode(entry.key)};
}''',
        'fonts': kCaptureFontsReadyScript,
        'images': kCaptureImageDecodeScript,
        'twoFrames': kCaptureTwoFramesScript,
      }),
      flush: true,
    );
  DocsOriginalButtonRoleCapture? historical;
  Object? historyError;
  String? historicalSourceOriginLiteral;
  String? historicalSourceOriginHistoryLiteral;
  Object? sourceOriginHistoryError;
  void retainHistory() {
    if (!result.existsSync()) return;
    try {
      final raw = jsonDecode(result.readAsStringSync()) as Map;
      final literal = raw['captureLiteral'];
      if (literal is String) {
        historical = DocsOriginalButtonRoleCapture.fromJson(
          jsonDecode(literal),
          roleCase: roleCase,
          platform: 'web',
        );
      }
    } on Object catch (error) {
      historyError = error;
    }
    if (originalButtonRoleSourceOrigin) {
      try {
        final raw = jsonDecode(result.readAsStringSync()) as Map;
        final literal = raw['sourceOriginLiteral'];
        if (literal != null) {
          if (literal is! String ||
              jsonDecode(literal) is! Map<String, Object?>) {
            throw const FormatException(
              'Source-origin object literal required.',
            );
          }
          if (historicalSourceOriginLiteral != null &&
              historicalSourceOriginLiteral != literal) {
            throw StateError('Historical source-origin literal changed.');
          }
          if (historicalSourceOriginLiteral == null) {
            File('${workDir.path}/source-origin.json')
              ..createSync(exclusive: true)
              ..writeAsStringSync('$literal\n', flush: true);
            historicalSourceOriginLiteral = literal;
          }
        }
      } on Object catch (error) {
        sourceOriginHistoryError = error;
      }
      try {
        final raw = jsonDecode(result.readAsStringSync()) as Map;
        final literal = raw['sourceOriginHistoryLiteral'];
        if (literal != null) {
          if (literal is! String ||
              jsonDecode(literal) is! Map<String, Object?>) {
            throw const FormatException(
              'Source-origin history object required.',
            );
          }
          if (historicalSourceOriginHistoryLiteral != null &&
              historicalSourceOriginHistoryLiteral != literal) {
            throw StateError('Sealed source-origin history literal changed.');
          }
          if (historicalSourceOriginHistoryLiteral == null) {
            File('${workDir.path}/source-origin-history.json')
              ..createSync(exclusive: true)
              ..writeAsStringSync('$literal\n', flush: true);
            historicalSourceOriginHistoryLiteral = literal;
          }
        }
      } on Object catch (error) {
        sourceOriginHistoryError ??= error;
      }
    }
  }

  try {
    final worker = _kWorker.replaceAll(
      '__INSTRUCTIONS__',
      jsonEncode(instructions.absolute.path),
    );
    final process = await Process.start(egoHelper.absolute.path, ['nodejs']);
    final logs = [
      _saveLog(process.stdout, File('${workDir.path}/worker.stdout.log')),
      _saveLog(process.stderr, File('${workDir.path}/worker.stderr.log')),
    ];
    Object? stdinError;
    try {
      process.stdin.write(worker);
      await process.stdin.close();
    } on Object catch (error) {
      stdinError = error;
    }
    late final ({int exitCode, bool cancelled, bool hardKilled}) outcome;
    late final List<String?> logErrors;
    try {
      outcome = await superviseEgoCaptureWorker(
        process: process,
        entry: entry,
        geometry: File('${workDir.path}/unused-geometry.json'),
        clips: File('${workDir.path}/unused-clips.json'),
        cancel: cancel,
        cleanup: cleanup,
        receipt: File('${workDir.path}/parent-control.json'),
        softDeadline: deadline,
        terminationMode: EgoWorkerTerminationMode.termOnly,
      );
    } finally {
      logErrors = await Future.wait(logs);
      retainHistory();
    }
    requireHelper();
    final raw = result.existsSync()
        ? (jsonDecode(result.readAsStringSync()) as Map)
        : null;
    if (stdinError != null ||
        outcome.exitCode != 0 ||
        outcome.cancelled ||
        outcome.hardKilled ||
        logErrors.any((e) => e != null) ||
        raw == null ||
        raw['captureComplete'] != true ||
        raw['cleanupErrors'] is! List ||
        (raw['cleanupErrors'] as List).isNotEmpty ||
        raw.containsKey('failure') ||
        historical == null ||
        historyError != null ||
        sourceOriginHistoryError != null ||
        (originalButtonRoleSourceOrigin &&
            (historicalSourceOriginLiteral == null ||
                historicalSourceOriginHistoryLiteral == null))) {
      final originFailure = originalButtonRoleSourceOrigin
          ? 'sourceOrigin=$sourceOriginHistoryError; '
          : '';
      throw StateError(
        'Original role worker did not complete: '
        'stdin=$stdinError, worker=${raw?['failure']}, logs=$logErrors, '
        'history=$historyError; $originFailure'
        'raw retained at ${workDir.path}',
      );
    }
    File('${workDir.path}/capture.json')
      ..createSync(exclusive: true)
      ..writeAsStringSync(jsonEncode(historical!.toJson()), flush: true);
    return historical!;
  } on Object catch (error) {
    retainHistory();
    throw DocsOriginalButtonRoleCaptureFailure(error, historical);
  }
}

Future<String?> _saveLog(Stream<List<int>> stream, File file) async {
  final sink = file.openWrite();
  try {
    await sink.addStream(stream);
    await sink.flush();
    return null;
  } on Object catch (error) {
    return '$error';
  } finally {
    await sink.close();
  }
}

/// Separate opt-in live exchange. Its JSON is historical diagnostics only.
String get docsOriginalButtonRoleSourceOriginBindingScript =>
    _kSourceOriginBinding;

/// Acquires a data-only reader before normal role sampling begins.
String get docsOriginalButtonRoleSourceOriginHistoryBindingScript =>
    _kSourceOriginHistoryBinding;

const _kSourceOriginHistoryBinding = '''
(originalKey,sourceRoles) => {
  const exact=(value,keys)=>value!==null && typeof value==='object' &&
    !Array.isArray(value) && Object.keys(value).length===keys.length &&
    keys.every(key=>Object.hasOwn(value,key));
  if(typeof originalKey!=='string' || !originalKey ||
     !Array.isArray(sourceRoles) || sourceRoles.length===0 ||
     sourceRoles.some(role=>typeof role!=='string') ||
     new Set(sourceRoles).size!==sourceRoles.length)
    throw Error('DOCS_ORIGINAL_ROLE_HISTORY_ROSTER_REQUIRED');
  const nodes=[...document.querySelectorAll('[data-parity-client-key]')]
    .filter(node=>node.getAttribute('data-parity-key')===originalKey &&
      node.getAttribute('data-parity-client-key')===originalKey);
  if(nodes.length!==1 || !(nodes[0] instanceof Element))
    throw Error('DOCS_ORIGINAL_ROLE_HISTORY_CAPTURE_REQUIRED');
  const request={schemaVersion:1,
    kind:'original-Button-role-source-origin-history-query',originalKey};
  const exchange={request};
  nodes[0].dispatchEvent(new CustomEvent(
    'coui-parity-current-docs-button-role-source-origin-history',
    {detail:exchange,bubbles:false}));
  const reply=exchange.response;
  if(!exact(exchange,['request','response']) || exchange.request!==request ||
     !exact(reply,['readHistory']) || typeof reply.readHistory!=='function')
    throw Error(exchange.error || 'DOCS_ORIGINAL_ROLE_HISTORY_REPLY_REQUIRED');
  const read=reply.readHistory;
  return Object.freeze({readHistory:()=>{
    // The retained function reads a cached string, including after disposal.
    // No live validator, source read or controller operation is available here.
    const literal=read.call(reply);
    if(typeof literal!=='string')
      throw Error('DOCS_ORIGINAL_ROLE_HISTORY_LITERAL_REQUIRED');
    const value=JSON.parse(literal);
    const flags=['sourceAuthenticated','sharedCaseAuthenticated','sharedFrameProved',
      'constraintCorrespondenceProved','textScaleEquivalenceProved',
      'cropCorrespondenceProved','wholePaintExtentProved','pairEligible'];
    if(!exact(value,['schemaVersion','kind','originalKey','historicalOnly',
         'groupComplete','roles','scope','externalParentAuthorityProved',...flags]) ||
       value.schemaVersion!==2 ||
       value.kind!=='original-Button-role-source-origin-history' ||
       value.originalKey!==originalKey || value.historicalOnly!==true ||
       value.groupComplete!==false || flags.some(flag=>value[flag]!==false) ||
       value.scope!=='cached-completed-read-data-only' ||
       value.externalParentAuthorityProved!==false ||
       !Array.isArray(value.roles) || value.roles.length!==sourceRoles.length ||
       value.roles.some((row,index)=>row?.sourceRole!==sourceRoles[index] ||
         flags.some(flag=>row[flag]!==false)))
      throw Error('DOCS_ORIGINAL_ROLE_DATA_ONLY_HISTORY_REQUIRED');
    return literal;
  }});
}
''';

const _kSourceOriginBinding = '''
originalKey => {
  const event='coui-parity-current-docs-button-role-source-origin';
  const exact=(value,keys)=>value!==null && typeof value==='object' &&
    !Array.isArray(value) && Object.keys(value).length===keys.length &&
    keys.every(key=>Object.hasOwn(value,key));
  const changed=()=>Error('DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_BINDING_CHANGED');
  const url=location.href,documentRoot=document.documentElement;
  let config;
  try{config=JSON.parse(decodeURIComponent(location.hash.slice(1)));}
  catch(_){throw changed();}
  if(typeof originalKey!=='string' || !originalKey ||
     config?.key!==originalKey || config.component!=='button' ||
     config.originalButtonRoleSourceOrigin!==true)
    throw changed();
  const nodes=()=>Array.from(document.querySelectorAll('[data-parity-client-key]'))
    .filter(node=>node.getAttribute('data-parity-key')===originalKey &&
      node.getAttribute('data-parity-client-key')===originalKey);
  const selected=nodes(),node=selected[0];
  if(selected.length!==1 || !(node instanceof Element) || !node.isConnected)
    throw changed();
  const request={schemaVersion:1,kind:'original-Button-role-source-origin-query',
    originalKey};
  const exchange={request};
  const requestLiteral=JSON.stringify(request),configLiteral=JSON.stringify(config);
  node.dispatchEvent(new CustomEvent(event,{detail:exchange,bubbles:false}));
  const reply=exchange.response;
  if(!exact(exchange,['request','response']) ||
     !exact(reply,['diagnostics','validateCurrentBinding']) ||
     typeof reply.validateCurrentBinding!=='function' ||
     reply.diagnostics===null || typeof reply.diagnostics!=='object' ||
     Array.isArray(reply.diagnostics))
    throw Error(exchange.error || 'DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_TYPED_REPLY_REQUIRED');
  const diagnostics=reply.diagnostics,validate=reply.validateCurrentBinding;
  const held=[];
  const retain=value=>{
    if(value && typeof value==='object'){
      if(held.some(([object])=>object===value))return;
      const keys=Object.keys(value),values=keys.map(key=>value[key]);
      held.push([value,keys,values]);values.forEach(retain);
    }
  };
  retain(diagnostics);retain(request);
  const checkIdentity=()=>{
    const current=nodes();
    if(location.href!==url || document.documentElement!==documentRoot ||
       current.length!==1 || current[0]!==node || !node.isConnected ||
       !exact(exchange,['request','response']) || exchange.request!==request ||
       !exact(request,['schemaVersion','kind','originalKey']) ||
       JSON.stringify(request)!==requestLiteral ||
       exchange.response!==reply ||
       !exact(reply,['diagnostics','validateCurrentBinding']) ||
       reply.diagnostics!==diagnostics || reply.validateCurrentBinding!==validate ||
       JSON.stringify(JSON.parse(decodeURIComponent(location.hash.slice(1))))!==configLiteral ||
       held.some(([object,keys,values])=>Object.keys(object).length!==keys.length ||
         keys.some((key,index)=>Object.keys(object)[index]!==key ||
           object[key]!==values[index])))
      throw changed();
  };
  const check=()=>{
    checkIdentity();
    if(validate(reply)!==true)throw changed();
    checkIdentity();
  };
  check();
  const literal=JSON.stringify(diagnostics);
  check();
  if(typeof literal!=='string')throw changed();
  const serialized=JSON.parse(literal);
  if(serialized===null || typeof serialized!=='object' || Array.isArray(serialized))
    throw changed();
  return literal;
}
''';

/// Actual transport source, exposed for controlled protocol tests.
String get docsOriginalButtonRoleWorkerScript => _kWorker;

// Existing public frame worker's deadline/environment/cleanup envelope, with
// the geometry/PNG section replaced by the distinct typed role read only.
const _kWorker = r'''
// Natural frames never set metrics. The separate declared-context opt-in
// applies viewport/DPR only; no stylesheet or image substitution is performed.
const fs = await import('node:fs/promises');
const sync = await import('node:fs');
const crypto = await import('node:crypto');
const input = JSON.parse(await fs.readFile(__INSTRUCTIONS__, 'utf8'));
const group = `docs-frame-${crypto.randomUUID()}`;
const calls = [], errors = [], events = [];
let sequence = 0, page, lease, initial, failure, terminal, sourceOriginHistoryLease;
let contextMetricsAttempted = false, incomingEnvironment, contextCleanupDeadline;
const contextProfile = input.sceneFrameContext ?? null;
const expectedContextProfile = {
  schemaVersion: 1, profile: 'original-normal-six-scene-context-v1',
  view: {logicalWidth: 800, logicalHeight: 1200, devicePixelRatio: 1},
  rasterPixelsPerLogicalPixel: 1, localeTag: 'ko',
  localeScope: 'frame-host-only-not-navigator-or-used-paragraph', direction: 'ltr',
  textScalingPolicy: 'existing-normal-host-no-extra-override',
  animationPolicy: 'existing-per-route-policy-unchanged',
};
const environmentScript = `() => ({width:innerWidth,height:innerHeight,
  outerWidth,outerHeight,
  dpr:devicePixelRatio,offline:!navigator.onLine,
  mobile:navigator.userAgentData?.mobile ?? null,
  touchPoints:navigator.maxTouchPoints,
  screen:{width:screen.width,height:screen.height,availWidth:screen.availWidth,
    availHeight:screen.availHeight,colorDepth:screen.colorDepth,
    pixelDepth:screen.pixelDepth,orientation:screen.orientation?.type,
    angle:screen.orientation?.angle},
  visual:{width:visualViewport?.width,height:visualViewport?.height,
    scale:visualViewport?.scale,offsetLeft:visualViewport?.offsetLeft,
    offsetTop:visualViewport?.offsetTop}})`;
const equal = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const trace = (operation, phase) => sync.appendFileSync(
  __INSTRUCTIONS__ + '.trace.jsonl',
  JSON.stringify({sequence: ++sequence, operation, phase, errorCode: null}) + '\n',
  {mode: 0o600},
);
const write = async (path, value) => {
  await fs.writeFile(path + '.tmp', JSON.stringify(value));
  await fs.rename(path + '.tmp', path);
};
const cancelled = async () => {
  if (Date.now() >= input.softDeadlineEpochMs) throw Error('CAPTURE_CANCELLED');
  try { await fs.stat(input.cancelPath); throw Error('CAPTURE_CANCELLED'); }
  catch (error) { if (error.code !== 'ENOENT') throw error; }
};
const cdp = async (method, params, cleanup = false) => {
  if (terminal) throw terminal;
  if (!cleanup) await cancelled();
  const cleanupRemaining = cleanup && contextCleanupDeadline !== undefined
    ? contextCleanupDeadline - performance.now() : input.cleanupCallTimeoutMs;
  if (cleanup && Math.floor(cleanupRemaining) < 1)
    throw Error('Six-scene observable restoration deadline reached');
  calls.push(method);
  let value;
  try { value = await page.cdp(method, params, {timeout: cleanup
    ? Math.max(1, Math.floor(Math.min(input.cleanupCallTimeoutMs, cleanupRemaining)))
    : Math.max(1, Math.min(input.timeoutMs, input.softDeadlineEpochMs - Date.now()))}); }
  catch (error) {
    if (String(error?.code || '').startsWith('EGO_') ||
        /(?:task space not found|\bEGO_[A-Z_]+\b)/i.test(String(error?.message || error)))
      terminal = error;
    throw error;
  }
  if (!cleanup) await cancelled();
  if (cleanup && contextCleanupDeadline !== undefined &&
      performance.now() >= contextCleanupDeadline)
    throw Error('Late six-scene observable restoration response');
  if (value.exceptionDetails) throw Error(
    value.exceptionDetails.exception?.description || value.exceptionDetails.text);
  return value;
};
const evaluate = async expression => (await cdp('Runtime.evaluate', {
  expression, awaitPromise: true, returnByValue: true,
})).result?.value;
const expr = (script, ...args) => `(${script})(${args.map(value => JSON.stringify(value)).join(',')})`;
const readEnvironment = async (cleanup = false) => (await cdp(
  'Runtime.evaluate', {expression: expr(environmentScript), returnByValue: true},
  cleanup)).result?.value;
const supportedIncoming = e => e && e.mobile === false && e.touchPoints === 0 &&
  typeof e.offline === 'boolean' &&
  [e.width, e.height, e.outerWidth, e.outerHeight, e.dpr,
    e.screen?.width, e.screen?.height,
    e.screen?.availWidth, e.screen?.availHeight, e.screen?.colorDepth,
    e.screen?.pixelDepth, e.screen?.angle, e.visual?.width,
    e.visual?.height].every(Number.isFinite) &&
  Number.isInteger(e.width) && Number.isInteger(e.height) &&
  e.width > 0 && e.height > 0 && e.outerWidth > 0 && e.outerHeight > 0 &&
  e.dpr > 0 &&
  e.screen.width > 0 && e.screen.height > 0 &&
  ['portrait-primary', 'portrait-secondary', 'landscape-primary',
    'landscape-secondary'].includes(e.screen.orientation) &&
  e.visual.width > 0 && e.visual.height > 0 && e.visual.scale === 1 &&
  e.visual.offsetLeft === 0 && e.visual.offsetTop === 0;
const consumesContext = e => supportedIncoming(e) &&
  e.width === contextProfile.view.logicalWidth &&
  e.height === contextProfile.view.logicalHeight &&
  e.dpr === contextProfile.view.devicePixelRatio;
const requireContextEnvironment = async () => {
  if (!contextProfile) return;
  const value = await readEnvironment();
  if (!consumesContext(value))
    throw Error('Actual six-scene viewport/DPR was not consumed');
};
const pump = async () => {
  await cancelled(); calls.push('Page.events');
  const batch = await page.events();
  const rows = Array.isArray(batch) ? batch : batch?.events;
  if (!Array.isArray(rows)) throw Error('Actual native event buffer required');
  events.push(...rows);
  if (rows.some(e => e.method === 'Runtime.exceptionThrown'))
    throw Error('Normal-document browser exception');
};
const wait = async (condition, label) => {
  const end = Math.min(input.softDeadlineEpochMs, Date.now() + input.timeoutMs);
  while (Date.now() < end) {
    await pump();
    if (await condition()) return;
    await new Promise(resolve => setTimeout(resolve, 10));
  }
  throw Error(`Normal-document frame timed out: ${label}`);
};
const read = async () => {
  await requireContextEnvironment();
  const response = await cdp('Runtime.callFunctionOn', {
    objectId: lease, functionDeclaration: `function(){
      const history=this.history();
      try{return {literal:this.read(),history};}
      catch(error){return {history,error:String(error?.stack||error)};}
    }`, objectGroup: group, returnByValue: true,
  });
  const value=response.result?.value;
  if(typeof value?.history==='string') result.captureLiteral=value.history;
  if(value?.error) throw Error(value.error);
  if(typeof value?.literal!=='string' || value.literal!==value.history)
    throw Error('Original consumed-role read required');
  if(initial!==undefined && value.literal!==initial)
    throw Error('Original consumed-role read changed');
  return value.literal;
};
const flags = {sourceAuthenticated: false, sharedCaseAuthenticated: false,
  sharedFrameProved: false, constraintCorrespondenceProved: false,
  textScaleEquivalenceProved: false, cropCorrespondenceProved: false,
  wholePaintExtentProved: false, pairEligible: false};
const result = {schemaVersion:1,kind:'normal-docs-original-button-roles',
  entryKey:input.entryKey,captureComplete:false,...flags};
const cleanup = {steps: {}, complete: false, metricsNeverSet: true,
  imageOrCSSSubstitutionNeverApplied: true};
const retainFailure = error => {
  failure ||= error;
  result.failure = String(failure?.stack || failure);
  result.captureComplete = false;
  process.exitCode = 1;
};
const diagnosticFailure = error => {
  errors.push(String(error?.stack || error));
  retainFailure(error);
};
const updateOutcome = () => {
  cleanup.complete = errors.length === 0;
  cleanup.failure = failure ? String(failure?.stack || failure) : null;
  cleanup.nativeCalls = calls;
  result.captureComplete &&= !failure && cleanup.complete;
};
try {
  trace('worker', 'entry');
  if (contextProfile !== null && !equal(contextProfile, expectedContextProfile))
    throw Error('Foreign or altered six-scene context profile');
  calls.push('taskSpace');
  const task = await taskSpace(input.space);
  if (task.ownership !== 'agent') throw Error('Actual owned space required');
  page = task.page(input.page);
  if (contextProfile) {
    incomingEnvironment = await readEnvironment();
    if (!supportedIncoming(incomingEnvironment))
      throw Error('Unsupported incoming six-scene desktop environment');
    result.declaredContext = {
      profile: contextProfile, profileConsumed: false,
      incomingEnvironment, incomingObservableEnvironmentRestored: false,
      hiddenOverrideIdentityProved: false,
      imageOrCSSSubstitutionNeverApplied: true,
      restorationScope: 'exact-recorded-environment-object-only',
      restorationObservedKeys: Object.keys(incomingEnvironment),
      navigationOrPriorDocumentRestorationClaimed: false,
    };
    // Mark before awaiting: a failed response does not prove no mutation.
    contextMetricsAttempted = true;
    result.metricsOrCSSMutation = true;
    cleanup.metricsNeverSet = false;
    const parameters = {
      width: contextProfile.view.logicalWidth,
      height: contextProfile.view.logicalHeight,
      deviceScaleFactor: contextProfile.view.devicePixelRatio, mobile: false,
    };
    result.declaredContext.requestedDeviceMetrics = parameters;
    await cdp('Emulation.setDeviceMetricsOverride', parameters);
    await wait(async () => consumesContext(await readEnvironment()),
      'declared viewport/DPR');
    result.declaredContext.afterSetupEnvironment = await readEnvironment();
    await requireContextEnvironment();
  }
  const navigation = await cdp('Page.navigate', {url: input.url});
  if (navigation.errorText) throw Error(navigation.errorText);
  await wait(() => evaluate(`location.href===${JSON.stringify(input.url)}&&document.readyState==='complete'`), 'normal load');
  if (input.runtimeReady) await wait(() => evaluate(expr(input.runtimeReady)), 'normal client return');
  await evaluate(expr(input.fonts));
  await evaluate(expr(input.images));
  await evaluate(expr(input.twoFrames));
  if(input.sourceOriginHistoryBinding!==undefined) {
    if(typeof input.sourceOriginHistoryBinding!=='string')
      throw Error('Original source-origin history binding required');
    const acquiredHistory=await cdp('Runtime.evaluate', {
      expression:expr(input.sourceOriginHistoryBinding,input.entryKey,
        input.request.roles.map(role=>role.sourceRole)),
      objectGroup:group,returnByValue:false,
    });
    sourceOriginHistoryLease=acquiredHistory.result?.objectId;
    if(typeof sourceOriginHistoryLease!=='string')
      throw Error('Original data-only history reader required');
  }
  const acquired = await cdp('Runtime.evaluate', {
    expression: expr(input.binding, input.request, contextProfile),
    objectGroup: group, returnByValue: false,
  });
  lease = acquired.result?.objectId;
  if (typeof lease !== 'string') throw Error('Original normal binding did not yield a lease');
  initial = await read();
  result.captureLiteral=initial;
  await read(); await pump(); await read();
  const finished=await cdp('Runtime.callFunctionOn', {
    objectId:lease,functionDeclaration:'function(){return this.finish();}',
    objectGroup:group,returnByValue:true,
  });
  if(finished.result?.value!==initial)
    throw Error('Last original consumed-role guard changed');
  if(contextProfile) result.declaredContext.profileConsumed=true;
  result.captureComplete = true;
  // The consumed-role lease has finished before the distinct opt-in event.
  if(input.sourceOriginBinding!==undefined) {
    if(typeof input.sourceOriginBinding!=='string')
      throw Error('Original source-origin binding required');
    const literal=await evaluate(expr(input.sourceOriginBinding,input.entryKey));
    if(typeof literal!=='string')
      throw Error('Original source-origin diagnostics literal required');
    const diagnostics=JSON.parse(literal);
    if(diagnostics===null || typeof diagnostics!=='object' || Array.isArray(diagnostics))
      throw Error('Original source-origin diagnostics object required');
    result.sourceOriginLiteral=literal;
  }
} catch (error) {
  retainFailure(error);
} finally {
  // Retain cached partial data even when normal acquisition or a later guard
  // fails. This invokes no source read and cannot complete a live capture.
  if(page && sourceOriginHistoryLease) {
    try {
      const retained=await cdp('Runtime.callFunctionOn', {
        objectId:sourceOriginHistoryLease,
        functionDeclaration:'function(){return this.readHistory();}',
        objectGroup:group,returnByValue:true,
      },true);
      const literal=retained.result?.value;
      if(typeof literal!=='string')throw Error('Original cached history required');
      result.sourceOriginHistoryLiteral=literal;
      cleanup.steps.sourceOriginHistory={status:'retained-data-only'};
    } catch(error) {
      cleanup.steps.sourceOriginHistory={status:'failed'};
      diagnosticFailure(error);
    }
  }
  // No logging or diagnostic write may gate the actual remote release.
  if (page) {
    try {
      await cdp('Runtime.releaseObjectGroup', {objectGroup: group}, true);
      cleanup.steps.remoteObjectGroup = {status: 'restored'};
    } catch (error) {
      cleanup.steps.remoteObjectGroup = {status: 'failed'};
      diagnosticFailure(error);
    }
  }
  if (contextMetricsAttempted) {
    contextCleanupDeadline = performance.now() + input.cleanupCallTimeoutMs;
    try {
      await cdp('Emulation.clearDeviceMetricsOverride', {}, true);
      let observed = await readEnvironment(true);
      while (!equal(observed, incomingEnvironment)) {
        if (contextCleanupDeadline - performance.now() <= 10)
          throw Error('Incoming observable six-scene environment not restored');
        await new Promise(resolve => setTimeout(resolve, 10));
        observed = await readEnvironment(true);
      }
      // A separate final full sample prevents a transient equal read qualifying.
      const finalEnvironment = await readEnvironment(true);
      if (!equal(finalEnvironment, incomingEnvironment))
        throw Error('Final incoming six-scene environment changed');
      result.declaredContext.afterRestorationEnvironment = finalEnvironment;
      result.declaredContext.incomingObservableEnvironmentRestored = true;
      cleanup.steps.declaredContext = {status: 'restored'};
    } catch (error) {
      cleanup.steps.declaredContext = {status: 'failed'};
      diagnosticFailure(error);
    } finally {
      contextCleanupDeadline = undefined;
    }
  }
  // Preserve failure-only console information after remote release has had
  // priority. This bounds our await, not the provider's in-flight RPC lifetime.
  if (failure && page && !terminal) {
    let timer;
    try {
      calls.push('Page.events');
      const batch = await Promise.race([
        page.events(),
        new Promise((_, reject) => {
          timer = setTimeout(() => reject(
            Error('Failure diagnostic event drain timed out'),
          ), input.cleanupCallTimeoutMs);
        }),
      ]);
      const rows = Array.isArray(batch) ? batch : batch?.events;
      if (!Array.isArray(rows)) throw Error('Actual diagnostic buffer required');
      events.push(...rows);
    } catch (error) {
      // Keep the original failure/stack and the actual release outcome.
      result.failureDiagnosticCollectionError = String(error?.stack || error);
    } finally {
      clearTimeout(timer);
    }
  }
  for (const phase of ['begin', 'end']) {
    try { trace('cleanup', phase); }
    catch (error) { diagnosticFailure(error); }
  }
  updateOutcome();
  // The completion result is published last. A failed cleanup publication
  // therefore cannot leave a healthy result at the admitted result path.
  try { await write(input.cleanupPath, {...cleanup, cleanupErrors: errors}); }
  catch (error) { diagnosticFailure(error); updateOutcome(); }
  try {
    await write(input.resultPath, {...result, cleanupErrors: errors,
      actualNativeEvents: events});
  } catch (error) {
    diagnosticFailure(error); updateOutcome();
    // Retain the later result-I/O cause when the other diagnostic path works.
    // This is a new failure snapshot, not another capture or browser attempt.
    try { await write(input.cleanupPath, {...cleanup, cleanupErrors: errors}); }
    catch (cleanupError) { diagnosticFailure(cleanupError); updateOutcome(); }
  }
}
if (failure || !cleanup.complete) process.exitCode = 1;
if (failure) console.error(String(failure?.stack || failure));

''';
