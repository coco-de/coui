import 'package:coui_web/coui_web.dart' hide Document, Style, css;

import 'catalog_previews.dart';

/// Layout 섹션 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kLayoutCatalogPreviews = {
  // 위치를 옮기는 음수 여백은 안쪽에 둔다 — 바깥 상자가 호버 확대의 좌표다.
  'accordion': (context) => const div([
    Accordion(
      css: Styles(raw: {'width': '16rem', 'margin-top': 'calc(-1 * var(--coui-space-4))'}),
      items: [
        AccordionItem(title: '배송은 얼마나 걸리나요?', content: Text('보통 2~3일 안에 도착합니다.'), expanded: true),
        // 닫힌 항목은 디자인에 본문 문구가 없어 비워 둔다.
        AccordionItem(title: '교환할 수 있나요?', content: Text('')),
      ],
    ),
  ]),
  'card': (context) => const Card(
    variant: CoreCardVariant.filled,
    css: Styles(raw: {'width': '13.125rem'}),
    header: Text('카드 제목'),
    body: Text('짧은 설명이 들어갑니다'),
    footer: Text('3일 전 업데이트'),
  ),
  'table': (context) => const _TablePreview(),
  'stepper': (context) => const Stepper(
    currentStep: 1,
    enabled: true,
    css: Styles(raw: {'width': '18.75rem'}),
    steps: [
      CoreStepItem(label: '정보', description: '계정 정보'),
      CoreStepItem(label: '확인'),
      CoreStepItem(label: '완료'),
    ],
  ),
  'tree': (context) => const Tree(
    css: Styles(raw: {'width': '13.125rem'}),
    nodes: [
      CoreTreeNode(
        label: 'lib',
        expanded: true,
        children: [
          CoreTreeNode(
            label: 'components',
            expanded: true,
            children: [
              CoreTreeNode(label: 'button.dart'),
              CoreTreeNode(label: 'text_field.dart'),
            ],
          ),
          CoreTreeNode(label: 'theme', canHaveChildren: true),
        ],
      ),
    ],
  ),
  'resizable': (context) => const _ResizablePreview(),
  'overflow-marquee': (context) => const _OverflowMarqueePreview(),
  'window': (context) => const _WindowPreview(),
  'join': (context) => Join(
    children: [
      div(
        [const TextField(placeholder: Text('이메일 주소'))],
        styles: const Styles(raw: {'width': '12.5rem'}),
      ),
      Button(enabled: true, classes: 'whitespace-nowrap shrink-0', child: Text('구독하기')),
    ],
  ),
  'listing': (context) => const _ListingPreview(),
  'page-header': (context) => const _PageHeaderPreview(),
  'bottom-action-bar': (context) => const _BottomActionBarPreview(),
};

/// 글줄 · 상자 자리표시. 치수는 CSS 길이다.
Skeleton _line(String width, [String height = 'var(--coui-size-10)']) => Skeleton(width: width, height: height);

/// 세 열 표 — 무대보다 넓어 오른쪽과 아래가 잘린다.
class _TablePreview extends StatelessComponent {
  const _TablePreview();

  static List<CoreTableCellData<Component>> _cells(List<String> labels) => [
    for (final label in labels) CoreTableCellData<Component>(child: Text(label)),
  ];

  @override
  Component build(BuildContext context) {
    return Table(
      css: const Styles(raw: {'width': '22.5rem', 'max-width': 'none', 'flex': 'none'}),
      rows: [
        CoreTableRowData<Component>.header(cells: _cells(['이름', '역할', '상태'])),
        CoreTableRowData<Component>(cells: _cells(['김하나', '디자인', '활성'])),
        CoreTableRowData<Component>(cells: _cells(['이준', '개발', '활성'])),
        CoreTableRowData<Component>(cells: _cells(['박코드', '기획자', '자리 비움'])),
        CoreTableRowData<Component>.footer(cells: _cells(['3 people', '', '2 active'])),
      ],
    );
  }
}

