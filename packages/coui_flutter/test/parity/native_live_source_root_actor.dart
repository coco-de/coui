import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../../../tool/parity/src/model/docs_authored_case_projection.dart';
import '../../../../tool/parity/src/model/docs_authored_variant_row_case.dart';
import '../../../../tool/parity/src/model/docs_native_source_origin_projection.dart';
import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import '../../../../tool/parity/src/model/docs_original_role_authored_case.dart';
import '../../../../tool/parity/src/model/docs_original_role_source_origin_group.dart';
import '../../../../tool/parity/src/model/docs_scene_frame_context.dart';
import '../../../../tool/parity/src/model/docs_source_origin_projection.dart'
    show DocsSourceOriginFieldResult;
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/model/docs_surface_observation.dart';
import '../../../../tool/parity/src/model/docs_variant_row_viewport_frame.dart';
import '../../../../tool/parity/src/model/matrix_entry.dart';
import '../../../../tool/parity/src/source/docs_live_source_control.dart';
import '../../../../tool/parity/src/source/docs_live_source_run.dart';
import '../../../../tool/parity/src/source/docs_native_authored_case_control.dart';
import '../../../../tool/parity/src/source/docs_native_source_origin_control.dart';
import '../../../../tool/parity/src/source/docs_original_button_role_registry.dart';
import '../../../../tool/parity/src/source/docs_original_role_source_origin_control.dart';
import '../../../../tool/parity/src/source/docs_shared_variant_row_case.dart';
import 'docs_selected_root_raster.dart';
import 'docs_variant_row_live_read_authority.dart';
import 'docs_variant_row_viewport_frame.dart';
import 'native_docs_authored_case_input.dart';
import 'native_original_role_authored_case_input.dart';
import 'native_original_role_lifecycle.dart';

/// A pinned launch description, not a substitute for Root's actual OS channel.
/// The external Root admits its actual worker peer before sending `open`.
final class NativeDocsLiveSourceRootConfiguration {
  NativeDocsLiveSourceRootConfiguration._(
    this.file,
    this.sha256,
    this._mode,
    this.runId,
    this.socketPath,
    this.deadline,
    this.cleanupDuration,
    this.sourceHead,
    this.sourceTree,
    this.manifestSha256,
    this.bodyBookSha256,
    this.profile,
    this._namespace,
  );

  factory NativeDocsLiveSourceRootConfiguration.read({
    required String path,
    required String sha256,
  }) => NativeDocsLiveSourceRootConfiguration._read(
    path: path,
    sha256: sha256,
    namespace: DocsLiveSourceControlCommand.namespace,
  );

  factory NativeDocsLiveSourceRootConfiguration.readSourceOrigin({
    required String path,
    required String sha256,
  }) => NativeDocsLiveSourceRootConfiguration._read(
    path: path,
    sha256: sha256,
    namespace: DocsNativeSourceOriginQuery.namespace,
  );

  factory NativeDocsLiveSourceRootConfiguration._read({
    required String path,
    required String sha256,
    required String namespace,
  }) {
    if (!p.isAbsolute(path) || !_sha(sha256, 64)) {
      throw const FormatException(
        'Pinned absolute Root configuration required.',
      );
    }
    final file = File(path);
    if (FileSystemEntity.typeSync(path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException('Root configuration must be a regular file.');
    }
    final before = file.statSync();
    final bytes = file.readAsBytesSync();
    final after = file.statSync();
    if (before.size != after.size ||
        before.mode != after.mode ||
        before.modified != after.modified ||
        docsSurfaceBytesSha256(bytes) != sha256) {
      throw const FormatException(
        'Root configuration changed during its read.',
      );
    }
    final value = jsonDecode(utf8.decode(bytes));
    if (value is! Map ||
        value.keys.any((key) => key is! String) ||
        value.length != _kConfigurationKeys.length ||
        !_kConfigurationKeys.every(value.containsKey) ||
        value['schemaVersion'] is! int ||
        value['schemaVersion'] != 1 ||
        value['namespace'] != namespace) {
      throw const FormatException('Closed Native Root configuration required.');
    }
    final run = value['runId'];
    final address = value['socketPath'];
    final deadline = value['deadlineUnixMilliseconds'];
    final cleanup = value['cleanupMilliseconds'];
    final head = value['sourceHead'];
    final tree = value['sourceTree'];
    final manifest = value['manifestSha256'];
    final book = value['bodyBookSha256'];
    final profile = value['profile'];
    if (run is! String ||
        run.isEmpty ||
        address is! String ||
        !p.isAbsolute(address) ||
        deadline is! int ||
        deadline <= 0 ||
        cleanup is! int ||
        cleanup <= 0 ||
        !_sha(head, 40) ||
        !_sha(tree, 40) ||
        !_sha(manifest, 64) ||
        !_sha(book, 64) ||
        profile is! String) {
      throw const FormatException('Native Root configuration fields changed.');
    }
    final result =
        NativeDocsLiveSourceRootConfiguration._(
            file,
            sha256,
            after.mode,
            run,
            address,
            DateTime.fromMillisecondsSinceEpoch(deadline, isUtc: true),
            Duration(milliseconds: cleanup),
            head! as String,
            tree! as String,
            manifest! as String,
            book! as String,
            DocsNormalCaptureProfile.fromName(profile),
            namespace,
          )
          ..requireCurrent()
          ..remaining();
    return result;
  }

  final File file;
  final String sha256;
  final int _mode;
  final String runId;
  final String socketPath;
  final DateTime deadline;
  final Duration cleanupDuration;
  final String sourceHead;
  final String sourceTree;
  final String manifestSha256;
  final String bodyBookSha256;
  final DocsNormalCaptureProfile profile;
  final String _namespace;

  void requireCurrent() {
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        file.statSync().mode != _mode ||
        docsSurfaceBytesSha256(file.readAsBytesSync()) != sha256) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_CONFIGURATION_CHANGED');
    }
  }

  void requireFor({
    required String head,
    required String tree,
    required String manifest,
    required String book,
    required DocsNormalCaptureProfile contextProfile,
  }) {
    requireCurrent();
    if (head != sourceHead ||
        tree != sourceTree ||
        manifest != manifestSha256 ||
        book != bodyBookSha256 ||
        !identical(contextProfile, profile)) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_ORIGINAL_INPUTS_CHANGED');
    }
  }

  /// Absolute preselected deadline; incoming traffic never resets it.
  Duration remaining() {
    final left = deadline.difference(DateTime.now().toUtc());
    if (left <= Duration.zero) {
      throw TimeoutException('Native Root control deadline elapsed.');
    }
    return left;
  }

  Duration cleanupRemaining({required DateTime closedAt}) {
    final globalEnd = deadline.add(cleanupDuration);
    final localEnd = closedAt.add(cleanupDuration);
    final boundary = localEnd.isBefore(globalEnd) ? localEnd : globalEnd;
    final left = boundary.difference(DateTime.now().toUtc());
    if (left <= Duration.zero) {
      throw TimeoutException('Native Root cleanup deadline elapsed.');
    }
    return left;
  }
}

/// The ordinary producer can prepare source and await Root. It cannot accept.
/// The controller, pending table and actual socket remain private in this file.
final class NativeDocsLiveSourceCapturePort {
  NativeDocsLiveSourceCapturePort._(this._actor);
  final _NativeRootActor _actor;

  static Future<NativeDocsLiveSourceCapturePort> connect({
    required NativeDocsLiveSourceRootConfiguration configuration,
    required DocsSharedVariantRowCaseRegistry registry,
    required List<MatrixEntry> originalEntries,
  }) => _connect(
    configuration: configuration,
    registry: registry,
    originalEntries: originalEntries,
    profile: _NativeRootProfile.live,
  );

  static Future<NativeDocsLiveSourceCapturePort> connectSourceOrigin({
    required NativeDocsLiveSourceRootConfiguration configuration,
    required DocsSharedVariantRowCaseRegistry registry,
    required List<MatrixEntry> originalEntries,
  }) => _connect(
    configuration: configuration,
    registry: registry,
    originalEntries: originalEntries,
    profile: _NativeRootProfile.sourceOrigin,
  );

  static Future<NativeDocsLiveSourceCapturePort> connectAuthoredCase({
    required NativeDocsLiveSourceRootConfiguration configuration,
    required DocsSharedVariantRowCaseRegistry registry,
    required List<MatrixEntry> originalEntries,
    required NativeDocsAuthoredCaseInput authoredCaseInput,
    bool selectedRootRaster = false,
    NativeDocsVariantRowViewportFrameInput? viewportFrameInput,
  }) => _connect(
    configuration: configuration,
    registry: registry,
    originalEntries: originalEntries,
    profile: _NativeRootProfile.authoredCase,
    authoredCaseInput: authoredCaseInput,
    selectedRootRaster: selectedRootRaster,
    viewportFrameInput: viewportFrameInput,
  );

  static Future<NativeDocsLiveSourceCapturePort> _connect({
    required NativeDocsLiveSourceRootConfiguration configuration,
    required DocsSharedVariantRowCaseRegistry registry,
    required List<MatrixEntry> originalEntries,
    required _NativeRootProfile profile,
    NativeDocsAuthoredCaseInput? authoredCaseInput,
    bool selectedRootRaster = false,
    NativeDocsVariantRowViewportFrameInput? viewportFrameInput,
  }) async {
    if (viewportFrameInput != null &&
        (selectedRootRaster || profile != _NativeRootProfile.authoredCase)) {
      throw const FormatException(
        'Exclusive whole-viewport authored-case mode required.',
      );
    }
    viewportFrameInput?.requireCurrent();
    final namespace = profile == _NativeRootProfile.live
        ? DocsLiveSourceControlCommand.namespace
        : DocsNativeSourceOriginQuery.namespace;
    if (configuration._namespace != namespace) {
      throw const FormatException(
        'Fixed Native entry/configuration lane differs.',
      );
    }
    if (profile == _NativeRootProfile.authoredCase) {
      if (authoredCaseInput == null) {
        throw const FormatException('Fixed authored-case input required.');
      }
      authoredCaseInput.book.requireOriginal(registry.book);
      authoredCaseInput.requireCurrent();
    } else if (authoredCaseInput != null) {
      throw const FormatException('Authored-case input on an old lane.');
    }
    if (!Platform.isMacOS) {
      throw UnsupportedError('This explicit Native Root lane requires macOS.');
    }
    configuration.requireCurrent();
    final socket = await Socket.connect(
      InternetAddress(configuration.socketPath, type: InternetAddressType.unix),
      0,
      timeout: configuration.remaining(),
    );
    _NativeRootActor? actor;
    try {
      actor = _NativeRootActor(
        configuration,
        registry,
        originalEntries,
        socket,
        profile,
        authoredCaseInput,
        selectedRootRaster,
        viewportFrameInput,
      );
      await actor.open();
      return NativeDocsLiveSourceCapturePort._(actor);
    } on Object catch (error) {
      actor?.invalidate(error);
      socket.destroy();
      rethrow;
    }
  }

  Future<NativeDocsVariantRowLiveReadDelegate> startCase(
    WidgetTester tester, {
    required String originalKey,
    required int slot,
  }) => _actor.startCase(tester, originalKey: originalKey, slot: slot);

  void preparePending({
    required void Function(String sourceLiteral) publishRawSource,
  }) => _actor.preparePending(publishRawSource);

  /// Returns only after Root's explicit decision and subsequent release opcode.
  Future<void> awaitRootDecisionAndRelease(WidgetTester tester) =>
      _actor.awaitDecisionAndRelease(tester);

  Future<void> reportFailure(WidgetTester tester, Object cause) =>
      _actor.reportFailure(tester, cause);

  /// This verifies the actual retained owners; no success Boolean is supplied.
  Future<void> confirmNormalUnmount(WidgetTester tester) =>
      _actor.confirmNormalUnmount(tester);

  Future<void> finishAfterCleanup(
    WidgetTester tester, {
    required Map<String, Object?> producerEOF,
  }) => _actor.finishAfterCleanup(tester, producerEOF);

  Future<void> dispose(WidgetTester tester, {Object? cause}) =>
      _actor.dispose(tester, cause);

  Map<String, Object?> history() => _actor.history();
}

enum _NativeRootProfile { live, sourceOrigin, authoredCase }

typedef _NativeCaseDecision = ({
  DocsLiveSourceControlCommand? release,
  DocsNativeAuthoredCaseCommand? authoredCase,
});

