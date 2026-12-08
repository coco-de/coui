import { createHash, randomUUID } from 'node:crypto';
import * as fs from 'node:fs/promises';
import path from 'node:path';
import { isDeepStrictEqual } from 'node:util';

const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex');
const errorText = (error) => `${error?.name ?? 'Error'}: ${error?.message ?? String(error)}`;

function closed(value, keys, name) {
  if (value === null || typeof value !== 'object' || Array.isArray(value) ||
      Object.keys(value).length !== keys.length ||
      !keys.every((key) => Object.hasOwn(value, key))) {
    throw new TypeError(`Invalid ${name} fields.`);
  }
}

function jsonData(value) {
  if (value === null || typeof value === 'string' || typeof value === 'boolean') return;
  if (typeof value === 'number' && Number.isFinite(value)) return;
  if (Array.isArray(value)) { for (const item of value) jsonData(item); return; }
  if (typeof value === 'object' && Object.getPrototypeOf(value) === Object.prototype) {
    for (const item of Object.values(value)) jsonData(item);
    return;
  }
  throw new TypeError('Only finite plain JSON data is accepted.');
}

function frozenCopy(value) {
  jsonData(value);
  const copied = JSON.parse(JSON.stringify(value));
  function freeze(item) {
    if (item !== null && typeof item === 'object') {
      for (const child of Object.values(item)) freeze(child);
      Object.freeze(item);
    }
    return item;
  }
  return freeze(copied);
}

async function statOrAbsent(target) {
  try { return await fs.lstat(target); }
  catch (error) { if (error.code === 'ENOENT') return null; throw error; }
}

// Resolve normal ancestor aliases, including /var, without allowing an existing
// final output path. Missing ancestors are resolved from the nearest real one.
async function physicalFuture(target) {
  const absolute = path.resolve(target);
  if (await statOrAbsent(absolute)) return fs.realpath(absolute);
  const parent = path.dirname(absolute);
  if (parent === absolute) throw new Error('No physical ancestor.');
  return path.join(await physicalFuture(parent), path.basename(absolute));
}

function overlaps(left, right) {
  const contains = (a, b) => {
    const relative = path.relative(a, b);
    return relative === '' || (!relative.startsWith(`..${path.sep}`) && relative !== '..' && !path.isAbsolute(relative));
  };
  return contains(left, right) || contains(right, left);
}

async function fileRef(target) {
  const before = await fs.lstat(target);
  if (!before.isFile() || before.isSymbolicLink()) throw new Error('Regular owned file required.');
  const bytes = await fs.readFile(target);
  const after = await fs.lstat(target);
  if (before.dev !== after.dev || before.ino !== after.ino || before.size !== after.size ||
      before.mtimeMs !== after.mtimeMs || bytes.length !== after.size) {
    throw new Error('File changed during reference read.');
  }
  return { path: target, sha256: sha256(bytes), bytes: bytes.length, mode: `0o${(after.mode & 0o777).toString(8)}` };
}

// No overwrite: wx retains a partial file on failure. A completed result means
// write, file fsync, and close completed; it is not a power-loss durability proof.
async function writeNew(target, bytes) {
  let handle;
  let primary;
  const state = { created: false, flushed: false, closed: false, ref: null, closeError: null };
  try {
    handle = await fs.open(target, 'wx', 0o600);
    state.created = true;
    await handle.writeFile(bytes);
    await handle.sync();
    state.flushed = true;
  } catch (error) { primary = error; }
  if (handle) {
    try { await handle.close(); state.closed = true; }
    catch (error) { state.closeError = errorText(error); primary ??= error; }
  }
  if (!primary) {
    try { state.ref = await fileRef(target); } catch (error) { primary = error; }
  }
  if (primary) {
    const failure = new Error(`Publication failed: ${target}`, { cause: primary });
    failure.publication = state;
    throw failure;
  }
  return state;
}

function snapshotEnvelope(literal) {
  const value = JSON.parse(literal);
  jsonData(value);
  closed(value, ['schemaVersion', 'sourceRecord', 'audit', 'error'], 'raw snapshot');
  if (value.schemaVersion !== 1 ||
      !(value.error === null || typeof value.error === 'string') ||
      ((value.sourceRecord === null) !== (value.audit === null))) {
    throw new TypeError('Invalid raw snapshot version, error, or paired records.');
  }
  // The acquisition contract is the exact output of one JSON.stringify call.
  // This also rejects duplicate names and non-JSON finite-number spellings.
  if (JSON.stringify(value) !== literal) throw new TypeError('Snapshot is not literal acquisition JSON.');
  return frozenCopy(value);
}

