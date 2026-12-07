import 'package:coui_web/src/internal/surface_dom_owner_inputs.dart';
import 'package:coui_web/src/internal/surface_dom_owner_lifecycle.dart';
import 'package:jaspr/jaspr.dart' show Component, DomComponent, immutable;
import 'package:test/test.dart';

// These payloads test only the pure protocol. They are not DOM acknowledgments.
@immutable
final class _Ack {
  const _Ack({
    required this.sequence,
    required this.declaration,
    required this.requireCurrent,
  });
  final int sequence;
  final _Declaration declaration;
  final void Function() requireCurrent;
}

@immutable
final class _Declaration {
  const _Declaration(this.value);
  final String value;
  @override
  bool operator ==(Object other) =>
      other is _Declaration && value == other.value;
  @override
  int get hashCode => value.hashCode;
}

SurfaceDomOwnerLifecycle<_Declaration, _Ack> _lifecycle() =>
    SurfaceDomOwnerLifecycle<_Declaration, _Ack>(
      sequenceOf: (ack) => ack.sequence,
      declarationOf: (ack) => ack.declaration,
      requireCurrent: (ack) => ack.requireCurrent(),
    );

void _healthy() {}

Matcher _state(String message) => throwsA(
  isA<StateError>().having((error) => error.message, 'message', message),
);

