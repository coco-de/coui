import {isDeepStrictEqual} from 'node:util';
import {parseViewportFrameSpec} from './ego_docs_live_source_control_worker.mjs';
import {createWebDocsAuthoredCaseOriginRun, createWebDocsAuthoredCaseEvidenceIO}
  from './ego_docs_source_origin_worker.mjs';

const quantity = 'docs-original-variant-row-authored-button-case-v1';
const namespace = 'docs-authored-variant-row-case-v1';
const gates = ['sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved',
  'constraintCorrespondenceProved', 'textScaleEquivalenceProved',
  'cropCorrespondenceProved', 'wholePaintExtentProved', 'pairEligible'];
const unproved = Object.freeze(Object.fromEntries(gates.map(key => [key, false])));
const requireValue = (value, message) => { if (!value) throw new Error(message); };
const errorText = value => String(value?.stack || value);
const copy = value => JSON.parse(JSON.stringify(value));
function closed(value, keys, name) {
  requireValue(value && typeof value === 'object' && !Array.isArray(value) &&
    Object.keys(value).length === keys.length && keys.every(key => Object.hasOwn(value, key)),
    `Closed ${name} required`);
}
function falseGates(value) {
  requireValue(gates.every(key => value[key] === false), 'Case data cannot promote proof gates');
}

/** Known Root constructor only. No journal, verifier, renderer, candidate
 * record or acquisition callback can be offered by a producer response. */
export async function createWebDocsAuthoredCaseRun(options) {
  closed(options, ['rootJournalOptions', 'originProofOutputDirectory',
    'authoredCaseBookRef', 'caseOutputDirectory',
    ...(Object.hasOwn(options, 'selectedRootRaster') ? ['selectedRootRaster'] : []),
    ...(Object.hasOwn(options, 'selectedLogicalSurface') ? ['selectedLogicalSurface'] : []),
    ...(Object.hasOwn(options, 'viewportFrameSpecRef') ? ['viewportFrameSpecRef'] : [])], 'Root authored-case run');
  requireValue(options.selectedRootRaster === undefined || typeof options.selectedRootRaster === 'boolean',
    'Root selectedRootRaster must be an explicit boolean');
  requireValue(!Object.hasOwn(options, 'viewportFrameSpecRef') ||
    options.viewportFrameSpecRef && options.selectedRootRaster !== true,
    'Whole-viewport and selected-root quantities are exclusive');
  requireValue(!Object.hasOwn(options, 'selectedLogicalSurface') || typeof options.selectedLogicalSurface === 'boolean',
    'Root selectedLogicalSurface must be an explicit boolean');
  requireValue(options.selectedLogicalSurface !== true ||
    options.selectedRootRaster !== true && !Object.hasOwn(options, 'viewportFrameSpecRef'),
    'Selected logical surface is exclusive with viewport and selected-root quantities');
  const selected = copy(options);
  const origin = await createWebDocsAuthoredCaseOriginRun({
    rootJournalOptions: selected.rootJournalOptions,
    proofOutputDirectory: selected.originProofOutputDirectory,
  });
  const history = origin.history();
  const io = await createWebDocsAuthoredCaseEvidenceIO({
    outputDirectory: selected.caseOutputDirectory,
    protectedPaths: [...selected.rootJournalOptions.protectedPaths,
      selected.rootJournalOptions.outputDirectory, selected.originProofOutputDirectory,
      selected.rootJournalOptions.manifestRef.path, selected.rootJournalOptions.bodyBookRef.path,
      ...(selected.viewportFrameSpecRef ? [selected.viewportFrameSpecRef.path] : [])],
    limits: selected.rootJournalOptions.limits,
    sourceSetupRef: history.journal.setupRef,
    authoredCaseBookRef: selected.authoredCaseBookRef,
  });
  validateBook(io.book, io.setup);
  const viewportFrame = selected.viewportFrameSpecRef ? Object.freeze({
    ref: Object.freeze(selected.viewportFrameSpecRef),
    spec: parseViewportFrameSpec((await io.readExact(selected.viewportFrameSpecRef)).toString('utf8')),
  }) : null;
  await io.store.write('authored-case-book.json', io.book);
  return new AuthoredCaseRun(origin, io, selected.authoredCaseBookRef,
    selected.selectedRootRaster === true, viewportFrame, selected.selectedLogicalSurface === true);
}

function validateBook(book, setup) {
  closed(book, ['schemaVersion', 'kind', 'originalBodyBookValueSha256',
    'originalRows', ...gates], 'whole authored-case book');
  requireValue(book.schemaVersion === 1 && book.kind === quantity &&
    /^[a-f0-9]{64}$/.test(book.originalBodyBookValueSha256) &&
    Array.isArray(book.originalRows) && book.originalRows.length === 280 &&
    setup.roster.length === 280, 'Whole original280 case book required');
  falseGates(book);
  const supported = [];
  for (const [slot, row] of book.originalRows.entries()) {
    closed(row, ['quantityId', 'originalKey', 'slot', 'originalRequestValueSha256',
      'originalBodyCaseValueSha256', 'originalSelection', 'semanticDeclaration',
      'unsupportedReason', 'authoredCaseSha256', 'supported', ...gates], 'original case row');
    const original = setup.roster[slot];
    requireValue(row.quantityId === quantity && row.slot === slot &&
      row.originalKey === original.originalKey &&
      row.originalRequestValueSha256 === original.requestValueSha256 &&
      /^[a-f0-9]{64}$/.test(row.originalBodyCaseValueSha256) &&
      /^[a-f0-9]{64}$/.test(row.authoredCaseSha256) &&
      row.unsupportedReason === original.unsupportedReason &&
      row.supported === (original.unsupportedReason === null) &&
      Object.keys(original.request.dependencies).length === 17 &&
      original.fieldOrder.length === 17, 'Original authored roster/fields changed');
    falseGates(row);
    if (row.supported) {
      requireValue(row.originalSelection?.kind === 'props' &&
        row.originalSelection.component === 'button' && row.semanticDeclaration &&
        row.semanticDeclaration.component === 'button', 'Actual singleton declaration required');
      supported.push(slot);
    } else requireValue(row.originalSelection === null && row.semanticDeclaration === null,
      'Unsupported body cannot acquire an authored declaration');
  }
  requireValue(isDeepStrictEqual(supported, Array.from({length: 70}, (_, i) => i + 20)),
    'Original70 and explicit unsupported210 required');
}

