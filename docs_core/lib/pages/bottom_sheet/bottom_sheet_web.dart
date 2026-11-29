/// BottomSheet 페이지의 미리보기 — Jaspr Web.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="bottom-sheet/...">` 가 읽는다. 같은 이름의 Flutter 파일(`bottom_sheet_flutter.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_web/coui_web.dart';

import '../../previews/props/web_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'bottom_sheet_page.dart' as page;

/// 막의 진하기.
const double _scrimOpacity = 0.4;

/// 속성 → Component. 그림 아래의 버튼이 같은 속성의 시트를 올린다.
WebPropPreviewBuilder? get propPreview => _opener;

Component _opener(Map<String, String> props, String? label) => _SheetOpener(props: props, label: label);

/// 장면 이름(`bottom-sheet/<장면>`) → 장면.
final Map<String, Component Function()> demos = {
  'bottom-sheet/anatomy': () => _anatomySized(
    _sheet(
      const {'description': 'true', 'footer': 'true', 'close': 'true', 'divider': 'true'},
      null,
      wrap: _part,
    ),
  ),
  'bottom-sheet/related-bottom-action-bar': () => div(
    styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(CoreSpace.space192)})'}),
    [
      BottomActionBar(
        primaryAction: Button(onPressed: () {}, child: Text(page.bottomSheetDemoApply)),
      ),
    ],
  ),
  'bottom-sheet/related-option-list': () => div(
    styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(CoreSpace.space192)})'}),
    [_options()],
  ),
};

/// 시트 한 장. [wrap] 은 구조 그림이 부분을 찾을 수 있게 슬롯을 감싼다.
BottomSheet _sheet(
  Map<String, String> props,
  String? label, {
  void Function()? onClose,
  bool forceClose = false,
  Component Function(String name, Component child)? wrap,
}) {
  Component part(String name, Component child) => wrap == null ? child : wrap(name, child);
  final close = onClose ?? () {};

  return BottomSheet(
    title: part('title', Text(label ?? page.bottomSheetDemoTitle)),
    description: previewFlag(props, 'description') ? part('description', Text(page.bottomSheetDemoDescription)) : null,
    showCloseButton: forceClose || previewFlag(props, 'close'),
    showDivider: previewFlag(props, 'divider'),
    onClose: close,
    content: part('content', _options()),
    footer: previewFlag(props, 'footer')
        ? part(
            'footer',
            BottomActionBar(
              primaryAction: Button(
                size: CoreComponentSize.xl,
                onPressed: close,
                child: Text(page.bottomSheetDemoApply),
              ),
            ),
          )
        : null,
  );
}

Component _options() => OptionList(
  children: [
    for (final (index, option) in page.bottomSheetDemoOptions.indexed)
      OptionItem(label: Text(option), selected: index == 0, onPressed: () {}),
  ],
);

/// 장면의 폭을 정한 상자.
Component _sized(Component child) => div(
  styles: Styles(raw: {'width': 'min(100%, ${pinnedLengthCss(page.bottomSheetDemoWidth)})'}),
  [child],
);

/// 구조 그림이 부분을 찾는 표시.
Component _part(String name, Component child) => div(attributes: {'data-docs-part': name}, [child]);

/// 구조 그림의 상자. 구조 그림 영역은 자식 폭에 맞춰 줄어들어 퍼센트 폭이
/// 내용 폭이 되므로, 화면 폭을 기준으로 정한다.
Component _anatomySized(Component child) => div(
  styles: Styles(
    raw: {
      'width':
          'min(${pinnedLengthCss(page.bottomSheetDemoWidth)}, calc(100vw - ${pinnedLengthCss(CoreSpace.space128)}))',
    },
  ),
  [child],
);

/// 시트 그림과 여는 버튼.
class _SheetOpener extends StatelessComponent {
  const _SheetOpener({required this.props, required this.label});

  final Map<String, String> props;
  final String? label;

  @override
  Component build(BuildContext context) => div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'align-items': 'center',
        'gap': spaceCss(CoreSpace.space16),
        'width': '100%',
      },
    ),
    [
      _sized(_sheet(props, label)),
      Button(
        variant: CoreButtonVariant.outline,
        onPressed: () => _raise(context),
        child: Text(page.bottomSheetDemoOpener),
      ),
    ],
  );

  // 웹의 openDrawer 는 Drawer 만 받으므로, 어두운 막과 함께 오버레이 호스트에 올린다.
  // 열린 시트에는 늘 닫기 버튼을 둔다. 하단 바를 끈 상태에서도 키보드로 닫을 수 있게 한다.
  void _raise(BuildContext context) {
    final controller = OverlayPortal.maybeOf(context)?.controller;
    if (controller == null) return;
    late final int token;
    void close() => controller.unmount(token);
    token = controller.mount(
      layer: CoreOverlayLayer.dialog,
      modal: true,
      panel: div(
        classes: 'fixed inset-0 z-${CoreZIndex.scale.z50} flex flex-col justify-end',
        [
          div(
            styles: Styles(
              raw: {
                'position': 'absolute',
                'inset': '0',
                'background-color': const CoreColor.token(CoreColors.scrim).scaleAlpha(_scrimOpacity).toValue(),
              },
            ),
            events: {'click': (_) => close()},
            [],
          ),
          div(
            attributes: {'role': 'dialog', 'aria-label': label ?? page.bottomSheetDemoTitle},
            classes: 'relative',
            [_sheet(props, label, onClose: close, forceClose: true)],
          ),
        ],
      ),
    );
  }
}
