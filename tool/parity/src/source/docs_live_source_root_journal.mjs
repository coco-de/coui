import { constants as bufferConstants } from 'node:buffer';
import { createHash, randomUUID } from 'node:crypto';
import { constants } from 'node:fs';
import * as fs from 'node:fs/promises';
import path from 'node:path';
import { isDeepStrictEqual } from 'node:util';

const namespace = 'docs-live-source-control-v1';
const gates = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved',
  'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'];
const unproved = Object.freeze(Object.fromEntries(gates.map((key) => [key, false])));
const originalBodyGateNames = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'pairEligible',
  'numericComparisonEligible', 'sharedFrameProved', 'cropCorrespondenceProved', 'wholePaintExtentProved'];
const sha = (bytes) => createHash('sha256').update(bytes).digest('hex');
const text = (value) => typeof value === 'string' && value.length > 0;
const digest = (value, length = 64) => typeof value === 'string' &&
  new RegExp(`^[a-f0-9]{${length}}$`).test(value);
const errorText = (error) => `${error?.name ?? 'Error'}: ${error?.message ?? String(error)}`;
const requireValue = (value, message) => { if (!value) throw new Error(message); };

function closed(value, keys, name) {
  requireValue(value !== null && typeof value === 'object' && !Array.isArray(value) &&
    Object.keys(value).length === keys.length && keys.every((key) => Object.hasOwn(value, key)),
  `Closed ${name} required.`);
}

// No getters, callbacks, prototypes, nonfinite values, sparse arrays or cycles.
// Limits are selected by Root before acquisition, not expanded after a failure.
function jsonData(value, limits) {
  const pending = [{ value, depth: 0 }];
  const ancestors = new Set();
  let nodes = 0, stringBytes = 0;
  while (pending.length) {
    const item = pending.pop();
    if (item.leave) { ancestors.delete(item.value); continue; }
    requireValue(++nodes <= limits.maxJSONNodes && item.depth <= limits.maxJSONDepth,
      'JSON node/depth budget exceeded.');
    const current = item.value;
    if (current === null || typeof current === 'boolean') continue;
    if (typeof current === 'string') {
      stringBytes += Buffer.byteLength(current, 'utf8');
      requireValue(stringBytes <= limits.maxFileBytes, 'JSON string budget exceeded.');
      continue;
    }
    if (typeof current === 'number') {
      requireValue(Number.isFinite(current) && (!Number.isInteger(current) || Number.isSafeInteger(current)),
        'Finite safe JSON number required.');
      continue;
    }
    requireValue(typeof current === 'object' && !ancestors.has(current) &&
      Object.getOwnPropertySymbols(current).length === 0, 'Plain acyclic JSON required.');
    const array = Array.isArray(current);
    requireValue(array || [Object.prototype, null].includes(Object.getPrototypeOf(current)),
      'Plain JSON object required.');
    const descriptors = Object.getOwnPropertyDescriptors(current);
    const keys = Object.getOwnPropertyNames(current).filter((key) => !(array && key === 'length'));
    requireValue(!array || keys.length === current.length &&
      keys.every((key, index) => key === String(index)), 'Dense JSON array required.');
    ancestors.add(current);
    pending.push({ value: current, leave: true });
    for (const key of keys) {
      const descriptor = descriptors[key];
      requireValue(Object.hasOwn(descriptor, 'value') && descriptor.enumerable,
        'JSON accessors/nonenumerable properties are forbidden.');
      stringBytes += Buffer.byteLength(key, 'utf8');
      requireValue(stringBytes <= limits.maxFileBytes, 'JSON key budget exceeded.');
      pending.push({ value: descriptor.value, depth: item.depth + 1 });
    }
  }
}

function frozenCopy(value) {
  const result = JSON.parse(JSON.stringify(value));
  const pending = [result];
  while (pending.length) {
    const item = pending.pop();
    if (item !== null && typeof item === 'object') {
      for (const child of Object.values(item)) pending.push(child);
      Object.freeze(item);
    }
  }
  return result;
}