export class SurfacePacketIOError extends Error {
  constructor(message, { cause, outcome, literalSnapshot, validatedRecord }) {
    super(message, { cause });
    this.name = new.target.name;
    this.outcome = frozenCopy(outcome);
    this.literalSnapshot = literalSnapshot;
    this.validatedRecord = validatedRecord;
  }
}

export async function createSurfacePacketWriter({ outputDirectory, protectedPaths, roster }, protocol) {
  const wire = Object.freeze({ ...protocol });
  if (typeof wire.quantity !== 'string' || typeof wire.errorMessage !== 'string' ||
      !(wire.ErrorType.prototype instanceof SurfacePacketIOError)) throw new TypeError('Closed packet writer adapter required.');
  if (!Array.isArray(protectedPaths) || protectedPaths.length === 0 || !Array.isArray(roster) || roster.length === 0) {
    throw new TypeError('Complete roster and protected source/input paths are required.');
  }
  // Closed ABS contract: capture/copy caller path strings synchronously before
  // the first await. Neither later array mutation nor CWD drift can rebind them.
  const absolutePath = (value) => {
    if (typeof value !== 'string' || value.length === 0 || !path.isAbsolute(value)) {
      throw new TypeError('Absolute source/input/output path strings are required.');
    }
    return path.normalize(value);
  };
  const absolute = absolutePath(outputDirectory);
  const frozenProtectedPaths = Object.freeze(protectedPaths.map(absolutePath));
  const keys = new Set();
  const rows = roster.map((row) => {
    closed(row, ['key', 'request', 'fieldOrder', 'unsupportedReason'], 'roster row');
    if (typeof row.key !== 'string' || row.key.length === 0 || keys.has(row.key) ||
        !Array.isArray(row.fieldOrder) || row.fieldOrder.length !== 17 ||
        new Set(row.fieldOrder).size !== 17 || row.fieldOrder.some((field) => typeof field !== 'string' || field.length === 0) ||
        !(row.unsupportedReason === null || (typeof row.unsupportedReason === 'string' && row.unsupportedReason.length > 0))) {
      throw new TypeError('Invalid full ordered roster row.');
    }
    jsonData(row.request);
    if (row.request === null || typeof row.request !== 'object' || Array.isArray(row.request)) throw new TypeError('Original request object required.');
    keys.add(row.key);
    return frozenCopy({
      key: row.key, request: row.request, requestedFieldOrder: row.fieldOrder,
      declaredUnsupportedReason: row.unsupportedReason,
      sourceReadStatus: row.unsupportedReason === null ? 'unattempted' : 'unsupported',
      contextAvailability: 'unavailable', sourcePacketValidated: false,
      clientError: null, decodeError: null, liveValidation: { status: 'notAttempted', error: null },
      writes: { raw: { status: 'notAttempted', ref: null }, validated: { status: 'notAttempted', ref: null } },
    });
  });
  if (await statOrAbsent(absolute)) throw new Error('Output must be a new owned path.');
  const physical = await physicalFuture(absolute);
  const protectedPhysical = await Promise.all(frozenProtectedPaths.map((item) => physicalFuture(item)));
  if (protectedPhysical.some((item) => overlaps(physical, item))) throw new Error('Output overlaps protected source/input.');
  await fs.mkdir(physical); // Parent must already exist; no hidden ancestor creation.
  const owner = await fs.lstat(physical);
  if (!owner.isDirectory() || owner.isSymbolicLink() || await fs.realpath(physical) !== physical) throw new Error('New physical output changed.');
  const directories = new Map();
  for (const directory of ['raw', 'records', 'ledgers']) {
    const target = path.join(physical, directory);
    await fs.mkdir(target);
    directories.set(directory, await fs.lstat(target));
  }
  return PacketWriter.create(physical, owner, rows, directories, wire);
}

class PacketWriter {
  #root; #owner; #rows; #directories; #attempted; #previousLedger;
  #sequence; #busy; #terminalIOFailure; #protocol;

