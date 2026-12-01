import 'dart:convert';

import 'package:coui_mcp/src/tools/component_validator.dart';
import 'package:test/test.dart';

void main() {
  group('ComponentValidator.validateComponent', () {
    test('reports a missing button label and unsupported size as errors', () {
      final result = _validate('BuTtOn', {'size': 'huge', 'icon': 'add'});

      expect(result['valid'], isFalse);
      expect(
        result['errors'],
        unorderedEquals([
          contains('either "child" or "text"'),
          contains('Invalid button size: huge'),
        ]),
      );
      expect(result['warnings'], contains(contains('without onPressed')));
      expect(result['suggestions'], contains(contains('semanticLabel')));
    });

    test('accepts button text, an action and a supported size', () {
      final result = _validate('button', {
        'text': 'Save',
        'onPressed': 'save',
        'size': 'md',
      });

      expect(result, {
        'valid': true,
        'errors': isEmpty,
        'warnings': isEmpty,
        'suggestions': isEmpty,
      });
    });

    test('warns about an input type and recommends required validation', () {
      final result = _validate('input', {'required': true, 'type': 'slider'});

      expect(result['valid'], isTrue);
      expect(
        result['warnings'],
        unorderedEquals([
          contains('label or placeholder'),
          contains('controller or onChanged'),
          contains('Unusual input type: slider'),
        ]),
      );
      expect(
        result['suggestions'],
        contains(contains('validator for required field')),
      );
    });

    test('requires content on a card', () {
      final result = _validate('card');

      expect(result['valid'], isFalse);
      expect(
        result['errors'],
        contains(contains('either "child" or "children"')),
      );
      expect(result['suggestions'], contains(contains('elevation')));
    });

    test('recommends making dialog dismissal explicit', () {
      final result = _validate('dialog', {
        'title': 'Archive draft?',
        'actions': ['Cancel', 'Archive'],
      });

      expect(result['warnings'], isEmpty);
      expect(result['suggestions'], contains(contains('barrierDismissible')));
    });

    test('provides generic advice for components without properties', () {
      final result = _validate('badge');

      expect(result['valid'], isTrue);
      expect(
        result['warnings'],
        contains('Component has no properties specified'),
      );
    });
  });

  group('ComponentValidator.analyzeAccessibility', () {
    test('reports a dialog that traps keyboard and screen reader users', () {
      final result = _analyze('dialog', {'barrierDismissible': false});

      expect(result['score'], 65);
      expect(result['level'], 'Fair');
      expect(
        result['issues'],
        unorderedEquals([
          contains('missing title'),
          contains('accessibility trap'),
        ]),
      );
      expect(result['recommendations'], contains(contains('autofocus')));
    });

    test('accepts alt text for an informative image', () {
      final result = _analyze('image', {'alt': 'Preview of the new layout'});

      expect(result['score'], 100);
      expect(result['level'], 'Excellent');
      expect(result['issues'], isEmpty);
    });

    test('penalizes a missing label more than a size recommendation', () {
      final result = _analyze('button', {'icon': 'add', 'size': 'xs'});

      expect(result['score'], 75);
      expect(result['level'], 'Good');
      expect(result['issues'], contains(contains('missing semanticLabel')));
      expect(result['recommendations'], contains(contains('touch target')));
    });

    test('recommends a semantic label for other interactive components', () {
      final result = _analyze('badge', {'onTap': 'open'});

      expect(result['issues'], isEmpty);
      expect(result['recommendations'], contains(contains('semantic labels')));
    });
  });
}

Map<String, dynamic> _validate(
  String component, [
  Map<String, dynamic>? properties,
]) => _decode(
  ComponentValidator.validateComponent({
    'component_name': component,
    if (properties != null) 'properties': properties,
  }),
);

Map<String, dynamic> _analyze(
  String component,
  Map<String, dynamic> properties,
) => _decode(
  ComponentValidator.analyzeAccessibility({
    'component_name': component,
    'properties': properties,
  }),
);

Map<String, dynamic> _decode(Map<String, dynamic> response) {
  final content = response['content'] as List<dynamic>;
  final message = content.single as Map<String, dynamic>;
  expect(message['type'], 'text');
  return jsonDecode(message['text'] as String) as Map<String, dynamic>;
}