function encode(value, limits) {
  jsonData(value, limits);
  const result = Buffer.from(`${JSON.stringify(value)}\n`, 'utf8');
  requireValue(result.length <= limits.maxFileBytes, 'JSON file byte budget exceeded.');
  return result;
}

function parse(bytes, limits) {
  requireValue(bytes.length <= limits.maxFileBytes, 'JSON file byte budget exceeded.');
  const value = JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(bytes));
  jsonData(value, limits);
  return value;
}

function fileReference(value) {
  closed(value, ['path', 'sha256', 'bytes', 'mode'], 'file reference');
  requireValue(text(value.path) && path.isAbsolute(value.path) && digest(value.sha256) &&
    Number.isSafeInteger(value.bytes) && value.bytes >= 0 && /^0o[0-7]{3,4}$/.test(value.mode),
  'Pinned absolute file reference required.');
}

async function readFile(target, maximum) {
  const before = await fs.lstat(target, { bigint: true });
  requireValue(before.isFile() && !before.isSymbolicLink() && before.size <= BigInt(maximum),
    'Bounded regular file required.');
  const handle = await fs.open(target, constants.O_RDONLY | constants.O_NOFOLLOW);
  let primary, bytes;
  try {
    const opened = await handle.stat({ bigint: true });
    requireValue(opened.dev === before.dev && opened.ino === before.ino, 'Opened file changed.');
    const chunks = [];
    let total = 0;
    while (true) {
      const chunk = Buffer.alloc(Math.min(65536, maximum + 1 - total));
      const result = await handle.read(chunk, 0, chunk.length, null);
      if (result.bytesRead === 0) break;
      total += result.bytesRead;
      requireValue(total <= maximum, 'File grew beyond byte budget.');
      chunks.push(chunk.subarray(0, result.bytesRead));
    }
    bytes = Buffer.concat(chunks, total);
  } catch (error) { primary = error; }
  try { await handle.close(); } catch (error) { primary ??= error; }
  if (primary) throw primary;
  const after = await fs.lstat(target, { bigint: true });
  requireValue(before.dev === after.dev && before.ino === after.ino &&
    before.mode === after.mode && before.size === after.size &&
    before.mtimeNs === after.mtimeNs && before.ctimeNs === after.ctimeNs &&
    bytes.length === Number(after.size), 'File changed during bounded read.');
  return { bytes, ref: { path: target, sha256: sha(bytes), bytes: bytes.length,
    mode: `0o${(Number(after.mode) & 0o7777).toString(8)}` } };
}

async function pinned(value, limits) {
  fileReference(value);
  const result = await readFile(value.path, limits.maxFileBytes);
  requireValue(isDeepStrictEqual(result.ref, value), 'Pinned file bytes or metadata changed.');
  return result;
}

async function absent(target) {
  try { await fs.lstat(target); return false; }
  catch (error) { if (error.code === 'ENOENT') return true; throw error; }
}

async function physicalFuture(target) {
  if (!(await absent(target))) return fs.realpath(target);
  const parent = path.dirname(target);
  requireValue(parent !== target, 'Physical ancestor required.');
  return path.join(await physicalFuture(parent), path.basename(target));
}

function overlaps(a, b) {
  const contains = (left, right) => {
    const value = path.relative(left, right);
    return value === '' || value !== '..' && !value.startsWith(`..${path.sep}`) && !path.isAbsolute(value);
  };
  return contains(a, b) || contains(b, a);
}

async function syncDirectory(target) {
  const handle = await fs.open(target, 'r');
  let primary;
  try { await handle.sync(); } catch (error) { primary = error; }
  try { await handle.close(); } catch (error) { primary ??= error; }
  if (primary) throw primary;
}

function falseGates(value) {
  requireValue(gates.every((key) => value[key] === false), 'Historical data cannot promote proof gates.');
}

