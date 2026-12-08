import test from 'node:test';
import assert from 'node:assert/strict';
import { createHash, randomUUID } from 'node:crypto';
import * as fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createDocsLiveSourceRootJournal, DocsLiveSourceRootJournalError } from '../../src/source/docs_live_source_root_journal.mjs';

// Real temporary filesystem operations over explicitly synthetic JSON data.
// These tests never mount a body, acquire a CDP object, accept a Dart claim,
// admit a native peer or authenticate source. Synthetic digests are declarations.
const namespace = 'docs-live-source-control-v1';
const gateNames = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved',
  'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'];
const gates = Object.fromEntries(gateNames.map((key) => [key, false]));
// Original body declarations have a different existing schema from history.
const bodyGates = { sourceAuthenticated: false, sharedCaseAuthenticated: false,
  pairEligible: false, numericComparisonEligible: false, sharedFrameProved: false,
  cropCorrespondenceProved: false, wholePaintExtentProved: false };
const sha = (bytes) => createHash('sha256').update(bytes).digest('hex');
const fields = Array.from({ length: 17 }, (_, index) => `synthetic-field-${index}`);
// Fixture-only limits, not production budgets. Root supplies production limits
// from the actual original books/transport before acquisition; no auto growth.
const limits = { maxFileBytes: 1024 * 1024, maxJSONDepth: 64, maxJSONNodes: 20000 };

async function writeNew(target, value) {
  const bytes = Buffer.from(typeof value === 'string' ? value : JSON.stringify(value));
  await fs.writeFile(target, bytes, { flag: 'wx', mode: 0o600 });
  return { path: target, sha256: sha(bytes), bytes: bytes.length,
    mode: `0o${((await fs.lstat(target)).mode & 0o7777).toString(8)}` };
}

async function fixture(t, mutate = () => {}) {
  const root = path.join(os.tmpdir(), `coui-root-journal-unit-${process.pid}-${randomUUID()}`);
  console.log(JSON.stringify({ kind: 'Root-journal-unit-resource-claim', path: root,
    ownerPID: process.pid, soleReclaimOwner: 'Root' })); // Before allocation.
  await fs.mkdir(root, { mode: 0o700 });
  const owner = await fs.lstat(root);
  t.after(async () => {
    const actual = await fs.lstat(root);
    assert.ok(actual.isDirectory() && !actual.isSymbolicLink());
    assert.equal(actual.dev, owner.dev); assert.equal(actual.ino, owner.ino);
    await fs.rm(root, { recursive: true }); // Exact still-owned fixture only.
    await assert.rejects(fs.lstat(root), { code: 'ENOENT' });
    console.log(JSON.stringify({ kind: 'Root-journal-unit-resource-closed', path: root,
      ownerPID: process.pid, directoryAbsent: true }));
  });
  const source = path.join(root, 'source'); await fs.mkdir(source);
  const entries = ['first', 'unsupported', 'last'].map((key) => ({ key, synthetic: true }));
  const run = { runId: 'synthetic-unit-not-a-capability', sourceHead: 'a'.repeat(40),
    sourceTree: 'b'.repeat(40), profile: 'synthetic-normal-context-data-only' };
  const roster = entries.map((entry, slot) => ({ originalKey: entry.key, slot,
    request: { captureId: 'synthetic-original-book', descriptor: entry,
      identity: { sourceHead: run.sourceHead, sourceTree: run.sourceTree },
      context: { constraintParameters: { profile: run.profile } },
      dependencies: Object.fromEntries(fields.map((field) => [field, []])) },
    requestValueSha256: String(slot).repeat(64), fieldOrder: [...fields],
    unsupportedReason: slot === 1 ? 'Explicit original unsupported row.' : null }));
  const manifestRef = await writeNew(path.join(root, 'manifest.json'), { entries });
  const bodyBookRef = await writeNew(path.join(root, 'book.json'), {
    schemaVersion: 1, kind: 'original-variant-row-body-book', sources: {},
    originalRequestBook: { manifestSha256: manifestRef.sha256, requests: roster.map((row) => row.request) },
    cases: roster.map((row) => ({ key: row.originalKey, originalDescriptor: row.request.descriptor,
      originalRequestValueSha256: row.requestValueSha256,
      supportsBody: row.unsupportedReason === null, unsupportedReason: row.unsupportedReason, ...bodyGates })), ...bodyGates,
  });
  run.manifestSha256 = manifestRef.sha256; run.bodyBookSha256 = bodyBookRef.sha256;
  const options = { outputDirectory: path.join(root, 'journal'), protectedPaths: [source],
    manifestRef, bodyBookRef, run, roster, limits: { ...limits } };
  mutate(options);
  return { root, source, options, roster, run,
    create: () => createDocsLiveSourceRootJournal(options) };
}

