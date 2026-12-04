#!/usr/bin/env dart

/// Explicit native Ego capture; uses an existing agent-owned space and page.
library;

import 'src/cli/ego_capture_driver.dart';

Future<void> main(List<String> args) => runEgoCapture(args);