function originalBodyGates(value) {
  requireValue(originalBodyGateNames.every((key) => value[key] === false) &&
    !Object.hasOwn(value, 'constraintCorrespondenceProved') &&
    !Object.hasOwn(value, 'textScaleEquivalenceProved'),
  'Original body book/case seven-gate schema changed.');
}

/** Root-selected filesystem/data writer. No endpoint, controller or verifier is
 * accepted here. The existing Web worker supplies actual CDP exchange data.
 * Native peer admission and a native wire adapter remain external Root work.
 * File fsync, close and directory fsync are required; hardware power-loss
 * durability and source authentication are never inferred from these records.
 */
export async function createDocsLiveSourceRootJournal(options) {
  closed(options, ['outputDirectory', 'protectedPaths', 'manifestRef', 'bodyBookRef',
    'run', 'roster', 'limits'], 'Root journal setup');
  const limits = { ...options.limits };
  closed(limits, ['maxFileBytes', 'maxJSONDepth', 'maxJSONNodes'], 'Root parsing limits');
  requireValue(Object.values(limits).every((value) => Number.isSafeInteger(value) && value > 0) &&
    limits.maxFileBytes < bufferConstants.MAX_LENGTH, 'Explicit Root byte/depth/node limits required.');
  jsonData(options.run, limits); jsonData(options.roster, limits);
  const run = frozenCopy(options.run), roster = frozenCopy(options.roster);
  closed(run, ['runId', 'sourceHead', 'sourceTree', 'manifestSha256', 'bodyBookSha256', 'profile'], 'Root run');
  requireValue(text(run.runId) && digest(run.sourceHead, 40) && digest(run.sourceTree, 40) &&
    digest(run.manifestSha256) && digest(run.bodyBookSha256) && text(run.profile), 'Root run declarations required.');
  const absolute = (value) => {
    requireValue(text(value) && path.isAbsolute(value), 'Absolute protected/output paths required.');
    return path.normalize(value);
  };
  const output = absolute(options.outputDirectory);
  requireValue(Array.isArray(options.protectedPaths) && options.protectedPaths.length > 0,
    'Protected source/input paths required.');
  const protectedPaths = options.protectedPaths.map(absolute);
  jsonData(options.manifestRef, limits); jsonData(options.bodyBookRef, limits);
  const manifestRef = frozenCopy(options.manifestRef), bodyBookRef = frozenCopy(options.bodyBookRef);
  fileReference(manifestRef); fileReference(bodyBookRef);
  requireValue(run.manifestSha256 === manifestRef.sha256 && run.bodyBookSha256 === bodyBookRef.sha256,
    'Root run must pin the actual original input bytes.');
  const manifest = parse((await pinned(manifestRef, limits)).bytes, limits);
  const book = parse((await pinned(bodyBookRef, limits)).bytes, limits);
  closed(manifest, ['entries'], 'whole manifest');
  requireValue(book.schemaVersion === 1 && book.kind === 'original-variant-row-body-book' &&
    Array.isArray(manifest.entries) && Array.isArray(book.cases) &&
    Array.isArray(book.originalRequestBook?.requests) && Array.isArray(roster) && roster.length > 0 &&
    [manifest.entries, book.cases, book.originalRequestBook.requests].every((rows) => rows.length === roster.length) &&
    book.originalRequestBook.manifestSha256 === manifestRef.sha256, 'Whole original ordered books required.');
  originalBodyGates(book);
  const keys = new Set();
  for (const [slot, row] of roster.entries()) {
    closed(row, ['originalKey', 'slot', 'request', 'requestValueSha256', 'fieldOrder', 'unsupportedReason'], 'Root roster row');
    const original = book.cases[slot], request = book.originalRequestBook.requests[slot];
    requireValue(row.slot === slot && text(row.originalKey) && !keys.has(row.originalKey) &&
      digest(row.requestValueSha256) && Array.isArray(row.fieldOrder) && row.fieldOrder.length === 17 &&
      new Set(row.fieldOrder).size === 17 && row.fieldOrder.every(text) &&
      (row.unsupportedReason === null || text(row.unsupportedReason)), 'Exact original roster ordinal required.');
    requireValue(original.key === row.originalKey && manifest.entries[slot].key === row.originalKey &&
      original.originalRequestValueSha256 === row.requestValueSha256 &&
      original.supportsBody === (row.unsupportedReason === null) &&
      original.unsupportedReason === row.unsupportedReason &&
      isDeepStrictEqual(original.originalDescriptor, manifest.entries[slot]) &&
      isDeepStrictEqual(request.descriptor, manifest.entries[slot]) &&
      isDeepStrictEqual(row.request, request) &&
      isDeepStrictEqual(Object.keys(request.dependencies), row.fieldOrder) &&
      request.identity.sourceHead === run.sourceHead && request.identity.sourceTree === run.sourceTree &&
      request.context.constraintParameters.profile === run.profile, 'Root roster differs from original book.');
    originalBodyGates(original);
    keys.add(row.originalKey);
  }
  requireValue(await absent(output), 'Root journal output must be new.');
  const physical = await physicalFuture(output);
  const protectedPhysical = await Promise.all([...protectedPaths, manifestRef.path, bodyBookRef.path]
    .map((item) => physicalFuture(item)));
  requireValue(!protectedPhysical.some((item) => overlaps(physical, item)), 'Root journal overlaps source/input.');
  await fs.mkdir(physical, { mode: 0o700 });
  const owner = await fs.lstat(physical);
  requireValue(owner.isDirectory() && !owner.isSymbolicLink() && await fs.realpath(physical) === physical,
    'Owned physical journal directory required.');
  await syncDirectory(path.dirname(physical));
  const directories = new Map();
  for (const name of ['raw', 'controls', 'accepted', 'ledgers']) {
    const target = path.join(physical, name);
    await fs.mkdir(target, { mode: 0o700 });
    directories.set(name, await fs.lstat(target));
  }
  await syncDirectory(physical);
  return RootJournal.create(physical, owner, directories, run, roster, limits,
    { manifestRef, bodyBookRef, run, roster, limits, ...unproved });
}

