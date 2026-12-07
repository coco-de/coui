/// Run with `cd packages/coui_mcp && dart run tool/gen_examples.dart`.
///
/// Writes `EXAMPLES.md` from what the server answers. The file shows a
/// request for every tool and the reply to it, and the lists of tools and
/// resources the server registers. A hand-written copy of those replies
/// stays as it is when the server changes, so nothing in the file is typed
/// in: this script starts the server the way a client does
/// (`dart bin/coui_mcp.dart`), sends each request of [kExampleCalls] and
/// [kExampleReads], and writes down the answers.
///
/// The code a generation tool returns is not written down, only how many
/// lines it has. See [kCodeKey].
///
/// `--check` writes nothing and exits with 1 when the committed file differs.
/// `test/examples_doc_test.dart` runs the same comparison.
///
/// The server runs on the data of this package: the `COUI_` variables of the
/// shell, which point a server at other data, are not passed on to it.
///
/// Exit codes: 0 the file is up to date · 1 it differs · 2 the server did not
/// answer a request, or stopped · 64 wrong arguments.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// The command that writes the file. Messages show it as it is.
const String kExamplesCommand =
    'cd packages/coui_mcp && dart run tool/gen_examples.dart';

/// The file this script writes, relative to the package root.
const String kExamplesPath = 'EXAMPLES.md';

/// The key of a reply that holds generated code.
///
/// The templates behind the generation tools are older than the API the kit
/// has today, and name classes it does not export. The file would teach
/// those names to whoever reads it, so the value is replaced by its number
/// of lines.
const String kCodeKey = 'code';

/// A call of a tool that the file shows.
class ExampleCall {
  /// Creates a call.
  const ExampleCall(this.tool, this.title, this.arguments);

  /// The name of the tool.
  final String tool;

  /// What the call asks for, as the heading above it.
  final String title;

  /// The arguments of the call.
  final Map<String, Object?> arguments;
}

/// The calls the file shows, in order. Every tool the server registers needs
/// at least one: [renderExamples] fails for a tool without a call, and for a
/// call of a tool the server does not have.
const List<ExampleCall> kExampleCalls = [
  ExampleCall('search_components', '이름이나 설명으로 찾기', {'query': 'date picker'}),
  ExampleCall('get_component_details', '컴포넌트 하나의 정보', {
    'component_name': 'Avatar',
  }),
  ExampleCall('generate_component', '컴포넌트 하나의 코드', {
    'component_name': 'button',
    'variant': 'primary',
    'properties': {'text': 'Submit', 'size': 'lg'},
  }),
  ExampleCall('generate_component', 'Web 코드로 받기', {
    'component_name': 'button',
    'variant': 'primary',
    'properties': {'text': 'Submit'},
    'target': 'jaspr',
  }),
  ExampleCall('generate_screen', '화면 골격', {
    'screen_type': 'list',
    'title': 'Users',
  }),
  ExampleCall('generate_form', '검증이 붙은 폼', {
    'form_name': 'sign_up',
    'fields': [
      {'name': 'email', 'type': 'email', 'required': true},
      {'name': 'password', 'type': 'password', 'required': true},
    ],
  }),
  ExampleCall('list_patterns', '패턴 목록', {}),
  ExampleCall('generate_pattern', '화면 패턴', {'pattern_name': 'login'}),
  ExampleCall('generate_pattern', 'Web 코드가 없는 패턴', {
    'pattern_name': 'profile',
    'target': 'jaspr',
  }),
  ExampleCall('customize_style', '스타일 오버라이드', {
    'component_name': 'button',
    'style_options': {'size': 'lg'},
  }),
  ExampleCall('validate_component', '속성 검증', {
    'component_name': 'button',
    'properties': {'size': 'huge'},
  }),
  ExampleCall('analyze_accessibility', '접근성 분석', {
    'component_name': 'button',
    'properties': {'icon': 'add'},
  }),
  ExampleCall('suggest_improvements', '코드 개선 제안', {
    'code':
        'class Greeting extends StatelessWidget {\n'
        '  Widget build(BuildContext context) => const Gap(8);\n'
        '}',
  }),
];

/// A resource the file shows whole.
class ExampleRead {
  /// Creates a read.
  const ExampleRead(this.uri, this.title);

