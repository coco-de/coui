import 'dart:collection';
import 'dart:convert';

import '../model/docs_surface_capture_request.dart';
import '../model/docs_surface_observation.dart';
import '../model/docs_surface_pair.dart';
import '../model/property_field.dart';
import 'docs_live_source_case.dart';

export 'docs_live_source_case.dart';

/// A platform port, not an unforgeable brand or a caller-selected verifier.
/// Only a known compiled endpoint selected in Root's setup may be registered.
abstract interface class DocsLiveSourceEndpoint {
  /// Existing source platform name, either web or flutter.
  String get platform;

  /// Retrieves its already completed private wrapper, without another read.
  DocsOriginalLiveSourceRead resolveRead(
    covariant DocsLiveSourceCaseDeclaration binding,
  );
}

/// Implemented privately around an actual protected platform read object.
/// Candidate getters or a no-op implementation cannot enroll this port.
abstract interface class DocsOriginalLiveSourceRead {
  /// Actual original normal input, never reconstructed from a record.
  Object get originalInput;

  /// Actual retained body witness.
  Object get bodyWitness;

  /// Actual original return from the sole normal factory.
  Object get originalReturn;

  /// Actual selected owner registered before the selected read.
  Object get owner;

  /// Exact original request object.
  DocsSurfaceCaptureRequest get request;

  /// Exact completed protected platform read object.
  Object get readIdentity;

  /// The held completed source, without a source read or a DTO argument.
  DocsSurfaceCaptureRecord get retainedSourceRecord;

  /// Exact source-only JSON published before fallible context/authority work.
  String get retainedSourceLiteral;

  /// Checks actual body, owner, request and protected read currentness.
  void requireCurrent();
}

/// Trusted controller configuration created before a factory or source reply.
/// Constructing this value elsewhere cannot add it to an existing controller.
final class DocsLiveSourceEndpointRegistration {
  /// Root selects the known compiled endpoint and its independently owned lane.
  DocsLiveSourceEndpointRegistration({
    required this.endpoint,
    required this.ownedChannel,
  }) : platform = endpoint.platform {
    _opaque(ownedChannel);
    if (platform != 'web' && platform != 'flutter') {
      throw const FormatException('Unknown live source platform.');
    }
  }

  /// Exact endpoint identity retained independently of candidate messages.
  final DocsLiveSourceEndpoint endpoint;

  /// Exact Root-owned channel identity; a string or nonce is not a channel.
  final Object ownedChannel;

  /// The configured platform cannot change after Root enrollment.
  final String platform;
}

/// Root retains this controller; the delegate receives only an enrollment.
/// Trust comes from Root's setup and owned channel, not a detached receipt.
final class DocsLiveSourceRunController {
  /// Root freezes the known compiled endpoints before any original factory.
  DocsLiveSourceRunController({
    required this.registry,
    required this.runId,
    required Iterable<DocsLiveSourceEndpointRegistration> registrations,
  }) {
    if (runId.isEmpty) throw const FormatException('Run correlation required.');
    final selected = registrations.toList(growable: false);
    if (selected.isEmpty) {
      throw const FormatException('Root endpoint enrollment required.');
    }
    final endpoints = <DocsLiveSourceEndpoint>[];
    for (final registration in selected) {
      if (endpoints.any((value) => identical(value, registration.endpoint))) {
        throw StateError('DOCS_LIVE_SOURCE_DUPLICATE_ENDPOINT');
      }
      if (_endpointRuns[registration.endpoint] != null) {
        throw StateError('DOCS_LIVE_SOURCE_ENDPOINT_ALREADY_ENROLLED');
      }
      endpoints.add(registration.endpoint);
    }
    // Pair requests are retained before any enrolled factory can run.
    originAuthenticator = DocsLiveSourceOriginAuthenticator._(this);
    // A held endpoint cannot be enrolled retroactively under a different run.
    // Validate the entire setup before reserving any endpoint identities.
    for (final registration in selected) {
      _endpointRuns[registration.endpoint] = this;
      _enrollments.add(DocsLiveSourceEnrollment._(this, registration));
    }
  }

