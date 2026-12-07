import 'dart:async';

/// Source and declaration bookkeeping, independent of DOM registration.
/// Acknowledgments are supplied by the real platform bridge. Generic payloads
/// allow the state transitions to be tested without inventing a DOM lease.
final class SurfaceDomOwnerLifecycle<Declaration extends Object,
    Ack extends Object> {
  /// Uses typed accessors for the consumer acknowledgment payload.
  SurfaceDomOwnerLifecycle({
    required int Function(Ack) sequenceOf,
    required Declaration Function(Ack) declarationOf,
    required void Function(Ack) requireCurrent,
  }) : _sequenceOf = sequenceOf,
       _declarationOf = declarationOf,
       _requireCurrent = requireCurrent;

  final int Function(Ack) _sequenceOf;
  final Declaration Function(Ack) _declarationOf;
  final void Function(Ack) _requireCurrent;
  Object _sourceEpoch = Object();
  Declaration? _declaration;
  Ack? _ack;
  int _sequence = 0;
  int _acknowledgedSequence = -1;
  Completer<Ack>? _pending;

  /// The current source identity, never a shared frame or authentication ID.
  Object get sourceEpoch => _sourceEpoch;

  /// Identity only; equal-valued foreign sources are not the same lifetime.
  bool isSource(Object epoch) => identical(_sourceEpoch, epoch);

  /// Tests retained declaration identity, not value equality.
  bool isDeclaration(Declaration declaration) =>
      identical(_declaration, declaration);

  /// Retired views stay readable for the normal renderer's old/new diff.
  void guardCurrentDeclaration(
    Object epoch,
    Declaration declaration,
    void Function() requireCurrent,
  ) {
    if (isSource(epoch) && isDeclaration(declaration)) {
      requireCurrent();
    }
  }

  /// Starts the next actual declaration build without accepting an old ack.
  int declare(Declaration declaration) {
    _declaration = declaration;
    return ++_sequence;
  }

  /// Guards a post-frame callback; mounted state is checked by its real owner.
  bool isCurrentDeclaration(
    Object epoch,
    Declaration declaration,
    int sequence,
  ) => isSource(epoch) && isDeclaration(declaration) && _sequence == sequence;

  /// The owner calls this immediately before the unchanged platform read.
  void beginAcknowledgment(int sequence) => _acknowledgedSequence = sequence;

  /// Retains the actual platform result before normal registration callbacks.
  void recordAcknowledgment(Ack ack) => _ack = ack;

  /// Checks the cached protocol state and then its actual currentness guard.
  Ack readCurrent() {
    final ack = _ack;
    if (ack == null ||
        _acknowledgedSequence != _sequence ||
        _sequenceOf(ack) != _sequence ||
        !identical(_declarationOf(ack), _declaration)) {
      throw StateError('Normal surface declaration commit is pending.');
    }
    _requireCurrent(ack);
    return ack;
  }

  /// Reserves the one pending normal declaration commit before setState.
  Future<Ack> beginCommit() {
    if (_pending != null) {
      throw StateError('One normal surface declaration commit at a time.');
    }
    final pending = Completer<Ack>();
    _pending = pending;
    return pending.future;
  }

  /// Reads currentness even when no patch awaits this normal build.
  void completePending() {
    final pending = _pending;
    final ack = readCurrent();
    _pending = null;
    pending?.complete(ack);
  }

  /// Returns false when the owner's original catch must rethrow the error.
  bool failPending(Object error, StackTrace stack) {
    final pending = _pending;
    _pending = null;
    if (pending == null) {
      return false;
    }
    pending.completeError(error, stack);
    return true;
  }

  /// Used by update, deactivate, activate and dispose before node revocation.
  /// The monotonic build sequence survives invalidation as it did in State.
  void invalidateSource({void Function()? clearSourceValues}) {
    _sourceEpoch = Object();
    clearSourceValues?.call();
    _declaration = null;
    _ack = null;
    _acknowledgedSequence = -1;
    final pending = _pending;
    _pending = null;
    pending?.completeError(
      StateError('Normal surface source lifetime changed.'),
    );
  }
}
