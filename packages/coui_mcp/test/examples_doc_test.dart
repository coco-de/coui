@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../tool/gen_examples.dart';

/// Holds `EXAMPLES.md` to what the server answers.
///
/// The file used to be written by hand, and showed replies no server gave:
/// code that names classes the kit does not export. Now a script writes it
/// from the replies of the running server, and this test fails when the
/// committed file is not what that script writes.
void main() {
  late String generated;

  setUpAll(() async => generated = await generateExamples());

  /// A server that knows the tools named in [tools] and answers every call
  /// with [reply].
  SendRequest fake({
    List<String> tools = const ['search_components'],
    Map<String, dynamic> reply = const {'results': <Object>[]},
    bool isError = false,
  }) =>
      (method, params) async => switch (method) {
        'tools/list' => {
          'tools': [
            for (final name in tools)
              {
                'name': name,
                'description': 'Finds | things',
                'inputSchema': {
                  'required': ['query'],
                },
              },
          ],
        },
        'resources/templates/list' => {
          'resourceTemplates': [
            {'uriTemplate': 'coui://component/{name}/overview'},
          ],
        },
        'resources/list' => {
          'resources': [
            {'uri': 'coui://docs/llm-guide', 'description': 'A guide'},
          ],
        },
        'tools/call' => {
          'content': [
            {'type': 'text', 'text': json.encode(reply)},
          ],
          'isError': isError,
        },
        'resources/read' => {
          'contents': [
            {'uri': params['uri'], 'text': json.encode(reply)},
          ],
        },
        _ => throw StateError('unexpected $method'),
      };

  const search = ExampleCall('search_components', 'Search', {'query': 'x'});

  Matcher failsWith(Object message) => throwsA(
    isA<ExamplesException>().having((e) => e.message, 'message', message),
  );

  group('the committed file', () {
    test('is what the server answers', () {
      expect(
        File(kExamplesPath).readAsStringSync().replaceAll('\r\n', '\n'),
        generated,
        reason: 'Write it again with `$kExamplesCommand`.',
      );
    });

    test('is the same on a second run', () async {
      expect(await generateExamples(), generated);
    });

    test('shows a call of every tool the server registers', () {
      final server = File(
        'lib/src/server/coui_mcp_server.dart',
      ).readAsStringSync();
      final registered = {
        for (final match in RegExp(
          r"registerTool\(\s*'([a-z_]+)'",
        ).allMatches(server))
          match.group(1)!,
      };

      expect(registered, isNotEmpty);
      expect({for (final call in kExampleCalls) call.tool}, registered);
      for (final tool in registered) {
        expect(generated, contains('\n### `$tool`\n'), reason: tool);
        expect(generated, contains('\n| `$tool` | '), reason: tool);
      }
    });

    test('lists every resource the server registers', () {
      final server = File(
        'lib/src/server/coui_mcp_server.dart',
      ).readAsStringSync();
      final registered = {
        for (final match in RegExp("'(coui://[^']+)'").allMatches(server))
          match.group(1)!,
      };

      expect(registered, hasLength(greaterThan(5)));
      for (final uri in registered) {
        expect(generated, contains('\n| `$uri` | '), reason: uri);
      }
    });

    test('shows no generated code, only its number of lines', () {
      final codes = RegExp(
        '^ *"$kCodeKey": (.*)\$',
        multiLine: true,
      ).allMatches(generated).map((match) => match.group(1)).toList();

      // A request may hold code too: what the caller sends to be checked.
      final sent = {
        for (final call in kExampleCalls)
          if (call.arguments[kCodeKey] case final String code)
            json.encode(code),
      };

      expect(codes, hasLength(greaterThan(5)));
      expect(sent, hasLength(1));
      for (final code in codes) {
        if (sent.contains(code)) continue;
        expect(code, matches(RegExp(r'^"\(Dart \d+줄\)",?$')));
      }
      expect(
        codes.where((code) => !sent.contains(code)),
        hasLength(codes.length - sent.length),
      );
      // The fence check of the repository reads this file. A `dart` fence
      // would be read as code a reader can copy.
      expect(generated, isNot(contains('```dart')));
    });

    test('shows the reply to a search as the server gives it', () {
      // The reply of a tool that reads the bundled data is written whole.
      final metadata =
          (json.decode(
                    File(
                      'data/components/component_metadata.json',
                    ).readAsStringSync(),
                  )
                  as List<dynamic>)
              .cast<Map<String, dynamic>>();
      final avatar = metadata.singleWhere((item) => item['name'] == 'avatar');
      const encoder = JsonEncoder.withIndent('  ');

      expect(generated, contains('```json\n${encoder.convert(avatar)}\n```'));
    });
  });

  group('renderExamples', () {
    test('writes the request and the reply of each call', () async {
      final text = await renderExamples(
        fake(reply: {'results': <Object>[], 'results_count': 0}),
        calls: const [search],
        reads: const [ExampleRead('coui://docs/llm-guide', 'Guide')],
      );

      expect(
        text,
        contains(
          '### `search_components`\n\n**Search**\n\n요청:\n\n```json\n'
          '{\n  "name": "search_components",\n  "arguments": {\n'
          '    "query": "x"\n  }\n}\n```\n\n응답:\n\n```json\n'
          '{\n  "results": [],\n  "results_count": 0\n}\n```\n',
        ),
      );
      expect(text, contains('### Guide\n\n`coui://docs/llm-guide`\n\n```json'));
      expect(text, contains('| `coui://component/{name}/overview` | — |'));
      expect(text, contains('| `coui://docs/llm-guide` | A guide |'));
    });

    test('writes the required arguments and escapes a `|`', () async {
      final text = await renderExamples(
        fake(),
        calls: const [search],
        reads: const [],
      );

      expect(
        text,
        contains(r'| `search_components` | `query` | Finds \| things |'),
      );
    });

    test('puts two calls of one tool under one heading', () async {
      final text = await renderExamples(
        fake(),
        calls: const [
          search,
          ExampleCall('search_components', 'Again', {'query': 'y'}),
        ],
        reads: const [],
      );

      expect('### `search_components`'.allMatches(text), hasLength(1));
      expect(text, contains('**Search**'));
      expect(text, contains('**Again**'));
    });

    test('replaces code by its number of lines, at any depth', () async {
      final text = await renderExamples(
        fake(
          reply: {
            'code': 'PrimaryButton(\n  child: Text("a"),\n)\n',
            'nested': [
              {'code': 'OneLine()'},
            ],
            'codes': 'kept',
          },
        ),
        calls: const [search],
        reads: const [],
      );

      expect(text, contains('"code": "(Dart 3줄)"'));
      expect(text, contains('"code": "(Dart 1줄)"'));
      expect(text, contains('"codes": "kept"'));
      expect(text, isNot(contains('PrimaryButton')));
      expect(text, isNot(contains('OneLine')));
    });

    test('fails for a tool no call shows', () {
      expect(
        () => renderExamples(
          fake(tools: const ['search_components', 'new_tool']),
          calls: const [search],
          reads: const [],
        ),
        failsWith(
          'kExampleCalls: the server registers new_tool and no call shows '
          'it. Add a call.',
        ),
      );
    });

    test('fails for a call of a tool the server does not have', () {
      expect(
        () => renderExamples(
          fake(),
          calls: const [search, ExampleCall('old_tool', 'Old', {})],
          reads: const [],
        ),
        failsWith(
          'kExampleCalls: the server registers no tool named old_tool. '
          'Remove the call or correct its name.',
        ),
      );
    });

    test('fails for a call the server answers with an error', () {
      expect(
        () => renderExamples(
          fake(isError: true, reply: const {'error': 'no such component'}),
          calls: const [search],
          reads: const [],
        ),
        failsWith(
          startsWith(
            'kExampleCalls: the server answered the call of '
            'search_components ("Search") with an error: ',
          ),
        ),
      );
    });

    test('fails for a reply that is not JSON', () {
      Future<Map<String, dynamic>> send(
        String method,
        Map<String, dynamic> params,
      ) async => method == 'tools/call'
          ? {
              'content': [
                {'type': 'text', 'text': 'not json'},
              ],
            }
          : await fake()(method, params);

      expect(
        () => renderExamples(send, calls: const [search], reads: const []),
        failsWith(
          'The server answered the call of search_components with text '
          'that is not JSON.',
        ),
      );
    });
  });

  // The server reads its data paths from the environment. A shell that has
  // them set for another purpose must not change what is written.
  group('the server the file is written from', () {
    test('does not get the variables that point it at other data', () {
      expect(
        serverEnvironment(const {
          'PATH': '/bin',
          'COUI_DATA_PATH': '/elsewhere',
          'COUI_DOCS_PATH': '/elsewhere/docs',
          'COUI_USE_BUILTIN': 'false',
          'coui_data_path': '/elsewhere',
          'COUIX': 'kept',
          'MY_COUI_DATA_PATH': 'kept',
        }),
        const {'PATH': '/bin', 'COUIX': 'kept', 'MY_COUI_DATA_PATH': 'kept'},
      );
    });

    test('answers the same with those variables set', () async {
      final elsewhere = Directory.systemTemp.createTempSync('examples_data_');
      addTearDown(() => elsewhere.deleteSync(recursive: true));

      expect(
        await generateExamples(
          environment: {
            ...Platform.environment,
            'COUI_DATA_PATH': elsewhere.path,
            'COUI_DOCS_PATH': elsewhere.path,
            'COUI_USE_BUILTIN': 'false',
          },
        ),
        generated,
      );
    });
  });

  group('the command line', () {
    late Directory directory;

    setUp(() => directory = Directory.systemTemp.createTempSync('examples_'));
    tearDown(() => directory.deleteSync(recursive: true));

    Future<({int code, String out, String err})> run(
      List<String> args, {
      String root = '.',
    }) async {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await runExamples(
        args,
        out: out,
        err: err,
        root: root,
        output: '${directory.path}/EXAMPLES.md',
      );

      return (code: code, out: out.toString(), err: err.toString());
    }

    test('--check reports a missing file and writes nothing', () async {
      final check = await run(['--check']);

      expect(check.code, 1);
      expect(
        check.err,
        '❌ EXAMPLES.md differs from what the server answers.\n'
        'Write it again with `$kExamplesCommand`.\n',
      );
      expect(File('${directory.path}/EXAMPLES.md').existsSync(), isFalse);
    });

    test('writes the file, and then finds nothing to write', () async {
      final write = await run(const []);
      final file = File('${directory.path}/EXAMPLES.md');

      expect(write.code, 0);
      expect(write.out, '✅ Wrote EXAMPLES.md.\n');
      expect(file.readAsStringSync(), generated);

      file.writeAsStringSync(generated.replaceFirst('Avatar', 'Avatr'));
      expect((await run(['--check'])).code, 1);
      expect((await run(const [])).code, 0);
      expect(file.readAsStringSync(), generated);

      final again = await run(['--check']);
      expect(again.code, 0);
      expect(again.out, '✅ EXAMPLES.md is what the server answers.\n');
    });

    // A server that stops answers nothing. The command says so at once: it
    // does not wait a minute for a reply that cannot come.
    test('ends with 2 when the server stops', () async {
      final root = Directory('${directory.path}/package')..createSync();
      File('${root.path}/bin/coui_mcp.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          "import 'dart:io';\n\n"
          'void main() {\n'
          "  stderr.writeln('no data here');\n"
          '  exit(3);\n'
          '}\n',
        );
      final watch = Stopwatch()..start();
      final stopped = await run(const [], root: root.path);

      expect(stopped.code, 2);
      expect(
        stopped.err,
        startsWith('❌ The server stopped with exit code 3. It wrote:\n'),
      );
      expect(stopped.err, contains('no data here'));
      expect(watch.elapsed, lessThan(const Duration(seconds: 45)));
      expect(File('${directory.path}/EXAMPLES.md').existsSync(), isFalse);
    });

    test('ends with 64 for an unknown argument or another directory', () async {
      final unknown = await run(['--fix']);
      final elsewhere = await run(const [], root: 'lib');

      expect(unknown.code, 64);
      expect(unknown.err, contains('Unknown arguments: --fix'));
      expect(elsewhere.code, 64);
      expect(elsewhere.err, contains(kExamplesCommand));
    });
  });
}
