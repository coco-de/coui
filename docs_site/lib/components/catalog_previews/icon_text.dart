import 'package:coui_web/coui_web.dart' hide Document, Style, css;

import 'catalog_previews.dart';

/// 디자인의 아이콘 카드가 보이는 여덟 개 — 위 줄 · 아래 줄 네 개씩.
const List<IconName> _icons = [
  LucideIcons.search,
  LucideIcons.house,
  LucideIcons.user,
  LucideIcons.bell,
  LucideIcons.calendar,
  LucideIcons.file,
  LucideIcons.image,
  LucideIcons.paperclip,
];

/// IconText 섹션 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kIconTextCatalogPreviews = {
  'icon': (context) => div(
    classes: 'grid grid-cols-4',
    styles: Styles(
      raw: {
        'column-gap': 'var(--coui-space-20)',
        'row-gap': 'var(--coui-space-16)',
      },
    ),
    [
      for (final icon in _icons) Icon(icon, iconStyle: const CoreIconStyle(size: 24)),
    ],
  ),
  // 디자인의 글 상자는 무대 안쪽 여백보다 넓게(240) 놓인다.
  'text-block': (context) => catalogWide(
    div(styles: const Styles(raw: {'width': 'var(--coui-space-240)', 'flex': 'none'}), [
      // 디자인의 제목 · 본문 크기에 맞춰 각각 줄인다.
      div(styles: const Styles(raw: {'zoom': '0.72'}), const [
        TextBlock(text: '색은 의미에만', element: CoreTextBlockElement.h4),
      ]),
      div(styles: const Styles(raw: {'zoom': '0.87', 'padding-top': 'var(--coui-space-8)'}), [
        TextBlock(
          text: '상태와 분류를 알릴 때만 색을 씁니다. 나머지는 무채색으로 정리해 내용이 먼저 보이게 합니다.',
          presets: [TextBlock.muted(context)],
        ),
      ]),
    ]),
  ),
  'link': (context) => div(
    classes: 'flex flex-col items-center gap-${CoreSpace.scale.space12}',
    styles: const Styles(raw: {'zoom': '0.87'}),
    [
      Link(href: '#', underline: true, child: const Text('자세히 알아보기')),
      Link(
        href: '#',
        variant: CoreLinkVariant.muted,
        child: const Text('GitHub에서 보기'),
      ),
    ],
  ),
  'definition-list': (context) => div(
    styles: Styles(raw: {'width': '200px'}),
    [
      const DefinitionList(
        layout: CoreDefinitionLayout.columns,
        definitionListStyle: CoreDefinitionListStyle(termWidth: 78),
        items: [
          CoreDefinitionEntry(term: '버전', description: '2.4.0'),
          CoreDefinitionEntry(term: '라이선스', description: 'MIT'),
          CoreDefinitionEntry(term: '플랫폼', description: 'Flutter, Web'),
        ],
      ),
    ],
  ),
};