class AuthoredCaseRun {
  #origin; #io; #bookRef; #cases = []; #active = null; #failure = null; #acquiring = false;
  #selectedRootRaster; #viewportFrame; #selectedLogicalSurface;
  constructor(origin, io, bookRef, selectedRootRaster, viewportFrame, selectedLogicalSurface) {
    this.#origin = origin; this.#io = io; this.#bookRef = Object.freeze(bookRef);
    this.#selectedRootRaster = selectedRootRaster;
    this.#viewportFrame = viewportFrame; this.#selectedLogicalSurface = selectedLogicalSurface;
  }
  async acquireCase(options) {
    closed(options, ['task', 'page', 'expectedURL', 'originalKey', 'slot'], 'Root case selection');
    requireValue(!this.#failure && !this.#acquiring && (!this.#active || this.#active.complete),
      'Prior case must finish normally before another actual factory');
    const row = this.#io.book.originalRows[options.slot];
    const expectedSlot = 20 + this.#cases.length;
    requireValue(row?.supported && row.slot === expectedSlot &&
      row.originalKey === options.originalKey, 'Original case order changed');
    this.#acquiring = true;
    try {
      await this.#io.readExact(this.#bookRef);
      const origin = await this.#origin.acquireCase(options);
      const current = new AuthoredCaseStage(origin, this.#io, this.#bookRef, row,
        this.#selectedRootRaster, this.#viewportFrame, this.#selectedLogicalSurface);
      this.#cases.push(current); this.#active = current;
      return current;
    } catch (error) { this.#failure ??= errorText(error); throw error; }
    finally { this.#acquiring = false; }
  }
  history() {
    return {kind: 'historical-Root-authored-case-run',
      origin: this.#origin.history(), caseStore: this.#io.store.snapshot(),
      cases: this.#cases.map(stage => stage.history()), failure: this.#failure,
      acquiredCases: this.#cases.length,
      completedCases: this.#cases.filter(stage => stage.complete).length,
      currentAdmissionReconstructableFromHistory: false,
      centralCurrentAdmissionProved: false, outerProducerEOFObserved: false,
      wholeCohortComplete: false, ...unproved};
  }
}

class AuthoredCaseStage {
  #origin; #io; #bookRef; #row; #busy = false; #active = null;
  #queryAttempted = false; #literal = null; #projection = null; #raw = null; #proof = null;
  #queryInvocation = null; #guardInvocations = []; #guards = []; #admission = null;
  #used = null; #closed = false; #retired = false; #failure = null; #close = null;
  #selectedRootRaster; #raster = null; #frameInput; #frame = null;
  #heldViewport = null; #heldGuards = []; #heldCleanupErrors = [];
  #selectedLogicalSurface; #logical = null; #heldLogical = null; #logicalGuards = []; #logicalCleanupErrors = [];
  constructor(origin, io, bookRef, row, selectedRootRaster, viewportFrame, selectedLogicalSurface) {
    this.#origin = origin; this.#io = io; this.#bookRef = bookRef; this.#row = row;
    this.#selectedRootRaster = selectedRootRaster;
    this.#frameInput = viewportFrame; this.#selectedLogicalSurface = selectedLogicalSurface;
  }
  get complete() {
    return this.#closed && this.#retired && !this.#failure &&
      !!this.#proof && !!this.#used && !!this.#close && this.#origin.complete;
  }
  async #operate(action) {
    if (this.#busy) {
      this.#failure ??= 'Concurrent authored-case operation';
      if (this.#selectedRootRaster || this.#frameInput || this.#selectedLogicalSurface) this.#retire();
    }
    requireValue(!this.#busy && !this.#closed && !this.#retired && !this.#failure,
      'Case operations are serial and terminal on failure');
    this.#busy = true;
    const active = Promise.resolve().then(action); this.#active = active;
    try { return await active; }
    catch (error) {
      this.#failure ??= errorText(error); this.#retire();
      await this.#cancelHeldViewport();
      await this.#cancelHeldLogical();
      throw error;
    } finally { this.#busy = false; this.#active = null; }
  }
  #retire() {
    this.#retired = true; this.#admission = null;
    if (this.#selectedRootRaster) this.#origin.retireSelectedRootRaster();
    if (this.#frameInput) this.#origin.retireViewportFrame();
    if (this.#selectedLogicalSurface) this.#origin.retireSelectedLogicalSurface();
  }
  async #requireFrameInputCurrent() {
    if (!this.#frameInput) return;
    try { await this.#io.readExact(this.#frameInput.ref); }
    catch (error) {
      this.#failure ??= errorText(error);
      this.#retire(); // A later file restoration cannot revive this entry.
      throw error;
    }
  }
  open() { return this.#operate(() => this.#origin.open()); }
  startCaseAndRetainRaw() { return this.#operate(() => this.#origin.startCaseAndRetainRaw()); }
  accept() { return this.#operate(() => this.#origin.accept()); }
  persistAccepted() { return this.#operate(() => this.#origin.persistAccepted()); }
  queryOriginAndPersistProof(...args) {
    return this.#operate(() => this.#origin.queryOriginAndPersistProof(...args));
  }
  async queryAuthoredCaseAndPersist(...args) {
    return this.#operate(async () => {
      requireValue(args.length === 0 && !this.#queryAttempted,
        'One zero-argument case query required');
      this.#queryAttempted = true;
      const before = this.#origin.history();
      requireValue(before.durableProjectionRef && !before.failure,
        'Actual durable origin proof must precede the case query');
      await this.#io.readExact(before.durableProjectionRef);
      await this.#io.readExact(this.#bookRef);
      const invocation = await this.#origin.queryAuthoredCase();
      this.#queryInvocation = invocation;
      this.#literal = invocation.literal; // Before decode or any fallible IO.
      const ordinal = String(this.#row.slot).padStart(6, '0');
      this.#raw = await this.#io.store.bytes(`raw-case-${ordinal}.json`,
        Buffer.from(this.#literal, 'utf8'));
      const exchange = await this.#io.store.write(`case-query-${ordinal}.json`, invocation.exchange);
      const projection = this.#io.parseLiteral(this.#literal);
      const rawSource = this.#io.parseLiteral((await this.#io.readExact(before.control.rawRef)).toString('utf8'));
      validateProjection(projection, this.#row, this.#io.setup.run, rawSource);
      this.#projection = projection;
      this.#proof = await this.#io.store.write(`case-proof-${ordinal}.json`, {
        kind: 'Root-stored-historical-authored-case', originalKey: this.#row.originalKey,
        slot: this.#row.slot, authoredCaseBookRef: this.#bookRef,
        sourceRawRef: before.control.rawRef,
        acceptedStorageRef: before.control.durableAcceptanceRef,
        sourceOriginProofRef: before.durableProjectionRef,
        rawProjectionRef: this.#raw, actualQueryExchangeRef: exchange,
        projection, ...unproved,
      });
      await this.#io.store.update(this.#row.slot, {rawProofRef: this.#raw, proofRef: this.#proof});
      return this.#proof;
    });
  }
  async #guard(purpose) {
    requireValue(this.#proof && this.#raw && this.#queryInvocation,
      'This actual queried case must have completed durable storage');
    await this.#io.readExact(this.#proof);
    await this.#io.readExact(this.#raw);
    await this.#io.readExact(this.#bookRef);
    if (this.#frameInput) await this.#requireFrameInputCurrent();
    const invocation = await this.#origin.requireAuthoredCaseCurrent();
    this.#guardInvocations.push(invocation); // Retain actual invocation identity.
    const literal = invocation.literal;
    const ordinal = String(this.#row.slot).padStart(6, '0');
    const sequence = String(this.#guards.length).padStart(3, '0');
    const raw = await this.#io.store.bytes(`guard-${ordinal}-${sequence}.json`,
      Buffer.from(literal, 'utf8'));
    const exchange = await this.#io.store.write(`guard-exchange-${ordinal}-${sequence}.json`, invocation.exchange);
    const ack = this.#io.parseLiteral(literal);
    this.#validateCurrentAck(ack);
    if (this.#frameInput) await this.#requireFrameInputCurrent();
    this.#guards.push({purpose, rawRef: raw, exchangeRef: exchange});
    return {invocation, rawRef: raw, exchangeRef: exchange};
  }
  #validateCurrentAck(ack) {
    closed(ack, ['schemaVersion', 'kind', 'namespace', 'runId', 'originalKey',
      'slot', 'platform', 'authoredCaseSha256', 'projectionValueSha256',
      'projectionLiteralSha256', ...gates], 'currentness acknowledgment');
    requireValue(ack.schemaVersion === 1 && ack.kind === 'historical-docs-authored-case-currentness' &&
      ack.namespace === namespace && ack.runId === this.#io.setup.run.runId &&
      ack.originalKey === this.#row.originalKey && ack.slot === this.#row.slot &&
      ack.platform === 'web' && ack.authoredCaseSha256 === this.#row.authoredCaseSha256 &&
      /^[a-f0-9]{64}$/.test(ack.projectionValueSha256) &&
      ack.projectionLiteralSha256 === this.#raw.sha256,
      'Actual same-session currentness correlation changed');
    falseGates(ack);
  }
  async admitCurrentAuthoredCase(...args) {
    return this.#operate(async () => {
      requireValue(args.length === 0 && !this.#admission,
        'Only this held actual stage can admit its queried case once');
      const guard = await this.#guard('admit-after-durable-case');
      requireValue(!this.#closed && !this.#retired && !this.#failure,
        'Case admission retired during currentness/storage');
      // This private entry is never returned, decoded or made from a literal.
      // Every use below performs the actual held session guard again.
      this.#admission = {owner: this, origin: this.#origin, row: this.#row,
        queryInvocation: this.#queryInvocation, guardInvocation: guard.invocation};
      return Object.freeze({kind: 'historical-local-Root-case-admission-observed',
        originalKey: this.#row.originalKey, slot: this.#row.slot,
        liveAdmissionSerialized: false, centralCurrentAdmissionProved: false, ...unproved});
    });
  }
  async consumeCurrentAuthoredCase(...args) {
    return this.#operate(async () => {
      const admitted = this.#admission;
      requireValue(args.length === 0 && !this.#selectedLogicalSurface && !this.#used && !this.#heldViewport && admitted?.owner === this &&
        admitted.origin === this.#origin && admitted.row === this.#row &&
        admitted.queryInvocation === this.#queryInvocation,
        'Foreign/replayed/historical data cannot select a current local case');
      const guard = await this.#guard('consume-while-held');
      requireValue(!this.#retired && this.#admission === admitted,
        'Case admission retired during its actual guard');
      if (this.#selectedRootRaster) await this.#captureSelectedRootRaster(admitted);
      if (this.#frameInput) await this.#captureViewportFrame(admitted);
      return this.#publishCaseUse(admitted, guard);
    });
  }
  async #publishCaseUse(admitted, guard) {
      if (this.#frameInput) await this.#requireFrameInputCurrent();
      if (this.#selectedRootRaster || this.#frameInput || this.#selectedLogicalSurface) requireValue(!this.#closed && !this.#retired &&
        this.#admission === admitted && !this.#failure,
        'Selected-root case retired before use storage');
      this.#used = await this.#io.store.write(`case-use-${String(this.#row.slot).padStart(6, '0')}.json`, {
        kind: 'historical-local-Root-authored-case-use',
        originalKey: this.#row.originalKey, slot: this.#row.slot,
        authoredCaseSha256: this.#row.authoredCaseSha256,
        caseProofRef: this.#proof, actualCurrentnessRawRef: guard.rawRef,
        actualCurrentnessExchangeRef: guard.exchangeRef,
        semanticDeclaration: this.#projection.semanticDeclaration,
        ...(this.#selectedRootRaster ? {selectedRootRasterRef: this.#raster.metadataRef} : {}),
        ...(this.#frameInput ? {viewportFrameRef: this.#frame.metadataRef} : {}),
        ...(this.#selectedLogicalSurface ? {selectedLogicalSurfaceRef: this.#logical.metadataRef} : {}),
        currentAdmissionReconstructableFromHistory: false,
        centralCurrentAdmissionProved: false, ...unproved,
      });
      if (this.#frameInput) await this.#requireFrameInputCurrent();
      if (this.#selectedRootRaster || this.#frameInput || this.#selectedLogicalSurface) requireValue(!this.#retired && this.#admission === admitted && !this.#failure,
        'Selected-root case retired during use storage');
      await this.#io.store.update(this.#row.slot, {localCaseUseRef: this.#used});
      if (this.#frameInput) await this.#requireFrameInputCurrent();
      if (this.#selectedRootRaster || this.#frameInput || this.#selectedLogicalSurface) requireValue(!this.#retired && this.#admission === admitted && !this.#failure,
        'Selected-root case retired during use ledger publication');
      return this.#used;
  }
  #requireHeldViewport(entry) {
    requireValue(this.#heldViewport === entry && !this.#closed && !this.#retired &&
      !this.#failure && this.#admission === entry.admitted && !entry.remoteFinished &&
      entry.admitted.owner === this && entry.admitted.origin === this.#origin &&
      entry.admitted.row === this.#row && entry.admitted.queryInvocation === this.#queryInvocation,
      'The same actual held viewport/admission must remain current');
  }
  async #cancelHeldViewport() {
    const entry = this.#heldViewport;
    if (!entry || entry.remoteFinished) return;
    // #retire was called synchronously before entering this awaiting cleanup.
    try { await entry.remote.finish(false); }
    catch (error) { this.#heldCleanupErrors.push(errorText(error)); }
    finally { entry.remoteFinished = true; }
  }
  async #heldViewportGuard(entry, purpose) {
    this.#requireHeldViewport(entry);
    await this.#io.readExact(this.#proof); await this.#io.readExact(this.#raw);
    await this.#io.readExact(this.#bookRef); await this.#requireFrameInputCurrent();
    this.#requireHeldViewport(entry);
    const invocation = await entry.remote.requireCurrent();
    entry.guardInvocations.push(invocation); // Actual invocation identity, never decoded admission.
    const ordinal = String(this.#row.slot).padStart(6, '0');
    const sequence = String(this.#heldGuards.length).padStart(3, '0');
    const raw = await this.#io.store.bytes(`held-frame-current-${ordinal}-${sequence}.json`,
      Buffer.from(invocation.literal, 'utf8'));
    const exchange = await this.#io.store.write(`held-frame-exchange-${ordinal}-${sequence}.json`, invocation.exchange);
    const facts = this.#io.parseLiteral(invocation.literal);
    this.#validateCurrentAck(facts.currentness); falseGates(facts);
    requireValue(facts.frameSpecLiteralSha256 === this.#frameInput.ref.sha256 &&
      isDeepStrictEqual(facts.spec, this.#frameInput.spec) &&
      facts.requestValueSha256 === this.#row.originalRequestValueSha256 &&
      facts.bodyCaseValueSha256 === this.#row.originalBodyCaseValueSha256,
      'The held viewport source/spec changed');
    await this.#requireFrameInputCurrent(); this.#requireHeldViewport(entry);
    const retained = {purpose, rawRef: raw, exchangeRef: exchange};
    this.#heldGuards.push(retained); return copy(retained);
  }
  beginHeldViewportFrame(...args) {
    return this.#operate(async () => {
      const admitted = this.#admission;
      requireValue(args.length === 0 && this.#frameInput && !this.#selectedRootRaster &&
        !this.#heldViewport && !this.#used && !this.#frame && admitted?.owner === this &&
        admitted.origin === this.#origin && admitted.row === this.#row &&
        admitted.queryInvocation === this.#queryInvocation,
        'An actual admitted viewport stage can begin one held frame');
      const consumeGuard = await this.#guard('consume-while-held');
      requireValue(!this.#retired && this.#admission === admitted,
        'Case admission retired before viewport acquisition');
      const remote = await this.#origin.beginViewportFrame(this.#frameInput.spec, this.#frameInput.ref.sha256);
      const entry = {admitted, remote, consumeGuard, captureStored: false,
        remoteFinished: false, completed: false, postCaptureCurrentObserved: false, captureRef: null, guardInvocations: []};
      const owner = this; let capsule;
      capsule = Object.freeze({
        requireCurrent(...values) {
          requireValue(this === capsule && values.length === 0,
            'Only this private held-frame capsule can require currentness');
          return owner.#operate(async () => {
            const retained = await owner.#heldViewportGuard(entry, 'held-viewport-current');
            if (entry.captureStored) entry.postCaptureCurrentObserved = true;
            return retained;
          });
        },
        captureAndStore(...values) {
          requireValue(this === capsule && values.length === 0,
            'Only this private held-frame capsule can capture');
          return owner.#operate(() => owner.#captureHeldViewport(entry));
        },
        finish(...values) {
          requireValue(this === capsule && values.length === 0,
            'Only this private held-frame capsule can finish');
          return owner.#operate(() => owner.#finishHeldViewport(entry));
        },
      });
      this.#heldViewport = entry;
      this.#requireHeldViewport(entry);
      return capsule;
    });
  }
  async #captureHeldViewport(entry) {
    this.#requireHeldViewport(entry);
    requireValue(!entry.captureStored && this.#frame === null, 'Held viewport capture is one-shot');
    const ordinal = String(this.#row.slot).padStart(6, '0');
    const state = this.#frame = {geometryRef: null, pngRef: null, metadataRef: null,
      validated: false, failure: null};
    let captured = null, primary = null;
    try { captured = await entry.remote.capture(); }
    catch (error) {
      primary = error; captured = error.viewportFrame ?? null;
      this.#failure ??= errorText(error); this.#retire();
    }
    if (captured?.geometry) {
      try { state.geometryRef = await this.#io.store.write(`viewport-frame-geometry-${ordinal}.json`, captured.geometry); }
      catch (error) { primary ??= error; }
    }
    if (captured?.pngBytes) {
      try { state.pngRef = await this.#io.store.bytes(`viewport-frame-${ordinal}.png`, captured.pngBytes); }
      catch (error) { primary ??= error; }
    }
    try {
      if (primary) throw primary;
      this.#requireHeldViewport(entry); await this.#requireFrameInputCurrent();
      requireValue(captured.decoded && state.geometryRef && state.pngRef &&
        captured.decoded.pixelWidth === this.#frameInput.spec.frame.width &&
        captured.decoded.pixelHeight === this.#frameInput.spec.frame.height,
        'An actual decoded viewport capture is required');
      await this.#io.readExact(state.geometryRef);
      requireValue((await this.#io.readExact(state.pngRef)).equals(captured.pngBytes),
        'Held viewport PNG changed after publication');
      await this.#heldViewportGuard(entry, 'held-viewport-after-storage');
      entry.captureRef = await this.#io.store.write(`viewport-frame-held-capture-${ordinal}.json`, {
        kind: 'historical-held-viewport-raw-capture', originalKey: this.#row.originalKey,
        slot: this.#row.slot, frameSpecRef: this.#frameInput.ref,
        geometryRef: state.geometryRef, pngRef: state.pngRef, decoded: captured.decoded,
        remoteLeaseFinishObserved: false, captureValidated: false, ...unproved,
      });
      this.#requireHeldViewport(entry); await this.#requireFrameInputCurrent();
      await this.#io.store.update(this.#row.slot, {viewportFrameHeldCaptureRef: entry.captureRef});
      await this.#heldViewportGuard(entry, 'held-viewport-after-ledger');
      entry.captureStored = true;
      return entry.captureRef; // Historical bytes, never the private admission.
    } catch (error) {
      state.failure = errorText(error); this.#failure ??= state.failure; this.#retire();
      try {
        await this.#io.store.write(`viewport-frame-failure-${ordinal}.json`, {
          kind: 'historical-local-VariantRow-viewport-frame-failure', originalKey: this.#row.originalKey,
          slot: this.#row.slot, frameSpecRef: this.#frameInput.ref,
          geometryRef: state.geometryRef, pngRef: state.pngRef, decoded: captured?.decoded ?? null,
          currentnessLiterals: captured?.guards ?? [], cleanupErrors: captured?.cleanupErrors ?? [],
          failure: state.failure, captureValidated: false, ...unproved,
        });
      } catch { /* Preserve the original capture/storage failure. */ }
      throw error;
    }
  }
  async #finishHeldViewport(entry) {
    this.#requireHeldViewport(entry);
    requireValue(entry.captureStored && entry.postCaptureCurrentObserved && entry.captureRef && this.#frame && !this.#used,
      'A durable actual held capture must precede successful finish');
    await this.#io.readExact(entry.captureRef); await this.#requireFrameInputCurrent();
    this.#requireHeldViewport(entry);
    let captured;
    try { captured = await entry.remote.finish(true); }
    finally { entry.remoteFinished = true; }
    requireValue(!this.#closed && !this.#retired && !this.#failure && this.#admission === entry.admitted,
      'Held viewport retired during its actual finish');
    await this.#requireFrameInputCurrent();
    requireValue(captured.validated && captured.cleanupErrors.length === 0 &&
      isDeepStrictEqual(this.#io.parseLiteral((await this.#io.readExact(this.#frame.geometryRef)).toString('utf8')), captured.geometry) &&
      (await this.#io.readExact(this.#frame.pngRef)).equals(captured.pngBytes),
      'Finished viewport bytes/owner changed');
    // The remote finish cleared Dart's active frame scope. Ordinary case
    // operations are legal only from here onward, never while the lease held it.
    await this.#guard('viewport-frame-after-storage');
    requireValue(!this.#closed && !this.#retired && !this.#failure && this.#admission === entry.admitted,
      'Held viewport retired before final metadata publication');
    const ordinal = String(this.#row.slot).padStart(6, '0');
    this.#frame.metadataRef = await this.#io.store.write(`viewport-frame-raster-${ordinal}.json`, {
      kind: 'historical-local-VariantRow-whole-viewport-frame', originalKey: this.#row.originalKey,
      slot: this.#row.slot, authoredCaseSha256: this.#row.authoredCaseSha256,
      frameSpecRef: this.#frameInput.ref, geometryRef: this.#frame.geometryRef, pngRef: this.#frame.pngRef,
      decoded: captured.decoded, currentnessLiterals: captured.guards,
      cleanupErrors: captured.cleanupErrors, captureValidated: true,
      target: 'same-held-VariantRow-whole-viewport', pairedSourceAuthority: false, ...unproved,
    });
    await this.#requireFrameInputCurrent();
    requireValue(!this.#retired && this.#admission === entry.admitted && !this.#failure,
      'Held viewport retired during final metadata publication');
    await this.#io.store.update(this.#row.slot, {viewportFrameRef: this.#frame.metadataRef});
    await this.#guard('viewport-frame-after-ledger');
    requireValue(!this.#closed && !this.#retired && this.#admission === entry.admitted && !this.#failure,
      'Held viewport retired during final ledger publication');
    this.#frame.validated = true;
    const use = await this.#publishCaseUse(entry.admitted, entry.consumeGuard);
    entry.completed = true; return use;
  }
  #requireHeldLogical(entry) {
    requireValue(this.#heldLogical === entry && !this.#closed && !this.#retired && !this.#failure &&
      this.#admission === entry.admitted && !entry.remoteFinished && entry.admitted.owner === this &&
      entry.admitted.origin === this.#origin && entry.admitted.row === this.#row &&
      entry.admitted.queryInvocation === this.#queryInvocation,
      'The same actual held logical surface/admission must remain current');
  }
  async #cancelHeldLogical() {
    const entry = this.#heldLogical;
    if (!entry || entry.remoteFinished) return;
    try { await entry.remote.finish(false); }
    catch (error) { this.#logicalCleanupErrors.push(errorText(error)); }
    finally { entry.remoteFinished = true; }
  }
  #validateLogical(proof, entry) {
    closed(proof, ['schemaVersion', 'kind', 'recipe', 'roles', 'sourceOrigin', ...gates], 'logical surface');
    falseGates(proof);
    requireValue(proof.schemaVersion === 1 && proof.kind === 'historical-held-original-Button-logical-surface' &&
      isDeepStrictEqual(proof.recipe, entry.expected.recipe) && isDeepStrictEqual(proof.roles, entry.expected.roles) &&
      isDeepStrictEqual(proof.sourceOrigin, entry.expected.sourceOrigin),
      'Logical surface must keep the actual source recipe/roles and all17 origin dispositions');
  }
  async #heldLogicalGuard(entry, purpose) {
    this.#requireHeldLogical(entry);
    await this.#io.readExact(this.#proof); await this.#io.readExact(this.#raw); await this.#io.readExact(this.#bookRef);
    this.#requireHeldLogical(entry);
    const invocation = await entry.remote.requireCurrent();
    entry.guardInvocations.push(invocation);
    const ordinal = String(this.#row.slot).padStart(6, '0'), sequence = String(this.#logicalGuards.length).padStart(3, '0');
    const raw = await this.#io.store.bytes(`held-logical-current-${ordinal}-${sequence}.json`, Buffer.from(invocation.literal));
    const exchange = await this.#io.store.write(`held-logical-exchange-${ordinal}-${sequence}.json`, invocation.exchange);
    const facts = this.#io.parseLiteral(invocation.literal);
    this.#validateCurrentAck(facts.currentness); falseGates(facts); this.#validateLogical(facts.logicalSurface, entry);
    this.#requireHeldLogical(entry);
    const retained = {purpose, rawRef: raw, exchangeRef: exchange}; this.#logicalGuards.push(retained);
    return copy(retained);
  }
  beginHeldSelectedLogicalSurface(...args) {
    return this.#operate(async () => {
      const admitted = this.#admission;
      requireValue(args.length === 0 && this.#selectedLogicalSurface && !this.#selectedRootRaster && !this.#frameInput &&
        !this.#heldLogical && !this.#used && !this.#logical && admitted?.owner === this &&
        admitted.origin === this.#origin && admitted.row === this.#row && admitted.queryInvocation === this.#queryInvocation,
        'An actual admitted logical surface may begin one held capture');
      const consumeGuard = await this.#guard('consume-while-held');
      const history = this.#origin.history();
      const raw = this.#io.parseLiteral((await this.#io.readExact(history.control.rawRef)).toString('utf8'));
      const source = this.#io.parseLiteral(raw.sourceLiteral), evidence = source.readEvent?.ownerEvidence;
      const recipeKeys = ['recipe', 'key', 'requestSha256', 'bodyCaseSha256', 'sceneValueSha256', 'sceneMetadataSha256',
        'sourceAuthenticated', 'sharedCaseAuthenticated', 'sharedFrameProved', 'pairEligible', 'cropCorrespondenceProved'];
      requireValue(evidence && recipeKeys.every(key => Object.hasOwn(evidence, key)),
        'Actual accepted source must retain its selected logical recipe');
      const expected = {
        recipe: Object.fromEntries(recipeKeys.map(key => [key, evidence[key]])),
        roles: {normalEntry: 'renderWebScene', geometry: 'original-Button-DomElement',
          paint: 'same-original-Button-DomElement', text: 'original-Button.child-Text-own-leaf'},
        sourceOrigin: this.#io.parseLiteral(history.retainedOriginLiteral),
      };
      requireValue(expected.recipe.recipe === 'original-variant-row-Button-plainText-v1' &&
        expected.recipe.key === this.#row.originalKey && expected.recipe.requestSha256 === this.#row.originalRequestValueSha256 &&
        expected.recipe.bodyCaseSha256 === this.#row.originalBodyCaseValueSha256,
        'Logical capture must use the original predeclared Button source');
      requireValue(!this.#retired && !this.#closed && this.#admission === admitted && !this.#failure,
        'Case admission retired before logical surface acquisition');
      const remote = await this.#origin.beginSelectedLogicalSurface();
      const entry = {admitted, remote, consumeGuard, expected, captureStored: false, remoteFinished: false,
        completed: false, postCaptureCurrentObserved: false, captureRef: null, guardInvocations: []};
      this.#heldLogical = entry;
      const owner = this; let capsule;
      capsule = Object.freeze({
        requireCurrent(...values) {
          requireValue(this === capsule && values.length === 0, 'Only this private logical capsule can require currentness');
          return owner.#operate(async () => {
            const result = await owner.#heldLogicalGuard(entry, 'held-logical-current');
            if (entry.captureStored) entry.postCaptureCurrentObserved = true;
            return result;
          });
        },
        captureAndStore(...values) {
          requireValue(this === capsule && values.length === 0, 'Only this private logical capsule can capture');
          return owner.#operate(() => owner.#captureHeldLogical(entry));
        },
        finish(...values) {
          requireValue(this === capsule && values.length === 0, 'Only this private logical capsule can finish');
          return owner.#operate(() => owner.#finishHeldLogical(entry));
        },
      });
      this.#requireHeldLogical(entry); return capsule;
    });
  }
  async #captureHeldLogical(entry) {
    this.#requireHeldLogical(entry);
    requireValue(!entry.captureStored && this.#logical === null, 'Held logical surface capture is one-shot');
    const ordinal = String(this.#row.slot).padStart(6, '0');
    const state = this.#logical = {geometryRef: null, pngRef: null, metadataRef: null, validated: false, failure: null};
    let captured = null, primary = null;
    try { captured = await entry.remote.capture(); }
    catch (error) { primary = error; captured = error.selectedLogicalSurface ?? null;
      this.#failure ??= errorText(error); this.#retire(); }
    if (captured?.geometry) {
      try { state.geometryRef = await this.#io.store.write(`selected-logical-geometry-${ordinal}.json`, captured.geometry); }
      catch (error) { primary ??= error; }
    }
    if (captured?.pngBytes) {
      try { state.pngRef = await this.#io.store.bytes(`selected-logical-${ordinal}.png`, captured.pngBytes); }
      catch (error) { primary ??= error; }
    }
    try {
      if (primary) throw primary;
      this.#requireHeldLogical(entry); this.#validateLogical(captured.logicalSurface, entry);
      const original = this.#io.setup.roster[this.#row.slot].request.context.constraintParameters.view;
      const actual = captured.geometry.view;
      requireValue(original && original.logicalWidth === actual.logicalWidth &&
        original.logicalHeight === actual.logicalHeight && original.devicePixelRatio === actual.devicePixelRatio,
        'Selected logical surface must consume the unchanged original view');
      requireValue(captured.decoded && state.geometryRef && state.pngRef &&
        captured.decoded.pixelWidth === captured.geometry.clip.width &&
        captured.decoded.pixelHeight === captured.geometry.clip.height, 'Actual decoded logical border-box capture required');
      await this.#io.readExact(state.geometryRef);
      requireValue((await this.#io.readExact(state.pngRef)).equals(captured.pngBytes), 'Held logical PNG changed after publication');
      await this.#heldLogicalGuard(entry, 'held-logical-after-storage');
      entry.captureRef = await this.#io.store.write(`selected-logical-held-capture-${ordinal}.json`, {
        kind: 'historical-held-selected-logical-surface-raw-capture', originalKey: this.#row.originalKey, slot: this.#row.slot,
        geometryRef: state.geometryRef, pngRef: state.pngRef, decoded: captured.decoded, logicalSurface: captured.logicalSurface,
        remoteLeaseFinishObserved: false, captureValidated: false, ...unproved,
      });
      this.#requireHeldLogical(entry);
      await this.#io.store.update(this.#row.slot, {selectedLogicalSurfaceHeldCaptureRef: entry.captureRef});
      await this.#heldLogicalGuard(entry, 'held-logical-after-ledger');
      entry.captureStored = true; return entry.captureRef;
    } catch (error) {
      state.failure = errorText(error); this.#failure ??= state.failure; this.#retire();
      try { await this.#io.store.write(`selected-logical-failure-${ordinal}.json`, {
        kind: 'historical-local-VariantRow-selected-logical-surface-failure', originalKey: this.#row.originalKey, slot: this.#row.slot,
        geometryRef: state.geometryRef, pngRef: state.pngRef, decoded: captured?.decoded ?? null,
        logicalSurface: captured?.logicalSurface ?? null, currentnessLiterals: captured?.guards ?? [],
        cleanupErrors: captured?.cleanupErrors ?? [], failure: state.failure, captureValidated: false, ...unproved,
      }); } catch { /* Retain the first actual capture/storage error. */ }
      throw error;
    }
  }
  async #finishHeldLogical(entry) {
    this.#requireHeldLogical(entry);
    requireValue(entry.captureStored && entry.postCaptureCurrentObserved && entry.captureRef && this.#logical && !this.#used,
      'A durable actual logical capture and post-current must precede successful finish');
    await this.#io.readExact(entry.captureRef); this.#requireHeldLogical(entry);
    let captured;
    try { captured = await entry.remote.finish(true); }
    finally { entry.remoteFinished = true; }
    requireValue(!this.#closed && !this.#retired && !this.#failure && this.#admission === entry.admitted,
      'Held logical surface retired during actual finish');
    this.#validateLogical(captured.logicalSurface, entry);
    const initialGeometry = this.#io.parseLiteral((await this.#io.readExact(this.#logical.geometryRef)).toString('utf8'));
    const invariant = value => { const result = {...value}; delete result.boxChecks; return result; };
    requireValue(captured.validated && captured.cleanupErrors.length === 0 &&
      isDeepStrictEqual(invariant(initialGeometry), invariant(captured.geometry)) &&
      isDeepStrictEqual(captured.geometry.boxChecks.slice(0, initialGeometry.boxChecks.length), initialGeometry.boxChecks) &&
      (await this.#io.readExact(this.#logical.pngRef)).equals(captured.pngBytes), 'Finished logical bytes/owner changed');
    // Preserve the additional actual quad guards without overwriting the first raw geometry.
    this.#logical.geometryRef = await this.#io.store.write(`selected-logical-final-geometry-${String(this.#row.slot).padStart(6, '0')}.json`, captured.geometry);
    await this.#guard('logical-surface-after-storage');
    requireValue(!this.#closed && !this.#retired && !this.#failure && this.#admission === entry.admitted,
      'Held logical surface retired before final metadata publication');
    this.#logical.metadataRef = await this.#io.store.write(`selected-logical-raster-${String(this.#row.slot).padStart(6, '0')}.json`, {
      kind: 'historical-local-VariantRow-selected-logical-surface', originalKey: this.#row.originalKey, slot: this.#row.slot,
      authoredCaseSha256: this.#row.authoredCaseSha256, geometryRef: this.#logical.geometryRef, pngRef: this.#logical.pngRef,
      decoded: captured.decoded, logicalSurface: captured.logicalSurface, currentnessLiterals: captured.guards,
      cleanupErrors: captured.cleanupErrors, captureValidated: true, target: 'same-held-original-Button-logical-surface',
      pairedSourceAuthority: false, ...unproved,
    });
    requireValue(!this.#closed && !this.#retired && !this.#failure && this.#admission === entry.admitted,
      'Held logical surface retired during final metadata publication');
    await this.#io.store.update(this.#row.slot, {selectedLogicalSurfaceRef: this.#logical.metadataRef});
    await this.#guard('logical-surface-after-ledger');
    requireValue(!this.#closed && !this.#retired && !this.#failure && this.#admission === entry.admitted,
      'Held logical surface retired during final ledger publication');
    this.#logical.validated = true;
    const use = await this.#publishCaseUse(entry.admitted, entry.consumeGuard);
    requireValue(!this.#closed && !this.#retired && !this.#failure && this.#admission === entry.admitted,
      'Held logical surface retired during use publication');
    entry.completed = true; return use;
  }
  async #captureSelectedRootRaster(admitted) {
    requireValue(this.#raster === null, 'Selected-root raster is one-shot');
    const ordinal = String(this.#row.slot).padStart(6, '0');
    const state = this.#raster = {geometryRef: null, pngRef: null, metadataRef: null,
      validated: false, failure: null};
    let captured = null, primary = null;
    try { captured = await this.#origin.captureSelectedRootRaster(); }
    catch (error) { primary = error; captured = error.selectedRootRaster ?? null; }
    // The complete raw past remains useful even when post-capture currentness
    // fails. Each publication uses the existing exclusive fsync/readback store.
    if (captured?.geometry) {
      try { state.geometryRef = await this.#io.store.write(`selected-root-geometry-${ordinal}.json`, captured.geometry); }
      catch (error) { primary ??= error; }
    }
    if (captured?.pngBytes) {
      try { state.pngRef = await this.#io.store.bytes(`selected-root-${ordinal}.png`, captured.pngBytes); }
      catch (error) { primary ??= error; }
    }
    try {
      if (primary) throw primary;
      const original = this.#io.setup.roster[this.#row.slot].request.context.constraintParameters.view;
      const actual = captured.geometry.view;
      requireValue(captured.validated && state.pngRef && state.geometryRef &&
        original && original.logicalWidth === actual.logicalWidth && original.logicalHeight === actual.logicalHeight &&
        original.devicePixelRatio === actual.devicePixelRatio,
        'Selected-root capture must consume the unchanged original view');
      await this.#io.readExact(state.geometryRef);
      requireValue((await this.#io.readExact(state.pngRef)).equals(captured.pngBytes),
        'Selected-root original PNG bytes changed after publication');
      await this.#guard('selected-root-raster-after-storage');
      requireValue(!this.#retired && this.#admission === admitted && !this.#failure,
        'Selected-root case retired before raster publication');
      state.metadataRef = await this.#io.store.write(`selected-root-raster-${ordinal}.json`, {
        kind: 'historical-local-selected-root-border-raster', originalKey: this.#row.originalKey,
        slot: this.#row.slot, authoredCaseSha256: this.#row.authoredCaseSha256,
        geometryRef: state.geometryRef, pngRef: state.pngRef, decoded: captured.decoded,
        currentnessLiterals: captured.guards, cleanupErrors: captured.cleanupErrors,
        target: 'retained-original-Button-geometry-border-box', captureValidated: true,
        pairedSourceAuthority: false, ...unproved,
      });
      requireValue(!this.#retired && this.#admission === admitted && !this.#failure,
        'Selected-root case retired during raster metadata storage');
      await this.#io.store.update(this.#row.slot, {selectedRootRasterRef: state.metadataRef});
      requireValue(!this.#closed && !this.#retired && this.#admission === admitted && !this.#failure,
        'Selected-root case retired during raster ledger publication');
      await this.#guard('selected-root-raster-after-ledger');
      requireValue(!this.#closed && !this.#retired && this.#admission === admitted && !this.#failure,
        'Selected-root case retired after raster ledger currentness');
      state.validated = true;
    } catch (error) {
      primary ??= error; state.failure = errorText(primary);
      // This failure record never labels retained raw bytes a validated PNG.
      try {
        await this.#io.store.write(`selected-root-failure-${ordinal}.json`, {
          kind: 'historical-local-selected-root-raster-failure', originalKey: this.#row.originalKey,
          slot: this.#row.slot, geometryRef: state.geometryRef, pngRef: state.pngRef,
          decoded: captured?.decoded ?? null, currentnessLiterals: captured?.guards ?? [],
          cleanupErrors: captured?.cleanupErrors ?? [], failure: state.failure,
          captureValidated: false, ...unproved,
        });
      } catch { /* Keep the original capture/storage failure as primary. */ }
      throw primary;
    }
  }
  async #captureViewportFrame(admitted) {
    requireValue(this.#frame === null, 'Whole-viewport capture is one-shot');
    const ordinal = String(this.#row.slot).padStart(6, '0');
    const state = this.#frame = {geometryRef: null, pngRef: null, metadataRef: null,
      validated: false, failure: null};
    let captured = null, primary = null;
    try {
      await this.#requireFrameInputCurrent();
      captured = await this.#origin.captureViewportFrame(this.#frameInput.spec, this.#frameInput.ref.sha256);
    } catch (error) { primary = error; captured = error.viewportFrame ?? null; }
    // Preserve the original response even if a later guard or decode rejects it.
    if (captured?.geometry) {
      try { state.geometryRef = await this.#io.store.write(`viewport-frame-geometry-${ordinal}.json`, captured.geometry); }
      catch (error) { primary ??= error; }
    }
    if (captured?.pngBytes) {
      try { state.pngRef = await this.#io.store.bytes(`viewport-frame-${ordinal}.png`, captured.pngBytes); }
      catch (error) { primary ??= error; }
    }
    const current = () => requireValue(!this.#closed && !this.#retired &&
      this.#admission === admitted && !this.#failure, 'Whole-viewport case retired during publication');
    try {
      if (primary) throw primary;
      const original = this.#io.setup.roster[this.#row.slot].request.context.constraintParameters.view;
      requireValue(captured.validated && state.pngRef && state.geometryRef && original &&
        original.logicalWidth === this.#frameInput.spec.frame.width &&
        original.logicalHeight === this.#frameInput.spec.frame.height &&
        original.devicePixelRatio === this.#frameInput.spec.frame.pixelRatio,
        'Whole-viewport capture must consume the unchanged original view');
      await this.#requireFrameInputCurrent();
      await this.#io.readExact(state.geometryRef);
      requireValue((await this.#io.readExact(state.pngRef)).equals(captured.pngBytes),
        'Whole-viewport PNG changed after publication');
      await this.#guard('viewport-frame-after-storage'); current();
      state.metadataRef = await this.#io.store.write(`viewport-frame-raster-${ordinal}.json`, {
        kind: 'historical-local-VariantRow-whole-viewport-frame', originalKey: this.#row.originalKey,
        slot: this.#row.slot, authoredCaseSha256: this.#row.authoredCaseSha256,
        frameSpecRef: this.#frameInput.ref, geometryRef: state.geometryRef, pngRef: state.pngRef,
        decoded: captured.decoded, currentnessLiterals: captured.guards,
        cleanupErrors: captured.cleanupErrors, captureValidated: true,
        target: 'same-held-VariantRow-whole-viewport', pairedSourceAuthority: false, ...unproved,
      });
      await this.#requireFrameInputCurrent();
      current();
      await this.#io.store.update(this.#row.slot, {viewportFrameRef: state.metadataRef});
      await this.#requireFrameInputCurrent(); current();
      await this.#guard('viewport-frame-after-ledger'); current();
      state.validated = true;
    } catch (error) {
      primary ??= error; state.failure = errorText(primary);
      try {
        await this.#io.store.write(`viewport-frame-failure-${ordinal}.json`, {
          kind: 'historical-local-VariantRow-viewport-frame-failure', originalKey: this.#row.originalKey,
          slot: this.#row.slot, frameSpecRef: this.#frameInput.ref,
          geometryRef: state.geometryRef, pngRef: state.pngRef, decoded: captured?.decoded ?? null,
          currentnessLiterals: captured?.guards ?? [], cleanupErrors: captured?.cleanupErrors ?? [],
          failure: state.failure, captureValidated: false, ...unproved,
        });
      } catch { /* Preserve the original capture/storage failure. */ }
      throw primary;
    }
  }
  async close() {
    requireValue(!this.#closed, 'Case close is one-shot');
    this.#closed = true;
    this.#retire(); // Synchronous local revocation before awaiting any in-flight IO.
    if (this.#active) await this.#active.catch(() => {});
    await this.#cancelHeldViewport();
    await this.#cancelHeldLogical();
    const errors = [];
    try {
      if (!this.#failure && this.#used) await this.#guard('before-normal-release');
    } catch (error) { errors.push(error); }
    // Actual session release below cannot reactivate the already retired entry.
    let originClose;
    try { originClose = await this.#origin.close(); }
    catch (error) { errors.push(error); }
    try {
      if (this.#frameInput) await this.#requireFrameInputCurrent();
      requireValue(this.#proof && this.#used && !this.#failure && errors.length === 0,
        'Case query/storage/current admission/use/normal-close incomplete');
      // Page.events is destructive; the control already retained its initial
      // and realm-guard buffers in this exact durable transport before closing.
      const transport = this.#io.parseLiteral((await this.#io.readExact(
        this.#origin.history().transportRef)).toString('utf8'));
      requireValue(Array.isArray(transport.actualTransportHistory),
        'Whole retained worker transport required');
      let buffers = 0;
      for (const exchange of transport.actualTransportHistory) {
        if (!Object.hasOwn(exchange, 'nativeResult')) continue;
        buffers++;
        const result = exchange.nativeResult;
        const events = Array.isArray(result) ? result : result?.events;
        requireValue(Array.isArray(events), 'Whole retained worker event buffer required');
        requireValue(!events.some(event => event?.method === 'Runtime.exceptionThrown' ||
          event?.method === 'Runtime.consoleAPICalled' && event.params?.type === 'error'),
          'Normal document emitted an uncaught/error event in retained worker buffer');
      }
      requireValue(buffers > 0, 'Actual worker event buffers required');
      if (this.#frameInput) await this.#requireFrameInputCurrent();
      this.#close = await this.#io.store.write(`case-close-${String(this.#row.slot).padStart(6, '0')}.json`, {
        kind: 'historical-authored-case-normal-close', originalKey: this.#row.originalKey,
        slot: this.#row.slot, caseProofRef: this.#proof, localCaseUseRef: this.#used,
        originNormalCloseRef: originClose, currentnessRefs: this.#guards,
        liveAdmissionRetired: true, liveAdmissionSerialized: false, ...unproved,
      });
      if (this.#frameInput) await this.#requireFrameInputCurrent();
      await this.#io.store.update(this.#row.slot, {normalCloseRef: this.#close});
      if (this.#frameInput) await this.#requireFrameInputCurrent();
    } catch (error) { errors.push(error); }
    if (errors.length) {
      this.#failure ??= errorText(errors[0]);
      try { await this.#io.store.update(this.#row.slot, {failure: this.#failure}); }
      catch (error) { errors.push(error); }
      throw new AggregateError(errors, 'Case outer close failed; accepted history retained');
    }
    return this.#close;
  }
  history() {
    return {kind: 'historical-Root-authored-case-stage', originalKey: this.#row.originalKey,
      slot: this.#row.slot, queryAttempted: this.#queryAttempted,
      retainedCaseLiteral: this.#literal, rawProjectionRef: this.#raw,
      durableCaseProofRef: this.#proof, localCaseUseRef: this.#used,
      ...(this.#selectedRootRaster ? {selectedRootRaster: copy(this.#raster)} : {}),
      ...(this.#frameInput ? {viewportFrame: copy(this.#frame)} : {}),
      ...(this.#selectedLogicalSurface ? {selectedLogicalSurface: copy(this.#logical)} : {}),
      ...(this.#heldLogical ? {heldSelectedLogicalSurface: {
        captureStored: this.#heldLogical.captureStored, remoteFinished: this.#heldLogical.remoteFinished,
        completed: this.#heldLogical.completed, postCaptureCurrentObserved: this.#heldLogical.postCaptureCurrentObserved,
        rawCaptureRef: this.#heldLogical.captureRef, currentnessRefs: copy(this.#logicalGuards),
        cleanupErrors: [...this.#logicalCleanupErrors], liveAdmissionSerialized: false, ...unproved}} : {}),
      ...(this.#heldViewport ? {heldViewportFrame: {
        captureStored: this.#heldViewport.captureStored, remoteFinished: this.#heldViewport.remoteFinished,
        completed: this.#heldViewport.completed, postCaptureCurrentObserved: this.#heldViewport.postCaptureCurrentObserved,
        rawCaptureRef: this.#heldViewport.captureRef,
        currentnessRefs: copy(this.#heldGuards), cleanupErrors: [...this.#heldCleanupErrors],
        liveAdmissionSerialized: false, ...unproved}} : {}),
      currentnessRefs: copy(this.#guards), normalCloseRef: this.#close,
      retired: this.#retired, completeLocalCaseSequence: this.complete,
      failure: this.#failure, liveAdmissionSerialized: false,
      centralCurrentAdmissionProved: false, ...unproved};
  }
}

function validateProjection(value, row, run, rawSource) {
  closed(value, ['schemaVersion', 'kind', 'namespace', 'scope', 'runId',
    'originalKey', 'slot', 'platform', 'authoredCaseSha256', 'requestSha256',
    'sourceSha256', 'normalEntry', 'normalSceneFactoryCalls',
    'internalPropsFactoryCalls', 'semanticDeclaration', ...gates], 'authored-case projection');
  requireValue(value.schemaVersion === 1 && value.kind === 'historical-docs-authored-case-projection' &&
    value.namespace === namespace && value.scope === 'accepted-normal-return-authored-case-only' &&
    value.runId === run.runId && value.originalKey === row.originalKey && value.slot === row.slot &&
    value.platform === 'web' && value.authoredCaseSha256 === row.authoredCaseSha256 &&
    value.requestSha256 === row.originalRequestValueSha256 &&
    value.sourceSha256 === rawSource.history.sourceRecordValueSha256 &&
    value.normalEntry === 'renderWebScene' && value.normalSceneFactoryCalls === 1 &&
    value.internalPropsFactoryCalls === 'unobserved' &&
    isDeepStrictEqual(value.semanticDeclaration, row.semanticDeclaration),
    'Actual original same-session authored declaration changed');
  falseGates(value);
}
