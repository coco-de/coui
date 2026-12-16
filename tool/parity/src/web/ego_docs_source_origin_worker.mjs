import {constants as bufferConstants} from 'node:buffer';
import {createHash, randomUUID} from 'node:crypto';
import {constants} from 'node:fs';
import * as fs from 'node:fs/promises';
import path from 'node:path';
import {isDeepStrictEqual} from 'node:util';
import {createDocsLiveSourceRootJournal, createDocsOriginalRoleSourceOriginRootJournal,
  validateOriginalRoleSources, originalRoleValueSha256} from '../source/docs_live_source_root_journal.mjs';
import {createWebDocsSourceOriginControlSession, createWebDocsAuthoredCaseControlSession,
  createWebDocsOriginalRoleSourceOriginControlSession}
  from './ego_docs_live_source_control_worker.mjs';

const namespace = 'docs-source-origin-proof-v1';
const gateNames = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved',
  'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'];
const unproved = Object.freeze(Object.fromEntries(gateNames.map(key => [key, false])));
const proofKeys = ['schemaVersion', 'kind', 'namespace', 'runId', 'originalKey',
  'slot', 'platform', 'scope', 'requestSha256', 'sourceSha256', 'fields', ...gateNames];
const requireValue = (value, message) => { if (!value) throw new Error(message); };
const sha = bytes => createHash('sha256').update(bytes).digest('hex');
const errorText = error => String(error?.stack || error);
const copy = value => JSON.parse(JSON.stringify(value));

function closed(value, keys, name) {
  requireValue(value && typeof value === 'object' && !Array.isArray(value) &&
    Object.keys(value).length === keys.length && keys.every(key => Object.hasOwn(value, key)),
    `Closed ${name} required`);
}

// Bounded plain data only. This protects serialization; it grants no authority.
function jsonData(value, limits) {
  const pending = [{value, depth: 0}], ancestors = new Set();
  let nodes = 0, bytes = 0;
  while (pending.length) {
    const item = pending.pop();
    if (item.leave) { ancestors.delete(item.value); continue; }
    requireValue(++nodes <= limits.maxJSONNodes && item.depth <= limits.maxJSONDepth,
      'Origin JSON node/depth budget exceeded');
    const current = item.value;
    if (current === null || typeof current === 'boolean') continue;
    if (typeof current === 'string') {
      bytes += Buffer.byteLength(current); requireValue(bytes <= limits.maxFileBytes,
        'Origin JSON string budget exceeded'); continue;
    }
    if (typeof current === 'number') {
      requireValue(Number.isFinite(current) && (!Number.isInteger(current) ||
        Number.isSafeInteger(current)), 'Finite safe JSON numbers required'); continue;
    }
    requireValue(current && typeof current === 'object' && !ancestors.has(current) &&
      Object.getOwnPropertySymbols(current).length === 0, 'Plain acyclic origin JSON required');
    const array = Array.isArray(current);
    requireValue(array || [Object.prototype, null].includes(Object.getPrototypeOf(current)),
      'Plain origin JSON object required');
    const keys = Object.getOwnPropertyNames(current).filter(key => !(array && key === 'length'));
    requireValue(!array || keys.length === current.length &&
      keys.every((key, index) => key === String(index)), 'Dense origin JSON arrays required');
    ancestors.add(current); pending.push({value: current, leave: true});
    for (const key of keys) {
      const descriptor = Object.getOwnPropertyDescriptor(current, key);
      requireValue(Object.hasOwn(descriptor, 'value') && descriptor.enumerable,
        'Origin JSON getters/nonenumerable fields forbidden');
      bytes += Buffer.byteLength(key); requireValue(bytes <= limits.maxFileBytes,
        'Origin JSON key budget exceeded');
      pending.push({value: descriptor.value, depth: item.depth + 1});
    }
  }
}

function encode(value, limits) {
  jsonData(value, limits);
  const bytes = Buffer.from(JSON.stringify(value) + '\n');
  requireValue(bytes.length <= limits.maxFileBytes, 'Origin file byte budget exceeded');
  return bytes;
}

function parse(bytes, limits) {
  requireValue(bytes.length <= limits.maxFileBytes, 'Origin file byte budget exceeded');
  const value = JSON.parse(new TextDecoder('utf-8', {fatal: true}).decode(bytes));
  jsonData(value, limits); return value;
}

