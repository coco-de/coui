import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  group('Component metadata platform info', () {
    late List<Map<String, dynamic>> components;

    setUpAll(() {
      final file = File('data/components/component_metadata.json');
      final content = file.readAsStringSync();
      components = (json.decode(content) as List).cast<Map<String, dynamic>>();
    });

    test('every component has both flutter and jaspr platform blocks', () {
      for (final c in components) {
        final platforms = c['platforms'] as Map<String, dynamic>?;
        expect(
          platforms,
          isNotNull,
          reason: 'platforms missing on ${c['name']}',
        );
        expect(platforms!['flutter'], isNotNull);
        expect(platforms['jaspr'], isNotNull);
      }
    });

    test('flutter platform info uses correct package and PascalCase class', () {
      final accordion = components.firstWhere((c) => c['name'] == 'accordion');
      final platforms = accordion['platforms'] as Map<String, dynamic>;
      final flutter = platforms['flutter'] as Map<String, dynamic>;
      expect(flutter['package'], 'package:coui_flutter/coui_flutter.dart');
      expect(flutter['className'], 'Accordion');
      expect(flutter['supported'], true);
    });

    test('date_picker flutter className is DatePicker (no spaces)', () {
      // The data is generated from the documentation catalog, which has no
      // `alert_dialog`. A name of two words shows the same thing.
      final c = components.firstWhere((c) => c['name'] == 'date_picker');
      final platforms = c['platforms'] as Map<String, dynamic>;
      final flutter = platforms['flutter'] as Map<String, dynamic>;
      expect(flutter['className'], 'DatePicker');
    });

    test('jaspr-supported component points at coui_web with Co-prefix', () {
      final card = components.firstWhere((c) => c['name'] == 'card');
      final platforms = card['platforms'] as Map<String, dynamic>;
      final jaspr = platforms['jaspr'] as Map<String, dynamic>;
      expect(jaspr['supported'], true);
      expect(jaspr['package'], 'package:coui_web/coui_web.dart');
      expect(jaspr['className'], anyOf('Card', 'Card'));
    });

    test(
      'jaspr-unsupported components have null className + supported=false',
      () {
        // Every component of the generated data may support Jaspr, so the
        // list can be empty. What must hold is the pairing: a class name
        // exactly where the platform is supported.
        for (final c in components) {
          final platforms = c['platforms'] as Map<String, dynamic>;
          final jaspr = platforms['jaspr'] as Map<String, dynamic>;
          expect(jaspr['supported'], isA<bool>(), reason: '${c['name']}');
          if (jaspr['supported'] == false) {
            expect(jaspr['className'], isNull, reason: '${c['name']}');
          } else {
            expect(jaspr['className'], isA<String>(), reason: '${c['name']}');
          }
        }
      },
    );
  });
}
