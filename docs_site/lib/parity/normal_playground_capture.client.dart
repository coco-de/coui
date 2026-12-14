/// The same normal Flutter/plugin bootstrap, with generated peer options.
library;

import 'package:file_drop/file_drop.dart';
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:jaspr/client.dart';

import 'normal_playground_capture.client.options.dart';
import 'normal_playground_test_controls_client.dart';

void main() {
  Jaspr.initializeApp(options: defaultClientOptions);
  WidgetsFlutterBinding.ensureInitialized();
  DesktopDrop.instance.init();
  final binding = runApp(const ClientApp());
  if (const bool.fromEnvironment(
    'COUI_NORMAL_PLAYGROUND_TEST_CONTROLS',
    defaultValue: false,
  )) {
    installNormalPlaygroundTestControls(binding);
  }
}
