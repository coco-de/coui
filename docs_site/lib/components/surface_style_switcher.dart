import 'package:coui_web/coui_web.dart';

import 'site_theme_names.dart';
import '../i18n/translations.g.dart';
import 'site_preset_swatches.dart';

/// Names shown in the header, in the order they are offered.
///
/// The label is kept separate from `id.name` on purpose: the attribute
/// value is a code identifier the stylesheet keys off, and letting a
/// display string double as that key is how the two drift apart.
const _kOptions = <({CoreSurfaceStyleId id, String label})>[
  (id: CoreSurfaceStyleId.defaultStyle, label: 'Default'),
  (id: CoreSurfaceStyleId.neoBrutalism, label: 'Neo-brutalism'),
  (id: CoreSurfaceStyleId.liquidGlass, label: 'Liquid Glass'),
  (id: CoreSurfaceStyleId.neumorphism, label: 'Neumorphism'),
  (id: CoreSurfaceStyleId.claymorphism, label: 'Claymorphism'),
];

/// A compact header popover with a CoUI theme swatch as its trigger.
///
/// Preset swatches hydrate independently. The static trigger and surface
/// style controls also work while the client bundle is loading.
class SurfaceStyleSwitcher extends StatelessComponent {
  /// Creates the switcher.
  const SurfaceStyleSwitcher({super.key});

  /// Options worth showing — the default, plus any style whose recipe
  /// actually states something.
  ///
  /// A style with a neutral recipe would render identically to the
  /// default, and an option that visibly does nothing reads as a broken
  /// control rather than as an unfinished style.
  static List<({CoreSurfaceStyleId id, String label})> get offered => _kOptions
      .where(
        (o) =>
            o.id == CoreSurfaceStyleId.defaultId ||
            !CoreSurfaceRecipe.of(o.id).colorConstraint.isIdentity ||
            !CoreSurfaceRecipe.of(o.id).geometry.isIdentity ||
            !CoreSurfaceRecipe.of(o.id).typography.isIdentity ||
            CoreSurfaceRecipe.of(o.id).surface != null,
      )
      .toList();

  @override
  Component build(BuildContext context) {
    final labels = DocsLocale.ko.translations;
    final options = offered;
    if (options.length < 2) return const Component.fragment([]);

    return Component.element(
      tag: 'div',
      attributes: const {'class': 'surface-style-switcher'},
      children: [
        Component.element(
          tag: 'button',
          attributes: {
            'type': 'button',
            'data-style-trigger': '',
            'aria-haspopup': 'true',
            'aria-expanded': 'false',
            'aria-label': labels.appearance,
          },
          children: [
            Component.element(
              tag: 'span',
              attributes: const {'inert': '', 'aria-hidden': 'true'},
              children: [const SitePresetSwatches(compact: true)],
            ),
            // An inline glyph rather than `Icon`: that renders an
            // `<iconify-icon>` which needs its script to have loaded,
            // and this control has to be legible in the first frame.
            Component.element(
              tag: 'span',
              attributes: const {
                'class': 'surface-style-caret',
                'aria-hidden': 'true',
              },
              children: [Component.text('▾')],
            ),
          ],
        ),
        Component.element(
          tag: 'div',
          attributes: {
            'class': 'surface-style-panel',
            'data-style-panel': '',
            'role': 'group',
            'aria-label': labels.appearance,
            'hidden': '',
          },
          children: [
            span(classes: 'site-theme-group-label', [Component.text(labels.colorPalette)]),
            const SitePresetSwatches(),
            span(classes: 'site-theme-group-label', [Component.text(labels.surfaceStyle)]),
            for (final option in options)
              Component.element(
                tag: 'button',
                attributes: {
                  'type': 'button',
                  'data-style-option': option.id.name,
                  // Which one is current is a pressed state, not a
                  // selection within a list: each button toggles the
                  // whole document rather than picking an item out of
                  // a set. The script keeps this in sync; the default
                  // is marked here so the control is answerable before
                  // the script runs.
                  'aria-pressed': '${option.id == CoreSurfaceStyleId.defaultId}',
                },
                children: [Component.text(option.label)],
              ),
            a(href: '/theme-generator/', classes: 'site-theme-editor-link', [Component.text('테마 편집기')]),
          ],
        ),
      ],
    );
  }
}

