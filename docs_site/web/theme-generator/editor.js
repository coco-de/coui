const adapted = window.couiDocsPresets;

const page = document.querySelector('.te-main');
const stage = page.querySelector('[data-theme-preview]');
const picker = page.querySelector('.te-picker');
const native = JSON.parse(document.getElementById('editor-native-presets').textContent);
const presets = { ...native, ...adapted };
const storageKey = 'coui:theme-editor:v1';
const fields = new Map();
const defaults = {};
const swatchKeys = ['on-surface', 'primary', 'secondary', 'tertiary'];
const hex = /^#[0-9a-f]{6}$/i;
const css = getComputedStyle(document.documentElement);
const rem = parseFloat(css.fontSize);
for (const row of page.querySelectorAll('[data-token]')) {
  const key = row.dataset.token;
  const inputs = [...row.querySelectorAll('input')];
  const color = inputs[0].type === 'color';
  fields.set(key, { inputs, color, unit: row.dataset.unit || '' });
  if (!color) {
    // The kit uses var(--coui-shadow-strength, 1) until a surface style sets it.
    const raw = css.getPropertyValue('--coui-' + key).trim() || (key === 'shadow-strength' ? '1' : '');
    defaults[key] = parseFloat(raw) * (raw.endsWith('rem') ? rem : 1);
  }
}

function safeValues(raw) {
  const values = {};
  for (const [key, field] of fields) {
    const value = raw?.[key];
    if (field.color) {
      if (typeof value === 'string' && hex.test(value)) values[key] = value.toLowerCase();
    } else {
      const control = field.inputs[0];
      if (typeof value === 'number' && Number.isFinite(value) && value >= +control.min && value <= +control.max &&
          Math.abs(value / +control.step - Math.round(value / +control.step)) < 1e-7) values[key] = value;
    }
  }
  return values;
}
function readJson(raw) {
  try { return JSON.parse(raw); } catch (_) { return null; }
}
let saved;
try { saved = readJson(localStorage.getItem(storageKey)); } catch (_) {}
const drafts = Object.create(null);
for (const name of Object.keys(presets)) drafts[name] = safeValues(saved?.drafts?.[name]);
const url = new URL(location.href);
const linked = url.searchParams.get('preset');
const activePalette = document.getElementById('docs-appearance')?.dataset.palette || 'coui';
const currentMode = document.documentElement.dataset.theme === 'dark' ? 'dark' : 'light';
let selected = Object.hasOwn(presets, linked) ? linked :
  Object.hasOwn(presets, saved?.selected) ? saved.selected : (document.getElementById('docs-appearance')?.dataset.preset || activePalette + '-' + currentMode);
if (!Object.hasOwn(presets, selected)) selected = 'coui-' + currentMode;
if (selected === linked) drafts[selected] = safeValues(readJson(url.searchParams.get('tokens')));

const baseValues = () => ({ ...defaults, ...presets[selected].values });
const values = () => ({ ...baseValues(), ...drafts[selected] });
function nameOf(key) {
  if (!Object.hasOwn(native, key)) return key;
  return key.split('-').map(word => word === 'coui' ? 'CoUI' : word[0].toUpperCase() + word.slice(1)).join(' ');
}
function setMark(mark, palette) {
  mark.style.backgroundColor = palette.surface;
  mark.replaceChildren(...swatchKeys.map(key => {
    const dot = document.createElement('i');
    dot.style.backgroundColor = palette[key];
    return dot;
  }));
}
const options = new Map();
for (const [name, preset] of Object.entries(presets)) {
  const group = Object.hasOwn(native, name) ? 'CoUI' : 'daisyUI';
  const option = document.createElement('button');
  option.type = 'button';
  option.dataset.preset = name;
  const mark = document.createElement('span');
  mark.className = 'te-palette-mark';
  mark.setAttribute('aria-hidden', 'true');
  setMark(mark, {...preset.values, ...drafts[name]});
  option.append(mark, document.createTextNode(nameOf(name)));
  page.querySelector('[data-preset-group="' + group + '"]').append(option);
  options.set(name, option);
}

function stateUrl() {
  const current = new URL(location.href);
  current.searchParams.set('preset', selected);
  if (Object.keys(drafts[selected]).length) current.searchParams.set('tokens', JSON.stringify(drafts[selected]));
  else current.searchParams.delete('tokens');
  return current;
}
function remember() {
  try { localStorage.setItem(storageKey, JSON.stringify({selected, drafts})); } catch (_) {}
}
function syncUrl() {
  try { history.replaceState(history.state, '', stateUrl()); } catch (_) {}
}

