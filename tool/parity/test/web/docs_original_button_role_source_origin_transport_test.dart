import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../src/model/docs_scene_frame_context.dart';
import '../../src/web/ego_docs_original_button_role_backend.dart';

const _unproved = {
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

// Executes the real synchronous exchange with controlled DOM/producer objects.
// It tests transport guards; these objects supply no actual source authority.
Future<Map<String, Object?>> _binding({
  String mutation = '',
  bool? optedIn = true,
  String status = 'supported',
}) async {
  final program =
      '''
globalThis.Element=class Element {};
globalThis.CustomEvent=class CustomEvent {
  constructor(type,options){this.type=type;Object.assign(this,options);}
};
const key='original-key',config={key,component:'button',
  ${optedIn == null ? '' : 'originalButtonRoleSourceOrigin:$optedIn,'}
};
const hash='#'+encodeURIComponent(JSON.stringify(config));
globalThis.location={hash,href:'file:///owned.html'+hash};
const node=new Element();node.isConnected=true;
node.getAttribute=name=>key;
globalThis.document={documentElement:{},querySelectorAll:()=>[node]};
const diagnostics={schemaVersion:1,status:${jsonEncode(status)},
  body:{numeric10:10},...${jsonEncode(_unproved)}};
let eventCalls=0,validatorCalls=0,receivedRequest=null,exchange;
let validator=reply=>{validatorCalls++;return reply===response;};
let response={diagnostics,validateCurrentBinding:reply=>validator(reply)};
node.dispatchEvent=event=>{
  eventCalls++;
  if(event.type!=='coui-parity-current-docs-button-role-source-origin')
    throw Error('FOREIGN_EVENT');
  exchange=event.detail;receivedRequest=JSON.parse(JSON.stringify(exchange.request));
  exchange.response=response;
};
$mutation
let literal=null,error=null;
try{literal=($docsOriginalButtonRoleSourceOriginBindingScript)(key);}
catch(cause){error=String(cause);}
console.log(JSON.stringify({literal,error,eventCalls,validatorCalls,receivedRequest}));
''';
  final result = await Process.run(
    Platform.environment['PARITY_NODE'] ?? 'node',
    ['--input-type=module', '-e', program],
  );
  expect(result.exitCode, 0, reason: '${result.stderr}');
  return (jsonDecode((result.stdout as String).trim()) as Map).cast();
}

// Runs the actual worker against a fake native Page and owned files, exercising
// ordering and late failure history without a browser or alternate sampler.
Future<Map<String, Object?>> _worker({
  bool sourceOrigin = false,
  bool sourceFailure = false,
  bool finishFailure = false,
  bool releaseFailure = false,
  bool context = false,
}) async {
  final directory = Directory.systemTemp.createTempSync(
    'original-role-origin-',
  );
  try {
    final config = {
      'key': 'original-key',
      'component': 'button',
      if (sourceOrigin) 'originalButtonRoleSourceOrigin': true,
    };
    final url = 'file:///owned.html#${Uri.encodeComponent(jsonEncode(config))}';
    final input = File('${directory.path}/instructions.json');
    final resultFile = File('${directory.path}/result.json');
    final cleanupFile = File('${directory.path}/cleanup.json');
    final callsFile = File('${directory.path}/calls.json');
    input.writeAsStringSync(
      jsonEncode({
        'space': 1,
        'page': 'owned',
        'entryKey': 'original-key',
        'url': url,
        'request': <String, Object?>{},
        'timeoutMs': 1000,
        'cleanupCallTimeoutMs': 1000,
        'softDeadlineEpochMs': DateTime.now()
            .add(const Duration(minutes: 1))
            .millisecondsSinceEpoch,
        'cancelPath': '${directory.path}/cancel.json',
        'resultPath': resultFile.path,
        'cleanupPath': cleanupFile.path,
        'fonts': '()=>true',
        'images': '()=>true',
        'twoFrames': '()=>true',
        'binding': '''
        ()=>({read:()=>normalLiteral,history:()=>normalLiteral,
        finish:()=>{order.push('normal-finish');
          if(finishFailure)throw Error('NORMAL_FINISH_FAILED');return normalLiteral;}})''',
        if (sourceOrigin)
          'sourceOriginBinding':
              docsOriginalButtonRoleSourceOriginBindingScript,
        if (context)
          'sceneFrameContext': DocsSceneFrameContextProfile
              .originalNormalSixSceneV1
              .toJson(),
      }),
    );
    final worker = docsOriginalButtonRoleWorkerScript.replaceAll(
      '__INSTRUCTIONS__',
      jsonEncode(input.path),
    );
    final script = File('${directory.path}/worker.mjs')
      ..writeAsStringSync('''
const order=[],normalLiteral='{"unchangedConsumedCapture":true}';
const sourceFailure=$sourceFailure,finishFailure=$finishFailure;
const releaseFailure=$releaseFailure;
globalThis.Element=class Element {};
globalThis.CustomEvent=class CustomEvent {
  constructor(type,options){this.type=type;Object.assign(this,options);}
};
const ownedURL=${jsonEncode(url)},hash=new URL(ownedURL).hash;
globalThis.location={href:ownedURL,hash};
const node=new Element();node.isConnected=true;node.getAttribute=()=> 'original-key';
const diagnostics={schemaVersion:1,body:{numeric10:10},...${jsonEncode(_unproved)}};
node.dispatchEvent=event=>{
  order.push('origin-event');
  if(sourceFailure)throw Error('SOURCE_ORIGIN_FAILED');
  const response={diagnostics,validateCurrentBinding:value=>value===response};
  event.detail.response=response;
};
globalThis.document={readyState:'complete',documentElement:{},querySelectorAll:()=>[node]};
Object.assign(globalThis,{innerWidth:1000,innerHeight:700,outerWidth:1000,
  outerHeight:700,devicePixelRatio:2,
  screen:{width:1000,height:700,availWidth:1000,availHeight:700,colorDepth:24,
    pixelDepth:24,orientation:{type:'landscape-primary',angle:0}},
  visualViewport:{width:1000,height:700,scale:1,offsetLeft:0,offsetTop:0}});
Object.defineProperty(globalThis,'navigator',{value:{onLine:true,
  userAgentData:{mobile:false},maxTouchPoints:0},configurable:true});
let normalLease;
globalThis.taskSpace=async ()=>({ownership:'agent',page:()=>({
  events:async()=>[],
  cdp:async(method,parameters)=>{
    if(method==='Page.navigate')return {};
    if(method==='Runtime.evaluate'){
      const value=await (0,eval)(parameters.expression);
      if(parameters.returnByValue===false){normalLease=value;return {result:{objectId:'normal'}};}
      return {result:{value}};
    }
    if(method==='Runtime.callFunctionOn')return {result:{value:
      (0,eval)('('+parameters.functionDeclaration+')').call(normalLease)}};
    if(method==='Runtime.releaseObjectGroup'){
      order.push('release');if(releaseFailure)throw Error('RELEASE_FAILED');return {};
    }
    if(method==='Emulation.setDeviceMetricsOverride'){
      order.push('set-metrics');globalThis.innerWidth=parameters.width;
      globalThis.innerHeight=parameters.height;globalThis.devicePixelRatio=parameters.deviceScaleFactor;
      return {};
    }
    if(method==='Emulation.clearDeviceMetricsOverride'){
      order.push('clear-metrics');globalThis.innerWidth=1000;
      globalThis.innerHeight=700;globalThis.devicePixelRatio=2;return {};
    }
    throw Error('UNEXPECTED_NATIVE_CALL:'+method);
  },
})});
// Runtime.evaluate executes in its own global realm in the actual provider.
Object.assign(globalThis,{order,normalLiteral,finishFailure});
$worker
await fs.writeFile(${jsonEncode(callsFile.path)},JSON.stringify(order));
''');
    final process = await Process.run(
      Platform.environment['PARITY_NODE'] ?? 'node',
      [script.path],
    );
    return {
      'exit': process.exitCode,
      'stderr': process.stderr,
      'result': resultFile.existsSync()
          ? jsonDecode(resultFile.readAsStringSync())
          : null,
      'cleanup': cleanupFile.existsSync()
          ? jsonDecode(cleanupFile.readAsStringSync())
          : null,
      'order': callsFile.existsSync()
          ? jsonDecode(callsFile.readAsStringSync())
          : null,
    };
  } finally {
    directory.deleteSync(recursive: true);
  }
}

void main() {
  test(
    'exact typed query preserves numeric data and false proof flags',
    () async {
      final actual = await _binding();
      expect(actual['error'], isNull);
      expect(actual['eventCalls'], 1);
      expect(actual['validatorCalls'], 2);
      expect(actual['receivedRequest'], {
        'schemaVersion': 1,
        'kind': 'original-Button-role-source-origin-query',
        'originalKey': 'original-key',
      });
      final diagnostics = jsonDecode(actual['literal']! as String) as Map;
      expect(diagnostics['body'], {'numeric10': 10});
      for (final flag in _unproved.keys) {
        expect(diagnostics[flag], isFalse);
      }
    },
  );

  for (final optedIn in <bool?>[null, false]) {
    test(
      'default or false config never dispatches source-origin $optedIn',
      () async {
        final actual = await _binding(optedIn: optedIn);
        expect(actual['error'], contains('BINDING_CHANGED'));
        expect(actual['eventCalls'], 0);
      },
    );
  }

  test(
    'explicit unsupported diagnostics remain historical captured data',
    () async {
      final actual = await _binding(status: 'unsupported');
      expect(actual['error'], isNull);
      expect(
        (jsonDecode(actual['literal']! as String) as Map)['status'],
        'unsupported',
      );
    },
  );

  for (final control in <String, String>{
    'false typed validator': 'validator=()=>false;',
    'validator failure after serialization':
        'let validationReads=0;validator=()=>++validationReads===1;',
    'extra reply field': 'response.extra=true;',
    'missing typed validator': 'delete response.validateCurrentBinding;',
    'array diagnostics': 'response.diagnostics=[];',
    'replaced request': '''
      const dispatch=node.dispatchEvent;
      node.dispatchEvent=event=>{dispatch(event);
        event.detail.request={...event.detail.request};};''',
    'extra request field': '''
      const dispatch=node.dispatchEvent;
      node.dispatchEvent=event=>{dispatch(event);event.detail.request.extra=true;};''',
    'equal nested object replacement by validator': '''
      validator=()=>{
      diagnostics.body={...diagnostics.body};return true;};''',
    'reply replacement by validator': '''
      validator=()=>{
      exchange.response={...response};return true;};''',
    'equal nested replacement during literal serialization': '''
      diagnostics.toJSON=function(){this.body={...this.body};return this;};''',
    'disconnect during literal serialization': '''
      diagnostics.toJSON=function(){node.isConnected=false;return this;};''',
  }.entries) {
    test('fails closed for ${control.key}', () async {
      final actual = await _binding(mutation: control.value);
      expect(actual['literal'], isNull);
      expect(actual['error'], isNotNull);
      expect(actual['eventCalls'], 1);
    });
  }

  test(
    'legacy worker finishes normal capture without origin dispatch',
    () async {
      final actual = await _worker();
      expect(actual['exit'], 0, reason: '${actual['stderr']}');
      final result = actual['result']! as Map;
      expect(result['captureComplete'], isTrue);
      expect(result.containsKey('sourceOriginLiteral'), isFalse);
      expect(actual['order'], ['normal-finish', 'release']);
    },
  );

  test(
    'origin follows normal finish and remote release precedes clear',
    () async {
      final actual = await _worker(sourceOrigin: true, context: true);
      expect(actual['exit'], 0, reason: '${actual['stderr']}');
      final result = actual['result']! as Map;
      expect(result['captureComplete'], isTrue);
      expect(jsonDecode(result['captureLiteral']! as String), {
        'unchangedConsumedCapture': true,
      });
      expect(
        (jsonDecode(result['sourceOriginLiteral']! as String) as Map)['body'],
        {'numeric10': 10},
      );
      expect(actual['order'], [
        'set-metrics',
        'normal-finish',
        'origin-event',
        'release',
        'clear-metrics',
      ]);
      expect((actual['cleanup']! as Map)['complete'], isTrue);
    },
  );

  test('normal finish failure prevents querying diagnostics', () async {
    final actual = await _worker(sourceOrigin: true, finishFailure: true);
    expect(actual['exit'], 1);
    final result = actual['result']! as Map;
    expect(result['captureComplete'], isFalse);
    expect(result['captureLiteral'], isA<String>());
    expect(result.containsKey('sourceOriginLiteral'), isFalse);
    expect(actual['order'], ['normal-finish', 'release']);
  });

  test(
    'origin failure retains normal history and still restores context',
    () async {
      final actual = await _worker(
        sourceOrigin: true,
        sourceFailure: true,
        context: true,
      );
      expect(actual['exit'], 1);
      final result = actual['result']! as Map;
      expect(result['captureComplete'], isFalse);
      expect(result['failure'], contains('SOURCE_ORIGIN_FAILED'));
      expect(result['captureLiteral'], isA<String>());
      expect(result.containsKey('sourceOriginLiteral'), isFalse);
      expect(actual['order'], [
        'set-metrics',
        'normal-finish',
        'origin-event',
        'release',
        'clear-metrics',
      ]);
    },
  );

  test(
    'late cleanup failure retains both sealed historical literals',
    () async {
      final actual = await _worker(
        sourceOrigin: true,
        releaseFailure: true,
        context: true,
      );
      expect(actual['exit'], 1);
      final result = actual['result']! as Map;
      expect(result['captureComplete'], isFalse);
      expect(result['captureLiteral'], isA<String>());
      expect(result['sourceOriginLiteral'], isA<String>());
      expect(actual['order'], [
        'set-metrics',
        'normal-finish',
        'origin-event',
        'release',
        'clear-metrics',
      ]);
    },
  );
}