function correlation(f, slot = 0) {
  return { namespace, runId: f.run.runId, originalKey: f.roster[slot].originalKey, slot };
}

function packet(f, slot = 0) {
  const row = f.roster[slot];
  const sourceLiteral = JSON.stringify({ schemaVersion: 1,
    observation: { schemaVersion: 1, key: row.originalKey, platform: 'web',
      identity: row.request.identity, context: row.request.context,
      localEvidence: { captureId: row.request.captureId, frameId: null, sourceProofId: null },
      fields: fields.map((field) => ({ field, status: 'unproved', reason: 'Synthetic data-only field.' })) },
    readEvent: { key: row.originalKey, platform: 'web', captureId: row.request.captureId,
      requestSha256: row.requestValueSha256, actualPhase: 'synthetic-data-only-no-mounted-read' } });
  const history = { schemaVersion: 1, kind: 'historical-live-source-transaction', runId: f.run.runId,
    key: row.originalKey, platform: 'web', status: 'pending', requestValueSha256: row.requestValueSha256,
    declarationSha256: 'c'.repeat(64), sourceLiteral, sourceRecordValueSha256: 'd'.repeat(64),
    failure: null, retentionFailure: null, ...gates };
  const auditLiteral = JSON.stringify({ key: row.originalKey, platform: 'web',
    requestValueSha256: row.requestValueSha256, sourceRecordValueSha256: history.sourceRecordValueSha256,
    sourceIdentity: row.request.identity, sourceReadStatus: 'sampled', contextAvailability: 'available',
    fields: fields.map((field) => ({ field })), sourceAuthenticated: false, pairEligible: false });
  const value = { schemaVersion: 1, kind: 'historical-docs-live-source-snapshot', runId: f.run.runId,
    originalKey: row.originalKey, slot, state: 'pending', sourceLiteral, auditLiteral,
    primaryError: null, contextError: null, abortError: null, history, ...gates };
  return { value, literal: JSON.stringify(value), history, sourceLiteral };
}

async function raw(f, writer, slot = 0) {
  const acquired = packet(f, slot);
  const rawRef = await writer.retainRawSnapshot({ correlation: correlation(f, slot), literal: acquired.literal });
  await writer.validateRawSnapshot({ correlation: correlation(f, slot), rawRef });
  return { ...acquired, rawRef };
}

async function acceptData(f, writer, acquired, slot = 0, override = {}) {
  const selected = correlation(f, slot);
  const reply = { schemaVersion: 1, kind: 'historical-docs-live-source-command-result', namespace,
    operation: 'accept', runId: f.run.runId, originalKey: selected.originalKey, slot,
    state: 'accepted', factoryCalls: 1, primaryError: null, contextError: null,
    abortError: null, cleanupError: null, history: { ...acquired.history, status: 'accepted' },
    ...gates, ...override };
  const ref = await writer.retainControlExchange({ phase: 'command', operation: 'accept',
    requestLiteral: JSON.stringify({ namespace, operation: 'accept', runId: f.run.runId,
      originalKey: selected.originalKey, slot }), correlation: selected,
    nativeResponse: { result: { type: 'string', value: JSON.stringify(reply) } }, nativeError: null });
  await writer.decodeControlResult(ref);
  return ref;
}

async function rejection(action) {
  try { await action(); assert.fail('Expected explicit journal failure.'); }
  catch (error) { assert.ok(error instanceof DocsLiveSourceRootJournalError); return error; }
}

