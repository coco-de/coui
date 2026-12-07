// Restore the public palette before paint. Jaspr owns <html>'s attributes,
// so the independent preset state and its stylesheet live in <head>.
(() => {
  const settings = document.currentScript;
  const root = document.documentElement;
  const catalog = window.couiThemeCatalog;
  const adapted = catalog.custom;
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
  const fields = JSON.parse(settings.dataset.fields);
  const storageKey = 'coui:theme-editor:v1';
  function readJson(value) {
    try { return JSON.parse(value); } catch (_) { return null; }
  }
  function clean(raw) {
    const values = {};
    for (const [key, limits] of Object.entries(fields)) {
      const value = raw?.[key];
      if (!limits) {
        if (typeof value === 'string' && /^#[0-9a-f]{6}$/i.test(value)) values[key] = value.toLowerCase();
      } else if (Number.isFinite(value) && value >= limits[0] && value <= limits[1] &&
          Math.abs(value / limits[2] - Math.round(value / limits[2])) < 1e-7) {
        values[key] = value;
      }
    }
    return values;
  }
  const drafts = Object.create(null);
  let saved;
  try { saved = readJson(localStorage.getItem(storageKey)); } catch (_) {}
  for (const [old, values] of Object.entries(saved?.drafts || {})) {
    const id = Object.hasOwn(swatches, old) ? old : catalog.aliases[old];
    if (id && (!drafts[id] || old === id)) drafts[id] = clean(values);
  }
  const getDraft = id => drafts[id] || {};
  function base(id) {
    const colors = quick[id] ? catalog.brand(...quick[id]) : adapted[id]?.values;
    return {...colors, ...catalog.measures(id)};
  }
  function setDraft(raw) {
    const id = settings.dataset.selected;
    drafts[id] = clean(raw);
    saveDrafts(id);
    apply(id);
  }
  function saveDrafts(id) {
    try { localStorage.setItem(storageKey, JSON.stringify({selected:id, drafts})); } catch (_) {}
  }
  window.couiDocsTheme = {base, getDraft, setDraft, clean};
  const sheet = document.createElement('style');
  sheet.id = 'docs-preset-css';
  document.head.append(sheet);
  const get = id => Object.hasOwn(swatches, id);
  const nativeId = (palette, brightness) => (palette === 'neutral' ? 'coui' : palette) + '-' + brightness;
  const notify = () => document.dispatchEvent(new Event('docs-preset-change'));
  function apply(id) {
    const preset = native[id];
    const values = {...base(id), ...getDraft(id)};
    for (const [alias, key] of Object.entries({
      'surface-container-lowest':'surface', 'surface-container-low':'surface-container',
      'surface-bright':'surface-container', 'surface-raised':'surface-container',
      'on-surface-subtle':'on-surface-variant', 'outline-subtle':'outline-variant',
    })) {
      if (values[key]) values[alias] = values[key];
    }
    for (const size of [4, 8, 12]) {
      values['radius-' + size] = Math.round(size * values['radius-10'] / 10);
    }
    const css = Object.entries(values).map(([name,value]) => {
      const v = catalog.cssValue(name, value);
      return '--coui-' + name + ':' + v;
    });
    for (const [alias, step] of [['fast',150],['normal',200],['moderate',300]]) {
      css.push('--site-duration-' + alias + ':var(--coui-duration-' + step + ')');
    }
    sheet.textContent = 'body {\n  ' + css.join(';\n  ') + ';\n}';
    const colors = Object.fromEntries(Object.entries(values).filter(([,v]) => typeof v === 'string'));
    settings.dataset.colors = JSON.stringify(colors);
    settings.dataset.previewTheme = JSON.stringify({colors, sizeScaling:values['size-40']/40,
      radiusScaling:values['radius-16']/16, textScaling:values['text-body-medium-size']/16});
    if (preset && preset.palette !== 'neutral') settings.dataset.palette = preset.palette;
    else delete settings.dataset.palette;
    if (preset) delete settings.dataset.preset;
    else settings.dataset.preset = id;
    settings.dataset.swatches = JSON.stringify(Object.fromEntries(Object.entries(swatches).map(([name, colors]) => {
      const draft = getDraft(name);
      return [name, ['primary','secondary','tertiary','inverse-surface'].map((role, i) => draft[role] || colors[i])];
    })));
    settings.dataset.selected = id;
    settings.dataset.seed = preset ? (preset.palette === 'neutral' ? '' : preset.seed) : swatches[id][0];
    notify();
  }
  function persist(id) {
    try { localStorage.setItem(key, native[id]?.palette || 'preset:' + id); } catch (_) {}
  }
  function changeMode(to) {
    if (!modes.includes(to) || mode() === to) return;
    root.dataset.theme = to;
    try { localStorage.setItem('jaspr:theme', to); } catch (_) {}
  }
  function fromPreference(raw) {
    if (raw?.startsWith('preset:')) {
      const id = raw.slice(7);
      return get(id) ? id : catalog.aliases[id] || null;
    }
    const id = nativeId(raw, mode());
    return Object.hasOwn(native, id) ? id : get(raw) ? raw : catalog.aliases[raw] || null;
  }
  const url = new URL(location.href);
  const editorLink = /\/theme-generator\/?$/.test(url.pathname) ? url.searchParams.get('preset') : null;
  const linked = get(editorLink) ? editorLink : catalog.aliases[editorLink];
  const shared = linked || fromPreference(url.searchParams.get('palette'));
  if (linked) drafts[linked] = clean(readJson(url.searchParams.get('tokens')));
  let stored;
  try { stored = fromPreference(localStorage.getItem(key)); } catch (_) {}
  const initial = shared || stored || nativeId('neutral', mode());
  changeMode(native[initial]?.mode || adapted[initial]?.mode);
  apply(initial);
  if (shared) { persist(shared); saveDrafts(shared); }

  function syncUrl(id) {
    const current = new URL(location.href);
    if (!current.searchParams.has('palette') && !current.searchParams.has('theme')) return;
    current.searchParams.set('palette', native[id]?.palette || 'preset:' + id);
    current.searchParams.set('theme', native[id]?.mode || adapted[id]?.mode || mode());
    history.replaceState(history.state, '', current);
  }
  document.addEventListener('docs-toggle-brightness', () => {
    changeMode(mode() === 'dark' ? 'light' : 'dark');
    notify();
  });
  document.addEventListener('docs-select-preset', event => {
    const id = event.detail;
    if (!get(id)) return;
    changeMode(native[id]?.mode || adapted[id]?.mode);
    apply(id);
    persist(id);
    syncUrl(id);
    const trigger = document.querySelector('[data-style-trigger]');
    if (trigger?.getAttribute('aria-expanded') === 'true') {
      trigger.click();
      trigger.focus({preventScroll:true});
    }
    const picker = document.querySelector('.te-picker[open]');
    if (picker) {
      picker.open = false;
      picker.querySelector('summary').focus({preventScroll:true});
    }
  });
  document.addEventListener('click', e => {
    const trigger = e.target.closest('[data-style-trigger], .te-picker > summary');
    if (!trigger || (trigger.hasAttribute('data-style-trigger') && trigger.getAttribute('aria-expanded') !== 'true')) return;
    if (!settings.hasAttribute('data-picker-used')) {
      settings.dataset.pickerUsed = '';
      notify();
    }
    requestAnimationFrame(() => {
      const list = trigger.parentElement.querySelector('.site-all-swatches');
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
