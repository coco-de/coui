import 'dart:collection';

import 'package:coui_web/src/internal/surface_dom_owner.dart';
import 'package:coui_web/src/internal/surface_dom_owner_stub.dart' as vm;
import 'package:jaspr/dom.dart' show Styles;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/jaspr_test.dart';

const _kOwnerAttribute = 'data-coui-surface-owner';

// These are mounted VM declaration/update controls. TestRenderObject.node is
// null: mounting here does not prove browser registration or revocation.
void main() {
  testComponents('client-mode VM mounting never registers a DOM node', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    expect(tester.binding.isClient, isTrue);
    expect(vm.kSupportsSurfaceDomRegistration, isFalse);
    final base = _base();
    final mounted = await harness.mount(base);

    expect(mounted.element.renderObject.node, isNull);
    expect(mounted.element.component.attributes![_kOwnerAttribute], 'true');
    expect(
      () => vm.registerSurfaceDomComponent(
        mounted.element,
        mounted.element.component,
        () => fail('The VM bridge must not claim a committed DOM node.'),
      ),
      throwsUnsupportedError,
    );
  });

  testComponents('server-mode mounting emits the same normal declaration', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    expect(tester.binding.isClient, isFalse);
    final mounted = await harness.mount(_base());

    expect(mounted.element.component.tag, 'button');
    expect(mounted.element.component.attributes![_kOwnerAttribute], 'true');
    expect(mounted.element.renderObject.node, isNull);
  }, isClient: false);

  testComponents('forwards authored fields and original children and events', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    var clicks = 0;
    final children = <Component>[
      const Component.text('Label'),
      const Component.element(
        tag: 'span',
        children: [Component.text('Tail')],
      ),
    ];
    final attributes = <String, String>{'id': 'raw-id', 'type': 'button'};
    final events = <String, EventCallback>{'click': (_) => clicks++};
    const styles = Styles(raw: {'padding': '7px'});
    final base =
        Component.element(
              tag: 'button',
              id: 'dedicated-id',
              classes: 'authored-class',
              styles: styles,
              attributes: attributes,
              events: events,
              children: children,
            )
            as DomComponent;
    final mounted = await harness.mount(base);
    final declaration = mounted.element.component;
    final actualChildren = <Element>[];
    mounted.element.visitChildElements(actualChildren.add);

    expect(declaration.tag, base.tag);
    expect(declaration.id, base.id);
    expect(declaration.attributes!['id'], 'raw-id');
    expect(declaration.classes, base.classes);
    expect(declaration.styles, same(styles));
    expect(declaration.events, same(events));
    expect(declaration.children, same(children));
    expect(actualChildren, hasLength(2));
    expect(actualChildren[0].component, same(children[0]));
    expect(actualChildren[1].component, same(children[1]));
    expect(attributes, {'id': 'raw-id', 'type': 'button'});

    await tester.click(find.byComponent(declaration));
    expect(clicks, 1);
    // The fake render target retains both ID inputs separately. Actual browser
    // raw-ID precedence remains a separate DOM registration control.
  });

  testComponents('null and empty attribute inputs remain distinct', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final first = await harness.mount(_base());
    final oldDeclaration = first.element.component;
    final second = await harness.mount(_base(attributes: <String, String>{}));
    final newDeclaration = second.element.component;

    expect(second.element, same(first.element));
    expect(oldDeclaration.attributes == newDeclaration.attributes, isFalse);
    expect(oldDeclaration.attributes, {_kOwnerAttribute: 'true'});
    expect(newDeclaration.attributes, {_kOwnerAttribute: 'true'});
  });

  testComponents('same backing map preserves the ordinary render skip', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final attributes = <String, String>{'data-value': 'one'};
    final first = await harness.mount(_base(attributes: attributes));
    final render = first.element.renderObject as TestRenderElement;
    final appliedAttributes = render.attributes;
    final second = await harness.mount(_base(attributes: attributes));

    expect(second.element, same(first.element));
    expect(second.element.component.attributes, appliedAttributes);
    expect(second.element.component.attributes, isNot(same(appliedAttributes)));
    expect(render.attributes, same(appliedAttributes));
  });

  testComponents('equal new ordinary map keeps the ordinary render update', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final first = await harness.mount(
      _base(attributes: <String, String>{'data-value': 'one'}),
    );
    final render = first.element.renderObject as TestRenderElement;
    final appliedAttributes = render.attributes;
    final second = await harness.mount(
      _base(attributes: <String, String>{'data-value': 'one'}),
    );

    expect(second.element, same(first.element));
    expect(render.attributes, same(second.element.component.attributes));
    expect(render.attributes, isNot(same(appliedAttributes)));
  });

  testComponents('delegates custom map equality to the original sources', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final attributes = _EqualAttributes('group', const {'data-value': 'one'});
    final equalAttributes = _EqualAttributes('group', const {
      'data-value': 'one',
    });
    expect(attributes, equalAttributes);
    final first = await harness.mount(_base(attributes: attributes));
    final render = first.element.renderObject as TestRenderElement;
    final appliedAttributes = render.attributes;
    final second = await harness.mount(_base(attributes: equalAttributes));

    expect(second.element, same(first.element));
    expect(render.attributes, same(appliedAttributes));
    expect(second.element.component.attributes, appliedAttributes);
  });

  testComponents('in-place updates stay live without forcing a render', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final attributes = <String, String>{'data-value': 'one'};
    final first = await harness.mount(_base(attributes: attributes));
    final view = first.element.component.attributes!;
    final render = first.element.renderObject as TestRenderElement;
    attributes['data-value'] = 'two';
    attributes['data-added'] = 'present';
    final second = await harness.mount(_base(attributes: attributes));

    expect(second.element, same(first.element));
    expect(render.attributes, same(view));
    expect(view['data-value'], 'two');
    expect(view.keys, contains('data-added'));
    expect(second.element.component.attributes!['data-value'], 'two');
    attributes.remove('data-added');
    expect(view.keys, isNot(contains('data-added')));
  });

  testComponents('the read-only view cannot change its source', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final attributes = <String, String>{'data-value': 'one'};
    final mounted = await harness.mount(_base(attributes: attributes));
    final view = mounted.element.component.attributes!;

    expect(() => view['data-value'] = 'two', throwsUnsupportedError);
    expect(view.clear, throwsUnsupportedError);
    expect(() => view.remove('data-value'), throwsUnsupportedError);
    expect(attributes, {'data-value': 'one'});
    expect(view[_kOwnerAttribute], 'true');
  });

  testComponents('later reserved-attribute collision fails at the live view', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final attributes = <String, String>{'data-value': 'one'};
    final mounted = await harness.mount(_base(attributes: attributes));
    final view = mounted.element.component.attributes!;
    expect(view['data-value'], 'one');

    attributes[_kOwnerAttribute] = 'caller-value';
    final rejected = isA<StateError>().having(
      (error) => error.message,
      'message',
      'Normal surface ownership attribute is reserved.',
    );
    expect(() => view['data-value'], throwsA(rejected));
    expect(() => view.keys.toList(), throwsA(rejected));
    expect(attributes[_kOwnerAttribute], 'caller-value');
  });

  testComponents('normal replacement, removal and remount keep real seats', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final base = _base();
    final first = await harness.mount(base);
    final updated = await harness.mount(_base(id: 'updated-id'));
    expect(updated.element, same(first.element));
    expect(updated.element.component.id, 'updated-id');
    expect(find.byComponent(first.owner), findsNothing);

    await harness.replace(const Component.fragment([]));
    expect(find.byComponent(updated.owner), findsNothing);
    expect(find.tag('button'), findsNothing);

    final remounted = await harness.mount(base);
    expect(remounted.element, isNot(same(first.element)));
    expect(remounted.element.component.id, isNull);
    expect(remounted.element.component.attributes![_kOwnerAttribute], 'true');
    expect(remounted.element.renderObject.node, isNull);
    // VM update/unmount evidence is not evidence of a real web lease revoking.
  });

  test('keyed declaration seats fail before mounting', () {
    const base =
        Component.element(
              tag: 'button',
              key: ValueKey('unsupported-seat'),
            )
            as DomComponent;

    expect(() => ownSurfaceDomComponent(base), throwsUnsupportedError);
  });
}

