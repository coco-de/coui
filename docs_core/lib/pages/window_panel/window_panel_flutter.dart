/// WindowPanel 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 플레이그라운드가, 장면은 `<Preview demo="window-panel/...">` 가
/// 읽는다. 같은 이름의 Web 파일(`window_panel_web.dart`)과 컴포넌트 · 속성 ·
/// 장면 이름이 같아야 한다.
///
/// 모든 패널은 폭을 정한 `SizedBox` 안에 둔다. 타이틀 바가 남는 폭을 제목에
/// 나눠 주고 패널이 안에서 `LayoutBuilder` 를 쓰므로, 카드가 내용의 폭을 잴 때
/// 패널 안쪽까지 묻지 않아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import 'window_panel_page.dart' as page;

/// 속성 → Widget.
FlutterPropPreviewBuilder? get propPreview => _windowPanel;

/// 장면 이름(`window-panel/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'window-panel/anatomy': () => SizedBox(
    width: page.compactWidth,
    height: page.anatomyHeight,
    child: WindowPanel(
      title: const Text(page.title),
      actions: _saveButton(),
      minimizable: true,
      maximizable: true,
      onMinimize: _noop,
      onMaximize: _noop,
      onClose: _noop,
      child: _body(page.anatomyBody),
    ),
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
    SizedBox(
      height: page.fixedHeight,
      child: WindowPanel(
        title: const Text(page.scrollTitle),
        onClose: _noop,
        child: _lines(page.scrollLines),
      ),
    ),
  ]),
  'window-panel/do-callbacks': () => _box(
    WindowPanel(
      title: const Text(page.settingsTitle),
      onClose: _noop,
      child: _body(page.doCallbackBody),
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
Widget _windowPanel(Map<String, String> props, String? label) =>
    _Playground(key: ValueKey(page.playgroundStateKey(props)), props: props);

class _Playground extends StatefulWidget {
  const _Playground({required this.props, super.key});

  final Map<String, String> props;

  @override
  State<_Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<_Playground> {
  /// 패널은 상태를 갖지 않는다. 최소화 여부는 미리보기가 가진다.
  late bool _minimized = page.playgroundMinimized(widget.props);

  void _toggleMinimized() => setState(() => _minimized = !_minimized);

  @override
  Widget build(BuildContext context) {
    final props = widget.props;
    final callbacks = page.playgroundCallbacks(props);
    return SizedBox(
      width: page.panelWidth,
      height: page.playgroundFixedHeight(props) ? page.fixedHeight : null,
      child: WindowPanel(
        title: const Text(page.title),
        actions: page.playgroundActions(props) ? _saveButton() : null,
        closable: page.playgroundClosable(props),
        minimizable: page.playgroundMinimizable(props),
        maximizable: page.playgroundMaximizable(props),
        isMinimized: _minimized,
        onMinimize: callbacks ? _toggleMinimized : null,
        onMaximize: callbacks ? _noop : null,
        onClose: callbacks ? _noop : null,
        child: _body(page.body),
      ),
    );
  }
}

/// 컨트롤 버튼 셋을 모두 보이는 패널. [wired] 가 아니면 콜백을 비운다.
Widget _controlsPanel({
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
  child: _body(body),
);

/// 패널 여러 개를 위아래로 놓는다.
Widget _column(List<Widget> children) => SizedBox(
  width: page.panelWidth,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: CoreSpace.space16,
    children: children,
  ),
);

/// 카드 안에 놓는 폭을 정한 상자.
Widget _box(Widget child) => SizedBox(width: page.compactWidth, child: child);

/// 본문의 글자 — 왼쪽 위에 놓는다.
Widget _body(String text) => Align(alignment: Alignment.topLeft, child: Text(text));

/// 본문에 놓는 여러 줄.
Widget _lines(List<String> lines) => Align(
  alignment: Alignment.topLeft,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: CoreSpace.space8,
    children: [for (final line in lines) Text(line)],
  ),
);

Widget _saveButton() => Button(
  variant: CoreButtonVariant.ghost,
  size: CoreComponentSize.xs,
  onPressed: () {},
  child: const Text(page.saveLabel),
);

/// 버튼을 켜진 모습으로 그리기 위한 빈 콜백.
void _noop() {}