test('whole original roster and Root setup are captured before caller mutation', async (t) => {
  const f = await fixture(t), writer = await f.create();
  f.options.roster[0].originalKey = 'changed after construction';
  assert.deepEqual(writer.snapshot().rows.map((row) => [row.slot, row.originalKey, row.unsupportedReason]),
    [[0, 'first', null], [1, 'unsupported', 'Explicit original unsupported row.'], [2, 'last', null]]);
  const setup = JSON.parse(await fs.readFile(writer.snapshot().setupRef.path, 'utf8'));
  assert.equal(setup.roster.length, 3);
  assert.equal(setup.roster[0].fieldOrder.length, 17);
  assert.equal((await fs.lstat(f.options.outputDirectory)).mode & 0o777, 0o700);
  for (const key of gateNames) assert.equal(writer.snapshot()[key], false);
});

test('normal Dart-authored original two-row books construct with the actual seven-gate body schema', async (t) => {
  // Root generated these exact literals through the normal request CLI and
  // unchanged body writer from original full280 ordinals 0/20. This unit fixture
  // is declarations only; its unit slots 0/1 do not qualify the full280 cohort.
  const fixtureURL = new URL('../fixtures/docs_live_source_root_journal_originals.json', import.meta.url);
  const packaged = await fs.readFile(fixtureURL);
  assert.equal(sha(packaged), '7e4f1f9be18065b35d3dc9ab8513a85dbeb8c766142b03ba0805dbcee1e1cdc4');
  const genuine = JSON.parse(packaged.toString('utf8'));
  assert.equal(genuine.schemaVersion, 1);
  assert.equal(genuine.origin.declarationsOnly, true);
  assert.equal(genuine.origin.whole280RosterQualification, false);
  assert.deepEqual(genuine.origin.originalOrdinalsZeroBased, [0, 20]);
  assert.deepEqual(genuine.origin.unitSlotsZeroBased, [0, 1]);
  const manifestBytes = Buffer.from(genuine.manifestLiteral, 'utf8');
  const bodyBytes = Buffer.from(genuine.bodyBookLiteral, 'utf8');
  assert.equal(manifestBytes.length, 4488);
  assert.equal(bodyBytes.length, 14577);
  assert.equal(sha(manifestBytes), genuine.origin.manifestSha256);
  assert.equal(sha(bodyBytes), genuine.origin.bodyBookSha256);
  const manifest = JSON.parse(genuine.manifestLiteral), book = JSON.parse(genuine.bodyBookLiteral);
  assert.equal(manifest.entries.length, 2);
  assert.deepEqual(book.cases.map((row) => row.supportsBody), [false, true]);
  for (const declaration of [book, ...book.cases]) {
    for (const gate of Object.keys(bodyGates)) assert.equal(declaration[gate], false);
    assert.equal(Object.hasOwn(declaration, 'constraintCorrespondenceProved'), false);
    assert.equal(Object.hasOwn(declaration, 'textScaleEquivalenceProved'), false);
  }
  const f = await fixture(t);
  // Copy literal UTF-8 bytes only, never JSON-reencode the original books.
  await fs.writeFile(f.options.manifestRef.path, manifestBytes);
  await fs.writeFile(f.options.bodyBookRef.path, bodyBytes);
  f.options.manifestRef = { ...f.options.manifestRef,
    sha256: sha(manifestBytes), bytes: manifestBytes.length };
  f.options.bodyBookRef = { ...f.options.bodyBookRef,
    sha256: sha(bodyBytes), bytes: bodyBytes.length };
  f.options.protectedPaths.push(fileURLToPath(fixtureURL));
  f.options.run = { runId: 'Dart-authored-declarations-only-unit-not-a-capability',
    sourceHead: genuine.origin.sourceHead, sourceTree: genuine.origin.sourceTree,
    profile: genuine.origin.contextProfile, manifestSha256: sha(manifestBytes),
    bodyBookSha256: sha(bodyBytes) };
  const requests = book.originalRequestBook.requests;
  f.options.roster = book.cases.map((row, slot) => ({ originalKey: row.key, slot,
    request: requests[slot], requestValueSha256: row.originalRequestValueSha256,
    fieldOrder: Object.keys(requests[slot].dependencies), unsupportedReason: row.unsupportedReason }));
  assert.ok(f.options.roster.every((row) => row.fieldOrder.length === 17));
  const writer = await f.create(), progress = writer.snapshot();
  assert.deepEqual(progress.rows.map((row) => [row.slot, row.originalKey, row.unsupportedReason]),
    book.cases.map((row, slot) => [slot, row.key, row.unsupportedReason]));
  const storedSetup = JSON.parse(await fs.readFile(progress.setupRef.path, 'utf8'));
  assert.deepEqual(storedSetup.roster.map((row) => row.request), requests);
  assert.deepEqual(storedSetup.roster.map((row) => row.request.descriptor), manifest.entries);
  assert.equal(await fs.readFile(f.options.manifestRef.path, 'utf8'), genuine.manifestLiteral);
  assert.equal(await fs.readFile(f.options.bodyBookRef.path, 'utf8'), genuine.bodyBookLiteral);
  assert.equal(progress.wholeCohortComplete, false);
  for (const gate of gateNames) assert.equal(progress[gate], false);
});