/// 두 칸 분할 — 손잡이를 끌고 있는 모양(primary 선 · 손잡이). 칸의 글줄과 아래 화살표는 연출.
class _ResizablePreview extends StatelessComponent {
  const _ResizablePreview();

  static Component _pane(String fill, List<String> widths) => div(
    [for (final width in widths) _line(width)],
    classes: 'flex flex-col gap-space14 h-full pt-space28 pl-space24 $fill',
  );

  @override
  Component build(BuildContext context) {
    return div(
      [
        div(
          [
            Resizable(
              showDragHandle: true,
              resizableStyle: const CoreResizableStyle(
                dividerColor: CoreColor.token(CoreColors.primary),
                dividerThickness: CoreStrokeWidth.stroke2,
                handleColor: CoreColor.token(CoreColors.primary),
                handleIconColor: CoreColor.token(CoreColors.onPrimary),
              ),
              panes: [
                CoreResizablePaneData<Component>(
                  content: _pane('bg-surface-container', ['6.5rem', '7.75rem', '4.75rem']),
                ),
                CoreResizablePaneData<Component>(content: _pane('bg-surface', ['6.5rem', '4.75rem', '5.625rem'])),
              ],
            ),
          ],
          classes: 'w-full',
          styles: const Styles(raw: {'height': '10rem'}),
        ),
        const Icon(
          LucideIcons.moveHorizontal,
          iconStyle: CoreIconStyle(size: CoreSize.size28, color: CoreColor.token(CoreColors.onSurfaceVariant)),
        ),
      ],
      classes: 'flex flex-col items-center gap-space14',
      styles: const Styles(raw: {'width': '22.5rem', 'flex': 'none', 'padding-top': 'var(--coui-space-20)'}),
    );
  }
}

/// 한 줄 칸(연출) 안에서 흘러가는 중인 글 — 앞이 밀려 나가고 양쪽이 흐려진다. 아래 화살표는 흐르는 방향(연출).
class _OverflowMarqueePreview extends StatelessComponent {
  const _OverflowMarqueePreview();

  @override
  Component build(BuildContext context) {
    return div(
      [
        div(
          [
            div(
              [
                OverflowMarquee(
                  // 정적 화면이라 왼쪽 페이드를 직접 켠다(오른쪽은 처음부터 켜져 있다).
                  css: const Styles(raw: {'--co-om-fade-start-alpha': '0'}),
                  child: div(
                    [const Link(href: '#', variant: .muted, child: Text('새 버전 2.4.0이 나왔어요. 변경 사항을 확인해 보세요'))],
                    styles: const Styles(raw: {'margin-inline-start': '-4.75rem'}),
                  ),
                ),
              ],
              classes: 'w-full',
              // 디자인은 이 흐르는 글만 85% 로 그렸다.
              styles: const Styles(raw: {'zoom': '0.85'}),
            ),
          ],
          classes:
              'flex items-center h-space32 overflow-hidden rounded-radius10 border border-outline-subtle bg-surface',
          styles: const Styles(raw: {'width': '13.125rem'}),
        ),
        const Icon(
          LucideIcons.arrowLeft,
          iconStyle: CoreIconStyle(size: CoreSize.size16, color: CoreColor.token(CoreColors.onSurfaceVariant)),
        ),
      ],
      classes: 'flex flex-col items-center gap-space14',
    );
  }
}

/// 닫기 버튼만 있는 창 패널.
class _WindowPreview extends StatelessComponent {
  const _WindowPreview();

  @override
  Component build(BuildContext context) {
    // 카드 데이터의 scale 은 1 인데 디자인의 패널은 320 폭을 65% 로 줄인 것이라 여기서 줄인다.
    return div(
      [
        WindowPanel(
          title: const Text('설정'),
          // 핸들러 없는 기본 닫기 버튼은 비활성 색이 되므로, 같은 닫기 스타일의 버튼을 actions 에 놓는다.
          closable: false,
          actions: Button(
            variant: .plain,
            size: .sm,
            enabled: true,
            buttonStyle: CoreWindowPanelStyle.defaultCloseButtonStyle,
            child: const Icon(LucideIcons.x, iconStyle: CoreWindowPanelStyle.defaultControlIconStyle),
          ),
          child: const Text('패널 내용'),
        ),
      ],
      styles: const Styles(raw: {'width': '20rem', 'flex': 'none', 'zoom': '0.65'}),
    );
  }
}