  /// Origin binding for this exact controller's accepted original read.
  /// Root calls this only on the controller it retained before the factory.
  /// A different caller-created controller is not an independent trust anchor.
  DocsLiveSourceAcceptedSourceBinding bindAcceptedSource(
    DocsLiveSourceAcceptedRead accepted,
  ) {
    _requireOpen();
    final enrollment = accepted._enrollment;
    final slot = accepted._slot;
    if (!identical(enrollment._controller, this) ||
        !_enrollments.any((value) => identical(value, enrollment)) ||
        !identical(enrollment._slots[slot.slotKey], slot) ||
        !identical(_endpointRuns[enrollment._registration.endpoint], this) ||
        slot.state != 'accepted' ||
        slot.claim == null ||
        slot.source == null ||
        slot.literal == null ||
        slot.held == null ||
        slot.failure != null ||
        slot.retentionFailure != null) {
      throw StateError('DOCS_SOURCE_BINDING_FOREIGN_OR_INCOMPLETE_ACCEPTANCE');
    }
    if (originAuthenticator._boundSlots.contains(slot)) {
      throw StateError('DOCS_SOURCE_BINDING_ALREADY_MINTED');
    }
    final registration = enrollment._registration;
    final held = slot.held!;
    final claim = slot.claim!;
    final endpoint = registration.endpoint;
    final channel = registration.ownedChannel;
    if (endpoint.platform != registration.platform ||
        held.source.observation.platform != registration.platform) {
      throw StateError('DOCS_SOURCE_BINDING_PLATFORM_CHANGED');
    }
    registry.requireBinding(slot.binding);
    held.requireSame(registration.endpoint.resolveRead(slot.binding), slot);
    held.read.requireCurrent();
    held.requireSame(registration.endpoint.resolveRead(slot.binding), slot);
    held.read.requireCurrent();
    held.requireSame(registration.endpoint.resolveRead(slot.binding), slot);
    // Serialize before the final barrier too: model payloads may contain
    // user-defined value implementations. Minting below performs no callbacks.
    final request = slot.binding.request;
    final requestValueSha256 = request.sha256;
    final sourceValueSha256 = docsSurfaceJsonSha256(held.source.toJson());
    if (docsSurfaceJsonSha256(jsonDecode(held.literal)) != sourceValueSha256) {
      throw const FormatException('Accepted source literal changed.');
    }
    // Public endpoint/read guards above may synchronously revoke this run.
    // After the LAST such callback, recheck only retained private state before
    // minting. Do not resolve/read again or roll back an accepted past event.
    _requireOpen();
    if (!identical(accepted._enrollment, enrollment) ||
        !identical(accepted._slot, slot) ||
        !identical(enrollment._controller, this) ||
        !_enrollments.any((value) => identical(value, enrollment)) ||
        !identical(enrollment._registration, registration) ||
        !identical(registration.endpoint, endpoint) ||
        !identical(registration.ownedChannel, channel) ||
        !identical(_endpointRuns[endpoint], this) ||
        !identical(enrollment._slots[slot.slotKey], slot) ||
        !identical(slot.claim, claim) ||
        !identical(slot.held, held) ||
        !identical(slot.source, held.source) ||
        slot.literal != held.literal ||
        slot.state != 'accepted' ||
        slot.failure != null ||
        slot.retentionFailure != null ||
        originAuthenticator._boundSlots.contains(slot)) {
      throw StateError('DOCS_SOURCE_BINDING_CHANGED_DURING_GUARD');
    }
    final binding = DocsLiveSourceAcceptedSourceBinding._(
      this,
      enrollment,
      slot.binding,
      slot.slotKey,
      request,
      held.identity,
      held.source,
      held.literal,
      requestValueSha256,
      sourceValueSha256,
    );
    originAuthenticator._bindings[held.source.observation] = binding;
    originAuthenticator._boundSlots.add(slot);
    return binding;
  }

  /// Origin-only verifier owned by this controller, not a JSON trust root.
  /// Root retains this exact controller before any original factory runs.
  late final DocsLiveSourceOriginAuthenticator originAuthenticator;

  /// Exact source registry chosen before candidate replies.
  final DocsLiveSourceCaseRegistry registry;

  /// Correlation only; knowledge of this string grants no capability.
  final String runId;
  final _enrollments = <DocsLiveSourceEnrollment>[];
  bool _closed = false;

  /// Root revokes its live run when the independently owned channel closes.
  /// Existing source/history data is retained, including past accepted data.
  void close() => _closed = true;

  void _requireOpen() {
    if (_closed) throw StateError('DOCS_LIVE_SOURCE_RUN_CLOSED');
  }