test('filtered or reordered expectations cannot replace the physical whole books', async (t) => {
  for (const mutate of [
    (options) => { options.roster = options.roster.slice(0, 1); },
    (options) => { options.roster = [...options.roster].reverse(); },
  ]) {
    const f = await fixture(t, mutate);
    await assert.rejects(f.create, /Whole original|ordinal/);
    await assert.rejects(fs.lstat(f.options.outputDirectory), { code: 'ENOENT' });
  }
});

test('history eight-gate schema cannot replace either original body seven-gate declaration', async (t) => {
  for (const scope of ['book', 'case']) {
    const f = await fixture(t);
    const book = JSON.parse(await fs.readFile(f.options.bodyBookRef.path, 'utf8'));
    const selected = scope === 'book' ? book : book.cases[0];
    delete selected.numericComparisonEligible;
    selected.constraintCorrespondenceProved = false;
    selected.textScaleEquivalenceProved = false;
    const bytes = Buffer.from(JSON.stringify(book));
    await fs.writeFile(f.options.bodyBookRef.path, bytes);
    f.options.bodyBookRef = { ...f.options.bodyBookRef, sha256: sha(bytes), bytes: bytes.length };
    f.options.run.bodyBookSha256 = sha(bytes);
    await assert.rejects(f.create, /Original body book\/case seven-gate/);
    await assert.rejects(fs.lstat(f.options.outputDirectory), { code: 'ENOENT' });
  }
});

test('existing output, physical protected overlap and verifier options reject', async (t) => {
  const existing = await fixture(t);
  await fs.mkdir(existing.options.outputDirectory);
  await assert.rejects(existing.create, /must be new/);
  const overlap = await fixture(t, (options) => {
    options.outputDirectory = path.join(options.protectedPaths[0], 'inside-source');
  });
  await assert.rejects(overlap.create, /overlaps source/);
  const verifier = await fixture(t, (options) => { options.verifier = () => true; });
  await assert.rejects(verifier.create, /Closed Root journal setup/);
});

test('malformed source is retained exactly before any JSON decode and never retried', async (t) => {
  const f = await fixture(t), writer = await f.create();
  const literal = '{actual malformed incoming acquisition';
  const rawRef = await writer.retainRawSnapshot({ correlation: correlation(f), literal });
  assert.equal(await fs.readFile(rawRef.path, 'utf8'), literal);
  assert.equal(rawRef.mode, '0o600');
  const prior = writer.snapshot().lastPublishedLedgerRef;
  const priorBytes = await fs.readFile(prior.path);
  const error = await rejection(() => writer.validateRawSnapshot({ correlation: correlation(f), rawRef }));
  assert.equal(error.retainedRawLiteral, literal);
  assert.equal(writer.snapshot().rows[0].rawValidated, false);
  await rejection(() => writer.retainRawSnapshot({ correlation: correlation(f), literal: packet(f).literal }));
  assert.deepEqual(await fs.readFile(prior.path), priorBytes);
});

test('oversize incoming raw remains in memory without replacing the prior ledger', async (t) => {
  const f = await fixture(t), writer = await f.create();
  const prior = writer.snapshot().lastPublishedLedgerRef, bytes = await fs.readFile(prior.path);
  const literal = ' '.repeat(limits.maxFileBytes + 1);
  const error = await rejection(() => writer.retainRawSnapshot({ correlation: correlation(f), literal }));
  assert.equal(error.retainedRawLiteral, literal);
  assert.deepEqual(await fs.readdir(path.join(f.options.outputDirectory, 'raw')), []);
  assert.deepEqual(await fs.readFile(prior.path), bytes);
});

