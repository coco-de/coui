import 'dart:convert';

import 'package:test/test.dart';

import '../../src/cli/docs_original_button_role_inputs.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

void main() {
  test(
    'predeclared primary10 and expanded30 use only their '
    'original manifest tuples',
    () {
      final primary = [
        for (final theme in ['light', 'dark'])
          for (final style in [
            'defaultStyle',
            'liquidGlass',
            'neoBrutalism',
            'claymorphism',
            'neumorphism',
          ])
            originalRoleFixture('VariantRow', theme: theme, style: style),
      ];
      final full = [
        for (final tag in ['SizeSpec', 'Card'])
          for (final theme in ['light', 'dark'])
            for (final style in [
              'defaultStyle',
              'liquidGlass',
              'neoBrutalism',
              'claymorphism',
              'neumorphism',
            ])
              originalRoleFixture(tag, theme: theme, style: style),
        ...primary,
      ];
      final manifest = {
        'entries': [for (final c in full) c.originalRequest.descriptor],
      };
      final before = jsonEncode(manifest);
      expect(
        originalButtonRoleEntries(
          cases: primary,
          manifest: manifest,
        ).map((e) => e.key),
        primary.map((c) => c.originalKey),
      );
      expect(
        originalButtonRoleEntries(cases: full, manifest: manifest),
        hasLength(30),
      );
      expect(full.fold<int>(0, (sum, c) => sum + c.roles.length), 80);
      expect(
        () => originalButtonRoleEntries(
          cases: primary.reversed.toList(),
          manifest: manifest,
        ),
        throwsFormatException,
      );
      expect(
        () => originalButtonRoleEntries(
          cases: primary.take(9).toList(),
          manifest: manifest,
        ),
        throwsFormatException,
      );
      expect(
        () => originalButtonRoleEntries(
          cases: [primary.first],
          manifest: manifest,
        ),
        throwsFormatException,
      );
      expect(jsonEncode(manifest), before);
    },
  );

  test('selects unchanged original descriptors from the complete manifest', () {
    final size = originalRoleFixture('SizeSpec');
    final card = originalRoleFixture('Card');
    final manifest = {
      'entries': [
        size.originalRequest.descriptor,
        card.originalRequest.descriptor,
      ],
      'originalMetadata': 'retained',
    };
    final bytesBefore = jsonEncode(manifest);
    final entries = originalButtonRoleEntries(
      cases: [card],
      manifest: manifest,
    );
    expect(entries.single.key, card.originalKey);
    expect(entries.single.toJson(), card.originalRequest.descriptor);
    expect(jsonEncode(manifest), bytesBefore);
    expect(size.roles, hasLength(6));
    expect(entries, hasLength(1));
  });

  test('bare selected arrays cannot replace the original full manifest', () {
    final c = originalRoleFixture('Card');
    expect(
      () => originalButtonRoleEntries(
        cases: [c],
        manifest: [c.originalRequest.descriptor],
      ),
      throwsFormatException,
    );
  });

  test('missing or duplicate original keys fail before any browser work', () {
    final c = originalRoleFixture('Card');
    final size = originalRoleFixture('SizeSpec');
    for (final rows in <List<Map<String, Object?>>>[
      [],
      [size.originalRequest.descriptor],
      [c.originalRequest.descriptor, c.originalRequest.descriptor],
    ]) {
      expect(
        () =>
            originalButtonRoleEntries(cases: [c], manifest: {'entries': rows}),
        throwsFormatException,
      );
    }
    expect(
      () => originalButtonRoleEntries(
        cases: [c, c],
        manifest: {
          'entries': [c.originalRequest.descriptor],
        },
      ),
      throwsFormatException,
    );
  });

  test('matching key with changed original descriptor is rejected', () {
    final c = originalRoleFixture('Card');
    final changed =
        (jsonDecode(jsonEncode(c.originalRequest.descriptor)) as Map)
            .cast<String, Object?>();
    final probe = (changed['probes']! as List).single as Map;
    probe['webSelector'] = '#foreign-root';
    expect(
      () => originalButtonRoleEntries(
        cases: [c],
        manifest: {
          'entries': [changed],
        },
      ),
      throwsFormatException,
    );
  });
}
