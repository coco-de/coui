import {createHash, randomUUID} from 'node:crypto';
import {lstat, readFile} from 'node:fs/promises';
import path from 'node:path';
import {inflateSync} from 'node:zlib';
import {isDeepStrictEqual} from 'node:util';
import {cdpFrameDocumentURL} from './docs_live_source_document_url.mjs';

const namespace = 'docs-live-source-control-v1';
const bootstrapName = '__COUI_DOCS_LIVE_SOURCE_BOOTSTRAP_V1__';
const originBootstrapName = '__COUI_DOCS_SOURCE_ORIGIN_PROOF_BOOTSTRAP_V1__';
const authoredCaseBootstrapName = '__COUI_DOCS_AUTHORED_CASE_BOOTSTRAP_V1__';
const roleNamespace = 'docs-original-role-source-origin-control-v2';
const roleAuthoredBootstrapName = '__COUI_DOCS_ORIGINAL_ROLE_AUTHORED_CASE_BOOTSTRAP_V1__';
const roleBootstrapName = '__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_BOOTSTRAP_V2__';
// Only the fixed sibling acquisition below can populate this private map.
// It is never reconstructed from a channel-shaped candidate or stored JSON.
const originSessions = new WeakMap();
const authoredCaseSessions = new WeakMap();
const gates = ['sourceAuthenticated', 'sharedCaseAuthenticated',
  'sharedFrameProved', 'constraintCorrespondenceProved',
  'textScaleEquivalenceProved', 'cropCorrespondenceProved',
  'wholePaintExtentProved', 'pairEligible'];
const replyKeys = ['schemaVersion', 'kind', 'namespace', 'operation', 'runId',
  'originalKey', 'slot', 'state', 'factoryCalls', 'primaryError', 'contextError',
  'abortError', 'cleanupError', 'history', ...gates];
const assert = (value, message) => { if (!value) throw new Error(message); };
const errorText = error => String(error?.stack || error);
const sha = bytes => createHash('sha256').update(bytes).digest('hex');

/** Closed capture data only. It never represents an admitted source or frame. */
export function parseViewportFrameSpec(literal) {
  assert(typeof literal === 'string', 'Whole-viewport declaration literal required');
  const value = JSON.parse(literal), frame = value?.frame;
  const keys = ['schemaVersion', 'quantityId', 'profile', 'frame', 'layoutPolicy',
    'coordinateSpace', 'extent', ...gates];
  assert(value && Object.keys(value).length === keys.length && keys.every(k => Object.hasOwn(value, k)) &&
    value.schemaVersion === 1 && value.quantityId === 'variant-row-whole-viewport-frame-v1' &&
    value.profile === 'original-normal-variant-row-v1' &&
    value.layoutPolicy === 'retain-original-normal-stage-and-host' &&
    value.coordinateSpace === 'actual-viewport-origin' && value.extent === 'finite-viewport-only' &&
    gates.every(k => value[k] === false) && frame && Object.keys(frame).length === 5 &&
    ['x', 'y', 'width', 'height', 'pixelRatio'].every(k => Number.isSafeInteger(frame[k])) &&
    frame.x === 0 && frame.y === 0 && frame.width === 800 && frame.height === 1200 && frame.pixelRatio === 1,
    'Unknown whole-viewport declaration');
  return Object.freeze({...value, frame: Object.freeze({...frame})});
}

// Same finite border-quad recipe and rounding as element_capture.dart. In
// particular, Math.round(-0.5) is not Dart's (-0.5).round(). No paint expansion.
function selectedRootGeometry(model, view, domRect) {
  const quad = model?.border;
  assert(Array.isArray(quad) && quad.length === 8 && quad.every(Number.isFinite),
    'Selected root requires its actual finite CDP border quad');
  const xs = [quad[0], quad[2], quad[4], quad[6]], ys = [quad[1], quad[3], quad[5], quad[7]];
  const left = Math.min(...xs), top = Math.min(...ys);
  const width = Math.max(...xs) - left, height = Math.max(...ys) - top;
  const round = value => value < 0 ? -Math.floor(-value + 0.5) : Math.floor(value + 0.5);
  const documentLeft = left + view.scrollX, documentTop = top + view.scrollY;
  const x = round(documentLeft), y = round(documentTop);
  const clip = {x, y, width: round(width + documentLeft - x),
    height: round(height + documentTop - y), scale: 1};
  assert(width > 0 && height > 0 && Object.values(clip).every(Number.isSafeInteger) &&
    clip.width > 0 && clip.height > 0, 'Selected root requires a finite nonempty border clip');
  return {boxModel: structuredClone(model), borderQuad: [...quad],
    borderBounds: {left, top, width, height}, view: {...view}, domRect: {...domRect}, clip,
    rounding: 'Dart-round-ties-away-from-zero',
    boundary: 'finite-original-Button-geometry-border-box',
    ...Object.fromEntries(gates.map(key => [key, false]))};
}

// CDP emits ordinary non-interlaced 8-bit RGB/RGBA PNG. Decode the complete
// bounded raster, including chunk CRC, zlib checksum and all scanline filters;
// an IHDR alone is not an image decode. Preserve the original compressed bytes.
function decodeSelectedRootPng(bytes, maxBytes) {
  assert(bytes.length <= maxBytes && bytes.subarray(0, 8).equals(
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10])), 'Selected root PNG signature/byte budget changed');
  const crc = data => {
    let value = 0xffffffff;
    for (const byte of data) {
      value ^= byte;
      for (let bit = 0; bit < 8; bit++) value = (value >>> 1) ^ (value & 1 ? 0xedb88320 : 0);
    }
    return (value ^ 0xffffffff) >>> 0;
  };
  let offset = 8, header = null, ended = false, dataEnded = false;
  const chunks = [];
  while (offset < bytes.length) {
    assert(offset + 12 <= bytes.length && !ended, 'Selected root PNG chunk truncated');
    const length = bytes.readUInt32BE(offset), end = offset + 12 + length;
    assert(end <= bytes.length, 'Selected root PNG chunk length changed');
    const typeBytes = bytes.subarray(offset + 4, offset + 8);
    assert([...typeBytes].every(byte => byte >= 65 && byte <= 90 || byte >= 97 && byte <= 122) &&
      typeBytes[2] >= 65 && typeBytes[2] <= 90,
      'Selected root PNG chunk name/reserved bit changed');
    const type = typeBytes.toString('ascii'); // Raw bytes are ASCII letters, with reserved bit zero.
    const body = bytes.subarray(offset + 8, end - 4);
    assert(crc(bytes.subarray(offset + 4, end - 4)) === bytes.readUInt32BE(end - 4),
      'Selected root PNG CRC changed');
    if (!header) {
      assert(type === 'IHDR' && length === 13, 'Selected root PNG IHDR required');
      const width = body.readUInt32BE(0), height = body.readUInt32BE(4);
      assert(width > 0 && height > 0 && body[8] === 8 && [2, 6].includes(body[9]) &&
        body[10] === 0 && body[11] === 0 && body[12] === 0,
        'Selected root PNG requires ordinary non-interlaced RGB/RGBA');
      header = {pixelWidth: width, pixelHeight: height, channels: body[9] === 2 ? 3 : 4};
    } else if (type === 'IDAT') {
      assert(!dataEnded, 'Selected root PNG IDAT order changed'); chunks.push(body);
    } else if (type === 'IEND') {
      assert(length === 0 && chunks.length > 0, 'Selected root PNG IEND required'); ended = true;
    } else {
      assert(type !== 'IHDR' && /^[a-z]/.test(type), 'Unknown critical selected root PNG chunk');
      if (chunks.length) dataEnded = true;
    }
    offset = end;
  }
  assert(ended && header, 'Complete selected root PNG required');
  const stride = header.pixelWidth * header.channels, size = stride * header.pixelHeight;
  assert(Number.isSafeInteger(size) && size + header.pixelHeight <= Math.min(maxBytes * 16, 64 * 1024 * 1024),
    'Selected root decoded PNG byte budget exceeded');
  const compressed = Buffer.concat(chunks);
  const inflated = inflateSync(compressed, {maxOutputLength: size + header.pixelHeight, info: true});
  assert(inflated.engine.bytesWritten === compressed.length, 'Selected root PNG compressed tail changed');
  const decoded = inflated.buffer;
  assert(decoded.length === size + header.pixelHeight, 'Selected root PNG raster dimensions changed');
  const pixels = Buffer.alloc(size);
  for (let row = 0; row < header.pixelHeight; row++) {
    const start = row * (stride + 1), filter = decoded[start];
    assert(filter <= 4, 'Selected root PNG scanline filter changed');
    for (let x = 0; x < stride; x++) {
      const index = row * stride + x, a = x >= header.channels ? pixels[index - header.channels] : 0;
      const b = row ? pixels[index - stride] : 0;
      const c = row && x >= header.channels ? pixels[index - stride - header.channels] : 0;
      const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c);
      const prediction = filter === 0 ? 0 : filter === 1 ? a : filter === 2 ? b :
        filter === 3 ? Math.floor((a + b) / 2) : pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
      pixels[index] = (decoded[start + 1 + x] + prediction) & 255;
    }
  }
  return {...header, decodedRasterSha256: sha(pixels)};
}

