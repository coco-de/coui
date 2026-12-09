@TestOn('vm')
library;

import 'dart:io';

import 'package:coui_web/coui_web.dart';
import 'package:test/test.dart';

/// The site's CoUI theme writes its measures over every page. If the default
/// (`balanced`) profile differs from the kit, the whole site stops showing the
/// kit's own defaults — body text once rendered at 16px instead of 14px — and
/// the Flutter previews, which receive a ratio, no longer match the Web ones.
void main() {
  final presets = File('web/docs-theme-presets.js').readAsStringSync();
  final appearance = File('web/docs-appearance.js').readAsStringSync();

  List<String> keys() {
    final list = RegExp(r"const keys = \[([^\]]*)\]").firstMatch(presets)!.group(1)!;
    return RegExp(r"'([^']+)'").allMatches(list).map((m) => m.group(1)!).toList();
  }

  List<num> profile(String name) {
    final row = RegExp('$name: \\[([^\\]]*)\\]').firstMatch(presets)!.group(1)!;
    return row.split(',').map((v) => num.parse(v.trim())).toList();
  }

  final bodySize = CoreTypography.coui.bodyMedium.fontSize!;

  test('the default profile is the kit defaults', () {
    final names = keys();
    final values = profile('balanced');
    expect(values, hasLength(names.length));
    for (var i = 0; i < names.length; i++) {
      final name = names[i];
      final expected = switch (name) {
        'text-body-medium-size' => bodySize,
        'shadow-strength' => 1,
        // radius-6, size-40, duration-150 … are named after their default.
        _ => num.parse(RegExp(r'(\d+)$').firstMatch(name)!.group(1)!),
      };
      expect(values[i], expected, reason: '$name in the balanced profile');
    }
  });

  test('the Flutter previews scale text against the kit body size', () {
    expect(
      appearance,
      contains("textScaling:values['text-body-medium-size']/${bodySize.toInt()}"),
    );
  });
}
