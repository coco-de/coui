import test from 'node:test';
import assert from 'node:assert/strict';
import * as fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { createFrameContextPacketWriter, FrameContextPacketIOError } from '../../src/web/docs_frame_context_packet_io.mjs';

// Synthetic JSON only: these controls qualify filesystem sequencing/retention,
// not Dart DTO decoding, an actual browser read, factory execution or source auth.
const fields = Array.from({ length: 17 }, (_, index) => `synthetic-field-${index}`);
const roster = () => ['first', 'unsupported', 'last'].map((key) => ({
  key, request: { key, syntheticRequest: true, fields: [...fields] },
  fieldOrder: [...fields], unsupportedReason: key === 'unsupported' ? 'synthetic unsupported declaration' : null,
}));
const packet = ({ error = null, availability = 'available' } = {}) => JSON.stringify({
  schemaVersion: 1,
  sourceRecord: { syntheticCompletedSource: true, retained: ['literal', 1, null] },
  audit: { sourceReadStatus: 'sampled', contextAvailability: availability,
    fieldReferences: fields.map((field) => ({ field, synthetic: true })),
    sourceAuthenticated: false, pairEligible: false },
  error,
});
const decoder = async (value) => ({ sourceRecord: value.sourceRecord, audit: value.audit });
const current = async () => true;

async function fixture(t) {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), 'coui-context-io-'));
  t.after(async () => { await fs.rm(root, { recursive: true, force: true }); });
  const source = path.join(root, 'source');
  const input = path.join(root, 'book.json');
  await fs.mkdir(source);
  await fs.writeFile(input, '{"synthetic":true}');
  const output = path.join(root, 'output');
  const writer = await createFrameContextPacketWriter({ outputDirectory: output, protectedPaths: [source, input], roster: roster() });
  const prior = writer.snapshot().lastPublishedLedgerRef;
  return { root, source, input, output, writer, prior, priorBytes: await fs.readFile(prior.path) };
}

async function captureFailure(operation) {
  try { await operation(); assert.fail('Expected explicit publication/read failure.'); }
  catch (error) { assert.ok(error instanceof FrameContextPacketIOError); return error; }
}
async function oneFile(directory) {
  const names = await fs.readdir(directory);
  assert.equal(names.length, 1);
  return path.join(directory, names[0]);
}
async function assertPriorUnchanged(f) {
  assert.deepEqual(await fs.readFile(f.prior.path), f.priorBytes);
}

test('raw flushed/closed before decoder, record before live validator, full roster remains ordered', async (t) => {
  const f = await fixture(t);
  const literal = packet();
  let decoded = false;
  const outcome = await f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async (envelope) => {
      assert.equal(await fs.readFile(await oneFile(path.join(f.output, 'raw')), 'utf8'), literal);
      assert.deepEqual(await fs.readdir(path.join(f.output, 'records')), []);
      decoded = true;
      return decoder(envelope);
    },
    validateCurrentRead: async () => {
      assert.equal(decoded, true);
      assert.deepEqual(JSON.parse(await fs.readFile(await oneFile(path.join(f.output, 'records')), 'utf8')),
        { sourceRecord: JSON.parse(literal).sourceRecord, audit: JSON.parse(literal).audit });
      return true;
    },
  });
  assert.equal(outcome.writes.raw.flushed, true);
  assert.equal(outcome.writes.raw.closed, true);
  assert.equal(outcome.writes.validated.status, 'written');
  assert.equal(outcome.writes.ledger.status, 'written');
  assert.equal(outcome.liveValidation.status, 'current');
  assert.equal(outcome.sourceReadStatus, 'sampled');
  const ledger = JSON.parse(await fs.readFile(outcome.writes.ledger.ref.path, 'utf8'));
  assert.deepEqual(ledger.rows.map((row) => row.key), ['first', 'unsupported', 'last']);
  assert.deepEqual(ledger.rows.map((row) => row.sourceReadStatus), ['sampled', 'unsupported', 'unattempted']);
  for (const row of ledger.rows) assert.deepEqual(row.requestedFieldOrder, fields);
  assert.equal(ledger.sourceAuthenticated, false);
  assert.equal(ledger.pairEligible, false);
  assert.deepEqual(ledger.previousLedgerRef, f.prior);
  await assertPriorUnchanged(f);
});

