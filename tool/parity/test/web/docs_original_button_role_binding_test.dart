import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../../src/web/docs_original_button_role_binding.dart';

// Executes the actual getter using controlled DOM/event/typed-validator data.
// This is not a real normal client, browser lifetime or source/pair proof.
Future<Map<String, Object?>> _observe({
  String tag = 'SizeSpec',
  String theme = 'light',
  String surfaceStyle = 'defaultStyle',
  String before = '',
  String afterBind = '',
  bool verifyRetiredAfterInitialFailure = false,
  String after = '',
  String restore = '',
}) async {
  final program =
      '''
const tag=${jsonEncode(tag)},count=tag==='SizeSpec'?6:1;
const theme=${jsonEncode(theme)},surfaceStyle=${jsonEncode(surfaceStyle)};
const key='button-docs-v2-aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa-'+theme+'-'+surfaceStyle;
const roleCase={schemaVersion:1,
  originalRequest:{descriptor:{key,component:'button',variant:'docs-v2-aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',theme,surfaceStyle}},
  originalScene:{tag},roles:Array.from({length:count},(_,i)=>({
    sourceRole:count===6?`size-row:\${i}.preview`:'card-preview',
    pathFromFrame:[count===6?i:0,0]}))};
const config={key,component:'button',variant:roleCase.originalRequest.descriptor.variant,
  scene:roleCase.originalScene,originalButtonRoleCase:roleCase,
  currentClientBoxSource:{kind:'canonical-client-docs-button-paint-root-v1',
    entryKey:key,renderPhase:'client-settled'}};
const makeLocation=()=>{const hash='#'+encodeURIComponent(JSON.stringify(config));
  global.location={hash,href:'file:///normal.html'+hash};};
makeLocation();
global.Element=class Element {};
global.CustomEvent=class CustomEvent{constructor(type,options){this.type=type;Object.assign(this,options);}};
const node=new Element();Object.assign(node,{isConnected:true,
  getAttribute:k=>(k==='data-parity-key'||k==='data-parity-client-key')?key:null});
let typed=true,calls=0,eventCalls=0;
let capture={schemaVersion:1,case:JSON.parse(JSON.stringify(roleCase)),platform:'web',
  records:roleCase.roles.map(role=>({sourceRole:role.sourceRole,record:{completed:true}}))};
let reply={capture,validateCurrentBinding:value=>{calls++;return typed&&value===reply;}};
node.dispatchEvent=event=>{eventCalls++;event.detail.response=reply;};
const htmlAttributes=new Map([['data-theme',theme],
  ...(surfaceStyle==='defaultStyle'?[]:[['data-coui-style',surfaceStyle]])]);
global.document={documentElement:{getAttribute:k=>htmlAttributes.get(k)??null},
  querySelectorAll:()=>[node]};
$before
let lease,initial=null,error=null,changed=null,restored=null,history=null,finished=null;
let initialAndRetiredErrorIdentical=null;
try {
  lease=($docsOriginalButtonRoleBindingScript)(roleCase);
  $afterBind
  initial=JSON.parse(lease.read());
  $after
  try{changed=JSON.parse(lease.read());}catch(e){error=String(e);}
  $restore
  try{restored=JSON.parse(lease.read());}catch(e){restored=String(e);}
  history=JSON.parse(lease.history());
  if(error===null){finished=JSON.parse(lease.finish());
    try{lease.read();}catch(e){error=String(e);}}
}catch(e){
  error=String(e);
  if(lease){
    history=JSON.parse(lease.history());
    if(${jsonEncode(verifyRetiredAfterInitialFailure)}){
      try{restored=JSON.parse(lease.read());}catch(retiredError){
        restored=String(retiredError);initialAndRetiredErrorIdentical=retiredError===e;
      }
    }
  }
}
console.log(JSON.stringify({initial,error,changed,restored,history,finished,calls,eventCalls,
  expectedSealedCapture:capture,initialAndRetiredErrorIdentical}));
''';
  final result = await Process.run(
    Platform.environment['PARITY_NODE'] ?? 'node',
    ['--input-type=module', '-e', program],
  );
  expect(result.exitCode, 0, reason: '${result.stderr}');
  return (jsonDecode((result.stdout as String).trim()) as Map).cast();
}