test('wrong source identity and proof-gate promotion fail only after durable raw', async (t) => {
  for (const mutate of [
    (value) => {
      const source = JSON.parse(value.sourceLiteral); source.observation.identity.sourceHead = 'e'.repeat(40);
      value.sourceLiteral = JSON.stringify(source); value.history.sourceLiteral = value.sourceLiteral;
    },
    (value) => { value.sourceAuthenticated = true; },
  ]) {
    const f = await fixture(t), writer = await f.create(), acquired = packet(f);
    mutate(acquired.value); const literal = JSON.stringify(acquired.value);
    const rawRef = await writer.retainRawSnapshot({ correlation: correlation(f), literal });
    await rejection(() => writer.validateRawSnapshot({ correlation: correlation(f), rawRef }));
    assert.equal(await fs.readFile(rawRef.path, 'utf8'), literal);
    assert.equal(writer.snapshot().rows[0].rawValidated, false);
    for (const key of gateNames) assert.equal(writer.snapshot()[key], false);
  }
});

test('an external byte-identical reference cannot nominate a journal record', async (t) => {
  const f = await fixture(t), writer = await f.create(), acquired = packet(f);
  const rawRef = await writer.retainRawSnapshot({ correlation: correlation(f), literal: acquired.literal });
  assert.equal(Object.isFrozen(rawRef), true);
  assert.throws(() => { rawRef.sha256 = 'e'.repeat(64); }, TypeError);
  const foreign = await writeNew(path.join(f.root, 'foreign.json'), acquired.literal);
  await rejection(() => writer.validateRawSnapshot({ correlation: correlation(f), rawRef: foreign }));
  assert.equal(await fs.readFile(rawRef.path, 'utf8'), acquired.literal);
});

test('actual raw directory replacement is terminal and preserves prior history bytes', async (t) => {
  const f = await fixture(t), writer = await f.create(), acquired = packet(f);
  const rawRef = await writer.retainRawSnapshot({ correlation: correlation(f), literal: acquired.literal });
  const prior = writer.snapshot().lastPublishedLedgerRef, bytes = await fs.readFile(prior.path);
  const directory = path.dirname(rawRef.path), retained = path.join(f.root, 'retained-original-raw');
  await fs.rename(directory, retained); await fs.mkdir(directory);
  const error = await rejection(() => writer.validateRawSnapshot({ correlation: correlation(f), rawRef }));
  assert.equal(error.retainedRawLiteral, acquired.literal);
  assert.equal(await fs.readFile(path.join(retained, path.basename(rawRef.path)), 'utf8'), acquired.literal);
  assert.deepEqual(await fs.readFile(prior.path), bytes);
});

test('accepted wire data is stored once in original order with all gates still false', async (t) => {
  const f = await fixture(t), writer = await f.create();
  for (const slot of [0, 2]) {
    const acquired = await raw(f, writer, slot), ref = await acceptData(f, writer, acquired, slot);
    const stored = await writer.persistAccepted({ correlation: correlation(f, slot),
      rawRef: acquired.rawRef, acceptExchangeRef: ref });
    const value = JSON.parse(await fs.readFile(stored.path, 'utf8'));
    assert.equal(value.acceptedHistory.sourceLiteral, acquired.sourceLiteral);
    assert.equal(value.acceptedHistory.status, 'accepted');
    for (const key of gateNames) assert.equal(value[key], false);
  }
  assert.equal(writer.snapshot().rows[1].rawAttempted, false);
  assert.equal(writer.snapshot().wholeCohortComplete, false);
  assert.equal(writer.snapshot().outerProducerEOFObserved, false);
  assert.equal(writer.snapshot().acceptedHistories.length, 2);
});

test('actual accepted-file collision preserves accepted history without overwrite', async (t) => {
  const f = await fixture(t), writer = await f.create(), acquired = await raw(f, writer);
  const acceptExchangeRef = await acceptData(f, writer, acquired);
  const collision = path.join(f.options.outputDirectory, 'accepted', path.basename(acquired.rawRef.path));
  await writeNew(collision, 'keep existing accepted destination');
  const error = await rejection(() => writer.persistAccepted({ correlation: correlation(f), rawRef: acquired.rawRef, acceptExchangeRef }));
  assert.equal(error.progress.acceptedHistories[0].status, 'accepted');
  assert.equal(error.progress.acceptedHistories[0].sourceLiteral, acquired.sourceLiteral);
  assert.equal(error.progress.rows[0].acceptedRef, null);
  assert.equal(await fs.readFile(collision, 'utf8'), 'keep existing accepted destination');
  assert.equal(await fs.readFile(acquired.rawRef.path, 'utf8'), acquired.literal);
});