test('invalid literal is retained raw, never credited and never reaches decoder/live callback', async (t) => {
  const f = await fixture(t);
  const literal = '{"incomplete":';
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async () => assert.fail('Invalid raw must not reach decoder.'),
    validateCurrentRead: async () => assert.fail('Invalid raw must not reach live validator.'),
  }));
  assert.equal(await fs.readFile(failure.outcome.writes.raw.ref.path, 'utf8'), literal);
  assert.equal(failure.literalSnapshot, literal);
  assert.equal(failure.outcome.sourcePacketValidated, false);
  assert.equal(failure.outcome.sourceReadStatus, 'notCompleted');
  assert.equal(failure.outcome.writes.validated.status, 'notAttempted');
  assert.equal(failure.outcome.writes.ledger.status, 'written');
  await assertPriorUnchanged(f);
});

test('semantic decoder rejection after raw keeps literal and separates decode failure', async (t) => {
  const f = await fixture(t);
  const literal = packet();
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async () => { throw new Error('synthetic typed-link mismatch'); },
    validateCurrentRead: async () => assert.fail('Rejected record has no live claim.'),
  }));
  assert.match(failure.outcome.decodeError, /typed-link mismatch/);
  assert.equal(await fs.readFile(failure.outcome.writes.raw.ref.path, 'utf8'), literal);
  assert.equal(failure.validatedRecord, null);
  assert.equal(failure.outcome.liveValidation.status, 'notAttempted');
  await assertPriorUnchanged(f);
});

test('real records-directory failure after raw retains validated in-memory source and full ledger', async (t) => {
  const f = await fixture(t);
  const literal = packet();
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async (envelope) => {
      await fs.rmdir(path.join(f.output, 'records'));
      await fs.writeFile(path.join(f.output, 'records'), 'real filesystem obstruction');
      return decoder(envelope);
    },
    validateCurrentRead: async () => assert.fail('Do not issue later work after IO failure.'),
  }));
  assert.equal(failure.outcome.writes.raw.status, 'written');
  assert.equal(failure.outcome.writes.validated.status, 'failed');
  assert.equal(failure.outcome.writes.ledger.status, 'written');
  assert.equal(failure.outcome.sourceReadStatus, 'sampled');
  assert.deepEqual(failure.validatedRecord.sourceRecord, JSON.parse(literal).sourceRecord);
  assert.equal(await fs.readFile(failure.outcome.writes.raw.ref.path, 'utf8'), literal);
  await assertPriorUnchanged(f);
});

test('real exclusive ledger collision after validated record preserves prior and collision bytes', async (t) => {
  const f = await fixture(t);
  const collision = path.join(f.output, 'ledgers', 'ledger-000001.json');
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: packet(), decodePacket: decoder,
    validateCurrentRead: async () => { await fs.writeFile(collision, 'owned-test collision', { flag: 'wx' }); return true; },
  }));
  assert.equal(failure.outcome.writes.raw.status, 'written');
  assert.equal(failure.outcome.writes.validated.status, 'written');
  assert.equal(failure.outcome.writes.ledger.status, 'failed');
  assert.equal(failure.outcome.writes.ledger.publication.published, false);
  assert.equal(await fs.readFile(collision, 'utf8'), 'owned-test collision');
  assert.deepEqual(f.writer.snapshot().lastPublishedLedgerRef, f.prior);
  assert.ok((await fs.readdir(path.join(f.output, 'ledgers'))).some((name) => name.endsWith('.stage')));
  await assertPriorUnchanged(f);
  const again = await captureFailure(() => f.writer.publishPacket({
    key: 'last', literalSnapshot: packet(), decodePacket: decoder, validateCurrentRead: current,
  }));
  assert.match(again.message, /Invalid or repeated/);
});

