@Timeout(Duration(minutes: 3))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:coui_mcp/simple_server.dart';
import 'package:coui_mcp/src/tools/example_tools.dart';
import 'package:test/test.dart';

/// Starts the server the way a client does (`dart bin/coui_mcp.dart`) and
/// talks to it over standard input and output.
///
/// The other tests call the classes that read the bundled data. This one
/// shows that the server routes a request to them. A resource template that
/// is not registered, or a tool that reads the data another way, fails here
/// and nowhere else.
void main() {
  const examplesPath = 'data/components/examples';

  late _Client client;

  Future<String> read(String uri) async {
    final result = await client.result('resources/read', {'uri': uri});
    final contents = result['contents'] as List<dynamic>;
    expect(contents, hasLength(1), reason: uri);

    return (contents.single as Map<String, dynamic>)['text'] as String;
  }

  Future<Map<String, dynamic>> call(
    String tool,
    Map<String, dynamic> arguments,
  ) async {
    final result = await client.result('tools/call', {
      'name': tool,
      'arguments': arguments,
    });
    final content = result['content'] as List<dynamic>;
    final text = (content.single as Map<String, dynamic>)['text'] as String;

    return {
      'isError': result['isError'] == true,
      'body': json.decode(text) as Map<String, dynamic>,
    };
  }

  setUpAll(() async {
    client = await _Client.start();
    final server = await client.result('initialize', {
      'protocolVersion': '2024-11-05',
      'capabilities': <String, dynamic>{},
      'clientInfo': {'name': 'coui_mcp test', 'version': '0'},
    });
    expect(server['serverInfo'], containsPair('name', 'coui-mcp'));
    client.notify('notifications/initialized');
  });

  tearDownAll(() => client.close());

  // The repository registers the server for clients that open it, in
  // `.mcp.json` at its top. The command there is run from the top, not from
  // this package, so it finds the script and the data another way.
  test('the registration of the repository starts this server', () async {
    final registration =
        json.decode(File('../../.mcp.json').readAsStringSync())
            as Map<String, dynamic>;
    final server =
        (registration['mcpServers'] as Map<String, dynamic>)['coui']
            as Map<String, dynamic>;
    expect(server['command'], 'dart');

    final registered = await _Client.start(
      arguments: (server['args'] as List<dynamic>).cast<String>(),
      workingDirectory: '../..',
    );
    addTearDown(registered.close);
    final info = await registered.result('initialize', {
      'protocolVersion': '2024-11-05',
      'capabilities': <String, dynamic>{},
      'clientInfo': {'name': 'coui_mcp test', 'version': '0'},
    });
    expect(info['serverInfo'], containsPair('name', 'coui-mcp'));
    registered.notify('notifications/initialized');

    final listed = await registered.result('tools/list', const {});
    final here = await client.result('tools/list', const {});
    expect(listed['tools'], here['tools']);

    // It reads the bundled data, though it runs somewhere else.
    final reply = await registered.result('tools/call', {
      'name': 'generate_component',
      'arguments': {'component_name': 'button'},
    });
    expect(reply['isError'], isNot(true));
  });

  test('lists the templates of the component and category resources', () async {
    final result = await client.result('resources/templates/list', const {});
    final templates = [
      for (final template in result['resourceTemplates'] as List<dynamic>)
        (template as Map<String, dynamic>)['uriTemplate'],
    ];

    expect(
      templates,
      containsAll([
        'coui://component/{name}/overview',
        'coui://component/{name}/examples',
        'coui://component/{name}/examples/{target}',
        'coui://category/{category}',
      ]),
    );
  });

  test('reads the examples for every platform and for one', () async {
    final flutter = File('$examplesPath/flutter/date_picker.md');
    final jaspr = File('$examplesPath/jaspr/date_picker.md');

    expect(
      await read('coui://component/date_picker/examples/flutter'),
      flutter.readAsStringSync(),
    );
    expect(
      await read('coui://component/date_picker/examples/jaspr'),
      jaspr.readAsStringSync(),
    );
    expect(
      await read('coui://component/date-picker/examples/web'),
      jaspr.readAsStringSync(),
    );
    expect(
      await read('coui://component/date_picker/examples'),
      '${flutter.readAsStringSync()}\n${jaspr.readAsStringSync()}',
    );
  });

  test('refuses a platform it does not know', () async {
    final reply = await client.request('resources/read', {
      'uri': 'coui://component/date_picker/examples/swift',
    });

    expect(reply['result'], isNull);
    expect(json.encode(reply['error']), contains('Unknown platform: swift'));
  });

  test('lists a component under the category of its overview', () async {
    final overview =
        json.decode(await read('coui://component/date_picker/overview'))
            as Map<String, dynamic>;
    final category = overview['category'] as String;
    final listed =
        json.decode(await read('coui://category/$category'))
            as Map<String, dynamic>;
    final all =
        json.decode(await read('coui://category/all')) as Map<String, dynamic>;

    expect(
      [
        for (final component in listed['components'] as List<dynamic>)
          (component as Map<String, dynamic>)['name'],
      ],
      contains('date_picker'),
    );
    expect(
      (all[category] as Map<String, dynamic>)['components'],
      contains('date_picker'),
    );

    // A category of the hand-written data.
    final old = await client.request('resources/read', {
      'uri': 'coui://category/inputs',
    });
    expect(json.encode(old['error']), contains('Unknown category: inputs'));
  });

  test('serves the bundled metadata as it is', () async {
    expect(
      await read('coui://docs/component-metadata'),
      File('data/components/component_metadata.json').readAsStringSync(),
    );
  });

  test('finds a component by its slug and by its class name', () async {
    for (final name in ['date_picker', 'date-picker', 'DatePicker']) {
      final details = await call('get_component_details', {
        'component_name': name,
      });
      expect(details['isError'], isFalse, reason: name);
      expect(details['body'], containsPair('name', 'date_picker'));
    }

    final byClass = await call('get_component_details', {
      'component_name': 'DragScope',
    });
    expect(byClass['body'], containsPair('name', 'drag'));

    // A name of the hand-written data that the kit never had.
    final missing = await call('get_component_details', {
      'component_name': 'multiselect',
    });
    expect(missing['isError'], isTrue);
    expect(
      missing['body'],
      containsPair('error', 'Component not found: multiselect'),
    );
  });

  // The tools that answered from templates written by hand are gone. What is
  // left searches the bundled data or returns its examples.
  test(
    'registers the tools that read the bundled data, and no other',
    () async {
      final listed = await client.result('tools/list', const {});
      final tools = {
        for (final tool in listed['tools'] as List<dynamic>)
          (tool as Map<String, dynamic>)['name'] as String: tool,
      };

      expect(tools.keys, [
        'search_components',
        'get_component_details',
        'generate_component',
        'generate_pattern',
        'list_patterns',
      ]);

      // The server without the SDK lists the same tools: the same names,
      // descriptions and arguments, each argument described the same way.
      final simple = await SimpleCouiServer(docsPath: '../../docs')
          .handleRequest({
            'jsonrpc': '2.0',
            'id': 1,
            'method': 'tools/list',
            'params': <String, dynamic>{},
          });
      final others = [
        for (final tool
            in (simple['result'] as Map<String, dynamic>)['tools']
                as List<dynamic>)
          tool as Map<String, dynamic>,
      ];
      Map<String, dynamic> schemaOf(Map<String, dynamic> tool) =>
          tool['inputSchema'] as Map<String, dynamic>;
      Map<String, dynamic> argumentsOf(Map<String, dynamic> tool) => {
        for (final MapEntry(key: name, value: schema)
            in (schemaOf(tool)['properties'] as Map<String, dynamic>? ??
                    const {})
                .entries)
          name: (schema as Map<String, dynamic>)['description'],
      };

      expect([for (final tool in others) tool['name']], tools.keys);
      for (final other in others) {
        final tool = tools[other['name']]!;
        final name = '${other['name']}';
        expect(other['description'], tool['description'], reason: name);
        expect(argumentsOf(other), argumentsOf(tool), reason: name);
        expect(
          schemaOf(other)['required'] ?? const <dynamic>[],
          schemaOf(tool)['required'] ?? const <dynamic>[],
          reason: name,
        );
      }
    },
  );

  test('returns an example of the documentation as the code of a '
      'component', () async {
    for (final target in ['flutter', 'jaspr']) {
      final reply = await call('generate_component', {
        'component_name': 'DatePicker',
        'target': target,
      });
      final body = reply['body'] as Map<String, dynamic>;

      expect(reply['isError'], isFalse, reason: target);
      expect(body['component'], 'date_picker');
      expect(
        File('$examplesPath/$target/date_picker.md').readAsStringSync(),
        contains('\n```dart\n${body['code']}\n```\n'),
        reason: target,
      );
    }
  });

  test('marks the reply of a tool that could not answer as an error', () async {
    final missing = await call('generate_component', {
      'component_name': 'multiselect',
    });
    expect(missing['isError'], isTrue);
    expect(
      missing['body'],
      containsPair('error', 'Component not found: multiselect'),
    );

    final unknown = await call('generate_pattern', {'pattern_name': 'login'});
    expect(unknown['isError'], isTrue);
    expect(
      (unknown['body'] as Map<String, dynamic>)['patterns'],
      contains('dashboard'),
    );
  });

  test('returns the patterns of the generated table', () async {
    final listed = await call('list_patterns', const {});
    final table =
        json.decode(File('data/docs/$kPatternsFile').readAsStringSync())
            as List<dynamic>;
    final body = listed['body'] as Map<String, dynamic>;

    expect(listed['isError'], isFalse);
    expect(body['count'], table.length);
    expect(
      [
        for (final pattern in body['patterns'] as List<dynamic>)
          (pattern as Map<String, dynamic>)['name'],
      ],
      [for (final pattern in table) (pattern as Map<String, dynamic>)['name']],
    );

    final pattern = await call('generate_pattern', {
      'pattern_name': 'dashboard',
      'target': 'jaspr',
    });
    expect(pattern['isError'], isFalse);
    expect(
      (pattern['body'] as Map<String, dynamic>)['components'],
      isNotEmpty,
    );
  });

  test('searches by a class name', () async {
    final found = await call('search_components', {'query': 'DatePicker'});
    final body = found['body'] as Map<String, dynamic>;
    final names = [
      for (final component in body['results'] as List<dynamic>)
        (component as Map<String, dynamic>)['name'],
    ];

    expect(names, contains('date_picker'));
    expect(body['results_count'], names.length);
  });
}

