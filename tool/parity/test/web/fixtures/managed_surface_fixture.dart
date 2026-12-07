import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/internal/surface_dom_owner.dart';
import 'package:coui_web/src/util/web_constants.dart';
import 'package:jaspr/dom.dart' show RawText, Styles;
import 'package:jaspr/jaspr.dart'
    show Component, DomComponent, Element, StateSetter, StatefulBuilder;

const kManagedSurfaceHarnessId = 'managed-surface-harness';

/// Actual shared server/client construction, not prebuilt HTML or receipts.
/// One original library Button/Text plus a separately labeled mutable DOM seat.
class ManagedSurfaceFixture {
  ManagedSurfaceFixture() {
    textConstructors++;
    label = const coui.Text('Managed normal Button');
    buttonConstructors++;
    button = coui.Button(
      child: label,
      role: coui.CoreSurfaceRole.functional,
      expanded: true,
      css: Styles(raw: buttonStyles),
      attributes: const {'data-coui-surface-owner': 'caller-value'},
      onPressed: () => buttonClicks++,
    );
    directOwner = _newDirectOwner();
    app = StatefulBuilder(
      builder: (context, setter) {
        _setState = setter;
        if (!_appVisible) {
          return const Component.fragment([]);
        }
        return coui.SurfaceStyleScope(
          surfaceStyle: style,
          child: coui.CoUIWeb(
            theme: coui.ThemeData.light,
            darkTheme: coui.ThemeData.dark,
            themeMode: coui.CoreThemeMode.light,
            child: Component.fragment([
              Component.element(
                tag: 'div',
                styles: Styles(raw: {'width': parentWidth}),
                children: [button],
              ),
              directOwner,
            ]),
          ),
        );
      },
    );
  }

  final Map<String, String> buttonStyles = {'outline-offset': '0px'};
  // Button's real componentAttributes is a copied unmodifiable map. This
  // separate normal DOM seat supplies the genuine live mutable input case.
  // Dedicated id/styles are absent, preserving valid single-channel SSR.
  final Map<String, String> directAttributes = {
    'style': 'outline-offset: 0px',
    'data-coui-surface-owner': 'caller-value',
    'type': 'button',
  };
  // Fixed trusted plain content for this intentional primitive DOM seat.
  // The original library Button above retains its one real CoUI Text label.
  final List<Component> directChildren = const [
    RawText('Mutable authored normal DOM seat'),
  ];
  late final coui.Text label;
  late final coui.Button button;
  late final Component app;
  late Component directOwner;
  late DomComponent directBase;
  late StateSetter _setState;
  bool _appVisible = true;
  coui.CoreSurfaceStyleId style = coui.CoreSurfaceStyleId.liquidGlass;
  String parentWidth = '240px';
  int textConstructors = 0;
  int buttonConstructors = 0;
  int directDeclarations = 0;
  int buttonClicks = 0;
  int directClicks = 0;

  Component _newDirectOwner() {
    directDeclarations++;
    directBase =
        Component.element(
              tag: 'button',
              classes:
                  '$kWebSurfaceMarker $kWebSurfaceRoleFunctional'
                  ' coui-material-${style.name}',
              attributes: directAttributes,
              events: {'click': (_) => directClicks++},
              children: directChildren,
            )
            as DomComponent;
    return ownSurfaceDomComponent(directBase);
  }

  void rebuildDirect() => _setState(() => directOwner = _newDirectOwner());

  /// Normal public invalidation in the actual StatefulBuilder event update.
  /// The original Button object is retained; its normal build runs normally.
  void rebuildButton(Element originalButtonElement) =>
      _setState(originalButtonElement.markNeedsBuild);

  void resizeParent() => _setState(() => parentWidth = '320px');

  /// Removes the app through the existing mounted normal parent renderer.
  void removeApp() => _setState(() => _appVisible = false);

  void changeStyle(coui.CoreSurfaceStyleId next) {
    coui.SurfaceStyleScope.setSurfaceStyle(next);
    _setState(() {
      style = next;
      directOwner = _newDirectOwner();
    });
  }
}