  /// Resolves an already enrolled endpoint; it never registers a new endpoint.
  DocsLiveSourceEnrollment enrollmentFor({
    required DocsLiveSourceEndpoint endpoint,
    required Object ownedChannel,
  }) {
    _requireOpen();
    final found = _enrollments.where(
      (value) =>
          identical(value._registration.endpoint, endpoint) &&
          identical(value._registration.ownedChannel, ownedChannel),
    );
    if (found.length != 1) {
      throw StateError('DOCS_LIVE_SOURCE_ENDPOINT_NOT_ENROLLED');
    }
    return found.single;
  }

  /// Root alone accepts a pending live object through the retained endpoint.
  /// No serialized claim, source record, Boolean or callback is an argument.
  DocsLiveSourceAcceptedRead accept({
    required DocsLiveSourcePendingClaim claim,
    required DocsLiveSourceEndpoint endpoint,
    required Object ownedChannel,
  }) {
    _requireOpen();
    final enrollment = claim._enrollment;
    if (!identical(enrollment._controller, this)) {
      throw StateError('DOCS_LIVE_SOURCE_FOREIGN_RUN');
    }
    final slot = claim._slot;
    if (slot.state != 'pending' || !identical(slot.claim, claim)) {
      throw StateError('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT');
    }
    slot.state = 'accepting';
    try {
      if (!identical(enrollment._registration.endpoint, endpoint) ||
          !identical(enrollment._registration.ownedChannel, ownedChannel) ||
          endpoint.platform != enrollment._registration.platform) {
        throw StateError('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT_OR_CHANNEL');
      }
      registry.requireBinding(slot.binding);
      final held = slot.held!;
      if (held.source.observation.platform !=
          enrollment._registration.platform) {
        throw StateError('DOCS_LIVE_SOURCE_FOREIGN_SOURCE_PLATFORM');
      }
      held.requireSame(endpoint.resolveRead(slot.binding), slot);
      held.read.requireCurrent();
      held.requireSame(endpoint.resolveRead(slot.binding), slot);
      held.read.requireCurrent();
      held.requireSame(endpoint.resolveRead(slot.binding), slot);
      // Read/payload guards may close Root or synchronously abort this slot.
      // Commit only after their last callback, using retained private state.
      _requireOpen();
      if (!identical(enrollment._controller, this) ||
          !_enrollments.any((value) => identical(value, enrollment)) ||
          !identical(_endpointRuns[endpoint], this) ||
          !identical(enrollment._slots[slot.slotKey], slot) ||
          !identical(slot.claim, claim) ||
          !identical(slot.held, held) ||
          !identical(slot.source, held.source) ||
          slot.literal != held.literal ||
          slot.state != 'accepting' ||
          slot.failure != null ||
          slot.retentionFailure != null) {
        throw StateError('DOCS_LIVE_SOURCE_CHANGED_DURING_ACCEPT_GUARD');
      }
      slot.state = 'accepted';
      return DocsLiveSourceAcceptedRead._(enrollment, slot);
    } on Object catch (error) {
      slot.fail(error);
      rethrow;
    }
  }
}

/// Delegate capability: owner registration and proposal only, never acceptance.
final class DocsLiveSourceEnrollment {
  DocsLiveSourceEnrollment._(this._controller, this._registration);
  final DocsLiveSourceRunController _controller;
  final DocsLiveSourceEndpointRegistration _registration;
  final _slots = <DocsLiveSourceSlotKey, _Slot>{};

  /// Checks the exact Root enrollment before a delegate invokes its factory.
  void requireEndpoint(DocsLiveSourceEndpoint endpoint) {
    _controller._requireOpen();
    if (!identical(_registration.endpoint, endpoint) ||
        endpoint.platform != _registration.platform) {
      throw StateError('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT');
    }
  }

  /// Registers the sole original owner before any selected read is completed.
  void registerOriginalOwner({
    required DocsLiveSourceCaseDeclaration binding,
    required Object originalInput,
    required Object bodyWitness,
    required Object originalReturn,
    required Object owner,
    required DocsSurfaceCaptureRequest request,
  }) {
    _controller._requireOpen();
    _controller.registry.requireBinding(binding);
    final prior = _slots[(binding.key, binding.sourceRole)];
    if (prior != null) {
      if (prior.state != 'accepted' && prior.state != 'failed') {
        prior.fail(StateError('DOCS_LIVE_SOURCE_OWNER_REGISTERED_TWICE'));
      }
      throw StateError('DOCS_LIVE_SOURCE_OWNER_REGISTERED_TWICE');
    }
    final slot = _Slot(
      binding,
      originalInput,
      bodyWitness,
      originalReturn,
      owner,
    );
    _slots[(binding.key, binding.sourceRole)] = slot;
    if (!identical(request, binding.request)) {
      slot.fail(StateError('DOCS_LIVE_SOURCE_FOREIGN_REQUEST'));
      throw StateError('DOCS_LIVE_SOURCE_FOREIGN_REQUEST');
    }
  }

