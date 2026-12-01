import 'package:coui_web/coui_web.dart' hide Document, Style, css;

import 'catalog_previews.dart';

/// DisplayMore 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kDisplayMoreCatalogPreviews = {
  // 점 다섯 개 가운데 첫 점이 고른 모양.
  'dot-indicator': (context) => DotIndicator(index: 0, length: 5),
  // 보통 크기 · 상자 아이콘 · 제목 · 설명 · "추가" 버튼.
  'empty-state': (context) => EmptyState(
    variant: CoreEmptyStateVariant.compact,
    css: const Styles(raw: {'width': '300px', 'margin-top': 'calc(-1 * var(--coui-space-18))'}),
    icon: const Icon(LucideIcons.inbox),
    title: const Text('아직 항목이 없습니다'),
    description: const Text('새 항목을 추가해 보세요'),
    action: Button(
      size: CoreComponentSize.sm,
      enabled: true,
      child: const Text('추가'),
    ),
  ),
  // 키캡 줄 둘 — 위는 두 키, 아래는 세 키.
  'kbd': (context) => div(
    classes: 'flex flex-col items-center',
    styles: const Styles(raw: {'gap': 'var(--coui-space-12)'}),
    [
      const Kbd(keys: ['⌘', 'K']),
      const Kbd(keys: ['Ctrl', 'Shift', 'P']),
    ],
  ),
  // 숫자 아래에 설명 글.
  'number-ticker': (context) => div(
    classes: 'flex flex-col items-center',
    styles: const Styles(raw: {'gap': 'var(--coui-space-2)'}),
    [
      NumberTicker(value: 12480, formatter: (_) => '12,480'),
      const Text('누적 방문').bodyXs.onSurfaceVariant,
    ],
  ),
  // 테두리 있는 통계 카드 — 값 · 단위 · 증감 · 설명.
  'stat': (context) => const Stat(
    css: Styles(raw: {'width': '273px'}),
    variant: CoreStatVariant.outlined,
    size: CoreComponentSize.sm,
    label: '월간 방문',
    value: '24,816',
    unit: '명',
    change: '이번 달 12.5%',
    changeType: CoreStatChangeType.positive,
    description: '지난달 대비',
  ),
  // 접속 상태 네 가지.
  'status': (context) => div(
    classes: 'flex flex-col items-start',
    styles: const Styles(raw: {'gap': 'var(--coui-space-8)'}),
    [
      Status(variant: CoreStatusVariant.online, label: const Text('온라인')),
      Status(variant: CoreStatusVariant.away, label: const Text('자리 비움')),
      Status(variant: CoreStatusVariant.busy, label: const Text('다른 용무 중')),
      Status(variant: CoreStatusVariant.offline, label: const Text('오프라인')),
    ],
  ),
  // 채운 카드 · 구독 제목 · 세 줄.
  'description-card': (context) => const DescriptionCard(
    css: Styles(raw: {'width': '280px'}),
    variant: CoreDescriptionCardVariant.filled,
    size: CoreDescriptionCardSize.sm,
    title: '구독',
    titleLeading: Icon(LucideIcons.creditCard),
    rows: [
      DescriptionRow(label: '요금제', value: 'Pro'),
      DescriptionRow(label: '좌석', value: '10석 중 5석'),
      DescriptionRow(label: '갱신일', value: '2027년 6월'),
    ],
  ),
  // 로딩 세 모양 — 돌림 · 점 · 맥박.
  'loading': (context) => div(
    classes: 'flex items-center',
    styles: const Styles(raw: {'gap': 'var(--coui-space-28)'}),
    [
      const Loading(componentSize: CoreComponentSize.lg),
      const Loading(
        variant: CoreLoadingVariant.dots,
        componentSize: CoreComponentSize.lg,
      ),
      const Loading(
        variant: CoreLoadingVariant.pulse,
        componentSize: CoreComponentSize.lg,
      ),
    ],
  ),
  'mockup-code': (context) => MockupCode.fromString('flutter pub get\nflutter run'),
  // 브라우저 틀 안의 소개 화면. 디자인은 380 × 200 틀을 줄여 그렸다.
  'mockup': (context) => catalogWide(
    div(styles: const Styles(raw: {'flex': 'none'}), [
      div(
        styles: const Styles(
          raw: {'zoom': '0.793', 'width': '380px', 'height': '200px'},
        ),
        [
          MockupBrowser(
            addressBar: 'cocode.im',
            child: div(
              classes: 'flex flex-col justify-center h-full',
              styles: const Styles(
                raw: {
                  'padding-inline': 'var(--coui-space-28)',
                  'padding-top': 'var(--coui-space-4)',
                  'gap': 'var(--coui-space-6)',
                },
              ),
              [
                const Text('더 빠르게 만드는 앱과 웹').titleLarge.onSurface,
                const Text('CoUI 컴포넌트와 토큰으로 화면을 바로 조립해요.').bodySmall.onSurfaceVariant,
                div(
                  classes: 'flex',
                  styles: const Styles(
                    raw: {
                      'gap': 'var(--coui-space-8)',
                      'padding-top': 'var(--coui-space-10)',
                    },
                  ),
                  [
                    Button(
                      size: CoreComponentSize.sm,
                      enabled: true,
                      child: const Text('시작하기'),
                    ),
                    Button(
                      variant: CoreButtonVariant.outline,
                      size: CoreComponentSize.sm,
                      enabled: true,
                      child: const Text('문서 보기'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ]),
  ),
  // 주문 흐름 세 건 — 시각 · 제목 · 설명.
  // 시각 열의 기본 폭(120)은 글자보다 넓어 내용이 오른쪽으로 치우친다 — 글자에 맞게 줄이고
  // 상자를 내용 폭으로 둬서 무대 가운데에 놓는다.
  'timeline': (context) => const Timeline(
    css: Styles(raw: {'width': 'max-content'}),
    timelineStyle: CoreTimelineStyle(timeColumnWidth: CoreSpace.space40),
    items: [
      CoreTimelineItem(title: '주문 접수', description: '주문 번호 2026-1118', timestamp: '10:20'),
      CoreTimelineItem(title: '결제 완료', description: '카드 결제', timestamp: '10:21'),
      CoreTimelineItem(title: '배송 시작', description: '택배사에 전달했어요.', timestamp: '14:05'),
    ],
  ),
};
