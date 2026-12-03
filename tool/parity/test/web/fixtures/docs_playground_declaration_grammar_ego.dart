import 'dart:convert';
import 'dart:js_interop';

import 'docs_playground_declaration_grammar.dart';

@JS('__COUI_PLAYGROUND_DECLARATION_RESULTS__')
external set _results(JSString value);

void main() {
  final controls = [
    for (final control in docsPlaygroundDeclarationControls) control.run(),
  ];
  _results = jsonEncode({
    'kind': 'normal-playground-before-mount-declaration-controls-v1',
    'total': controls.length,
    'passed': controls.where((r) => r['passed'] == true).length,
    'failed': controls.where((r) => r['passed'] != true).length,
    'controls': controls,
    'mountOrPaintOrLiveOwnershipClaim': false,
  }).toJS;
}