test('client post-source error retains sampled/unavailable source and original primary error', async (t) => {
  const f = await fixture(t);
  const literal = packet({ error: 'synthetic context construction failed after source', availability: 'unavailable' });
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal, decodePacket: decoder,
    validateCurrentRead: async () => { throw new Error('later synthetic live failure'); },
  }));
  assert.match(failure.cause.message, /context construction failed after source/);
  assert.equal(failure.outcome.clientError, JSON.parse(literal).error);
  assert.equal(failure.outcome.sourceReadStatus, 'sampled');
  assert.equal(failure.outcome.contextAvailability, 'unavailable');
  assert.equal(failure.outcome.liveValidation.status, 'failed');
  assert.equal(failure.outcome.writes.validated.status, 'written');
  assert.equal(failure.outcome.writes.ledger.status, 'written');
  assert.equal(await fs.readFile(failure.outcome.writes.raw.ref.path, 'utf8'), literal);
  await assertPriorUnchanged(f);
});

test('later false validator retains historically available context without a current PASS', async (t) => {
  const f = await fixture(t);
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: packet(), decodePacket: decoder, validateCurrentRead: async () => false,
  }));
  assert.equal(failure.outcome.sourceReadStatus, 'sampled');
  assert.equal(failure.outcome.contextAvailability, 'available');
  assert.equal(failure.outcome.liveValidation.status, 'rejected');
  assert.equal(failure.outcome.writes.ledger.status, 'written');
  assert.equal(failure.outcome.sourceAuthenticated, false);
  await assertPriorUnchanged(f);
});

test('no-response packet is raw evidence, not a completed source or context', async (t) => {
  const f = await fixture(t);
  const literal = JSON.stringify({ schemaVersion: 1, sourceRecord: null, audit: null, error: 'synthetic readiness deadline' });
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async () => assert.fail('Absent record cannot be decoded.'), validateCurrentRead: current,
  }));
  assert.equal(failure.outcome.sourcePacketValidated, false);
  assert.equal(failure.outcome.contextAvailability, 'unavailable');
  assert.equal(failure.outcome.writes.raw.status, 'written');
  assert.equal(failure.outcome.writes.validated.status, 'notAttempted');
  assert.equal(failure.outcome.clientError, 'synthetic readiness deadline');
});

test('existing outputs and physical source/input aliases reject without changing prior bytes', async (t) => {
  const f = await fixture(t);
  const original = await fs.readFile(f.prior.path);
  await assert.rejects(createFrameContextPacketWriter({ outputDirectory: f.output,
    protectedPaths: [f.source, f.input], roster: roster() }), /new owned path/);
  const alias = path.join(f.root, 'source-alias');
  await fs.symlink(f.source, alias, 'dir');
  await assert.rejects(createFrameContextPacketWriter({ outputDirectory: path.join(alias, 'hidden-output'),
    protectedPaths: [f.source, f.input], roster: roster() }), /overlaps/);
  assert.deepEqual(await fs.readFile(f.prior.path), original);
  await assert.rejects(fs.lstat(path.join(f.source, 'hidden-output')), { code: 'ENOENT' });
});

test('previous ledger corruption rejects new publication without replacing changed prior bytes', async (t) => {
  const f = await fixture(t);
  const altered = Buffer.from('synthetic derivative corruption');
  await fs.writeFile(f.prior.path, altered);
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: packet(), decodePacket: decoder, validateCurrentRead: current,
  }));
  assert.equal(failure.outcome.writes.ledger.status, 'failed');
  assert.match(failure.outcome.writes.ledger.error, /Previous owned ledger integrity changed/);
  assert.deepEqual(await fs.readFile(f.prior.path), altered);
  assert.equal(failure.outcome.writes.raw.status, 'written');
  assert.equal(failure.outcome.writes.validated.status, 'written');
});

test('repeated row rejects without overwriting any successful packet, record or ledger', async (t) => {
  const f = await fixture(t);
  const first = await f.writer.publishPacket({ key: 'first', literalSnapshot: packet(), decodePacket: decoder, validateCurrentRead: current });
  const refs = [first.writes.raw.ref, first.writes.validated.ref, first.writes.ledger.ref];
  const before = await Promise.all(refs.map(async (ref) => ({ bytes: await fs.readFile(ref.path), stat: await fs.stat(ref.path, { bigint: true }) })));
  await captureFailure(() => f.writer.publishPacket({ key: 'first', literalSnapshot: packet({ error: 'must not replace' }), decodePacket: decoder, validateCurrentRead: current }));
  for (let index = 0; index < refs.length; index++) {
    assert.deepEqual(await fs.readFile(refs[index].path), before[index].bytes);
    const stat = await fs.stat(refs[index].path, { bigint: true });
    assert.equal(stat.mode, before[index].stat.mode);
    assert.equal(stat.mtimeNs, before[index].stat.mtimeNs);
  }
});

