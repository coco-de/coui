import 'package:coui_web/coui_web.dart';

import 'catalog_previews.dart';

/// MenuOverlay 섹션 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kMenuOverlayCatalogPreviews = {
  'menu': (context) => const Menu(
    items: [
      CoreMenuItem.action('새 파일', shortcut: '⌘N'),
      CoreMenuItem.action('열기'),
      CoreMenuItem.action('더보기', trailing: Icon(LucideIcons.chevronRight)),
      CoreMenuItem.divider(),
      CoreMenuItem.action('로그아웃'),
    ],
  ),
  'menubar': _menubar,
  'toolbar-group': (context) => _toolbarGroup(),
  // 위치를 옮기는 음수 여백은 안쪽에 둔다 — 바깥 상자가 호버 확대의 좌표다.
  'navigation-menu': (context) => div([
    div(styles: const Styles(raw: {'margin-top': 'calc(-1 * var(--coui-space-10))'}), [_navigationMenu(context)]),
  ]),
  'dialog': (context) => _dialog(),
  'drawer': _drawer,
  'popover': (context) => div(styles: const Styles(raw: {'margin-top': 'calc(-1 * var(--coui-space-16))'}), [
    _popover(),
  ]),
  'toast': (context) => _toast(),
  'swiper': (context) => _swiper(),
  'refresh-trigger': (context) => div([_refreshTrigger()]),
  'alert': (context) => div(
    styles: Styles(raw: {'width': '100%'}),
    const [Alert.destructive(title: '결제에 실패했습니다', description: '카드 정보를 확인해 주세요.')],
  ),
};

/// 닫기 버튼을 그리게 하는 빈 핸들러 — `Toast` 는 `onDismiss` 가 있어야 버튼이 나온다.
void _noop() {}

Component _column(List<Component> children, {String gap = '0', String align = 'flex-start'}) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'align-items': align, 'gap': gap}),
  children,
);

/// 안쪽 여백까지 무대 전체를 덮는 루트. 음수 여백은 `zoom` 이 다시 곱하므로 비율로 나눈다.
Component _fullStage(List<Component> children, {bool padded = true}) => div(
  styles: Styles(
    raw: {
      'position': 'relative',
      'flex': '1 1 0',
      'align-self': 'stretch',
      'max-width': 'none',
      if (padded) 'margin': 'calc(-1 * var(--coui-space-20) / var(--catalog-scale, 1))',
    },
  ),
  children,
);

/// 뒤 화면을 흉내 낸 자리표시 줄. [widths] 는 CSS 폭이다.
Component _lines(List<String> widths, {required String gap, Map<String, String> place = const {}}) => div(
  styles: Styles(raw: {'display': 'flex', 'flex-direction': 'column', 'gap': gap, ...place}),
  [for (final width in widths) Skeleton(width: width, height: 'var(--coui-space-6)')],
);

// ── Menu ────────────────────────────────────────────────────

/// 첫 메뉴가 열린 막대. 실제 `Menubar` 의 패널은 오버레이에 떠서, 같은 resolver 값으로 놓는다.
Component _menubar(BuildContext context) {
  final resolved = resolveMenubar(context, variant: CoreMenubarVariant.standard, border: true);
  return _column(gap: 'var(--coui-space-4)', [
    div(classes: resolved.root.className, styles: resolved.root.inlineStyles, [
      for (final (index, label) in const ['File', 'Edit', 'View'].indexed)
        Button(
          variant: CoreButtonVariant.menubar,
          size: CoreComponentSize.sm,
          // 열린 트리거는 포인터가 올라간 채움으로 그려진다 — 카드는 정적이라 채움을 직접 준다.
          buttonStyle: index == 0
              ? resolved.openTriggerButtonStyle.merge(
                  const CoreButtonStyle(backgroundColor: CoreColor.token(CoreColors.surfaceContainerHigh)),
                )
              : resolved.triggerButtonStyle,
          enabled: true,
          child: Text(label),
        ),
    ]),
    div(styles: const Styles(raw: {'width': 'var(--coui-space-240)'}), [
      Menu(
        css: const Styles(raw: {'width': '100%'}),
        size: CoreMenuItemSize.sm,
        menuStyle: CoreMenuStyle(popupStyle: resolved.menuPanelStyle),
        items: const [
          CoreMenuItem.action('실행 취소', shortcut: '⌘Z'),
          CoreMenuItem.action('복사'),
          CoreMenuItem.divider(),
          CoreMenuItem.action('로그아웃'),
        ],
      ),
    ]),
  ]);
}

