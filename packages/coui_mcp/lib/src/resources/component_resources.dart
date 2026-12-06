import 'dart:convert';
import 'dart:io';

import 'package:coui_mcp/src/resources/component_names.dart';
import 'package:coui_mcp/src/tools/platform_target.dart';
import 'package:path/path.dart' as path;

/// Component resource handler for granular component documentation
class ComponentResources {
  /// Creates a new ComponentResources with the given [dataPath] and [docsPath].
  ComponentResources({required this.dataPath, required this.docsPath});

  /// Path to the data directory.
  final String dataPath;

  /// Path to the documentation directory.
  final String docsPath;
  Map<String, dynamic>? _componentMetadata;

  /// Get a granular component resource
  Future<Map<String, dynamic>> getResource(String uri) async {
    // `coui://component/{name}/{section}` — the scheme's `//` puts an empty
    // segment before the path when split on '/', so pathSegments (which
    // treats "component" as the URI authority) is used instead of manual
    // index arithmetic. `examples` takes one more segment, the platform.
    final pathSegments = Uri.parse(uri).pathSegments;

    if (pathSegments.isEmpty) {
      throw Exception('Invalid component URI format: $uri');
    }

    final componentName = pathSegments[0];
    final section = pathSegments.length > 1 ? pathSegments[1] : 'overview';
    final rest = pathSegments.skip(2).where((segment) => segment.isNotEmpty);
    if (rest.length > (section == 'examples' ? 1 : 0)) {
      throw Exception('Invalid component URI format: $uri');
    }

    // Load metadata if not already loaded
    _componentMetadata ??= await _loadComponentMetadata();

    // Find the component
    final components = (_componentMetadata!['components'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final component = findComponent(components, componentName);
    if (component == null) {
      throw Exception('Component not found: $componentName');
    }

    // Return the requested section
    switch (section) {
      case 'overview':
        return _getOverview(component, uri);
      case 'examples':
        return await _getExamples(component, uri, rest.firstOrNull);
      case 'api':
        return _getApi(component, uri);
      case 'accessibility':
        return _getAccessibility(component, uri);
      case 'full':
        return _getFull(component, uri);
      default:
        throw Exception('Unknown section: $section');
    }
  }

  /// Get component overview (basic info)
  Map<String, dynamic> _getOverview(
    Map<String, dynamic> component,
    String uri,
  ) {
    final overview = {
      'name': component['name'],
      'displayName': component['displayName'],
      'description': component['description'],
      if (component['category'] != null) 'category': component['category'],
      if (component['documentation'] != null)
        'documentation': component['documentation'],
      if (component['platforms'] != null) 'platforms': component['platforms'],
    };

    return {
      'contents': [
        {
          'uri': uri,
          'mimeType': 'application/json',
          'text': json.encode(overview),
        },
      ],
    };
  }

  /// Get component examples section.
  ///
  /// The examples of a platform are one bundled Markdown file,
  /// `components/examples/<platform>/<name>.md`. Without a [target] the
  /// result holds the file of every platform the component supports.
  Future<Map<String, dynamic>> _getExamples(
    Map<String, dynamic> component,
    String uri,
    String? target,
  ) async {
    final name = component['name'] as String;
    final platforms =
        (component['platforms'] as Map<String, dynamic>?) ?? const {};

    final List<String> wanted;
    if (target == null) {
      wanted = [
        for (final entry in platforms.entries)
          if (_isSupported(entry.value)) entry.key,
      ];
    } else {
      final platform = PlatformTarget.tryParse(target)?.name;
      if (platform == null || !platforms.containsKey(platform)) {
        throw Exception(
          'Unknown platform: $target. Known: ${platforms.keys.join(', ')}',
        );
      }
      if (!_isSupported(platforms[platform])) {
        throw Exception('Component $name is not available for $platform');
      }
      wanted = [platform];
    }
    if (wanted.isEmpty) {
      throw Exception('Component $name has no examples');
    }

    final documents = <String>[];
    for (final platform in wanted) {
      final file = File(
        path.join(dataPath, 'components', 'examples', platform, '$name.md'),
      );
      if (!file.existsSync()) {
        throw Exception('Examples file not found: ${file.path}');
      }
      documents.add((await file.readAsString()).trimRight());
    }

    return {
      'contents': [
        {
          'uri': uri,
          'mimeType': 'text/markdown',
          'text': '${documents.join('\n\n')}\n',
        },
      ],
    };
  }

  static bool _isSupported(Object? platform) =>
      platform is Map<String, dynamic> && platform['supported'] == true;

  /// Get component API reference
  Map<String, dynamic> _getApi(Map<String, dynamic> component, String uri) {
    final api = {
      'component': component['name'],
      'displayName': component['displayName'],
      'properties': component['properties'] ?? <String, dynamic>{},
      'variants': component['variants'] ?? <String, dynamic>{},
      'sizes': component['sizes'] ?? <dynamic>[],
    };

    return {
      'contents': [
        {
          'uri': uri,
          'mimeType': 'application/json',
          'text': json.encode(api),
        },
      ],
    };
  }

  /// Get accessibility information
  Map<String, dynamic> _getAccessibility(
    Map<String, dynamic> component,
    String uri,
  ) {
    final accessibility =
        component['accessibility'] as Map<String, dynamic>? ??
        {
          'wcagLevel': 'AA',
          'keyboardNavigable': true,
          'screenReaderSupport': true,
        };

    final accessibilityDoc =
        '''
# ${component['displayName']} Accessibility

## WCAG Compliance
Level: ${accessibility['wcagLevel']}

## Features
- Keyboard Navigation: ${accessibility['keyboardNavigable']}
- Screen Reader Support: ${accessibility['screenReaderSupport']}
${accessibility['minTouchTarget'] != null ? '- Minimum Touch Target: ${accessibility['minTouchTarget']}' : ''}

## Best Practices
- Provide meaningful labels for screen readers
- Ensure sufficient color contrast
- Support keyboard navigation
- Maintain focus indicators
''';

    return {
      'contents': [
        {
          'uri': uri,
          'mimeType': 'text/markdown',
          'text': accessibilityDoc,
        },
      ],
    };
  }

  /// Get full component documentation
  Map<String, dynamic> _getFull(Map<String, dynamic> component, String uri) {
    return {
      'contents': [
        {
          'uri': uri,
          'mimeType': 'application/json',
          'text': json.encode(component),
        },
      ],
    };
  }

  /// Load component metadata from JSON file
  Future<Map<String, dynamic>> _loadComponentMetadata() async {
    // Bundled at data/components/component_metadata.json, not under docs/.
    final metadataPath = path.join(
      dataPath,
      'components',
      'component_metadata.json',
    );
    final file = File(metadataPath);

    if (!file.existsSync()) {
      throw Exception('Component metadata file not found: $metadataPath');
    }

    final content = await file.readAsString();
    final components = json.decode(content) as List<dynamic>;

    return {
      'components': components,
    };
  }
}
