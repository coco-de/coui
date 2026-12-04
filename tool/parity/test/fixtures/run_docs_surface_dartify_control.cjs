const fs = require('node:fs');
const path = require('node:path');

const [bookPath, manifestPath, compiledPath] = process.argv.slice(2);
if (!bookPath || !manifestPath || !compiledPath) {
  throw new Error('Required: request book, original manifest, compiled control');
}
globalThis.__DOCS_SURFACE_BOUNDARY_BOOK__ = JSON.parse(fs.readFileSync(bookPath, 'utf8'));
globalThis.__DOCS_SURFACE_BOUNDARY_MANIFEST__ = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
globalThis.__DOCS_SURFACE_BOUNDARY_MANIFEST_BYTES__ = Array.from(fs.readFileSync(manifestPath));
require(path.resolve(compiledPath));
