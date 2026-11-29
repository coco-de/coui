/// BottomSheet 페이지의 미리보기 — Flutter.
///
/// 속성 빌더는 `<Preview props>` · 플레이그라운드가, 장면은
/// `<Preview demo="bottom-sheet/...">` 가 읽는다. 같은 이름의 Web 파일(`bottom_sheet_web.dart`)과
/// 컴포넌트 · 속성 · 장면 이름이 같아야 한다.
library;

import 'package:coui_flutter/coui_flutter.dart';

import '../../previews/props/flutter_prop_previews.dart';
import '../../shared/preview_props.dart';
import 'bottom_sheet_page.dart' as page;

/// 속성 → Widget. 그림 아래의 버튼이 같은 속성의 시트를 올린다.
FlutterPropPreviewBuilder? get propPreview =>
    (props, label) => _SheetOpener(props: props, label: label);

/// 장면 이름(`bottom-sheet/<장면>`) → 장면.
final Map<String, Widget Function()> demos = {
  'bottom-sheet/anatomy': () => _sized(
    _sheet(const {'description': 'true', 'footer': 'true', 'close': 'true', 'divider': 'true'}, null),
  ),
  'bottom-sheet/related-bottom-action-bar': () => SizedBox(
    width: 200,
    child: BottomActionBar(
      primaryAction: Button(onPressed: () {}, child: const Text(page.bottomSheetDemoApply)),
    ),
  ),
  'bottom-sheet/related-option-list': () => SizedBox(width: 200, child: _options()),
};

Widget _sheet(Map<String, String> props, String? label, {VoidCallback? onClose, bool raised = false}) {
  final close = onClose ?? () {};

  return BottomSheet(
    title: Text(label ?? page.bottomSheetDemoTitle),
    description: previewFlag(props, 'description') ? const Text(page.bottomSheetDemoDescription) : null,
    showCloseButton: raised || previewFlag(props, 'close'),
    showDivider: previewFlag(props, 'divider'),
    onClose: close,
    // 화면 바닥까지 올린 시트에 하단 바가 없으면, 내용이 안전 영역을 직접 챙긴다.
    content: raised && !previewFlag(props, 'footer') ? SafeArea(top: false, child: _options()) : _options(),
    footer: previewFlag(props, 'footer')
        ? BottomActionBar(
            primaryAction: Button(
              size: CoreComponentSize.xl,
              onPressed: close,
              child: const Text(page.bottomSheetDemoApply),
            ),
          )
        : null,
  );
}

Widget _options() => OptionList(
  children: [
    for (final (index, option) in page.bottomSheetDemoOptions.indexed)
      OptionItem(label: Text(option), selected: index == 0, onPressed: () {}),
  ],
);

/// 장면의 폭을 정한 상자.
Widget _sized(Widget child) => SizedBox(width: page.bottomSheetDemoWidth, child: child);

/// 시트 그림과 여는 버튼.
class _SheetOpener extends StatelessWidget {
  const _SheetOpener({required this.props, required this.label});

  final Map<String, String> props;
  final String? label;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: CoreSpace.space16,
    children: [
      _sized(_sheet(props, label)),
      Button(
        variant: CoreButtonVariant.outline,
        onPressed: () => _raise(context),
        child: const Text(page.bottomSheetDemoOpener),
      ),
    ],
  );

  // 열린 시트에는 늘 닫기 버튼을 둔다. 하단 바를 끈 상태에서도 키보드로 닫을 수 있게 한다.
  void _raise(BuildContext context) {
    openDrawer<void>(
      context: context,
      side: CoreDrawerSide.bottom,
      fillSafeArea: true,
      builder: (sheetContext) => _sheet(props, label, onClose: () => closeDrawer<void>(sheetContext), raised: true),
    );
  }
}