async function readExact(ref, limits) {
  closed(ref, ['path', 'sha256', 'bytes', 'mode'], 'immutable Root file reference');
  requireValue(path.isAbsolute(ref.path) && Number.isSafeInteger(ref.bytes) &&
    ref.bytes >= 0 && ref.bytes <= limits.maxFileBytes && /^[a-f0-9]{64}$/.test(ref.sha256),
    'Bounded immutable Root file reference required');
  const before = await fs.lstat(ref.path, {bigint: true});
  requireValue(before.isFile() && !before.isSymbolicLink() && before.size === BigInt(ref.bytes) &&
    `0o${(Number(before.mode) & 0o7777).toString(8)}` === ref.mode,
    'Immutable Root file metadata changed');
  const handle = await fs.open(ref.path, constants.O_RDONLY | constants.O_NOFOLLOW);
  let bytes, primary;
  try {
    const opened = await handle.stat({bigint: true});
    requireValue(opened.dev === before.dev && opened.ino === before.ino,
      'Immutable Root opened file changed');
    const chunks = []; let total = 0;
    while (true) {
      const buffer = Buffer.alloc(Math.min(65536, limits.maxFileBytes + 1 - total));
      const result = await handle.read(buffer, 0, buffer.length, null);
      if (result.bytesRead === 0) break;
      total += result.bytesRead; requireValue(total <= limits.maxFileBytes,
        'Immutable Root file grew beyond budget'); chunks.push(buffer.subarray(0, result.bytesRead));
    }
    bytes = Buffer.concat(chunks, total);
  } catch (error) { primary = error; }
  try { await handle.close(); } catch (error) { primary ??= error; }
  if (primary) throw primary;
  const after = await fs.lstat(ref.path, {bigint: true});
  requireValue(before.dev === after.dev && before.ino === after.ino &&
    before.mode === after.mode && before.size === after.size &&
    before.mtimeNs === after.mtimeNs && before.ctimeNs === after.ctimeNs &&
    bytes.length === ref.bytes && sha(bytes) === ref.sha256,
    'Immutable Root file bytes/identity changed');
  return bytes;
}

async function syncDirectory(target) {
  const handle = await fs.open(target, 'r'); let primary;
  try { await handle.sync(); } catch (error) { primary = error; }
  try { await handle.close(); } catch (error) { primary ??= error; }
  if (primary) throw primary;
}
async function absent(target) {
  try { await fs.lstat(target); return false; }
  catch (error) { if (error.code === 'ENOENT') return true; throw error; }
}
async function physicalFuture(target) {
  if (!(await absent(target))) return fs.realpath(target);
  const parent = path.dirname(target); requireValue(parent !== target, 'Physical ancestor required');
  return path.join(await physicalFuture(parent), path.basename(target));
}
function overlaps(a, b) {
  const within = (left, right) => { const part = path.relative(left, right);
    return part === '' || part !== '..' && !part.startsWith(`..${path.sep}`) && !path.isAbsolute(part); };
  return within(a, b) || within(b, a);
}

/** Root selects the complete original books/output/budgets before acquisition.
 * The actual journal is constructed here, never supplied by a candidate or a
 * verifier callback. Stored projections are historical data, not portable
 * authenticators; all source/frame/pair gates remain false. */
export async function createWebDocsSourceOriginRun(options) {
  return createOriginRun(options, false);
}

/** Original90 scene lifetimes, with every original140 role retained in order. */
export async function createWebDocsOriginalRoleSourceOriginRun(options) {
  return createOriginRun(options, false, true);
}

/** Fixed sibling used only by the known authored-case Root consumer. */
export async function createWebDocsAuthoredCaseOriginRun(options) {
  return createOriginRun(options, true);
}

async function createOriginRun(options, authoredCase, roleGroups = false) {
  closed(options, ['rootJournalOptions', 'proofOutputDirectory'], 'Root origin run setup');
  const {rootJournalOptions, proofOutputDirectory} = options;
  const limits = {...rootJournalOptions.limits};
  requireValue(Object.values(limits).every(value => Number.isSafeInteger(value) && value > 0) &&
    limits.maxFileBytes < bufferConstants.MAX_STRING_LENGTH, 'Fixed bounded origin limits required');
  const protectedPaths = [...rootJournalOptions.protectedPaths,
    rootJournalOptions.outputDirectory, rootJournalOptions.manifestRef.path,
    (roleGroups ? rootJournalOptions.caseBookRef : rootJournalOptions.bodyBookRef).path];
  const journal = await (roleGroups ? createDocsOriginalRoleSourceOriginRootJournal :
    createDocsLiveSourceRootJournal)(rootJournalOptions);
  const setupRef = journal.snapshot().setupRef;
  const setup = parse(await readExact(setupRef, limits), limits);
  try {
    const store = await OriginStore.create(proofOutputDirectory, protectedPaths, limits,
      setup.run, setup.roster, setupRef);
    return new OriginRun(journal, store, setup, authoredCase, roleGroups);
  } catch (error) {
    error.actualRootJournalProgress = journal.snapshot(); throw error;
  }
}

