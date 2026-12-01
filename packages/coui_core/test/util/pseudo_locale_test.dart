import 'package:coui_core/coui_core.dart';
import 'package:test/test.dart';

void main() {
  group('CorePseudoLocale.expand', () {
    test('leaves empty labels empty', () {
      expect(CorePseudoLocale.expand(''), isEmpty);
    });

    test('accents letters while preserving case, numbers and punctuation', () {
      expect(
        CorePseudoLocale.expand('Save 2!', factor: 1),
        '⟦Šáṽé 2!⟧',
      );
    });

    test('rounds up the target length and makes the padding wrap', () {
      final expanded = CorePseudoLocale.expand('Download files', factor: 1.45);

      expect(expanded, '⟦Ðóŵñļóáð ƒíļéš ẍŵẍŵ ẍŵẍ⟧');
    });
  });

  group('CorePseudoLocale.isComplete', () {
    test('accepts an intact expanded label', () {
      expect(
        CorePseudoLocale.isComplete(CorePseudoLocale.expand('Save')),
        isTrue,
      );
    });

    test('detects an expanded label clipped before its closing marker', () {
      expect(CorePseudoLocale.isComplete('⟦Šáṽé…'), isFalse);
    });

    test('accepts plain labels, including empty labels', () {
      expect(CorePseudoLocale.isComplete('Save'), isTrue);
      expect(CorePseudoLocale.isComplete(''), isTrue);
    });
  });
}
