import 'package:coui_web/coui_web.dart';

import 'catalog_previews.dart';

/// Display 섹션 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kDisplayCatalogPreviews = {
  'avatar': (context) => div(
    [
      Avatar(initials: 'A', size: CoreComponentSize.lg),
      Avatar(initials: 'B', size: CoreComponentSize.md),
      Avatar(initials: 'C', size: CoreComponentSize.sm),
    ],
    classes: 'flex items-center gap-${CoreSpace.scale.space8}',
  ),
  'badge': (context) => div(
    [
      // 디자인은 알림 버튼과 다음 라벨 사이를 개수 배지가 걸친 만큼 더 띄운다.
      div(
        [
          Indicator(
            // 루트의 inline-block 줄 상자가 배지 자리를 밀지 않게 한다.
            classes: 'flex',
            indicatorStyle: const CoreIndicatorStyle(
              offset: -CoreSpace.space8,
              ringWidth: 0,
            ),
            item: Badge(
              tone: CoreBadgeTone.destructive,
              variant: CoreBadgeVariant.filled,
              form: CoreBadgeForm.count,
              child: Text('3'),
            ),
            child: Button(
              enabled: true,
              variant: CoreButtonVariant.outline,
              shape: CoreButtonShape.square,
              child: const Icon(LucideIcons.bell),
            ),
          ),
        ],
        classes: 'pr-${CoreSpace.scale.space12}',
      ),
      Badge(child: Text('New')),
      Badge(
        tone: CoreBadgeTone.info,
        variant: CoreBadgeVariant.outlined,
        child: Text('Beta'),
      ),
    ],
    classes: 'flex items-center gap-${CoreSpace.scale.space8}',
  ),
  'tag': (context) => div(
    [
      Tag(color: CoreCategoryColor.purple, child: Text('디자인')),
      Tag(color: CoreCategoryColor.blue, child: Text('개발')),
      Tag(color: CoreCategoryColor.green, child: Text('운영')),
    ],
    classes: 'flex items-center gap-${CoreSpace.scale.space6}',
  ),
  'progress': (context) => div([
    Progress(
      value: 0.6,
      label: Text('업로드 중'),
      caption: Text('파일 3개 중 2개'),
    ),
  ], classes: 'w-full'),
  // 디자인의 달력은 무대 가운데에 있고 안쪽 여백보다 조금 위에서 시작한다.
  'calendar': (context) => div(
    [
      div(
        [
          Calendar.single(
            initialView: const CoreCalendarView(2026, 6),
            value: CoreSingleCalendarValue(DateTime(2026, 6, 23)),
          ),
        ],
        styles: const Styles(
          raw: {'margin-top': 'calc(-1 * var(--coui-space-8))'},
        ),
      ),
    ],
    classes: 'pl-${CoreSpace.scale.space28}',
  ),
  // 배너는 무대의 안쪽 여백보다 넓다 — 좁히면 '보기' 가 다음 줄로 내려간다.
  'banner': (context) => div([
    div(
      [
        Banner.info(
          message: Text('새 버전이 나왔어요'),
          description: Text('변경 사항을 확인해 보세요.'),
          action: Button(
            enabled: true,
            variant: CoreButtonVariant.plain,
            size: CoreComponentSize.sm,
            child: Text('보기'),
          ),
        ),
      ],
      styles: const Styles(
        raw: {'margin-inline': 'calc(-1 * var(--coui-space-20))'},
      ),
    ),
  ], classes: 'w-full'),
  'carousel': (context) => div([
    Carousel(
      variant: CoreCarouselVariant.banner,
      showNavigation: true,
      // 정적이라 되감기 복제 슬라이드가 필요 없다.
      wrap: false,
      items: [
        CarouselBanner(
          thumbnail: const Icon(LucideIcons.image),
          title: Text('겨울 신상품'),
          description: Text('최대 30% 할인'),
        ),
        // 점 다섯 개를 만드는 자리 — 화면 밖이라 비워 둔다.
        for (var index = 1; index < 5; index++) div(const []),
      ],
    ),
    // 이동 버튼은 원래 포인터를 올릴 때 보인다 — 카드에서는 늘 보이게 한다(`.catalog-carousel-preview`).
  ], classes: 'w-full catalog-carousel-preview'),
  'chat': (context) => div(
    [
      const Chat(
        bubble: ChatBubble(tail: true, child: Text('안녕하세요, 문의드려요.')),
      ),
      const Chat(
        alignment: CoreChatAlignment.end,
        bubble: ChatBubble(child: Text('네, 말씀하세요.')),
      ),
      const Chat(
        bubble: ChatBubble(tail: true, child: Text('배송 일정이 궁금합니다.')),
      ),
    ],
    classes: 'flex flex-col w-full gap-${CoreSpace.scale.space8}',
  ),
  // 지우기 X 는 `trailing` 아이콘으로 그린다 — `onRemove` 는 핸들러가 있어야 한다.
  'chip': (context) => div([
    div(
      [
        for (final label in const ['Flutter', 'Dart'])
          Chip(
            label: label,
            emphasis: CoreChipEmphasis.low,
            size: CoreChipSize.sm,
            shape: CoreChipShape.pill,
            trailing: const Icon(LucideIcons.x),
          ),
        Chip(
          label: 'Web',
          selected: true,
          emphasis: CoreChipEmphasis.low,
          size: CoreChipSize.sm,
          shape: CoreChipShape.pill,
          leading: const Icon(LucideIcons.check),
        ),
        Chip(
          label: '이번 주',
          emphasis: CoreChipEmphasis.low,
          size: CoreChipSize.sm,
          shape: CoreChipShape.pill,
          leading: const Icon(LucideIcons.calendar),
        ),
        Chip(
          prefixLabel: '상태',
          label: '진행 중',
          emphasis: CoreChipEmphasis.low,
          size: CoreChipSize.sm,
          shape: CoreChipShape.pill,
        ),
      ],
      classes:
          'flex flex-wrap justify-center '
          'gap-x-${CoreSpace.scale.space6} gap-y-${CoreSpace.scale.space8}',
      styles: const Styles(
        raw: {'margin-inline': 'calc(-1 * var(--coui-space-8))'},
      ),
    ),
  ], classes: 'w-full'),
  // 디자인에는 구문 색이 없다 — 문법이 없는 mode 는 평문으로 그려진다.
  'code-snippet': (context) => div([
    const CodeSnippet(
      code: 'const greet = (name) => {\n  return `Hello, \${name}`;\n};',
      mode: 'text',
    ),
  ], classes: 'w-full'),
  'divider': (context) => div(
    [
      Skeleton(width: '100%', height: 'var(--coui-size-32)'),
      Divider(child: Text('또는').labelMedium.onSurfaceVariant),
      Skeleton(width: '100%', height: 'var(--coui-size-32)'),
    ],
    classes:
        'flex flex-col w-full gap-${CoreSpace.scale.space12} '
        'px-${CoreSpace.scale.space16}',
  ),
};