  /// Resolves only the enrolled endpoint's held read.
  /// No candidate port is supplied as an input.
  DocsLiveSourcePendingClaim prepare({
    required DocsLiveSourceCaseDeclaration binding,
  }) {
    _controller._requireOpen();
    _controller.registry.requireBindingIdentity(binding);
    final slot = _slots[(binding.key, binding.sourceRole)];
    if (slot == null) throw StateError('DOCS_LIVE_SOURCE_OWNER_NOT_REGISTERED');
    if (slot.state != 'registered') {
      throw StateError('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT');
    }
    slot.state = 'preparing';
    try {
      final read = _registration.endpoint.resolveRead(binding);
      // Preserve completed source before fallible guards or identity checks.
      slot
        ..source = read.retainedSourceRecord
        ..literal = read.retainedSourceLiteral;
      if (_registration.endpoint.platform != _registration.platform ||
          slot.source!.observation.platform != _registration.platform) {
        throw StateError('DOCS_LIVE_SOURCE_FOREIGN_SOURCE_PLATFORM');
      }
      final held = _HeldRead(read, slot.source!, slot.literal!);
      slot.held = held;
      _controller.registry.requireBinding(binding);
      held.requireSame(read, slot);
      read.requireCurrent();
      held.requireSame(_registration.endpoint.resolveRead(binding), slot);
      read.requireCurrent();
      held.requireSame(_registration.endpoint.resolveRead(binding), slot);
      // No endpoint, read, source-value or declaration callbacks below here.
      _controller._requireOpen();
      if (!identical(_slots[slot.slotKey], slot) ||
          !identical(_endpointRuns[_registration.endpoint], _controller) ||
          !identical(slot.binding, binding) ||
          !identical(slot.held, held) ||
          !identical(slot.source, held.source) ||
          slot.literal != held.literal ||
          slot.state != 'preparing' ||
          slot.claim != null ||
          slot.failure != null ||
          slot.retentionFailure != null) {
        throw StateError('DOCS_LIVE_SOURCE_CHANGED_DURING_PREPARE_GUARD');
      }
      final claim = DocsLiveSourcePendingClaim._(this, slot);
      slot
        ..claim = claim
        ..state = 'pending';
      return claim;
    } on Object catch (error) {
      slot.fail(error);
      rethrow;
    }
  }

  /// Terminally revokes a failed source/publication attempt, retaining bytes.
  /// No live guard runs before an available completed source is copied.
  void abort({
    required DocsLiveSourceCaseDeclaration binding,
    required Object cause,
  }) {
    _controller.registry.requireBindingIdentity(binding);
    final slot = _slots[(binding.key, binding.sourceRole)];
    if (slot == null) throw StateError('DOCS_LIVE_SOURCE_OWNER_NOT_REGISTERED');
    if (slot.state == 'accepted') {
      throw StateError('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT');
    }
    slot.fail(cause);
    if (slot.source == null || slot.literal == null) {
      try {
        final read = _registration.endpoint.resolveRead(binding);
        slot.source ??= read.retainedSourceRecord;
        slot.literal ??= read.retainedSourceLiteral;
      } on Object catch (error) {
        slot.retentionFailure ??= '$error';
      }
    }
  }

  /// Data-only progress survives failed preparation, acceptance or unmount.
  DocsLiveSourceHistory historyFor(DocsLiveSourceCaseDeclaration binding) {
    _controller.registry.requireBindingIdentity(binding);
    final slot = _slots[(binding.key, binding.sourceRole)];
    if (slot == null) throw StateError('DOCS_LIVE_SOURCE_OWNER_NOT_REGISTERED');
    return DocsLiveSourceHistory._(_history(this, slot));
  }
}