/**
 * Required Root-owned journal interface, selected before this factory:
 *
 * retainControlExchange(actualExchange) -> immutable exchange file ref
 * decodeControlResult(exchangeRef) -> bounded historical JSON decoding
 * retainRawSnapshot({correlation, literal}) -> exact immutable UTF8 file ref
 * validateRawSnapshot({correlation, rawRef}) -> throws on data mismatch
 * persistAccepted({correlation, rawRef, acceptExchangeRef}) -> immutable file ref
 *
 * These are Root IO/data operations, never source-authority verdicts. Root's
 * concrete journal owns disjointness, freshness, fsync/close, bounded decoding,
 * immutable store/ledger rules and their real FS-failure tests. This module does
 * not duplicate that algorithm or accept a journal/verifier from a browser reply.
 */
export async function createWebDocsLiveSourceControlChannel({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}) {
  return acquireRootChannel({task, page, expectedURL, runId, originalKey, slot,
    rootJournal}, false);
}

/** Fixed sibling acquisition for the known origin worker. The original
 * export, bootstrap, one-method facade and command/reply grammar stay intact.
 * Both actual functions must come from ONE captured immutable capsule. */
export async function createWebDocsSourceOriginControlSession({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}) {
  return acquireRootChannel({task, page, expectedURL, runId, originalKey, slot,
    rootJournal}, true);
}

/** Fixed source-only role sibling; its actual functions are captured once. */
export async function createWebDocsOriginalRoleSourceOriginControlSession({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}) {
  return acquireRootChannel({task, page, expectedURL, runId, originalKey, slot,
    rootJournal}, true, false, true);
}

/** Same canonical channel with four retained original-role case functions. */
export async function createWebDocsOriginalRoleAuthoredCaseControlSession({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}) {
  return acquireRootChannel({task, page, expectedURL, runId, originalKey, slot,
    rootJournal}, true, true, true);
}

/** Fixed four-function sibling. Functions stay in their actual Page realm. */
export async function createWebDocsAuthoredCaseControlSession({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}) {
  return acquireRootChannel({task, page, expectedURL, runId, originalKey, slot,
    rootJournal}, true, true);
}

