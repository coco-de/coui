import 'dart:convert';

enum DocsNativeAuthoredCaseOperation {
  query('query-authored-case'),
  requireCurrent('require-case-current'),
  captureSelectedRootRaster('capture-selected-root-raster'),
  captureSelectedLogicalSurface('capture-selected-logical-surface'),
  captureViewportFrame('capture-viewport-frame');

  const DocsNativeAuthoredCaseOperation(this.wireName);
  final String wireName;
}

/// The dedicated fixed profile only. These correlation fields grant nothing.
final class DocsNativeAuthoredCaseCommand {
  DocsNativeAuthoredCaseCommand({
    required this.operation,
    required this.runId,
    required this.originalKey,
    required this.slot,
  }) {
    if (runId.trim().isEmpty || originalKey.trim().isEmpty || slot < 0) {
      throw const FormatException(
        'Original authored-case correlation required.',
      );
    }
  }

  factory DocsNativeAuthoredCaseCommand.fromJson(Object? value) {
    const keys = {'namespace', 'operation', 'runId', 'originalKey', 'slot'};
    if (value is! Map<String, Object?> ||
        value.length != keys.length ||
        !value.keys.toSet().containsAll(keys) ||
        value['namespace'] != namespace ||
        value['runId'] is! String ||
        value['originalKey'] is! String ||
        value['slot'] is! int) {
      throw const FormatException('Closed authored-case command required.');
    }
    final operations = DocsNativeAuthoredCaseOperation.values
        .where((operation) => operation.wireName == value['operation'])
        .toList();
    if (operations.length != 1) {
      throw const FormatException('Unknown authored-case operation.');
    }
    return DocsNativeAuthoredCaseCommand(
      operation: operations.single,
      runId: value['runId']! as String,
      originalKey: value['originalKey']! as String,
      slot: value['slot']! as int,
    );
  }

  factory DocsNativeAuthoredCaseCommand.fromLiteral(String literal) =>
      DocsNativeAuthoredCaseCommand.fromJson(jsonDecode(literal));

  static const namespace = 'docs-native-authored-variant-row-case-control-v1';
  final DocsNativeAuthoredCaseOperation operation;
  final String runId;
  final String originalKey;
  final int slot;

  Map<String, Object?> toJson() => {
    'namespace': namespace,
    'operation': operation.wireName,
    'runId': runId,
    'originalKey': originalKey,
    'slot': slot,
  };
}
