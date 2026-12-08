import 'dart:convert';
import 'dart:io';

import 'package:coui_mcp/src/config/coui_mcp_config.dart';
import 'package:coui_mcp/src/resources/category_resources.dart';
import 'package:coui_mcp/src/resources/component_names.dart';
import 'package:coui_mcp/src/resources/component_resources.dart';
import 'package:coui_mcp/src/resources/token_resources.dart';
import 'package:coui_mcp/src/tools/example_tools.dart';
import 'package:mcp_dart/mcp_dart.dart';
import 'package:path/path.dart' as p;

/// Type alias for template variables used in resource templates.
typedef TemplateVariables = Map<String, dynamic>;

/// CoUI MCP Server using mcp_dart SDK.
///
/// An MCP server over the CoUI component documentation, for Flutter and
/// Jaspr: tools that search it and return its examples, and resources to
/// read it by part.
class CouiMcpServer {
  /// Creates a new CouiMcpServer with the given [config].
  ///
  /// If [config] is not provided, it will use defaults with optional
  /// [docsPath] for backward compatibility.
  CouiMcpServer({
    String? docsPath,
    CouiMcpConfig? config,
  }) : _config = config ?? CouiMcpConfig(docsPath: docsPath) {
    _initializeResourceHandlers();
    _server = _createServer();
  }

  /// Server configuration.
  final CouiMcpConfig _config;

  /// Path to the documentation directory.
  ///
  /// This is derived from the configuration for backward compatibility.
  String get docsPath => _config.resolvedDocsPath;

  /// Component metadata cache.
  List<Map<String, dynamic>>? _componentMetadata;

  /// The underlying MCP server instance.
  late final McpServer _server;

  // Resource handlers
  late final ComponentResources _componentResources;
  late final TokenResources _tokenResources;
  late final CategoryResources _categoryResources;

  // The tools that answer with examples of the documentation.
  late final ExampleTools _exampleTools;

  void _initializeResourceHandlers() {
    _componentResources = ComponentResources(
      dataPath: _config.resolvedDataPath,
      docsPath: _config.resolvedDocsPath,
    );
    _tokenResources = TokenResources(
      tokensPath: _config.tokensPath,
    );
    _categoryResources = CategoryResources(
      dataPath: _config.resolvedDataPath,
      docsPath: _config.resolvedDocsPath,
    );
    _exampleTools = ExampleTools(dataPath: _config.resolvedDataPath);
  }

  McpServer _createServer() {
    return McpServer(
      const Implementation(
        name: 'coui-mcp',
        version: '2.1.0',
      ),
      options: const McpServerOptions(
        capabilities: ServerCapabilities(
          tools: ServerCapabilitiesTools(),
          resources: ServerCapabilitiesResources(),
        ),
      ),
    );
  }

  /// Starts the MCP server with stdio transport.
  Future<void> start() async {
    // Load component metadata first
    await _loadComponentMetadata();

    // Register all tools
    _registerTools();

    // Register all resources
    _registerResources();

    // Create stdio transport and connect
    final transport = StdioServerTransport();
    await _server.connect(transport);
  }

  void _registerTools() {
    // Documentation tools
    _server.registerTool(
      'search_components',
      description: 'Search CoUI components by name or description',
      inputSchema: ToolInputSchema(
        properties: {
          'query': JsonSchema.string(
            description: 'Search query for component name or description',
          ),
        },
        required: const ['query'],
      ),
      callback: _handleSearchComponents,
    );

    _server.registerTool(
      'get_component_details',
      description: 'Get detailed information about a specific component',
      inputSchema: ToolInputSchema(
        properties: {
          'component_name': JsonSchema.string(
            description: 'Name of the component to get details for',
          ),
        },
        required: const ['component_name'],
      ),
      callback: _handleGetComponentDetails,
    );

    // Tools that answer with examples of the documentation. They write no
    // code: see ExampleTools.
    _server.registerTool(
      'generate_component',
      description: kGenerateComponentDescription,
      inputSchema: ToolInputSchema(
        properties: {
          'component_name': JsonSchema.string(
            description: 'Name of the component',
          ),
          'target': JsonSchema.string(description: kTargetDescription),
          'variant': JsonSchema.string(
            description:
                'Name of the example to return, from "variants" of a '
                'reply. Without it, the default example.',
          ),
        },
        required: const ['component_name'],
      ),
      callback: _handleGenerateComponent,
    );

    _server.registerTool(
      'generate_pattern',
      description: kGeneratePatternDescription,
      inputSchema: ToolInputSchema(
        properties: {
          'pattern_name': JsonSchema.string(
            description: 'Name of the pattern, from list_patterns',
          ),
          'target': JsonSchema.string(description: kTargetDescription),
        },
        required: const ['pattern_name'],
      ),
      callback: _handleGeneratePattern,
    );

    _server.registerTool(
      'list_patterns',
      description: kListPatternsDescription,
      inputSchema: const ToolInputSchema(
        properties: <String, JsonSchema>{},
      ),
      callback: _handleListPatterns,
    );
  }