final class _NativeRootActor {
  _NativeRootActor(
    this.configuration,
    this.registry,
    List<MatrixEntry> originalEntries,
    this.socket,
    this.profile,
    this.authoredCaseInput,
    this.selectedRootRaster,
    this.viewportFrameInput,
  ) : entries = List.unmodifiable(originalEntries) {
    final registrations = <DocsLiveSourceEndpointRegistration>[];
    for (final (index, entry) in entries.indexed) {
      final original = registry.book.caseFor(entry);
      if (!original.supportsBody) continue;
      final binding = registry.bindingForCase(original);
      final endpoint = NativeDocsVariantRowLiveReadDelegate(binding: binding);
      final slot = _NativeSlot(index, binding, endpoint);
      if (authoredCaseInput != null) {
        slot.authoredCase = authoredCaseInput!.book.forOriginal(original);
      }
      _slots[index] = slot;
      registrations.add(
        DocsLiveSourceEndpointRegistration(
          endpoint: endpoint,
          ownedChannel: socket,
        ),
      );
    }
    _controller = DocsLiveSourceRunController(
      registry: registry,
      runId: configuration.runId,
      registrations: registrations,
    );
    for (final value in _slots.values) {
      final enrollment = _controller.enrollmentFor(
        endpoint: value.endpoint,
        ownedChannel: socket,
      );
      value
        ..enrollment = enrollment
        ..endpoint.attachEnrollment(enrollment);
    }
    _ordinals = List.unmodifiable(_slots.keys);
    _deadline = Timer(
      configuration.remaining(),
      () =>
          invalidate(TimeoutException('Native Root control deadline elapsed.')),
    );
    _subscription = socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          _handleReceive,
          onError: (Object error, StackTrace stack) => invalidate(error),
          onDone: () {
            _socketEnded = true;
            if (!_disposed) {
              invalidate(StateError('DOCS_LIVE_NATIVE_ROOT_CHANNEL_EOF'));
            }
          },
        );
    unawaited(
      socket.done.then<void>(
        (_) {},
        onError: (Object error, StackTrace stack) => invalidate(error),
      ),
    );
  }

  final NativeDocsLiveSourceRootConfiguration configuration;
  final DocsSharedVariantRowCaseRegistry registry;
  final List<MatrixEntry> entries;
  final Socket socket;
  final _NativeRootProfile profile;
  final NativeDocsAuthoredCaseInput? authoredCaseInput;
  final bool selectedRootRaster;
  final NativeDocsVariantRowViewportFrameInput? viewportFrameInput;
  DocsVariantRowViewportFrameSpec? get viewportFrameSpec =>
      viewportFrameInput?.spec;
  final _slots = <int, _NativeSlot>{};
  final _commands = Queue<DocsLiveSourceControlCommand>();
  final _errors = <String>[];
  late final DocsLiveSourceRunController _controller;
  late final List<int> _ordinals;
  late final StreamSubscription<String> _subscription;
  late final Timer _deadline;
  late final DateTime _closedAt;
  Completer<DocsLiveSourceControlCommand>? _waiter;
  Completer<DocsNativeSourceOriginQuery?>? _originWaiter;
  DocsNativeSourceOriginQuery? _queuedOriginQuery;
  Completer<DocsNativeAuthoredCaseCommand?>? _caseWaiter;
  DocsNativeAuthoredCaseCommand? _queuedCaseCommand;
  _NativeSlot? _active;
  DocsLiveSourceControlCommand? _queuedStart;
  Object? _terminalCause;
  String _phase = 'awaiting-open';
  int _cursor = 0;
  bool _closed = false;
  bool _closeRequested = false;
  bool _socketEnded = false;
  bool _disposed = false;

  void _handleReceive(String literal) {
    if (_disposed || _terminalCause != null) return;
    try {
      if (profile != _NativeRootProfile.live) {
        final value = jsonDecode(literal);
        if (profile == _NativeRootProfile.authoredCase &&
            value is Map &&
            value['namespace'] == DocsNativeAuthoredCaseCommand.namespace) {
          _receiveCaseCommand(DocsNativeAuthoredCaseCommand.fromJson(value));
          return;
        }
        if (value is Map &&
            value['namespace'] == DocsNativeSourceOriginQuery.namespace) {
          _receiveOriginQuery(DocsNativeSourceOriginQuery.fromJson(value));
          return;
        }
      }
      final command = DocsLiveSourceControlCommand.fromLiteral(literal);
      if (command.runId != configuration.runId) {
        throw StateError('DOCS_LIVE_NATIVE_FOREIGN_ROOT_RUN');
      }
      if (command.operation == DocsLiveSourceControlOperation.close) {
        if (_phase == 'awaiting-open' || _closeRequested) {
          throw StateError('DOCS_LIVE_NATIVE_ROOT_COMMAND_ORDER');
        }
        _closeRequested = true;
        _completeCaseWaiter();
        _closeCapabilities(StateError('Root explicitly closed this live run.'));
        _phase = 'close-received';
        final originWaiter = _originWaiter;
        _originWaiter = null;
        if (originWaiter != null && !originWaiter.isCompleted) {
          originWaiter.complete(null);
        }
      } else if (command.operation == DocsLiveSourceControlOperation.open) {
        if (_phase != 'awaiting-open') {
          throw StateError('DOCS_LIVE_NATIVE_ROOT_COMMAND_ORDER');
        }
        _phase = 'open-received';
      } else if (command.operation ==
          DocsLiveSourceControlOperation.startCase) {
        final releasing = _phase == 'awaiting-release';
        if (_phase != 'awaiting-start' && !releasing) {
          throw StateError('DOCS_LIVE_NATIVE_ROOT_COMMAND_ORDER');
        }
        final expected = _cursor + (releasing ? 1 : 0);
        if (expected >= _ordinals.length ||
            command.slot != _ordinals[expected] ||
            command.originalKey != _slots[command.slot]!.binding.key) {
          throw StateError('DOCS_LIVE_NATIVE_ROOT_ORIGINAL_ORDER_CHANGED');
        }
        if (releasing && profile == _NativeRootProfile.authoredCase) {
          final active = _requireActive();
          if (active.caseProjection == null || active.caseGuardCount == 0) {
            throw StateError(
              'DOCS_AUTHORED_CASE_GUARD_BEFORE_RELEASE_REQUIRED',
            );
          }
          active.caseRetired = true;
          _completeCaseWaiter();
        }
        _phase = releasing ? 'release-received' : 'start-received';
      } else {
        final active = _active;
        if (active == null ||
            command.originalKey != active.binding.key ||
            command.slot != active.ordinal ||
            (_phase != 'awaiting-decision' && _phase != 'awaiting-abort') ||
            (_phase == 'awaiting-abort' &&
                command.operation != DocsLiveSourceControlOperation.abort)) {
          throw StateError('DOCS_LIVE_NATIVE_ROOT_COMMAND_ORDER');
        }
        _phase = 'decision-received';
      }
      final waiter = _waiter;
      if (waiter == null) {
        _commands.addLast(command);
      } else {
        _waiter = null;
        waiter.complete(command);
      }
    } on Object catch (error) {
      invalidate(error);
    }
  }

  void _receiveOriginQuery(DocsNativeSourceOriginQuery query) {
    final active = _requireActive();
    if (_closed ||
        _phase != 'awaiting-origin-query' ||
        active.accepted == null ||
        active.originQueryAttempted ||
        query.runId != configuration.runId ||
        query.originalKey != active.binding.key ||
        query.slot != active.ordinal) {
      throw StateError('DOCS_NATIVE_SOURCE_ORIGIN_QUERY_ORDER');
    }
    active.originQueryAttempted = true;
    _phase = 'origin-query-received';
    final waiter = _originWaiter;
    if (waiter == null) {
      _queuedOriginQuery = query;
    } else {
      _originWaiter = null;
      waiter.complete(query);
    }
  }

  Future<DocsNativeSourceOriginQuery?> _nextOriginQuery() {
    final failure = _terminalCause;
    if (failure != null) return Future.error(failure);
    if (_closed) return Future<DocsNativeSourceOriginQuery?>.value();
    final queued = _queuedOriginQuery;
    if (queued != null) {
      _queuedOriginQuery = null;
      return Future.value(queued);
    }
    if (_originWaiter != null) {
      throw StateError('DOCS_LIVE_NATIVE_CONCURRENT_ROOT_WAIT');
    }
    final waiter = _originWaiter = Completer<DocsNativeSourceOriginQuery?>();
    return waiter.future.timeout(configuration.remaining());
  }

  void _receiveCaseCommand(DocsNativeAuthoredCaseCommand command) {
    final active = _requireActive();
    if (profile != _NativeRootProfile.authoredCase ||
        _closed ||
        active.caseRetired ||
        active.accepted == null ||
        command.runId != configuration.runId ||
        command.originalKey != active.binding.key ||
        command.slot != active.ordinal) {
      throw StateError('DOCS_AUTHORED_CASE_FOREIGN_OR_RETIRED_COMMAND');
    }
    switch (command.operation) {
      case DocsNativeAuthoredCaseOperation.query:
        if (_phase != 'awaiting-case-query' || active.caseQueryAttempted) {
          throw StateError('DOCS_AUTHORED_CASE_QUERY_ORDER');
        }
        active.caseQueryAttempted = true;
        _phase = 'case-query-received';
      case DocsNativeAuthoredCaseOperation.requireCurrent:
        if (_phase != 'awaiting-release' || active.caseProjection == null) {
          throw StateError('DOCS_AUTHORED_CASE_CURRENT_GUARD_ORDER');
        }
        _phase = 'case-current-received';
      case DocsNativeAuthoredCaseOperation.captureSelectedRootRaster:
        if (!selectedRootRaster ||
            _phase != 'awaiting-release' ||
            active.caseProjection == null ||
            active.rasterAttempted) {
          throw StateError('DOCS_SELECTED_ROOT_RASTER_COMMAND_ORDER');
        }
        active.rasterAttempted = true;
        _phase = 'case-raster-received';
      case DocsNativeAuthoredCaseOperation.captureSelectedLogicalSurface:
        if (!selectedRootRaster ||
            _phase != 'awaiting-release' ||
            active.caseProjection == null ||
            active.rasterAttempted) {
          throw StateError('DOCS_LOGICAL_SURFACE_COMMAND_ORDER');
        }
        active
          ..rasterAttempted = true
          ..logicalSurfaceAttempted = true;
        _phase = 'case-logical-surface-received';
      case DocsNativeAuthoredCaseOperation.captureViewportFrame:
        if (viewportFrameSpec == null ||
            _phase != 'awaiting-release' ||
            active.caseProjection == null ||
            active.frameAttempted) {
          throw StateError('DOCS_VIEWPORT_FRAME_COMMAND_ORDER');
        }
        active.frameAttempted = true;
        _phase = 'case-frame-received';
    }
    final waiter = _caseWaiter;
    if (waiter == null) {
      if (_queuedCaseCommand != null) {
        throw StateError('DOCS_AUTHORED_CASE_CONCURRENT_COMMAND');
      }
      _queuedCaseCommand = command;
    } else {
      _caseWaiter = null;
      waiter.complete(command);
    }
  }

  Future<DocsNativeAuthoredCaseCommand?> _nextCaseCommand() {
    if (_terminalCause != null) return Future.error(_terminalCause!);
    if (_closed) return Future<DocsNativeAuthoredCaseCommand?>.value();
    final queued = _queuedCaseCommand;
    if (queued != null) {
      _queuedCaseCommand = null;
      return Future.value(queued);
    }
    if (_caseWaiter != null) {
      throw StateError('DOCS_AUTHORED_CASE_CONCURRENT_WAIT');
    }
    final waiter = _caseWaiter = Completer<DocsNativeAuthoredCaseCommand?>();
    return waiter.future.timeout(configuration.remaining());
  }

  void _completeCaseWaiter() {
    final waiter = _caseWaiter;
    _caseWaiter = null;
    _queuedCaseCommand = null;
    if (waiter != null && !waiter.isCompleted) waiter.complete(null);
  }

  Future<DocsLiveSourceControlCommand> _next() {
    final failure = _terminalCause;
    if (failure != null) return Future.error(failure);
    if (_commands.isNotEmpty) return Future.value(_commands.removeFirst());
    if (_waiter != null) {
      throw StateError('DOCS_LIVE_NATIVE_CONCURRENT_ROOT_WAIT');
    }
    final waiter = _waiter = Completer<DocsLiveSourceControlCommand>();
    return waiter.future.timeout(configuration.remaining());
  }

  Future<T> _io<T>(WidgetTester tester, Future<T> Function() operation) async {
    final result = await tester.runAsync(operation);
    if (result == null) {
      final Object? framework = tester.takeException();
      if (framework != null) {
        Error.throwWithStackTrace(framework, StackTrace.current);
      }
      throw StateError('Native Root IO did not complete: $framework');
    }
    return result;
  }

  Future<void> _send(String event, Map<String, Object?> payload) async {
    if (_socketEnded || _disposed) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_CHANNEL_CLOSED');
    }
    final literal = jsonEncode({
      'namespace': DocsLiveSourceControlCommand.namespace,
      'event': event,
      'runId': configuration.runId,
      'originalKey': _active?.binding.key,
      'slot': _active?.ordinal,
      'payload': payload,
    });
    if ((selectedRootRaster || viewportFrameSpec != null) &&
        utf8.encode('$literal\n').length >
            NativeDocsSelectedRootRaster.maximumWireBytes) {
      throw StateError('DOCS_SELECTED_ROOT_RASTER_WIRE_LIMIT');
    }
    socket.writeln(literal);
    await socket.flush().timeout(
      _closed
          ? configuration.cleanupRemaining(closedAt: _closedAt)
          : configuration.remaining(),
    );
  }

  Future<void> open() async {
    final command = await _next();
    if (_closed || command.operation != DocsLiveSourceControlOperation.open) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_OPEN_REQUIRED');
    }
    _phase = 'awaiting-start';
    await _send('opened', {
      'sourceHead': configuration.sourceHead,
      'sourceTree': configuration.sourceTree,
      'manifestSha256': configuration.manifestSha256,
      'bodyBookSha256': configuration.bodyBookSha256,
      'profile': configuration.profile.toJson(),
      'originalRoster': [
        for (final (ordinal, entry) in entries.indexed)
          {
            'originalKey': entry.key,
            'slot': ordinal,
            'supported': registry.book.caseFor(entry).supportsBody,
          },
      ],
      'sourceAuthenticated': false,
      'pairEligible': false,
    });
  }

  Future<NativeDocsVariantRowLiveReadDelegate> startCase(
    WidgetTester tester, {
    required String originalKey,
    required int slot,
  }) async {
    try {
      configuration.requireCurrent();
    } on Object catch (error) {
      invalidate(error);
      rethrow;
    }
    if (_closed || _active != null || _cursor >= _ordinals.length) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_START_NOT_AVAILABLE');
    }
    final command =
        _queuedStart ?? await _io<DocsLiveSourceControlCommand>(tester, _next);
    _queuedStart = null;
    final failure = _terminalCause;
    if (failure != null) {
      Error.throwWithStackTrace(failure, StackTrace.current);
    }
    if (_closed) throw StateError('DOCS_LIVE_NATIVE_ROOT_START_NOT_AVAILABLE');
    try {
      configuration.requireCurrent();
    } on Object catch (error) {
      invalidate(error);
      rethrow;
    }
    if (command.operation != DocsLiveSourceControlOperation.startCase ||
        command.originalKey != originalKey ||
        command.slot != slot ||
        slot != _ordinals[_cursor]) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_ORIGINAL_START_REQUIRED');
    }
    final selected = _slots[slot]!;
    if (selected.started) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_CASE_ALREADY_ATTEMPTED');
    }
    selected.started = true;
    _active = selected;
    _phase = 'rendering';
    return selected.endpoint;
  }

  void preparePending(void Function(String) publishRawSource) {
    final active = _requireActive();
    if (_closed || active.claim != null || _phase != 'rendering') {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_PENDING_NOT_AVAILABLE');
    }
    active.claim = active.endpoint.prepareClaim(
      publishRawSource: publishRawSource,
    );
  }

  Future<void> awaitDecisionAndRelease(WidgetTester tester) async {
    final active = _requireActive();
    if (_closed || active.claim == null || _phase != 'rendering') {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_PENDING_REQUIRED');
    }
    active.endpoint.requireCurrentContext();
    _phase = 'awaiting-decision';
    await _io(tester, () async {
      await _send('pending', _snapshot(active));
      return true;
    });
    final command = await _io(tester, _next);
    if (command.operation == DocsLiveSourceControlOperation.close) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_CLOSED_PENDING_CASE');
    }
    if (command.operation == DocsLiveSourceControlOperation.abort) {
      _abort(active, StateError('Root aborted this pending case.'));
      _phase = 'awaiting-release';
      await _io(tester, () async {
        await _send('aborted', _snapshot(active));
        return true;
      });
      await _release(tester, active);
      throw StateError('DOCS_LIVE_NATIVE_ROOT_CASE_ABORTED');
    }
    if (command.operation != DocsLiveSourceControlOperation.accept) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_ACCEPT_OR_ABORT_REQUIRED');
    }
    try {
      configuration.requireCurrent();
      active.endpoint.requireCurrentContext();
      active.accepted = _controller.accept(
        claim: active.claim!,
        endpoint: active.endpoint,
        ownedChannel: socket,
      );
      active.endpoint.requireCurrentContext();
      configuration.requireCurrent();
    } on Object catch (error) {
      if (active.accepted == null) {
        _abort(active, error);
      } else {
        invalidate(error);
      }
      rethrow;
    }
    // Preserve actual acceptance before the fallible acknowledgment/store
    // phase.
    _phase = profile != _NativeRootProfile.live
        ? 'awaiting-origin-query'
        : 'awaiting-release';
    await _io(tester, () async {
      await _send('accepted', _snapshot(active));
      return true;
    });
    try {
      if (profile != _NativeRootProfile.live) {
        await _queryOrigin(tester);
        if (profile == _NativeRootProfile.authoredCase) {
          await _queryAuthoredCase(tester);
        }
      }
      // A held-case guard may fail after the release waiter was installed.
      // Retire that waiter here, before returning the original failure.
      await _release(tester, active);
    } on Object catch (error) {
      invalidate(error);
      rethrow;
    }
  }

  Future<void> _queryOrigin(WidgetTester tester) async {
    final queries = await _io<List<DocsNativeSourceOriginQuery?>>(
      tester,
      () async => [await _nextOriginQuery()],
    );
    final query = queries.single;
    if (query == null) {
      throw StateError('DOCS_NATIVE_SOURCE_ORIGIN_CLOSED_BEFORE_QUERY');
    }
    final active = _requireActive();
    if (_closed ||
        _phase != 'origin-query-received' ||
        active.accepted == null ||
        query.slot != active.ordinal ||
        query.originalKey != active.binding.key) {
      throw StateError('DOCS_NATIVE_SOURCE_ORIGIN_ACCEPTED_READ_REQUIRED');
    }
    configuration.requireCurrent();
    active.endpoint.requireCurrentContext();
    final source = _controller.bindAcceptedSource(active.accepted!);
    active.endpoint.requireCurrentContext();
    if (!identical(source.originalRequest, active.binding.request) ||
        !identical(source.sourceRecord, active.endpoint.retainedSourceRecord) ||
        source.sourceLiteral != active.endpoint.retainedSourceLiteral) {
      throw StateError('DOCS_NATIVE_SOURCE_ORIGIN_ORIGINAL_SOURCE_CHANGED');
    }
    final verifier = _controller.originAuthenticator;
    final original = verifier.pairRequestFor(source.originalRequest);
    final observation = source.sourceRecord.observation;
    final projection = DocsNativeSourceOriginProjection(
      runId: configuration.runId,
      originalKey: active.binding.key,
      slot: active.ordinal,
      requestSha256: source.originalRequest.sha256,
      sourceSha256: docsSurfaceJsonSha256(source.sourceRecord.toJson()),
      fields: [
        for (final field in observation.fields)
          DocsSourceOriginFieldResult(
            field: field.field,
            sourceStatus: switch (field) {
              DocsObservedField() => 'observed',
              DocsAbsentField() => 'verifiedAbsent',
              DocsUnprovedField() => 'unproved',
            },
            dependencies: source.originalRequest.dependencies[field.field]!,
            rejectionReason: verifier.rejectionReason(
              request: original,
              observation: observation,
              field: field,
            ),
          ),
      ],
    );
    configuration.requireCurrent();
    active.endpoint.requireCurrentContext();
    final literal = jsonEncode(projection.toJson());
    // Final private state barrier after all callbacks/serialization, before IO.
    final enrollment = _controller.enrollmentFor(
      endpoint: active.endpoint,
      ownedChannel: socket,
    );
    if (_closed ||
        _terminalCause != null ||
        !identical(_active, active) ||
        !identical(enrollment, active.enrollment) ||
        _phase != 'origin-query-received' ||
        active.accepted == null) {
      throw StateError('DOCS_NATIVE_SOURCE_ORIGIN_RETIRED_DURING_QUERY');
    }
    active.originProjectionLiteral = literal;
    if (profile == _NativeRootProfile.authoredCase) {
      active.caseSource = source;
    }
    _phase = profile == _NativeRootProfile.authoredCase
        ? 'awaiting-case-query'
        : 'awaiting-release';
    await _io(tester, () async {
      await _send('origin-projection', {
        'projectionLiteral': literal,
        ..._kOriginUnproved,
      });
      return true;
    });
  }

  Future<void> _queryAuthoredCase(WidgetTester tester) async {
    final commands = await _io<List<DocsNativeAuthoredCaseCommand?>>(
      tester,
      () async => [await _nextCaseCommand()],
    );
    final command = commands.single;
    if (command == null ||
        command.operation != DocsNativeAuthoredCaseOperation.query) {
      throw StateError('DOCS_AUTHORED_CASE_CLOSED_BEFORE_QUERY');
    }
    final active = _requireActive();
    final literal = _caseLiteral(active, query: true);
    _phase = 'awaiting-release';
    await _io(tester, () async {
      await _send('authored-case-projection', {
        'projectionLiteral': literal,
        ..._kOriginUnproved,
      });
      return true;
    });
  }

  String _caseLiteral(
    _NativeSlot active, {
    required bool query,
    String? expectedPhase,
  }) {
    final row = active.authoredCase;
    final source = active.caseSource;
    if (row == null ||
        source == null ||
        (query
            ? active.caseProjection != null
            : active.caseProjection == null)) {
      throw StateError('DOCS_AUTHORED_CASE_ACCEPTED_ORIGIN_REQUIRED');
    }
    configuration.requireCurrent();
    authoredCaseInput!.requireCurrent();
    viewportFrameInput?.requireCurrent();
    active.endpoint.requireCurrentContext();
    if (viewportFrameInput != null) {
      active.endpoint.requireViewportFrameCurrent(
        expectedInput: viewportFrameInput,
      );
    }
    source.requireCurrent();
    if (active.logicalSurfaceAttempted) {
      active.endpoint.requireSelectedLogicalSurfaceCurrent();
    }
    final actual = active.endpoint.readAuthoredButtonDeclaration();
    row.requireSemanticFacts(actual.declaration);
    final projection = query
        ? DocsAuthoredCaseProjection(
            authoredCase: row,
            runId: configuration.runId,
            platform: 'flutter',
            sourceSha256: docsSurfaceJsonSha256(source.sourceRecord.toJson()),
            actualSemanticDeclaration: actual.declaration,
            normalSceneFactoryCalls: actual.normalSceneFactoryCalls,
          )
        : active.caseProjection!;
    final literal = jsonEncode(
      query ? projection.toJson() : projection.currentnessAcknowledgment(),
    );
    configuration.requireCurrent();
    authoredCaseInput!.requireCurrent();
    viewportFrameInput?.requireCurrent();
    active.endpoint.requireCurrentContext();
    source
        .requireCurrent(); // Last callbacks/serialization before private barrier.
    if (active.logicalSurfaceAttempted) {
      active.endpoint.requireSelectedLogicalSurfaceCurrent();
    }
    if (viewportFrameInput != null) {
      active.endpoint.requireViewportFrameCurrent(
        expectedInput: viewportFrameInput,
      );
    }
    viewportFrameInput?.requireCurrent();
    final enrollment = _controller.enrollmentFor(
      endpoint: active.endpoint,
      ownedChannel: socket,
    );
    if (_closed ||
        _terminalCause != null ||
        !identical(_active, active) ||
        active.caseRetired ||
        active.accepted == null ||
        !identical(enrollment, active.enrollment) ||
        !identical(active.caseSource, source) ||
        !identical(row.original, active.binding.bodyCase) ||
        !identical(authoredCaseInput!.book.original, registry.book) ||
        !identical(source.originalRequest, active.binding.request) ||
        !identical(source.sourceRecord, active.endpoint.retainedSourceRecord) ||
        source.sourceLiteral != active.endpoint.retainedSourceLiteral ||
        _phase !=
            (expectedPhase ??
                (query ? 'case-query-received' : 'case-current-received'))) {
      throw StateError('DOCS_AUTHORED_CASE_RETIRED_DURING_GUARD');
    }
    if (query) {
      active
        ..caseProjection = projection
        ..caseProjectionLiteral = literal;
    } else {
      active.caseGuardCount++;
    }
    return literal;
  }

  Map<String, Object?> _logicalSurface(_NativeSlot active) {
    final source = active.caseSource;
    final value = active.endpoint.readSelectedLogicalSurface(
      runId: configuration.runId,
      slot: active.ordinal,
    );
    if (jsonEncode(value['sourceOrigin']) != active.originProjectionLiteral) {
      throw StateError('DOCS_LOGICAL_SURFACE_ORIGINAL_DISPOSITIONS_CHANGED');
    }
    configuration.requireCurrent();
    authoredCaseInput!.requireCurrent();
    active.endpoint.requireSelectedLogicalSurfaceCurrent();
    final enrollment = _controller.enrollmentFor(
      endpoint: active.endpoint,
      ownedChannel: socket,
    );
    if (_closed ||
        _terminalCause != null ||
        !identical(_active, active) ||
        active.caseRetired ||
        !identical(active.caseSource, source) ||
        !identical(enrollment, active.enrollment) ||
        _phase != 'case-logical-surface-received') {
      throw StateError('DOCS_LOGICAL_SURFACE_RETIRED_DURING_GUARD');
    }
    return value;
  }

  Future<void> _releaseAuthoredCase(
    WidgetTester tester,
    _NativeSlot active,
  ) async {
    final release = _next(); // Retain ONE actual control waiter across guards.
    while (true) {
      final choice = await _io<_NativeCaseDecision>(
        tester,
        () async => await Future.any<_NativeCaseDecision>([
          release.then((value) => (release: value, authoredCase: null)),
          _nextCaseCommand().then(
            (value) => (release: null, authoredCase: value),
          ),
        ]),
      );
      final selectedRelease = choice.release;
      if (selectedRelease != null || choice.authoredCase == null) {
        final command =
            selectedRelease ??
            await _io<DocsLiveSourceControlCommand>(tester, () => release);
        _completeCaseWaiter();
        if (viewportFrameSpec != null && !active.frameCompleted) {
          throw StateError('DOCS_VIEWPORT_FRAME_REQUIRED_BEFORE_RELEASE');
        }
        active.caseRetired = true;
        if (active.accepted != null) active.endpoint.requireCurrentContext();
        if (command.operation == DocsLiveSourceControlOperation.startCase) {
          _queuedStart = command;
          return;
        }
        if (command.operation != DocsLiveSourceControlOperation.close) {
          throw StateError('DOCS_AUTHORED_CASE_RELEASE_REQUIRED');
        }
        if (_cursor != _ordinals.length - 1) {
          final error = StateError(
            'DOCS_LIVE_NATIVE_ROOT_CLOSED_INCOMPLETE_ROSTER',
          );
          invalidate(error);
          throw error;
        }
        return;
      }
      if (choice.authoredCase!.operation ==
          DocsNativeAuthoredCaseOperation.captureViewportFrame) {
        final before = _caseLiteral(
          active,
          query: false,
          expectedPhase: 'case-frame-received',
        );
        final frame = await _io(tester, active.endpoint.captureViewportFrame);
        final after = _caseLiteral(
          active,
          query: false,
          expectedPhase: 'case-frame-received',
        );
        final literal = jsonEncode({
          'schemaVersion': 1,
          'kind': 'historical-local-Native-VariantRow-viewport-frame',
          'namespace': DocsNativeAuthoredCaseCommand.namespace,
          'runId': configuration.runId,
          'originalKey': active.binding.key,
          'slot': active.ordinal,
          'platform': 'flutter',
          'authoredCaseSha256': active.authoredCase!.sha256,
          'requestSha256': active.binding.request.sha256,
          'beforeCurrentnessLiteral': before,
          'afterCurrentnessLiteral': after,
          'frame': frame,
          ..._kOriginUnproved,
        });
        _caseLiteral(
          active,
          query: false,
          expectedPhase: 'case-frame-received',
        );
        await _io(tester, () async {
          // tester.runAsync is itself an await boundary. Recheck the actual
          // file/owner/paint/transform in its callback before writing the ACK.
          _caseLiteral(
            active,
            query: false,
            expectedPhase: 'case-frame-received',
          );
          active.frameCompleted = true;
          _phase = 'awaiting-release';
          await _send('viewport-frame', {
            'frameLiteral': literal,
            ..._kOriginUnproved,
          });
          return true;
        });
        continue;
      }
      if (choice.authoredCase!.operation ==
          DocsNativeAuthoredCaseOperation.captureSelectedLogicalSurface) {
        try {
          active.endpoint.bindSelectedLogicalSurfaceSource(
            source: active.caseSource!,
            authenticator: _controller.originAuthenticator,
          );
          final before = _caseLiteral(
            active,
            query: false,
            expectedPhase: 'case-logical-surface-received',
          );
          final beforeLogical = _logicalSurface(active);
          final raster = await _io(
            tester,
            () => active.endpoint.captureSelectedLogicalSurface(
              runId: configuration.runId,
              slot: active.ordinal,
            ),
          );
          final after = _caseLiteral(
            active,
            query: false,
            expectedPhase: 'case-logical-surface-received',
          );
          final afterLogical = _logicalSurface(active);
          if (jsonEncode(beforeLogical) != jsonEncode(afterLogical) ||
              jsonEncode(raster['logicalSurface']) !=
                  jsonEncode(afterLogical)) {
            throw StateError('DOCS_LOGICAL_SURFACE_CHANGED_DURING_CAPTURE');
          }
          final literal = jsonEncode({
            'schemaVersion': 1,
            'kind': 'historical-local-Native-selected-logical-surface',
            'namespace': DocsNativeAuthoredCaseCommand.namespace,
            'runId': configuration.runId,
            'originalKey': active.binding.key,
            'slot': active.ordinal,
            'platform': 'flutter',
            'authoredCaseSha256': active.authoredCase!.sha256,
            'requestSha256': active.binding.request.sha256,
            'beforeCurrentnessLiteral': before,
            'afterCurrentnessLiteral': after,
            'beforeLogicalSurface': beforeLogical,
            'afterLogicalSurface': afterLogical,
            'raster': raster,
            ..._kOriginUnproved,
          });
          _caseLiteral(
            active,
            query: false,
            expectedPhase: 'case-logical-surface-received',
          );
          await _io(tester, () async {
            // The actual runAsync entry is another await frontier. These
            // retained local guards finish before completion or the wire ACK.
            _caseLiteral(
              active,
              query: false,
              expectedPhase: 'case-logical-surface-received',
            );
            if (jsonEncode(_logicalSurface(active)) !=
                jsonEncode(afterLogical)) {
              throw StateError('DOCS_LOGICAL_SURFACE_CHANGED_BEFORE_ACK');
            }
            active.rasterCompleted = true;
            _phase = 'awaiting-release';
            await _send('selected-logical-surface', {
              'rasterLiteral': literal,
              ..._kOriginUnproved,
            });
            return true;
          });
        } on Object catch (error) {
          active.rasterCompleted = false;
          active.endpoint.rejectSelectedLogicalSurfaceCapture(error);
          rethrow;
        }
        continue;
      }
      if (choice.authoredCase!.operation ==
          DocsNativeAuthoredCaseOperation.captureSelectedRootRaster) {
        final before = _caseLiteral(
          active,
          query: false,
          expectedPhase: 'case-raster-received',
        );
        final raster = await _io(
          tester,
          active.endpoint.captureSelectedRootRaster,
        );
        final after = _caseLiteral(
          active,
          query: false,
          expectedPhase: 'case-raster-received',
        );
        final literal = jsonEncode({
          'schemaVersion': 1,
          'kind': 'historical-local-Native-selected-root-raster',
          'namespace': DocsNativeAuthoredCaseCommand.namespace,
          'runId': configuration.runId,
          'originalKey': active.binding.key,
          'slot': active.ordinal,
          'platform': 'flutter',
          'authoredCaseSha256': active.authoredCase!.sha256,
          'requestSha256': active.binding.request.sha256,
          'beforeCurrentnessLiteral': before,
          'afterCurrentnessLiteral': after,
          'raster': raster,
          ..._kOriginUnproved,
        });
        // Serialization above grants nothing. Check again before publication.
        _caseLiteral(
          active,
          query: false,
          expectedPhase: 'case-raster-received',
        );
        active.rasterCompleted = true;
        _phase = 'awaiting-release';
        await _io(tester, () async {
          await _send('selected-root-raster', {
            'rasterLiteral': literal,
            ..._kOriginUnproved,
          });
          return true;
        });
        continue;
      }
      if (choice.authoredCase!.operation !=
          DocsNativeAuthoredCaseOperation.requireCurrent) {
        throw StateError('DOCS_AUTHORED_CASE_QUERY_REPLAY');
      }
      final literal = _caseLiteral(active, query: false);
      _phase = 'awaiting-release';
      await _io(tester, () async {
        await _send('authored-case-current', {
          'currentnessLiteral': literal,
          ..._kOriginUnproved,
        });
        return true;
      });
    }
  }

  Future<void> _release(WidgetTester tester, _NativeSlot active) async {
    if (profile == _NativeRootProfile.authoredCase &&
        active.caseProjection != null) {
      await _releaseAuthoredCase(tester, active);
      return;
    }
    final command = await _io(tester, _next);
    if (active.accepted != null) active.endpoint.requireCurrentContext();
    if (command.operation == DocsLiveSourceControlOperation.startCase) {
      _queuedStart = command;
      return;
    }
    if (command.operation != DocsLiveSourceControlOperation.close) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_RELEASE_REQUIRED');
    }
    if (_cursor != _ordinals.length - 1) {
      final error = StateError(
        'DOCS_LIVE_NATIVE_ROOT_CLOSED_INCOMPLETE_ROSTER',
      );
      invalidate(error);
      throw error;
    }
  }

  Future<void> reportFailure(WidgetTester tester, Object cause) async {
    final active = _active;
    if (active == null || active.failureReported) {
      invalidate(cause);
      Error.throwWithStackTrace(cause, StackTrace.current);
    }
    active
      ..failureReported = true
      ..errors.add('$cause');
    if (active.aborted && (_queuedStart != null || _closeRequested)) return;
    if (active.accepted != null || _terminalCause != null || _closeRequested) {
      invalidate(cause);
      if (!_socketEnded) {
        await _io(tester, () async {
          await _send('error', _snapshot(active));
          return true;
        });
      }
      Error.throwWithStackTrace(cause, StackTrace.current);
    }
    _phase = 'awaiting-abort';
    await _io(tester, () async {
      await _send('error', _snapshot(active));
      return true;
    });
    final command = await _io(tester, _next);
    if (command.operation == DocsLiveSourceControlOperation.close) return;
    if (command.operation != DocsLiveSourceControlOperation.abort) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_FAILURE_ABORT_REQUIRED');
    }
    _abort(active, cause);
    _phase = 'awaiting-release';
    await _io(tester, () async {
      await _send('aborted', _snapshot(active));
      return true;
    });
    await _release(tester, active);
  }

  Future<void> confirmNormalUnmount(WidgetTester tester) async {
    final active = _active;
    if (active == null) return;
    active.endpoint.requireOwnersUnmounted();
    active.retired = true;
    await _io(tester, () async {
      await _send('case-closed', _snapshot(active));
      return true;
    });
    _active = null;
    _cursor++;
    if (!_closed) {
      _phase = _queuedStart == null ? 'awaiting-start' : 'start-received';
    }
  }

  Future<void> finishAfterCleanup(
    WidgetTester tester,
    Map<String, Object?> producerEOF,
  ) async {
    if (!_closeRequested && _terminalCause == null) {
      invalidate(StateError('DOCS_LIVE_NATIVE_ROOT_CLOSE_REQUIRED'));
    }
    _closeCapabilities(
      _terminalCause ?? StateError('Root closed after the producer cleanup.'),
    );
    _phase = 'closed';
    if (!_socketEnded) {
      await _io(tester, () async {
        await _send('closed', {
          'producerEOF': producerEOF,
          'controlHistory': history(),
        });
        return true;
      });
    }
  }

  void _abort(_NativeSlot value, Object cause) {
    if (value.accepted != null || value.aborted) return;
    try {
      value.enrollment.abort(binding: value.binding, cause: cause);
      value.aborted = true;
    } on Object catch (error) {
      value.errors.add('Actual pending abort failed: $error');
    } finally {
      value.endpoint.revoke();
    }
  }

  void _closeCapabilities(Object cause) {
    if (_closed) return;
    _closed = true;
    _closedAt = DateTime.now().toUtc();
    _controller.close();
    _deadline.cancel();
    for (final value in _slots.values) {
      value.caseRetired = true;
      if (viewportFrameSpec != null) value.endpoint.retireViewportFrame();
      if (value.started && !value.retired && value.accepted == null) {
        _abort(value, cause);
      }
    }
  }

  void invalidate(Object cause) {
    _terminalCause ??= cause;
    _errors.add('$cause');
    _closeCapabilities(cause);
    final waiter = _waiter;
    _waiter = null;
    if (waiter != null && !waiter.isCompleted) waiter.completeError(cause);
    final originWaiter = _originWaiter;
    _originWaiter = null;
    if (originWaiter != null && !originWaiter.isCompleted) {
      originWaiter.completeError(cause);
    }
    final caseWaiter = _caseWaiter;
    _caseWaiter = null;
    if (caseWaiter != null && !caseWaiter.isCompleted) {
      caseWaiter.completeError(cause);
    }
  }

  _NativeSlot _requireActive() {
    final failure = _terminalCause;
    if (failure != null) {
      Error.throwWithStackTrace(failure, StackTrace.current);
    }
    final active = _active;
    if (active == null) {
      throw StateError('DOCS_LIVE_NATIVE_ROOT_ACTIVE_REQUIRED');
    }
    return active;
  }

  Map<String, Object?> _snapshot(_NativeSlot value) {
    Map<String, Object?>? history;
    try {
      history = value.enrollment.historyFor(value.binding).toJson();
    } on Object catch (error) {
      value.historyFailure ??= '$error';
    }
    return {
      'sourceLiteral': value.endpoint.retainedSourceLiteral,
      'contextAudit': value.endpoint.retainedContextPacket?.audit.toJson(),
      'localHistory': history,
      'historyFailure': value.historyFailure,
      'proposalFailure': value.endpoint.retainedProposalFailure?.toString(),
      'contextFailure': value.endpoint.retainedContextFailure?.toString(),
      'abortFailure': value.endpoint.retainedAbortFailure?.toString(),
      'coreAbortObserved': value.aborted,
      'actorErrors': List<String>.of(value.errors),
      'normalOwnersRetired': value.retired,
      if (profile != _NativeRootProfile.live) ...{
        'originQueryAttempted': value.originQueryAttempted,
        'originProjectionLiteral': value.originProjectionLiteral,
        for (final gate in _kOriginUnproved.entries)
          if (gate.key != 'sourceAuthenticated' && gate.key != 'pairEligible')
            gate.key: gate.value,
      },
      if (profile == _NativeRootProfile.authoredCase)
        'authoredCase': {
          'queryAttempted': value.caseQueryAttempted,
          'projectionLiteral': value.caseProjectionLiteral,
          'currentnessChecks': value.caseGuardCount,
          'retired': value.caseRetired,
          ..._kOriginUnproved,
        },
      if (selectedRootRaster && !value.logicalSurfaceAttempted)
        'selectedRootRaster': {
          'attempted': value.rasterAttempted,
          'completed': value.rasterCompleted,
          'capture': value.endpoint.retainedSelectedRootRaster,
          ..._kOriginUnproved,
        },
      if (value.logicalSurfaceAttempted)
        'selectedLogicalSurface': {
          'attempted': true,
          'completed': value.rasterCompleted,
          'capture': value.endpoint.retainedSelectedRootRaster,
          ..._kOriginUnproved,
        },
      if (viewportFrameSpec != null)
        'viewportFrame': {
          'attempted': value.frameAttempted,
          'completed': value.frameCompleted,
          'capture': value.endpoint.retainedViewportFrame,
          ..._kOriginUnproved,
        },
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }

  Map<String, Object?> history() => {
    'namespace': DocsLiveSourceControlCommand.namespace,
    'runId': configuration.runId,
    'phase': _phase,
    'closeRequested': _closeRequested,
    'terminalError': _terminalCause?.toString(),
    'errors': List<String>.of(_errors),
    'originalSupportedOrdinals': _ordinals,
    'visited': {
      for (final value in _slots.values)
        if (value.started) value.binding.key: _snapshot(value),
    },
    'sourceAuthenticated': false,
    'pairEligible': false,
  };

  Future<void> dispose(WidgetTester tester, Object? cause) async {
    if (_disposed) return;
    if (cause != null) invalidate(cause);
    _closeCapabilities(cause ?? StateError('Native Root actor disposed.'));
    _disposed = true;
    socket.destroy();
    await _io(tester, () async {
      await _subscription.cancel().timeout(
        configuration.cleanupRemaining(closedAt: _closedAt),
      );
      return true;
    });
  }
}