async function acquireRootChannel({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}, origin, authoredCase = false, roleGroups = false) {
  assert(task && page && page.spaceId === task.spaceId &&
    task.spaceId > 0 && task.ownership === 'agent',
    'Root must supply its actual independently selected goal task/page');
  const tabs = await task.tabs();
  const tab = tabs.find(value => value.label === page.label);
  assert(tab?.openedBy === 'agent', 'User/unknown-origin page is protected');
  assert(typeof expectedURL === 'string' && new URL(expectedURL).href === expectedURL &&
    typeof runId === 'string' && runId.length > 0 &&
    typeof originalKey === 'string' && originalKey.length > 0 &&
    Number.isSafeInteger(slot) && slot >= 0, 'Root case selection is incomplete');
  for (const name of ['retainControlExchange', 'decodeControlResult',
    'retainRawSnapshot', 'validateRawSnapshot', 'persistAccepted']) {
    assert(typeof rootJournal?.[name] === 'function',
      'The known Root journal integration is required: ' + name);
  }
  const group = 'docs-live-source-Root-' + randomUUID();
  let capturedFacade = null;
  let capturedCommand = null;
  const acquisitionHistory = [];
  try {
    await page.cdp('Runtime.enable');
    const tree = await page.cdp('Page.getFrameTree');
    const frame = tree.frameTree?.frame;
    assert(cdpFrameDocumentURL(frame) === expectedURL, 'Actual Root-selected document differs');
    const result = await page.events();
    // Page.events is destructive. Retain the complete native result before any
    // filtering so Root can later inspect lifecycle and uncaught-error evidence.
    acquisitionHistory.push({phase: 'initial-native-event-buffer', nativeResult: result});
    const events = Array.isArray(result) ? result : result?.events;
    assert(Array.isArray(events), 'Unsupported native Page.events buffer');
    const contexts = new Map();
    for (const event of events) {
      if (event.method === 'Runtime.executionContextsCleared') contexts.clear();
      if (event.method === 'Runtime.executionContextDestroyed')
        contexts.delete(event.params.executionContextId);
      if (event.method === 'Runtime.executionContextCreated') {
        const context = event.params.context;
        if (context.auxData?.isDefault && context.auxData.frameId === frame.id)
          contexts.set(context.id, context);
      }
    }
    assert(contexts.size === 1, 'One actual default document context is required');
    const context = [...contexts.values()][0];
    const take = await page.cdp('Runtime.evaluate', {
      contextId: context.id,
      expression: `(() => { const take = globalThis[${JSON.stringify(roleGroups && authoredCase ? roleAuthoredBootstrapName : roleGroups ? roleBootstrapName : authoredCase ? authoredCaseBootstrapName : origin ? originBootstrapName : bootstrapName)}];
        if (typeof take !== 'function') throw new Error('Root bootstrap unavailable');
        return take(); })()`,
      objectGroup: group, returnByValue: false, awaitPromise: true,
    });
    acquisitionHistory.push({phase: 'bootstrap', nativeResponse: take});
    if (!take.exceptionDetails && take.result?.type === 'object' &&
        typeof take.result.objectId === 'string') capturedFacade = take.result.objectId;
    const correlation = Object.freeze({namespace: roleGroups ? roleNamespace : namespace, runId, originalKey, slot,
      space: task.spaceId, page: page.label, documentURL: expectedURL,
      executionContextId: context.id, frameId: frame.id});
    const bootstrapRef = await rootJournal.retainControlExchange({
      phase: 'bootstrap-take-before-open-and-factory', correlation,
      actualContextEvent: context, nativeResponse: take,
    });
    assert(!take.exceptionDetails && take.result?.type === 'object' &&
      typeof take.result.objectId === 'string', 'Known Root facade capture failed');
    const facadeId = take.result.objectId;
    const method = await page.cdp('Runtime.callFunctionOn', {
      objectId: facadeId,
      functionDeclaration: authoredCase ? `function() {
        const names = ['command', 'queryOriginProof', 'queryAuthoredCase',
          'requireAuthoredCaseCurrent'];
        const own = Object.getOwnPropertyNames(this);
        const descriptors = names.map(name => Object.getOwnPropertyDescriptor(this, name));
        if (!Object.isFrozen(this) || Object.getOwnPropertySymbols(this).length ||
            own.length !== names.length || !names.every(name => own.includes(name)) ||
            !descriptors.every(value => value && typeof value.value === 'function') ||
            new Set(descriptors.map(value => value.value)).size !== names.length)
          throw new Error('Known Root authored-case capsule changed');
        return Object.getOwnPropertyDescriptor(this, 'command').value;
      }` : origin ? `function() {
        const names = Object.getOwnPropertyNames(this);
        const command = Object.getOwnPropertyDescriptor(this, 'command');
        const proof = Object.getOwnPropertyDescriptor(this, 'queryOriginProof');
        if (!Object.isFrozen(this) || Object.getOwnPropertySymbols(this).length ||
            names.length !== 2 || !names.includes('command') ||
            !names.includes('queryOriginProof') ||
            !command || typeof command.value !== 'function' ||
            !proof || typeof proof.value !== 'function' ||
            command.value === proof.value)
          throw new Error('Known Root origin capsule changed');
        return command.value;
      }` : `function() {
        const names = Object.getOwnPropertyNames(this);
        const descriptor = Object.getOwnPropertyDescriptor(this, 'command');
        if (!Object.isFrozen(this) || Object.getOwnPropertySymbols(this).length ||
            names.length !== 1 || names[0] !== 'command' ||
            !descriptor || typeof descriptor.value !== 'function')
          throw new Error('Known Root facade changed');
        return descriptor.value;
      }`,
      objectGroup: group, returnByValue: false,
    });
    acquisitionHistory.push({phase: 'command-retention', nativeResponse: method});
    if (!method.exceptionDetails && method.result?.type === 'function' &&
        typeof method.result.objectId === 'string') capturedCommand = method.result.objectId;
    await rootJournal.retainControlExchange({
      phase: 'retain-command-before-open-and-factory', correlation,
      nativeResponse: method,
    });
    assert(!method.exceptionDetails && method.result?.type === 'function' &&
      typeof method.result.objectId === 'string', 'Known Root command capture failed');
    let proofId = null;
    if (origin) {
      const proof = await page.cdp('Runtime.callFunctionOn', {
        objectId: facadeId,
        functionDeclaration: authoredCase ? `function() {
        const names = ['command', 'queryOriginProof', 'queryAuthoredCase',
          'requireAuthoredCaseCurrent'];
        const own = Object.getOwnPropertyNames(this);
        const descriptors = names.map(name => Object.getOwnPropertyDescriptor(this, name));
        if (!Object.isFrozen(this) || Object.getOwnPropertySymbols(this).length ||
            own.length !== names.length || !names.every(name => own.includes(name)) ||
            !descriptors.every(value => value && typeof value.value === 'function') ||
            new Set(descriptors.map(value => value.value)).size !== names.length)
          throw new Error('Known Root authored-case capsule changed');
        return Object.getOwnPropertyDescriptor(this, 'queryOriginProof').value;
      }` : `function() {
          const names = Object.getOwnPropertyNames(this);
          const command = Object.getOwnPropertyDescriptor(this, 'command');
          const proof = Object.getOwnPropertyDescriptor(this, 'queryOriginProof');
          if (!Object.isFrozen(this) || Object.getOwnPropertySymbols(this).length ||
              names.length !== 2 || !names.includes('command') ||
              !names.includes('queryOriginProof') ||
              !command || typeof command.value !== 'function' ||
              !proof || typeof proof.value !== 'function' ||
              command.value === proof.value)
            throw new Error('Known Root origin capsule changed');
          return proof.value;
        }`,
        objectGroup: group, returnByValue: false,
      });
      acquisitionHistory.push({phase: 'origin-query-retention', nativeResponse: proof});
      await rootJournal.retainControlExchange({
        phase: 'retain-origin-query-from-same-capsule-before-open-and-factory',
        correlation, nativeResponse: proof,
      });
      assert(!proof.exceptionDetails && proof.result?.type === 'function' &&
        typeof proof.result.objectId === 'string', 'Known Root origin query capture failed');
      proofId = proof.result.objectId;
    }
    let caseId = null, caseGuardId = null;
    if (authoredCase) {
      for (const name of ['queryAuthoredCase', 'requireAuthoredCaseCurrent']) {
        const response = await page.cdp('Runtime.callFunctionOn', {
          objectId: facadeId,
          functionDeclaration: `function() {
            const names = ['command', 'queryOriginProof', 'queryAuthoredCase',
              'requireAuthoredCaseCurrent'];
            const own = Object.getOwnPropertyNames(this);
            const methods = names.map(key => Object.getOwnPropertyDescriptor(this, key));
            if (!Object.isFrozen(this) || Object.getOwnPropertySymbols(this).length ||
                own.length !== names.length || !names.every(key => own.includes(key)) ||
                !methods.every(value => value && typeof value.value === 'function') ||
                new Set(methods.map(value => value.value)).size !== names.length)
              throw new Error('Known Root authored-case capsule changed');
            return Object.getOwnPropertyDescriptor(this, ${JSON.stringify(name)}).value;
          }`, objectGroup: group, returnByValue: false,
        });
        acquisitionHistory.push({phase: 'authored-case-function-retention', method: name,
          nativeResponse: response});
        await rootJournal.retainControlExchange({
          phase: 'retain-authored-case-function-before-open-and-factory',
          method: name, correlation, nativeResponse: response,
        });
        assert(!response.exceptionDetails && response.result?.type === 'function' &&
          typeof response.result.objectId === 'string', 'Known Root case function capture failed');
        if (name === 'queryAuthoredCase') caseId = response.result.objectId;
        else caseGuardId = response.result.objectId;
      }
    }
    const channel = new WebDocsLiveSourceControlChannel(task, page, rootJournal,
      correlation, group, facadeId, method.result.objectId, bootstrapRef,
      acquisitionHistory, proofId, caseId, caseGuardId, roleGroups);
    return authoredCase ? authoredCaseSessions.get(channel) :
      origin ? originSessions.get(channel) : channel;
  } catch (primaryError) {
    const errors = [primaryError];
    // Before any open/start, close only the actual object captured above. Do
    // not reacquire a global or adopt a reply-provided replacement on IO failure.
    try {
      if (capturedCommand || capturedFacade) {
        const literal = JSON.stringify({namespace: roleGroups ? roleNamespace : namespace, operation: 'close', runId,
          originalKey: null, slot: null});
        const response = await page.cdp('Runtime.callFunctionOn', {
          objectId: capturedCommand || capturedFacade,
          functionDeclaration: capturedCommand
            ? 'function(literal) { return this(literal); }'
            : `function(literal) {
                const method = Object.getOwnPropertyDescriptor(this, 'command');
                if (!Object.isFrozen(this) || !method || typeof method.value !== 'function')
                  throw new Error('Captured Root facade unavailable for cleanup');
                return method.value(literal);
              }`,
          arguments: [{value: literal}], awaitPromise: true, returnByValue: false,
        });
        acquisitionHistory.push({phase: 'failed-acquisition-close', nativeResponse: response});
        if (response.exceptionDetails) throw new Error('Failed-acquisition close threw');
      }
    } catch (error) { errors.push(error); }
    try { await page.cdp('Runtime.releaseObjectGroup', {objectGroup: group}); }
    catch (error) { errors.push(error); }
    const failure = new AggregateError(errors, 'Root channel acquisition failed; no factory retry');
    failure.actualAcquisitionHistory = acquisitionHistory;
    throw failure;
  }
}

class WebDocsLiveSourceControlChannel {
  #task; #page; #journal; #correlation; #group; #facadeId; #commandId;
  #opened = false; #started = false; #acceptAttempted = false;
  #accepted = false; #closed = false; #lost = false;
  #rawRef = null; #acceptRef = null; #durableRef = null;
  #retainedRawLiteral = null;
  #terminalError = null; #inFlight = false; #exchanges = [];
  #closeAck = false; #closeError = null; #releaseError = null;
  #originQueryAttempted = false;
  #originQuerySucceeded = false;
  #originLiteral = null;
  #caseQueryAttempted = false;
  #caseQuerySucceeded = false;
  #caseLiteral = null;
  #rasterAttempted = false; #rasterRetired = false; #rasterLease = null;
  #viewportFrameAttempted = false; #viewportFrameRetired = false; #viewportFrameLease = null;
  #roleGroups; #groupFinished = false; #originalRoleAuthoredCase;

