import 'dart:collection';

import 'package:coui_web/src/internal/surface_dom_owner_inputs.dart';
import 'package:jaspr/dom.dart' show Styles;
import 'package:jaspr/jaspr.dart' show Component, DomComponent, immutable;
import 'package:test/test.dart';

DomComponent _base({
  String? id,
  Map<String, String>? attributes,
  Styles? styles,
}) =>
    Component.element(
          tag: 'button',
          id: id,
          attributes: attributes,
          styles: styles,
        )
        as DomComponent;

void _healthy() {}

void main() {
  test('snapshot distinguishes dedicated and raw ID channels', () {
    final base = _base(id: 'dedicated', attributes: {'id': 'raw'});
    final inputs = SurfaceAuthoredInputs(base);
    expect(inputs.matches(base), true);
    expect(
      inputs.matches(_base(id: 'other', attributes: {'id': 'raw'})),
      false,
    );
    expect(
      inputs.matches(_base(id: 'dedicated', attributes: {'id': 'other'})),
      false,
    );
    expect(inputs.matches(_base(id: 'dedicated')), false);
  });

  test('snapshot retains raw presence and empty values independently', () {
    final inputs = SurfaceAuthoredInputs(
      _base(
        attributes: {
          'id': '',
          'style': '',
        },
      ),
    );
    expect(inputs.matches(_base(attributes: {'id': '', 'style': ''})), true);
    expect(inputs.matches(_base(attributes: {'style': ''})), false);
    expect(inputs.matches(_base(attributes: {'id': ''})), false);
    expect(
      inputs.matches(_base(attributes: {'id': '', 'style': 'color:red'})),
      false,
    );
    expect(SurfaceAuthoredInputs(_base()).matches(_base(attributes: {})), true);
    expect(
      SurfaceAuthoredInputs(_base()).matches(
        _base(styles: const Styles()),
      ),
      false,
    );
  });

  test('snapshot copies style values and preserves property order', () {
    final raw = <String, String>{'padding': '7px', 'color': 'red'};
    final base = _base(styles: Styles(raw: raw));
    final inputs = SurfaceAuthoredInputs(base);
    expect(inputs.matches(base), true);
    raw['padding'] = '9px';
    expect(inputs.matches(base), false);
    raw['padding'] = '7px';
    expect(inputs.matches(base), true);
    expect(
      inputs.matches(
        _base(
          styles: const Styles(
            raw: {
              'color': 'red',
              'padding': '7px',
            },
          ),
        ),
      ),
      false,
    );
    expect(
      inputs.matches(
        _base(
          styles: const Styles(
            raw: {
              'padding': '7px',
            },
          ),
        ),
      ),
      false,
    );
    expect(
      inputs.matches(
        _base(
          styles: const Styles(
            raw: {
              'margin': '7px',
              'color': 'red',
            },
          ),
        ),
      ),
      false,
    );
  });

  test('unshadowed attributes stay outside the authored patch guard', () {
    final source = <String, String>{'data-value': 'one'};
    final base = _base(attributes: source);
    final inputs = SurfaceAuthoredInputs(base);
    source
      ..['data-value'] = 'two'
      ..['aria-label'] = 'actual caller edit';
    expect(inputs.matches(base), true);
    source['style'] = 'color:blue';
    expect(inputs.matches(base), false);
    source.remove('style');
    expect(inputs.matches(base), true);
  });

  test('overlay is live and does not mutate the caller map', () {
    final source = <String, String>{
      'id': 'raw',
      'style': 'color:red',
      'data-value': 'one',
    };
    final view = SurfacePatchedAttributes(
      source,
      'owned',
      'color:blue',
      _healthy,
    );
    expect(view['id'], 'owned');
    expect(view['style'], 'color:blue');
    expect(view['data-value'], 'one');
    source
      ..['data-value'] = 'two'
      ..['data-added'] = 'present';
    expect(view['data-value'], 'two');
    expect(view.keys, ['id', 'style', 'data-value', 'data-added']);
    source.remove('data-added');
    expect(view.keys, isNot(contains('data-added')));
    expect(source, {'id': 'raw', 'style': 'color:red', 'data-value': 'two'});
  });

  test('null overrides delegate and absent owned keys are added once', () {
    final source = <String, String>{'id': 'raw', 'style': 'color:red'};
    final ordinary = SurfacePatchedAttributes(source, null, null, _healthy);
    expect(ordinary['id'], 'raw');
    expect(ordinary['style'], 'color:red');
    // The actual Map operator accepts an Object? key without coercion.
    String? readObjectKey(Object? key) => ordinary[key];
    expect(readObjectKey(1), isNull);
    expect(ordinary.keys, ['id', 'style']);
    const added = SurfacePatchedAttributes(
      null,
      'owned',
      'color:blue',
      _healthy,
    );
    expect(added.keys, ['id', 'style']);
    expect(added['missing'], isNull);
    expect(
      (const SurfacePatchedAttributes(
        null,
        null,
        null,
        _healthy,
      )).keys,
      isEmpty,
    );
  });

  test('each read guards currentness but equality does not read channels', () {
    var reads = 0;
    var stale = false;
    final failure = StateError('authored channels changed');
    void guard() {
      reads++;
      if (stale) {
        throw failure;
      }
    }

    final source = <String, String>{'data-value': 'one'};
    final view = SurfacePatchedAttributes(source, 'owned', null, guard);
    final equal = SurfacePatchedAttributes(source, 'owned', null, _healthy);
    expect(view == equal, true);
    expect(view.hashCode, equal.hashCode);
    expect(reads, 0);
    expect(view['id'], 'owned');
    expect(view.keys.toList(), ['data-value', 'id']);
    expect(reads, 2);
    stale = true;
    expect(() => view['data-value'], throwsA(same(failure)));
    expect(() => view.keys.toList(), throwsA(same(failure)));
    expect(reads, 4);
  });

  test('all overlay mutation entry points reject without changing source', () {
    final source = <String, String>{'id': 'raw', 'data-value': 'one'};
    final view = SurfacePatchedAttributes(source, 'owned', null, _healthy);
    expect(() => view['data-value'] = 'two', throwsUnsupportedError);
    expect(() => view.remove('id'), throwsUnsupportedError);
    expect(view.clear, throwsUnsupportedError);
    expect(() => view.addAll({'data-value': 'two'}), throwsUnsupportedError);
    expect(
      () => view.update('data-value', (_) => 'two'),
      throwsUnsupportedError,
    );
    expect(source, {'id': 'raw', 'data-value': 'one'});
  });

  test('overlay equality retains source identity and both owned values', () {
    final source = <String, String>{'data-value': 'one'};
    final first = SurfacePatchedAttributes(
      source,
      'owned',
      'color:red',
      _healthy,
    );
    expect(
      first ==
          SurfacePatchedAttributes(
            source,
            'owned',
            'color:red',
            _healthy,
          ),
      true,
    );
    expect(
      first ==
          const SurfacePatchedAttributes(
            <String, String>{'data-value': 'one'},
            'owned',
            'color:red',
            _healthy,
          ),
      false,
    );
    expect(
      first ==
          SurfacePatchedAttributes(
            source,
            'other',
            'color:red',
            _healthy,
          ),
      false,
    );
    expect(
      first ==
          SurfacePatchedAttributes(
            source,
            'owned',
            'color:blue',
            _healthy,
          ),
      false,
    );
    expect(first == source, false);
    const nullSource = SurfacePatchedAttributes(null, null, null, _healthy);
    const emptySource = SurfacePatchedAttributes(
      <String, String>{},
      null,
      null,
      _healthy,
    );
    expect(nullSource == emptySource, false);
  });

  test('caller-defined map equality is delegated rather than normalized', () {
    final firstSource = _EqualAttributes('group', const {'data-value': 'one'});
    final equalSource = _EqualAttributes('group', const {'data-value': 'two'});
    final first = SurfacePatchedAttributes(
      firstSource,
      'owned',
      null,
      _healthy,
    );
    final equal = SurfacePatchedAttributes(
      equalSource,
      'owned',
      null,
      _healthy,
    );
    expect(first['data-value'], 'one');
    expect(equal['data-value'], 'two');
    expect(first == equal, true);
    expect(first.hashCode, equal.hashCode);
    expect(
      first ==
          SurfacePatchedAttributes(
            _EqualAttributes('other', const {'data-value': 'one'}),
            'owned',
            null,
            _healthy,
          ),
      false,
    );
  });
}

@immutable
final class _EqualAttributes extends MapBase<String, String> {
  _EqualAttributes(this.group, Map<String, String> source)
    : _source = Map<String, String>.unmodifiable(source);

  final String group;
  final Map<String, String> _source;

  @override
  String? operator [](Object? key) => _source[key];
  @override
  Iterable<String> get keys => _source.keys;
  @override
  void operator []=(String key, String value) =>
      throw UnsupportedError('Caller map is read-only.');
  @override
  void clear() => throw UnsupportedError('Caller map is read-only.');
  @override
  String? remove(Object? key) =>
      throw UnsupportedError('Caller map is read-only.');
  @override
  bool operator ==(Object other) =>
      other is _EqualAttributes && group == other.group;
  @override
  int get hashCode => group.hashCode;
}