final class _NativeSlot {
  _NativeSlot(this.ordinal, this.binding, this.endpoint);
  final int ordinal;
  final DocsSharedVariantRowCase binding;
  final NativeDocsVariantRowLiveReadDelegate endpoint;
  late final DocsLiveSourceEnrollment enrollment;
  DocsLiveSourcePendingClaim? claim;
  DocsLiveSourceAcceptedRead? accepted;
  final errors = <String>[];
  String? historyFailure;
  bool started = false;
  bool aborted = false;
  bool retired = false;
  bool failureReported = false;
  bool originQueryAttempted = false;
  String? originProjectionLiteral;
  DocsAuthoredVariantRowCase? authoredCase;
  DocsLiveSourceAcceptedSourceBinding? caseSource;
  DocsAuthoredCaseProjection? caseProjection;
  String? caseProjectionLiteral;
  bool caseQueryAttempted = false;
  bool caseRetired = false;
  int caseGuardCount = 0;
  bool rasterAttempted = false;
  bool rasterCompleted = false;
  bool logicalSurfaceAttempted = false;
  bool frameAttempted = false;
  bool frameCompleted = false;
}

bool _sha(Object? value, int length) =>
    value is String && RegExp('^[0-9a-f]{$length}\$').hasMatch(value);

const _kConfigurationKeys = {
  'schemaVersion',
  'namespace',
  'runId',
  'socketPath',
  'deadlineUnixMilliseconds',
  'cleanupMilliseconds',
  'sourceHead',
  'sourceTree',
  'manifestSha256',
  'bodyBookSha256',
  'profile',
};