  /// The address of the resource.
  final String uri;

  /// What the resource holds, as the heading above it.
  final String title;
}

/// The resources the file shows, in order. Each answers with JSON.
const List<ExampleRead> kExampleReads = [
  ExampleRead('coui://component/button/overview', '컴포넌트 하나의 개요'),
  ExampleRead('coui://category/icon', '카테고리 하나의 컴포넌트'),
];

/// Something the server did not answer as the file needs.
class ExamplesException implements Exception {
  /// Creates an exception.
  const ExamplesException(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => message;
}

Future<void> main(List<String> args) async {
  exitCode = await runExamples(args, out: stdout, err: stderr);
}

/// The command line. Returns the exit code.
///
/// [root] is the package root. Tests pass a temporary [output] file.
Future<int> runExamples(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
  String? output,
}) async {
  final unknown = args.where((arg) => arg != '--check').toList();
  if (unknown.isNotEmpty) {
    err.writeln(
      'Unknown arguments: ${unknown.join(' ')}\n'
      'Usage: $kExamplesCommand [--check]',
    );

    return 64;
  }
  if (!File('$root/bin/coui_mcp.dart').existsSync()) {
    err.writeln('Run this in the package directory: $kExamplesCommand');

    return 64;
  }

  final String generated;
  try {
    generated = await generateExamples(root: root);
  } on ExamplesException catch (error) {
    err.writeln('❌ ${error.message}');

    return 2;
  }

  final file = File(output ?? '$root/$kExamplesPath');
  final committed = file.existsSync()
      ? file.readAsStringSync().replaceAll('\r\n', '\n')
      : null;
  if (committed == generated) {
    out.writeln('✅ $kExamplesPath is what the server answers.');

    return 0;
  }
  if (args.contains('--check')) {
    err
      ..writeln('❌ $kExamplesPath differs from what the server answers.')
      ..writeln('Write it again with `$kExamplesCommand`.');

    return 1;
  }
  file.writeAsStringSync(generated);
  out.writeln('✅ Wrote $kExamplesPath.');

  return 0;
}

/// Starts the server under [root] and returns the text of the file.
/// [environment] is what the server process starts with, less the variables
/// of [serverEnvironment]; by default that of this process.
Future<String> generateExamples({
  String root = '.',
  Map<String, String>? environment,
}) async {
  final client = await ServerClient.start(
    root: root,
    environment: environment,
  );
  try {
    await client.result('initialize', {
      'protocolVersion': '2024-11-05',
      'capabilities': <String, dynamic>{},
      'clientInfo': {'name': 'coui_mcp examples', 'version': '0'},
    });
    client.notify('notifications/initialized');

    return await renderExamples(client.result);
  } finally {
    await client.close();
  }
}

/// Sends a request to the server and returns its result.
typedef SendRequest =
    Future<Map<String, dynamic>> Function(
      String method,
      Map<String, dynamic> params,
    );

