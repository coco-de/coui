import 'package:coui_web/coui_web.dart' hide Document, Style, css;

import 'catalog_previews.dart';

/// Control 섹션 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kControlCatalogPreviews = {
  'command': (context) => const _CommandPreview(),
  'theme-controller': (context) => const _ThemeControllerPreview(),
  'filter': (context) => const _FilterPreview(),
  'toggle-group': (context) => const _ToggleGroupPreview(),
};

/// 명령 검색 — 검색칸 · "제안" 묶음 · 첫 항목이 고른 모양. 푸터는 없다.
class _CommandPreview extends StatelessComponent {
  const _CommandPreview();

  @override
  Component build(BuildContext context) {
    return Command(
      autofocus: false,
      showFooter: false,
      size: .sm,
      placeholder: '명령 검색',
      css: const Styles(raw: {'width': '360px'}),
      groups: const [
        CoreCommandGroup(
          heading: '제안',
          items: [
            CoreCommandItem(value: 'calendar', label: '캘린더', icon: Icon(LucideIcons.calendar)),
            CoreCommandItem(value: 'emoji', label: '이모지 검색', icon: Icon(LucideIcons.smile)),
            CoreCommandItem(value: 'calculator', label: '계산기', icon: Icon(LucideIcons.calculator)),
          ],
        ),
      ],
    );
  }
}

/// 테마 선택 — 위: 선택 테마가 입혀진 자리표시 카드(연출), 아래: 모노를 고른 스와치 넷과 커서(연출).
class _ThemeControllerPreview extends StatelessComponent {
  const _ThemeControllerPreview();

  static const _themes = [
    CoreThemeOption(
      name: '모노',
      primaryColor: CoreColor.fromRGB(39, 39, 42),
      secondaryColor: CoreColor.fromRGB(161, 161, 170),
    ),
    CoreThemeOption(
      name: '오션',
      primaryColor: CoreColor.fromRGB(2, 132, 199),
      secondaryColor: CoreColor.fromRGB(30, 58, 138),
    ),
    CoreThemeOption(
      name: '포레스트',
      primaryColor: CoreColor.fromRGB(22, 163, 74),
      secondaryColor: CoreColor.fromRGB(20, 83, 45),
    ),
    CoreThemeOption(
      name: '선셋',
      primaryColor: CoreColor.fromRGB(249, 115, 22),
      secondaryColor: CoreColor.fromRGB(190, 24, 93),
    ),
  ];

  /// 연출 — 가리키는 커서. 흰 테두리를 두른 검은 화살표.
  static const _cursor =
      '<svg width="22" height="22" viewBox="0 0 24 24" fill="rgb(var(--coui-on-surface))" '
      'stroke="rgb(var(--coui-surface))" stroke-width="1.5" stroke-linejoin="round" aria-hidden="true">'
      '<path d="M5 3l14 8-6 2-2 6z"/></svg>';

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col items-center gap-space12',
      [
        // 연출: 선택 테마가 입혀진 카드 — 원 · 두 글줄 · 선택 테마 색 알약.
        div(
          classes: 'flex items-center gap-space10 p-space10 rounded-radius12 border border-outline-subtle bg-surface',
          styles: const Styles(raw: {'width': '182px'}),
          [
            Skeleton.circle(size: '30px'),
            div(
              classes: 'flex flex-col gap-space6',
              styles: const Styles(raw: {'flex': '1', 'min-width': '0'}),
              [
                Skeleton(width: '78px', height: '9px'),
                Skeleton(width: '52px', height: '7px'),
              ],
            ),
            div(
              classes: 'bg-primary',
              styles: const Styles(raw: {'width': '39px', 'height': '22px', 'border-radius': '11px'}),
              [],
            ),
          ],
        ),
        div(
          styles: const Styles(raw: {'position': 'relative', 'width': 'max-content'}),
          [
            ThemeController(
              selectedTheme: '모노',
              onThemeChanged: (_) {},
              themes: _themes,
              themeControllerStyle: const CoreThemeControllerStyle(
                buttonSize: CoreSize.size32,
                previewSize: CoreSize.size24,
              ),
            ),
            // 연출: 첫 스와치 위의 커서.
            div(
              styles: const Styles(
                raw: {'position': 'absolute', 'left': '28px', 'top': '21px', 'pointer-events': 'none'},
              ),
              [RawText(_cursor)],
            ),
          ],
        ),
      ],
    );
  }
}

/// 분절 필터 — 전체(고름) · 진행 중 · 완료와 초기화 버튼.
class _FilterPreview extends StatelessComponent {
  const _FilterPreview();

  @override
  Component build(BuildContext context) {
    return Filter<String>(
      groupValue: 'all',
      size: .sm,
      onValueChanged: (_) {},
      onReset: () {},
      showResetButton: true,
      items: const [
        CoreFilterItem(value: 'all', label: '전체'),
        CoreFilterItem(value: 'active', label: '진행 중'),
        CoreFilterItem(value: 'done', label: '완료'),
      ],
    );
  }
}

/// 묶음 토글 — 왼쪽(고름) · 가운데 · 오른쪽, 아래에 정렬이 바뀌는 글줄(연출).
class _ToggleGroupPreview extends StatelessComponent {
  const _ToggleGroupPreview();

  @override
  Component build(BuildContext context) {
    return div(
      classes: 'flex flex-col gap-space16',
      styles: const Styles(raw: {'width': '170px'}),
      [
        div(
          classes: 'flex justify-center',
          [
            ToggleGroup<String>(
              value: 'left',
              size: .sm,
              onChanged: (_) {},
              items: const [
                CoreToggleGroupItem(value: 'left', label: '왼쪽'),
                CoreToggleGroupItem(value: 'center', label: '가운데'),
                CoreToggleGroupItem(value: 'right', label: '오른쪽'),
              ],
            ),
          ],
        ),
        // 연출: 왼쪽 정렬된 세 글줄.
        LoadingRegion(
          child: div(
            classes: 'flex flex-col gap-space8',
            [
              Skeleton(width: '170px', height: '8px'),
              Skeleton(width: '104px', height: '8px'),
              Skeleton(width: '138px', height: '8px'),
            ],
          ),
        ),
      ],
    );
  }
}