const _kOriginUnproved = <String, Object?>{
  'sourceAuthenticated': false,
  'sharedCaseAuthenticated': false,
  'sharedFrameProved': false,
  'constraintCorrespondenceProved': false,
  'textScaleEquivalenceProved': false,
  'cropCorrespondenceProved': false,
  'wholePaintExtentProved': false,
  'pairEligible': false,
};

/// The original-role profile pins the full manifest and the full 90-case input.
/// It never names a body book or changes the ordinary scene context.
final class NativeDocsOriginalRoleRootConfiguration {
  NativeDocsOriginalRoleRootConfiguration._(
    this.file,
    this.sha256,
    this._mode,
    this.runId,
    this.socketPath,
    this.deadline,
    this.cleanupDuration,
    this.sourceHead,
    this.sourceTree,
    this.manifestSha256,
    this.roleCasesSha256,
    this.originalRoleAuthoredCaseBookSha256,
  );

  factory NativeDocsOriginalRoleRootConfiguration.read({
    required String path,
    required String sha256,
  }) {
    if (!p.isAbsolute(path) || !_sha(sha256, 64)) {
      throw const FormatException('Pinned original-role Root config required.');
    }
    final file = File(path);
    if (FileSystemEntity.typeSync(path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException('Original-role Root config must be regular.');
    }
    final before = file.statSync();
    final bytes = file.readAsBytesSync();
    final after = file.statSync();
    final value = jsonDecode(utf8.decode(bytes));
    const keys = {
      'schemaVersion',
      'namespace',
      'profile',
      'runId',
      'socketPath',
      'deadlineUnixMilliseconds',
      'cleanupMilliseconds',
      'sourceHead',
      'sourceTree',
      'manifestSha256',
      'roleCasesSha256',
      'sceneFrameContext',
    };
    final hasAuthoredPin =
        value is Map<String, Object?> &&
        value.containsKey('originalRoleAuthoredCaseBookSha256');
    if (before.size != after.size ||
        before.mode != after.mode ||
        before.modified != after.modified ||
        docsSurfaceBytesSha256(bytes) != sha256 ||
        value is! Map<String, Object?> ||
        value.length != keys.length + (hasAuthoredPin ? 1 : 0) ||
        !keys.every(value.containsKey) ||
        (hasAuthoredPin &&
            !_sha(value['originalRoleAuthoredCaseBookSha256'], 64)) ||
        value['schemaVersion'] is! int ||
        value['schemaVersion'] != 2 ||
        value['namespace'] != DocsOriginalRoleSourceOriginCommand.namespace ||
        value['profile'] != _kOriginalRoleProfile ||
        value['runId'] is! String ||
        (value['runId']! as String).isEmpty ||
        value['socketPath'] is! String ||
        !p.isAbsolute(value['socketPath']! as String) ||
        value['deadlineUnixMilliseconds'] is! int ||
        (value['deadlineUnixMilliseconds']! as int) <= 0 ||
        value['cleanupMilliseconds'] is! int ||
        (value['cleanupMilliseconds']! as int) <= 0 ||
        !_sha(value['sourceHead'], 40) ||
        !_sha(value['sourceTree'], 40) ||
        !_sha(value['manifestSha256'], 64) ||
        !_sha(value['roleCasesSha256'], 64) ||
        docsSurfaceJsonSha256(value['sceneFrameContext']) !=
            docsSurfaceJsonSha256(
              DocsSceneFrameContextProfile.originalNormalSixSceneV1.toJson(),
            )) {
      throw const FormatException('Closed original-role Root config changed.');
    }
    return NativeDocsOriginalRoleRootConfiguration._(
        file,
        sha256,
        after.mode,
        value['runId']! as String,
        value['socketPath']! as String,
        DateTime.fromMillisecondsSinceEpoch(
          value['deadlineUnixMilliseconds']! as int,
          isUtc: true,
        ),
        Duration(milliseconds: value['cleanupMilliseconds']! as int),
        value['sourceHead']! as String,
        value['sourceTree']! as String,
        value['manifestSha256']! as String,
        value['roleCasesSha256']! as String,
        value['originalRoleAuthoredCaseBookSha256'] as String?,
      )
      ..requireCurrent()
      ..remaining();
  }

  final File file;
  final String sha256;
  final int _mode;
  final String runId;
  final String socketPath;
  final DateTime deadline;
  final Duration cleanupDuration;
  final String sourceHead;
  final String sourceTree;
  final String manifestSha256;
  final String roleCasesSha256;
  final String? originalRoleAuthoredCaseBookSha256;

  void requireCurrent() {
    if (FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file ||
        file.statSync().mode != _mode ||
        docsSurfaceBytesSha256(file.readAsBytesSync()) != sha256) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_CONFIGURATION_CHANGED');
    }
  }

