import 'dart:convert';
import 'dart:io';

import 'package:coui_mcp/src/resources/component_names.dart';
import 'package:coui_mcp/src/tools/platform_target.dart';
import 'package:path/path.dart' as p;

/// The file that lists the screen patterns, under `docs/` of the data
/// directory.
///
/// It is generated with the guides, from the same table as
/// `common_patterns.md`. See `docs/contributing/mcp-data.md`.
const String kPatternsFile = 'patterns.json';

/// How the tool list describes `generate_component`.
const String kGenerateComponentDescription =
    'Code of a CoUI component, as the documentation shows it: its default '
    'example, or the example "variant" names, with the imports of its '
    'file. For Flutter (coui_flutter) or Jaspr (coui_web).';

/// How the tool list describes `generate_pattern`.
const String kGeneratePatternDescription =
    'The components a common screen is built from, each with its default '
    'example of the documentation. The examples are not composed into one '
    'screen. For Flutter (coui_flutter) or Jaspr (coui_web).';

/// How the tool list describes `list_patterns`.
const String kListPatternsDescription =
    'The screens generate_pattern knows, with the components of each';

/// How the tool list describes the `target` argument.
const String kTargetDescription =
    'Target platform: "flutter" (coui_flutter) or "jaspr" (coui_web). '
    'Defaults to "flutter".';

/// How the tool list describes the `component_name` argument.
const String kComponentNameDescription = 'Name of the component';

/// How the tool list describes the `variant` argument.
const String kVariantDescription =
    'Name of the example to return, from "variants" of a reply. Without '
    'it, the default example.';

/// How the tool list describes the `pattern_name` argument.
const String kPatternNameDescription =
    'Name of the pattern, from list_patterns';

/// What `generate_pattern` says about the code it returns.
const String kPatternNote =
    'Each code is the default example of one component, as the '
    'documentation shows it. They are not composed into one screen.';

/// One example of a bundled examples file.
class ComponentExample {
  /// Creates an example.
  const ComponentExample({
    required this.isDefault,
    required this.variants,
    required this.code,
  });

  /// Whether the documentation shows this example first.
  final bool isDefault;

  /// The names the documentation gives this example. The default example of
  /// most components has none.
  final List<String> variants;

  /// The code, with the imports of its file.
  final String code;

  /// The heading of the example without its Markdown: `Default`,
  /// `Default (primary)` or `foldable, glass`.
  String get label {
    final names = variants.join(', ');
    if (!isDefault) return names;

    return names.isEmpty ? 'Default' : 'Default ($names)';
  }

  /// The `import` directives of [code], as they are written there. A
  /// directive that runs over several lines is kept whole.
  String get imports {
    final directives = <String>[];
    var open = false;
    for (final line in const LineSplitter().convert(code)) {
      if (!open && !_importDirective.hasMatch(line)) continue;
      directives.add(line);
      open = !line.contains(';');
    }

    return directives.join('\n');
  }
}

final RegExp _importDirective = RegExp(r'''^import\s+['"]''');
final RegExp _fenceOpening = RegExp(r'^(`{3,})dart$');
final RegExp _heading = RegExp(r'^(?:Default(?: \((.+)\))?|(.+))$');
final RegExp _names = RegExp(r'^`[^`]+`(?:, `[^`]+`)*$');
final RegExp _name = RegExp('`([^`]+)`');

/// The examples of a bundled examples file, in its order.
///
/// Such a file holds a `## ` heading for each example, followed by one
/// `dart` fence with the code. The heading is `Default`, the names of the
/// example in backticks, or both: ``Default (`primary`)``. Throws a
/// [FormatException] that names [path] for a heading without a `dart`
/// fence, a `dart` fence without a heading or without an end, a heading of
/// another shape, a file without an example, and a default example that is
/// not the first and only one. So a change of the format is noticed here
/// and not as a wrong answer.
List<ComponentExample> parseExamples(String markdown, {required String path}) {
  final examples = <ComponentExample>[];
  final lines = const LineSplitter().convert(markdown);
  String? heading;
  var index = 0;
  while (index < lines.length) {
    final line = lines[index];
    final opening = _fenceOpening.firstMatch(line);
    if (opening == null) {
      if (line.startsWith('## ')) {
        if (heading != null) {
          throw FormatException('$path: no code under "## $heading".');
        }
        heading = line.substring(3).trim();
      }
      index += 1;
      continue;
    }

    final title = heading;
    if (title == null) {
      throw FormatException('$path:${index + 1}: a fence under no heading.');
    }
    final fence = opening.group(1)!;
    final end = lines.indexOf(fence, index + 1);
    if (end == -1) {
      throw FormatException('$path:${index + 1}: a fence that never closes.');
    }

    final match = _heading.firstMatch(title)!;
    final names = match.group(1) ?? match.group(2) ?? '';
    if (names.isNotEmpty && !_names.hasMatch(names)) {
      throw FormatException('$path: cannot read the heading "## $title".');
    }
    examples.add(
      ComponentExample(
        isDefault: match.group(2) == null,
        variants: [
          for (final name in _name.allMatches(names)) name.group(1)!,
        ],
        code: lines.sublist(index + 1, end).join('\n'),
      ),
    );
    heading = null;
    index = end + 1;
  }
  if (heading != null) {
    throw FormatException('$path: no code under "## $heading".');
  }
  if (examples.isEmpty) throw FormatException('$path: no example.');
  if (!examples.first.isDefault ||
      examples.skip(1).any((example) => example.isDefault)) {
    throw FormatException(
      '$path: the first example, and only the first, is the default.',
    );
  }

  return examples;
}