/// 디자인이 직접 구성한 연출 — 공유 표면은 토큰으로 그리고 안의 버튼만 컴포넌트다.
Component _toolbarGroup() {
  Component surface(List<Component> children, {bool vertical = false}) => div(
    classes: 'shadow-sm',
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': vertical ? 'column' : 'row',
        'gap': 'var(--coui-space-4)',
        'padding': 'var(--coui-space-4)',
        'background-color': 'rgb(var(--coui-surface))',
        'border': 'var(--coui-stroke-width-1) solid rgb(var(--coui-outline-subtle))',
        'border-radius': 'var(--coui-radius-12)',
      },
    ),
    children,
  );
  Component text(String label) =>
      Button(variant: CoreButtonVariant.ghost, size: CoreComponentSize.sm, enabled: true, child: Text(label));
  Component icon(IconName name) => Button(
    variant: CoreButtonVariant.ghost,
    size: CoreComponentSize.sm,
    shape: CoreButtonShape.square,
    enabled: true,
    child: Icon(name),
  );
  return div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex': 'none',
        'align-items': 'center',
        'gap': 'var(--coui-space-16)',
        'max-width': 'none',
        // 디자인처럼 무대 좌우 여백을 조금 더 쓴다.
        'margin-inline': 'calc(-1 * var(--coui-space-8))',
        'white-space': 'nowrap',
      },
    ),
    [
      surface([text('실행 취소'), text('다시 실행')]),
      surface(vertical: true, [icon(LucideIcons.chevronLeft), icon(LucideIcons.share)]),
    ],
  );
}

/// 첫 항목이 열린 모습. 패널을 제자리에 그리는 경로가 없어 `resolveNavigationMenu` 값으로 놓는다.
Component _navigationMenu(BuildContext context) {
  const labels = ['제품', '문서', '가격'];
  final resolved = resolveNavigationMenu(
    context,
    variant: CoreNavigationMenuVariant.standard,
    triggers: [
      for (var i = 0; i < labels.length; i++)
        NavigationMenuTriggerState(highlighted: i == 0, open: i == 0, hasContent: i < 2),
    ],
  );
  Component trigger(int index) {
    final chevron = resolved.triggers[index].chevron;
    return Button(
      variant: CoreButtonVariant.menubar,
      classes: 'whitespace-nowrap',
      buttonStyle: resolved.triggers[index].buttonStyle,
      trailing: chevron == null
          ? null
          : span(classes: chevron.className, styles: chevron.inlineStyles, [
              Icon(LucideIcons.chevronDown, iconStyle: resolved.chevronIconStyle),
            ]),
      enabled: true,
      child: Text(labels[index]),
    );
  }

  Component link(String title, String description, {bool active = false}) => div(
    styles: Styles(
      raw: {
        'display': 'flex',
        'flex-direction': 'column',
        'gap': 'var(--coui-space-2)',
        'padding': 'var(--coui-space-8) var(--coui-space-10)',
        'border-radius': 'var(--coui-radius-6)',
        if (active) 'background-color': 'rgb(var(--coui-surface-container))',
      },
    ),
    [Text(title).labelLarge.onSurface, Text(description).bodyXs.onSurfaceVariant],
  );

  return _column(gap: 'var(--coui-space-4)', [
    div(classes: resolved.root.className, styles: resolved.root.inlineStyles, [
      for (var i = 0; i < labels.length; i++) trigger(i),
    ]),
    div(classes: resolved.panel.className, styles: resolved.panel.inlineStyles, [
      _column(gap: 'var(--coui-space-2)', align: 'stretch', [
        link('디자인 시스템', 'CoUI 컴포넌트와 토큰', active: true),
        link('앱 개발', 'iOS, Android, Flutter'),
        link('웹 개발', '반응형 웹과 운영 어드민'),
      ]),
    ]),
  ]);
}

