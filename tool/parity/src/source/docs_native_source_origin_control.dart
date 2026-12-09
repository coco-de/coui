import 'dart:convert';

/// Data-only query selector. Only the fixed Native origin entry accepts it.
/// This value cannot create an accepted read, controller or authenticator.
final class DocsNativeSourceOriginQuery {
  DocsNativeSourceOriginQuery({
    required this.runId,
    required this.originalKey,
    required this.slot,
  }) {
    if (runId.trim().isEmpty ||
        originalKey.trim().isEmpty ||
        slot < 0 ||
        slot > 9007199254740991) {
      throw const FormatException(
        'Exact original Native query selector required.',
      );
    }
  }

  factory DocsNativeSourceOriginQuery.fromLiteral(String literal) =>
      DocsNativeSourceOriginQuery.fromJson(jsonDecode(literal));

  factory DocsNativeSourceOriginQuery.fromJson(Object? value) {
    if (value is! Map || value.keys.any((key) => key is! String)) {
      throw const FormatException('Closed Native origin query required.');
    }
    final data = value.cast<String, Object?>();
    if (data.length != _kKeys.length ||
        !_kKeys.every(data.containsKey) ||
        data['namespace'] != namespace ||
        data['operation'] != 'query-origin' ||
        data['runId'] is! String ||
        data['originalKey'] is! String ||
        data['slot'] is! int) {
      throw const FormatException('Closed Native origin query required.');
    }
    return DocsNativeSourceOriginQuery(
      runId: data['runId']! as String,
      originalKey: data['originalKey']! as String,
      slot: data['slot']! as int,
    );
  }

  static const namespace = 'docs-native-source-origin-proof-v1';
  final String runId;
  final String originalKey;
  final int slot;

  Map<String, Object?> toJson() => {
    'namespace': namespace,
    'operation': 'query-origin',
    'runId': runId,
    'originalKey': originalKey,
    'slot': slot,
  };
}

const _kKeys = {'namespace', 'operation', 'runId', 'originalKey', 'slot'};