void main() {
  test('declaration callbacks reject equal-valued foreign identities', () {
    final lifecycle = _lifecycle();
    final epoch = lifecycle.sourceEpoch;
    const first = _Declaration('same');
    // A runtime argument prevents canonicalization of the foreign instance.
    final foreign = _Declaration((const ['same']).single);
    expect(first, foreign);
    expect(identical(first, foreign), false);
    final sequence = lifecycle.declare(first);
    expect(lifecycle.isSource(epoch), true);
    expect(lifecycle.isSource(_lifecycle().sourceEpoch), false);
    expect(lifecycle.isCurrentDeclaration(epoch, first, sequence), true);
    expect(lifecycle.isCurrentDeclaration(epoch, foreign, sequence), false);
    expect(lifecycle.isCurrentDeclaration(epoch, first, sequence + 1), false);
    final next = lifecycle.declare(foreign);
    expect(next, sequence + 1);
    expect(lifecycle.isCurrentDeclaration(epoch, first, sequence), false);
    expect(lifecycle.isCurrentDeclaration(epoch, foreign, next), true);
  });

  test('read rejects missing, mismatched sequence and foreign declaration', () {
    final lifecycle = _lifecycle();
    const declaration = _Declaration('same');
    final foreign = _Declaration((const ['same']).single);
    final sequence = lifecycle.declare(declaration);
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
    final ack = _Ack(
      sequence: sequence,
      declaration: declaration,
      requireCurrent: _healthy,
    );
    lifecycle.acknowledge(sequence + 1, () => ack);
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
    lifecycle.acknowledge(sequence, () => ack);
    expect(lifecycle.readCurrent(), same(ack));
    lifecycle.acknowledge(
      sequence,
      () => _Ack(
        sequence: sequence + 1,
        declaration: declaration,
        requireCurrent: _healthy,
      ),
    );
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
    lifecycle.acknowledge(
      sequence,
      () => _Ack(
        sequence: sequence,
        declaration: foreign,
        requireCurrent: _healthy,
      ),
    );
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
    lifecycle.acknowledge(sequence, () => ack);
    expect(lifecycle.readCurrent(), same(ack));
  });

  test('an ordinary build checks currentness even with no pending patch', () {
    final lifecycle = _lifecycle();
    const declaration = _Declaration('normal');
    final sequence = lifecycle.declare(declaration);
    var reads = 0;
    lifecycle
      ..acknowledge(
        sequence,
        () => _Ack(
          sequence: sequence,
          declaration: declaration,
          requireCurrent: () => reads++,
        ),
      )
      ..completePending();
    expect(reads, 1);
    lifecycle.readCurrent();
    expect(reads, 2);
  });

  test('one pending patch asynchronously returns the retained ack', () async {
    final lifecycle = _lifecycle();
    final pending = lifecycle.beginCommit();
    var completed = false;
    final completion = pending.then((_) => completed = true);
    expect(
      lifecycle.beginCommit,
      _state('One normal surface declaration commit at a time.'),
    );
    const declaration = _Declaration('patched');
    final sequence = lifecycle.declare(declaration);
    final ack = _Ack(
      sequence: sequence,
      declaration: declaration,
      requireCurrent: _healthy,
    );
    lifecycle
      ..acknowledge(sequence, () => ack)
      ..completePending();
    expect(completed, false);
    expect(await pending, same(ack));
    await completion;
    expect(completed, true);
    final next = lifecycle.beginCommit();
    lifecycle.completePending();
    expect(await next, same(ack));
  });

  test('a pending read failure retains the actual error and stack', () async {
    final lifecycle = _lifecycle();
    final pending = lifecycle.beginCommit();
    final failure = StateError('actual bridge read failed');
    final stack = StackTrace.current;
    final observed = pending.then<void>(
      (_) => fail('A failed read cannot complete successfully.'),
      onError: (Object error, StackTrace actualStack) {
        expect(error, same(failure));
        expect(actualStack, same(stack));
      },
    );
    expect(lifecycle.failPending(failure, stack), true);
    expect(lifecycle.failPending(failure, stack), false);
    await observed;
    final next = lifecycle.beginCommit();
    final rejected = expectLater(
      next,
      _state('Normal surface source lifetime changed.'),
    );
    lifecycle.invalidateSource();
    await rejected;
  });

  test('read-current failure remains pending for the original catch', () async {
    final lifecycle = _lifecycle();
    const declaration = _Declaration('current');
    final sequence = lifecycle.declare(declaration);
    final failure = StateError('actual declaration guard rejected');
    lifecycle.acknowledge(
      sequence,
      () => _Ack(
        sequence: sequence,
        declaration: declaration,
        requireCurrent: () => throw failure,
      ),
    );
    final pending = lifecycle.beginCommit();
    final rejected = expectLater(pending, throwsA(same(failure)));
    expect(lifecycle.completePending, throwsA(same(failure)));
    expect(lifecycle.failPending(failure, StackTrace.current), true);
    await rejected;
    expect(lifecycle.failPending(failure, StackTrace.current), false);
  });

  test('invalidation rejects pending and keeps sequences monotonic', () async {
    final lifecycle = _lifecycle();
    final oldEpoch = lifecycle.sourceEpoch;
    const declaration = _Declaration('before');
    final sequence = lifecycle.declare(declaration);
    lifecycle
      ..acknowledge(
        sequence,
        () => _Ack(
          sequence: sequence,
          declaration: declaration,
          requireCurrent: _healthy,
        ),
      )
      ..readCurrent();
    final pending = lifecycle.beginCommit();
    final rejected = expectLater(
      pending,
      _state('Normal surface source lifetime changed.'),
    );
    var cleared = false;
    lifecycle.invalidateSource(
      clearSourceValues: () {
        expect(lifecycle.isSource(oldEpoch), false);
        cleared = true;
      },
    );
    expect(cleared, true);
    expect(lifecycle.isSource(oldEpoch), false);
    expect(
      lifecycle.isCurrentDeclaration(oldEpoch, declaration, sequence),
      false,
    );
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
    await rejected;
    expect(lifecycle.declare(const _Declaration('after')), sequence + 1);
  });

  test('repeated disposal-style invalidation cannot revive old callbacks', () {
    final lifecycle = _lifecycle();
    final oldEpoch = lifecycle.sourceEpoch;
    const declaration = _Declaration('old');
    final sequence = lifecycle.declare(declaration);
    lifecycle.invalidateSource();
    final afterDeactivate = lifecycle.sourceEpoch;
    lifecycle.invalidateSource();
    expect(lifecycle.isSource(afterDeactivate), false);
    expect(
      lifecycle.isCurrentDeclaration(oldEpoch, declaration, sequence),
      false,
    );
    var calls = 0;
    lifecycle.guardCurrentDeclaration(oldEpoch, declaration, () => calls++);
    expect(calls, 0);
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
  });

  test('new declarations invalidate old ack without replacing its payload', () {
    final lifecycle = _lifecycle();
    const old = _Declaration('old');
    final sequence = lifecycle.declare(old);
    final ack = _Ack(
      sequence: sequence,
      declaration: old,
      requireCurrent: _healthy,
    );
    lifecycle.acknowledge(sequence, () => ack);
    expect(lifecycle.readCurrent(), same(ack));
    final next = lifecycle.declare(const _Declaration('new'));
    lifecycle.acknowledge(next, () => ack);
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
    expect(ack.declaration, same(old));
  });

  test('failed reads retain old ack and the newly marked sequence', () {
    final lifecycle = _lifecycle();
    const declaration = _Declaration('actual');
    final sequence = lifecycle.declare(declaration);
    final ack = _Ack(
      sequence: sequence,
      declaration: declaration,
      requireCurrent: _healthy,
    );
    lifecycle.acknowledge(sequence, () => ack);
    expect(lifecycle.readCurrent(), same(ack));
    final failure = StateError('actual synchronous read failed');
    expect(
      () => lifecycle.acknowledge(sequence + 1, () {
        // The sequence changed before this callback; the previous ack cannot
        // pass while that sequence differs from the current declaration.
        expect(
          lifecycle.readCurrent,
          _state('Normal surface declaration commit is pending.'),
        );
        throw failure;
      }),
      throwsA(same(failure)),
    );
    expect(
      lifecycle.readCurrent,
      _state('Normal surface declaration commit is pending.'),
    );
    expect(
      () => lifecycle.acknowledge(sequence, () {
        // Restoring only the sequence exposes the actual retained old payload
        // before this second callback throws. No getter or private field reads.
        expect(lifecycle.readCurrent(), same(ack));
        throw failure;
      }),
      throwsA(same(failure)),
    );
    expect(lifecycle.readCurrent(), same(ack));
  });

  test('retired live overlays remain readable for normal old/new diff', () {
    final lifecycle = _lifecycle();
    final epoch = lifecycle.sourceEpoch;
    const declaration = _Declaration('old');
    lifecycle.declare(declaration);
    final source = <String, String>{'id': 'authored', 'data-value': 'one'};
    final base =
        Component.element(tag: 'button', attributes: source) as DomComponent;
    final inputs = SurfaceAuthoredInputs(base);
    void guard() => lifecycle.guardCurrentDeclaration(epoch, declaration, () {
      if (!inputs.matches(base)) {
        throw StateError('Normal surface authored inputs changed.');
      }
    });
    final view = SurfacePatchedAttributes(source, 'owned', null, guard);
    expect(view['id'], 'owned');
    source['id'] = 'edited-authored';
    expect(() => view['id'], _state('Normal surface authored inputs changed.'));
    lifecycle.declare(const _Declaration('replacement'));
    expect(view['id'], 'owned');
    source['data-value'] = 'still-live';
    expect(view['data-value'], 'still-live');
    expect(view.keys, ['id', 'data-value']);
    lifecycle.invalidateSource();
    expect(view['data-value'], 'still-live');
  });
}