export class DocsLiveSourceRootJournalError extends Error {
  constructor(operation, cause, progress, evidence = {}) {
    super(`Root journal ${operation} failed.`, { cause });
    this.name = 'DocsLiveSourceRootJournalError';
    this.operation = operation;
    this.progress = frozenCopy(progress);
    Object.assign(this, evidence);
  }
}

class RootJournal {
  #root; #owner; #directories; #run; #roster; #limits; #rows;
  #known = new Map(); #sequence = 0; #controlSequence = 0;
  #previousLedger = null; #setupRef = null; #busy = false; #failure = null;
  #raw = new Map(); #controls = new Map(); #acceptedHistory = new Map();
  #lastRawLiteral = null; #lastControl = null;

  static async create(root, owner, directories, run, roster, limits, setup) {
    const journal = new RootJournal(root, owner, directories, run, roster, limits);
    await journal.#initialize(setup);
    return journal;
  }

  constructor(root, owner, directories, run, roster, limits) {
    this.#root = root; this.#owner = owner; this.#directories = directories;
    this.#run = run; this.#roster = roster; this.#limits = limits;
    this.#rows = roster.map((row) => ({ originalKey: row.originalKey, slot: row.slot,
      unsupportedReason: row.unsupportedReason, rawAttempted: false, rawRef: null,
      rawValidated: false, acceptedHistoryObserved: false, acceptedStoreAttempted: false,
      acceptedRef: null }));
  }

  snapshot() {
    return frozenCopy({ kind: 'historical-Root-journal-progress', root: this.#root,
      run: this.#run, rows: this.#rows, setupRef: this.#setupRef,
      lastPublishedLedgerRef: this.#previousLedger, terminalError: this.#failure,
      acceptedHistories: [...this.#acceptedHistory.values()],
      wholeCohortComplete: false, outerProducerEOFObserved: false, ...unproved });
  }

  async #operate(operation, action) {
    if (this.#busy || this.#failure) {
      throw new DocsLiveSourceRootJournalError(operation, new Error(this.#failure ?? 'Concurrent journal operation.'), this.snapshot());
    }
    this.#busy = true;
    try { return await action(); }
    catch (error) {
      this.#failure ??= errorText(error);
      throw new DocsLiveSourceRootJournalError(operation, error, this.snapshot(), {
        publication: error.publication ?? null, retainedRawLiteral: this.#lastRawLiteral,
        retainedControlExchange: this.#lastControl,
      });
    } finally { this.#busy = false; }
  }

  async #owned(directory) {
    const root = await fs.lstat(this.#root);
    requireValue(root.isDirectory() && !root.isSymbolicLink() && root.dev === this.#owner.dev &&
      root.ino === this.#owner.ino && await fs.realpath(this.#root) === this.#root, 'Owned Root journal changed.');
    if (directory) {
      const target = path.join(this.#root, directory), expected = this.#directories.get(directory);
      const current = await fs.lstat(target);
      requireValue(expected && current.isDirectory() && !current.isSymbolicLink() &&
        current.dev === expected.dev && current.ino === expected.ino &&
        await fs.realpath(target) === target, 'Owned Root journal subdirectory changed.');
    }
  }

  async #write(directory, basename, bytes) {
    await this.#owned(directory);
    requireValue(bytes.length <= this.#limits.maxFileBytes, 'Publication byte budget exceeded.');
    const target = path.join(this.#root, directory, basename);
    const publication = { path: target, created: false, flushed: false, closed: false, directoryFlushed: false, ref: null };
    let handle, primary;
    try {
      handle = await fs.open(target, constants.O_WRONLY | constants.O_CREAT | constants.O_EXCL | constants.O_NOFOLLOW, 0o600);
      publication.created = true;
      await handle.writeFile(bytes);
      await handle.sync(); publication.flushed = true;
    } catch (error) { primary = error; }
    if (handle) {
      try { await handle.close(); publication.closed = true; }
      catch (error) { publication.closeError = errorText(error); primary ??= error; }
    }
    if (!primary) {
      try {
        await this.#owned(directory);
        await syncDirectory(path.dirname(target)); publication.directoryFlushed = true;
        const actual = await readFile(target, this.#limits.maxFileBytes);
        requireValue(actual.bytes.equals(bytes), 'Published bytes differ from original bytes.');
        publication.ref = actual.ref;
      } catch (error) { primary = error; }
    }
    if (primary) {
      const error = new Error('Exclusive Root publication incomplete.', { cause: primary });
      error.publication = publication; throw error;
    }
    return publication.ref;
  }

  async #record(directory, basename, bytes, kind) {
    const ref = frozenCopy(await this.#write(directory, basename, bytes));
    this.#known.set(ref.path, { ref, kind });
    return ref;
  }

  async #readKnown(ref, kind) {
    jsonData(ref, this.#limits);
    fileReference(ref);
    const selected = frozenCopy(ref);
    const known = this.#known.get(selected.path);
    requireValue(known?.kind === kind && isDeepStrictEqual(known.ref, selected), 'Foreign or changed journal reference.');
    await this.#owned(path.basename(path.dirname(selected.path)));
    return pinned(selected, this.#limits);
  }

  async #ledger() {
    await this.#owned('ledgers');
    if (this.#previousLedger) await this.#readKnown(this.#previousLedger, 'ledger');
    const basename = `ledger-${String(this.#sequence).padStart(6, '0')}.json`;
    const stage = `.${basename}.${randomUUID()}.stage`;
    const payload = { schemaVersion: 1, kind: 'historical-Root-live-source-journal',
      revision: this.#sequence, previousLedgerRef: this.#previousLedger,
      setupRef: this.#setupRef, run: this.#run, rows: this.#rows,
      wholeCohortComplete: false, outerProducerEOFObserved: false, ...unproved };
    const stagedRef = await this.#write('ledgers', stage, encode(payload, this.#limits));
    const destination = path.join(this.#root, 'ledgers', basename);
    const publication = { stagedRef, destination, publishedRef: null, stageRemoved: false };
    try {
      await this.#owned('ledgers');
      await fs.link(stagedRef.path, destination); // Exclusive publication; never replacement rename.
      await syncDirectory(path.dirname(destination));
      const actual = await readFile(destination, this.#limits.maxFileBytes);
      requireValue(actual.ref.sha256 === stagedRef.sha256, 'Ledger link bytes changed.');
      publication.publishedRef = frozenCopy(actual.ref);
      await fs.unlink(stagedRef.path); publication.stageRemoved = true;
      await syncDirectory(path.dirname(destination));
    } catch (cause) {
      const error = new Error('Immutable ledger publication incomplete.', { cause });
      error.publication = publication; throw error;
    }
    this.#known.set(destination, { ref: publication.publishedRef, kind: 'ledger' });
    this.#previousLedger = publication.publishedRef;
    this.#sequence++;
  }

  async #initialize(setup) {
    await this.#operate('initialize', async () => {
      this.#setupRef = await this.#record('ledgers', 'setup.json', encode(setup, this.#limits), 'setup');
      await this.#ledger();
    });
  }

  #case(correlation) {
    requireValue(correlation && correlation.namespace === namespace && correlation.runId === this.#run.runId &&
      Number.isSafeInteger(correlation.slot), 'Root case correlation required.');
    const row = this.#roster[correlation.slot];
    requireValue(row && row.originalKey === correlation.originalKey && row.unsupportedReason === null,
      'Original supported Root case required.');
    return row;
  }

  async retainControlExchange(exchange) {
    // Preserve incoming native data before any fallible filesystem operation.
    jsonData(exchange, this.#limits);
    const captured = this.#lastControl = frozenCopy(exchange);
    return this.#operate('retainControlExchange', async () => {
      this.#case(captured.correlation);
      const ordinal = this.#controlSequence++;
      const ref = await this.#record('controls', `${String(ordinal).padStart(8, '0')}.json`,
        encode({ schemaVersion: 1, kind: 'Root-retained-live-source-control-exchange',
          ordinal, exchange: captured, ...unproved }, this.#limits), 'control');
      this.#controls.set(ref.path, captured);
      return ref;
    });
  }

  async #decode(ref) {
    const wrapper = parse((await this.#readKnown(ref, 'control')).bytes, this.#limits);
    const exchange = wrapper.exchange, row = this.#case(exchange.correlation);
    requireValue(wrapper.schemaVersion === 1 && wrapper.kind === 'Root-retained-live-source-control-exchange' &&
      isDeepStrictEqual(exchange, this.#controls.get(ref.path)), 'Retained control exchange changed.');
    falseGates(wrapper);
    requireValue(exchange.phase === 'command' && exchange.nativeError === null &&
      !exchange.nativeResponse?.exceptionDetails && exchange.nativeResponse?.result?.type === 'string' &&
      typeof exchange.nativeResponse.result.value === 'string', 'Actual Web command literal required.');
    const command = parse(Buffer.from(exchange.requestLiteral, 'utf8'), this.#limits);
    closed(command, ['namespace', 'operation', 'runId', 'originalKey', 'slot'], 'Root command');
    const runLevel = ['open', 'close'].includes(exchange.operation);
    requireValue(['open', 'start-case', 'accept', 'abort', 'close'].includes(exchange.operation) &&
      command.namespace === namespace && command.operation === exchange.operation && command.runId === this.#run.runId &&
      command.originalKey === (runLevel ? null : row.originalKey) && command.slot === (runLevel ? null : row.slot),
    'Actual command correlation changed.');
    const value = parse(Buffer.from(exchange.nativeResponse.result.value, 'utf8'), this.#limits);
    closed(value, ['schemaVersion', 'kind', 'namespace', 'operation', 'runId', 'originalKey', 'slot', 'state',
      'factoryCalls', 'primaryError', 'contextError', 'abortError', 'cleanupError', 'history', ...gates], 'historical command reply');
    requireValue(value.schemaVersion === 1 && value.kind === 'historical-docs-live-source-command-result' &&
      value.namespace === namespace && value.operation === exchange.operation && value.runId === this.#run.runId &&
      value.originalKey === row.originalKey && value.slot === row.slot, 'Historical reply correlation changed.');
    falseGates(value);
    if (value.history?.status === 'accepted') {
      this.#history(value.history, row, 'accepted');
      this.#acceptedHistory.set(row.slot, frozenCopy(value.history));
      this.#rows[row.slot].acceptedHistoryObserved = true;
    }
    return value;
  }

  async decodeControlResult(ref) {
    return this.#operate('decodeControlResult', async () => frozenCopy(await this.#decode(ref)));
  }

  #basename(row) { return `${String(row.slot).padStart(6, '0')}-${sha(Buffer.from(row.originalKey)).slice(0, 16)}.json`; }

  async retainRawSnapshot({ correlation, literal }) {
    this.#lastRawLiteral = literal;
    return this.#operate('retainRawSnapshot', async () => {
      const row = this.#case(correlation), progress = this.#rows[row.slot];
      const next = this.#rows.find((item) => item.unsupportedReason === null && item.acceptedRef === null);
      requireValue(next?.slot === row.slot && !progress.rawAttempted && typeof literal === 'string',
        'Raw acquisition must follow the whole original order once.');
      progress.rawAttempted = true;
      requireValue(Buffer.byteLength(literal, 'utf8') <= this.#limits.maxFileBytes,
        'Raw literal byte budget exceeded.');
      const bytes = Buffer.from(literal, 'utf8');
      requireValue(new TextDecoder('utf-8', { fatal: true }).decode(bytes) === literal, 'Exact UTF-8 literal required.');
      const ref = await this.#record('raw', this.#basename(row), bytes, 'raw');
      progress.rawRef = ref;
      this.#raw.set(row.slot, { ref, literal, snapshot: null });
      await this.#ledger();
      return ref;
    });
  }

  #history(value, row, status) {
    closed(value, ['schemaVersion', 'kind', 'runId', 'key', 'platform', 'status',
      'requestValueSha256', 'declarationSha256', 'sourceLiteral', 'sourceRecordValueSha256',
      'failure', 'retentionFailure', ...gates], 'historical source transaction');
    requireValue(value?.schemaVersion === 1 && value.kind === 'historical-live-source-transaction' &&
      value.runId === this.#run.runId && value.key === row.originalKey && value.platform === 'web' &&
      value.status === status && value.requestValueSha256 === row.requestValueSha256 &&
      digest(value.declarationSha256) && digest(value.sourceRecordValueSha256) && text(value.sourceLiteral) &&
      value.failure === null && value.retentionFailure === null, 'Original historical read metadata changed.');
    falseGates(value);
  }

  async validateRawSnapshot({ correlation, rawRef }) {
    return this.#operate('validateRawSnapshot', async () => {
      const row = this.#case(correlation), held = this.#raw.get(row.slot);
      requireValue(held && !this.#rows[row.slot].rawValidated && isDeepStrictEqual(held.ref, rawRef), 'Known once-retained raw required.');
      const actual = await this.#readKnown(rawRef, 'raw');
      requireValue(actual.bytes.equals(Buffer.from(held.literal, 'utf8')), 'Raw literal changed.');
      const value = parse(actual.bytes, this.#limits);
      closed(value, ['schemaVersion', 'kind', 'runId', 'originalKey', 'slot', 'state', 'sourceLiteral', 'auditLiteral',
        'primaryError', 'contextError', 'abortError', 'history', ...gates], 'raw Root slot snapshot');
      requireValue(value.schemaVersion === 1 && value.kind === 'historical-docs-live-source-snapshot' &&
        value.runId === this.#run.runId && value.originalKey === row.originalKey && value.slot === row.slot &&
        value.state === 'pending' && [value.primaryError, value.contextError, value.abortError].every((item) => item === null) &&
        text(value.sourceLiteral) && text(value.auditLiteral), 'Raw snapshot is not a clean pending historical source.');
      falseGates(value); this.#history(value.history, row, 'pending');
      requireValue(value.history.sourceLiteral === value.sourceLiteral, 'Pending source literal differs.');
      const record = parse(Buffer.from(value.sourceLiteral, 'utf8'), this.#limits);
      closed(record, ['schemaVersion', 'observation', 'readEvent'], 'source record');
      const observation = record.observation;
      requireValue(record.schemaVersion === 1 && observation?.schemaVersion === 1 &&
        observation.key === row.originalKey && observation.platform === 'web' &&
        isDeepStrictEqual(observation.identity, row.request.identity) &&
        isDeepStrictEqual(observation.context, row.request.context) &&
        observation.localEvidence?.captureId === row.request.captureId &&
        observation.localEvidence.frameId === null && observation.localEvidence.sourceProofId === null &&
        Array.isArray(observation.fields) && isDeepStrictEqual(observation.fields.map((item) => item.field), row.fieldOrder) &&
        observation.fields.every((item) => ['observed', 'unproved'].includes(item.status)) &&
        record.readEvent?.key === row.originalKey && record.readEvent.platform === 'web' &&
        record.readEvent.captureId === row.request.captureId && record.readEvent.requestSha256 === row.requestValueSha256,
      'Stored source differs from the original request/all17 field roster.');
      const audit = parse(Buffer.from(value.auditLiteral, 'utf8'), this.#limits);
      requireValue(audit.key === row.originalKey && audit.platform === 'web' &&
        audit.requestValueSha256 === row.requestValueSha256 &&
        audit.sourceRecordValueSha256 === value.history.sourceRecordValueSha256 &&
        isDeepStrictEqual(audit.sourceIdentity, row.request.identity) &&
        audit.sourceReadStatus === 'sampled' && audit.contextAvailability === 'available' &&
        audit.sourceAuthenticated === false && audit.pairEligible === false &&
        Array.isArray(audit.fields) && isDeepStrictEqual(audit.fields.map((item) => item.field), row.fieldOrder),
      'Stored normal-context audit differs from original source.');
      held.snapshot = frozenCopy(value);
      this.#rows[row.slot].rawValidated = true;
      await this.#ledger();
    });
  }

  async persistAccepted({ correlation, rawRef, acceptExchangeRef }) {
    return this.#operate('persistAccepted', async () => {
      const row = this.#case(correlation), progress = this.#rows[row.slot], held = this.#raw.get(row.slot);
      requireValue(progress.rawValidated && !progress.acceptedStoreAttempted && held &&
        isDeepStrictEqual(rawRef, held.ref), 'Original validated raw and one acceptance store required.');
      progress.acceptedStoreAttempted = true;
      const accepted = await this.#decode(acceptExchangeRef);
      requireValue(accepted.operation === 'accept' && accepted.state === 'accepted' && accepted.factoryCalls === 1 &&
        [accepted.primaryError, accepted.contextError, accepted.abortError, accepted.cleanupError].every((item) => item === null),
      'Clean actual acceptance acknowledgment required.');
      requireValue(accepted.history?.status === 'accepted' &&
        isDeepStrictEqual({ ...accepted.history, status: 'pending' }, held.snapshot.history),
      'Actual accepted history changed the retained pending source.');
      await this.#readKnown(rawRef, 'raw'); // A failure here must retain accepted history above.
      const payload = { schemaVersion: 1, kind: 'Root-stored-historical-live-source-acceptance',
        run: this.#run, originalKey: row.originalKey, slot: row.slot,
        rawRef, acceptExchangeRef, acceptedHistory: accepted.history, ...unproved };
      const ref = await this.#record('accepted', this.#basename(row), encode(payload, this.#limits), 'accepted');
      progress.acceptedRef = ref; // Never roll this fact back after a later ledger failure.
      await this.#ledger();
      return ref;
    });
  }
}