DomComponent _base({Map<String, String>? attributes, String? id}) =>
    Component.element(
          tag: 'button',
          id: id,
          attributes: attributes,
        )
        as DomComponent;

// One normal StatefulBuilder host is mounted once. Later calls use its public
// StateSetter; repeated pumpComponent calls would create unrelated root trees.
class _OwnerHarness {
  _OwnerHarness(this.tester);

  final ComponentTester tester;
  Component _child = const Component.fragment([]);
  StateSetter? _setState;

  Future<void> replace(Component child) async {
    final setState = _setState;
    if (setState == null) {
      _child = child;
      tester.pumpComponent(
        StatefulBuilder(
          builder: (context, setter) {
            _setState = setter;
            return _child;
          },
        ),
      );
    } else {
      setState(() => _child = child);
    }
    await tester.pump();
  }

  Future<({Component owner, DomElement element})> mount(
    DomComponent base,
  ) async {
    final owner = ownSurfaceDomComponent(base);
    await replace(owner);
    final ownerElement = find.byComponent(owner).evaluate().single;
    final children = <Element>[];
    ownerElement.visitChildElements(children.add);
    expect(children, hasLength(1));
    expect(children.single, isA<DomElement>());
    return (owner: owner, element: children.single as DomElement);
  }
}

// A caller map with meaningful value equality. The owner must preserve that
// comparison rather than replacing it with copied-map identity. This caller
// fixture is read-only; the ordinary mutable-map control above stays separate.
@immutable
class _EqualAttributes extends MapBase<String, String> {
  _EqualAttributes(this.group, Map<String, String> valuesByKey)
    : valuesByKey = Map<String, String>.unmodifiable(valuesByKey);

  final String group;
  final Map<String, String> valuesByKey;

  @override
  String? operator [](Object? key) => valuesByKey[key];

  @override
  Iterable<String> get keys => valuesByKey.keys;

  @override
  void operator []=(String key, String value) =>
      throw UnsupportedError('Custom equality caller map is read-only.');

  @override
  void clear() =>
      throw UnsupportedError('Custom equality caller map is read-only.');

  @override
  String? remove(Object? key) =>
      throw UnsupportedError('Custom equality caller map is read-only.');

  @override
  bool operator ==(Object other) =>
      other is _EqualAttributes && group == other.group;

  @override
  int get hashCode => group.hashCode;
}
