import 'package:test/test.dart';

import '../../src/model/docs_original_button_role_capture.dart';
import '../../src/model/property_field.dart';
import '../../src/report/docs_original_button_roles.dart';
import '../../src/source/docs_original_button_role.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

DocsOriginalButtonRoleCapture _capture(
  DocsOriginalButtonRoleCase c,
  String platform,
  Map<PropertyField, Object> values,
) => DocsOriginalButtonRoleCapture.complete(
  roleCase: c,
  platform: platform,
  records: {
    for (final role in c.roles)
      role.role: modelRoleRecord(role, platform, values: values),
  },
);

void main() {
  test(
    'seven roles retain119 statuses on each platform when reads are missing',
    () {
      final cases = [
        originalRoleFixture('SizeSpec'),
        originalRoleFixture('Card'),
      ];
      final report = compareDocsOriginalButtonRoles(
        expected: cases,
        flutter: [],
        web: [],
      );
      expect(report['sourceRoleCount'], 7);
      expect(report['fieldStatusCountPerPlatform'], 119);
      expect(report['pairEligible'], false);
      final rows = (report['rows']! as List).cast<Map<String, Object?>>();
      expect(rows, hasLength(7));
      for (final row in rows) {
        expect(row['numericComparedFieldCount'], 0);
        expect(row['numericComparison'], null);
        expect(row['sourceAuthenticatedEligible'], false);
        expect(row['fields'], hasLength(17));
      }
    },
  );

  test(
    'existing comparator exposes font-weight mismatch without pair PASS',
    () {
      final c = originalRoleFixture('Card');
      final report = compareDocsOriginalButtonRoles(
        expected: [c],
        flutter: [
          _capture(c, 'flutter', {PropertyField.fontWeight: 600}),
        ],
        web: [
          _capture(c, 'web', {PropertyField.fontWeight: 400}),
        ],
      );
      final row = (report['rows']! as List).single as Map;
      expect(row['numericComparedFieldCount'], 1);
      expect(row['numericMismatchCount'], 1);
      final diff = row['numericComparison']! as Map;
      final field = (diff['fields']! as List).single as Map;
      expect(field['field'], 'fontWeight');
      expect(field['matches'], false);
      expect(row['pairEligible'], false);
      expect(row['sourceAuthenticatedEligible'], false);
    },
  );

  test(
    'equal observed values retain unknowns rather than null-equals-null PASS',
    () {
      final c = originalRoleFixture('Card');
      final report = compareDocsOriginalButtonRoles(
        expected: [c],
        flutter: [
          _capture(c, 'flutter', {PropertyField.fontSizePx: 14.0}),
        ],
        web: [
          _capture(c, 'web', {PropertyField.fontSizePx: 14.0}),
        ],
      );
      final row = (report['rows']! as List).single as Map;
      expect(row['numericComparedFieldCount'], 1);
      expect(row['numericMismatchCount'], 0);
      expect(row['structuralReady'], false);
      expect(
        (row['fields']! as List).where(
          (field) => (field as Map)['numericCompared'] == false,
        ),
        hasLength(16),
      );
    },
  );

  test(
    'missing paint dependency prevents legacy nullable context comparison',
    () {
      final c = originalRoleFixture('Card');
      final values = <PropertyField, Object>{
        PropertyField.outlineOffsetPx: 2.0,
      };
      final report = compareDocsOriginalButtonRoles(
        expected: [c],
        flutter: [_capture(c, 'flutter', values)],
        web: [_capture(c, 'web', values)],
      );
      final row = (report['rows']! as List).single as Map;
      expect(row['numericComparedFieldCount'], 0);
      expect(row['numericComparison'], null);
      expect(row['fields'], hasLength(17));
    },
  );

  test('duplicate platform captures retain expected denominator and issue', () {
    final c = originalRoleFixture('Card');
    final native = _capture(c, 'flutter', {PropertyField.heightPx: 40.0});
    final report = compareDocsOriginalButtonRoles(
      expected: [c],
      flutter: [native, native],
      web: [_capture(c, 'web', {})],
    );
    expect(report['rosterIssues'], isNotEmpty);
    expect(report['sourceRoleCount'], 1);
    expect(report['fieldStatusCountPerPlatform'], 17);
    expect(
      ((report['rows']! as List).single as Map)['numericComparison'],
      null,
    );
  });
}
