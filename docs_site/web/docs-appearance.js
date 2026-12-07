// Restore the public palette before paint. Jaspr owns <html>'s attributes,
// so the independent preset state and its stylesheet live in <head>.
(() => {
  const settings = document.currentScript;
  const root = document.documentElement;
  const adapted = window.couiDocsPresets;
  const native = JSON.parse(settings.dataset.native);
  const quick = JSON.parse(settings.dataset.quick);
  const key = 'coui-docs:palette';
  const modes = ['light', 'dark'];
  const mode = () => root.dataset.theme === 'dark' ? 'dark' : 'light';
  const swatches = {...quick};
  for (const [id, preset] of Object.entries(native)) swatches[id] = preset.swatches;
  for (const [id, {values}] of Object.entries(adapted)) {
    swatches[id] = [values.primary, values.secondary, values.tertiary, values['inverse-surface']];
  }
  settings.dataset.swatches = JSON.stringify(swatches);
  const sheet = document.createElement('style');
  sheet.id = 'docs-preset-css';
  document.head.append(sheet);
  const get = id => Object.hasOwn(swatches, id);
  const nativeId = (palette, brightness) => (palette === 'neutral' ? 'coui' : palette) + '-' + brightness;
  const notify = () => document.dispatchEvent(new Event('docs-preset-change'));
  const channels = hex => hex.slice(1).match(/../g).map(v => parseInt(v, 16));
  const foreground = hex => {
    const [r,g,b] = channels(hex).map(v => (v / 255 <= .04045 ? v / 3294.6 : ((v / 255 + .055) / 1.055) ** 2.4));
    return .2126*r + .7152*g + .0722*b > .179 ? '#000000' : '#ffffff';
  };
  function tokens(id) {
    const mix = (a, b, weight) => '#' + channels(a).map((v, i) =>
      Math.round(v * (1 - weight) + channels(b)[i] * weight).toString(16).padStart(2, '0')).join('');
    if (Object.hasOwn(quick, id)) {
      const [primary, secondary, tertiary, neutral] = quick[id];
      return {primary, secondary, tertiary, 'on-primary': foreground(primary),
        'on-secondary': foreground(secondary), 'on-tertiary': foreground(tertiary),
        'primary-hover': mix(primary, foreground(primary), .08), 'primary-pressed': mix(primary, foreground(primary), .15), 'focus-ring': primary,
        'inverse-surface': neutral, 'inverse-on-surface': foreground(neutral)};
    }
    if (!Object.hasOwn(adapted, id)) return {};
    const v = adapted[id].values;
    return {...v, 'surface-container-lowest': v.surface, 'surface-container-low': v['surface-container'],
      'surface-bright': v['surface-container'], 'surface-raised': v['surface-container'],
      'on-surface-subtle': v['on-surface-variant'], 'outline-subtle': v['outline-variant'],
      'link': v.primary};
  }
  function apply(id) {
    const preset = native[id];
    const values = tokens(id);
    const css = Object.entries(values).map(([name,value]) => {
      const v = typeof value === 'string' ? channels(value).join(' ') : value + (name === 'shadow-strength' ? '' : 'px');
      return '--coui-' + name + ':' + v;
    });
    sheet.textContent = css.length ? 'body {\n  ' + css.join(';\n  ') + ';\n}' : '';
    settings.dataset.colors = JSON.stringify(Object.fromEntries(Object.entries(values).filter(([,v]) => typeof v === 'string')));
    if (preset && preset.palette !== 'neutral') settings.dataset.palette = preset.palette;
    else delete settings.dataset.palette;
    if (preset) delete settings.dataset.preset;
    else settings.dataset.preset = id;
    settings.dataset.selected = id;
    settings.dataset.seed = preset ? (preset.palette === 'neutral' ? '' : preset.seed) : swatches[id][0];
    notify();
  }
  function persist(id) {
    try { localStorage.setItem(key, native[id]?.palette || 'preset:' + id); } catch (_) {}
  }
  function changeMode(to) {
    if (!modes.includes(to) || mode() === to) return;
    const toggle = document.querySelector('.theme-toggle');
    if (toggle && toggle.style.visibility !== 'hidden') toggle.click();
    else root.dataset.theme = to;
    try { localStorage.setItem('jaspr:theme', to); } catch (_) {}
  }
  function fromPreference(raw) {
    if (raw?.startsWith('preset:')) return get(raw.slice(7)) ? raw.slice(7) : null;
    const id = nativeId(raw, mode());
    return Object.hasOwn(native, id) ? id : get(raw) ? raw : null;
  }
  const url = new URL(location.href);
  const shared = fromPreference(url.searchParams.get('palette'));
  let stored;
  try { stored = fromPreference(localStorage.getItem(key)); } catch (_) {}
  const initial = shared || stored || nativeId('neutral', mode());
  changeMode(native[initial]?.mode || adapted[initial]?.mode);
  apply(initial);
  if (shared) persist(shared);

  function syncUrl(id) {
    const current = new URL(location.href);
    if (!current.searchParams.has('palette') && !current.searchParams.has('theme')) return;
    current.searchParams.set('palette', native[id]?.palette || 'preset:' + id);
    current.searchParams.set('theme', native[id]?.mode || adapted[id]?.mode || mode());
    history.replaceState(history.state, '', current);
  }
  document.addEventListener('docs-select-preset', event => {
    const id = event.detail;
    if (!get(id)) return;
    changeMode(native[id]?.mode || adapted[id]?.mode);
    apply(id);
    persist(id);
    syncUrl(id);
    const trigger = document.querySelector('[data-style-trigger]');
    if (trigger?.getAttribute('aria-expanded') === 'true') trigger.click();
    trigger?.focus({preventScroll: true});
  });
  document.addEventListener('click', e => {
    const trigger = e.target.closest('[data-style-trigger]');
    if (trigger?.getAttribute('aria-expanded') !== 'true') return;
    if (!settings.hasAttribute('data-picker-used')) {
      settings.dataset.pickerUsed = '';
      notify();
    }
    requestAnimationFrame(() => {
      const list = document.querySelector('.site-all-swatches');
      const current = list?.querySelector('[aria-pressed="true"]');
      if (!current) return;
      const delta = current.getBoundingClientRect().top - list.getBoundingClientRect().top;
      if (delta < 0 || delta + current.offsetHeight > list.clientHeight) {
        list.scrollTop += delta - (list.clientHeight - current.offsetHeight) / 2;
      }
    });
  });
  new MutationObserver(() => {
    const id = settings.dataset.selected;
    const fixedMode = native[id]?.mode || adapted[id]?.mode;
    if (fixedMode && fixedMode !== mode()) {
      const next = nativeId(native[id]?.palette || 'neutral', mode());
      apply(next); persist(next); syncUrl(next);
    }
  }).observe(root, {attributes:true, attributeFilter:['data-theme']});
})();