  void requireInputs({
    required String head,
    required String tree,
    required String manifest,
    required String cases,
  }) {
    requireCurrent();
    if (head != sourceHead ||
        tree != sourceTree ||
        manifest != manifestSha256 ||
        cases != roleCasesSha256) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_ORIGINAL_INPUTS_CHANGED');
    }
  }

  Duration remaining() {
    final result = deadline.difference(DateTime.now().toUtc());
    if (result <= Duration.zero) {
      throw TimeoutException('Original-role deadline.');
    }
    return result;
  }

  Duration cleanupRemaining(DateTime closedAt) {
    final global = deadline.add(cleanupDuration);
    final local = closedAt.add(cleanupDuration);
    final result = (global.isBefore(local) ? global : local).difference(
      DateTime.now().toUtc(),
    );
    if (result <= Duration.zero) {
      throw TimeoutException('Original-role cleanup deadline.');
    }
    return result;
  }
}

/// The original-role lane of the canonical Native socket actor. Trusted setup
/// supplies compiled frame lifecycles. Received messages carry commands only.
/// The producer gets this port and no acceptance controller or socket handle.
final class NativeDocsOriginalRoleCapturePort {
  NativeDocsOriginalRoleCapturePort._(this._actor);
  final _NativeOriginalRoleActor _actor;

