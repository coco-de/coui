import {createHash, randomUUID} from 'node:crypto';
import {lstat, readFile} from 'node:fs/promises';
import path from 'node:path';
import {cdpFrameDocumentURL} from './docs_live_source_document_url.mjs';

const namespace = 'docs-live-source-control-v1';
const bootstrapName = '__COUI_DOCS_LIVE_SOURCE_BOOTSTRAP_V1__';
const originBootstrapName = '__COUI_DOCS_SOURCE_ORIGIN_PROOF_BOOTSTRAP_V1__';
const authoredCaseBootstrapName = '__COUI_DOCS_AUTHORED_CASE_BOOTSTRAP_V1__';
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

/** Fixed four-function sibling. Functions stay in their actual Page realm. */
export async function createWebDocsAuthoredCaseControlSession({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}) {
  return acquireRootChannel({task, page, expectedURL, runId, originalKey, slot,
    rootJournal}, true, true);
}

async function acquireRootChannel({
  task, page, expectedURL, runId, originalKey, slot, rootJournal,
}, origin, authoredCase = false) {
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
      expression: `(() => { const take = globalThis[${JSON.stringify(authoredCase ? authoredCaseBootstrapName : origin ? originBootstrapName : bootstrapName)}];
        if (typeof take !== 'function') throw new Error('Root bootstrap unavailable');
        return take(); })()`,
      objectGroup: group, returnByValue: false, awaitPromise: true,
    });
    acquisitionHistory.push({phase: 'bootstrap', nativeResponse: take});
    if (!take.exceptionDetails && take.result?.type === 'object' &&
        typeof take.result.objectId === 'string') capturedFacade = take.result.objectId;
    const correlation = Object.freeze({namespace, runId, originalKey, slot,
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
      acquisitionHistory, proofId, caseId, caseGuardId);
    return authoredCase ? authoredCaseSessions.get(channel) :
      origin ? originSessions.get(channel) : channel;
  } catch (primaryError) {
    const errors = [primaryError];
    // Before any open/start, close only the actual object captured above. Do
    // not reacquire a global or adopt a reply-provided replacement on IO failure.
    try {
      if (capturedCommand || capturedFacade) {
        const literal = JSON.stringify({namespace, operation: 'close', runId,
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
  #caseQueryAttempted = false;
  #caseQuerySucceeded = false;

  constructor(task, page, journal, correlation, group, facadeId, commandId, bootstrapRef,
    acquisitionHistory, proofId = null, caseId = null, caseGuardId = null) {
    this.#task = task; this.#page = page; this.#journal = journal;
    this.#correlation = correlation; this.#group = group;
    this.#facadeId = facadeId; this.#commandId = commandId;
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
      }));
    }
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
        nativeResponse = await this.#page.cdp('Runtime.callFunctionOn', {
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
      this.#originQuerySucceeded = true;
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
      assert(!this.#closed && !this.#terminalError && !this.#inFlight,
        'Case invocation was closed or concurrent during its realm guard');
      this.#inFlight = true;
      let nativeResponse = null, nativeError = null;
      try {
        nativeResponse = await this.#page.cdp('Runtime.callFunctionOn', {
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
      if (query) this.#caseQuerySucceeded = true;
      return Object.freeze({literal: nativeResponse.result.value, exchange});
    } catch (error) {
      this.#terminalError ??= errorText(error);
      throw error;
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
    return JSON.stringify({namespace, operation, runId: this.#correlation.runId,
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
      nativeResponse = await this.#page.cdp('Runtime.callFunctionOn', {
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
      const slot = await this.#request('start-case', true);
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
      const reply = await this.#request('accept');
      this.#acceptRef = reply.ref;
      assert(reply.value.state === 'accepted' && reply.value.factoryCalls === 1 &&
        reply.value.primaryError === null && reply.value.contextError === null &&
        reply.value.history?.status === 'accepted', 'Actual Root acceptance failed');
      this.#accepted = true;
      return reply.ref;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }

  async persistAccepted() {
    assert(this.#accepted && this.#acceptRef && !this.#durableRef &&
      !this.#closed && !this.#terminalError, 'Accepted owners must remain live for Root storage');
    try {
      const ref = await this.#journal.persistAccepted({
        correlation: this.#correlation, rawRef: this.#rawRef,
        acceptExchangeRef: this.#acceptRef,
      });
      await requireExactFile(ref);
      this.#durableRef = ref;
      return ref;
    } catch (error) { this.#terminalError ??= errorText(error); throw error; }
  }

  async abort() {
    assert(!this.#closed, 'The Root channel is already closed');
    try { return (await this.#request('abort')).ref; }
    finally { this.#terminalError ??= 'Root explicitly aborted this outer transaction'; }
  }

  async close() {
    assert(!this.#closed, 'Root close is one-shot');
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