/** Fixed IO/data helper for the sibling case consumer. This owns fresh
 * bounded fsync/readback files only; it has no admission or verifier method. */
export async function createWebDocsAuthoredCaseEvidenceIO(options) {
  closed(options, ['outputDirectory', 'protectedPaths', 'limits', 'sourceSetupRef',
    'authoredCaseBookRef'], 'Root authored-case historical IO setup');
  const {outputDirectory, protectedPaths, limits, sourceSetupRef, authoredCaseBookRef} = options;
  const setupBytes = await readExact(sourceSetupRef, limits);
  const caseBytes = await readExact(authoredCaseBookRef, limits);
  const setup = parse(setupBytes, limits), book = parse(caseBytes, limits);
  const store = await OriginStore.create(outputDirectory,
    [...protectedPaths, authoredCaseBookRef.path, sourceSetupRef.path],
    limits, setup.run, setup.roster, sourceSetupRef, 'authored-case');
  return Object.freeze({setup, book, store,
    readExact: ref => readExact(ref, limits),
    parseLiteral: literal => parse(Buffer.from(literal, 'utf8'), limits),
  });
}

class OriginStore {
  #root; #owner; #limits; #run; #rows; #sequence = 0; #previous = null;
  #quantity;
  constructor(root, owner, limits, run, roster, quantity = 'source-origin') {
    this.#root = root; this.#owner = owner; this.#limits = limits; this.#run = run;
    this.#quantity = quantity;
    this.#rows = roster.map(row => ({slot: row.slot, originalKey: row.originalKey,
      unsupportedReason: row.unsupportedReason, rawProofRef: null, proofRef: null,
      transportRef: null, normalCloseRef: null, failure: null}));
  }
  static async create(output, protectedPaths, limits, run, roster, sourceSetupRef,
    quantity = 'source-origin') {
    requireValue(typeof output === 'string' && path.isAbsolute(output) && await absent(output),
      'Origin output must be a new absolute directory');
    const root = await physicalFuture(output);
    for (const value of protectedPaths) requireValue(!overlaps(root, await physicalFuture(value)),
      'Origin output overlaps a protected source/input/journal path');
    await fs.mkdir(root, {mode: 0o700}); const owner = await fs.lstat(root);
    requireValue(owner.isDirectory() && !owner.isSymbolicLink() && await fs.realpath(root) === root,
      'Owned physical origin output required');
    await syncDirectory(path.dirname(root));
    const store = new OriginStore(root, owner, limits, run, roster, quantity);
    await store.write('setup.json', {schemaVersion: 1,
      kind: `Root-${quantity}-store-setup`,
      run, roster, sourceSetupRef, limits, ...unproved});
    await store.ledger(); return store;
  }
  async #owned() {
    const actual = await fs.lstat(this.#root);
    requireValue(actual.isDirectory() && !actual.isSymbolicLink() &&
      actual.dev === this.#owner.dev && actual.ino === this.#owner.ino &&
      await fs.realpath(this.#root) === this.#root, 'Owned origin directory changed');
  }
  async bytes(name, bytes) {
    requireValue(/^[a-z0-9.-]+$/.test(name) && bytes.length <= this.#limits.maxFileBytes,
      'Bounded fixed origin filename/bytes required');
    await this.#owned(); const target = path.join(this.#root, name);
    const publication = {path: target, created: false, flushed: false, closed: false,
      directoryFlushed: false}; let handle, primary;
    try {
      handle = await fs.open(target, constants.O_WRONLY | constants.O_CREAT |
        constants.O_EXCL | constants.O_NOFOLLOW, 0o600); publication.created = true;
      await handle.writeFile(bytes); await handle.sync(); publication.flushed = true;
    } catch (error) { primary = error; }
    if (handle) { try { await handle.close(); publication.closed = true; }
      catch (error) { primary ??= error; } }
    if (!primary) { try { await this.#owned(); await syncDirectory(this.#root);
      publication.directoryFlushed = true; } catch (error) { primary = error; } }
    if (primary) { primary.originPublication = publication; throw primary; }
    const ref = Object.freeze({path: target, sha256: sha(bytes), bytes: bytes.length, mode: '0o600'});
    requireValue((await readExact(ref, this.#limits)).equals(bytes), 'Origin publication readback changed');
    return ref;
  }
  write(name, value) { return this.bytes(name, encode(value, this.#limits)); }
  snapshot() { return copy({root: this.#root, run: this.#run, rows: this.#rows,
    lastLedgerRef: this.#previous, outerProducerEOFObserved: false,
    wholeCohortComplete: false, ...unproved}); }
  async update(slot, values) {
    const row = this.#rows[slot]; requireValue(row && row.unsupportedReason === null,
      'Original supported origin slot required');
    Object.assign(row, values); // Already published past is never rolled back.
    await this.ledger();
  }
  async ledger() {
    if (this.#previous) await readExact(this.#previous, this.#limits);
    const name = `ledger-${String(this.#sequence).padStart(6, '0')}.json`;
    const staged = await this.write(`.${name}.${randomUUID()}.stage`, {
      schemaVersion: 1, kind: `historical-Root-${this.#quantity}-ledger`,
      revision: this.#sequence, ...this.snapshot()});
    await this.#owned(); const destination = path.join(this.#root, name);
    await fs.link(staged.path, destination); await syncDirectory(this.#root);
    const ref = Object.freeze({...staged, path: destination});
    await readExact(ref, this.#limits);
    await fs.unlink(staged.path); await syncDirectory(this.#root);
    this.#previous = ref; this.#sequence++;
  }
}

class OriginRun {
  #journal; #store; #setup; #next = 0; #active = null; #failure = null;
  #acquiring = false; #authoredCase;
  #roleGroups;
  constructor(journal, store, setup, authoredCase = false, roleGroups = false) {
    this.#journal = journal; this.#store = store;
    this.#setup = setup; this.#authoredCase = authoredCase;
    this.#roleGroups = roleGroups;
  }
  async acquireCase(options) {
    closed(options, ['task', 'page', 'expectedURL', 'originalKey', 'slot'], 'Root origin case selection');
    const {task, page, expectedURL, originalKey, slot} = options;
    requireValue(!this.#acquiring && !this.#failure && (!this.#active || this.#active.complete),
      'Previous origin case must finish normally before another factory');
    const supported = this.#setup.roster.filter(row => row.unsupportedReason === null);
    const row = supported[this.#next];
    requireValue(row?.slot === slot && row.originalKey === originalKey,
      'Origin acquisition must retain the full original supported order');
    this.#acquiring = true;
    try {
      const session = this.#roleGroups
        ? await createWebDocsOriginalRoleSourceOriginControlSession({task, page, expectedURL,
            runId: this.#setup.run.runId, originalKey, slot, rootJournal: this.#journal})
        : this.#authoredCase
        ? await createWebDocsAuthoredCaseControlSession({task, page, expectedURL,
            runId: this.#setup.run.runId, originalKey, slot, rootJournal: this.#journal})
        : await createWebDocsSourceOriginControlSession({task, page, expectedURL,
            runId: this.#setup.run.runId, originalKey, slot, rootJournal: this.#journal});
      this.#next++;
      return this.#active = new OriginCase(session, this.#journal, this.#store,
        this.#setup, row, this.#authoredCase, this.#roleGroups);
    } catch (error) { this.#failure = errorText(error); throw error; }
    finally { this.#acquiring = false; }
  }
  history() { return {kind: 'historical-Root-source-origin-run',
    journal: this.#journal.snapshot(), originStore: this.#store.snapshot(),
    acquisitionFailure: this.#failure, acquiredCases: this.#next,
    outerProducerEOFObserved: false, wholeCohortComplete: false, ...unproved}; }
}

class OriginCase {
  #session; #journal; #store; #setup; #row; #busy = false; #active = null;
  #queryAttempted = false; #literal = null; #rawProof = null; #proof = null;
  #closed = false; #failure = null; #transport = null; #closeRef = null;
  #authoredCase; #viewportLease = null; #viewportCleanupErrors = [];
  #logicalLease = null; #logicalCleanupErrors = [];
  #roleGroups; #groupFinished = false;
  constructor(session, journal, store, setup, row, authoredCase = false, roleGroups = false) {
    this.#session = session; this.#journal = journal; this.#store = store;
    this.#setup = setup; this.#row = row; this.#authoredCase = authoredCase;
    this.#roleGroups = roleGroups;
  }
  get complete() { return this.#closed && !!this.#proof && !!this.#transport &&
    !!this.#closeRef && !this.#failure && this.#session.control.history().completeDurabilityAndClose; }
  async #operate(action) {
    if (this.#busy) this.#failure ??= 'Concurrent origin operation';
    requireValue(!this.#busy && !this.#closed && !this.#failure,
      'Origin operation is serial and terminal on failure');
    this.#busy = true;
    const active = Promise.resolve().then(action); this.#active = active;
    try { return await active; }
    catch (error) {
      this.#failure ??= errorText(error);
      if (this.#viewportLease && !this.#viewportLease.finished) {
        this.#session.retireViewportFrame();
        try { await this.#finishViewportFrame(this.#viewportLease, false); }
        catch (cleanup) { this.#viewportCleanupErrors.push(errorText(cleanup)); }
      }
      if (this.#logicalLease && !this.#logicalLease.finished) {
        this.#session.retireSelectedLogicalSurface();
        try { await this.#finishLogicalSurface(this.#logicalLease, false); }
        catch (cleanup) { this.#logicalCleanupErrors.push(errorText(cleanup)); }
      }
      throw error;
    } finally { this.#busy = false; this.#active = null; }
  }
  open() { return this.#operate(() => this.#session.control.open()); }
  startCaseAndRetainRaw() { return this.#operate(() => this.#session.control.startCaseAndRetainRaw()); }
  accept() { return this.#operate(() => this.#session.control.accept()); }
  persistAccepted() { return this.#operate(() => this.#session.control.persistAccepted()); }
  abort() { return this.#operate(() => this.#session.control.abort()); }
  startGroupAndRetainRaw() {
    requireValue(this.#roleGroups, 'Original role group required');
    return this.#operate(() => this.#session.control.startGroupAndRetainRaw());
  }
  acceptGroup() {
    requireValue(this.#roleGroups, 'Original role group required');
    return this.#operate(() => this.#session.control.acceptGroup());
  }
  requireCurrent() {
    requireValue(this.#roleGroups && !this.#groupFinished, 'Current original role group required');
    return this.#operate(() => this.#session.control.requireCurrent());
  }
  finishGroup() {
    requireValue(this.#roleGroups && this.#proof && !this.#groupFinished,
      'A stored same-session original role projection must precede finish');
    this.#groupFinished = true;
    return this.#operate(() => this.#session.control.finishGroup());
  }
  async queryOriginAndPersistProof(...args) {
    return this.#operate(async () => {
      requireValue(args.length === 0 && !this.#queryAttempted, 'One zero-argument origin query required');
      this.#queryAttempted = true;
      const control = this.#session.control.history();
      requireValue(control.localAcceptedDataValidated && control.durableAcceptanceRef &&
        !control.terminalError, 'Actual durable acceptance must precede origin query');
      const raw = parse(await readExact(control.rawRef, this.#setup.limits), this.#setup.limits);
      await readExact(control.durableAcceptanceRef, this.#setup.limits);
      const acquired = await this.#session.queryOriginProof();
      this.#literal = acquired.literal; // Before any fallible publication/decoding.
      const bytes = Buffer.from(this.#literal, 'utf8');
      requireValue(new TextDecoder('utf-8', {fatal: true}).decode(bytes) === this.#literal,
        'Exact origin UTF-8 literal required');
      const ordinal = String(this.#row.slot).padStart(6, '0');
      this.#rawProof = await this.#store.bytes(`raw-${ordinal}.json`, bytes);
      await this.#store.update(this.#row.slot, {rawProofRef: this.#rawProof});
      const exchangeRef = await this.#journal.retainControlExchange(acquired.exchange);
      const projection = parse(await readExact(this.#rawProof, this.#setup.limits), this.#setup.limits);
      if (this.#roleGroups) validateOriginalRoleProjection(projection, raw, this.#setup, this.#row);
      else validateProjection(projection, raw, this.#setup, this.#row);
      await readExact(control.rawRef, this.#setup.limits);
      await readExact(control.durableAcceptanceRef, this.#setup.limits);
      this.#proof = await this.#store.write(`proof-${ordinal}.json`, {
        schemaVersion: 1, kind: 'Root-stored-historical-source-origin-projection',
        run: this.#setup.run, originalKey: this.#row.originalKey, slot: this.#row.slot,
        rawProjectionRef: this.#rawProof, actualQueryExchangeRef: exchangeRef,
        sourceRawRef: control.rawRef, acceptedStorageRef: control.durableAcceptanceRef,
        projection, ...unproved});
      await this.#store.update(this.#row.slot, {proofRef: this.#proof});
      if (this.#roleGroups) await this.#session.control.requireCurrent();
      return this.#proof;
    });
  }
  queryAuthoredCase(...args) {
    return this.#operate(async () => {
      requireValue(this.#authoredCase && args.length === 0 && this.#proof,
        'Case query requires the fixed sibling and actual durable origin proof');
      await readExact(this.#proof, this.#setup.limits);
      return this.#session.queryAuthoredCase();
    });
  }
  requireAuthoredCaseCurrent(...args) {
    return this.#operate(async () => {
      requireValue(this.#authoredCase && args.length === 0 && this.#proof,
        'Case guard requires this held actual origin session');
      await readExact(this.#proof, this.#setup.limits);
      return this.#session.requireAuthoredCaseCurrent();
    });
  }
  captureSelectedRootRaster(...args) {
    return this.#operate(async () => {
      requireValue(this.#authoredCase && args.length === 0 && this.#proof,
        'Selected-root raster requires this actual accepted origin session');
      await readExact(this.#proof, this.#setup.limits);
      return this.#session.captureSelectedRootRaster(this.#setup.limits.maxFileBytes);
    });
  }
  retireSelectedRootRaster() {
    if (this.#authoredCase) this.#session.retireSelectedRootRaster();
  }
  beginSelectedLogicalSurface(...args) {
    return this.#operate(async () => {
      requireValue(this.#authoredCase && args.length === 0 && this.#proof && !this.#logicalLease &&
        !this.#viewportLease && !this.#closed && !this.#failure,
        'Held logical surface requires this actual accepted origin session once');
      await readExact(this.#proof, this.#setup.limits);
      requireValue(!this.#closed && !this.#failure, 'Origin closed before logical surface acquisition');
      const control = await this.#session.beginSelectedLogicalSurface(this.#setup.limits.maxFileBytes);
      const owner = this, entry = {control, finished: false, finishing: null};
      this.#logicalLease = entry; // Retain a late actual acquisition before any failure/cleanup.
      requireValue(!this.#closed && !this.#failure, 'Origin closed during logical surface acquisition');
      let capsule;
      const current = () => requireValue(owner.#logicalLease === entry && !entry.finished &&
        !owner.#closed && !owner.#failure, 'The same actual origin logical surface must remain held');
      capsule = Object.freeze({
        requireCurrent(...values) {
          requireValue(this === capsule && values.length === 0,
            'Only this held origin logical surface can require currentness');
          return owner.#operate(async () => {
            current(); await readExact(owner.#proof, owner.#setup.limits); current();
            const result = await control.requireCurrent(); current(); return result;
          });
        },
        capture(...values) {
          requireValue(this === capsule && values.length === 0,
            'Only this held origin logical surface can capture');
          return owner.#operate(async () => {
            current(); await readExact(owner.#proof, owner.#setup.limits); current();
            const result = await control.capture();
            try { current(); } catch (error) { error.selectedLogicalSurface = result; throw error; }
            return result;
          });
        },
        finish(completed) {
          requireValue(this === capsule && typeof completed === 'boolean',
            'Only this held origin logical surface can finish');
          return completed ? owner.#operate(() => owner.#finishLogicalSurface(entry, true))
            : owner.#finishLogicalSurface(entry, false);
        },
      });
      current(); return capsule;
    });
  }
  async #finishLogicalSurface(entry, completed) {
    requireValue(this.#logicalLease === entry && (!entry.finished || !completed),
      'The actual origin logical surface cannot be replayed or replaced');
    if (entry.finished) return;
    if (!completed) this.#session.retireSelectedLogicalSurface();
    if (entry.finishing) {
      requireValue(!completed, 'Logical surface successful finish is one-shot');
      return entry.finishing;
    }
    entry.finishing = (async () => {
      try { return await entry.control.finish(completed); }
      finally { entry.finished = true; }
    })();
    return entry.finishing;
  }
  retireSelectedLogicalSurface() {
    if (this.#authoredCase) this.#session.retireSelectedLogicalSurface();
  }
  captureViewportFrame(spec, declarationSha256) {
    return this.#operate(async () => {
      requireValue(this.#authoredCase && this.#proof,
        'Whole-viewport capture requires this actual accepted origin session');
      await readExact(this.#proof, this.#setup.limits);
      return this.#session.captureViewportFrame(spec, declarationSha256, this.#setup.limits.maxFileBytes);
    });
  }
  beginViewportFrame(spec, declarationSha256) {
    return this.#operate(async () => {
      requireValue(this.#authoredCase && this.#proof && !this.#viewportLease,
        'Held viewport requires this actual accepted origin session once');
      await readExact(this.#proof, this.#setup.limits);
      const control = await this.#session.beginViewportFrame(spec, declarationSha256,
        this.#setup.limits.maxFileBytes);
      const owner = this, entry = {control, finished: false};
      let capsule;
      capsule = Object.freeze({
        requireCurrent(...args) {
          requireValue(this === capsule && args.length === 0,
            'Only this held origin viewport can require currentness');
          return owner.#operate(async () => {
            await readExact(owner.#proof, owner.#setup.limits);
            return control.requireCurrent();
          });
        },
        capture(...args) {
          requireValue(this === capsule && args.length === 0,
            'Only this held origin viewport can capture');
          return owner.#operate(async () => {
            await readExact(owner.#proof, owner.#setup.limits);
            return control.capture();
          });
        },
        finish(completed) {
          requireValue(this === capsule && typeof completed === 'boolean',
            'Only this held origin viewport can finish');
          return completed ? owner.#operate(() => owner.#finishViewportFrame(entry, true))
            : owner.#finishViewportFrame(entry, false);
        },
      });
      this.#viewportLease = entry;
      return capsule;
    });
  }
  async #finishViewportFrame(entry, completed) {
    requireValue(this.#viewportLease === entry && (!entry.finished || !completed),
      'The actual origin viewport cannot be replayed or replaced');
    if (entry.finished) return;
    if (!completed) this.#session.retireViewportFrame();
    try { return await entry.control.finish(completed); }
    finally { entry.finished = true; }
  }
  retireViewportFrame() {
    if (this.#authoredCase) this.#session.retireViewportFrame();
  }
  async close() {
    requireValue(!this.#closed, 'Origin close is one-shot'); this.#closed = true;
    if (this.#viewportLease) this.#session.retireViewportFrame();
    if (this.#logicalLease) this.#session.retireSelectedLogicalSurface();
    if (this.#active) await this.#active.catch(() => {});
    const errors = []; let closeRef;
    if (this.#roleGroups && this.#proof && !this.#groupFinished && !this.#failure) {
      this.#groupFinished = true;
      try { await this.#session.control.finishGroup(); }
      catch (error) { errors.push(error); }
    }
    if (this.#logicalLease && !this.#logicalLease.finished) {
      try { await this.#finishLogicalSurface(this.#logicalLease, false); }
      catch (error) { errors.push(error); }
    }
    if (this.#viewportLease && !this.#viewportLease.finished) {
      try { await this.#finishViewportFrame(this.#viewportLease, false); }
      catch (error) { errors.push(error); }
    }
    try { closeRef = await this.#session.control.close(); }
    catch (error) { errors.push(error); }
    try {
      const control = this.#session.control.history();
      const ordinal = String(this.#row.slot).padStart(6, '0');
      this.#transport = await this.#store.write(`transport-${ordinal}.json`, control);
      await this.#store.update(this.#row.slot, {transportRef: this.#transport});
      requireValue(this.#proof && control.completeDurabilityAndClose && !this.#failure,
        'Origin proof/storage/normal-close sequence incomplete');
      this.#closeRef = await this.#store.write(`close-${ordinal}.json`, {
        kind: 'historical-source-origin-normal-close', slot: this.#row.slot,
        originalKey: this.#row.originalKey, proofRef: this.#proof,
        transportRef: this.#transport, actualCloseExchangeRef: closeRef, ...unproved});
      await this.#store.update(this.#row.slot, {normalCloseRef: this.#closeRef});
    } catch (error) { errors.push(error); }
    if (errors.length) {
      this.#failure ??= errorText(errors[0]);
      try { await this.#store.update(this.#row.slot, {failure: this.#failure}); }
      catch (error) { errors.push(error); }
      throw new AggregateError(errors, 'Origin outer close incomplete; accepted history retained');
    }
    return this.#closeRef;
  }
  history() { return {kind: 'historical-source-origin-case', originalKey: this.#row.originalKey,
    slot: this.#row.slot, queryAttempted: this.#queryAttempted,
    retainedOriginLiteral: this.#literal, rawProjectionRef: this.#rawProof,
    durableProjectionRef: this.#proof, transportRef: this.#transport,
    normalCloseRef: this.#closeRef, failure: this.#failure,
    completeLocalOriginSequence: this.complete, control: this.#session.control.history(),
    ...(this.#viewportLease ? {heldViewportFrame: {finished: this.#viewportLease.finished,
      cleanupErrors: [...this.#viewportCleanupErrors], liveAdmissionSerialized: false, ...unproved}} : {}),
    ...(this.#logicalLease ? {heldSelectedLogicalSurface: {finished: this.#logicalLease.finished,
      cleanupErrors: [...this.#logicalCleanupErrors], liveAdmissionSerialized: false, ...unproved}} : {}),
    outerProducerEOFObserved: false, wholeCohortComplete: false, ...unproved}; }
}

function validateOriginalRoleProjection(value, raw, setup, row) {
  validateOriginalRoleSources(raw, setup, row);
  closed(value, ['schemaVersion', 'kind', 'profile', 'runId', 'slot', 'originalKey',
    'platform', 'scope', 'roles', ...gateNames], 'original role origin projection');
  requireValue(value.schemaVersion === 2 &&
    value.kind === 'historical-docs-original-role-source-origin-group-v2' &&
    value.profile === 'original-button-role-groups-v1' && value.runId === setup.run.runId &&
    value.slot === row.slot && value.originalKey === row.originalKey && value.platform === 'web' &&
    value.scope === 'accepted-source-origin-only' && gateNames.every(key => value[key] === false) &&
    Array.isArray(value.roles) && value.roles.length === row.roles.length,
  'Exact original role projection group required');
  for (const [index, role] of value.roles.entries()) {
    const expected = row.roles[index], source = raw.roles[index];
    closed(role, ['roleSlot', 'sourceRole', 'requestSha256', 'sourceSha256', 'fields'], 'role projection');
    requireValue(role.roleSlot === index && role.sourceRole === expected.sourceRole &&
      role.requestSha256 === expected.requestValueSha256 &&
      role.sourceSha256 === originalRoleValueSha256(JSON.parse(source.sourceLiteral)) &&
      Array.isArray(role.fields) && isDeepStrictEqual(role.fields.map(field => field.field), expected.fieldOrder),
    'Original role projection source/fields changed');
    const observed = JSON.parse(source.sourceLiteral).observation;
    const byName = new Map(observed.fields.map(field => [field.field, field]));
    for (const field of role.fields) {
      closed(field, ['field', 'sourceStatus', 'dependencies', 'rejectionReason'], 'role field origin');
      const actual = byName.get(field.field), dependencies = expected.request.dependencies[field.field];
      requireValue(actual && field.sourceStatus === actual.status &&
        isDeepStrictEqual(field.dependencies, expected.fieldOrder.filter(name => dependencies.includes(name))) &&
        (field.rejectionReason === null || typeof field.rejectionReason === 'string' && field.rejectionReason.length),
      'Original role field origin/status/dependencies changed');
      if (field.rejectionReason === null) {
        const seen = new Set();
        const verified = name => {
          if (seen.has(name)) return true;
          seen.add(name);
          const actual = byName.get(name), required = expected.request.dependencies[name];
          return actual?.status === 'observed' &&
            isDeepStrictEqual(actual.dependencies, expected.fieldOrder.filter(key => required.includes(key))) &&
            required.every(verified);
        };
        requireValue(verified(field.field), 'Unproved role/dependency cannot gain source origin');
      }
    }
  }
}

function validateProjection(value, raw, setup, row) {
  closed(value, proofKeys, 'origin projection');
  requireValue(value.schemaVersion === 1 && value.kind === 'historical-docs-source-origin-projection' &&
    value.namespace === namespace && value.runId === setup.run.runId &&
    value.originalKey === row.originalKey && value.slot === row.slot && value.platform === 'web' &&
    value.scope === 'accepted-source-origin-only' && value.requestSha256 === row.requestValueSha256 &&
    value.sourceSha256 === raw.history.sourceRecordValueSha256 &&
    gateNames.every(key => value[key] === false) && Array.isArray(value.fields) &&
    value.fields.length === 17, 'Original same-session origin projection correlation changed');
  const source = parse(Buffer.from(raw.sourceLiteral), setup.limits).observation;
  const order = row.fieldOrder, byName = new Map(source.fields.map(field => [field.field, field]));
  requireValue(isDeepStrictEqual(value.fields.map(field => field.field), order),
    'Origin field order changed');
  for (const field of value.fields) {
    closed(field, ['field', 'sourceStatus', 'dependencies', 'rejectionReason'], 'origin field');
    const original = byName.get(field.field);
    const dependencies = row.request.dependencies[field.field];
    requireValue(original && field.sourceStatus === original.status &&
      ['observed', 'verifiedAbsent', 'unproved'].includes(field.sourceStatus) &&
      isDeepStrictEqual(field.dependencies, order.filter(name => dependencies.includes(name))) &&
      (field.rejectionReason === null || typeof field.rejectionReason === 'string' &&
        field.rejectionReason.length > 0), 'Original origin field/status/dependencies changed');
    if (field.rejectionReason === null) {
      const visited = new Set();
      const observed = name => {
        if (visited.has(name)) return true; visited.add(name);
        const originalField = byName.get(name);
        const required = row.request.dependencies[name];
        return originalField?.status === 'observed' &&
          isDeepStrictEqual(originalField.dependencies,
            order.filter(dependency => required.includes(dependency))) &&
          required.every(observed);
      };
      requireValue(observed(field.field), 'Unproved/absent source dependency cannot gain origin credit');
    }
  }
}