/// An opaque pending object. Its data projection cannot become a live claim.
final class DocsLiveSourcePendingClaim {
  DocsLiveSourcePendingClaim._(this._enrollment, this._slot);
  final DocsLiveSourceEnrollment _enrollment;
  final _Slot _slot;

  /// This proposal is not an independently accepted source attestation.
  DocsLiveSourceHistory get history =>
      DocsLiveSourceHistory._(_history(_enrollment, _slot));
}

/// A local live-controller result, not a transferable source-proof identifier.
final class DocsLiveSourceAcceptedRead {
  DocsLiveSourceAcceptedRead._(this._enrollment, this._slot);
  final DocsLiveSourceEnrollment _enrollment;
  final _Slot _slot;

  /// The same held source that preceded the fallible claim.
  DocsSurfaceCaptureRecord get sourceRecord => _slot.source!;

  /// The original source-only literal, never reconstructed to satisfy a claim.
  String get sourceLiteral => _slot.literal!;

  /// Durable data alone cannot enroll, claim or regain this live object.
  DocsLiveSourceHistory get history =>
      DocsLiveSourceHistory._(_history(_enrollment, _slot));
}

/// A same-realm origin binding, not a portable attestation or pairing proof.
/// Only its known Root-selected controller may mint it while the read is live.
/// Data decoded later cannot reconstruct this object. Its source query below
/// concerns the completed accepted read, never owner currentness after close.
final class DocsLiveSourceAcceptedSourceBinding {
  DocsLiveSourceAcceptedSourceBinding._(
    this._controller,
    this._enrollment,
    this.originalCase,
    this._slotKey,
    this.originalRequest,
    this._readIdentity,
    this.sourceRecord,
    this.sourceLiteral,
    this._requestValueSha256,
    this._sourceValueSha256,
  ) : _registration = _enrollment._registration,
      _endpoint = _enrollment._registration.endpoint,
      _ownedChannel = _enrollment._registration.ownedChannel;

  final DocsLiveSourceRunController _controller;
  final DocsLiveSourceEnrollment _enrollment;
  final DocsLiveSourceEndpointRegistration _registration;
  final DocsLiveSourceEndpoint _endpoint;
  final Object _ownedChannel;
  final Object _readIdentity;
  final DocsLiveSourceCaseDeclaration originalCase;
  final DocsLiveSourceSlotKey _slotKey;
  final DocsSurfaceCaptureRequest originalRequest;
  final DocsSurfaceCaptureRecord sourceRecord;
  final String sourceLiteral;
  final String _requestValueSha256;
  final String _sourceValueSha256;

  /// Revalidates this exact already-bound accepted source while its Root stage
  /// is held. It mints nothing, accepts no candidate callback/data and does not
  /// consume bindAcceptedSource a second time. Historical JSON has no method.
  void requireCurrent() {
    _controller._requireOpen();
    final slot = _enrollment._slots[_slotKey];
    if (slot == null ||
        !identical(_enrollment._controller, _controller) ||
        !_controller._enrollments.any(
          (value) => identical(value, _enrollment),
        ) ||
        !identical(_enrollment._registration, _registration) ||
        !identical(_registration.endpoint, _endpoint) ||
        !identical(_registration.ownedChannel, _ownedChannel) ||
        !identical(_endpointRuns[_endpoint], _controller) ||
        !identical(slot.binding, originalCase) ||
        slot.state != 'accepted' ||
        slot.claim == null ||
        slot.held == null ||
        slot.failure != null ||
        slot.retentionFailure != null ||
        !identical(
          _controller.originAuthenticator._bindings[sourceRecord.observation],
          this,
        )) {
      throw StateError('DOCS_ACCEPTED_SOURCE_CURRENT_BINDING_REQUIRED');
    }
    final held = slot.held!;
    final claim = slot.claim!;
    _controller.registry.requireBinding(originalCase);
    held.requireSame(_endpoint.resolveRead(originalCase), slot);
    held.read.requireCurrent();
    held.requireSame(_endpoint.resolveRead(originalCase), slot);
    held.read.requireCurrent();
    held.requireSame(_endpoint.resolveRead(originalCase), slot);
    // Payload methods can invoke public value implementations: run all of them
    // before the final callback-free private controller/slot barrier.
    final requestHash = originalRequest.sha256;
    final sourceHash = docsSurfaceJsonSha256(sourceRecord.toJson());
    final literalHash = docsSurfaceJsonSha256(jsonDecode(sourceLiteral));
    _controller._requireOpen();
    if (!identical(_enrollment._controller, _controller) ||
        !_controller._enrollments.any(
          (value) => identical(value, _enrollment),
        ) ||
        !identical(_enrollment._registration, _registration) ||
        !identical(_registration.endpoint, _endpoint) ||
        !identical(_registration.ownedChannel, _ownedChannel) ||
        !identical(_endpointRuns[_endpoint], _controller) ||
        !identical(_enrollment._slots[_slotKey], slot) ||
        !identical(slot.claim, claim) ||
        !identical(slot.held, held) ||
        !identical(held.identity, _readIdentity) ||
        !identical(slot.source, sourceRecord) ||
        !identical(held.source, sourceRecord) ||
        slot.literal != sourceLiteral ||
        held.literal != sourceLiteral ||
        slot.state != 'accepted' ||
        slot.failure != null ||
        slot.retentionFailure != null ||
        !identical(
          _controller.originAuthenticator._bindings[sourceRecord.observation],
          this,
        ) ||
        !_controller.originAuthenticator._boundSlots.contains(slot) ||
        requestHash != _requestValueSha256 ||
        sourceHash != _sourceValueSha256 ||
        literalHash != _sourceValueSha256) {
      throw StateError('DOCS_ACCEPTED_SOURCE_CHANGED_DURING_CURRENT_GUARD');
    }
  }

