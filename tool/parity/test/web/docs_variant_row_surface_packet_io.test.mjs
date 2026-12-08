import test from 'node:test';
import assert from 'node:assert/strict';
import * as fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { createVariantRowSurfacePacketWriter, VariantRowSurfacePacketIOError } from '../../src/web/docs_variant_row_surface_packet_io.mjs';
import { createFrameContextPacketWriter, FrameContextPacketIOError } from '../../src/web/docs_frame_context_packet_io.mjs';

// Real temporary filesystem controls over synthetic wire data, never a mounted
// read, typed Dart decode, source authentication or browser durability claim.
const fields = Array.from({ length: 17 }, (_, i) => `synthetic-${i}`);
const roster = () => ['first', 'unsupported', 'last'].map((key) => ({
  key, request: { synthetic: true, key }, fieldOrder: [...fields],
  unsupportedReason: key === 'unsupported' ? 'Explicit unsupported body.' : null,
}));
const packet = (error = null) => JSON.stringify({
  schemaVersion: 1, sourceRecord: { synthetic: 'sealed-source' },
  audit: { sourceReadStatus: 'sampled', contextAvailability: error ? 'unavailable' : 'available',
    sourceAuthenticated: false, pairEligible: false }, error,
});
const decode = async (value) => ({ sourceRecord: value.sourceRecord, audit: value.audit });
async function fixture(t, factory = createVariantRowSurfacePacketWriter) {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), 'coui-ordinary-io-'));
  t.after(async () => { await fs.rm(root, { recursive: true, force: true }); });
  const input = path.join(root, 'book.json');
  await fs.writeFile(input, 'literal input');
  const output = path.join(root, 'packets');
  const writer = await factory({ outputDirectory: output, protectedPaths: [input], roster: roster() });
  const prior = writer.snapshot().lastPublishedLedgerRef;
  return { root, output, writer, prior, priorBytes: await fs.readFile(prior.path) };
}
async function one(directory) {
  const names = await fs.readdir(directory);
  assert.equal(names.length, 1);
  return path.join(directory, names[0]);
}
async function rejection(operation, Type = VariantRowSurfacePacketIOError) {
  try { await operation(); assert.fail('Expected explicit failure.'); }
  catch (error) { assert.ok(error instanceof Type); return error; }
}

test('ordinary raw literal is closed before decode and historical record before validator', async (t) => {
  const f = await fixture(t);
  const literal = packet();
  const result = await f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async (value) => {
      assert.equal(await fs.readFile(await one(path.join(f.output, 'raw')), 'utf8'), literal);
      assert.deepEqual(await fs.readdir(path.join(f.output, 'records')), []);
      return decode(value);
    },
    validateCurrentRead: async () => {
      assert.deepEqual(JSON.parse(await fs.readFile(await one(path.join(f.output, 'records')), 'utf8')),
        await decode(JSON.parse(literal)));
      return true;
    },
  });
  assert.equal(result.writes.raw.flushed, true);
  assert.equal(result.writes.raw.closed, true);
  const ledger = JSON.parse(await fs.readFile(result.writes.ledger.ref.path, 'utf8'));
  assert.equal(ledger.quantityId, 'docs-original-variant-row-surface-packet-io-v1-unpaired');
  assert.deepEqual(ledger.rows.map((row) => row.sourceReadStatus), ['sampled', 'unsupported', 'unattempted']);
  assert.deepEqual(await fs.readFile(f.prior.path), f.priorBytes);
});

test('post-source body-context error remains primary with both raw records retained', async (t) => {
  const f = await fixture(t);
  const literal = packet('actual body context failed after selected source');
  const error = await rejection(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal, decodePacket: decode,
    validateCurrentRead: async () => false,
  }));
  assert.match(error.cause.message, /body context failed/);
  assert.equal(error.literalSnapshot, literal);
  assert.equal(error.outcome.sourceReadStatus, 'sampled');
  assert.equal(error.outcome.contextAvailability, 'unavailable');
  assert.equal(error.outcome.liveValidation.status, 'rejected');
  assert.deepEqual(error.validatedRecord, await decode(JSON.parse(literal)));
  assert.equal(await fs.readFile(error.outcome.writes.raw.ref.path, 'utf8'), literal);
  assert.equal(error.outcome.writes.ledger.status, 'written');
});

