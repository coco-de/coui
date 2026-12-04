import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test(
    'context artifact IO failure retains standalone actual source packet',
    () async {
      final directory = Directory.systemTemp.createTempSync('context-io-');
      addTearDown(() => directory.deleteSync(recursive: true));
      final module = File(
        'tool/parity/src/web/docs_context_transport.mjs',
      ).absolute.uri;
      final source = File('${directory.path}/source.json');
      final destination = Directory('${directory.path}/context.json')
        ..createSync();
      final script =
          '''
import * as fs from 'node:fs/promises';
import {persistDocsContextRead} from ${jsonEncode('$module')};
const packet={schemaVersion:1,requestValueSha256:'synthetic-digest',
  sourceRecord:{actualRead:'synthetic-data-control'},context:null,reason:'Context-only failure'};
const writer=async(path,value)=>{await fs.writeFile(path+'.tmp',JSON.stringify(value));await fs.rename(path+'.tmp',path);};
const progress=await persistDocsContextRead(packet,
  {source:${jsonEncode(source.path)},context:${jsonEncode(destination.path)}},writer);
console.log(JSON.stringify({progress,retained:JSON.parse(await fs.readFile(${jsonEncode(source.path)},'utf8'))}));
''';
      final result = await Process.run('node', [
        '--input-type=module',
        '-e',
        script,
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      final value = jsonDecode(result.stdout as String) as Map;
      final progress = value['progress'] as Map;
      expect((progress['source'] as Map)['status'], 'written');
      expect((progress['context'] as Map)['status'], 'writeFailed');
      expect((value['retained'] as Map)['sourceRecord'], {
        'actualRead': 'synthetic-data-control',
      });
    },
  );
}