  void _registerResources() {
    // Component resources
    _server.registerResourceTemplate(
      'Component Overview',
      ResourceTemplateRegistration(
        'coui://component/{name}/overview',
        listCallback: null,
      ),
      (
        description: 'Name, summary, category and the class on each platform',
        mimeType: null,
      ),
      _handleComponentOverviewResource,
    );

    _server.registerResourceTemplate(
      'Component Examples',
      ResourceTemplateRegistration(
        'coui://component/{name}/examples',
        listCallback: null,
      ),
      (
        description:
            'The examples of the documentation, for every platform the '
            'component supports',
        mimeType: null,
      ),
      _handleComponentExamplesResource,
    );

    _server.registerResourceTemplate(
      'Component Examples for One Platform',
      ResourceTemplateRegistration(
        'coui://component/{name}/examples/{target}',
        listCallback: null,
      ),
      (
        description: 'The same examples for flutter or jaspr only',
        mimeType: null,
      ),
      _handleComponentExamplesResource,
    );

    _server.registerResourceTemplate(
      'Component API',
      ResourceTemplateRegistration(
        'coui://component/{name}/api',
        listCallback: null,
      ),
      (
        description: 'API reference with properties and variants',
        mimeType: null,
      ),
      _handleComponentApiResource,
    );

    _server.registerResourceTemplate(
      'Accessibility Info',
      ResourceTemplateRegistration(
        'coui://component/{name}/accessibility',
        listCallback: null,
      ),
      (description: 'WCAG compliance and a11y guidelines', mimeType: null),
      _handleComponentAccessibilityResource,
    );

    // Token resources
    _server.registerResourceTemplate(
      'Design Tokens',
      ResourceTemplateRegistration(
        'coui://tokens/{type}',
        listCallback: null,
      ),
      (
        description:
            'Design system tokens (colors, spacing, typography, sizes)',
        mimeType: null,
      ),
      _handleTokenResource,
    );

    // Category resources
    _server.registerResourceTemplate(
      'Category Resources',
      ResourceTemplateRegistration(
        'coui://category/{category}',
        listCallback: null,
      ),
      (description: 'Components grouped by category', mimeType: null),
      _handleCategoryResource,
    );

    // Whole documents. They are generated from the documentation, like the
    // component data: see docs/contributing/mcp-data.md.
    _server.registerResource(
      'CoUI Guide for Coding Agents',
      'coui://docs/llm-guide',
      (
        description: 'Setup for both platforms and a line for every component',
        mimeType: null,
      ),
      _handleLlmGuideResource,
    );

    _server.registerResource(
      'Quick Reference',
      'coui://docs/quick-reference',
      (
        description: 'Every component with its class on each platform',
        mimeType: null,
      ),
      _handleQuickReferenceResource,
    );

    _server.registerResource(
      'Common UI Patterns',
      'coui://docs/common-patterns',
      (
        description:
            'Default examples of the components common screens are built from',
        mimeType: null,
      ),
      _handleCommonPatternsResource,
    );

    _server.registerResource(
      'Component Metadata',
      'coui://docs/component-metadata',
      (
        description: 'JSON metadata of every documented component',
        mimeType: null,
      ),
      _handleComponentMetadataResource,
    );
  }

  // Tool handlers

