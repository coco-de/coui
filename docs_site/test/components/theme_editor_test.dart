@TestOn('vm')
library;

import 'dart:convert';

import 'package:docs_site/components/theme_editor.dart';
import 'package:docs_site/main.server.options.dart';
import 'package:jaspr/server.dart';
import 'package:jaspr_test/server_test.dart';

void main() {
  setUpAll(() => Jaspr.initializeApp(options: defaultServerOptions));

  testServer('each native preset supplies the editable semantic colors, and both language links point to the editor', (
    tester,
  ) async {
    tester.pumpComponent(const ThemeEditorPage());
    final doc = (await tester.request('/')).document!;
    final colors = doc
        .querySelectorAll('.te-field')
        .where((el) => el.querySelector('input[type=color]') != null)
        .map((el) => el.attributes['data-token']!)
        .toSet();
    final presets = jsonDecode(doc.querySelector('#editor-native-presets')!.text) as Map;
    expect(presets.keys, containsAll(['coui-light', 'coui-dark', 'ocean-light', 'rose-dark']));
    expect(colors, containsAll(['focus-ring', 'on-primary', 'primary-pressed', 'surface-container-high']));
    for (final preset in presets.values.cast<Map>()) {
      final values = preset['values'] as Map;
      expect(values.keys.toSet(), colors);
      expect(values.values, everyElement(matches(RegExp(r'^#[0-9a-f]{6}$'))));
    }
    for (final group in ['[data-style-panel]', '.te-preset-list']) {
      expect(doc.querySelectorAll('$group .site-quick-swatches [role=button]'), hasLength(3));
    }
    final stage = doc.querySelector('[data-theme-preview]')!;
    expect(stage.querySelectorAll('.te-kpi svg path[vector-effect]'), hasLength(4));
    expect(stage.querySelectorAll('.te-revenue path[vector-effect]'), hasLength(2));
    expect(stage.querySelectorAll('.te-chart-data tbody tr'), hasLength(12));
    expect(stage.querySelectorAll('.te-ring circle'), hasLength(5));
    expect(stage.querySelectorAll('.te-page-key button'), hasLength(5));
    expect(stage.querySelector('.te-activity svg polyline'), isNotNull);
    expect(stage.querySelectorAll('.te-task-list [role=checkbox]'), hasLength(4));
    expect(stage.querySelectorAll('.te-members tbody select'), hasLength(3));
    expect(doc.querySelector('.theme-toggle'), isNull);
    for (final step in [150, 200, 300]) {
      expect(doc.querySelector('[data-token="duration-$step"]')!.attributes['data-unit'], 'ms');
    }
    expect(doc.querySelector('.site-language a[hreflang=en]')!.attributes['href'], '/en/theme-generator');
    expect(doc.querySelector('nav.site-tabs [aria-current]'), isNull);
  });
}
