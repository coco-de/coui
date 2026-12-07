import 'dart:convert';
import 'dart:js_interop';

import 'docs_frame_context_runtime_controls.dart';

@JS('__COUI_DOCS_FRAME_CONTEXT_RUNTIME_CONTROLS__')
external set _command(JSFunction value);

void main() {
  // Keep the real compact fragment grammar; choose the case before its sole
  // runtimeCaptureApp/runApp mount, so early-readiness timing stays testable.
  final config = (jsonDecode(Uri.decodeComponent(Uri.base.fragment)) as Map)
      .cast<String, Object?>();
  final fixture = DocsFrameContextRuntimeFixture(config);
  _command = ((JSString command) => _run(fixture, command.toDart).toJS).toJS;
}

Future<JSString> _run(
  DocsFrameContextRuntimeFixture fixture,
  String command,
) async {
  try {
    return jsonEncode({'passed': true, ...await fixture.run(command)}).toJS;
  } on Object catch (error) {
    // Setup/timeout/unexpected guard errors never earn negative-control credit.
    return jsonEncode({
      'passed': false,
      'error': '$error',
      'retainedRawPackets': fixture.retainedRawPackets,
      'normalSelectionFactoryCalls': ?fixture.normalFactoryCalls,
    }).toJS;
  }
}
