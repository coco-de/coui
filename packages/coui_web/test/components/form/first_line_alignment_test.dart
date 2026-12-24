// Web twin of `first_line_alignment_test.dart` (Flutter): a checkbox's box and
// a radio's ring stand on the first line of the text beside them (#425).
// jaspr_test has no layout, so this pins the declarations the browser lays the
// row out from — a slot at least `1lh` tall that centres the control, in a row
// that starts at the top. `tool/parity` measures the result in Chrome.
import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

/// The nearest DOM ancestors of the control, innermost first.
List<DomComponent> _ancestors(bool Function(DomComponent) isControl) {
  final control = find
      .byType(DomComponent)
      .evaluate()
      .firstWhere((e) => isControl(e.component as DomComponent));
  final result = <DomComponent>[];
  control.visitAncestorElements((element) {
    if (element.component case final DomComponent dom) result.add(dom);
    return true;
  });

  return result;
}

bool _isLineSlot(DomComponent dom) =>
    dom.styles?.properties['min-height'] == '1lh' &&
    (dom.classes ?? '').contains('items-center');

typedef _Build =
    Component Function({
      String? label,
      String? description,
      Component? suffix,
      Component? prefix,
    });

void main() {
  final cases = <String, (_Build, bool Function(DomComponent))>{
    'Checkbox': (
      ({label, description, suffix, prefix}) => Checkbox(
        label: label,
        description: description,
        suffix: suffix,
        prefix: prefix,
      ),
      (dom) => (dom.classes ?? '').contains('co-checkbox-box'),
    ),
    for (final variant in CoreRadioGroupVariant.values)
      'Radio ${variant.name}': (
        ({label, description, suffix, prefix}) => Radio(
          value: 'a',
          groupVariant: variant,
          label: label,
          description: description,
          suffix: suffix,
          prefix: prefix,
        ),
        (dom) => dom.attributes?['role'] == 'radio',
      ),
  };

  for (final MapEntry(key: name, value: (build, isControl)) in cases.entries) {
    group(name, () {
      testComponents('a described row starts at the top, on one line', (
        tester,
      ) async {
        pumpWithTheme(tester, build(label: 'A', description: 'B'));
        final chain = _ancestors(isControl);
        final slot = chain.indexWhere(_isLineSlot);
        expect(slot, isNonNegative);
        expect(chain[slot + 1].classes, contains('items-start'));
      });

      testComponents('a label alone shares a first-line row', (tester) async {
        pumpWithTheme(tester, build(label: 'A'));
        final chain = _ancestors(isControl);
        final slot = chain.indexWhere(_isLineSlot);
        expect(slot, isNonNegative);
        expect(chain[slot + 1].classes, contains('items-start'));
        // …and the row around that one still centres.
        expect(chain[slot + 2].classes, contains('items-center'));
      });

      testComponents('a lone description lends the slot its own line', (
        tester,
      ) async {
        pumpWithTheme(tester, build(description: 'B'));
        final slot = _ancestors(isControl).firstWhere(_isLineSlot);
        expect(slot.classes, contains('text-body-'));
      });

      testComponents("a caller's own suffix keeps the centred row", (
        tester,
      ) async {
        pumpWithTheme(tester, build(suffix: const Text('S')));
        expect(_ancestors(isControl).where(_isLineSlot), isEmpty);
      });

      testComponents('prefix joins the line once a description is there', (
        tester,
      ) async {
        pumpWithTheme(
          tester,
          build(label: 'A', description: 'B', prefix: const Text('P')),
        );
        final slots = [
          for (final e in find.byType(DomComponent).evaluate())
            if (_isLineSlot(e.component as DomComponent)) e,
        ];
        expect(slots, hasLength(2));
      });
    });
  }

  testComponents('trailing joins the line once a description is there', (
    tester,
  ) async {
    pumpWithTheme(
      tester,
      const Checkbox(label: 'A', description: 'B', trailing: Text('T')),
    );
    final slots = [
      for (final e in find.byType(DomComponent).evaluate())
        if (_isLineSlot(e.component as DomComponent)) e,
    ];
    expect(slots, hasLength(2));
  });
}