// ── Overlay ─────────────────────────────────────────────────

/// 뒤 화면 · 막 · 패널 그림. `Dialog` 는 화면을 덮는 층에 떠서, 패널은 `CoreDialogStyle` 기본값으로 그린다.
Component _dialog() {
  const colors = CoreDialogStyle.defaultsByVariant;
  return _fullStage([
    _lines(
      const ['60%', '44%', '68%', '36%', '56%', '48%'],
      gap: 'var(--coui-space-16)',
      place: const {'position': 'absolute', 'left': '7.6%', 'right': '0', 'top': '13%'},
    ),
    const div(
      styles: Styles(
        raw: {'position': 'absolute', 'inset': '0', 'background-color': 'rgb(var(--coui-scrim) / 0.25)'},
      ),
      [],
    ),
    div(
      styles: Styles(
        raw: {
          'position': 'absolute',
          'inset': '0',
          'display': 'flex',
          'align-items': 'center',
          'justify-content': 'center',
        },
      ),
      [
        div(
          styles: Styles(
            raw: {
              'flex': 'none',
              'box-sizing': 'border-box',
              'display': 'flex',
              'flex-direction': 'column',
              'width': pinnedLengthCss(CoreDialogStyle.defaultPanelMinWidth),
              'padding': CoreDialogStyle.defaultPanelPadding.toValue(),
              'border':
                  '${strokeWidthCss(CoreDialogStyle.defaultPanelBorderWidth)} solid '
                  '${colors.borderColor.toValue()}',
              'border-radius': CoreDialogStyle.defaultPanelBorderRadius.toValue(),
              'background-color': colors.backgroundColor.toValue(),
              'box-shadow': emitShadow(
                CoreDialogStyle.defaultPanelBoxShadow,
                base: CoreDialogStyle.defaultShadowBaseColor.toValue(),
              ),
            },
          ),
          [
            _column(gap: 'var(--coui-space-14)', align: 'stretch', [
              const Text('변경 사항을 저장할까요?').titleLarge.onSurface,
              const Text('저장하지 않으면 사라집니다.').bodyMedium.onSurfaceVariant,
            ]),
            const Gap(gapStyle: CoreDialogStyle.defaultActionsGapStyle),
            div(
              styles: Styles(
                raw: {
                  'display': 'flex',
                  'justify-content': 'flex-end',
                  'gap': spaceCss(CoreDialogStyle.defaultActionSpacing),
                },
              ),
              [
                Button(variant: CoreButtonVariant.secondary, enabled: true, child: const Text('취소')),
                Button(enabled: true, child: const Text('저장')),
              ],
            ),
          ],
        ),
      ],
    ),
  ]);
}

