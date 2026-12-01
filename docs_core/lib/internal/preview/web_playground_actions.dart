import 'package:coui_web/coui_web.dart';

/// Lets an interactive preview publish its selection to the surrounding Playground.
class WebPlaygroundActions extends InheritedComponent {
  const WebPlaygroundActions({required this.setProps, required super.child, super.key});

  final void Function(Map<String, String>) setProps;

  static WebPlaygroundActions? maybeOf(BuildContext context) =>
      context.dependOnInheritedComponentOfExactType<WebPlaygroundActions>();

  @override
  bool updateShouldNotify(WebPlaygroundActions oldComponent) => setProps != oldComponent.setProps;
}