/// 서페이스 스타일을 복원하고, 바꾸고, 지금 것을 표시하는 스크립트.
///
/// `<head>` 에 인라인으로 있어야 한다. 복원은 프리셋 규칙이 읽는 문서 속성을
/// 쓰는데, 그것을 페인트 뒤에 하면 페이지를 옮길 때마다 기본 스타일이 먼저
/// 그려졌다가 고른 스타일로 바뀐다. 밝기의 첫 값이 island 가 아니라 인라인
/// 스크립트인 것과 같은 이유다.
///
/// 유효한 이름은 여기 적지 않고 enum 에서 읽는다 — 스타일이 추가되거나
/// 이름이 바뀌었을 때 이 스크립트가 어떤 규칙도 읽지 않는 값을 받아들이거나,
/// 이제 있는 값을 거절하는 일이 없다.
String get kSurfaceStyleScript =>
    '(function(){'
    'var K="coui-surface-style",A="$kSurfaceStyleAttribute";'
    'var D="${CoreSurfaceStyleId.defaultId.name}";'
    'var V={${SurfaceStyleSwitcher.offered.map((o) => '${o.id.name}:1').join(',')}};'
    // 기본값은 자기 이름을 쓰는 대신 속성을 지운다 — 기본 규칙이 이미 그것을
    // 그리고, 이름을 남기면 "스타일 없음" 이 두 가지로 적힌다.
    'function write(v){var d=document.documentElement;'
    'if(v===D||!V[v])d.removeAttribute(A);'
    'else d.setAttribute(A,v)}'
    // 패널 열고 닫기. `hidden` 속성 하나가 상태다 — 클래스와 속성 두 벌을
    // 두면 둘이 갈린다.
    'function panel(){'
    'return document.querySelector("[data-style-panel]")}'
    'function setOpen(o){'
    'var p=panel(),'
    't=document.querySelector("[data-style-trigger]");'
    'if(!p||!t)return;'
    'if(o)p.removeAttribute("hidden");'
    'else p.setAttribute("hidden","");'
    't.setAttribute("aria-expanded",String(o))}'
    'function mark(){'
    'var v=document.documentElement.getAttribute(A)||D,'
    'b=document.querySelectorAll("[data-style-option]");'
    'for(var i=0;i<b.length;i++){'
    'var on=b[i].getAttribute("data-style-option")===v;'
    'b[i].setAttribute("aria-pressed",String(on))}}'
    'try{var s=localStorage.getItem(K);if(s)write(s);'
    'var q=new URL(location.href).searchParams,r=q.get("style"),m=q.get("theme");'
    'if(r&&V[r]){write(r);localStorage.setItem(K,r)}'
    'if(m==="light"||m==="dark"){localStorage.setItem("$kSiteThemeStorageKey",m);'
    'document.documentElement.setAttribute("$kSiteThemeAttribute",m)}'
    '}'
    'catch(e){}'
    // 버튼은 head 시점에 아직 없다 — 생긴 뒤에 눌림 상태를 맞춘다.
    'if(document.readyState==="loading")'
    'document.addEventListener("DOMContentLoaded",mark);'
    'else mark();'
    // 위임한다 — 컨트롤은 서버가 그리고 페이지마다 다시 그려지므로, 요소마다
    // 묶으면 낡는다.
    'document.addEventListener("click",function(e){'
    'var t=e.target;if(!t||!t.closest)return;'
    'if(t.closest("[data-style-trigger]")){'
    'var p=panel();'
    'setOpen(!!(p&&p.hasAttribute("hidden")));return}'
    'var b=t.closest("[data-style-option]");'
    // 패널 밖 클릭은 닫는다. 패널 안이지만 옵션이 아닌 자리(여백)는 그대로 둔다.
    'if(!b){'
    'if(!t.closest("[data-style-panel]"))setOpen(false);'
    'return}'
    'var v=b.getAttribute("data-style-option");'
    'if(!v||!V[v])return;'
    'write(v);'
    'try{localStorage.setItem(K,v)}catch(e2){}'
    'mark();setOpen(false)'
    '});'
    'document.addEventListener("keydown",function(e){'
    'if(e.key==="Escape"&&panel()&&!panel().hidden){setOpen(false);document.querySelector("[data-style-trigger]").focus()}'
    '})'
    '})()';
