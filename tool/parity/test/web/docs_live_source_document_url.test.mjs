import test from 'node:test';
import assert from 'node:assert/strict';
import {cdpFrameDocumentURL} from '../../src/web/docs_live_source_document_url.mjs';

// Protocol/data regression only: no browser, mounted source or authority claim.
// Ego's actual Page.getFrameTree probe returned these separate URL fields.
const base = 'file:///tmp/coui-frame-probe.html';
const fragment = '#root-frame-fragment-probe=preserve-exact-value';

test('CDP separate fragment reconstructs the exact complete document URL', () => {
  assert.equal(cdpFrameDocumentURL({url: base, urlFragment: fragment}), base + fragment);
  assert.notEqual(base, base + fragment);
});

test('absent and empty protocol fragments retain the exact base URL', () => {
  assert.equal(cdpFrameDocumentURL({url: base}), base);
  assert.equal(cdpFrameDocumentURL({url: base, urlFragment: ''}), base);
  assert.equal(cdpFrameDocumentURL({url: base, urlFragment: '#'}), base + '#');
});

test('changed or removed fragment cannot match the selected complete document', () => {
  const expected = base + fragment;
  assert.notEqual(cdpFrameDocumentURL({url: base, urlFragment: '#changed'}), expected);
  assert.notEqual(cdpFrameDocumentURL({url: base}), expected);
  assert.notEqual(cdpFrameDocumentURL({url: base, urlFragment: ''}), expected);
});

test('a changed base is still rejected by exact complete document comparison', () => {
  assert.notEqual(cdpFrameDocumentURL({url: base + '.other', urlFragment: fragment}),
    base + fragment);
});

test('invalid fragment types or missing hash are not coerced or repaired', () => {
  for (const urlFragment of [null, 1, {}, [], 'no-hash', ' #with-space', '#bad\nvalue']) {
    assert.throws(() => cdpFrameDocumentURL({url: base, urlFragment}));
  }
});

test('missing, relative, noncanonical or already fragmented bases fail closed', () => {
  for (const frame of [null, {}, {url: 1}, {url: '/relative'},
    {url: base + '#already'}, {url: 'https://EXAMPLE.COM/path'},
    {url: 'https://example.com/with space'}]) {
    assert.throws(() => cdpFrameDocumentURL(frame));
  }
});
