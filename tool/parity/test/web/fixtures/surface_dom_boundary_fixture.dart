import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/internal/surface_dom_owner.dart';
import 'package:jaspr/jaspr.dart';

/// Shared normal server/client fixture construction; not serialized test HTML.
class SurfaceDomBoundaryFixture {
  SurfaceDomBoundaryFixture() {
    normalLabel = coui.Text('Normal Button');
    normalButton = coui.Button(
      id: 'boundary-normal-button',
      child: normalLabel,
      onPressed: () => normalClicks++,
    );
    owner = _owner();
    app = coui.CoUIWeb(
      theme: coui.ThemeData.light,
      darkTheme: coui.ThemeData.dark,
      themeMode: coui.CoreThemeMode.light,
      child: StatefulBuilder(
        builder: (context, setter) {
          _setState = setter;
          return Component.fragment([
            if (showOwner) owner,
            normalButton,
          ]);
        },
      ),
    );
  }

  Map<String, String> attributes = {
    'id': 'boundary-raw-id',
    'data-coui-surface-owner': 'caller-value',
    'type': 'button',
  };
  final children = <Component>[
    const Component.text('Original first'),
    const Component.element(
      tag: 'span',
      children: [Component.text('Original last')],
    ),
  ];
  final events = <String, EventCallback>{};
  late final coui.Text normalLabel;
  late final coui.Button normalButton;
  late final Component app;
  late Component owner;
  late DomComponent base;
  StateSetter? _setState;
  int clicks = 0;
  int normalClicks = 0;
  bool showOwner = true;

  Component _owner() {
    events['click'] = (_) => clicks++;
    base = Component.element(
      tag: 'button',
      id: 'boundary-dedicated-id',
      attributes: attributes,
      events: events,
      children: children,
    ) as DomComponent;
    return ownSurfaceDomComponent(base);
  }

  void updateOwner() => _setState!(() => owner = _owner());

  void hideOwner() => _setState!(() => showOwner = false);

  void showNewOwner() => _setState!(() {
    owner = _owner();
    showOwner = true;
  });
}