/// The tools that answer with code.
///
/// None of them writes code. Each returns examples of the documentation as
/// they are bundled under `components/examples/<platform>/`: the code of a
/// preview on a component page, with the imports of its file. Those files
/// are generated, and the fence check of the repository compares the names
/// in them with the public API of the kit.
class ExampleTools {
  /// Creates the tools over the data directory at [dataPath].
  ExampleTools({required this.dataPath});

  /// The data directory. The examples are under its `components/`, and the
  /// pattern table under its `docs/`. The option that moves the guides
  /// (`--docs-path`) does not move the table: it is data of the tools.
  final String dataPath;

  List<Map<String, dynamic>>? _components;
  List<Map<String, dynamic>>? _patterns;

  /// `generate_component`: one example of a component for a platform. The
  /// default example, or the one the `variant` argument names.
  Map<String, dynamic> generateComponent(Map<String, dynamic> args) =>
      _answer(() {
        final target = _targetOf(args);
        final component = _componentOf(args['component_name']);
        final name = component['name'] as String;
        final examples = _examplesOf(component, target);

        final variant = args['variant'];
        if (variant != null && variant is! String) {
          throw const _ToolError('variant must be a string.');
        }
        final variants = <String>{
          for (final example in examples) ...example.variants,
        }.toList();
        final example = variant is String && variant.trim().isNotEmpty
            ? _exampleNamed(examples, variant)
            : examples.first;
        if (example == null) {
          throw _ToolError(
            'Component $name has no example named "$variant" for '
            '${target.name}.',
            {'variants': variants},
          );
        }

        return {
          'target': target.name,
          'component': name,
          'class': _platformOf(component, target)['className'],
          'example': example.label,
          'code': example.code,
          'imports': example.imports,
          'variants': variants,
          'documentation': component['documentation'],
          'resource': 'coui://component/$name/examples/${target.name}',
          ..._ignored(args, 'properties'),
        };
      });

  /// `list_patterns`: the screens `generate_pattern` knows.
  Map<String, dynamic> listPatterns() => _answer(() {
    final patterns = _loadPatterns();

    return {
      'patterns': [
        for (final pattern in patterns)
          {
            'name': pattern['name'],
            'title': pattern['title'],
            'description': pattern['summary'],
            'components': pattern['components'],
          },
      ],
      'count': patterns.length,
    };
  });

  /// `generate_pattern`: the default example of every component a screen is
  /// built from.
  Map<String, dynamic> generatePattern(Map<String, dynamic> args) =>
      _answer(() {
        final target = _targetOf(args);
        final patterns = _loadPatterns();
        final asked = args['pattern_name'];
        if (asked is! String || asked.trim().isEmpty) {
          throw const _ToolError('pattern_name is required.');
        }
        final key = componentKey(asked);
        final pattern = patterns
            .where(
              (pattern) => [
                pattern['name'],
                pattern['title'],
              ].any((known) => componentKey(known as String) == key),
            )
            .firstOrNull;
        if (pattern == null) {
          throw _ToolError('Pattern not found: $asked', {
            'patterns': [for (final pattern in patterns) pattern['name']],
          });
        }

        final shown = <Map<String, dynamic>>[];
        final unavailable = <String>[];
        for (final name in (pattern['components'] as List).cast<String>()) {
          final component = _componentOf(name);
          if (!_supports(component, target)) {
            unavailable.add(name);
            continue;
          }
          final example = _examplesOf(component, target).first;
          shown.add({
            'component': name,
            'class': _platformOf(component, target)['className'],
            'example': example.label,
            'code': example.code,
            'imports': example.imports,
            'documentation': component['documentation'],
          });
        }

        return {
          'target': target.name,
          'pattern': pattern['name'],
          'title': pattern['title'],
          'description': pattern['summary'],
          'components': shown,
          if (unavailable.isNotEmpty) 'unavailable': unavailable,
          'note': kPatternNote,
          ..._ignored(args, 'customization'),
        };
      });

