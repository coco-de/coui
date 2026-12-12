// `expand: true` without `scrollable` gives every tab an equal share of the
// bar (`flex-1`). A label longer than its share held its tab at the label's
// full width anyway — a flex item's `min-width: auto` — so the shares came
// out unequal and, once the labels outgrew the bar, spilled past it. Now
// every flex item between the bar and the label takes `min-w-0`, and the
// label alone gives way: one line ending in an ellipsis. The badge and the
// close × keep their width (`shrink-0`); a `Badge` would otherwise wrap its
// count to give way too. Hugging and scrolling tabs render as before.
//
// `testServer` because only the real SSR binding hands back markup, and the
// browser lays the markup out: what has to hold here is which element
// carries which class or declaration.

import 'package:coui_web/coui_web.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/server_test.dart';

const _labels = ['목차', '썸네일', '내 표시'];

/// The badge sits on the longest label, as in the reported bar.
const _badged = '내 표시';

/// Renders a bar of [_labels] and returns its `role="tablist"` root.
Future<html.Element> _render(
  ServerTester tester, {
  CoreTabVariant variant = CoreTabVariant.defaultVariant,
  bool expand = true,
  bool scrollable = false,
  bool closable = false,
}) async {
  tester.pumpComponent(
    CoUIWeb(
      theme: .coui,
      child: Tabs(
        selectedIndex: 0,
        onChanged: (_) {},
        variant: variant,
        size: .sm,
        expand: expand,
        scrollable: scrollable,
        swipeable: false,
        tabs: [
          for (final label in _labels)
            CoreTabItem<Component>(
              label: label,
              badge: label == _badged ? const Badge(child: Text('12')) : null,
              onClose: closable ? () {} : null,
            ),
        ],
      ),
    ),
  );
  final response = await tester.request('/');

  return response.document!.querySelector('[role="tablist"]')!;
}

List<String> _classes(html.Element element) =>
    (element.attributes['class'] ?? '').split(' ');

String _style(html.Element element) => element.attributes['style'] ?? '';

/// The `role="tab"` element whose label is [label] — the whole tab for a
/// plain item, the select region for a closable one.
html.Element _tab(html.Element bar, String label) => bar
    .querySelectorAll('[role="tab"]')
    .singleWhere((tab) => _label(tab, label) != null);

/// The span the label `Text` renders.
html.Element? _label(html.Element scope, String label) => scope
    .querySelectorAll('span')
    .where((element) => element.children.isEmpty && element.text == label)
    .firstOrNull;

/// The badge's root: its count sits two spans down.
html.Element _badge(html.Element bar) => bar
    .querySelectorAll('span')
    .singleWhere(
      (element) => element.children.isEmpty && element.text == '12',
    )
    .parent!
    .parent!;

void _expectCutToOneLine(html.Element label) {
  final style = _style(label);
  expect(style, contains('overflow: hidden'));
  expect(style, contains('text-overflow: ellipsis'));
  expect(style, contains('white-space: nowrap'));
}

void main() {
  group('Tabs fill mode', () {
    for (final variant in CoreTabVariant.values) {
      testServer('$variant: a plain tab may be narrower than its label', (
        tester,
      ) async {
        final bar = await _render(tester, variant: variant);

        for (final label in _labels) {
          // The tab is the bar's flex item.
          expect(_tab(bar, label).parent, bar);
          expect(
            _classes(_tab(bar, label)),
            containsAll(['flex-1', 'min-w-0']),
            reason: label,
          );
          _expectCutToOneLine(_label(bar, label)!);
        }
        final wrapper = _badge(bar).parent!;
        expect(_classes(wrapper), containsAll(['inline-flex', 'shrink-0']));
        expect(wrapper.parent, _label(bar, _badged)!.parent);
      });

      testServer('$variant: a closable tab may be narrower than its label '
          'and keeps its ×', (tester) async {
        final bar = await _render(tester, variant: variant, closable: true);

        for (final label in _labels) {
          final select = _tab(bar, label);
          final box = select.parent!;
          // The box is the bar's flex item; the select region and its row
          // sit inside it.
          expect(box.parent, bar);
          expect(
            _classes(box),
            containsAll(['flex-1', 'min-w-0']),
            reason: label,
          );
          expect(
            _classes(select),
            containsAll(['self-stretch', 'min-w-0']),
            reason: label,
          );
          final row = _label(select, label)!.parent!;
          expect(row.parent, select);
          expect(_classes(row), contains('min-w-0'), reason: label);
          _expectCutToOneLine(_label(select, label)!);
          final close = box.querySelector('button')!;
          expect(_classes(close), contains('shrink-0'), reason: label);
        }
        expect(_classes(_badge(bar).parent!), contains('shrink-0'));
      });
    }
  });

  group('Tabs hug and scroll modes', () {
    for (final (expand, scrollable) in [
      (false, false),
      (false, true),
      (true, true),
    ]) {
      for (final closable in [false, true]) {
        testServer('expand: $expand, scrollable: $scrollable, closable: '
            '$closable keeps the plain label', (tester) async {
          final bar = await _render(
            tester,
            expand: expand,
            scrollable: scrollable,
            closable: closable,
          );

          for (final label in _labels) {
            final tab = _tab(bar, label);
            final text = _label(tab, label)!;
            expect(text.attributes['style'], isNull, reason: label);
            expect(_classes(tab), isNot(contains('min-w-0')), reason: label);
            if (closable) {
              expect(_classes(tab.parent!), isNot(contains('min-w-0')));
              expect(_classes(text.parent!), isNot(contains('min-w-0')));
              expect(
                _classes(tab.parent!.querySelector('button')!),
                isNot(contains('shrink-0')),
              );
            }
          }
          // The badge sits straight in the label's row, unwrapped.
          expect(_badge(bar).parent, _label(bar, _badged)!.parent);
        });
      }
    }
  });
}
