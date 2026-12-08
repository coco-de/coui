// Not required for test files
import 'dart:convert';
import 'dart:io';

import 'package:coui_mcp/simple_server.dart';
import 'package:coui_mcp/src/tools/platform_target.dart';
import 'package:test/test.dart';

void main() {
  group('SimpleCouiServer', () {
    test('can be instantiated', () {
      final server = SimpleCouiServer(docsPath: '/tmp/docs');
      expect(server, isNotNull);
    });

    test('handles initialize request', () async {
      final server = SimpleCouiServer(docsPath: '/tmp/docs');
      final response = await server.handleRequest({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
        'params': <String, dynamic>{},
      });

      expect(response['jsonrpc'], '2.0');
      expect(response['id'], 1);
      expect(response['result'], isNotNull);
      expect(
        (response['result'] as Map<String, dynamic>)['protocolVersion'],
        '2024-11-05',
      );
    });

    test('handles resources/list request', () async {
      final server = SimpleCouiServer(docsPath: '/tmp/docs');
      final response = await server.handleRequest({
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'resources/list',
        'params': <String, dynamic>{},
      });

      expect(response['jsonrpc'], '2.0');
      expect(response['id'], 2);
      expect(response['result'], isNotNull);
      expect((response['result'] as Map<String, dynamic>)['resources'], isList);
    });

    test('handles tools/list request', () async {
      final server = SimpleCouiServer(docsPath: '/tmp/docs');
      final response = await server.handleRequest({
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'tools/list',
        'params': <String, dynamic>{},
      });

      expect(response['jsonrpc'], '2.0');
      expect(response['id'], 3);
      expect(response['result'], isNotNull);
      expect((response['result'] as Map<String, dynamic>)['tools'], isList);
    });

    test('handles unknown method with error', () async {
      final server = SimpleCouiServer(docsPath: '/tmp/docs');
      final response = await server.handleRequest({
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'unknown_method',
        'params': <String, dynamic>{},
      });

      expect(response['jsonrpc'], '2.0');
      expect(response['id'], 4);
      expect(response['error'], isNotNull);
      expect((response['error'] as Map<String, dynamic>)['code'], -32603);
    });
  });

  // The repository's docs directory, seen from this package. The server
  // finds the bundled data next to it.
  group('SimpleCouiServer with the bundled data', () {
    const docsPath = '../../docs';

    Future<Map<String, dynamic>> result(
      String method,
      Map<String, dynamic> params,
    ) async {
      final response =
          await SimpleCouiServer(
            docsPath: docsPath,
          ).handleRequest({
            'jsonrpc': '2.0',
            'id': 1,
            'method': method,
            'params': params,
          });
      expect(response['error'], isNull, reason: '$method $params');

      return response['result'] as Map<String, dynamic>;
    }

    Future<Map<String, dynamic>> call(
      String tool,
      Map<String, dynamic> arguments,
    ) async {
      final reply = await result('tools/call', {
        'name': tool,
        'arguments': arguments,
      });
      final content = reply['content'] as List<dynamic>;
      final text = (content.single as Map<String, dynamic>)['text'] as String;

      return json.decode(text) as Map<String, dynamic>;
    }

    // `handleRequest` is public and does not need `start`, so a tool call
    // on a server that never started must still read the data.
    test('searches the data without being started', () async {
      final body = await call('search_components', {'query': 'DatePicker'});
      final names = [
        for (final component in body['results'] as List<dynamic>)
          (component as Map<String, dynamic>)['name'],
      ];

      expect(names, contains('date_picker'));
      expect(body['results_count'], names.length);
    });

    test('finds a component by a name written another way', () async {
      for (final name in ['date_picker', 'date-picker', 'DatePicker']) {
        expect(
          await call('get_component_details', {'component_name': name}),
          containsPair('name', 'date_picker'),
          reason: name,
        );
      }

      expect(
        await call('get_component_details', {'component_name': 'multiselect'}),
        {'error': 'Component not found: multiselect'},
      );
    });

    test('lists the resources the two servers share', () async {
      final listed = await result('resources/list', const {});
      final uris = [
        for (final resource in listed['resources'] as List<dynamic>)
          (resource as Map<String, dynamic>)['uri'],
      ];

      expect(
        uris,
        containsAll([
          'coui://component/{name}/examples/{target}',
          'coui://category/{category}',
          'coui://category/all',
        ]),
      );
      // A category the list names without a placeholder must be one the
      // server can read. The list used to name five categories of the
      // hand-written data, and the generated data has one of them.
      final fixed = [
        for (final uri in uris.cast<String>())
          if (uri.startsWith('coui://category/') && !uri.contains('{')) uri,
      ];
      expect(fixed, ['coui://category/all']);
      for (final uri in fixed) {
        await result('resources/read', {'uri': uri});
      }
    });

    // The tools that return code are the same code in both servers. Here
    // they are called through this one, which finds the data on its own.
    test('answers the tools that return examples', () async {
      final component = await call('generate_component', {
        'component_name': 'DatePicker',
        'target': 'jaspr',
      });
      expect(component['component'], 'date_picker');
      expect(
        File(
          'data/components/examples/jaspr/date_picker.md',
        ).readAsStringSync(),
        contains('\n```dart\n${component['code']}\n```\n'),
      );

      final table =
          json.decode(File('data/docs/patterns.json').readAsStringSync())
              as List<dynamic>;
      final listed = await call('list_patterns', const {});
      expect(listed['count'], table.length);

      final first = (table.first as Map<String, dynamic>)['name'];
      final pattern = await call('generate_pattern', {'pattern_name': first});
      expect(pattern['pattern'], first);
      expect(pattern['components'], isNotEmpty);
    });

    test('marks the reply of a tool that could not answer', () async {
      final reply = await result('tools/call', {
        'name': 'generate_component',
        'arguments': {'component_name': 'multiselect'},
      });

      expect(reply['isError'], isTrue);
    });

    test('reads the examples of one platform', () async {
      final read = await result('resources/read', {
        'uri': 'coui://component/date_picker/examples/jaspr',
      });
      final contents = read['contents'] as List<dynamic>;

      expect(
        (contents.single as Map<String, dynamic>)['text'],
        File(
          'data/components/examples/jaspr/date_picker.md',
        ).readAsStringSync(),
      );
    });
  });

  group('PlatformTarget', () {
    test('tryParse reads every name of a platform', () {
      const names = {
        'flutter': PlatformTarget.flutter,
        'coui_flutter': PlatformTarget.flutter,
        'jaspr': PlatformTarget.jaspr,
        'web': PlatformTarget.jaspr,
        'coui_web': PlatformTarget.jaspr,
        ' Jaspr ': PlatformTarget.jaspr,
        'FLUTTER': PlatformTarget.flutter,
      };
      for (final MapEntry(key: name, value: target) in names.entries) {
        expect(PlatformTarget.tryParse(name), target, reason: name);
      }
    });

    test('tryParse names no platform for a value it does not know', () {
      expect(PlatformTarget.tryParse(null), isNull);
      expect(PlatformTarget.tryParse(''), isNull);
      expect(PlatformTarget.tryParse('swift'), isNull);
    });
  });
}