test('wrong namespace decoder failure happens after raw and never reaches live validation', async (t) => {
  const f = await fixture(t);
  const literal = packet();
  const error = await rejection(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async () => { throw new Error('wrong ordinary semantic namespace'); },
    validateCurrentRead: async () => assert.fail('No validated packet.'),
  }));
  assert.equal(await fs.readFile(error.outcome.writes.raw.ref.path, 'utf8'), literal);
  assert.equal(error.validatedRecord, null);
  assert.match(error.outcome.decodeError, /wrong ordinary semantic namespace/);
  assert.equal(error.outcome.liveValidation.status, 'notAttempted');
});

test('repeated and unsupported rows throw the selected protocol error without new writes', async (t) => {
  const f = await fixture(t);
  const options = { key: 'first', literalSnapshot: packet(), decodePacket: decode, validateCurrentRead: async () => true };
  await f.writer.publishPacket(options);
  const before = await fs.readdir(path.join(f.output, 'raw'));
  for (const key of ['first', 'unsupported', 'foreign']) {
    const error = await rejection(() => f.writer.publishPacket({ ...options, key }));
    assert.equal(error.name, 'VariantRowSurfacePacketIOError');
    assert.match(error.message, /Invalid or repeated serial/);
    assert.equal(error.literalSnapshot, options.literalSnapshot);
  }
  assert.deepEqual(await fs.readdir(path.join(f.output, 'raw')), before);
});

test('legacy wrapper preserves its exact quantity error name and outcome contract', async (t) => {
  const f = await fixture(t, createFrameContextPacketWriter);
  const error = await rejection(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: packet('legacy post-source failure'),
    decodePacket: decode, validateCurrentRead: async () => true,
  }), FrameContextPacketIOError);
  assert.equal(error.name, 'FrameContextPacketIOError');
  assert.equal(error.message, 'Frame-context packet has explicit read/publication failure.');
  const ledger = JSON.parse(await fs.readFile(error.outcome.writes.ledger.ref.path, 'utf8'));
  assert.equal(ledger.quantityId, 'docs-frame-context-packet-io-v1-unpaired');
  class CallerSubclass extends FrameContextPacketIOError {}
  assert.equal(new CallerSubclass('same', { cause: null, outcome: {}, literalSnapshot: 'x', validatedRecord: null }).name,
    'FrameContextPacketIOError');
  assert.equal(error.outcome.sourceReadStatus, 'sampled');
});

test('raw directory ownership failure stops all later rows and retains incoming literal', async (t) => {
  const f = await fixture(t);
  const raw = path.join(f.output, 'raw');
  await fs.rmdir(raw);
  await fs.writeFile(raw, 'real obstruction', { flag: 'wx' });
  const literal = packet();
  const first = await rejection(() => f.writer.publishPacket({
    key: 'first', literalSnapshot: literal,
    decodePacket: async () => assert.fail('Ownership failed before decoder.'),
    validateCurrentRead: async () => assert.fail('Ownership failed before live check.'),
  }));
  assert.equal(first.literalSnapshot, literal);
  assert.equal(first.validatedRecord, null);
  await rejection(() => f.writer.publishPacket({
    key: 'last', literalSnapshot: literal, decodePacket: decode,
    validateCurrentRead: async () => assert.fail('Terminal IO refuses another row.'),
  }));
  assert.equal(await fs.readFile(raw, 'utf8'), 'real obstruction');
  assert.deepEqual(await fs.readFile(f.prior.path), f.priorBytes);
});