/// 오른쪽 서랍 그림 — 문서 페이지의 그림처럼 `resolveDrawer` 의 막 · 패널을 상자 안에 놓는다.
Component _drawer(BuildContext context) {
  final resolved = resolveDrawer(
    context,
    side: CoreDrawerSide.right,
    open: true,
    dragDelta: 0,
    draggable: false,
  );
  Component box(WebElementChrome chrome, List<Component> children) =>
      div(classes: chrome.className, styles: chrome.inlineStyles, children);
  Component section(String width) => Skeleton(width: width, height: 'var(--coui-space-8)');

  return _fullStage(padded: false, [
    div(
      styles: Styles(raw: {'position': 'absolute', 'inset': '0', 'overflow': 'hidden', 'isolation': 'isolate'}),
      [
        _lines(
          const ['44%', '32%', '48%', '36%', '40%'],
          gap: 'var(--coui-space-24)',
          place: const {'position': 'absolute', 'left': '6%', 'right': '0', 'top': '12%'},
        ),
        div(classes: resolved.barrier.className, styles: resolved.barrier.inlineStyles, const []),
        div(
          classes: resolved.panel.className,
          styles: Styles(raw: {...?resolved.panel.inlineStyles?.properties, 'width': '88%', 'max-width': 'none'}),
          [
            box(resolved.header, [
              box(resolved.titleWrap, [const Text('필터').titleMedium]),
              Button(
                variant: CoreButtonVariant.plain,
                size: CoreComponentSize.sm,
                shape: CoreButtonShape.square,
                buttonStyle: resolved.closeButtonStyle,
                enabled: true,
                child: Icon(LucideIcons.x, iconStyle: resolved.closeButtonStyle.leadingIconStyle),
              ),
            ]),
            const Divider(),
            box(resolved.content, [
              _column(gap: 'var(--coui-space-12)', [
                section('var(--coui-space-64)'),
                div(styles: Styles(raw: {'display': 'flex', 'gap': 'var(--coui-space-8)'}), [
                  Chip(label: '전체', selected: true, emphasis: CoreChipEmphasis.low),
                  Chip(label: '판매 중', emphasis: CoreChipEmphasis.low),
                  Chip(label: '품절', emphasis: CoreChipEmphasis.low),
                ]),
                const Gap.space8(),
                section('var(--coui-space-80)'),
                const Checkbox(label: '무료 배송', checked: true, enabled: true),
                const Checkbox(label: '오늘 출발', enabled: true),
                const Checkbox(label: '할인 상품', checked: true, enabled: true),
              ]),
            ]),
          ],
        ),
      ],
    ),
  ]);
}

/// 트리거와 그 아래 열린 패널 — 패널 상자는 `Popover` 가 쓰는 `Popup` 과 같은 스타일이다.
Component _popover() => _column(gap: pinnedLengthCss(CorePopoverStyle.defaultPlacementOffset), [
  Button(variant: CoreButtonVariant.outline, enabled: true, child: const Text('공유')),
  Popup(
    popupStyle: CorePopoverStyle.defaultPanelStyle,
    attributes: const {'role': 'presentation'},
    children: [
      div(styles: Styles(raw: {'width': pinnedLengthCss(CoreLayout.layout160)}), [
        _column(gap: 'var(--coui-space-4)', align: 'stretch', [
          const Text('알림 설정').labelLarge.onSurface,
          const Text('새 댓글과 멘션이 오면 바로 알려 드려요.').bodySmall.onSurfaceVariant,
          div(
            styles: Styles(
              raw: {
                'display': 'flex',
                'justify-content': 'flex-end',
                'gap': 'var(--coui-space-8)',
                'padding-top': 'var(--coui-space-8)',
              },
            ),
            [
              Button(
                variant: CoreButtonVariant.ghost,
                size: CoreComponentSize.sm,
                enabled: true,
                child: const Text('나중에'),
              ),
              Button(size: CoreComponentSize.sm, enabled: true, child: const Text('알림 켜기')),
            ],
          ),
        ]),
      ]),
    ],
  ),
]);

/// 위는 뒤 화면의 자리표시, 아래는 실제 `Toast`.
Component _toast() => div(
  styles: Styles(
    raw: {
      'display': 'flex',
      'flex-direction': 'column',
      'justify-content': 'space-between',
      'align-self': 'stretch',
      'width': '100%',
    },
  ),
  [
    _lines(
      [
        pinnedLengthCss(CoreLayout.layout160),
        pinnedLengthCss(CoreSpace.space120),
        pinnedLengthCss(CoreSpace.space136),
      ],
      gap: 'var(--coui-space-10)',
    ),
    Toast(message: '저장했습니다', variant: CoreToastVariant.success, onDismiss: _noop),
  ],
);

