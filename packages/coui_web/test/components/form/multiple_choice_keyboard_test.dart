// `role="radiogroup"` promises the WAI-ARIA radio group keys: the group is
// one tab stop, and the arrows move focus between the radios and select the
// one they land on. This pins what the markup needs for that — exactly one
// option at `tabindex="0"`, each carrying a roving marker, and a `keydown`
// handler on the group — and that a disabled group has none of it.
//
// The `coui_flutter` widget of the same name does the same, and its keys are
// pressed in
// `packages/coui_flutter/test/components/keyboard_traversal_test.dart`. The
// key → index arithmetic is pinned in `base/roving_focus_test.dart`. The
// keys themselves cannot be dispatched on the VM this suite runs on
// (`universal_web`'s `KeyboardEvent.key` throws there): they are pressed in
// a browser by `multiple_choice_keys_browser_test.dart`, which `dart test`
// runs only with `-p chrome`.
import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

const _labels = ['One', 'Two', 'Three'];

MultipleChoice<String> _group({
  String? value,
  bool enabled = true,
  bool inert = false,
  String? id,
}) => MultipleChoice<String>(
  id: id,
  options: [for (final label in _labels) (value: label, label: label)],
  value: value,
  enabled: enabled,
  onChanged: inert ? null : (_) {},
);

/// The attributes of every option, in order.
List<Map<String, String>> _options(ComponentTester tester) => [
  for (final element in find.byType(Chip).evaluate())
    (element.component as Chip).componentAttributes,
];

/// The root element of the group.
DomComponent _root(ComponentTester tester) => find
    .tag('div')
    .evaluate()
    .map((element) => element.component as DomComponent)
    .firstWhere((root) => root.attributes?['role'] == 'radiogroup');

void main() {
  testComponents('the selected option is the one tab stop', (tester) async {
    pumpWithTheme(tester, _group(value: 'Two'));

    expect(_options(tester).map((attributes) => attributes['tabindex']), [
      '-1',
      '0',
      '-1',
    ]);
    expect(_options(tester).map((attributes) => attributes['aria-checked']), [
      'false',
      'true',
      'false',
    ]);
  });

  testComponents('with nothing selected, the first option is the tab stop', (
    tester,
  ) async {
    pumpWithTheme(tester, _group());

    expect(_options(tester).map((attributes) => attributes['tabindex']), [
      '0',
      '-1',
      '-1',
    ]);
  });

  testComponents('a value that names no option leaves the stop on the first '
      'option', (tester) async {
    pumpWithTheme(tester, _group(value: 'Four'));

    expect(_options(tester).map((attributes) => attributes['tabindex']), [
      '0',
      '-1',
      '-1',
    ]);
  });

  testComponents('every option carries a roving marker of its group, in '
      'order', (tester) async {
    pumpWithTheme(tester, _group(id: 'size'));

    expect(
      _options(tester).map((attributes) => attributes['data-roving-item']),
      [
        'size:0',
        'size:1',
        'size:2',
      ],
    );
  });

  testComponents('two groups on a page do not share their markers', (
    tester,
  ) async {
    pumpWithTheme(tester, div([_group(), _group()]));

    final markers = [
      for (final option in _options(tester)) option['data-roving-item']!,
    ];
    expect(markers, hasLength(6));
    expect(markers.toSet(), hasLength(6));
  });

  testComponents('the group listens for keys while it is enabled', (
    tester,
  ) async {
    pumpWithTheme(tester, _group(value: 'Two'));

    expect(_root(tester).events, contains('keydown'));
  });

  // Without `onChanged` a press does nothing either, and the options stay
  // focusable. The arrows then move focus and select nothing.
  testComponents('a group without onChanged is still one tab stop with '
      'keys', (tester) async {
    pumpWithTheme(tester, _group(inert: true));

    expect(_options(tester).map((attributes) => attributes['tabindex']), [
      '0',
      '-1',
      '-1',
    ]);
    expect(_root(tester).events, contains('keydown'));
  });

  testComponents('a disabled group has no tab stop, no marker and no key '
      'handler', (tester) async {
    pumpWithTheme(tester, _group(value: 'Two', enabled: false));

    for (final option in _options(tester)) {
      expect(option.containsKey('tabindex'), isFalse);
      expect(option.containsKey('data-roving-item'), isFalse);
    }
    expect(_root(tester).events?.containsKey('keydown') ?? false, isFalse);
  });
}
