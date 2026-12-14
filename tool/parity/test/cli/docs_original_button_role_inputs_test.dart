import 'dart:convert';

import 'package:test/test.dart';

import '../../src/cli/docs_original_button_role_inputs.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

void main() {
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
