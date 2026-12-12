// #281 — where a row draws its mark, and the label typography of a chosen
// row: two `CoreMenuItemStyle` fields, plus the leading-column rule a menu
// heading follows once the marks leave the row's start.

import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

const _kBold = CoreTextStyle(fontWeight: CoreFontWeight.bold);
const _kLarge = CoreTextStyle(fontSize: 18);

void main() {
  group('CoreMenuItemStyle.markPlacement', () {
    test('defaults to the row start and no shipped style states it', () {
      expect(
        CoreMenuItemStyle.defaultMarkPlacement,
        CoreMenuItemMarkPlacement.start,
      );
      expect(const CoreMenuItemStyle().markPlacement, isNull);
      for (final rung in CoreMenuItemStyle.defaultsBySize.values) {
        expect(rung.markPlacement, isNull);
      }
      for (final tone in CoreMenuItemStyle.defaultsByTone.values) {
        expect(tone.markPlacement, isNull);
      }
      expect(CoreMenuStyle.defaultItemStyle.markPlacement, isNull);
    });

    test('merge: the right-most stated placement wins', () {
      const end = CoreMenuItemStyle(markPlacement: .end);
      const start = CoreMenuItemStyle(markPlacement: .start);

      expect(
        end.merge(const CoreMenuItemStyle()).markPlacement,
        CoreMenuItemMarkPlacement.end,
      );
      expect(
        const CoreMenuItemStyle().merge(end).markPlacement,
        CoreMenuItemMarkPlacement.end,
      );
      expect(end.merge(start).markPlacement, CoreMenuItemMarkPlacement.start);
    });

    test('copyWith, == and hashCode read it', () {
      const end = CoreMenuItemStyle(markPlacement: .end);

      expect(const CoreMenuItemStyle().copyWith(markPlacement: .end), end);
      expect(
        end.copyWith(minHeight: 40).markPlacement,
        CoreMenuItemMarkPlacement.end,
      );
      expect(end, isNot(const CoreMenuItemStyle(markPlacement: .start)));
      expect(end, isNot(const CoreMenuItemStyle()));
      expect(
        end.hashCode,
        const CoreMenuItemStyle(markPlacement: .end).hashCode,
      );
    });
  });

  group('CoreMenuItemStyle.selectedLabelStyle', () {
    test('no shipped style states it', () {
      expect(const CoreMenuItemStyle().selectedLabelStyle, isNull);
      for (final rung in CoreMenuItemStyle.defaultsBySize.values) {
        expect(rung.selectedLabelStyle, isNull);
      }
      expect(CoreMenuStyle.defaultItemStyle.selectedLabelStyle, isNull);
    });

    test('merge folds the two text styles field by field', () {
      const bold = CoreMenuItemStyle(selectedLabelStyle: _kBold);
      const large = CoreMenuItemStyle(selectedLabelStyle: _kLarge);
      final folded = bold.merge(large).selectedLabelStyle!;

      expect(folded.fontWeight, CoreFontWeight.bold);
      expect(folded.fontSize, 18);
      expect(bold.merge(const CoreMenuItemStyle()).selectedLabelStyle, _kBold);
      expect(const CoreMenuItemStyle().merge(bold).selectedLabelStyle, _kBold);
    });

    test('stays apart from labelStyle', () {
      final style = const CoreMenuItemStyle(
        labelStyle: _kLarge,
      ).merge(const CoreMenuItemStyle(selectedLabelStyle: _kBold));

      expect(style.labelStyle, _kLarge);
      expect(style.selectedLabelStyle, _kBold);
    });

    test('copyWith, == and hashCode read it', () {
      const bold = CoreMenuItemStyle(selectedLabelStyle: _kBold);

      expect(
        const CoreMenuItemStyle().copyWith(selectedLabelStyle: _kBold),
        bold,
      );
      expect(bold, isNot(const CoreMenuItemStyle(labelStyle: _kBold)));
      expect(bold, isNot(const CoreMenuItemStyle()));
      expect(
        bold.hashCode,
        const CoreMenuItemStyle(selectedLabelStyle: _kBold).hashCode,
      );
    });
  });

  group('CoreMenuItem.hasLeadingFor', () {
    test('a toggle entry takes the leading column only while marks sit at '
        'the start', () {
      const entries = [
        CoreMenuItem<Object>.radio('Name'),
        CoreMenuItem<Object>.checkbox('Wrap'),
      ];
      for (final entry in entries) {
        expect(entry.hasLeadingFor(.start), isTrue, reason: '${entry.kind}');
        expect(entry.hasLeadingFor(.end), isFalse, reason: '${entry.kind}');
        expect(entry.hasLeading, isTrue, reason: '${entry.kind}');
      }
    });

    test('a leading glyph or a standard action takes it at either end', () {
      const entries = [
        CoreMenuItem<Object>.action('Copy', leading: 'glyph'),
        CoreMenuItem<Object>.action('Copy', standardAction: .copy),
      ];
      for (final entry in entries) {
        expect(entry.hasLeadingFor(.start), isTrue);
        expect(entry.hasLeadingFor(.end), isTrue);
      }
    });

    test('a plain action takes it at neither', () {
      const entry = CoreMenuItem<Object>.action('Copy');

      expect(entry.hasLeadingFor(.start), isFalse);
      expect(entry.hasLeadingFor(.end), isFalse);
      expect(entry.hasLeading, isFalse);
    });
  });
}