/// 연출 — 디자인이 컴포넌트 없이 직접 그린 사람 목록. 구분선은 무대 오른쪽 끝까지 간다.
class _ListingPreview extends StatelessComponent {
  const _ListingPreview();

  static const _people = [
    ('김', '김하나', '디자이너', 'bg-category-blue-container text-on-category-blue-container'),
    ('이', '이준', '개발자', 'bg-category-green-container text-on-category-green-container'),
    ('박', '박서윤', '운영 매니저', 'bg-category-purple-container text-on-category-purple-container'),
  ];

  @override
  Component build(BuildContext context) {
    return div(
      [
        for (final (initial, name, role, tone) in _people)
          div(
            [
              div([
                div(
                  [Text(initial).labelLarge.semiBold],
                  classes: 'flex items-center justify-center rounded-full $tone',
                  styles: const Styles(
                    raw: {'width': 'var(--coui-size-32)', 'height': 'var(--coui-size-32)', 'flex': 'none'},
                  ),
                ),
                div([
                  Text(name).labelSmall.onSurface,
                  div([Text(role).labelXs], classes: 'text-label-xs text-on-surface-subtle'),
                ], classes: 'flex flex-col flex-1'),
                const Icon(
                  LucideIcons.chevronRight,
                  iconStyle: CoreIconStyle(size: CoreSize.size14, color: CoreColor.token(CoreColors.onSurfaceSubtle)),
                ),
              ], classes: 'flex items-center gap-space12 h-space40 pr-space24'),
              div(const [], classes: 'ml-space44 border-t border-outline-subtle'),
            ],
            styles: const Styles(raw: {'height': '2.875rem', 'flex': 'none'}),
          ),
      ],
      classes: 'flex flex-col w-full',
      styles: const Styles(raw: {'margin-inline-end': 'calc(-1 * var(--coui-space-20))'}),
    );
  }
}

/// 경로 · 제목 · 설명 · 두 동작. 아래 선과 글줄은 본문 자리(연출).
class _PageHeaderPreview extends StatelessComponent {
  const _PageHeaderPreview();

  @override
  Component build(BuildContext context) {
    return div(
      [
        PageHeader(
          // 갤러리 문서의 제목 단계에 끼어들지 않게 낮춘다.
          headingLevel: 4,
          eyebrow: const Text('Home / 설정'),
          title: const Text('설정'),
          description: const Text('계정과 알림을 관리합니다'),
          actions: [
            Button(variant: .secondary, enabled: true, child: Text('취소')),
            Button(enabled: true, child: Text('저장')),
          ],
        ),
        div(const [], classes: 'border-t border-outline-subtle'),
        _line('14.25rem', 'var(--coui-size-12)'),
      ],
      classes: 'flex flex-col gap-space18',
      styles: const Styles(raw: {'width': '20.625rem', 'flex': 'none'}),
    );
  }
}

/// 본문 자리(연출) 아래에 붙은 합계 + 주문 막대.
class _BottomActionBarPreview extends StatelessComponent {
  const _BottomActionBarPreview();

  @override
  Component build(BuildContext context) {
    return div(
      [
        div([
          _line('11.75rem'),
          _line('14rem'),
          _line('8.75rem'),
          _line('100%', 'var(--coui-size-28)'),
        ], classes: 'flex flex-col gap-space12 px-space18 pt-space12 pb-space10'),
        BottomActionBar(
          layout: .summaryCompact,
          summaryLabel: const Text('합계'),
          summaryValue: const Text('₩24,000'),
          primaryAction: Button(enabled: true, child: Text('주문하기')),
        ),
      ],
      classes: 'flex flex-col w-full',
    );
  }
}
