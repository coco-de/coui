// Apply the same Slang output used by the static URLs to the current document.
// Keep interactive elements mounted while translating their text and labels.
(() => {
  const picker = document.querySelector('.site-language');
  if (!picker) return;
  const root = document.documentElement;
  const path = location.pathname.replace(/^\/(en|ko)(?=\/|$)/, '').replace(/(?:index\.html|\/?$)/, '/').replace(/\/+/g, '/');
  let catalog;
  let request = 0;
  const save = lang => { try { localStorage.setItem('coui-docs:language', lang); } catch (_) {} };
  const close = () => { picker.open = false; picker.querySelector('summary').focus({preventScroll: true}); };

  function loadCatalog() {
    catalog ??= fetch(picker.dataset.languageCatalog).then(response => {
      if (!response.ok) throw new Error('Language catalog unavailable');
      return response.json();
    }).catch(error => {
      catalog = null;
      throw error;
    });
    return catalog;
  }
  picker.addEventListener('toggle', () => {
    if (picker.open && picker.dataset.languageCatalog) loadCatalog().catch(() => {});
  });

  function readingAnchor() {
    const main = document.querySelector('main');
    if (!main || !window.scrollY) return null;
    const rect = main.getBoundingClientRect();
    const x = Math.max(1, Math.min(innerWidth - 1, rect.left + rect.width / 2));
    const header = document.querySelector('.site-gnb')?.getBoundingClientRect().bottom || 0;
    for (let y = Math.max(0, header) + 8; y < innerHeight * .75; y += 12) {
      const hit = document.elementFromPoint(x, y);
      if (!hit || !main.contains(hit)) continue;
      // A sample can land in the margin above a heading, especially on
      // mobile. The enclosing section may start several screens earlier.
      const block = hit.closest('p, li, tr, pre, h1, h2, h3, h4, h5, h6, figure');
      if (block && main.contains(block)) return {node: block, top: block.getBoundingClientRect().top};
      const label = hit.closest('[data-lang-node]');
      if (label && main.contains(label) && label.getBoundingClientRect().height < innerHeight / 2) {
        return {node: label, top: label.getBoundingClientRect().top};
      }
    }
    return null;
  }

  function updateNode(node, before, after) {
    for (const [name, value] of Object.entries(after.attributes || {})) {
      if (node.getAttribute(name) === before.attributes?.[name]) node.setAttribute(name, value);
    }
    if (!after.parts) return;
    if (node.hasAttribute('data-lang-inline')) {
      const slots = new Map(Array.from(node.children, child => [Number(child.dataset.langSlot), child]));
      if (after.parts.every(part => typeof part === 'string' || slots.has(part))) {
        node.replaceChildren(...after.parts.map(part => typeof part === 'string' ? part : slots.get(part)));
      }
    } else {
      const texts = Array.from(node.childNodes).filter(child => child.nodeType === Node.TEXT_NODE && child.data.trim());
      if (texts.length === after.parts.length) texts.forEach((text, i) => {
        if (text.data === before.parts?.[i]) text.data = after.parts[i];
      });
    }
  }

  function apply(states, lang, url) {
    const previous = root.lang;
    const anchor = readingAnchor();
    const initialY = window.scrollY;
    const target = states[lang];
    for (const node of document.querySelectorAll('[data-lang-node]')) {
      const id = node.dataset.langNode;
      if (target.nodes[id] && states[previous].nodes[id]) updateNode(node, states[previous].nodes[id], target.nodes[id]);
    }
    // Canonical and Open Graph URLs, internal navigation and embedded documents
    // move with the locale. Keep independently shareable language links as-is.
    for (const link of document.querySelectorAll('a[href^="/"],iframe[src^="/"]')) {
      if (link.hasAttribute('data-docs-language')) continue;
      const key = link.localName === 'a' ? 'href' : 'src';
      const value = link.getAttribute(key);
      if (value.startsWith('/' + previous + '/')) link.setAttribute(key, '/' + lang + value.slice(previous.length + 1));
    }
    const canonical = document.querySelector('link[hreflang="' + lang + '"]')?.href;
    if (canonical) {
      document.querySelector('link[rel="canonical"]')?.setAttribute('href', canonical);
      document.querySelector('meta[property="og:url"]')?.setAttribute('content', canonical);
    }
    document.querySelector('meta[property="og:locale"]')?.setAttribute('content', lang === 'ko' ? 'ko_KR' : 'en_US');
    for (const link of picker.querySelectorAll('[hreflang]')) {
      if (link.hreflang === lang) link.setAttribute('aria-current', 'true');
      else link.removeAttribute('aria-current');
    }
    history.replaceState(history.state, '', url);
    root.lang = lang;
    document.getElementById('docs-shell-messages').textContent = JSON.stringify(target.shell);
    document.dispatchEvent(new CustomEvent('docs-language-change', {detail: {lang, shell: target.shell}}));
    // Measure after text has reflowed. Browser scroll anchoring may already
    // have compensated for part of the height difference.
    if (anchor) window.scrollBy({top: anchor.node.getBoundingClientRect().top - anchor.top, behavior: 'instant'});
    else window.scrollTo({top: initialY, behavior: 'instant'});
  }

  picker.addEventListener('click', async event => {
    const link = event.target.closest('a[data-docs-language]');
    if (!link || !picker.dataset.languageCatalog || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    const id = ++request;
    const lang = link.hreflang;
    const url = new URL(location.href);
    url.pathname = '/' + lang + path;
    close();
    save(lang);
    if (lang === root.lang) return;
    try {
      const states = await loadCatalog();
      if (id === request) apply(states, lang, url);
    } catch (_) {
      if (id === request) location.assign(url);
    }
  });
})();