/// The text of the file, from what [send] answers.
///
/// Throws an [ExamplesException] when the calls of [calls] and the tools of
/// the server are not the same set, when a call or a read fails, and when a
/// reply is not JSON.
Future<String> renderExamples(
  SendRequest send, {
  List<ExampleCall> calls = kExampleCalls,
  List<ExampleRead> reads = kExampleReads,
}) async {
  final tools = [
    for (final tool in (await send('tools/list', const {}))['tools'] as List)
      tool as Map<String, dynamic>,
  ];
  final names = [for (final tool in tools) tool['name'] as String];
  for (final call in calls) {
    if (!names.contains(call.tool)) {
      throw ExamplesException(
        'kExampleCalls: the server registers no tool named ${call.tool}. '
        'Remove the call or correct its name.',
      );
    }
  }
  for (final name in names) {
    if (!calls.any((call) => call.tool == name)) {
      throw ExamplesException(
        'kExampleCalls: the server registers $name and no call shows it. '
        'Add a call.',
      );
    }
  }

  final templates = [
    for (final template
        in (await send(
              'resources/templates/list',
              const {},
            ))['resourceTemplates']
            as List)
      template as Map<String, dynamic>,
  ];
  final resources = [
    for (final resource
        in (await send('resources/list', const {}))['resources'] as List)
      resource as Map<String, dynamic>,
  ];

  final buffer = StringBuffer()
    ..writeln('# CoUI MCP 사용 예시')
    ..writeln()
    ..writeln(
      '<!-- 생성한 파일입니다. 고치지 말고 `$kExamplesCommand` 로 다시 만듭니다. -->',
    )
    ..writeln()
    ..writeln(
      '서버가 등록한 툴과 리소스, 그리고 툴마다 요청 하나와 그 응답입니다. '
      '응답은 서버를 실제로 띄워 받은 것이고, 생성 툴이 돌려준 코드만 줄 수로 '
      '바꿨습니다.',
    )
    ..writeln()
    ..writeln(
      '서버가 하는 일과 지금의 한계는 '
      '[MCP 가이드](../../docs_core/content/guides/mcp.md)에 있습니다.',
    )
    ..writeln()
    ..writeln('## 툴')
    ..writeln()
    ..writeln('| 툴 | 필수 인자 | 설명 |')
    ..writeln('|---|---|---|');
  for (final tool in tools) {
    final schema = tool['inputSchema'] as Map<String, dynamic>?;
    final required = [
      for (final name in schema?['required'] as List? ?? const []) '`$name`',
    ];
    buffer.writeln(
      '| `${tool['name']}` | ${required.isEmpty ? '—' : required.join(', ')} '
      '| ${_cell(tool['description'])} |',
    );
  }

  buffer
    ..writeln()
    ..writeln('## 리소스')
    ..writeln()
    ..writeln('| URI | 설명 |')
    ..writeln('|---|---|');
  for (final template in templates) {
    buffer.writeln(
      '| `${template['uriTemplate']}` | ${_cell(template['description'])} |',
    );
  }
  for (final resource in resources) {
    buffer.writeln(
      '| `${resource['uri']}` | ${_cell(resource['description'])} |',
    );
  }

  buffer
    ..writeln()
    ..writeln('## 툴 호출')
    ..writeln()
    ..writeln(
      '`$kCodeKey`의 값은 줄 수만 적습니다. 생성 툴의 코드는 킷의 지금 API보다 '
      '오래된 템플릿에서 나와, 킷에 없는 이름을 씁니다. 응답의 `imports`와 '
      '속성 목록도 같은 템플릿에서 나옵니다. 받은 코드는 `dart analyze`로 '
      '확인하고, 실제 이름과 import는 컴포넌트의 예제 리소스에서 읽습니다.',
    );
  String? section;
  for (final call in calls) {
    if (call.tool != section) {
      section = call.tool;
      buffer
        ..writeln()
        ..writeln('### `${call.tool}`');
    }
    final request = {'name': call.tool, 'arguments': call.arguments};
    final result = await send('tools/call', request);
    final content = result['content'] as List?;
    final first = content == null || content.isEmpty
        ? null
        : content.first as Map<String, dynamic>;
    final text = first?['text'];
    if (result['isError'] == true || text is! String) {
      throw ExamplesException(
        'kExampleCalls: the server answered the call of ${call.tool} '
        '("${call.title}") with an error: ${text ?? result}',
      );
    }
    buffer
      ..writeln()
      ..writeln('**${call.title}**')
      ..writeln()
      ..writeln('요청:')
      ..writeln()
      ..writeln('```json')
      ..writeln(_pretty(request))
      ..writeln('```')
      ..writeln()
      ..writeln('응답:')
      ..writeln()
      ..writeln('```json')
      ..writeln(
        _pretty(_withoutCode(_decode(text, 'the call of ${call.tool}'))),
      )
      ..writeln('```');
  }

  buffer
    ..writeln()
    ..writeln('## 리소스 읽기');
  for (final read in reads) {
    final result = await send('resources/read', {'uri': read.uri});
    final contents = result['contents'] as List?;
    final first = contents == null || contents.isEmpty
        ? null
        : contents.first as Map<String, dynamic>;
    final text = first?['text'];
    if (text is! String) {
      throw ExamplesException(
        'kExampleReads: the server holds no text at ${read.uri}.',
      );
    }
    buffer
      ..writeln()
      ..writeln('### ${read.title}')
      ..writeln()
      ..writeln('`${read.uri}`')
      ..writeln()
      ..writeln('```json')
      ..writeln(_pretty(_decode(text, 'the resource ${read.uri}')))
      ..writeln('```');
  }

  return buffer.toString();
}

