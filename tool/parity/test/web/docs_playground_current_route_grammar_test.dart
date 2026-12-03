@TestOn('browser')
library;

import 'package:test/test.dart';

import 'fixtures/docs_playground_declaration_grammar.dart';

void main() {
  for (final control in docsPlaygroundDeclarationControls) {
    test(control.name, () {
      final result = control.run();
      expect(result['passed'], true, reason: '$result');
    });
  }
}