/// A client of the server process: one JSON-RPC message for each line.
class _Client {
  _Client._(this._process) {
    _process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_onLine);
    _process.stderr.transform(utf8.decoder).listen(_log.write);
  }

  static Future<_Client> start({
    List<String> arguments = const ['bin/coui_mcp.dart'],
    String? workingDirectory,
  }) async => _Client._(
    await Process.start(
      Platform.resolvedExecutable,
      arguments,
      workingDirectory: workingDirectory,
    ),
  );

  final Process _process;
  final Map<int, Completer<Map<String, dynamic>>> _pending = {};
  final StringBuffer _log = StringBuffer();
  int _nextId = 0;

  void _onLine(String line) {
    if (line.trim().isEmpty) return;
    final message = json.decode(line) as Map<String, dynamic>;
    final id = message['id'];
    if (id is int) _pending.remove(id)?.complete(message);
  }

  /// Sends a request and returns the reply, whether a result or an error.
  Future<Map<String, dynamic>> request(
    String method,
    Map<String, dynamic> params,
  ) {
    final id = _nextId++;
    final reply = Completer<Map<String, dynamic>>();
    _pending[id] = reply;
    _process.stdin.writeln(
      json.encode({
        'jsonrpc': '2.0',
        'id': id,
        'method': method,
        'params': params,
      }),
    );

    return reply.future.timeout(
      const Duration(minutes: 1),
      onTimeout: () => fail('No reply to $method. The server wrote:\n$_log'),
    );
  }

  /// Sends a request and returns its result. An error reply fails the test.
  Future<Map<String, dynamic>> result(
    String method,
    Map<String, dynamic> params,
  ) async {
    final reply = await request(method, params);
    expect(reply['error'], isNull, reason: '$method $params');

    return reply['result'] as Map<String, dynamic>;
  }

  void notify(String method) {
    _process.stdin.writeln(json.encode({'jsonrpc': '2.0', 'method': method}));
  }

  /// Ends the input. The server stops when its input ends.
  Future<void> close() async {
    await _process.stdin.close();
    await _process.exitCode.timeout(
      const Duration(seconds: 20),
      onTimeout: () {
        _process.kill();

        return -1;
      },
    );
  }
}
