// Restore before first paint. The public URL can also describe a shared palette.
(() => {
  // Jaspr reconciles all <html> attributes whenever an island redraws.
  // Keep this independent preference on the stylesheet controller in <head>.
  const settings = document.currentScript;
  const key = 'coui-docs:palette';
  const palettes = settings.dataset.palettes.split(' ');
  const url = new URL(location.href);
  const shared = url.searchParams.get('palette');
  let selected = palettes.includes(shared) ? shared : 'neutral';
  try {
    if (palettes.includes(shared)) localStorage.setItem(key, shared);
    else if (palettes.includes(localStorage.getItem(key))) selected = localStorage.getItem(key);
  } catch (_) {}
  function mark() {
    if (selected === 'neutral') settings.removeAttribute('data-palette');
    else settings.dataset.palette = selected;
    for (const option of document.querySelectorAll('[data-palette-option]')) {
      option.setAttribute('aria-pressed', String(option.dataset.paletteOption === selected));
    }
  }
  mark();
  document.addEventListener('DOMContentLoaded', mark);
  document.addEventListener('click', event => {
    const option = event.target.closest('[data-palette-option]');
    if (!option || !palettes.includes(option.dataset.paletteOption)) return;
    selected = option.dataset.paletteOption;
    try { localStorage.setItem(key, selected); } catch (_) {}
    const current = new URL(location.href);
    if (current.searchParams.has('palette')) {
      current.searchParams.set('palette', selected);
      history.replaceState(history.state, '', current);
    }
    mark();
    const trigger = document.querySelector('[data-style-trigger]');
    trigger.click();
    trigger.focus({preventScroll: true});
  });
})();
