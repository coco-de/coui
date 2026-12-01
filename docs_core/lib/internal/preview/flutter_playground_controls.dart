import 'package:coui_flutter/coui_flutter.dart';

/// Lets an interactive preview update the host's controls and Dart snippet.
class FlutterPlaygroundControls extends InheritedWidget {
  const FlutterPlaygroundControls({required this.onChanged, required super.child, super.key});

  final ValueChanged<Map<String, String>> onChanged;

  static void publish(BuildContext context, Map<String, String> props) =>
      context.getInheritedWidgetOfExactType<FlutterPlaygroundControls>()?.onChanged(props);

  @override
  bool updateShouldNotify(FlutterPlaygroundControls oldWidget) => onChanged != oldWidget.onChanged;
}
