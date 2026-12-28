// `CoreTabItem.count` — a plain number after the label. Which element
// carries which class: its role per rung, the colour a selection leaves
// alone, its place beside the label and a badge, and the width it keeps in
// an equal share.

import 'package:coui_web/coui_web.dart';
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/server_test.dart';

const _count = '191';

Future<html.Element> _render(ServerTester tester, Component child) async {
  tester.pumpComponent(CoUIWeb(theme: .coui, child: child));
  final response = await tester.request('/');

  return response.document!.querySelector('[role="tablist"]')!;
}

Component _tabs({
  CoreTabItem<Component> item = const CoreTabItem(label: '목차', count: _count),
  CoreTabsSize size = CoreTabsSize.md,
  int selectedIndex = 0,
  bool expand = false,
}) => Tabs(
  tabs: [
    item,
    const CoreTabItem(label: '전체'),
  ],
  selectedIndex: selectedIndex,
  onChanged: (_) {},
  size: size,
  expand: expand,
);

/// The span that carries the count's typography — the parent of its `Text`.
html.Element _span(html.Element bar) => bar
    .querySelectorAll('span')
    .singleWhere((e) => e.children.isEmpty && e.text == _count)
    .parent!;

List<String> _classes(html.Element element) =>
    (element.attributes['class'] ?? '').split(' ');

void main() {
  group('Tabs count', () {
    for (final (size, role) in const [
      (CoreTabsSize.sm, 'text-label-small'),
      (CoreTabsSize.md, 'text-label-medium'),
      (CoreTabsSize.lg, 'text-label-large'),
    ]) {
      testServer('${size.name} draws $role, selected or not', (tester) async {
        for (final selected in const [0, 1]) {
          final span = _span(
            await _render(tester, _tabs(size: size, selectedIndex: selected)),
          );
          expect(
            _classes(span),
            containsAll([role, 'text-on-surface-subtle', 'shrink-0']),
          );
        }
      });
    }

    testServer("a disabled tab's count takes its label's colour", (
      tester,
    ) async {
      final span = _span(
        await _render(
          tester,
          _tabs(
            item: const CoreTabItem(
              label: '목차',
              count: _count,
              enabled: false,
            ),
            selectedIndex: 1,
          ),
        ),
      );
      expect(_classes(span), contains('text-disabled-content'));
      expect(_classes(span), isNot(contains('text-on-surface-subtle')));
    });

    testServer('sits between the label and the badge', (tester) async {
      final bar = await _render(
        tester,
        _tabs(
          item: const CoreTabItem(
            label: '목차',
            count: _count,
            badge: Badge(child: Text('N')),
          ),
          expand: true,
        ),
      );
      final row = _span(bar).parent!;
      final texts = [
        for (final child in row.children)
          if (child.text.trim().isNotEmpty) child.text.trim(),
      ];
      expect(texts, ['목차', _count, 'N']);
    });

    testServer('no count draws nothing', (tester) async {
      final bar = await _render(
        tester,
        _tabs(item: const CoreTabItem(label: '목차')),
      );
      expect(bar.text, isNot(contains(_count)));
      final tab = bar.querySelector('[role="tab"]')!;
      expect(tab.text.trim(), '목차');
    });
  });

  group('TabPane count', () {
    for (final (variant, role) in const [
      (CoreTabPaneVariant.boxed, 'text-label-medium'),
      (CoreTabPaneVariant.editorStrip, 'text-label-xs'),
    ]) {
      testServer('${variant.name} draws $role', (tester) async {
        final span = _span(
          await _render(
            tester,
            TabPane(
              tabs: const [
                CoreTabItem(label: '목차', count: _count),
                CoreTabItem(label: '전체'),
              ],
              selectedIndex: 0,
              onChanged: (_) {},
              variant: variant,
            ),
          ),
        );
        expect(_classes(span), containsAll([role, 'text-on-surface-subtle']));
      });
    }
  });
}