  /// Null verifies source-origin payload/dependencies under this selected Root
  /// binding only. It grants no frame/context/shared-case/pair eligibility.
  String? sourceFieldRejectionReason({
    required DocsSurfaceCaptureRequest request,
    required DocsSurfaceObservation observation,
    required DocsFieldObservation field,
  }) {
    if (!identical(request, originalRequest) ||
        !identical(observation, sourceRecord.observation) ||
        !identical(observation.fields[field.field.index], field)) {
      return 'FOREIGN_ACCEPTED_SOURCE_OBJECT';
    }
    if (!identical(_enrollment._controller, _controller) ||
        !_controller._enrollments.any(
          (value) => identical(value, _enrollment),
        ) ||
        !identical(_enrollment._registration, _registration) ||
        !identical(_registration.endpoint, _endpoint) ||
        !identical(_registration.ownedChannel, _ownedChannel) ||
        !identical(
          _enrollment._slots[_slotKey]?.held?.identity,
          _readIdentity,
        )) {
      return 'ACCEPTED_SOURCE_BINDING_IDENTITY_CHANGED';
    }
    if (originalRequest.sha256 != _requestValueSha256 ||
        docsSurfaceJsonSha256(sourceRecord.toJson()) != _sourceValueSha256 ||
        docsSurfaceJsonSha256(jsonDecode(sourceLiteral)) !=
            _sourceValueSha256) {
      return 'ACCEPTED_SOURCE_DATA_CHANGED';
    }
    final visited = <PropertyField>{};
    String? verify(PropertyField current) {
      if (!visited.add(current)) return null;
      final actual = observation[current];
      if (actual is DocsUnprovedField) {
        return 'SOURCE_FIELD_UNPROVED:${current.name}:${actual.reason}';
      }
      // No normal source reader currently supplies an authenticated absence
      // channel. An empty/default/JSON absence cannot create one here.
      if (actual is DocsAbsentField) {
        return 'SOURCE_ABSENCE_CHANNEL_UNPROVED:${current.name}';
      }
      final expected = originalRequest.dependencies[current]!;
      if (actual.dependencies.length != expected.length ||
          !actual.dependencies.containsAll(expected)) {
        return 'SOURCE_DEPENDENCY_DECLARATION_CHANGED:${current.name}';
      }
      for (final dependency in expected) {
        final reason = verify(dependency);
        if (reason != null) {
          return 'UNPROVED_SOURCE_DEPENDENCY:${current.name}:$reason';
        }
      }
      return null;
    }

    return verify(field.field);
  }
}

