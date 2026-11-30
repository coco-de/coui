import 'package:coui_web/coui_web.dart' hide Document, Style, css;

import 'catalog_previews.dart';

/// FormChoice 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kFormChoiceCatalogPreviews = {
  'multiple-choice': (context) => const MultipleChoice<String>(
    options: [
      (value: 'sm', label: '작음'),
      (value: 'md', label: '보통'),
      (value: 'lg', label: '큼'),
    ],
    value: 'md',
  ),
  'star-rating': (context) => div(
    [
      const FormLabel(label: Text('만족도')),
      const StarRating(value: 3.5, size: .xl),
    ],
    classes: 'flex flex-col gap-${CoreSpace.scale.space4}',
  ),
  // 디자인이 75% 로 줄여 그린 카드 — 실제 크기(280)로 그린다.
  'option-list': (context) => div(
    [
      OptionList(
        children: [
          OptionItem(
            label: const Text('일반 배송'),
            selected: true,
            enabled: true,
          ),
          OptionItem(label: const Text('빠른 배송'), enabled: true),
          OptionItem(label: const Text('매장 픽업'), enabled: true),
        ],
      ),
    ],
    styles: Styles(raw: {'width': '17.5rem'}),
  ),
  // 디자인이 65% 로 줄여 그린 시트 — 실제 크기로 그리고 같은 비율로 줄인다.
  'bottom-sheet': (context) => div(
    [
      BottomSheet(
        title: const Text('공유하기'),
        description: const Text('공유할 방법을 골라 주세요.'),
        footer: BottomActionBar(
          layout: CoreBottomActionBarLayout.horizontal,
          secondaryAction: Button(
            variant: .secondary,
            size: .lg,
            enabled: true,
            child: const Text('나중에'),
          ),
          primaryAction: Button(
            variant: .primary,
            size: .lg,
            enabled: true,
            child: const Text('계속'),
          ),
        ),
      ),
    ],
    styles: Styles(raw: {'width': '22.3rem', 'zoom': '0.65'}),
  ),
  // 디자인이 70% 로 줄여 그린 카드 — 실제 크기(300)로 그린다. 가운데 줄은 끄는 중인 행이 자리를 비운 모양이다.
  'sortable': (context) => div(
    [
      _sortableRows(const ['커트']),
      div([], styles: Styles(raw: {'height': '3rem'})),
      _sortableRows(const ['염색']),
      div(
        [
          _sortableRows(const ['펌']),
        ],
        classes: 'absolute shadow-md',
        styles: Styles(
          raw: {
            'left': '0.9rem',
            'top': '3.7rem',
            'width': '100%',
            // 그림자는 상자의 모서리를 따른다 — 줄과 같은 반경이 아니면 네 귀퉁이가 각지게 비친다.
            'border-radius': CoreSortableStyle.defaultItemBorderRadius.toValue(),
          },
        ),
      ),
    ],
    classes: 'relative flex flex-col gap-${CoreSpace.scale.space8}',
    styles: Styles(raw: {'width': '18.75rem'}),
  ),
  // 디자인은 점선 상자가 무대 위아래를 꽉 채운다 — 사방에 여백이 남게 상자의 위아래 안쪽 여백을
  // 줄이고 전체를 조금 더 줄인다(실제 크기 320).
  // 바깥 상자에는 카드의 축소가 걸리므로, 더 줄이는 `zoom` 은 안쪽에 둔다(같은 요소에 적으면 덮는다).
  'file-input': (context) => div([
    div(
      [
        const FileInput(
          classes: 'w-full',
          label: '파일을 여기로 끌어다 놓으세요',
          hint: 'PNG, JPG, PDF · 최대 10MB',
          browseButtonText: '파일 선택',
          fileInputStyle: CoreFileInputStyle(
            padding: CoreEdgeInsets.symmetric(vertical: CoreSpace.space16, horizontal: CoreSpace.space24),
          ),
        ),
      ],
      styles: Styles(raw: {'width': '20rem', 'zoom': '0.88'}),
    ),
  ]),
  // 디자인이 81% 로 줄여 그린 카드 — 실제 크기(259)로 그린다.
  'form': (context) => div(
    [
      Form(
        children: [
          FormField(
            label: '이메일',
            description: '이메일은 외부에 공개되지 않아요.',
            child: TextField(placeholder: const Text('이메일을 입력해 주세요')),
          ),
        ],
      ),
    ],
    styles: Styles(raw: {'width': '16.2rem'}),
  ),
};

/// 행 하나짜리 Sortable — 손잡이, 글자, 지우기 버튼 순서.
Component _sortableRows(List<String> items) => Sortable(
  itemCount: items.length,
  removable: true,
  onRemove: (_) {},
  itemBuilder: (index, dragHandle, removeButton) => div(
    [
      dragHandle,
      span([Text(items[index])], classes: 'flex-1'),
      ?removeButton,
    ],
    classes: 'flex items-center flex-1 gap-${CoreSpace.scale.space8}',
  ),
);
