/// The same normal Flutter/plugin bootstrap, with generated peer options.
library;

import 'package:file_drop/file_drop.dart';
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:jaspr/client.dart';

import 'normal_playground_capture.client.options.dart';

void main() {
  Jaspr.initializeApp(options: defaultClientOptions);
  WidgetsFlutterBinding.ensureInitialized();
  DesktopDrop.instance.init();
  runApp(const ClientApp());
}
