import 'dart:convert';

/// Correlation commands on an already owned Root channel, never capabilities.
enum DocsLiveSourceControlOperation {
  open,
  startCase,
  accept,
  abort,
  close;

  /// The sole spelling in the opt-in control namespace.
  String get wireName => switch (this) {
    open => 'open',
    startCase => 'start-case',
    accept => 'accept',
    abort => 'abort',
    close => 'close',
  };
}

/// A closed data-only command. The actor supplies its own expected run/roster.
/// No decoded value can enroll an endpoint, replace a read or accept a claim.
final class DocsLiveSourceControlCommand {
  DocsLiveSourceControlCommand({
    required this.operation,
    required this.runId,
    required this.originalKey,
    required this.slot,
  }) {
    if (runId.isEmpty) {
      throw const FormatException('Live source run correlation required.');
    }
    final key = originalKey;
    final ordinal = slot;
    if (isRunLevel) {
      if (key != null || ordinal != null) {
        throw const FormatException('Run command case fields must be null.');
      }
    } else if (key == null ||
        key.isEmpty ||
        ordinal == null ||
        ordinal < 0 ||
        ordinal > _kMaximumSafeSlot) {
      throw const FormatException('Original key and roster ordinal required.');
    }
  }

  factory DocsLiveSourceControlCommand.fromJson(Object? value) {
    if (value is! Map ||
        value.keys.any((key) => key is! String) ||
        value.length != _kCommandKeys.length ||
        !_kCommandKeys.every(value.containsKey) ||
        value['namespace'] != namespace) {
      throw const FormatException('Closed live source command required.');
    }
    final operation = switch (value['operation']) {
      'open' => DocsLiveSourceControlOperation.open,
      'start-case' => DocsLiveSourceControlOperation.startCase,
      'accept' => DocsLiveSourceControlOperation.accept,
      'abort' => DocsLiveSourceControlOperation.abort,
      'close' => DocsLiveSourceControlOperation.close,
      _ => throw const FormatException('Unknown live source operation.'),
    };
    final run = value['runId'];
    final key = value['originalKey'];
    final ordinal = value['slot'];
    if (run is! String ||
        (key != null && key is! String) ||
        (ordinal != null && ordinal is! int)) {
      throw const FormatException('Live source correlation types changed.');
    }
    return DocsLiveSourceControlCommand(
      operation: operation,
      runId: run,
      originalKey: key is String ? key : null,
      slot: ordinal is int ? ordinal : null,
    );
  }

  /// Decodes frames from the independently retained trusted Root emitter.
  /// JSON key order/whitespace are immaterial. A normal decoded map does not
  /// prove rejection of duplicate raw JSON keys; no such claim is made here.
  factory DocsLiveSourceControlCommand.fromLiteral(String literal) =>
      DocsLiveSourceControlCommand.fromJson(jsonDecode(literal));

  static const namespace = 'docs-live-source-control-v1';
  final DocsLiveSourceControlOperation operation;
  final String runId;
  final String? originalKey;
  final int? slot;

  bool get isRunLevel =>
      operation == DocsLiveSourceControlOperation.open ||
      operation == DocsLiveSourceControlOperation.close;

  Map<String, Object?> toJson() => {
    'namespace': namespace,
    'operation': operation.wireName,
    'runId': runId,
    'originalKey': originalKey,
    'slot': slot,
  };
}

const _kMaximumSafeSlot = 9007199254740991;
const _kCommandKeys = {
  'namespace',
  'operation',
  'runId',
  'originalKey',
  'slot',
};
