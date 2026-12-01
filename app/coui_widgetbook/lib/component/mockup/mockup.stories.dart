import 'package:docs_core/previews/examples/flutter/mockup/mockup_inspector_example.dart';
import 'package:flutter/widgets.dart' show Key;
import 'package:widgetbook/widgetbook.dart';

part 'mockup.stories.g.dart';

/// Measurement and layout inspection for Mockup.device and Mockup.foldable.
const kComponentMeta = ComponentMeta(name: 'Mockup', path: 'display');

/// The document preview and Widgetbook use the same interactive example.
const kMeta = Meta(MockupInspectorExample.new);

/// Compare the active window, system regions, and the Dart to reproduce it.
final $Inspector = _Story();