  static Future<NativeDocsOriginalRoleCapturePort> connect({
    required NativeDocsOriginalRoleRootConfiguration configuration,
    required DocsOriginalButtonRoleRegistry registry,
    required List<NativeDocsOriginalRoleLifecycle> lifecycles,
    NativeDocsOriginalRoleAuthoredCaseInput? authoredCaseInput,
  }) async {
    if (!Platform.isMacOS) {
      throw UnsupportedError('Canonical Native role custody requires macOS.');
    }
    configuration.requireCurrent();
    if (configuration.originalRoleAuthoredCaseBookSha256 !=
        authoredCaseInput?.sha256) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_INPUT_PAIR_REQUIRED');
    }
    authoredCaseInput?.requireCurrent();
    final selected = List<NativeDocsOriginalRoleLifecycle>.unmodifiable(
      lifecycles,
    );
    if (registry.cases.length != 90 ||
        selected.length != 90 ||
        registry.supportedCases.length != 140) {
      throw const FormatException(
        'Whole original 90-group/140-role input required.',
      );
    }
    for (final (slot, lifecycle) in selected.indexed) {
      lifecycle.requireUnstarted();
      final input = authoredCaseInput;
      if (input != null) {
        final group = input.book.forGroup(
          DocsOriginalRoleSourceOriginGroup.fromCase(
            lifecycle.roleCase,
            slot: slot,
          ),
        );
        lifecycle.originalRoleDeclarations.forEach(group.forBinding);
      }
      final expected = registry.bindingsForCase(registry.cases[slot]);
      if (!identical(lifecycle.roleCase, registry.cases[slot]) ||
          lifecycle.originalRoleDeclarations.length != expected.length ||
          expected.indexed.any(
            (row) =>
                !identical(lifecycle.originalRoleDeclarations[row.$1], row.$2),
          )) {
        throw StateError('DOCS_ORIGINAL_ROLE_TRUSTED_SETUP_REQUIRED');
      }
    }
    final socket = await Socket.connect(
      InternetAddress(configuration.socketPath, type: InternetAddressType.unix),
      0,
      timeout: configuration.remaining(),
    );
    _NativeOriginalRoleActor? actor;
    try {
      actor = _NativeOriginalRoleActor(
        configuration,
        registry,
        selected,
        socket,
        authoredCaseInput,
      );
      await actor.open();
      return NativeDocsOriginalRoleCapturePort._(actor);
    } on Object catch (error) {
      actor?.invalidate(error);
      for (final lifecycle in selected) {
        lifecycle.revoke();
      }
      socket.destroy();
      rethrow;
    }
  }

  Future<NativeDocsOriginalRoleLifecycle> startGroup(
    WidgetTester tester, {
    required int slot,
  }) => _actor.startGroup(tester, slot);

  void prepareGroup({
    required void Function(
      DocsOriginalButtonRoleDeclaration declaration,
      String sourceLiteral,
    )
    publishRawSource,
  }) => _actor.prepareGroup(publishRawSource);

  Future<void> awaitRootDecisionAndRelease(WidgetTester tester) =>
      _actor.awaitRootDecisionAndRelease(tester);
  Future<void> confirmNormalUnmount(WidgetTester tester) =>
      _actor.confirmNormalUnmount(tester);
  Future<void> reportFailure(WidgetTester tester, Object cause) =>
      _actor.reportFailure(tester, cause);
  Future<void> finishAfterCleanup(
    WidgetTester tester, {
    required Map<String, Object?> producerEOF,
  }) => _actor.finishAfterCleanup(tester, producerEOF);
  Future<void> dispose(WidgetTester tester, {Object? cause}) =>
      _actor.dispose(tester, cause);
  Map<String, Object?> history() => _actor.history();

  /// Separate historical data; source-v2 replies and history retain their ABI.
  Map<String, Object?>? authoredCaseHistory() => _actor.authoredCaseHistory();
}