test('roster input and snapshots cannot replace the retained ordered declarations', async (t) => {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), 'coui-context-roster-'));
  t.after(async () => { await fs.rm(root, { recursive: true, force: true }); });
  const source = path.join(root, 'source'); await fs.mkdir(source);
  const original = roster();
  const writer = await createFrameContextPacketWriter({ outputDirectory: path.join(root, 'out'), protectedPaths: [source], roster: original });
  original[0].fieldOrder.reverse(); original[0].request.key = 'foreign'; original.pop();
  assert.deepEqual(writer.snapshot().rows.map((row) => row.key), ['first', 'unsupported', 'last']);
  assert.deepEqual(writer.snapshot().rows[0].requestedFieldOrder, fields);
  assert.throws(() => writer.snapshot().rows.pop(), TypeError);
});


test('absolute protection snapshot survives caller mutation and CWD drift; relative paths reject', async (t) => {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), 'coui-context-paths-'));
  t.after(async () => { await fs.rm(root, { recursive: true, force: true }); });
  const source = path.join(root, 'source');
  const elsewhere = path.join(root, 'elsewhere');
  await fs.mkdir(source); await fs.mkdir(elsewhere);
  const protectedPaths = [source];
  const output = path.join(source, 'must-not-be-created');
  const originalCwd = process.cwd();
  try {
    // The async constructor reaches its first real fs await before returning.
    // Mutating the caller array now must not remove the original protection.
    const creation = createFrameContextPacketWriter({ outputDirectory: output, protectedPaths, roster: roster() });
    protectedPaths[0] = elsewhere;
    process.chdir(elsewhere);
    await assert.rejects(creation, /overlaps/);
    await assert.rejects(fs.lstat(output), { code: 'ENOENT' });

    process.chdir(root);
    const relativeCreation = createFrameContextPacketWriter({
      outputDirectory: path.join(source, 'relative-must-not-be-created'),
      protectedPaths: ['source'], roster: roster(),
    });
    process.chdir(elsewhere);
    await assert.rejects(relativeCreation, /Absolute source\/input\/output path strings/);
    await assert.rejects(fs.lstat(path.join(source, 'relative-must-not-be-created')), { code: 'ENOENT' });
  } finally {
    process.chdir(originalCwd);
  }
});

test('actual raw-directory replacement is terminal even when a failure ledger can publish', async (t) => {
  const f = await fixture(t);
  await fs.rename(path.join(f.output, 'raw'), path.join(f.output, 'raw-preserved'));
  await fs.mkdir(path.join(f.output, 'raw'));
  const literal = packet();
  const failure = await captureFailure(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async () => assert.fail('Foreign raw directory must stop before decode.'),
    validateCurrentRead: async () => assert.fail('Ownership failure has no live call.'),
  }));
  assert.equal(failure.literalSnapshot, literal);
  assert.equal(failure.validatedRecord, null);
  assert.equal(failure.outcome.writes.raw.status, 'notAttempted');
  assert.equal(failure.outcome.writes.ledger.status, 'written');
  assert.match(failure.outcome.failures[0].error, /Owned publication directory changed/);
  const publishedBefore = await fs.readdir(path.join(f.output, 'ledgers'));
  const nextLiteral = packet({ error: 'second incoming snapshot must remain in memory' });
  const next = await captureFailure(() => f.writer.publishPacket({
    key: 'last', literalSnapshot: nextLiteral, decodePacket: decoder, validateCurrentRead: current,
  }));
  assert.match(next.message, /Invalid or repeated serial packet publication/);
  assert.equal(next.literalSnapshot, nextLiteral);
  assert.equal(next.outcome.rawSnapshotRetainedInMemory, true);
  assert.deepEqual(await fs.readdir(path.join(f.output, 'ledgers')), publishedBefore);
  assert.deepEqual(await fs.readdir(path.join(f.output, 'raw')), []);
  assert.deepEqual(await fs.readdir(path.join(f.output, 'raw-preserved')), []);
  await assertPriorUnchanged(f);
});