/// Exact accepted-field origin under the controller selected by live Root.
/// A foreign controller's valid objects cannot extend this verifier's index.
/// Null is source origin only; the unchanged pair gate separately requires
/// shared-case, frame and other semantic evidence before invoking this port.
final class DocsLiveSourceOriginAuthenticator
    implements DocsSurfaceProofAuthenticator {
  DocsLiveSourceOriginAuthenticator._(this._controller) {
    final byPair =
        Map<DocsSurfacePairRequest, DocsSurfaceCaptureRequest>.identity();
    final byOriginal =
        Map<DocsSurfaceCaptureRequest, DocsSurfacePairRequest>.identity();
    for (final original in _controller.registry.originalRequests) {
      final pair = DocsSurfacePairRequest(
        key: original.key,
        identity: original.identity,
        context: original.context,
        dependencies: original.dependencies,
      );
      byPair[pair] = original;
      byOriginal[original] = pair;
    }
    _byPair = UnmodifiableMapView(byPair);
    _byOriginal = UnmodifiableMapView(byOriginal);
  }

  final DocsLiveSourceRunController _controller;
  late final Map<DocsSurfacePairRequest, DocsSurfaceCaptureRequest> _byPair;
  late final Map<DocsSurfaceCaptureRequest, DocsSurfacePairRequest> _byOriginal;
  final _bindings =
      Map<
        DocsSurfaceObservation,
        DocsLiveSourceAcceptedSourceBinding
      >.identity();
  final _boundSlots = Set<_Slot>.identity();

  /// The pre-factory pair request for this exact original capture request.
  /// Equal decoded data does not replace either retained request identity.
  DocsSurfacePairRequest pairRequestFor(DocsSurfaceCaptureRequest original) {
    final pair = _byOriginal[original];
    if (pair == null) {
      throw StateError('DOCS_SOURCE_ORIGIN_FOREIGN_REQUEST');
    }
    return pair;
  }

  @override
  String? rejectionReason({
    required DocsSurfacePairRequest request,
    required DocsSurfaceObservation observation,
    required DocsFieldObservation field,
  }) {
    if (_controller._closed) return 'DOCS_SOURCE_ORIGIN_RUN_CLOSED';
    final original = _byPair[request];
    if (original == null) return 'DOCS_SOURCE_ORIGIN_FOREIGN_PAIR_REQUEST';
    final binding = _bindings[observation];
    if (binding == null ||
        !identical(binding._controller, _controller) ||
        !identical(binding.originalRequest, original)) {
      return 'DOCS_SOURCE_ORIGIN_UNBOUND_OBSERVATION';
    }
    final reason = binding.sourceFieldRejectionReason(
      request: original,
      observation: observation,
      field: field,
    );
    // Keep the same close boundary if payload validation itself reenters Root.
    if (_controller._closed) return 'DOCS_SOURCE_ORIGIN_RUN_CLOSED';
    return reason;
  }
}

/// Historical data is deliberately a different type with no live operations.
final class DocsLiveSourceHistory {
  DocsLiveSourceHistory._(Map<String, Object?> value)
    : _json = jsonEncode(value);

  /// Decodes data, including an accepted status, without creating live trust.
  factory DocsLiveSourceHistory.fromJson(Object? value) {
    if (value is! Map || value.keys.any((key) => key is! String)) {
      throw const FormatException('Historical source object required.');
    }
    final raw = value.cast<String, Object?>();
    final hasSourceRole = raw.containsKey('sourceRole');
    if (raw.length != _kHistoryKeys.length + (hasSourceRole ? 1 : 0) ||
        (hasSourceRole &&
            (raw['sourceRole'] is! String ||
                (raw['sourceRole']! as String).isEmpty)) ||
        !_kHistoryKeys.every(raw.containsKey) ||
        raw['schemaVersion'] is! int ||
        raw['schemaVersion'] != 1 ||
        raw['kind'] != 'historical-live-source-transaction' ||
        !const {
          'registered',
          'preparing',
          'pending',
          'accepting',
          'accepted',
          'failed',
        }.contains(raw['status'])) {
      throw const FormatException('Closed historical source schema required.');
    }
    for (final gate in _kGates.keys) {
      if (raw[gate] != false) {
        throw const FormatException('History cannot promote proof gates.');
      }
    }
    if (raw['runId'] is! String ||
        (raw['runId']! as String).isEmpty ||
        raw['key'] is! String ||
        (raw['key']! as String).isEmpty ||
        !const {'web', 'flutter'}.contains(raw['platform']) ||
        !_sha(raw['requestValueSha256']) ||
        !_sha(raw['declarationSha256']) ||
        (raw['failure'] != null && raw['failure'] is! String) ||
        (raw['retentionFailure'] != null &&
            raw['retentionFailure'] is! String)) {
      throw const FormatException('Historical source metadata changed.');
    }
    final literal = raw['sourceLiteral'];
    if (literal == null) {
      if (raw['sourceRecordValueSha256'] != null ||
          raw['status'] == 'accepted') {
        throw const FormatException('Historical source literal missing.');
      }
    } else if (literal is! String ||
        !_sha(raw['sourceRecordValueSha256']) ||
        docsSurfaceJsonSha256(jsonDecode(literal)) !=
            raw['sourceRecordValueSha256']) {
      throw const FormatException('Historical source bytes changed.');
    }
    return DocsLiveSourceHistory._(raw);
  }

