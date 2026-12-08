/** Reconstruct CDP's document URL without discarding its separate fragment. */
export function cdpFrameDocumentURL(frame) {
  if (!frame || typeof frame.url !== 'string' || frame.url.includes('#') ||
      new URL(frame.url).href !== frame.url) {
    throw new Error('An exact absolute CDP frame URL without a fragment is required');
  }
  const fragment = frame.urlFragment === undefined ? '' : frame.urlFragment;
  if (typeof fragment !== 'string' || (fragment !== '' && !fragment.startsWith('#'))) {
    throw new Error('The CDP frame fragment must be absent, empty or begin with #');
  }
  const documentURL = frame.url + fragment;
  if (new URL(documentURL).href !== documentURL) {
    throw new Error('The complete CDP document URL changed during URL parsing');
  }
  return documentURL;
}
