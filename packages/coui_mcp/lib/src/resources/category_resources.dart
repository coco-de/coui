import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as path;

/// Category resource handler for component categorization
class CategoryResources {
  /// Category resources constructor
  CategoryResources({required this.dataPath, required this.docsPath});

  /// Path to the data directory (component_metadata.json lives under
  /// `<dataPath>/components/`, not under [docsPath]).
  final String dataPath;

  /// Path to the documentation directory
  final String docsPath;

  /// Components by the `category` field of their metadata, in the order
  /// the metadata lists them.
  Map<String, List<Map<String, dynamic>>>? _categorizedComponents;

  /// The category of a component whose metadata states none.
  static const String uncategorized = 'other';

  /// Get category resource
  Future<Map<String, dynamic>> getResource(String uri) async {
    // `coui://category/{category}` — pathSegments treats "category" as the
    // URI authority, so the actual category is pathSegments[0] (see
    // ComponentResources.getResource for why not uri.split('/')).
    final pathSegments = Uri.parse(uri).pathSegments;

    if (pathSegments.isEmpty) {
      throw Exception('Invalid category URI format: $uri');
    }

    final categoryName = pathSegments[0];

    // Load and categorize components if not already done
    _categorizedComponents ??= await _categorizeComponents();

    // Handle special 'all' category
    if (categoryName == 'all') {
      return _getAllCategories(uri);
    }

    // Get specific category
    if (!_categorizedComponents!.containsKey(categoryName)) {
      throw Exception(
        'Unknown category: $categoryName. '
        'Known: ${_categorizedComponents!.keys.join(', ')}, all',
      );
    }

    final components = _categorizedComponents![categoryName]!;

    return {
      'contents': [
        {
          'uri': uri,
          'mimeType': 'application/json',
          'text': json.encode({
            'category': categoryName,
            'count': components.length,
            'components': components,
          }),
        },
      ],
    };
  }

  /// Get all categories overview
  Map<String, dynamic> _getAllCategories(String uri) {
    final overview = _categorizedComponents!.map((category, components) {
      return MapEntry(category, {
        'count': components.length,
        'components': components.map((comp) => comp['name']).toList(),
      });
    });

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

  /// Categorize all components
  Future<Map<String, List<Map<String, dynamic>>>>
  _categorizeComponents() async {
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

    // The category is the one the metadata states, which the overview of a
    // component shows too. Categories appear in the order of their first
    // component.
    final categorized = <String, List<Map<String, dynamic>>>{};
    for (final component in components) {
      final componentMap = component as Map<String, dynamic>;
      final category = componentMap['category'] as String? ?? uncategorized;
      categorized.putIfAbsent(category, () => []).add(componentMap);
    }

    return categorized;
  }
}