  final String _json;

  /// A defensive data copy, never an enrollment or accepted-read constructor.
  Map<String, Object?> toJson() =>
      (jsonDecode(_json) as Map).cast<String, Object?>();
}

final class _Slot {
  _Slot(this.binding, this.input, this.body, this.returned, this.owner)
    : slotKey = (binding.key, binding.sourceRole);
  final DocsLiveSourceSlotKey slotKey;
  final DocsLiveSourceCaseDeclaration binding;
  final Object input;
  final Object body;
  final Object returned;
  final Object owner;
  String state = 'registered';
  String? failure;
  String? retentionFailure;
  DocsSurfaceCaptureRecord? source;
  String? literal;
  _HeldRead? held;
  DocsLiveSourcePendingClaim? claim;

  void fail(Object error) {
    state = 'failed';
    failure ??= '$error';
  }
}

final class _HeldRead {
  _HeldRead(this.read, this.source, this.literal)
    : identity = read.readIdentity;
  final DocsOriginalLiveSourceRead read;
  final DocsSurfaceCaptureRecord source;
  final String literal;
  final Object identity;

  void requireSame(DocsOriginalLiveSourceRead actual, _Slot slot) {
    if (!identical(actual, read) ||
        !identical(actual.readIdentity, identity) ||
        !identical(actual.originalInput, slot.input) ||
        !identical(actual.bodyWitness, slot.body) ||
        !identical(actual.originalReturn, slot.returned) ||
        !identical(actual.owner, slot.owner) ||
        !identical(actual.request, slot.binding.request) ||
        !identical(actual.retainedSourceRecord, source) ||
        actual.retainedSourceLiteral != literal) {
      throw StateError('DOCS_LIVE_SOURCE_ORIGINAL_READ_CHANGED');
    }
    final checked = DocsSurfaceCaptureRecord.fromJson(
      source.toJson(),
      request: slot.binding.request,
    );
    if (checked.readEvent == null ||
        docsSurfaceJsonSha256(jsonDecode(literal)) !=
            docsSurfaceJsonSha256(source.toJson())) {
      throw const FormatException('Held completed source/literal required.');
    }
  }
}

Map<String, Object?> _history(
  DocsLiveSourceEnrollment enrollment,
  _Slot slot,
) => {
  'schemaVersion': 1,
  'kind': 'historical-live-source-transaction',
  'runId': enrollment._controller.runId,
  'key': slot.slotKey.$1,
  if (slot.slotKey.$2 != null) 'sourceRole': slot.slotKey.$2,
  'platform': enrollment._registration.platform,
  'status': slot.state,
  'requestValueSha256': slot.binding.request.sha256,
  'declarationSha256': slot.binding.declarationSha256,
  'sourceLiteral': slot.literal,
  'sourceRecordValueSha256': slot.source == null
      ? null
      : docsSurfaceJsonSha256(slot.source!.toJson()),
  'failure': slot.failure,
  'retentionFailure': slot.retentionFailure,
  ..._kGates,
};

void _opaque(Object value) {
  if (value is String ||
      value is num ||
      value is bool ||
      value is Map ||
      value is Iterable ||
      value is Function ||
      value is DocsLiveSourceHistory) {
    throw const FormatException('Actual owned channel identity required.');
  }
}

bool _sha(Object? value) =>
    value is String && RegExp(r'^[0-9a-f]{64}$').hasMatch(value);

const _kGates = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};
const _kHistoryKeys = {
  'schemaVersion',
  'kind',
  'runId',
  'key',
  'platform',
  'status',
  'requestValueSha256',
  'declarationSha256',
  'sourceLiteral',
  'sourceRecordValueSha256',
  'failure',
  'retentionFailure',
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
};

// Weak identity affinity is not serialized and is never inferred from a DTO.
final _endpointRuns = Expando<DocsLiveSourceRunController>(
  'Root-enrolled original live source endpoint',
);