  constructor(task, page, journal, correlation, group, facadeId, commandId, bootstrapRef,
    acquisitionHistory, proofId = null, caseId = null, caseGuardId = null, roleGroups = false) {
    this.#task = task; this.#page = page; this.#journal = journal;
    this.#correlation = correlation; this.#group = group;
    this.#facadeId = facadeId; this.#commandId = commandId;
    this.#roleGroups = roleGroups;
    this.#originalRoleAuthoredCase = roleGroups && proofId !== null &&
      caseId !== null && caseGuardId !== null;
    this.#exchanges.push(...acquisitionHistory, {phase: 'bootstrap', ref: bootstrapRef});
    if (proofId !== null) originSessions.set(this, Object.freeze({
      control: this,
      queryOriginProof: () => this.#queryOriginProof(proofId),
    }));
    if (proofId !== null && caseId !== null && caseGuardId !== null) {
      authoredCaseSessions.set(this, Object.freeze({
        control: this,
        queryOriginProof: () => this.#queryOriginProof(proofId),
        queryAuthoredCase: () => this.#queryCase(caseId, true),
        requireAuthoredCaseCurrent: () => this.#queryCase(caseGuardId, false),
        ...(!roleGroups ? {
        captureSelectedRootRaster: maxBytes => this.#captureSelectedRootRaster(caseGuardId, maxBytes),
        retireSelectedRootRaster: () => { this.#rasterRetired = true; },
        beginSelectedLogicalSurface: maxBytes => this.#beginSelectedRootRaster(caseGuardId, maxBytes, true),
        retireSelectedLogicalSurface: () => { this.#rasterRetired = true; },
        captureViewportFrame: (spec, declarationSha256, maxBytes) =>
          this.#captureViewportFrame(caseGuardId, spec, declarationSha256, maxBytes),
        beginViewportFrame: (spec, declarationSha256, maxBytes) =>
          this.#beginViewportFrame(caseGuardId, spec, declarationSha256, maxBytes),
        retireViewportFrame: () => { this.#viewportFrameRetired = true; },
        } : {}),
      }));
    }
  }

  #callRootFunction(params) {
    // Two original-role authored runs hit Ego's default 15s limit.
    // Observed 15.02s x2 rounds to 60s; producer guards/deadlines still apply.
    // Keep legacy calls and their native Promise scheduling unchanged.
    return this.#originalRoleAuthoredCase
      ? this.#page.cdp('Runtime.callFunctionOn', params, {timeout: 60000})
      : this.#page.cdp('Runtime.callFunctionOn', params);
  }

  async #queryOriginProof(proofId) {
    assert(this.#accepted && this.#durableRef && !this.#closed &&
      !this.#terminalError && !this.#originQueryAttempted,
      'One origin query requires actual durable acceptance on this same session');
    this.#originQueryAttempted = true;
    try {
      await this.#requireRealm();
      assert(!this.#inFlight, 'A Root command is already in flight');
      this.#inFlight = true;
      let nativeResponse = null, nativeError = null;
      try {
        nativeResponse = await this.#callRootFunction({
          objectId: proofId,
          functionDeclaration: 'function() { return this(); }',
          arguments: [], objectGroup: this.#group,
          awaitPromise: true, returnByValue: false,
        });
      } catch (error) { nativeError = errorText(error); }
      finally { this.#inFlight = false; }
      const exchange = {phase: 'origin-proof-query', correlation: this.#correlation,
        nativeResponse, nativeError};
      this.#exchanges.push(exchange);
      assert(!nativeError && !nativeResponse?.exceptionDetails &&
        nativeResponse?.result?.type === 'string' &&
        typeof nativeResponse.result.value === 'string',
        nativeError || 'Actual same-session origin literal unavailable');
      // No proof field is decoded and no journal IO runs before the caller
      // retains this exact actual string. The sibling worker owns durability.
      this.#originQuerySucceeded = true; this.#originLiteral = nativeResponse.result.value;
      return Object.freeze({literal: nativeResponse.result.value, exchange});
    } catch (error) {
      this.#terminalError ??= errorText(error);
      throw error;
    }
  }

  async #queryCase(functionId, query) {
    assert(this.#accepted && this.#durableRef && this.#originQuerySucceeded &&
      !this.#closed && !this.#terminalError &&
      (query ? !this.#caseQueryAttempted : this.#caseQuerySucceeded),
      'Known current case query/guard requires this accepted same-session origin');
    if (query) this.#caseQueryAttempted = true;
    try {
      await this.#requireRealm();
      if (this.#rasterAttempted) this.#requireNoBufferedErrors();
      assert(!this.#closed && !this.#terminalError && !this.#inFlight,
        'Case invocation was closed or concurrent during its realm guard');
      this.#inFlight = true;
      let nativeResponse = null, nativeError = null;
      try {
        nativeResponse = await this.#callRootFunction({
          objectId: functionId,
          functionDeclaration: 'function() { return this(); }', arguments: [],
          objectGroup: this.#group, awaitPromise: true, returnByValue: false,
        });
      } catch (error) { nativeError = errorText(error); }
      finally { this.#inFlight = false; }
      const exchange = {phase: query ? 'authored-case-query' : 'authored-case-currentness',
        correlation: this.#correlation, nativeResponse, nativeError};
      this.#exchanges.push(exchange); // Whole actual native result before any IO/parse.
      assert(!nativeError && !nativeResponse?.exceptionDetails &&
        nativeResponse?.result?.type === 'string' &&
        typeof nativeResponse.result.value === 'string',
        nativeError || 'Actual same-session authored-case literal unavailable');
      if (this.#rasterAttempted) {
        await this.#requireRealm(); this.#requireNoBufferedErrors();
      }
      if (query) { this.#caseQuerySucceeded = true; this.#caseLiteral = nativeResponse.result.value; }
      return Object.freeze({literal: nativeResponse.result.value, exchange});
    } catch (error) {
      this.#terminalError ??= errorText(error);
      throw error;
    }
  }

  #requireNoBufferedErrors() {
    for (const exchange of this.#exchanges) {
      if (!Object.hasOwn(exchange, 'nativeResult')) continue;
      const events = Array.isArray(exchange.nativeResult) ? exchange.nativeResult : exchange.nativeResult?.events;
      assert(Array.isArray(events) && !events.some(event => event?.method === 'Runtime.exceptionThrown' ||
        event?.method === 'Runtime.consoleAPICalled' && event.params?.type === 'error'),
        'Selected-root capture observed an uncaught/error event');
    }
  }

  async #captureViewportFrame(functionId, spec, declarationSha256, maxBytes) {
    const held = await this.#beginViewportFrame(functionId, spec, declarationSha256, maxBytes);
    let primary = null;
    try { await held.capture(); } catch (error) { primary = error; }
    try { return await held.finish(primary === null); }
    catch (error) { throw primary ?? error; }
  }

  async #beginViewportFrame(functionId, spec, declarationSha256, maxBytes) {
    spec = parseViewportFrameSpec(JSON.stringify(spec));
    assert(/^[a-f0-9]{64}$/.test(declarationSha256), 'Actual frame declaration SHA required');
    assert(this.#accepted && this.#durableRef && this.#originQuerySucceeded && this.#caseQuerySucceeded &&
      !this.#viewportFrameAttempted && !this.#viewportFrameRetired && !this.#closed &&
      !this.#terminalError && !this.#inFlight && Number.isSafeInteger(maxBytes) && maxBytes > 0,
      'One whole-viewport capture requires this accepted current case');
    this.#viewportFrameAttempted = true; this.#inFlight = true;
    const capture = {geometry: null, pngBytes: null, decoded: null, guards: [],
      validated: false, failure: null, cleanupErrors: []};
    let lease = null, primary = null, active = null, busy = false, captured = false;
    let finishing = false, finished = false, capsule;
    const owner = this, entry = {};
    this.#viewportFrameLease = entry;
    const snapshot = () => ({...capture, geometry: structuredClone(capture.geometry),
      pngBytes: capture.pngBytes ? Buffer.from(capture.pngBytes) : null,
      decoded: structuredClone(capture.decoded), guards: [...capture.guards],
      cleanupErrors: [...capture.cleanupErrors]});
    const current = () => assert(!this.#closed && !this.#terminalError && !this.#viewportFrameRetired &&
      this.#viewportFrameLease === entry && !finished,
      'Whole-viewport capture retired during its operation');
    const fail = error => {
      primary ??= error; capture.failure = errorText(primary);
      this.#terminalError ??= capture.failure; this.#viewportFrameRetired = true;
      primary.viewportFrame = snapshot(); return primary;
    };
    const call = async (phase, method, params, cleanup = false) => {
      if (!cleanup) current();
      let nativeResponse = null, nativeError = null;
      try { nativeResponse = await this.#page.cdp(method, params); }
      catch (error) { nativeError = errorText(error); }
      this.#exchanges.push({phase, correlation: this.#correlation, nativeResponse, nativeError});
      assert(!nativeError && !nativeResponse?.exceptionDetails,
        nativeError || nativeResponse?.exceptionDetails?.text || 'Whole-viewport native operation failed');
      return nativeResponse;
    };
    const guard = async () => {
      await this.#requireRealm(); current(); this.#requireNoBufferedErrors();
      const response = await call('viewport-frame-currentness', 'Runtime.callFunctionOn', {
        objectId: lease, functionDeclaration: 'function(){return this.requireCurrent();}',
        objectGroup: this.#group, returnByValue: true});
      current(); assert(response.result?.type === 'string', 'Actual whole-viewport guard required');
      capture.guards.push(response.result.value);
      const value = JSON.parse(response.result.value), ack = value.currentness, view = value.view;
      parseViewportFrameSpec(JSON.stringify(value.spec));
      assert(ack?.namespace === 'docs-authored-variant-row-case-v1' && ack.runId === this.#correlation.runId &&
        ack.originalKey === this.#correlation.originalKey && ack.slot === this.#correlation.slot &&
        ack.platform === 'web' && ack.projectionLiteralSha256 === sha(Buffer.from(this.#caseLiteral)) &&
        gates.every(k => ack[k] === false && value[k] === false) &&
        value.frameSpecLiteralSha256 === declarationSha256 &&
        value.target === 'same-held-VariantRow-whole-viewport' && value.documentURL === this.#correlation.documentURL &&
        value.normalSceneFactoryCalls === 1 && view?.logicalWidth === spec.frame.width &&
        view.logicalHeight === spec.frame.height && view.devicePixelRatio === 1 &&
        view.scrollX === 0 && view.scrollY === 0 && view.visualScale === 1 &&
        view.visualOffsetLeft === 0 && view.visualOffsetTop === 0 &&
        value.frame?.x === 0 && value.frame.y === 0 && value.frame.width === spec.frame.width &&
        value.frame.height === spec.frame.height, 'Whole-viewport actual view/source correlation changed');
      for (const rect of [value.rootRect, value.stageRect]) {
        assert(rect && Object.keys(rect).length === 6 &&
          ['left', 'top', 'right', 'bottom', 'width', 'height'].every(k => Number.isFinite(rect[k])) &&
          rect.width > 0 && rect.height > 0, 'Whole-viewport actual normal owner geometry required');
      }
      const geometry = {...value}; delete geometry.currentness;
      if (capture.geometry) assert(JSON.stringify(geometry) === JSON.stringify(capture.geometry),
        'Whole-viewport geometry changed');
      else capture.geometry = geometry;
    };
    const operate = async (receiver, action) => {
      if (receiver !== capsule || busy || finishing || finished) {
        throw fail(new Error('Whole-viewport lease is private, serial and one-shot'));
      }
      current(); busy = true;
      active = Promise.resolve().then(action);
      try { return await active; }
      catch (error) { throw fail(error); }
      finally { busy = false; active = null; }
    };
    const finish = async completed => {
      assert(typeof completed === 'boolean' && !finishing && !finished,
        'Whole-viewport finish is one-shot');
      finishing = true;
      if (!completed) {
        this.#viewportFrameRetired = true; // Revoke before draining any pending native IO.
        primary ??= new Error('Whole-viewport capture incomplete');
      } else {
        try { current(); assert(captured && capture.decoded && !busy,
          'Completed actual capture is required before viewport finish'); }
        catch (error) { fail(error); }
      }
      if (active) await active.catch(() => {});
      if (lease) {
        try { await call('viewport-frame-finish', 'Runtime.callFunctionOn', {objectId: lease,
          functionDeclaration: 'function(completed){return this.finish(completed);}',
          arguments: [{value: completed && !primary && !this.#viewportFrameRetired}], objectGroup: this.#group,
          returnByValue: true}, true); }
        catch (error) { capture.cleanupErrors.push(errorText(error)); primary ??= error; }
        try { await call('viewport-frame-release', 'Runtime.releaseObject', {objectId: lease}, true); }
        catch (error) { capture.cleanupErrors.push(errorText(error)); primary ??= error; }
      }
      if (!primary) {
        try { await this.#requireRealm(); current(); this.#requireNoBufferedErrors(); }
        catch (error) { primary = error; }
      }
      finished = true; this.#inFlight = false;
      if (primary) throw fail(primary);
      capture.validated = true; return snapshot();
    };
    entry.finish = finish; entry.isFinished = () => finished;
    capsule = Object.freeze({
      requireCurrent(...args) {
        return operate(this, async () => {
          assert(args.length === 0, 'Viewport current is zero-argument');
          await guard();
          return Object.freeze({literal: capture.guards.at(-1),
            exchange: structuredClone(owner.#exchanges.at(-1))});
        });
      },
      capture(...args) {
        return operate(this, async () => {
          assert(args.length === 0 && !captured, 'Viewport capture is one-shot and zero-argument');
          captured = true;
          await guard(); await guard();
          const clip = {x: spec.frame.x, y: spec.frame.y, width: spec.frame.width, height: spec.frame.height, scale: 1};
          const shot = await call('viewport-frame-png', 'Page.captureScreenshot', {
            format: 'png', fromSurface: true, captureBeyondViewport: true, clip});
          assert(typeof shot.data === 'string' && shot.data.length <= Math.ceil(maxBytes / 3) * 4,
            'Whole-viewport PNG byte budget exceeded');
          capture.pngBytes = Buffer.from(shot.data, 'base64');
          assert(capture.pngBytes.toString('base64') === shot.data, 'Whole-viewport PNG base64 changed');
          await guard();
          capture.decoded = decodeSelectedRootPng(capture.pngBytes, maxBytes);
          assert(capture.decoded.pixelWidth === spec.frame.width && capture.decoded.pixelHeight === spec.frame.height,
            'Whole-viewport PNG extent changed');
          return snapshot();
        });
      },
      finish(completed) {
        assert(this === capsule, 'Only this actual viewport lease can finish');
        return finish(completed);
      },
    });
    try {
      await this.#requireRealm(); current();
      const acquired = await call('viewport-frame-acquire', 'Runtime.callFunctionOn', {
        objectId: functionId, functionDeclaration: 'function(){return this("capture-viewport-frame");}',
        arguments: [], objectGroup: this.#group, awaitPromise: true, returnByValue: false});
      lease = acquired.result?.objectId;
      assert(acquired.result?.type === 'object' && typeof lease === 'string', 'Actual viewport lease required');
      const checked = await call('viewport-frame-lease', 'Runtime.callFunctionOn', {
        objectId: lease, functionDeclaration: `function(){
          const keys=Object.getOwnPropertyNames(this);
          if(!Object.isFrozen(this)||Object.getOwnPropertySymbols(this).length||keys.length!==2||
            !['requireCurrent','finish'].every(k=>keys.includes(k))||
            typeof this.requireCurrent!=='function'||typeof this.finish!=='function')
            throw new Error('Actual viewport lease changed');
          return true;
        }`, objectGroup: this.#group, returnByValue: true});
      assert(checked.result?.value === true, 'Fixed viewport lease shape required');
      current();
      return capsule;
    } catch (error) {
      fail(error);
      try { await finish(false); } catch { /* Preserve the original acquisition error. */ }
      throw fail(error);
    }
  }

  async #captureSelectedRootRaster(functionId, maxBytes) {
    const held = await this.#beginSelectedRootRaster(functionId, maxBytes, false);
    let primary = null;
    try { await held.capture(); } catch (error) { primary = error; }
    try { return await held.finish(primary === null); }
    catch (error) { throw primary ?? error; }
  }

  async #beginSelectedRootRaster(functionId, maxBytes, logicalSurface) {
    assert(this.#accepted && this.#durableRef && this.#originQuerySucceeded && this.#caseQuerySucceeded &&
      !this.#rasterAttempted && !this.#rasterRetired && !this.#closed && !this.#terminalError &&
      !this.#inFlight && Number.isSafeInteger(maxBytes) && maxBytes > 0,
      'One fixed selected-root capture requires this accepted current case');
    this.#rasterAttempted = true; this.#inFlight = true;
    const capture = {geometry: null, rootRect: null, pngBytes: null, decoded: null, guards: [],
      validated: false, failure: null, cleanupErrors: [], ...(logicalSurface ? {logicalSurface: null} : {})};
    let lease = null, node = null, primary = null, active = null, busy = false;
    let captured = false, finishing = false, finished = false, capsule, guardExchange = null;
    let startupDone;
    const startup = new Promise(resolve => { startupDone = resolve; });
    let finishTask = null;
    const entry = {}; this.#rasterLease = entry;
    const snapshot = () => ({...capture, geometry: structuredClone(capture.geometry),
      rootRect: structuredClone(capture.rootRect), pngBytes: capture.pngBytes ? Buffer.from(capture.pngBytes) : null,
      decoded: structuredClone(capture.decoded), guards: [...capture.guards],
      cleanupErrors: [...capture.cleanupErrors],
      ...(logicalSurface ? {logicalSurface: structuredClone(capture.logicalSurface)} : {})});
    const current = () => assert(!this.#closed && !this.#terminalError && !this.#rasterRetired &&
      this.#rasterLease === entry && !finished, 'Selected-root capture retired during its actual operation');
    const fail = error => {
      primary ??= error; capture.failure = errorText(primary);
      this.#terminalError ??= capture.failure; this.#rasterRetired = true;
      primary[logicalSurface ? 'selectedLogicalSurface' : 'selectedRootRaster'] = snapshot(); return primary;
    };
    const logical = value => {
      const proof = value.logicalSurface, keys = ['schemaVersion', 'kind', 'recipe', 'roles', 'sourceOrigin', ...gates];
      assert(proof && Object.keys(proof).length === keys.length && keys.every(k => Object.hasOwn(proof, k)) &&
        proof.schemaVersion === 1 && proof.kind === 'historical-held-original-Button-logical-surface' &&
        gates.every(k => proof[k] === false) && proof.recipe && proof.roles &&
        isDeepStrictEqual(proof.sourceOrigin, JSON.parse(this.#originLiteral)),
        'Logical surface must retain this actual queried source origin and all17 dispositions');
      if (capture.logicalSurface) assert(isDeepStrictEqual(proof, capture.logicalSurface),
        'Logical source/recipe/roles changed while the actual lease was held');
      else capture.logicalSurface = structuredClone(proof);
    };
    const call = async (phase, method, params, cleanup = false) => {
      if (!cleanup) current();
      let nativeResponse = null, nativeError = null;
      try { nativeResponse = await this.#page.cdp(method, params); }
      catch (error) { nativeError = errorText(error); }
      this.#exchanges.push({phase, correlation: this.#correlation, nativeResponse, nativeError});
      assert(!nativeError && !nativeResponse?.exceptionDetails,
        nativeError || nativeResponse?.exceptionDetails?.text || 'Selected-root native capture failed');
      return nativeResponse;
    };
    const guard = async () => {
      await this.#requireRealm(); current();
      this.#requireNoBufferedErrors();
      const response = await call('selected-root-currentness', 'Runtime.callFunctionOn', {
        objectId: lease, functionDeclaration: 'function(){return this.requireCurrent();}',
        objectGroup: this.#group, returnByValue: true});
      current();
      assert(response.result?.type === 'string', 'Selected-root actual guard literal required');
      guardExchange = structuredClone(this.#exchanges.at(-1));
      capture.guards.push(response.result.value);
      const value = JSON.parse(response.result.value), ack = value.currentness, view = value.view;
      const rect = value.rootRect;
      if (logicalSurface) logical(value);
      assert(ack?.namespace === 'docs-authored-variant-row-case-v1' && ack.runId === this.#correlation.runId &&
        ack.originalKey === this.#correlation.originalKey && ack.slot === this.#correlation.slot &&
        ack.platform === 'web' && ack.projectionLiteralSha256 === sha(Buffer.from(this.#caseLiteral)) &&
        gates.every(key => ack[key] === false && value[key] === false) &&
        value.target === 'retained-original-Button-geometry-border-box' &&
        Number.isSafeInteger(view?.logicalWidth) && view.logicalWidth > 0 &&
        Number.isSafeInteger(view.logicalHeight) && view.logicalHeight > 0 &&
        view.devicePixelRatio === 1 && Number.isFinite(view.scrollX) && Number.isFinite(view.scrollY),
        'Selected-root current case/view correlation changed');
      assert(rect && Object.keys(rect).length === 6 &&
        ['left', 'top', 'right', 'bottom', 'width', 'height'].every(key => Number.isFinite(rect[key])) &&
        rect.width > 0 && rect.height > 0, 'Selected-root actual DOM rectangle required');
      if (capture.rootRect) assert(JSON.stringify(rect) === JSON.stringify(capture.rootRect),
        'Selected-root DOM rectangle changed');
      else capture.rootRect = {...rect};
      if (capture.geometry) assert(JSON.stringify(capture.geometry.view) === JSON.stringify(view),
        'Selected-root consumed viewport/scroll changed');
      if (capture.geometry) {
        const box = await call('selected-root-box-currentness', 'DOM.getBoxModel', {objectId: node});
        const actual = selectedRootGeometry(box.model, view, rect);
        capture.geometry.boxChecks.push({guard: capture.guards.length,
          boxModel: actual.boxModel, borderQuad: actual.borderQuad, clip: actual.clip});
        assert(JSON.stringify(actual.borderQuad) === JSON.stringify(capture.geometry.borderQuad) &&
          JSON.stringify(actual.clip) === JSON.stringify(capture.geometry.clip),
          'Selected-root actual border quad/clip changed');
        current();
      }
      return view;
    };
    const operate = async (receiver, action) => {
      if (receiver !== capsule || busy || finishing || finished)
        throw fail(new Error('Selected-root lease is private, serial and one-shot'));
      current(); busy = true; active = Promise.resolve().then(action);
      try { return await active; }
      catch (error) { throw fail(error); }
      finally { busy = false; active = null; }
    };
    const finish = completed => {
      assert(typeof completed === 'boolean' && !finished, 'Selected-root finish is one-shot');
      if (finishing) {
        assert(!completed, 'Selected-root successful finish is one-shot');
        return finishTask;
      }
      finishing = true;
      if (!completed) {
        this.#rasterRetired = true; primary ??= new Error('Selected-root capture incomplete');
      } else {
        try { current(); assert(captured && capture.decoded && !busy,
          'Completed actual capture is required before selected-root finish'); }
        catch (error) { fail(error); }
      }
      finishTask = (async () => {
        await startup; // A cancelled acquisition must register any late actual handles before release.
        if (active) await active.catch(() => {});
        if (lease) {
          try {
            const response = await call('selected-root-finish', 'Runtime.callFunctionOn', {objectId: lease,
              functionDeclaration: 'function(completed){return this.finish(completed);}',
              arguments: [{value: completed && !primary && !this.#rasterRetired}], objectGroup: this.#group,
              returnByValue: true}, true);
            if (logicalSurface && completed && !primary) {
              assert(response.result?.type === 'string', 'Actual logical finish literal required');
              const value = JSON.parse(response.result.value);
              assert(isDeepStrictEqual(value, JSON.parse(capture.guards.at(-1))),
                'Actual logical finish source/currentness changed');
              logical(value); capture.guards.push(response.result.value);
            }
          } catch (error) { capture.cleanupErrors.push(errorText(error)); primary ??= error; }
        }
        for (const objectId of new Set([node, lease].filter(Boolean))) {
          try { await call('selected-root-release', 'Runtime.releaseObject', {objectId}, true); }
          catch (error) { capture.cleanupErrors.push(errorText(error)); primary ??= error; }
        }
        if (!primary) {
          try { await this.#requireRealm(); current(); this.#requireNoBufferedErrors(); }
          catch (error) { primary = error; }
        }
        if (!primary) { try { current(); } catch (error) { primary = error; } }
        finished = true; this.#inFlight = false;
        if (primary) throw fail(primary);
        capture.validated = true; return snapshot();
      })();
      return finishTask;
    };
    entry.finish = finish; entry.isFinished = () => finished;
    capsule = Object.freeze({
      requireCurrent(...args) {
        return operate(this, async () => {
          assert(args.length === 0, 'Selected-root current is zero-argument'); await guard();
          return Object.freeze({literal: capture.guards.at(-1),
            exchange: structuredClone(guardExchange)});
        });
      },
      capture(...args) {
        return operate(this, async () => {
          assert(args.length === 0 && !captured, 'Selected-root capture is one-shot and zero-argument');
          captured = true;
          const view = await guard();
          const box = await call('selected-root-box', 'DOM.getBoxModel', {objectId: node});
          capture.geometry = {...selectedRootGeometry(box.model, view, capture.rootRect), boxChecks: []};
          await guard();
          const shot = await call('selected-root-png', 'Page.captureScreenshot', {
            format: 'png', fromSurface: true, captureBeyondViewport: true, clip: capture.geometry.clip});
          assert(typeof shot.data === 'string' && shot.data.length <= Math.ceil(maxBytes / 3) * 4,
            'Selected-root screenshot byte budget exceeded');
          capture.pngBytes = Buffer.from(shot.data, 'base64'); // Retain before a fallible post-guard/decode.
          await guard();
          capture.decoded = decodeSelectedRootPng(capture.pngBytes, maxBytes);
          assert(capture.decoded.pixelWidth === capture.geometry.clip.width &&
            capture.decoded.pixelHeight === capture.geometry.clip.height, 'Selected-root PNG/clip dimensions changed');
          return snapshot();
        });
      },
      finish(completed) {
        assert(this === capsule, 'Only this actual selected-root lease can finish');
        return finish(completed);
      },
    });
    try {
      await this.#requireRealm(); current();
      const acquired = await call('selected-root-acquire', 'Runtime.callFunctionOn', {
        objectId: functionId, functionDeclaration: logicalSurface ? 'function(){return this("capture-selected-logical-surface");}'
          : 'function(){return this("capture-selected-root-raster");}',
        arguments: [], objectGroup: this.#group, awaitPromise: true, returnByValue: false});
      lease = acquired.result?.objectId;
      assert(acquired.result?.type === 'object' && typeof lease === 'string', 'Actual selected-root lease required');
      const held = await call('selected-root-node', 'Runtime.callFunctionOn', {
        objectId: lease, functionDeclaration: `function(){
          const keys=Object.getOwnPropertyNames(this);
          if(!Object.isFrozen(this)||Object.getOwnPropertySymbols(this).length||keys.length!==3||
            !['node','requireCurrent','finish'].every(key=>keys.includes(key))||
            typeof this.requireCurrent!=='function'||typeof this.finish!=='function'||
            !(this.node instanceof Element))throw new Error('Actual selected-root lease changed');
          this.requireCurrent();return this.node;
        }`, objectGroup: this.#group, returnByValue: false});
      node = held.result?.objectId;
      assert(typeof node === 'string', 'Actual retained selected-root DOM handle required');
      current(); startupDone(); return capsule;
    } catch (error) {
      fail(error); startupDone();
      try { await finish(false); } catch { /* Keep the first acquisition failure and raw history. */ }
      throw fail(error);
    }
  }

  async #requireRealm() {
    assert(!this.#lost, 'The actual Root document context was lost');
    const tabs = await this.#task.tabs();
    const tab = tabs.find(value => value.label === this.#page.label);
    assert(tab?.openedBy === 'agent', 'Root page ownership changed');
    const tree = await this.#page.cdp('Page.getFrameTree');
    assert(tree.frameTree?.frame.id === this.#correlation.frameId &&
      cdpFrameDocumentURL(tree.frameTree.frame) === this.#correlation.documentURL,
      'The actual Root document changed');
    const buffered = await this.#page.events();
    this.#exchanges.push({phase: 'native-event-buffer-before-realm-filter',
      nativeResult: buffered});
    const events = Array.isArray(buffered) ? buffered : buffered?.events;
    assert(Array.isArray(events), 'Unsupported native Page.events buffer');
    if (events.some(event => event.method === 'Runtime.executionContextsCleared' ||
      event.method === 'Runtime.executionContextDestroyed' &&
        event.params.executionContextId === this.#correlation.executionContextId)) {
      this.#lost = true;
      throw new Error('The retained actual Root context was destroyed');
    }
  }

  #literal(operation) {
    const runLevel = operation === 'open' || operation === 'close';
    return JSON.stringify({namespace: this.#correlation.namespace, operation, runId: this.#correlation.runId,
      originalKey: runLevel ? null : this.#correlation.originalKey,
      slot: runLevel ? null : this.#correlation.slot});
  }

  async #request(operation, remote = false) {
    await this.#requireRealm();
    assert(!this.#inFlight, 'A Root command is already in flight');
    this.#inFlight = true;
    const literal = this.#literal(operation);
    let nativeResponse = null, nativeError = null;
    try {
      nativeResponse = await this.#callRootFunction({
        objectId: this.#commandId,
        functionDeclaration: 'function(literal) { return this(literal); }',
        arguments: [{value: literal}], objectGroup: this.#group,
        awaitPromise: true, returnByValue: false,
      });
    } catch (error) { nativeError = errorText(error); }
    finally { this.#inFlight = false; }
    const actual = {phase: 'command', operation, requestLiteral: literal,
      correlation: this.#correlation, nativeResponse, nativeError};
    this.#exchanges.push(actual);
    if (remote) {
      if (!nativeError && !nativeResponse?.exceptionDetails &&
          nativeResponse?.result?.type === 'object' &&
          typeof nativeResponse.result.objectId === 'string') {
        // Read the actual source snapshot before any fallible journal IO.
        // No source/status/audit value is inspected through this native handle.
        return {exchange: actual, objectId: nativeResponse.result.objectId};
      }
      await this.#journal.retainControlExchange(actual);
      throw new Error(nativeError || 'Root-created read-only slot view unavailable');
    }
    const ref = await this.#journal.retainControlExchange(actual);
    assert(!nativeError && !nativeResponse?.exceptionDetails,
      nativeError || 'Actual Root command threw');
    assert(nativeResponse?.result?.type === 'string' &&
      typeof nativeResponse.result.value === 'string', 'Historical command literal required');
    const value = await this.#journal.decodeControlResult(ref);
    if (this.#roleGroups) {
      const keys = ['schemaVersion', 'kind', 'profile', 'namespace', 'operation', 'runId',
        'originalKey', 'slot', 'state', 'factoryCalls', 'primaryError', 'cleanupError', 'sourcesLiteral', ...gates];
      assert(value?.schemaVersion === 2 && Object.keys(value).length === keys.length &&
        keys.every(key => Object.hasOwn(value, key)) && value.namespace === roleNamespace &&
        value.kind === 'historical-docs-original-role-source-origin-command-result-v2' &&
        value.profile === 'original-button-role-groups-v1' && value.operation === operation &&
        value.runId === this.#correlation.runId && value.originalKey === this.#correlation.originalKey &&
        value.slot === this.#correlation.slot && gates.every(key => value[key] === false),
      'Original role command correlation changed');
      return {ref, value};
    }
    assert(value?.schemaVersion === 1 &&
      Object.keys(value).length === replyKeys.length &&
      replyKeys.every(key => Object.hasOwn(value, key)) && value.namespace === namespace &&
      value.kind === 'historical-docs-live-source-command-result' &&
      value.operation === operation && value.runId === this.#correlation.runId &&
      value.originalKey === this.#correlation.originalKey &&
      value.slot === this.#correlation.slot && gates.every(key => value[key] === false),
      'Historical command correlation/limits changed');
    return {ref, value};
  }

  async open() {
    assert(!this.#opened && !this.#closed && !this.#terminalError,
      'Root open is one-shot');
    try {
      const reply = await this.#request('open');
      assert(reply.value.state === 'open' && reply.value.factoryCalls === 0 &&
        reply.value.primaryError === null, 'Root enrollment did not precede the factory');
      this.#opened = true;
      return reply.ref;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }

  async startCaseAndRetainRaw() {
    assert(this.#opened && !this.#started && !this.#closed && !this.#terminalError,
      'Root case start is one-shot');
    this.#started = true;
    try {
      const slot = await this.#request(this.#roleGroups ? 'start-group' : 'start-case', true);
      const native = await this.#page.cdp('Runtime.callFunctionOn', {
        objectId: slot.objectId,
        functionDeclaration: `function() {
          const names = Object.getOwnPropertyNames(this);
          const descriptor = Object.getOwnPropertyDescriptor(this, 'takeRawSnapshot');
          if (!Object.isFrozen(this) || Object.getOwnPropertySymbols(this).length ||
              names.length !== 1 || names[0] !== 'takeRawSnapshot' ||
              !descriptor || typeof descriptor.value !== 'function')
            throw new Error('Known Root slot view changed');
          return descriptor.value();
        }`, objectGroup: this.#group, returnByValue: false,
      });
      this.#exchanges.push({phase: 'take-raw-once', nativeResponse: native});
      if (native.exceptionDetails || native.result?.type !== 'string' ||
          typeof native.result.value !== 'string') {
        await this.#journal.retainControlExchange(slot.exchange);
        await this.#journal.retainControlExchange({phase: 'take-raw-once',
          correlation: this.#correlation, nativeResponse: native});
        throw new Error('Actual historical snapshot literal unavailable');
      }
      // Do not parse source/audit/status until the exact original bytes are durable.
      const literal = this.#retainedRawLiteral = native.result.value;
      const rawRef = await this.#journal.retainRawSnapshot({
        correlation: this.#correlation, literal,
      });
      await requireExactFile(rawRef, Buffer.from(literal, 'utf8'));
      this.#rawRef = rawRef;
      await this.#journal.retainControlExchange(slot.exchange);
      await this.#journal.retainControlExchange({phase: 'take-raw-once',
        correlation: this.#correlation, nativeResponse: native});
      await this.#journal.validateRawSnapshot({
        correlation: this.#correlation, rawRef,
      });
      return rawRef;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }

  async accept() {
    assert(this.#rawRef && !this.#acceptAttempted && !this.#closed &&
      !this.#terminalError, 'Actual raw publication and one Root acceptance required');
    this.#acceptAttempted = true;
    try {
      await requireExactFile(this.#rawRef);
      const reply = await this.#request(this.#roleGroups ? 'accept-group' : 'accept');
      this.#acceptRef = reply.ref;
      assert(reply.value.state === 'accepted' && reply.value.factoryCalls === 1 &&
        reply.value.primaryError === null && (this.#roleGroups
          ? JSON.parse(reply.value.sourcesLiteral).roles.every(role => role.status === 'accepted')
          : reply.value.contextError === null && reply.value.history?.status === 'accepted'),
      'Actual Root acceptance failed');
      this.#accepted = true;
      return reply.ref;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }

  async persistAccepted() {
    assert(this.#accepted && this.#acceptRef && !this.#durableRef &&
      !this.#closed && !this.#terminalError, 'Accepted owners must remain live for Root storage');
    try {
      if (this.#roleGroups) await this.requireCurrent();
      const ref = await this.#journal.persistAccepted({
        correlation: this.#correlation, rawRef: this.#rawRef,
        acceptExchangeRef: this.#acceptRef,
      });
      await requireExactFile(ref);
      this.#durableRef = ref;
      if (this.#roleGroups) await this.requireCurrent();
      return ref;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }

  async abort() {
    assert(!this.#closed, 'The Root channel is already closed');
    try { return (await this.#request(this.#roleGroups ? 'abort-group' : 'abort')).ref; }
    finally { this.#terminalError ??= 'Root explicitly aborted this outer transaction'; }
  }

  startGroupAndRetainRaw() {
    assert(this.#roleGroups, 'Original role group session required');
    return this.startCaseAndRetainRaw();
  }
  acceptGroup() {
    assert(this.#roleGroups, 'Original role group session required');
    return this.accept();
  }
  async requireCurrent() {
    assert(this.#roleGroups && this.#accepted && !this.#groupFinished && !this.#closed &&
      !this.#terminalError, 'The same accepted original role group must remain held');
    try {
      const reply = await this.#request('require-current');
      assert(reply.value.state === 'accepted' && reply.value.primaryError === null &&
        reply.value.cleanupError === null, 'Actual original group currentness failed');
      return reply.ref;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }
  async finishGroup() {
    assert(this.#roleGroups && this.#accepted && this.#durableRef &&
      this.#originQuerySucceeded && !this.#groupFinished && !this.#closed && !this.#terminalError,
    'One queried durable current original group is required before finish');
    this.#groupFinished = true; // Revoke successful-use entry before awaiting unmount.
    try {
      const reply = await this.#request('finish-group');
      assert(reply.value.state === 'closed' && reply.value.primaryError === null &&
        reply.value.cleanupError === null, 'Actual normal original group unmount failed');
      return reply.ref;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }

  async close() {
    assert(!this.#closed, 'Root close is one-shot');
    if (this.#roleGroups) this.#closed = true;
    this.#rasterRetired = true;
    this.#viewportFrameRetired = true;
    if (this.#rasterLease && !this.#rasterLease.isFinished()) {
      try { await this.#rasterLease.finish(false); }
      catch (error) { this.#terminalError ??= errorText(error); }
    }
    if (this.#viewportFrameLease && !this.#viewportFrameLease.isFinished()) {
      try { await this.#viewportFrameLease.finish(false); }
      catch (error) { this.#terminalError ??= errorText(error); }
    }
    let reply = null, closeError = null;
    try {
      reply = await this.#request('close');
      assert(reply.value.cleanupError === null, 'Actual normal cleanup failed');
      this.#closeAck = true;
      if (this.#accepted && !this.#durableRef)
        throw new Error('Accepted history retained without complete Root durability');
      if (!this.#terminalError) assert(reply.value.state === 'closed' &&
        reply.value.primaryError === null, 'Actual clean close was not acknowledged');
      return reply.ref;
    } catch (error) {
      closeError = this.#closeError = errorText(error);
      throw error;
    }
    finally {
      this.#closed = true;
      this.#terminalError ??= closeError;
      // Native objects are released only after the bounded close attempt.
      try { await this.#page.cdp('Runtime.releaseObjectGroup', {objectGroup: this.#group}); }
      catch (error) {
        this.#releaseError = errorText(error);
        this.#terminalError ??= this.#releaseError;
        throw new AggregateError(
          closeError ? [new Error(closeError), error] : [error],
          'Actual Root close/object release incomplete');
      }
      this.#commandId = null;
      this.#facadeId = null;
    }
  }

  /** Data-only progress; it cannot reconstruct or resume the live channel. */
  history() {
    return {correlation: {...this.#correlation}, rawRef: this.#rawRef,
      acceptExchangeRef: this.#acceptRef, durableAcceptanceRef: this.#durableRef,
      acceptAttempted: this.#acceptAttempted, localAcceptedDataValidated: this.#accepted,
      acceptMayHaveSucceededWithoutValidatedAck: this.#acceptAttempted && !this.#accepted,
      closeAttempted: this.#closed, inRealmCloseAckObserved: this.#closeAck,
      terminalError: this.#terminalError, closeError: this.#closeError,
      releaseError: this.#releaseError,
      actualTransportHistory: structuredClone(this.#exchanges),
      retainedHistoricalRawLiteral: this.#retainedRawLiteral,
      completeDurabilityAndClose: this.#accepted && !!this.#durableRef &&
        this.#closed && this.#closeAck && !this.#terminalError,
      outerProducerEOFObserved: false, nativeBrowserRestorationProved: false,
      wholeCohortComplete: false,
      ...Object.fromEntries(gates.map(key => [key, false]))};
  }
}

async function requireExactFile(ref, expectedBytes = null) {
  assert(ref && Object.keys(ref).sort().join(',') === 'bytes,mode,path,sha256' &&
    path.isAbsolute(ref.path) && /^[a-f0-9]{64}$/.test(ref.sha256) &&
    Number.isSafeInteger(ref.bytes), 'An actual Root-created immutable file ref is required');
  const before = await lstat(ref.path, {bigint: true});
  assert(before.isFile() && !before.isSymbolicLink() && before.size === BigInt(ref.bytes) &&
    '0o' + (Number(before.mode) & 0o7777).toString(8) === ref.mode,
    'Root immutable file metadata changed');
  const bytes = await readFile(ref.path);
  const after = await lstat(ref.path, {bigint: true});
  assert(before.dev === after.dev && before.ino === after.ino &&
    before.mtimeNs === after.mtimeNs && before.ctimeNs === after.ctimeNs &&
    sha(bytes) === ref.sha256 &&
    (!expectedBytes || bytes.equals(expectedBytes)), 'Root immutable file bytes changed');
}
