const catalog = window.couiThemeCatalog;
const theme = window.couiDocsTheme;
const appearance = document.getElementById('docs-appearance');
const page = document.querySelector('.te-main');
const stage = page.querySelector('[data-theme-preview]');
const picker = page.querySelector('.te-picker');
const native = JSON.parse(document.getElementById('editor-native-presets').textContent);
const fields = new Map();
for (const row of page.querySelectorAll('[data-token]')) {
  const inputs = [...row.querySelectorAll('input')];
  fields.set(row.dataset.token, {inputs, color:inputs[0].type === 'color'});
}
let selected = appearance.dataset.selected;
const mode = () => native[selected]?.mode || catalog.custom[selected]?.mode || document.documentElement.dataset.theme;
const baseValues = () => ({
  ...(native[selected] || native['coui-' + mode()]).values,
  ...theme.base(selected),
});
const values = () => ({...baseValues(), ...theme.getDraft(selected)});
function stateUrl() {
  const current = new URL(location.href);
  current.searchParams.set('preset', selected);
  current.searchParams.set('theme', mode());
  if (Object.keys(theme.getDraft(selected)).length) current.searchParams.set('tokens', JSON.stringify(theme.getDraft(selected)));
  else current.searchParams.delete('tokens');
  return current;
}
function syncUrl() {
  try { history.replaceState(history.state, '', stateUrl()); } catch (_) {}
}

function render(active) {
  const current = values();
  const brightness = mode();
  stage.style.colorScheme = brightness;
  const lines = ['.coui-custom-theme {', '  color-scheme: ' + brightness + ';'];
  for (const [key, field] of fields) {
    const value = current[key];
    const cssValue = catalog.cssValue(key,value);
    stage.style.setProperty('--coui-' + key, cssValue);
    lines.push('  --coui-' + key + ': ' + cssValue + ';');
    for (const input of field.inputs) {
      if (input !== active) input.value = value;
      input.removeAttribute('aria-invalid');
    }
  }
  page.querySelector('[data-theme-css]').textContent = [...lines, '}'].join('\n');
}
render();
document.addEventListener('docs-preset-change', () => {
  if (selected === appearance.dataset.selected) return;
  selected = appearance.dataset.selected;
  render();
  syncUrl();
});
if (new URL(location.href).searchParams.has('preset')) syncUrl();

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
document.addEventListener('click', e => { if (picker.open && !picker.contains(e.target)) picker.open = false; });
picker.addEventListener('keydown', e => { if (e.key === 'Escape' && picker.open) closePicker(); });

page.addEventListener('input', e => {
  const input = e.target;
  const row = input.closest('[data-token]');
  if (!row) return;
  const key = row.dataset.token;
  const field = fields.get(key);
  const raw = field.color ? input.value : input.valueAsNumber;
  const value = theme.clean({[key]:raw})[key];
  if (value === undefined) { input.setAttribute('aria-invalid','true'); return; }
  const draft = {...theme.getDraft(selected)};
  if (value === baseValues()[key]) delete draft[key];
  else draft[key] = value;
  theme.setDraft(draft);
  render(input);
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
    theme.setDraft({});
    render(); syncUrl(); feedback('reset');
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