  static async create(root, owner, rows, directories, protocol) {
    const writer = new PacketWriter(root, owner, rows, directories, protocol);
    await writer.#publishLedger();
    return writer;
  }

  constructor(root, owner, rows, directories, protocol) {
    this.#protocol = protocol;
    this.#root = root;
    this.#owner = owner;
    this.#directories = directories;
    this.#rows = rows;
    this.#attempted = new Set();
    this.#previousLedger = null;
    this.#sequence = 0;
    this.#busy = false;
    this.#terminalIOFailure = false;
  }

  async #assertOwned(directory) {
    const current = await fs.lstat(this.#root);
    if (!current.isDirectory() || current.isSymbolicLink() || current.dev !== this.#owner.dev ||
        current.ino !== this.#owner.ino || await fs.realpath(this.#root) !== this.#root) throw new Error('Owned output directory changed.');
    if (directory !== undefined) {
      const target = path.join(this.#root, directory);
      const expected = this.#directories.get(directory);
      const actual = await fs.lstat(target);
      if (!expected || !actual.isDirectory() || actual.isSymbolicLink() ||
          actual.dev !== expected.dev || actual.ino !== expected.ino ||
          await fs.realpath(target) !== target) throw new Error('Owned publication directory changed.');
    }
  }

  async #publishLedger() {
    await this.#assertOwned('ledgers');
    if (this.#previousLedger && !isDeepStrictEqual(await fileRef(this.#previousLedger.path), this.#previousLedger)) {
      throw new Error('Previous owned ledger integrity changed.');
    }
    const payload = {
      schemaVersion: 1, quantityId: this.#protocol.quantity, ledgerRevision: this.#sequence,
      previousLedgerRef: this.#previousLedger, rows: this.#rows,
      sourceAuthenticated: false, pairEligible: false, PNGAttempted: false,
    };
    const basename = `ledger-${String(this.#sequence).padStart(6, '0')}.json`;
    const destination = path.join(this.#root, 'ledgers', basename);
    const staged = path.join(this.#root, 'ledgers', `.${basename}.${randomUUID()}.stage`);
    const publication = { stagedRef: null, destination, published: false, ref: null, stageRemoved: false };
    try {
      publication.stagedRef = (await writeNew(staged, Buffer.from(`${JSON.stringify(payload)}\n`, 'utf8'))).ref;
      // An exclusive hard link publishes a new immutable revision atomically;
      // unlike rename it cannot replace an existing destination on POSIX.
      await fs.link(staged, destination);
      publication.published = true;
      publication.ref = await fileRef(destination);
      await fs.unlink(staged);
      publication.stageRemoved = true;
    } catch (error) {
      const failure = new Error('Ledger publication incomplete.', { cause: error });
      failure.publication = publication;
      throw failure;
    }
    this.#previousLedger = publication.ref;
    this.#sequence++;
    return publication.ref;
  }

  snapshot() {
    return frozenCopy({ rows: this.#rows, lastPublishedLedgerRef: this.#previousLedger,
      sourceAuthenticated: false, pairEligible: false });
  }

  async publishPacket({ key, literalSnapshot, decodePacket, validateCurrentRead }) {
    // Capture exact immutable UTF-8 bytes synchronously, before this method's
    // first await. The caller acquired both records + concurrent error in ONE
    // browser evaluation before invoking any live validator or yielding.
    if (typeof literalSnapshot !== 'string') throw new TypeError('Literal acquisition string required.');
    const rawBytes = Buffer.from(literalSnapshot, 'utf8');
    const index = this.#rows.findIndex((row) => row.key === key);
    if (this.#busy || this.#terminalIOFailure || index < 0 || this.#attempted.has(key) ||
        this.#rows[index].declaredUnsupportedReason !== null || typeof decodePacket !== 'function' || typeof validateCurrentRead !== 'function') {
      throw new this.#protocol.ErrorType('Invalid or repeated serial packet publication.', {
        cause: new Error('Writer precondition failed.'), literalSnapshot, validatedRecord: null,
        outcome: { key, sourceReadStatus: null, rawSnapshotRetainedInMemory: true,
          sourceAuthenticated: false, pairEligible: false },
      });
    }
    this.#busy = true;
    this.#attempted.add(key); // Never retry a row, including after an IO failure.
    const basename = `${String(index).padStart(6, '0')}-${sha256(Buffer.from(key)).slice(0, 16)}.json`;
    const outcome = JSON.parse(JSON.stringify(this.#rows[index]));
    outcome.sourceReadStatus = 'notCompleted';
    outcome.rawSnapshotRetainedInMemory = true;
    outcome.sourceAuthenticated = false;
    outcome.pairEligible = false;
    let primary = null;
    let validatedRecord = null;
    const failures = [];
    const fail = (stage, error) => {
      primary ??= error;
      failures.push({ stage, error: errorText(error) });
    };
    try {
      await this.#assertOwned('raw');
      try {
        const published = await writeNew(path.join(this.#root, 'raw', basename), rawBytes);
        outcome.writes.raw = { status: 'written', ...published };
      } catch (error) {
        outcome.writes.raw = { status: 'failed', publication: error.publication ?? null, error: errorText(error) };
        this.#terminalIOFailure = true;
        throw error;
      }
      let envelope;
      try {
        envelope = snapshotEnvelope(literalSnapshot);
        outcome.clientError = envelope.error;
        if (envelope.error !== null) fail('client', new Error(envelope.error));
        if (envelope.sourceRecord === null) throw new Error('No completed source packet.');
        const decoded = await decodePacket(envelope, literalSnapshot);
        closed(decoded, ['sourceRecord', 'audit'], 'decoded record');
        jsonData(decoded);
        if (!isDeepStrictEqual(decoded.sourceRecord, envelope.sourceRecord) ||
            !isDeepStrictEqual(decoded.audit, envelope.audit) ||
            decoded.audit.sourceReadStatus !== 'sampled' ||
            !['available', 'unavailable'].includes(decoded.audit.contextAvailability) ||
            decoded.audit.sourceAuthenticated !== false || decoded.audit.pairEligible !== false) {
          throw new Error('Decoder changed historical packet or audit state.');
        }
        validatedRecord = frozenCopy(decoded);
        outcome.sourcePacketValidated = true;
        outcome.sourceReadStatus = 'sampled';
        outcome.contextAvailability = decoded.audit.contextAvailability;
      } catch (error) {
        outcome.decodeError = errorText(error);
        fail('decode', error);
      }
      if (validatedRecord !== null) {
        try {
          await this.#assertOwned('records');
          const published = await writeNew(path.join(this.#root, 'records', basename),
            Buffer.from(`${JSON.stringify(validatedRecord)}\n`, 'utf8'));
          outcome.writes.validated = { status: 'written', ...published };
        } catch (error) {
          outcome.writes.validated = { status: 'failed', publication: error.publication ?? null, error: errorText(error) };
          this.#terminalIOFailure = true;
          fail('validatedWrite', error);
        }
        if (typeof validateCurrentRead === 'function' && !this.#terminalIOFailure) {
          try {
            const current = await validateCurrentRead();
            if (typeof current !== 'boolean') throw new TypeError('Live validator did not return a boolean.');
            outcome.liveValidation = { status: current ? 'current' : 'rejected', error: null };
            if (!current) fail('liveValidation', new Error('Historical source is not currently valid.'));
          } catch (error) {
            outcome.liveValidation = { status: 'failed', error: errorText(error) };
            fail('liveValidation', error);
          }
        }
      }
    } catch (error) {
      this.#terminalIOFailure = true;
      fail('rawOrOwnership', error);
    }
    // Only this in-memory candidate changes before a new ledger revision. An IO
    // failure never replaces any previously published ledger or record bytes.
    outcome.failures = failures;
    this.#rows[index] = frozenCopy(outcome);
    let ledger;
    try {
      ledger = { status: 'written', ref: await this.#publishLedger() };
    } catch (error) {
      ledger = { status: 'failed', ref: null, publication: error.publication ?? null, error: errorText(error) };
      this.#terminalIOFailure = true;
      fail('ledgerWrite', error);
    }
    this.#busy = false;
    const completed = { ...outcome, failures, writes: { ...outcome.writes, ledger } };
    if (primary !== null) {
      throw new this.#protocol.ErrorType(this.#protocol.errorMessage, {
        cause: primary, outcome: completed, literalSnapshot, validatedRecord,
      });
    }
    return frozenCopy(completed);
  }
}