test('ledger collision after accepted-file publication never rolls acceptance back', async (t) => {
  const f = await fixture(t), writer = await f.create(), acquired = await raw(f, writer);
  const acceptExchangeRef = await acceptData(f, writer, acquired);
  const previous = writer.snapshot().lastPublishedLedgerRef, bytes = await fs.readFile(previous.path);
  const sequence = Number(path.basename(previous.path).match(/^ledger-(\d+)\.json$/)[1]) + 1;
  const collision = path.join(path.dirname(previous.path), `ledger-${String(sequence).padStart(6, '0')}.json`);
  await writeNew(collision, 'keep pre-existing ledger');
  const error = await rejection(() => writer.persistAccepted({ correlation: correlation(f), rawRef: acquired.rawRef, acceptExchangeRef }));
  const stored = error.progress.rows[0].acceptedRef;
  assert.ok(stored);
  assert.equal(JSON.parse(await fs.readFile(stored.path, 'utf8')).acceptedHistory.status, 'accepted');
  assert.equal(error.progress.acceptedHistories[0].sourceLiteral, acquired.sourceLiteral);
  assert.deepEqual(await fs.readFile(previous.path), bytes);
  assert.equal(await fs.readFile(collision, 'utf8'), 'keep pre-existing ledger');
});

test('post-accept control-file mutation preserves the already observed accepted history', async (t) => {
  const f = await fixture(t), writer = await f.create(), acquired = await raw(f, writer);
  const acceptExchangeRef = await acceptData(f, writer, acquired);
  await fs.writeFile(acceptExchangeRef.path, '{}');
  const error = await rejection(() => writer.persistAccepted({ correlation: correlation(f), rawRef: acquired.rawRef, acceptExchangeRef }));
  assert.equal(error.progress.acceptedHistories[0].status, 'accepted');
  assert.equal(error.progress.acceptedHistories[0].sourceLiteral, acquired.sourceLiteral);
  assert.equal(error.progress.rows[0].acceptedRef, null);
});

test('failed post-accept outer reply remains historical accepted data and cannot be stored as success', async (t) => {
  const f = await fixture(t), writer = await f.create(), acquired = await raw(f, writer);
  const acceptExchangeRef = await acceptData(f, writer, acquired, 0,
    { state: 'failed', primaryError: 'synthetic post-accept guard failure' });
  const error = await rejection(() => writer.persistAccepted({ correlation: correlation(f), rawRef: acquired.rawRef, acceptExchangeRef }));
  assert.equal(error.progress.acceptedHistories[0].status, 'accepted');
  assert.equal(error.progress.rows[0].acceptedRef, null);
});

test('getters are never executed and unsupported/repeated raw cannot fabricate reads', async (t) => {
  const getterFixture = await fixture(t), getterWriter = await getterFixture.create();
  let called = 0;
  const value = {};
  Object.defineProperty(value, 'correlation', { enumerable: true, get() { called++; return correlation(getterFixture); } });
  await assert.rejects(() => getterWriter.retainControlExchange(value), /accessors/);
  assert.equal(called, 0);
  const unsupported = await fixture(t), unsupportedWriter = await unsupported.create();
  await rejection(() => unsupportedWriter.retainRawSnapshot({ correlation: correlation(unsupported, 1), literal: packet(unsupported, 1).literal }));
  assert.ok(unsupportedWriter.snapshot().rows.every((row) => row.rawAttempted === false));
  const repeated = await fixture(t), repeatedWriter = await repeated.create(), acquired = packet(repeated);
  await repeatedWriter.retainRawSnapshot({ correlation: correlation(repeated), literal: acquired.literal });
  await rejection(() => repeatedWriter.retainRawSnapshot({ correlation: correlation(repeated), literal: acquired.literal }));
  assert.equal((await fs.readdir(path.join(repeated.options.outputDirectory, 'raw'))).length, 1);
});
