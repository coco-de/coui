import 'dart:convert';

import 'package:coui_core/coui_core.dart';
import 'package:docs_core/site_head.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import '../layouts/site_chrome.dart';
import 'site_drawer.dart';
import 'site_header.dart';
import 'site_palette.dart';

const themeEditorPath = '/theme-generator';
const _title = '테마 편집기';
const _description = '프리셋을 고르고 CoUI 토큰을 조절해 나만의 테마를 만드세요.';

const _colors = {
  '표면과 텍스트': {
    'surface': '기본 표면',
    'surface-container': '컨테이너',
    'surface-container-high': '강조 컨테이너',
    'on-surface': '본문',
    'on-surface-variant': '보조 텍스트',
    'outline-variant': '윤곽선',
    'inverse-surface': '반전 표면',
    'inverse-on-surface': '반전 텍스트',
  },
  '브랜드와 상호작용': {
    'primary': '기본 강조색',
    'on-primary': '강조색 위 텍스트',
    'primary-hover': '호버',
    'primary-pressed': '눌림',
    'focus-ring': '포커스 링',
    'secondary': '보조 강조색',
    'on-secondary': '보조색 위 텍스트',
    'tertiary': '세 번째 강조색',
    'on-tertiary': '세 번째 색 위 텍스트',
  },
  '상태 색상': {
    'info': '정보',
    'on-info': '정보 텍스트',
    'success': '성공',
    'on-success': '성공 텍스트',
    'warning': '경고',
    'on-warning': '경고 텍스트',
    'error': '오류',
    'on-error': '오류 텍스트',
  },
};

typedef _Measure = ({String label, int min, int max, num step, String unit});
const Map<String, _Measure> _measures = {
  'radius-6': (label: '배지 모서리', min: 0, max: 40, step: 1, unit: 'px'),
  'radius-10': (label: '입력·버튼 모서리', min: 0, max: 40, step: 1, unit: 'px'),
  'radius-16': (label: '카드 모서리', min: 0, max: 48, step: 1, unit: 'px'),
  'stroke-width-1': (label: '테두리 두께', min: 0, max: 6, step: 1, unit: 'px'),
  'size-40': (label: '컨트롤 높이', min: 24, max: 64, step: 1, unit: 'px'),
  'space-16': (label: '카드 안쪽 여백', min: 4, max: 40, step: 1, unit: 'px'),
  'text-body-medium-size': (label: '본문 크기', min: 12, max: 24, step: 1, unit: 'px'),
  'shadow-strength': (label: '그림자 강도', min: 0, max: 2, step: 0.1, unit: ''),
};

Component _tag(String tag, Map<String, String> attrs, [List<Component> children = const []]) =>
    Component.element(tag: tag, attributes: attrs, children: children);
Component _text(String value) => Component.text(value);

final _nativePresets = {
  for (final palette in SitePalette.values)
    for (final mode in CoreBrightness.values)
      '${palette == SitePalette.neutral ? 'coui' : palette.name}-${mode.name}': {
        'mode': mode.name,
        'values': _nativeColors(palette, mode),
      },
};

Map<String, String> _nativeColors(SitePalette palette, CoreBrightness mode) {
  final vars = PrimitiveCssGenerator.semanticVarsFor(palette.source ?? CouiColorPresets.source, mode);
  return {
    for (final group in _colors.values)
      for (final key in group.keys)
        key:
            '#${vars['--coui-$key']!.trim().split(RegExp(r'\s+')).map((v) => int.parse(v).toRadixString(16).padLeft(2, '0')).join()}',
  };
}

class ThemeEditorPage extends StatelessComponent {
  const ThemeEditorPage({super.key});

