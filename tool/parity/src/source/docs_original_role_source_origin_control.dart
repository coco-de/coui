import 'dart:convert';

/// Commands correlate an already owned channel; they never grant admission.
enum DocsOriginalRoleSourceOriginOperation {
  open('open'),
  startGroup('start-group'),
  acceptGroup('accept-group'),
  queryOrigin('query-origin'),
  requireCurrent('require-current'),
  finishGroup('finish-group'),
  abortGroup('abort-group'),
  close('close');

  const DocsOriginalRoleSourceOriginOperation(this.wireName);
  final String wireName;
}

/// Phase ordering, one-shot acceptance, post-current revocation and actual
/// owner unmount are enforced by the existing actor, never by this DTO.
/// A group starts with retained raw sources, accepts each ordered role once,
/// then queries origin and checks currentness before finish revokes/unmounts.
/// Another group cannot start until that actual owner has finished closing.
/// Web's sole proof entry invokes query-origin through its retained closure;
/// its general command entry rejects that operation. Native uses the selector.
final class DocsOriginalRoleSourceOriginCommand {
  DocsOriginalRoleSourceOriginCommand({
    required this.operation,
    required this.runId,
    required this.originalKey,
    required this.slot,
  }) {
    if (runId.trim().isEmpty ||
        (isRunLevel
            ? originalKey != null || slot != null
            : originalKey == null ||
                  originalKey!.trim().isEmpty ||
                  slot == null ||
                  slot! < 0 ||
                  slot! > 9007199254740991)) {
      throw const FormatException('Exact original role command required.');
    }
  }

  factory DocsOriginalRoleSourceOriginCommand.fromJson(Object? value) {
    const keys = {'namespace', 'operation', 'runId', 'originalKey', 'slot'};
    if (value is! Map ||
        value.keys.any((key) => key is! String) ||
        value.length != keys.length ||
        !keys.every(value.containsKey) ||
        value['namespace'] != namespace ||
        value['runId'] is! String ||
        (value['originalKey'] != null && value['originalKey'] is! String) ||
        (value['slot'] != null && value['slot'] is! int)) {
      throw const FormatException('Closed original role command required.');
    }
    final operations = DocsOriginalRoleSourceOriginOperation.values.where(
      (operation) => operation.wireName == value['operation'],
    );
    if (operations.length != 1) {
      throw const FormatException('Unknown original role operation.');
    }
    return DocsOriginalRoleSourceOriginCommand(
      operation: operations.single,
      runId: value['runId']! as String,
      originalKey: value['originalKey'] as String?,
      slot: value['slot'] as int?,
    );
  }

  factory DocsOriginalRoleSourceOriginCommand.fromLiteral(String literal) =>
      DocsOriginalRoleSourceOriginCommand.fromJson(jsonDecode(literal));

  static const namespace = 'docs-original-role-source-origin-control-v2';
  final DocsOriginalRoleSourceOriginOperation operation;
  final String runId;
  final String? originalKey;
  final int? slot;
  bool get isRunLevel =>
      operation == DocsOriginalRoleSourceOriginOperation.open ||
      operation == DocsOriginalRoleSourceOriginOperation.close;

  Map<String, Object?> toJson() => {
    'namespace': namespace,
    'operation': operation.wireName,
    'runId': runId,
    'originalKey': originalKey,
    'slot': slot,
  };
}
