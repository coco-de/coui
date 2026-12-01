import 'package:coui_i10n/coui_i10n.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('i10n', () {
    test('All locales should be supported by Flutter', () {
      for (final locale in AppLocale.values) {
        // This will fail if the locale is not supported by Flutter
        expect(kMaterialSupportedLanguages, contains(locale.languageCode));
      }
    });

    test('global translations follow the selected locale', () async {
      final initialLocale = LocaleSettings.currentLocale;
      addTearDown(() async {
        await LocaleSettings.setLocale(initialLocale);
      });

      await LocaleSettings.setLocale(AppLocale.en);
      expect(t.widgetbook.common.increment_progress, 'Increment Progress');

      await LocaleSettings.setLocale(AppLocale.ko);
      expect(t.widgetbook.common.increment_progress, '진행률 증가');
    });

    group('en', () {
      test(
        'should compile english translations',
        () async => expect(
          (await AppLocale.en.build()).widgetbook.common.increment_progress,
          'Increment Progress',
        ),
      );
    });

    group('ko', () {
      test(
        'should compile korean translations',
        () => expect(
          AppLocale.ko.buildSync().widgetbook.common.increment_progress,
          '진행률 증가',
        ),
      );
    });
  });
}
