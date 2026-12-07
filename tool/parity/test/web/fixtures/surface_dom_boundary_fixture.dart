import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/internal/surface_dom_owner.dart';

/// Shared normal server/client fixture construction; not serialized test HTML.
class SurfaceDomBoundaryFixture {
  SurfaceDomBoundaryFixture({this.includeDedicatedId = true}) {
    normalLabel = const coui.Text('Normal Button');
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
      child: coui.StatefulBuilder(
        builder: (context, setter) {
          _setState = setter;
          return coui.Component.fragment([
            if (showOwner) owner,
            normalButton,
          ]);
        },
      ),
    );
  }

  // The current framework SSR serializer emits both ID channels as duplicate
  // attributes. Hydration uses only raw ID; client/update and VM controls keep
  // both-channel precedence coverage. No framework or public ID API is changed.
  final bool includeDedicatedId;

  Map<String, String> attributes = {
    'id': 'boundary-raw-id',
    'data-coui-surface-owner': 'caller-value',
    'type': 'button',
  };
  // Deliberately authored CoUI text inputs. These exact original objects are
  // retained across normal SSR/client mount and subsequent owner updates.
  final children = <coui.Component>[
    const coui.Text('Original first'),
    const coui.Component.element(
      tag: 'span',
      children: [coui.Text('Original last')],
    ),
  ];
  final events = <String, coui.EventCallback>{};
  late final coui.Text normalLabel;
  late final coui.Button normalButton;
  late final coui.Component app;
  late coui.Component owner;
  late coui.DomComponent base;
  late coui.StateSetter _setState;
  int clicks = 0;
  int normalClicks = 0;
  bool showOwner = true;

  coui.Component _owner() {
    events['click'] = (_) => clicks++;
    base =
        coui.Component.element(
              tag: 'button',
              id: includeDedicatedId ? 'boundary-dedicated-id' : null,
              attributes: attributes,
              events: events,
              children: children,
            )
            as coui.DomComponent;
    return ownSurfaceDomComponent(base);
  }

  void updateOwner() => _setState(() => owner = _owner());

  void hideOwner() => _setState(() => showOwner = false);

  void showNewOwner() => _setState(() {
    owner = _owner();
    showOwner = true;
  });
}
