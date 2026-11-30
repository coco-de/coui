import 'package:coui_web/coui_web.dart' hide Document, Style, css;

import 'catalog_previews.dart';

/// Form 섹션 카드의 디자인 미리보기. 슬러그 → 빌더(규칙은 `catalog_previews.dart`).
final Map<String, CatalogPreview> kFormCatalogPreviews = {
  'rich-editor': (context) => div(
    [
      const FormLabel(label: Text('회의록')),
      RichEditor(
        placeholder: '디자인 리뷰는 매주 화요일에 진행합니다.',
        toolbar: const [
          [CoreRichEditorFormat.blockType],
          [
            CoreRichEditorFormat.bold,
            CoreRichEditorFormat.italic,
            CoreRichEditorFormat.strikethrough,
            CoreRichEditorFormat.code,
            CoreRichEditorFormat.link,
          ],
        ],
        richEditorStyle: const CoreRichEditorStyle(
          minHeight: CoreSpace.space176,
        ),
      ),
      div(
        [
          Text('최대 200자까지 쓸 수 있어요.').bodySmall.onSurfaceVariant,
          Text('0 / 200').bodySmall.onSurfaceVariant,
        ],
        classes:
            'flex justify-between gap-${CoreSpace.scale.space8} '
            'pt-${CoreSpace.scale.space4}',
      ),
    ],
    // 디자인의 210 을 축소 70% 에서 보이는 크기로 — 256 + 44.
    classes: 'flex flex-col gap-${CoreSpace.scale.space4}',
    styles: Styles(
      raw: {
        'width': 'calc(var(--coui-space-256) + var(--coui-space-44))',
      },
    ),
  ),
  'select': (context) => div(
    [
      const FormLabel(label: Text('국가')),
      Select<String>(
        items: const [CoreSelectItem(value: 'kr', label: '대한민국')],
        placeholder: '대한민국',
      ),
    ],
    classes: 'flex flex-col w-full gap-${CoreSpace.scale.space6}',
  ),
  'checkbox': (context) => div(
    [
      const Checkbox(checked: true, enabled: true, label: '이용약관 동의'),
      const Checkbox(checked: true, enabled: true, label: '개인정보 수집 동의'),
      const Checkbox(checked: false, enabled: true, label: '마케팅 수신 동의'),
    ],
    classes: 'flex flex-col gap-${CoreSpace.scale.space10}',
  ),
  'slider': (context) => div(
    [
      FormLabel(label: Text('음량').labelLarge),
      const Slider(value: 50, min: 0, max: 100),
    ],
    // 디자인의 210 을 축소 88% 에서 보이는 크기로 — 240.
    classes: 'flex flex-col gap-${CoreSpace.scale.space6}',
    styles: Styles(raw: {'width': 'var(--coui-space-240)'}),
  ),
  'date-picker': (context) => div(
    [
      const DatePicker(label: '날짜', value: '2026-11-18'),
    ],
    classes: 'w-full',
  ),
  'color-picker': (context) => div(
    [
      const ColorPicker(color: '#3B82F6'),
      const ColorPicker(color: '#3B82F6', promptMode: .inline),
    ],
    classes: 'flex flex-col gap-${CoreSpace.scale.space4}',
  ),
};