/// The text of a table cell: one line, with `|` escaped.
String _cell(Object? value) => value is String && value.isNotEmpty
    ? value.replaceAll('\n', ' ').replaceAll('|', r'\|')
    : '—';

const JsonEncoder _encoder = JsonEncoder.withIndent('  ');

String _pretty(Object? value) => _encoder.convert(value);

Object? _decode(String text, String what) {
  try {
    return json.decode(text);
  } on FormatException {
    throw ExamplesException(
      'The server answered $what with text that is not JSON.',
    );
  }
}

/// [value] with the code under [kCodeKey] replaced by its number of lines,
/// at any depth.
Object? _withoutCode(Object? value) => switch (value) {
  final Map<String, dynamic> map => {
    for (final MapEntry(:key, value: inner) in map.entries)
      key: key == kCodeKey && inner is String
          ? '(Dart ${'\n'.allMatches(inner.trimRight()).length + 1}줄)'
          : _withoutCode(inner),
  },
  final List<dynamic> list => [for (final item in list) _withoutCode(item)],
  _ => value,
};

/// The variables that point the server at other data than its package's.
/// The file is written from the data of the package, whatever the shell that
/// runs the command has set.
const String kServerVariablePrefix = 'COUI_';

/// [environment] without the variables the server reads its paths from.
Map<String, String> serverEnvironment(Map<String, String> environment) => {
  for (final MapEntry(:key, :value) in environment.entries)
    if (!key.toUpperCase().startsWith(kServerVariablePrefix)) key: value,
};

/// A client of the server process: one JSON-RPC message for each line.
class ServerClient {
  ServerClient._(this._process) {
    _process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_onLine);
    _process.stderr.transform(utf8.decoder).listen(_log.write);
    // A write to a server that has stopped fails. The request that wrote it
    // reports the stop.
    unawaited(_process.stdin.done.catchError((Object _) {}));
    // A server that stops answers nothing more. Without this, a request to
    // it would wait for its whole minute.
    unawaited(
      _process.exitCode.then((code) {
        _stopped = code;
        final waiting = [..._pending.values];
        _pending.clear();
        for (final reply in waiting) {
          reply.completeError(_stoppedError(code));
        }
      }),
    );
  }

  /// Starts the server of the package under [root], on the data of that
  /// package: without the variables in [environment] that point the server
  /// at other data.
  static Future<ServerClient> start({
    String root = '.',
    Map<String, String>? environment,
  }) async => ServerClient._(
    await Process.start(
      Platform.resolvedExecutable,
      ['bin/coui_mcp.dart'],
      workingDirectory: root,
      environment: serverEnvironment(environment ?? Platform.environment),
      includeParentEnvironment: false,
    ),
  );

  final Process _process;
  final Map<int, Completer<Map<String, dynamic>>> _pending = {};
  final StringBuffer _log = StringBuffer();
  int _nextId = 0;
  int? _stopped;

  ExamplesException _stoppedError(int code) => ExamplesException(
    'The server stopped with exit code $code. It wrote:\n$_log',
  );

  void _onLine(String line) {
    if (line.trim().isEmpty) return;
    final Object? message;
    try {
      message = json.decode(line);
    } on FormatException {
      // Not a message. Kept for the error that says what the server wrote.
      _log.writeln(line);

      return;
    }
    if (message is! Map<String, dynamic>) return;
    final id = message['id'];
    if (id is int) _pending.remove(id)?.complete(message);
  }

  /// Sends a request and returns its result. Throws an [ExamplesException]
  /// for an error reply and for no reply within a minute.
  Future<Map<String, dynamic>> result(
    String method,
    Map<String, dynamic> params,
  ) async {
    if (_stopped case final code?) throw _stoppedError(code);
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
    final message = await reply.future.timeout(
      const Duration(minutes: 1),
      onTimeout: () => throw ExamplesException(
        'No reply to $method. The server wrote:\n$_log',
      ),
    );
    final error = message['error'];
    if (error != null) {
      throw ExamplesException(
        'The server answered $method $params with $error',
      );
    }

    return message['result'] as Map<String, dynamic>;
  }

  /// Sends a notification. The server does not reply to one.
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