  /// The result of a tool: the JSON of what [body] returns, or of the error
  /// it stops with.
  Map<String, dynamic> _answer(Map<String, dynamic> Function() body) {
    Map<String, dynamic> reply;
    var isError = false;
    try {
      reply = body();
    } on _ToolError catch (error) {
      reply = {'error': error.message, ...error.details};
      isError = true;
    } on FormatException catch (error) {
      reply = {'error': error.message};
      isError = true;
    } on FileSystemException catch (error) {
      reply = {'error': '${error.message}: ${error.path}'};
      isError = true;
    }

    return {
      'content': [
        {'type': 'text', 'text': json.encode(reply)},
      ],
      if (isError) 'isError': true,
    };
  }

  /// The platform [args] asks for: Flutter when it gives none. A value that
  /// names no platform is an error, and is not read as Flutter.
  PlatformTarget _targetOf(Map<String, dynamic> args) {
    final value = args['target'];
    // A client may send an argument it does not set as an empty string.
    if (value == null || (value is String && value.trim().isEmpty)) {
      return PlatformTarget.flutter;
    }
    final target = value is String ? PlatformTarget.tryParse(value) : null;
    if (target == null) {
      final known = [
        for (final target in PlatformTarget.values) target.name,
      ];
      throw _ToolError('Unknown target: $value. Known: ${known.join(', ')}');
    }

    return target;
  }

  Map<String, dynamic> _componentOf(Object? name) {
    if (name is! String || name.trim().isEmpty) {
      throw const _ToolError('component_name is required.');
    }
    final component = findComponent(_loadComponents(), name);
    if (component == null) {
      throw _ToolError('Component not found: $name', const {
        'hint': 'Find the name with search_components.',
      });
    }

    return component;
  }

  Map<String, dynamic> _platformOf(
    Map<String, dynamic> component,
    PlatformTarget target,
  ) {
    final platforms = component['platforms'];
    final platform = platforms is Map<String, dynamic>
        ? platforms[target.name]
        : null;

    return platform is Map<String, dynamic> ? platform : const {};
  }

  bool _supports(Map<String, dynamic> component, PlatformTarget target) =>
      _platformOf(component, target)['supported'] == true;

  /// The examples of [component] for [target], the default one first.
  List<ComponentExample> _examplesOf(
    Map<String, dynamic> component,
    PlatformTarget target,
  ) {
    final name = component['name'] as String;
    if (!_supports(component, target)) {
      throw _ToolError(
        'Component $name is not available for ${target.name}.',
        {
          'targets': [
            for (final other in PlatformTarget.values)
              if (_supports(component, other)) other.name,
          ],
        },
      );
    }
    final path = p.join(
      dataPath,
      'components',
      'examples',
      target.name,
      '$name.md',
    );

    return parseExamples(File(path).readAsStringSync(), path: path);
  }

  /// The example of [examples] that [variant] names: by one of its names,
  /// compared like a component name, or the first one by `default`.
  ComponentExample? _exampleNamed(
    List<ComponentExample> examples,
    String variant,
  ) {
    final key = componentKey(variant);
    for (final example in examples) {
      if (example.variants.any((name) => componentKey(name) == key)) {
        return example;
      }
    }

    return key == 'default' ? examples.first : null;
  }

  /// Names [argument] as ignored when [args] passes it. The code is an
  /// example as it is written, so nothing is applied to it.
  Map<String, dynamic> _ignored(Map<String, dynamic> args, String argument) {
    final value = args[argument];
    final isEmpty = value == null || (value is Map && value.isEmpty);

    return isEmpty
        ? const {}
        : {
            'ignored': [argument],
          };
  }

  List<Map<String, dynamic>> _loadComponents() => _components ??= _readList(
    p.join(dataPath, 'components', 'component_metadata.json'),
    strings: const ['name'],
  );

  List<Map<String, dynamic>> _loadPatterns() => _patterns ??= _readList(
    p.join(dataPath, 'docs', kPatternsFile),
    strings: const ['name', 'title', 'summary'],
    lists: const ['components'],
  );

  /// The objects of the JSON list at [path]. A data directory may be one
  /// the user points the server at, so what the tools rely on is checked
  /// here: a list of objects, with a string under each of [strings] and a
  /// list of strings under each of [lists].
  List<Map<String, dynamic>> _readList(
    String path, {
    List<String> strings = const [],
    List<String> lists = const [],
  }) {
    final decoded = json.decode(File(path).readAsStringSync());
    if (decoded is! List ||
        decoded.any((item) => item is! Map<String, dynamic>)) {
      throw FormatException('$path: expected a list of objects.');
    }
    final items = decoded.cast<Map<String, dynamic>>();
    for (final item in items) {
      for (final key in strings) {
        if (item[key] is! String) {
          throw FormatException('$path: "$key" of an entry is not a string.');
        }
      }
      for (final key in lists) {
        final value = item[key];
        if (value is! List || value.any((entry) => entry is! String)) {
          throw FormatException(
            '$path: "$key" of an entry is not a list of strings.',
          );
        }
      }
    }

    return items;
  }
}

/// What a tool answers when it cannot do what was asked.
class _ToolError implements Exception {
  const _ToolError(this.message, [this.details = const {}]);

  final String message;

  final Map<String, dynamic> details;
}
