import 'dart:convert';

import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../../src/model/docs_original_button_role_capture.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/source/docs_original_button_role.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

Map<String, Object?> _copy(Object value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast();

void main() {
  test('incomplete SizeSpec retains six roles and102 unknown statuses', () {
    final c = originalRoleFixture('SizeSpec');
    final capture = DocsOriginalButtonRoleCapture.complete(
      roleCase: c,
      platform: 'web',
      records: {},
      failures: {c.roles.first.role: 'Stopped.'},
    );
    expect(capture.records, hasLength(6));
    expect(
      capture.records.values.expand((record) => record.observation.fields),
      hasLength(102),
    );
    expect(
      capture.records.values.every(
        (record) => record.observation.fields.every(
          (field) => field is DocsUnprovedField,
        ),
      ),
      true,
    );
    final wire = capture.toJson();
    expect(
      DocsOriginalButtonRoleCapture.fromJson(
        wire,
        roleCase: c,
        platform: 'web',
      ).toJson(),
      wire,
    );
  });

  test('duplicate, missing, reordered or foreign role rows are rejected', () {
    final c = originalRoleFixture('SizeSpec');
    final wire = DocsOriginalButtonRoleCapture.complete(
      roleCase: c,
      platform: 'web',
      records: {},
    ).toJson();
    for (final mode in ['duplicate', 'missing', 'reordered', 'foreign']) {
      final changed = _copy(wire);
      final rows = changed['records']! as List;
      switch (mode) {
        case 'duplicate':
          rows[1] = rows.first;
        case 'missing':
          rows.removeLast();
        case 'reordered':
          final first = rows[0];
          rows[0] = rows[1];
          rows[1] = first;
        case 'foreign':
          (rows.first as Map)['sourceRole'] = 'root';
      }
      expect(
        () => DocsOriginalButtonRoleCapture.fromJson(
          changed,
          roleCase: c,
          platform: 'web',
        ),
        throwsFormatException,
        reason: mode,
      );
    }
  });

  test('cross-role request and cross-platform records cannot be relabeled', () {
    final c = originalRoleFixture('SizeSpec');
    final first = modelRoleRecord(c.roles.first, 'web');
    expect(
      () => DocsOriginalButtonRoleCapture.complete(
        roleCase: c,
        platform: 'web',
        records: {c.roles[1].role: first},
      ),
      throwsFormatException,
    );
    expect(
      () => DocsOriginalButtonRoleCapture.complete(
        roleCase: c,
        platform: 'flutter',
        records: {c.roles.first.role: first},
      ),
      throwsFormatException,
    );
    expect(
      () => DocsOriginalButtonRoleCapture.complete(
        roleCase: c,
        platform: 'web',
        records: {'root': first},
      ),
      throwsFormatException,
    );
    final historical = DocsOriginalButtonRoleCapture.complete(
      roleCase: c,
      platform: 'web',
      records: {c.roles.first.role: first},
      failures: {c.roles.first.role: 'Later live check failed.'},
    );
    expect(historical.records[c.roles.first.role]!.toJson(), first.toJson());
  });

  test(
    'request, case, event, extra field and platform tampering fail closed',
    () {
      final c = originalRoleFixture('Card');
      final wire = DocsOriginalButtonRoleCapture.complete(
        roleCase: c,
        platform: 'web',
        records: {
          c.roles.single.role: modelRoleRecord(c.roles.single, 'web'),
        },
      ).toJson();
      for (final mode in ['case', 'platform', 'extra', 'event']) {
        final changed = _copy(wire);
        switch (mode) {
          case 'case':
            (changed['case']! as Map)['schemaVersion'] = 2;
          case 'platform':
            changed['platform'] = 'flutter';
          case 'extra':
            changed['sourceAuthenticated'] = true;
          case 'event':
            final row = (changed['records']! as List).single as Map;
            final record = row['record']! as Map;
            (record['readEvent']! as Map)['requestSha256'] = 'c' * 64;
        }
        expect(
          () => DocsOriginalButtonRoleCapture.fromJson(
            changed,
            roleCase: c,
            platform: 'web',
          ),
          throwsFormatException,
          reason: mode,
        );
      }
    },
  );

  test(
    'sealed history survives scene retirement and returned JSON mutation',
    () {
      final c = originalRoleFixture('Card');
      final role = c.roles.single;
      final capture = DocsOriginalButtonRoleCapture.complete(
        roleCase: c,
        platform: 'web',
        records: {role.role: modelRoleRecord(role, 'web')},
      );
      final before = capture.toJson();
      final original = c.scene.selections.single;
      c.scene.selections[0] = PreviewSelection.fromJson(original.toJson());
      expect(c.requireCurrent, throwsStateError);
      c.scene.selections[0] = original;
      expect(c.requireCurrent, throwsStateError);
      expect(capture.toJson(), before);
      final changed = capture.toJson();
      (changed['case']! as Map)['schemaVersion'] = 2;
      expect(capture.toJson(), before);
      final historicalCase = DocsOriginalButtonRoleCase.fromJson(
        before['case'],
      );
      expect(
        DocsOriginalButtonRoleCapture.fromJson(
          before,
          roleCase: historicalCase,
          platform: 'web',
        ).toJson(),
        before,
      );
      expect(
        () => DocsOriginalButtonRoleCapture.complete(
          roleCase: c,
          platform: 'web',
          records: {},
        ),
        throwsStateError,
      );
    },
  );
}