  Future<CallToolResult> _handleSearchComponents(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async {
    final query = (args['query'] as String? ?? '').toLowerCase();
    final components = _componentMetadata ?? [];

    final results = searchComponents(components, query);

    return CallToolResult(
      content: [
        TextContent(
          text: json.encode({
            'query': query,
            'results_count': results.length,
            'results': results,
          }),
        ),
      ],
    );
  }

  Future<CallToolResult> _handleGetComponentDetails(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async {
    final componentName = args['component_name'] as String? ?? '';
    final component = findComponent(_componentMetadata ?? [], componentName);

    if (component == null) {
      return CallToolResult(
        isError: true,
        content: [
          TextContent(
            text: json.encode({
              'error': 'Component not found: $componentName',
            }),
          ),
        ],
      );
    }

    return CallToolResult(
      content: [
        TextContent(text: json.encode(component)),
      ],
    );
  }

  Future<CallToolResult> _handleGenerateComponent(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async => _toolResultFromMap(_exampleTools.generateComponent(args));

  Future<CallToolResult> _handleGeneratePattern(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async => _toolResultFromMap(_exampleTools.generatePattern(args));

  Future<CallToolResult> _handleListPatterns(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async => _toolResultFromMap(_exampleTools.listPatterns());

  CallToolResult _toolResultFromMap(Map<String, dynamic> result) {
    final content = result['content'] as List<dynamic>?;
    if (content != null && content.isNotEmpty) {
      final firstContent = content.first as Map<String, dynamic>;
      final text = firstContent['text'] as String? ?? json.encode(result);
      return CallToolResult(
        isError: result['isError'] == true,
        content: [TextContent(text: text)],
      );
    }
    return CallToolResult(
      content: [TextContent(text: json.encode(result))],
    );
  }

  // Resource template handlers

  Future<ReadResourceResult> _handleComponentOverviewResource(
    Uri uri,
    TemplateVariables vars,
    RequestHandlerExtra extra,
  ) async {
    final resourceUri = uri.toString();
    final result = await _componentResources.getResource(resourceUri);
    return _readResourceResultFromMap(uri, result);
  }

  Future<ReadResourceResult> _handleComponentExamplesResource(
    Uri uri,
    TemplateVariables vars,
    RequestHandlerExtra extra,
  ) async {
    final resourceUri = uri.toString();
    final result = await _componentResources.getResource(resourceUri);
    return _readResourceResultFromMap(uri, result);
  }

  Future<ReadResourceResult> _handleComponentApiResource(
    Uri uri,
    TemplateVariables vars,
    RequestHandlerExtra extra,
  ) async {
    final resourceUri = uri.toString();
    final result = await _componentResources.getResource(resourceUri);
    return _readResourceResultFromMap(uri, result);
  }

  Future<ReadResourceResult> _handleComponentAccessibilityResource(
    Uri uri,
    TemplateVariables vars,
    RequestHandlerExtra extra,
  ) async {
    final resourceUri = uri.toString();
    final result = await _componentResources.getResource(resourceUri);
    return _readResourceResultFromMap(uri, result);
  }

  Future<ReadResourceResult> _handleTokenResource(
    Uri uri,
    TemplateVariables vars,
    RequestHandlerExtra extra,
  ) async {
    final resourceUri = uri.toString();
    final result = await _tokenResources.getResource(resourceUri);
    return _readResourceResultFromMap(uri, result);
  }

  Future<ReadResourceResult> _handleCategoryResource(
    Uri uri,
    TemplateVariables vars,
    RequestHandlerExtra extra,
  ) async {
    final resourceUri = uri.toString();
    final result = await _categoryResources.getResource(resourceUri);
    return _readResourceResultFromMap(uri, result);
  }

  ReadResourceResult _readResourceResultFromMap(
    Uri uri,
    Map<String, dynamic> result,
  ) {
    final contents = result['contents'] as List<dynamic>?;
    if (contents != null && contents.isNotEmpty) {
      final firstContent = contents.first as Map<String, dynamic>;
      return ReadResourceResult(
        contents: [
          TextResourceContents(
            uri: uri.toString(),
            mimeType: firstContent['mimeType'] as String? ?? 'application/json',
            text: firstContent['text'] as String? ?? '',
          ),
        ],
      );
    }

    throw McpError(
      ErrorCode.invalidRequest.value,
      'Resource not found: $uri',
    );
  }

  // Static resource handlers

  Future<ReadResourceResult> _handleLlmGuideResource(
    Uri uri,
    RequestHandlerExtra extra,
  ) async {
    final filePath = p.join(docsPath, 'llm_guide.md');
    return _readFileResource(uri, filePath);
  }

  Future<ReadResourceResult> _handleQuickReferenceResource(
    Uri uri,
    RequestHandlerExtra extra,
  ) async {
    final filePath = p.join(docsPath, 'quick_reference.md');
    return _readFileResource(uri, filePath);
  }

  Future<ReadResourceResult> _handleCommonPatternsResource(
    Uri uri,
    RequestHandlerExtra extra,
  ) async {
    final filePath = p.join(docsPath, 'common_patterns.md');
    return _readFileResource(uri, filePath);
  }

  Future<ReadResourceResult> _handleComponentMetadataResource(
    Uri uri,
    RequestHandlerExtra extra,
  ) async {
    // Bundled at data/components/component_metadata.json, not under docs/.
    final filePath = p.join(_config.componentsPath, 'component_metadata.json');
    return _readFileResource(uri, filePath);
  }

  Future<ReadResourceResult> _readFileResource(
    Uri uri,
    String filePath,
  ) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw McpError(
        ErrorCode.invalidRequest.value,
        'File not found: $filePath',
      );
    }

    final content = await file.readAsString();
    return ReadResourceResult(
      contents: [
        TextResourceContents(
          uri: uri.toString(),
          mimeType: filePath.endsWith('.json')
              ? 'application/json'
              : 'text/markdown',
          text: content,
        ),
      ],
    );
  }

  Future<void> _loadComponentMetadata() async {
    // Try loading from data/components first (bundled data)
    final bundledPath = p.join(
      _config.componentsPath,
      'component_metadata.json',
    );
    final bundledFile = File(bundledPath);

    // Fallback to legacy docs path
    final legacyPath = p.join(
      _config.resolvedDocsPath,
      'component_metadata.json',
    );
    final legacyFile = File(legacyPath);

    File? metadataFile;
    if (bundledFile.existsSync()) {
      metadataFile = bundledFile;
    } else if (legacyFile.existsSync()) {
      metadataFile = legacyFile;
    }

    if (metadataFile != null) {
      final content = await metadataFile.readAsString();
      final decoded = json.decode(content) as List;
      _componentMetadata = decoded.cast<Map<String, dynamic>>();
    }
  }
}