/// 디자인이 직접 그린 연출 — 겹쳐 기운 카드 두 장과 좌우 화살표.
Component _swiper() {
  // 무대 가운데에서 (x, y) 만큼 옮겨 놓는다.
  Map<String, String> at(String x, String y, [String rotate = '0deg']) => {
    'position': 'absolute',
    'left': '50%',
    'top': '50%',
    'transform': 'translate(calc(-50% + $x), calc(-50% + $y)) rotate($rotate)',
  };
  Component block(Map<String, String> raw, [List<Component> children = const []]) =>
      div(styles: Styles(raw: raw), children);
  Map<String, String> card(String color) => {
    'box-sizing': 'border-box',
    'width': 'var(--coui-size-96)',
    'height': 'calc(var(--coui-size-96) + var(--coui-space-4))',
    'background-color': 'rgb(var(--coui-$color))',
    'border': 'var(--coui-stroke-width-1) solid rgb(var(--coui-outline-subtle))',
    'border-radius': 'var(--coui-radius-12)',
  };
  Component bar(String top, String width, String height, String color, String radius) => block({
    'position': 'absolute',
    'left': 'var(--coui-space-8)',
    'top': top,
    'width': width,
    'height': height,
    'background-color': 'rgb(var(--coui-$color))',
    'border-radius': radius,
  });
  Component arrow(IconName name, String x) => block(at(x, '0px'), [
    Icon(
      name,
      iconStyle: const CoreIconStyle(size: CoreIconSize.size16, color: CoreColor.token(CoreColors.onSurfaceSubtle)),
    ),
  ]);

  return div(styles: Styles(raw: {'position': 'relative', 'align-self': 'stretch', 'width': '100%'}), [
    block({...card('surface-container-high'), ...at('calc(-1 * var(--coui-space-4))', 'var(--coui-space-8)', '8deg')}),
    div(
      classes: 'shadow-md',
      styles: Styles(raw: {...card('surface-raised'), ...at('0px', 'calc(-1 * var(--coui-space-10))', '-6deg')}),
      [
        bar(
          'var(--coui-space-6)',
          'calc(var(--coui-size-80) - var(--coui-space-4))',
          'var(--coui-size-56)',
          'surface-container-highest',
          'var(--coui-radius-8)',
        ),
        bar(
          'var(--coui-space-72)',
          'var(--coui-size-56)',
          'var(--coui-space-4)',
          'surface-container-high',
          'var(--coui-radius-2)',
        ),
        bar(
          'calc(var(--coui-space-80) + var(--coui-space-2))',
          'var(--coui-size-40)',
          'var(--coui-space-4)',
          'surface-container-high',
          'var(--coui-radius-2)',
        ),
      ],
    ),
    arrow(LucideIcons.chevronLeft, 'calc(-1 * var(--coui-space-88))'),
    arrow(LucideIcons.chevronRight, 'var(--coui-space-88)'),
  ]);
}

/// 새로고침 중 상태. 아래 본문 자리는 글줄 `Skeleton` 이다.
Component _refreshTrigger() => div(
  // 표시 알약이 무대 위쪽에 오도록 올리고, 글줄은 그만큼 내려 디자인 자리에 둔다.
  styles: Styles(
    raw: {
      'width': pinnedLengthCss(CoreLayout.layout280),
      'flex': 'none',
      'margin-top': 'calc(-1 * var(--coui-space-48))',
      'margin-inline-start': 'calc(-1 * var(--coui-space-10))',
    },
  ),
  [
    RefreshTrigger(
      stage: CoreRefreshStage.refreshing,
      refreshingText: '새로고침 중',
      child: div(
        styles: Styles(
          raw: {
            'display': 'flex',
            'flex-direction': 'column',
            'justify-content': 'center',
            'height': pinnedLengthCss(CoreSpace.space216),
            'padding-top': 'var(--coui-space-96)',
          },
        ),
        [Skeleton.text()],
      ),
    ),
  ],
);
