/// WindowPanel 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="window-panel/...">` 가
/// 읽는다. 같은 이름의 Flutter 파일(`window_panel_flutter.dart`)과 컴포넌트 ·
/// 속성 · 장면 이름이 같아야 한다.
///
/// 패널의 루트는 `div` 라 가운데 정렬 무대에서는 내용만큼 줄어든다. 그래서
/// 모든 장면은 폭을 정한 상자 안에 두고, 좁은 화면에서는 상자가 줄어든다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import 'window_panel_page.dart' as page;

/// 속성 → Component.
WebPropPreviewBuilder? get propPreview => _windowPanel;

/// 장면 이름(`window-panel/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'window-panel/anatomy': () => WindowPanel(
    css: Styles(
      raw: {
        'width': pinnedLengthCss(page.compactWidth),
        'max-width': '100%',
        'height': pinnedLengthCss(page.anatomyHeight),
      },
    ),
    title: span(attributes: const {'data-docs-part': 'title'}, [const Text(page.title)]),
    actions: _saveButton(attributes: const {'data-docs-part': 'actions'}),
    minimizable: true,
    maximizable: true,
    onMinimize: _noop,
    onMaximize: _noop,
    onClose: _noop,
    child: const Text(page.anatomyBody),
  ),
  'window-panel/states': () => _column([
    _controlsPanel(title: page.openTitle, body: page.openBody),
    _controlsPanel(title: page.minimizedTitle, body: page.minimizedBody, minimized: true),
    _controlsPanel(title: page.disabledTitle, body: page.disabledBody, wired: false),
  ]),
  'window-panel/fixed-height': () => _column([
    WindowPanel(
      title: const Text(page.naturalTitle),
      onClose: _noop,
      child: _lines(page.naturalLines),
    ),
    div(
      styles: Styles(raw: {'height': pinnedLengthCss(page.fixedHeight)}),
      [
        WindowPanel(
          css: const Styles(raw: {'height': '100%'}),
          title: const Text(page.scrollTitle),
          onClose: _noop,
          child: _lines(page.scrollLines),
        ),
      ],
    ),
  ]),
  'window-panel/do-callbacks': () => _box(
    WindowPanel(
      title: const Text(page.settingsTitle),
      onClose: _noop,
      child: const Text(page.doCallbackBody),
    ),
  ),
  'window-panel/dont-no-callbacks': () => _box(
    _controlsPanel(title: page.settingsTitle, body: page.dontCallbackBody, wired: false),
  ),
  'window-panel/do-close-style': () => _box(
    _controlsPanel(title: page.settingsTitle, body: page.closeStyleBody, style: page.closeAccentStyle),
  ),
  'window-panel/dont-control-style': () => _box(
    _controlsPanel(title: page.settingsTitle, body: page.controlStyleBody, style: page.controlAccentStyle),
  ),
};

/// 플레이그라운드. 최소화 상태를 다시 잡아야 하는 조합이면 새로 만든다.
Component _windowPanel(Map<String, String> props, String? label) =>
    _Playground(key: ValueKey(page.playgroundStateKey(props)), props: props);

class _Playground extends StatefulComponent {
  const _Playground({required this.props, super.key});

  final Map<String, String> props;

  @override
  State<_Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<_Playground> {
  /// 패널은 상태를 갖지 않는다. 최소화 여부는 미리보기가 가진다.
  late bool _minimized = page.playgroundMinimized(component.props);

  void _toggleMinimized() => setState(() => _minimized = !_minimized);

  @override
  Component build(BuildContext context) {
    final props = component.props;
    final fixed = page.playgroundFixedHeight(props);
    final callbacks = page.playgroundCallbacks(props);
    return div(
      styles: Styles(
        raw: {
          'width': pinnedLengthCss(page.panelWidth),
          'max-width': '100%',
          if (fixed) 'height': pinnedLengthCss(page.fixedHeight),
        },
      ),
      [
        WindowPanel(
          css: fixed ? const Styles(raw: {'height': '100%'}) : null,
          title: const Text(page.title),
          actions: page.playgroundActions(props) ? _saveButton() : null,
          closable: page.playgroundClosable(props),
          minimizable: page.playgroundMinimizable(props),
          maximizable: page.playgroundMaximizable(props),
          isMinimized: _minimized,
          onMinimize: callbacks ? _toggleMinimized : null,
          onMaximize: callbacks ? _noop : null,
          onClose: callbacks ? _noop : null,
          child: const Text(page.body),
        ),
      ],
    );
  }
}

/// 컨트롤 버튼 셋을 모두 보이는 패널. [wired] 가 아니면 콜백을 비운다.
Component _controlsPanel({
  required String title,
  required String body,
  bool minimized = false,
  bool wired = true,
  CoreWindowPanelStyle? style,
}) => WindowPanel(
  title: Text(title),
  minimizable: true,
  maximizable: true,
  isMinimized: minimized,
  onMinimize: wired ? _noop : null,
  onMaximize: wired ? _noop : null,
  onClose: wired ? _noop : null,
  windowPanelStyle: style,
  child: Text(body),
);

/// 패널 여러 개를 위아래로 놓는다.
Component _column(List<Component> children) => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'gap': spaceCss(CoreSpace.space16),
      'width': pinnedLengthCss(page.panelWidth),
      'max-width': '100%',
    },
  ),
  children,
);

/// 카드 안에 놓는 폭을 정한 상자.
Component _box(Component child) => div(
  styles: Styles(raw: {'width': pinnedLengthCss(page.compactWidth), 'max-width': '100%'}),
  [child],
);

/// 본문에 놓는 여러 줄.
Component _lines(List<String> lines) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': spaceCss(CoreSpace.space8)}),
  [for (final line in lines) Text(line)],
);

Component _saveButton({Map<String, String>? attributes}) => Button(
  variant: CoreButtonVariant.ghost,
  size: CoreComponentSize.xs,
  onPressed: _noop,
  attributes: attributes,
  child: const Text(page.saveLabel),
);

/// 버튼을 켜진 모습으로 그리기 위한 빈 콜백.
void _noop() {}