  @override
  Component build(BuildContext context) => Document(
    styles: docsContentTheme().styles.toList(),
    title: '$_title | CoUI',
    lang: 'ko',
    charset: 'utf-8',
    viewport: 'width=device-width, initial-scale=1',
    meta: const {'description': _description},
    head: [
      link(rel: 'stylesheet', href: '/theme-generator/editor.css'),
      script(src: '/theme-generator/editor.js', attributes: {'type': 'module'}),
      _tag(
        'script',
        {'type': 'application/json', 'id': 'editor-native-presets'},
        [RawText(jsonEncode(_nativePresets))],
      ),
    ],
    body: siteAppRoot(
      child: div(classes: 'docs te-page', [
        const SiteChromeHead(),
        a(href: '$themeEditorPath#main-content', classes: 'docs-skip-link', [_text('본문으로 건너뛰기')]),
        const SiteHeader(currentPath: themeEditorPath, highlightTab: false),
        const SiteDrawer(),
        main_(
          id: 'main-content',
          classes: 'te-main',
          attributes: {'tabindex': '-1'},
          [
            header(classes: 'te-heading', [
              div([
                h1([_text(_title)]),
                p([_text(_description)]),
              ]),
              div(classes: 'te-actions', [
                _action('share', '링크 복사'),
                _action('export', 'CSS 복사'),
              ]),
            ]),
            div(classes: 'te-workspace', [
              section(classes: 'te-preview-col', [
                div(classes: 'te-preview-top', [
                  h2([_text('미리보기')]),
                  details(classes: 'te-picker', [
                    summary(
                      attributes: {'aria-label': '테마 프리셋 선택'},
                      [
                        span(classes: 'te-palette-mark', attributes: {'data-current-mark': ''}, []),
                        span(attributes: {'data-current-preset': ''}, [_text('CoUI Light')]),
                        span(attributes: {'aria-hidden': 'true'}, [_text('⌄')]),
                      ],
                    ),
                    div(classes: 'te-preset-list', [
                      for (final group in ['CoUI', 'daisyUI'])
                        div(
                          attributes: {'role': 'group', 'aria-label': group},
                          [
                            h3([_text(group)]),
                            div(attributes: {'data-preset-group': group}, []),
                          ],
                        ),
                    ]),
                  ]),
                ]),
                _preview(),
                div(
                  classes: 'te-state-bar',
                  attributes: {'role': 'group', 'aria-label': '버튼 상태'},
                  [
                    span([_text('버튼 상태')]),
                    for (final state in [('rest', '기본'), ('hover', '호버'), ('pressed', '눌림'), ('focus', '포커스')])
                      button(
                        attributes: {
                          'type': 'button',
                          'data-preview-state': state.$1,
                          'aria-pressed': '${state.$1 == "rest"}',
                        },
                        [_text(state.$2)],
                      ),
                  ],
                ),
                details(classes: 'te-output', [
                  summary([_text('CSS 코드')]),
                  pre([
                    code(attributes: {'data-theme-css': ''}, []),
                  ]),
                ]),
              ]),
              section(classes: 'te-controls', [
                div(classes: 'te-panel-head', [
                  h2([_text('디자인 토큰')]),
                  _action('reset', '프리셋으로 복원'),
                ]),
                for (final group in _colors.entries)
                  details(
                    attributes: {if (group.key == _colors.keys.first) 'open': ''},
                    [
                      summary([_text(group.key)]),
                      for (final entry in group.value.entries) _field(entry.key, entry.value),
                    ],
                  ),
                details([
                  summary([_text('모서리·크기·효과')]),
                  for (final entry in _measures.entries) _field(entry.key, entry.value.label, entry.value),
                ]),
              ]),
            ]),
            div(
              classes: 'te-feedback',
              attributes: {'role': 'status', 'aria-live': 'polite'},
              [
                for (final msg in {
                  'copied': 'CSS를 복사했습니다.',
                  'shared': '테마 링크를 복사했습니다.',
                  'reset': '프리셋 값을 복원했습니다.',
                }.entries)
                  span(attributes: {'data-feedback': msg.key, 'hidden': ''}, [_text(msg.value)]),
              ],
            ),
            _tag(
              'dialog',
              {'class': 'te-fallback'},
              [
                h2([_text('복사할 내용')]),
                _tag('textarea', {'readonly': '', 'aria-label': '복사할 내용'}),
                _action('close', '닫기'),
              ],
            ),
          ],
        ),
      ]),
    ),
  );

  Component _action(String action, String label) =>
      button(attributes: {'type': 'button', 'data-editor-action': action}, [_text(label)]);

  Component _field(String key, String label, [_Measure? measure]) {
    final attrs = {'aria-labelledby': 'label-$key', 'aria-describedby': 'token-$key'};
    return div(
      classes: 'te-field',
      attributes: {'data-token': key, if (measure != null) 'data-unit': measure.unit},
      [
        div([
          span(id: 'label-$key', [_text(label)]),
          code(id: 'token-$key', [_text('--coui-$key')]),
        ]),
        if (measure == null)
          div(classes: 'te-color-input', [
            _tag('input', {'type': 'color', ...attrs}),
            _tag('input', {'type': 'text', 'maxlength': '7', 'autocomplete': 'off', 'spellcheck': 'false', ...attrs}),
          ])
        else
          div(classes: 'te-measure-input', [
            for (final type in ['range', 'number'])
              _tag('input', {
                'type': type,
                'min': '${measure.min}',
                'max': '${measure.max}',
                'step': '${measure.step}',
                ...attrs,
              }),
            _text(measure.unit),
          ]),
      ],
    );
  }

  Component _preview() => div(
    classes: 'te-stage',
    attributes: {'data-theme-preview': ''},
    [
      div(classes: 'te-example', [
        div(classes: 'te-example-head', [
          span(classes: 'te-avatar', [_text('C')]),
          div([
            h3([_text('프로젝트 설정')]),
            p([_text('워크스페이스 기본 설정을 관리합니다.')]),
          ]),
          span(classes: 'te-team', [_text('팀')]),
        ]),
        _tag('label', {'for': 'te-project'}, [_text('프로젝트 이름')]),
        _tag('input', {'id': 'te-project', 'value': 'CoUI Studio', 'maxlength': '80'}),
        div(classes: 'te-chips', [
          for (final pair in [('te-primary', '기본'), ('te-secondary', '보조'), ('te-tertiary', '강조')])
            span(classes: pair.$1, [_text(pair.$2)]),
        ]),
        div(classes: 'te-example-foot', [
          _tag(
            'label',
            {'class': 'te-notifications'},
            [
              _tag('input', {'type': 'checkbox', 'checked': ''}),
              _text('알림 받기'),
            ],
          ),
          button(
            classes: 'te-save',
            attributes: {'type': 'button', 'data-editor-action': 'save'},
            [
              span(attributes: {'data-save-label': ''}, [_text('변경 저장')]),
              span(attributes: {'data-saved-label': '', 'hidden': ''}, [_text('저장됨')]),
            ],
          ),
        ]),
      ]),
      div(classes: 'te-statuses', [
        for (final pair in [('info', '정보'), ('success', '성공'), ('warning', '경고'), ('error', '오류')])
          span(classes: 'te-status-${pair.$1}', [_text(pair.$2)]),
      ]),
    ],
  );
}