function render(active) {
  const theme = values();
  const mode = presets[selected].mode;
  stage.style.colorScheme = mode;
  const lines = ['.coui-custom-theme {', '  color-scheme: ' + mode + ';'];
  for (const [key, field] of fields) {
    const value = theme[key];
    const cssValue = field.color ? value.slice(1).match(/../g).map(channel => parseInt(channel, 16)).join(' ') : value + field.unit;
    stage.style.setProperty('--coui-' + key, cssValue);
    lines.push('  --coui-' + key + ': ' + cssValue + ';');
    for (const input of field.inputs) {
      if (input !== active) input.value = value;
      input.removeAttribute('aria-invalid');
    }
  }
  page.querySelector('[data-theme-css]').textContent = [...lines, '}'].join('\n');
  page.querySelector('[data-current-preset]').textContent = nameOf(selected);
  setMark(page.querySelector('[data-current-mark]'), theme);
  setMark(options.get(selected).firstElementChild, theme);
  for (const [name, option] of options) option.setAttribute('aria-pressed', String(name === selected));
}
render();

let feedbackTimer;
function feedback(name) {
  clearTimeout(feedbackTimer);
  for (const item of page.querySelectorAll('[data-feedback]')) item.hidden = item.dataset.feedback !== name;
  feedbackTimer = setTimeout(() => page.querySelector('[data-feedback="' + name + '"]').hidden = true, 2200);
}
const closePicker = () => {
  picker.open = false;
  picker.querySelector('summary').focus({preventScroll:true});
};
picker.addEventListener('click', event => {
  const option = event.target.closest('button[data-preset]');
  if (!option) return;
  selected = option.dataset.preset;
  render(); remember(); syncUrl(); closePicker();
});
picker.addEventListener('toggle', () => {
  if (!picker.open) return;
  const selectedOption = options.get(selected);
  const list = picker.querySelector('.te-preset-list');
  list.scrollTop += selectedOption.getBoundingClientRect().top - list.getBoundingClientRect().top - list.clientHeight / 2;
});
document.addEventListener('click', e => { if (picker.open && !picker.contains(e.target)) picker.open = false; });
picker.addEventListener('keydown', e => { if (e.key === 'Escape' && picker.open) closePicker(); });

page.addEventListener('input', e => {
  const input = e.target;
  const row = input.closest('[data-token]');
  if (!row) return;
  const key = row.dataset.token;
  const field = fields.get(key);
  const raw = field.color ? input.value : input.valueAsNumber;
  const value = safeValues({[key]:raw})[key];
  if (value === undefined) { input.setAttribute('aria-invalid','true'); return; }
  if (value === baseValues()[key]) delete drafts[selected][key];
  else drafts[selected][key] = value;
  render(input);
  remember();
});
page.addEventListener('change', e => { if (e.target.closest('[data-token]')) syncUrl(); });
page.addEventListener('focusout', e => {
  if (e.target.getAttribute('aria-invalid') === 'true') render();
});
let savedTimer;
page.addEventListener('click', async e => {
  const state = e.target.closest('[data-preview-state]');
  if (state) {
    stage.dataset.buttonState = state.dataset.previewState;
    for (const option of page.querySelectorAll('[data-preview-state]')) option.setAttribute('aria-pressed', String(option === state));
    return;
  }
  const action = e.target.closest('[data-editor-action]')?.dataset.editorAction;
  if (!action) return;
  if (action === 'reset') {
    drafts[selected] = {};
    render(); remember(); syncUrl(); feedback('reset');
  } else if (action === 'save') {
    const label = page.querySelector('[data-save-label]');
    const saved = page.querySelector('[data-saved-label]');
    label.hidden = true; saved.hidden = false;
    clearTimeout(savedTimer);
    savedTimer = setTimeout(() => { label.hidden = false; saved.hidden = true; }, 1600);
  } else if (action === 'close') {
    page.querySelector('dialog').close();
  } else if (action === 'export' || action === 'share') {
    const text = action === 'export' ? page.querySelector('[data-theme-css]').textContent : stateUrl().href;
    try {
      await navigator.clipboard.writeText(text);
      feedback(action === 'export' ? 'copied' : 'shared');
    } catch (_) {
      const dialog = page.querySelector('dialog');
      const field = dialog.querySelector('textarea');
      field.value = text;
      dialog.showModal(); field.select();
    }
  }
});