final class _NativeOriginalRoleActor {
  _NativeOriginalRoleActor(
    this.configuration,
    this.registry,
    List<NativeDocsOriginalRoleLifecycle> lifecycles,
    this.socket,
    this.authoredCaseInput,
  ) : slots = [
        for (final (slot, lifecycle) in lifecycles.indexed)
          _NativeOriginalRoleSlot(
            DocsOriginalRoleSourceOriginGroup.fromCase(
              lifecycle.roleCase,
              slot: slot,
            ),
            lifecycle,
          ),
      ] {
    final input = authoredCaseInput;
    input?.requireCurrent();
    if (input != null) {
      if (input.book.groups.length != slots.length ||
          input.book.groups.fold<int>(
                0,
                (count, group) => count + group.roles.length,
              ) !=
              registry.supportedCases.length) {
        throw const FormatException('Whole authored-role book required.');
      }
      for (final slot in slots) {
        slot.authoredGroup = input.book.forGroup(slot.group);
      }
    }
    _controller = DocsLiveSourceRunController(
      registry: registry,
      runId: configuration.runId,
      registrations: [
        for (final slot in slots)
          DocsLiveSourceEndpointRegistration(
            endpoint: slot.lifecycle,
            ownedChannel: socket,
          ),
      ],
    );
    for (final slot in slots) {
      slot.enrollment = _controller.enrollmentFor(
        endpoint: slot.lifecycle,
        ownedChannel: socket,
      );
      slot.lifecycle.attachOriginalRoleEnrollment(slot.enrollment);
    }
    _deadline = Timer(
      configuration.remaining(),
      () =>
          invalidate(TimeoutException('Original-role Root deadline elapsed.')),
    );
    _subscription = socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          _handleReceive,
          onError: (Object error, StackTrace stack) => invalidate(error),
          onDone: () {
            _socketEnded = true;
            if (!_disposed) {
              invalidate(StateError('DOCS_ORIGINAL_ROLE_ROOT_EOF'));
            }
          },
        );
  }

  final NativeDocsOriginalRoleRootConfiguration configuration;
  final DocsOriginalButtonRoleRegistry registry;
  final List<_NativeOriginalRoleSlot> slots;
  final Socket socket;
  final NativeDocsOriginalRoleAuthoredCaseInput? authoredCaseInput;
  late final DocsLiveSourceRunController _controller;
  late final Timer _deadline;
  late final StreamSubscription<String> _subscription;
  final _commands = Queue<_NativeOriginalRoleActorCommand>();
  Completer<_NativeOriginalRoleActorCommand>? _waiter;
  _NativeOriginalRoleSlot? _active;
  int _cursor = 0;
  String _phase = 'awaiting-open';
  bool _closed = false;
  bool _socketEnded = false;
  bool _disposed = false;
  late final DateTime _closedAt;
  Object? _failure;
  final _errors = <String>[];

  void _handleReceive(String literal) {
    if (_disposed || _failure != null) return;
    try {
      if (utf8.encode(literal).length > _kOriginalRoleMaximumWireBytes) {
        throw StateError('DOCS_ORIGINAL_ROLE_ROOT_FRAME_LIMIT');
      }
      final command = _NativeOriginalRoleActorCommand.fromLiteral(literal);
      if (command.runId != configuration.runId) {
        throw StateError('DOCS_ORIGINAL_ROLE_FOREIGN_RUN');
      }
      final operation = command.operation;
      if (command.isAuthoredCase) {
        final active = _active;
        if (authoredCaseInput == null ||
            _closed ||
            active == null ||
            command.originalKey != active.group.originalKey ||
            command.slot != active.group.slot ||
            _phase != 'awaiting-current' ||
            !active.complete ||
            !active.originAttempted ||
            (operation == 'query-authored-case'
                ? active.authoredQueryAttempted
                : !active.authoredQueryCompleted)) {
          throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_COMMAND_ORDER');
        }
        if (operation == 'query-authored-case') {
          active.authoredQueryAttempted = true;
        }
      } else if (operation == 'close') {
        if (_phase == 'awaiting-open' || _closed) {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_COMMAND_ORDER');
        }
        _revokeAll();
      } else if (_closed) {
        throw StateError('DOCS_ORIGINAL_ROLE_ROOT_CLOSED');
      } else if (operation == 'open') {
        if (_phase != 'awaiting-open') {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_COMMAND_ORDER');
        }
      } else if (operation == 'start-group') {
        if (_phase != 'awaiting-start' ||
            _active != null ||
            _cursor >= slots.length ||
            command.slot != _cursor ||
            command.originalKey != slots[_cursor].group.originalKey) {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_GROUP_ORDER');
        }
      } else {
        final active = _active;
        if (active == null ||
            command.slot != active.group.slot ||
            command.originalKey != active.group.originalKey) {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_FOREIGN_GROUP');
        }
        final allowed = switch (_phase) {
          'awaiting-decision' => {'accept-group', 'abort-group'},
          'awaiting-origin' => {'query-origin', 'abort-group'},
          'awaiting-current' => {
            'require-current',
            'finish-group',
            'abort-group',
          },
          _ => <String>{},
        };
        if (!allowed.contains(operation) ||
            (operation == 'finish-group' && active.currentGuards == 0)) {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_COMMAND_ORDER');
        }
        if (operation == 'finish-group' &&
            authoredCaseInput != null &&
            (!active.authoredQueryCompleted ||
                active.authoredCurrentGuards == 0)) {
          throw StateError(
            'DOCS_ORIGINAL_ROLE_AUTHORED_QUERY_AND_CURRENT_REQUIRED',
          );
        }
      }
      // Reserve a received phase before another socket frame can arrive.
      _phase = '$operation-received';
      final waiter = _waiter;
      if (waiter == null) {
        if (_commands.isNotEmpty) {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_PIPELINED_COMMAND');
        }
        _commands.add(command);
      } else {
        _waiter = null;
        waiter.complete(command);
      }
    } on Object catch (error) {
      invalidate(error);
    }
  }

  Future<_NativeOriginalRoleActorCommand> _next() {
    final failure = _failure;
    if (failure != null) return Future.error(failure);
    if (_commands.isNotEmpty) return Future.value(_commands.removeFirst());
    if (_waiter != null) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_CONCURRENT_WAIT');
    }
    final waiter = _waiter = Completer<_NativeOriginalRoleActorCommand>();
    return waiter.future.timeout(configuration.remaining());
  }

  Future<T> _io<T>(WidgetTester tester, Future<T> Function() operation) async {
    final result = await tester.runAsync(operation);
    if (result == null) {
      final Object? error = tester.takeException();
      if (error != null) Error.throwWithStackTrace(error, StackTrace.current);
      throw StateError('Original-role Root IO did not complete.');
    }
    return result;
  }

  Future<void> _send(
    String event,
    Map<String, Object?> payload, {
    _NativeOriginalRoleSlot? group,
    String namespace = DocsOriginalRoleSourceOriginCommand.namespace,
  }) async {
    if (_socketEnded || _disposed) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_CHANNEL_CLOSED');
    }
    final literal = jsonEncode({
      'namespace': namespace,
      'event': event,
      'runId': configuration.runId,
      'originalKey': (group ?? _active)?.group.originalKey,
      'slot': (group ?? _active)?.group.slot,
      'payload': payload,
    });
    if (utf8.encode(literal).length > _kOriginalRoleMaximumWireBytes) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_FRAME_LIMIT');
    }
    socket.writeln(literal);
    await socket.flush().timeout(
      _closed
          ? configuration.cleanupRemaining(_closedAt)
          : configuration.remaining(),
    );
  }

  Future<void> open() async {
    final command = await _next();
    if (_closed || command.operation != 'open') {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_OPEN_REQUIRED');
    }
    _phase = 'awaiting-start';
    await _send('opened', {
      'schemaVersion': 2,
      'profile': _kOriginalRoleProfile,
      'sourceHead': configuration.sourceHead,
      'sourceTree': configuration.sourceTree,
      'manifestSha256': configuration.manifestSha256,
      'roleCasesSha256': configuration.roleCasesSha256,
      'groups': [for (final slot in slots) slot.group.toJson()],
      ..._kOriginUnproved,
    });
  }

  Future<NativeDocsOriginalRoleLifecycle> startGroup(
    WidgetTester tester,
    int ordinal,
  ) async {
    final command = await _io(tester, _next);
    if (_closed ||
        _active != null ||
        command.operation != 'start-group' ||
        ordinal != _cursor ||
        command.slot != ordinal ||
        ordinal >= slots.length) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_START_REQUIRED');
    }
    configuration.requireCurrent();
    try {
      authoredCaseInput?.requireCurrent();
    } on Object catch (error) {
      invalidate(error);
      rethrow;
    }
    final selected = slots[ordinal];
    if (selected.started || command.originalKey != selected.group.originalKey) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_GROUP_ALREADY_ATTEMPTED');
    }
    selected.started = true;
    _active = selected;
    _phase = 'rendering';
    return selected.lifecycle;
  }

  _NativeOriginalRoleSlot get _current =>
      _active ?? (throw StateError('DOCS_ORIGINAL_ROLE_ROOT_ACTIVE_REQUIRED'));

  void prepareGroup(
    void Function(DocsOriginalButtonRoleDeclaration, String) publish,
  ) {
    final active = _current;
    if (_closed || _phase != 'rendering' || active.proposalAttempted) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_PENDING_NOT_AVAILABLE');
    }
    active.proposalAttempted = true;
    try {
      authoredCaseInput?.requireCurrent();
      for (final declaration in active.lifecycle.originalRoleDeclarations) {
        active.claims[declaration] = active.lifecycle.prepareOriginalRoleClaim(
          declaration: declaration,
          publishRawSource: (literal) {
            active.literals[declaration] = literal;
            publish(declaration, literal);
          },
        );
      }
    } on Object catch (error) {
      active.failure = error;
      invalidate(error);
      rethrow;
    }
  }

  void _requireCurrent(_NativeOriginalRoleSlot active) {
    configuration.requireCurrent();
    authoredCaseInput?.requireCurrent();
    if (_closed ||
        !identical(_active, active) ||
        active.sources.length !=
            active.lifecycle.originalRoleDeclarations.length) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_COMPLETE_ACCEPTANCE_REQUIRED');
    }
    for (final declaration in active.lifecycle.originalRoleDeclarations) {
      active.sources[declaration]!.requireCurrent();
      active.lifecycle.requireOriginalRoleCurrent(declaration);
    }
    if (_closed || !identical(_active, active)) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_RETIRED_DURING_GUARD');
    }
  }

  Future<void> awaitRootDecisionAndRelease(WidgetTester tester) async {
    final active = _current;
    if (_closed ||
        _phase != 'rendering' ||
        active.claims.length !=
            active.lifecycle.originalRoleDeclarations.length) {
      throw StateError('DOCS_ORIGINAL_ROLE_ROOT_PENDING_REQUIRED');
    }
    _phase = 'awaiting-decision';
    await _io(tester, () async {
      await _sendSources('pending', active);
      return true;
    });
    final decision = await _io(tester, _next);
    if (decision.operation != 'accept-group') {
      final error = StateError('DOCS_ORIGINAL_ROLE_ROOT_GROUP_ABORTED');
      active.failure = error;
      invalidate(error);
      throw error;
    }
    try {
      configuration.requireCurrent();
      for (final declaration in active.lifecycle.originalRoleDeclarations) {
        final accepted = _controller.accept(
          claim: active.claims[declaration]!,
          endpoint: active.lifecycle,
          ownedChannel: socket,
        );
        active.accepted[declaration] = accepted;
        active.sources[declaration] = _controller.bindAcceptedSource(accepted);
      }
      _requireCurrent(active);
      active.complete = true;
      _phase = 'awaiting-origin';
      await _io(tester, () async {
        await _sendSources('accepted', active);
        return true;
      });
      while (true) {
        final command = await _io(tester, _next);
        final operation = command.operation;
        if (command.isAuthoredCase) {
          await _authoredCaseOperation(tester, active, command);
          continue;
        }
        if (operation == 'finish-group') {
          _requireCurrent(active);
          active.lifecycle.revoke();
          active.finishing = true;
          _phase = 'awaiting-unmount';
          await _io(tester, () async {
            await _sendSources('finish-ready', active);
            return true;
          });
          return;
        }
        if (operation != 'query-origin' && operation != 'require-current') {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_GROUP_ABORTED');
        }
        if (operation == 'query-origin' && active.originAttempted) {
          throw StateError('DOCS_ORIGINAL_ROLE_ROOT_ORIGIN_ALREADY_ATTEMPTED');
        }
        _requireCurrent(active);
        final projection = _projection(active);
        final literal = active.projectionLiteral = jsonEncode(projection);
        _requireCurrent(active);
        if (operation == 'query-origin') {
          active.originAttempted = true;
        } else {
          active.currentGuards++;
        }
        _phase = 'awaiting-current';
        await _io(tester, () async {
          await _send(
            operation == 'query-origin' ? 'origin-projection' : 'current',
            {
              'projectionLiteral': literal,
              ..._kOriginUnproved,
            },
          );
          return true;
        });
      }
    } on Object catch (error) {
      active
        ..failure = error
        ..complete = false;
      invalidate(error);
      rethrow;
    }
  }

  void _requireAuthoredBarrier(
    _NativeOriginalRoleSlot active,
    String expectedPhase,
  ) {
    final input = authoredCaseInput;
    final group = active.authoredGroup;
    if (_closed ||
        _failure != null ||
        !identical(_active, active) ||
        _phase != expectedPhase ||
        active.finishing ||
        active.retired ||
        input == null ||
        group == null ||
        !identical(group.original.originalCase, active.lifecycle.roleCase) ||
        configuration.originalRoleAuthoredCaseBookSha256 != input.sha256 ||
        !identical(
          _controller.enrollmentFor(
            endpoint: active.lifecycle,
            ownedChannel: socket,
          ),
          active.enrollment,
        ) ||
        active.accepted.length !=
            active.lifecycle.originalRoleDeclarations.length ||
        active.sources.length !=
            active.lifecycle.originalRoleDeclarations.length ||
        active.lifecycle.normalFactoryCalls != 1) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_RETIRED_DURING_GUARD');
    }
    for (final (index, declaration)
        in active.lifecycle.originalRoleDeclarations.indexed) {
      final source = active.sources[declaration];
      final accepted = active.accepted[declaration];
      final role = group.roles[index];
      if (source == null ||
          accepted == null ||
          !identical(source.originalCase, declaration) ||
          !identical(source.originalRequest, declaration.request) ||
          !identical(source.sourceRecord, accepted.sourceRecord) ||
          source.sourceLiteral != accepted.sourceLiteral ||
          !identical(declaration.roleCase, active.group.originalCase) ||
          !identical(
            declaration.recipe,
            active.group.originalCase.roles[index],
          ) ||
          role.sourceRole != declaration.sourceRole ||
          role.requestSha256 != active.group.roles[index].requestSha256 ||
          role.declarationSha256 !=
              active.group.roles[index].declarationSha256) {
        throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_FOREIGN_ACCEPTED_SOURCE');
      }
    }
  }

  DocsOriginalRoleAuthoredCaseProjectionGroup _authoredGroupSnapshot(
    _NativeOriginalRoleSlot active, {
    String? failure,
  }) {
    final group = active.authoredGroup!;
    return DocsOriginalRoleAuthoredCaseProjectionGroup(
      group: group,
      runId: configuration.runId,
      platform: 'flutter',
      roles: [
        for (final (index, declaration)
            in active.lifecycle.originalRoleDeclarations.indexed)
          active.authoredResults[declaration] ??
              DocsOriginalRoleAuthoredCaseResult(
                authoredCase: group.roles[index],
                status: 'not-attempted',
              ),
      ],
      failure: failure,
    );
  }

  String _queryAuthoredCase(_NativeOriginalRoleSlot active) {
    final group = active.authoredGroup!;
    _requireCurrent(active);
    _requireAuthoredBarrier(active, 'query-authored-case-received');
    for (final (index, declaration)
        in active.lifecycle.originalRoleDeclarations.indexed) {
      active.authoredActiveRole = index;
      final source = active.sources[declaration]!..requireCurrent();
      final authored = group.forBinding(declaration);
      final facts = active.lifecycle.readOriginalRoleAuthoredButtonDeclaration(
        declaration,
      );
      final projection = DocsOriginalRoleAuthoredCaseProjection(
        authoredCase: authored,
        runId: configuration.runId,
        platform: 'flutter',
        sourceSha256: docsSurfaceJsonSha256(source.sourceRecord.toJson()),
        actualSemanticDeclaration: facts,
        normalSceneFactoryCalls: active.lifecycle.normalFactoryCalls,
      );
      // Retain a constructed role before any later currentness barrier fails.
      active.authoredResults[declaration] = DocsOriginalRoleAuthoredCaseResult(
        authoredCase: authored,
        status: 'completed',
        projection: projection,
      );
      source.requireCurrent();
      _requireAuthoredBarrier(active, 'query-authored-case-received');
    }
    final projection = active.authoredProjection = _authoredGroupSnapshot(
      active,
    );
    final literal = active.authoredCaseLiteral = jsonEncode(
      projection.toJson(),
    );
    _requireCurrent(active);
    _requireAuthoredBarrier(active, 'query-authored-case-received');
    return literal;
  }

  String _authoredCaseCurrent(_NativeOriginalRoleSlot active) {
    final group = active.authoredGroup!;
    final projection = active.authoredProjection;
    final queryLiteral = active.authoredQueryLiteral;
    if (!active.authoredQueryCompleted ||
        projection == null ||
        queryLiteral == null) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_QUERY_REQUIRED');
    }
    _requireCurrent(active);
    _requireAuthoredBarrier(active, 'require-case-current-received');
    for (final declaration in active.lifecycle.originalRoleDeclarations) {
      final source = active.sources[declaration]!..requireCurrent();
      group
          .forBinding(declaration)
          .requireSemanticFacts(
            active.lifecycle.readOriginalRoleAuthoredButtonDeclaration(
              declaration,
            ),
          );
      source.requireCurrent();
      _requireAuthoredBarrier(active, 'require-case-current-received');
    }
    final literal = jsonEncode(projection.toJson());
    _requireCurrent(active);
    _requireAuthoredBarrier(active, 'require-case-current-received');
    if (literal != queryLiteral ||
        !identical(active.authoredProjection, projection)) {
      throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_QUERY_SNAPSHOT_CHANGED');
    }
    return literal;
  }

  Future<void> _authoredCaseOperation(
    WidgetTester tester,
    _NativeOriginalRoleSlot active,
    _NativeOriginalRoleActorCommand command,
  ) async {
    final query = command.operation == 'query-authored-case';
    try {
      final literal = query
          ? _queryAuthoredCase(active)
          : _authoredCaseCurrent(active);
      await _io(tester, () async {
        // runAsync is another await frontier before actual socket publication.
        _requireCurrent(active);
        _requireAuthoredBarrier(active, '${command.operation}-received');
        if (query) {
          active
            ..authoredQueryLiteral = literal
            ..authoredQueryCompleted = true;
        } else {
          active.authoredCurrentGuards++;
        }
        _phase = 'awaiting-current';
        await _send(
          query ? 'authored-case-projection' : 'authored-case-current',
          {
            'authoredCaseLiteral': literal,
            ..._kOriginUnproved,
          },
          group: active,
          namespace: DocsOriginalRoleAuthoredCaseBook.namespace,
        );
        return true;
      });
    } on Object catch (error, stack) {
      active.authoredFailure ??= error;
      if (query) {
        final declarations = active.lifecycle.originalRoleDeclarations;
        final index = active.authoredActiveRole;
        final declaration = declarations[index];
        final prior = active.authoredResults[declaration];
        active.authoredResults[declaration] =
            DocsOriginalRoleAuthoredCaseResult(
              authoredCase: active.authoredGroup!.roles[index],
              status: 'failed',
              projection: prior?.projection,
              failure: error.toString(),
            );
        final literal = active.authoredCaseLiteral = jsonEncode(
          _authoredGroupSnapshot(active, failure: error.toString()).toJson(),
        );
        active.authoredQueryCompleted = false;
        invalidate(error);
        // Frozen role snapshots remain serializable after synchronous revoke.
        // Root stores this exact failure literal before any historical decode.
        if (!_socketEnded && !_disposed) {
          try {
            await _io(tester, () async {
              await _send(
                'authored-case-projection',
                {
                  'authoredCaseLiteral': literal,
                  ..._kOriginUnproved,
                },
                group: active,
                namespace: DocsOriginalRoleAuthoredCaseBook.namespace,
              );
              return true;
            });
          } on Object catch (publicationError) {
            _errors.add(
              'Authored query failure publication: $publicationError',
            );
          }
        }
      }
      // Failed currentness retains the successful query literal unchanged and
      // reaches the existing source-v2 error/normal producer cleanup path.
      invalidate(error);
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// Separate historical data; it cannot reconstruct an actual held session.
  Map<String, Object?>? authoredCaseHistory() {
    final input = authoredCaseInput;
    if (input == null) return null;
    return {
      'schemaVersion': 1,
      'namespace': DocsOriginalRoleAuthoredCaseBook.namespace,
      'profile': DocsOriginalRoleAuthoredCaseBook.profile,
      'runId': configuration.runId,
      'rawBookSha256': input.sha256,
      'semanticBookSha256': input.book.sha256,
      'groups': [
        for (final slot in slots)
          {
            'slot': slot.group.slot,
            'originalKey': slot.group.originalKey,
            'queryAttempted': slot.authoredQueryAttempted,
            'queryCompleted': slot.authoredQueryCompleted,
            'currentGuards': slot.authoredCurrentGuards,
            'authoredCaseLiteral': slot.authoredCaseLiteral,
            'successfulQueryLiteral': slot.authoredQueryLiteral,
            'failure': slot.authoredFailure?.toString(),
          },
      ],
      ..._kOriginUnproved,
    };
  }

  Map<String, Object?> _projection(
    _NativeOriginalRoleSlot active,
  ) => DocsOriginalRoleSourceOriginProjection(
    group: active.group,
    runId: configuration.runId,
    platform: 'flutter',
    roles: [
      for (final (roleSlot, declaration)
          in active.lifecycle.originalRoleDeclarations.indexed)
        DocsOriginalRoleSourceOriginRoleProjection(
          role: active.group.roles[roleSlot],
          sourceSha256: docsSurfaceJsonSha256(
            active.sources[declaration]!.sourceRecord.toJson(),
          ),
          fields: [
            for (final field
                in active.sources[declaration]!.sourceRecord.observation.fields)
              DocsSourceOriginFieldResult(
                field: field.field,
                sourceStatus: switch (field) {
                  DocsObservedField() => 'observed',
                  DocsAbsentField() => 'verifiedAbsent',
                  DocsUnprovedField() => 'unproved',
                },
                dependencies: declaration.request.dependencies[field.field]!,
                rejectionReason: _controller.originAuthenticator
                    .rejectionReason(
                      request: _controller.originAuthenticator.pairRequestFor(
                        declaration.request,
                      ),
                      observation:
                          active.sources[declaration]!.sourceRecord.observation,
                      field: field,
                    ),
              ),
          ],
        ),
    ],
  ).toJson();

  Map<String, Object?> _sources(_NativeOriginalRoleSlot active) => {
    'schemaVersion': 2,
    'kind': DocsOriginalRoleSourceOriginSources.kind,
    'profile': _kOriginalRoleProfile,
    'runId': configuration.runId,
    'slot': active.group.slot,
    'originalKey': active.group.originalKey,
    'platform': 'flutter',
    'roles': [
      for (final (roleSlot, declaration)
          in active.lifecycle.originalRoleDeclarations.indexed)
        _sourceRow(active, declaration, roleSlot),
    ],
    'failure': active.failure?.toString(),
    ..._kOriginUnproved,
  };

  Map<String, Object?> _sourceRow(
    _NativeOriginalRoleSlot active,
    DocsOriginalButtonRoleDeclaration declaration,
    int roleSlot,
  ) {
    final literal =
        active.literals[declaration] ??
        active.lifecycle.originalRoleSourceLiteral(declaration);
    final registered = active.lifecycle.originalRoleOwnerRegistered(
      declaration,
    );
    final history = registered
        ? active.enrollment.historyFor(declaration).toJson()
        : null;
    final accepted = active.accepted.containsKey(declaration);
    final failed =
        !accepted &&
        active.failure != null &&
        (active.claims.containsKey(declaration) ||
            history?['status'] == 'failed' ||
            (registered && literal == null));
    return {
      ...active.group.roles[roleSlot].toJson(),
      'status': accepted
          ? 'accepted'
          : failed
          ? 'failed'
          : active.claims.containsKey(declaration)
          ? 'pending'
          : literal != null
          ? 'completed'
          : registered
          ? 'registered'
          : 'not-attempted',
      'sourceLiteral': literal,
      'history': history,
      'failure': failed ? active.failure.toString() : null,
    };
  }

  Future<void> _sendSources(
    String event,
    _NativeOriginalRoleSlot active,
  ) async {
    final literal = active.sourcesLiteral = jsonEncode(_sources(active));
    if (event == 'pending') {
      configuration.requireCurrent();
      active.lifecycle.originalRoleDeclarations.forEach(
        active.lifecycle.requireOriginalRoleCurrent,
      );
      if (_closed ||
          !identical(_active, active) ||
          active.claims.length != active.group.roles.length) {
        throw StateError('DOCS_ORIGINAL_ROLE_ROOT_PENDING_RETIRED');
      }
    }
    if (active.complete && !active.finishing && !active.retired) {
      _requireCurrent(active);
    }
    await _send(event, {
      'sourcesLiteral': literal,
      'complete': active.complete,
      'normalOwnersRetired': active.retired,
      ..._kOriginUnproved,
    }, group: active);
  }

  Future<void> confirmNormalUnmount(WidgetTester tester) async {
    final active = _current;
    if (!active.finishing || _phase != 'awaiting-unmount') {
      throw StateError(
        'DOCS_ORIGINAL_ROLE_ROOT_FINISH_BEFORE_UNMOUNT_REQUIRED',
      );
    }
    active.lifecycle.requireOwnersUnmounted();
    active.retired = true;
    _active = null;
    _cursor++;
    _phase = 'awaiting-start';
    await _io(tester, () async {
      await _sendSources('group-closed', active);
      return true;
    });
  }

  void _revokeAll() {
    if (_closed) return;
    _closed = true;
    _closedAt = DateTime.now().toUtc();
    _controller.close();
    _deadline.cancel();
    for (final slot in slots) {
      slot.lifecycle.revoke();
    }
  }

  void invalidate(Object cause) {
    _failure ??= cause;
    _errors.add(cause.toString());
    _revokeAll();
    final waiter = _waiter;
    _waiter = null;
    if (waiter != null && !waiter.isCompleted) waiter.completeError(cause);
  }

  Future<void> reportFailure(WidgetTester tester, Object cause) async {
    final active = _active;
    if (active != null) {
      active.failure ??= cause;
      active.complete = false;
    }
    invalidate(cause);
    if (!_socketEnded && active != null) {
      await _io(tester, () async {
        await _sendSources('error', active);
        return true;
      });
    }
  }

  Future<void> finishAfterCleanup(
    WidgetTester tester,
    Map<String, Object?> producerEOF,
  ) async {
    if (_failure == null && !_closed) {
      final command = await _io(tester, _next);
      if (command.operation != 'close' ||
          _cursor != slots.length ||
          _active != null) {
        invalidate(
          StateError('DOCS_ORIGINAL_ROLE_ROOT_COMPLETE_CLOSE_REQUIRED'),
        );
      }
    }
    if (_failure == null && (_cursor != slots.length || _active != null)) {
      invalidate(StateError('DOCS_ORIGINAL_ROLE_ROOT_INCOMPLETE_GROUPS'));
    }
    _revokeAll();
    if (!_socketEnded) {
      await _io(tester, () async {
        await _send('closed', {
          'producerEOF': producerEOF,
          'history': history(),
          ..._kOriginUnproved,
        });
        return true;
      });
    }
    if (_failure != null) {
      Error.throwWithStackTrace(_failure!, StackTrace.current);
    }
  }

  Map<String, Object?> history() => {
    'schemaVersion': 2,
    'profile': _kOriginalRoleProfile,
    'runId': configuration.runId,
    'phase': _phase,
    'closed': _closed,
    'completedGroups': _cursor,
    'failure': _failure?.toString(),
    'errors': List<String>.unmodifiable(_errors),
    'groups': [
      for (final slot in slots)
        {
          'group': slot.group.toJson(),
          'started': slot.started,
          'complete': slot.complete,
          'normalOwnersRetired': slot.retired,
          'sourcesLiteral': slot.sourcesLiteral,
          'projectionLiteral': slot.projectionLiteral,
          'failure': slot.failure?.toString(),
        },
    ],
    ..._kOriginUnproved,
  };

  Future<void> dispose(WidgetTester tester, Object? cause) async {
    if (_disposed) return;
    if (cause != null) invalidate(cause);
    _revokeAll();
    _disposed = true;
    await _io(tester, () async {
      await _subscription.cancel();
      socket.destroy();
      return true;
    });
  }
}

/// Closed selectors on the same owned socket; neither branch grants authority.
final class _NativeOriginalRoleActorCommand {
  _NativeOriginalRoleActorCommand._(
    this.namespace,
    this.operation,
    this.runId,
    this.originalKey,
    this.slot,
  );

  factory _NativeOriginalRoleActorCommand.fromLiteral(String literal) {
    final value = jsonDecode(literal);
    if (value is Map &&
        value['namespace'] == DocsOriginalRoleAuthoredCaseBook.namespace) {
      const keys = {
        'schemaVersion',
        'namespace',
        'operation',
        'runId',
        'originalKey',
        'slot',
      };
      if (value.length != keys.length ||
          !keys.every(value.containsKey) ||
          value['schemaVersion'] is! int ||
          value['schemaVersion'] != 1 ||
          !const {
            'query-authored-case',
            'require-case-current',
          }.contains(value['operation']) ||
          value['runId'] is! String ||
          (value['runId']! as String).trim().isEmpty ||
          value['originalKey'] is! String ||
          (value['originalKey']! as String).trim().isEmpty ||
          value['slot'] is! int ||
          (value['slot']! as int) < 0 ||
          (value['slot']! as int) > 9007199254740991) {
        throw const FormatException(
          'Closed original authored-role command required.',
        );
      }
      return _NativeOriginalRoleActorCommand._(
        DocsOriginalRoleAuthoredCaseBook.namespace,
        value['operation']! as String,
        value['runId']! as String,
        value['originalKey']! as String,
        value['slot']! as int,
      );
    }
    final original = DocsOriginalRoleSourceOriginCommand.fromJson(value);
    return _NativeOriginalRoleActorCommand._(
      DocsOriginalRoleSourceOriginCommand.namespace,
      original.operation.wireName,
      original.runId,
      original.originalKey,
      original.slot,
    );
  }

  final String namespace;
  final String operation;
  final String runId;
  final String? originalKey;
  final int? slot;
  bool get isAuthoredCase =>
      namespace == DocsOriginalRoleAuthoredCaseBook.namespace;
}

final class _NativeOriginalRoleSlot {
  _NativeOriginalRoleSlot(this.group, this.lifecycle);
  final DocsOriginalRoleSourceOriginGroup group;
  final NativeDocsOriginalRoleLifecycle lifecycle;
  DocsOriginalRoleAuthoredCaseGroup? authoredGroup;
  bool authoredQueryAttempted = false;
  bool authoredQueryCompleted = false;
  int authoredCurrentGuards = 0;
  int authoredActiveRole = 0;
  DocsOriginalRoleAuthoredCaseProjectionGroup? authoredProjection;
  String? authoredCaseLiteral;
  String? authoredQueryLiteral;
  Object? authoredFailure;
  final authoredResults =
      Map<
        DocsOriginalButtonRoleDeclaration,
        DocsOriginalRoleAuthoredCaseResult
      >.identity();
  late final DocsLiveSourceEnrollment enrollment;
  final claims =
      Map<
        DocsOriginalButtonRoleDeclaration,
        DocsLiveSourcePendingClaim
      >.identity();
  final accepted =
      Map<
        DocsOriginalButtonRoleDeclaration,
        DocsLiveSourceAcceptedRead
      >.identity();
  final sources =
      Map<
        DocsOriginalButtonRoleDeclaration,
        DocsLiveSourceAcceptedSourceBinding
      >.identity();
  final literals = Map<DocsOriginalButtonRoleDeclaration, String>.identity();
  bool started = false;
  bool proposalAttempted = false;
  bool complete = false;
  bool originAttempted = false;
  bool finishing = false;
  bool retired = false;
  int currentGuards = 0;
  String? sourcesLiteral;
  String? projectionLiteral;
  Object? failure;
}

const _kOriginalRoleProfile = 'original-button-role-groups-v1';
const _kOriginalRoleMaximumWireBytes = 16777216;
