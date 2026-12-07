import 'dart:collection';

import 'package:coui_web/src/internal/surface_dom_owner.dart';
import 'package:coui_web/src/internal/surface_dom_owner_stub.dart' as vm;
import 'package:jaspr/dom.dart' show RawText, Styles;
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
    expect(mounted.element.component.attributes, isNull);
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
    expect(mounted.element.component.attributes, isNull);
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
    expect(declaration.attributes, same(attributes));
    expect(declaration.attributes!['id'], 'raw-id');
    expect(declaration.classes, base.classes);
    expect(declaration.styles, same(styles));
    expect(declaration.events, same(events));
    expect(actualChildren, hasLength(4));
    expect(actualChildren[1].component, same(children[0]));
    expect(actualChildren[2].component, same(children[1]));
    expect(
      (declaration.children!.first as RawText).text,
      '<!--coui-surface-owner:start:v1-->',
    );
    expect(
      (declaration.children!.last as RawText).text,
      '<!--coui-surface-owner:end:v1-->',
    );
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
    expect(oldDeclaration.attributes, isNull);
    expect(newDeclaration.attributes, isEmpty);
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
    expect(second.element.component.attributes, same(appliedAttributes));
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

  testComponents('caller attributes keep their original mutation contract', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final attributes = <String, String>{'data-value': 'one'};
    final mounted = await harness.mount(_base(attributes: attributes));
    final actual = mounted.element.component.attributes!;

    expect(actual, same(attributes));
    actual['data-value'] = 'two';
    expect(attributes['data-value'], 'two');
    expect(actual.remove('data-value'), 'two');
    actual['data-added'] = 'present';
    actual.clear();
    expect(attributes, isEmpty);
  });

  testComponents('caller marker-named attributes are accepted and stay live', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final attributes = <String, String>{_kOwnerAttribute: 'caller-value'};
    final first = await harness.mount(_base(attributes: attributes));
    final actual = first.element.component.attributes!;

    expect(actual, same(attributes));
    expect(actual[_kOwnerAttribute], 'caller-value');
    attributes[_kOwnerAttribute] = 'true';
    final second = await harness.mount(_base(attributes: attributes));
    expect(second.element, same(first.element));
    expect(actual[_kOwnerAttribute], 'true');
    attributes[_kOwnerAttribute] = 'later-value';
    expect(actual[_kOwnerAttribute], 'later-value');
    expect(actual.keys.toList(), [_kOwnerAttribute]);
  });

  testComponents('root slot remains a single normal DomElement', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    final mounted = await harness.mount(_base());
    final ownerElement = find.byComponent(mounted.owner).evaluate().single;

    expect(ownerElement.slot.target, same(mounted.element));
    expect(mounted.element.component, isA<DomComponent>());
    expect(mounted.element.component.tag, 'button');
    final direct = <Element>[];
    ownerElement.visitChildElements(direct.add);
    expect(direct, [mounted.element]);
    expect(mounted.element.component.attributes, isNull);
  });

  testComponents('original child objects and live list remain in order', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    const first = Component.text('first');
    const second = Component.text('second');
    final children = <Component>[first];
    DomComponent base() =>
        Component.element(
              tag: 'button',
              children: children,
            )
            as DomComponent;
    final mounted = await harness.mount(base());
    final retained = mounted.element.component.children!;
    children.add(second);
    expect(retained.length, 4);
    expect(retained[1], same(first));
    expect(retained[2], same(second));
    final updated = await harness.mount(base());
    final actual = <Element>[];
    updated.element.visitChildElements(actual.add);
    expect(updated.element, same(mounted.element));
    expect(actual, hasLength(4));
    expect(actual[1].component, same(first));
    expect(actual[2].component, same(second));
    children.removeAt(0);
    final removed = await harness.mount(base());
    final remaining = <Element>[];
    removed.element.visitChildElements(remaining.add);
    expect(remaining, hasLength(3));
    expect(remaining[1].component, same(second));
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
    expect(remounted.element.component.attributes, isNull);
    expect(remounted.element.renderObject.node, isNull);
    // VM update/unmount evidence is not evidence of a real web lease revoking.
  });

  testComponents('mounted boundary children refuse every mutation channel', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    const first = Component.text('first');
    const last = Component.text('last');
    const replacement = Component.text('replacement');
    final caller = <Component>[first, last];
    final base =
        Component.element(tag: 'button', children: caller) as DomComponent;
    final mounted = await harness.mount(base);
    final ownerElement = find.byComponent(mounted.owner).evaluate().single;
    final root = mounted.element;
    final view = root.component.children!;
    final before = List<Component>.of(view);
    final readOnly = throwsA(
      isA<UnsupportedError>().having(
        (error) => error.message,
        'message',
        'Normal boundary child view is read-only.',
      ),
    );

    expect(view, hasLength(4));
    expect(ownerElement.slot.target, same(root));
    expect(() => view.length = 0, readOnly);
    expect(() => view[1] = replacement, readOnly);
    expect(() => view.add(replacement), readOnly);
    expect(view.clear, readOnly);
    expect(caller, [first, last]);
    expect(view, orderedEquals(before));
    expect(view[1], same(first));
    expect(view[2], same(last));
    await tester.pump();
    final actual = <Element>[];
    root.visitChildElements(actual.add);
    expect(actual.map((element) => element.component), orderedEquals(before));
    expect(ownerElement.slot.target, same(root));
    expect(root.renderObject.node, isNull);
    // Mutation refusal is a VM declaration contract, not a client DOM lease.
  });

  testComponents('a keyed ancestor moves the same null-key owner normally', (
    tester,
  ) async {
    final harness = _OwnerHarness(tester);
    const child = Component.text('retained child');
    const base =
        Component.element(tag: 'button', children: [child]) as DomComponent;
    expect(base.key, isNull);
    final owner = ownSurfaceDomComponent(base);
    final key = GlobalKey();
    final ancestor = Component.element(
      tag: 'section',
      key: key,
      children: [owner],
    );
    ({Component tree, Component left, Component right}) layout(bool onLeft) {
      final left = Component.element(
        tag: 'div',
        key: const ValueKey('left-parent'),
        children: [if (onLeft) ancestor],
      );
      final right = Component.element(
        tag: 'div',
        key: const ValueKey('right-parent'),
        children: [if (!onLeft) ancestor],
      );
      return (
        tree: Component.fragment([left, right]),
        left: left,
        right: right,
      );
    }

    bool hasAncestor(Element element, Element ancestor) {
      var found = false;
      element.visitAncestorElements((actual) {
        if (identical(actual, ancestor)) {
          found = true;
          return false;
        }
        return true;
      });
      return found;
    }

    final firstTree = layout(true);
    await harness.replace(firstTree.tree);
    final ownerElement = find.byComponent(owner).evaluate().single;
    final ancestorElement = find.byComponent(ancestor).evaluate().single;
    final leftElement = find.byComponent(firstTree.left).evaluate().single;
    final rightElement = find.byComponent(firstTree.right).evaluate().single;
    final direct = <Element>[];
    ownerElement.visitChildElements(direct.add);
    expect(direct, hasLength(1));
    final root = direct.single as DomElement;
    final render = root.renderObject;
    expect(key.currentContext, same(ancestorElement));
    expect(hasAncestor(ownerElement, leftElement), true);
    expect(hasAncestor(ownerElement, rightElement), false);
    expect(ownerElement.slot.target, same(root));

    final movedTree = layout(false);
    await harness.replace(movedTree.tree);
    expect(find.byComponent(owner).evaluate().single, same(ownerElement));
    expect(find.byComponent(ancestor).evaluate().single, same(ancestorElement));
    expect(
      find.byComponent(movedTree.left).evaluate().single,
      same(leftElement),
    );
    expect(
      find.byComponent(movedTree.right).evaluate().single,
      same(rightElement),
    );
    expect(key.currentContext, same(ancestorElement));
    expect(hasAncestor(ownerElement, rightElement), true);
    expect(hasAncestor(ownerElement, leftElement), false);
    final current = <Element>[];
    ownerElement.visitChildElements(current.add);
    expect(current, [root]);
    expect(root.renderObject, same(render));
    expect(ownerElement.slot.target, same(root));
    expect(root.component.children![1], same(child));
    expect(root.renderObject.node, isNull);
    // A runtime pass would establish normal public GlobalKey reparenting.
    // It would not authenticate a Web lease or observe private State.
  });

  test('void tags retain the exact original unmanaged declaration', () {
    for (final tag in ['input', 'img', 'INPUT', 'br']) {
      final children = <Component>[const Component.text('Original child')];
      final attributes = <String, String>{_kOwnerAttribute: 'caller-value'};
      final base =
          Component.element(
                tag: tag,
                attributes: attributes,
                children: children,
              )
              as DomComponent;
      final result = ownSurfaceDomComponent(base);
      expect(result, same(base));
      expect(base.attributes, same(attributes));
      expect(base.children, same(children));
    }
  });

  test('other public tags retain their unchanged content model', () {
    for (final tag in ['textarea', 'script', 'div', 'custom-surface']) {
      final base =
          Component.element(
                tag: tag,
                children: const [Component.text('Original child')],
              )
              as DomComponent;
      expect(ownSurfaceDomComponent(base), same(base));
    }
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