void main() {
  for (final tag in ['SizeSpec', 'Card']) {
    test('actual generated $tag binder keeps the closed role roster', () async {
      final result = await _observe(tag: tag);
      expect(
        (result['initial']! as Map)['records'],
        hasLength(tag == 'SizeSpec' ? 6 : 1),
      );
      expect(result['finished'], result['initial']);
      expect(result['history'], result['initial']);
      expect(result['eventCalls'], 1);
      expect(result['error'], contains('BINDING_CHANGED'));
    });
  }
  for (final tag in ['SizeSpec', 'Card']) {
    for (final theme in ['light', 'dark']) {
      for (final surfaceStyle in [
        'defaultStyle',
        'liquidGlass',
        'neoBrutalism',
        'claymorphism',
        'neumorphism',
      ]) {
        test(
          'actual generated $tag binder checks $theme/$surfaceStyle host axes',
          () async {
            final result = await _observe(
              tag: tag,
              theme: theme,
              surfaceStyle: surfaceStyle,
            );
            expect(result['initial'], isNotNull);
            expect(result['finished'], result['initial']);
            expect(result['history'], result['initial']);
            expect(result['eventCalls'], 1);
          },
        );
      }
    }
  }
  final initialAxisControls = <String, String>{
    'wrong HTML theme': "htmlAttributes.set('data-theme','dark');",
    'wrong HTML style': "htmlAttributes.set('data-coui-style','liquidGlass');",
    'explicit style when canonical default omits it':
        "htmlAttributes.set('data-coui-style','defaultStyle');",
  };
  for (final control in initialAxisControls.entries) {
    test(
      'requested axes reject ${control.key} before producer sampling',
      () async {
        final result = await _observe(before: control.value);
        expect(result['initial'], isNull);
        expect(result['eventCalls'], 0);
        expect(result['error'], contains('HOST_AXES_CHANGED'));
      },
    );
  }
  test(
    'HTML axis mutation during final typed validation fails before return',
    () async {
      final result = await _observe(
        before: """
const originalValidator=reply.validateCurrentBinding;
reply.validateCurrentBinding=value=>{
  const current=originalValidator(value);
  if(calls===2)htmlAttributes.set('data-theme','dark');
  return current;
};
""",
      );
      expect(result['initial'], isNull);
      expect(result['error'], contains('HOST_AXES_CHANGED'));
      expect((result['history']! as Map)['records'], hasLength(6));
    },
  );
  for (final tag in ['SizeSpec', 'Card']) {
    test(
      'post-dispatch $tag axis drift retains sealed history after restore',
      () async {
        final result = await _observe(
          tag: tag,
          before: """
node.dispatchEvent=event=>{
  eventCalls++;event.detail.response=reply;
  htmlAttributes.set('data-theme','dark');
};
""",
          afterBind: "htmlAttributes.set('data-theme','light');",
          verifyRetiredAfterInitialFailure: true,
        );
        expect(result['initial'], isNull);
        expect(result['error'], contains('HOST_AXES_CHANGED'));
        expect(result['history'], result['expectedSealedCapture']);
        expect(
          (result['history']! as Map)['records'],
          hasLength(tag == 'SizeSpec' ? 6 : 1),
        );
        expect(result['restored'], contains('HOST_AXES_CHANGED'));
        expect(result['initialAndRetiredErrorIdentical'], true);
        expect(result['eventCalls'], 1);
      },
    );
  }
  final controls = <String, String>{
    'absent typed listener': 'node.dispatchEvent=()=>{};',
    'extra reply key': 'reply.extra=true;',
    'missing typed validator': 'delete reply.validateCurrentBinding;',
    'foreign case': "capture.case.originalScene.tag='Playground';",
    'foreign platform': "capture.platform='flutter';",
    'wrong role order': 'capture.records.reverse();',
    'missing role': 'capture.records.pop();',
    'extra capture key': 'capture.extra=true;',
    'wrong current config': "config.component='input';makeLocation();",
    'source kind alias':
        "config.currentClientBoxSource.kind='ssr';makeLocation();",
    'disconnected capture': 'node.isConnected=false;',
  };
  for (final control in controls.entries) {
    test('actual generated binder rejects ${control.key}', () async {
      final result = await _observe(before: control.value);
      expect(result['initial'], isNull);
      expect(result['error'], isA<String>());
    });
  }
  final mutations = <String, (String, String)>{
    'typed source retirement': ('typed=false;', 'typed=true;'),
    'equal capture clone': (
      'reply.capture=structuredClone(capture);',
      'reply.capture=capture;',
    ),
    'equal nested clone': (
      'capture.records=structuredClone(capture.records);',
      '',
    ),
    'validator replacement': ('reply.validateCurrentBinding=()=>true;', ''),
    'DOM detach': ('node.isConnected=false;', 'node.isConnected=true;'),
    'changed URL': ("location.href+='changed';", 'makeLocation();'),
    'HTML requested theme drift': (
      "htmlAttributes.set('data-theme','dark');",
      "htmlAttributes.set('data-theme','light');",
    ),
    'HTML requested style drift': (
      "htmlAttributes.set('data-coui-style','liquidGlass');",
      "htmlAttributes.delete('data-coui-style');",
    ),
  };
  for (final control in mutations.entries) {
    test(
      'observed ${control.key} stays retired and preserves history',
      () async {
        final result = await _observe(
          after: control.value.$1,
          restore: control.value.$2,
        );
        expect(result['initial'], isNotNull);
        expect(result['changed'], isNull);
        expect(result['restored'], isA<String>());
        expect(result['history'], result['initial']);
      },
    );
  }
  test(
    'partial sealed history never becomes a successful current read',
    () async {
      final result = await _observe(
        before: '''
node.dispatchEvent=event=>{event.detail.response=reply;event.detail.error='actual late source failure';};
''',
      );
      expect(result['initial'], isNull);
      expect(result['error'], contains('actual late source failure'));
      expect((result['history']! as Map)['records'], hasLength(6));
    },
  );
}
