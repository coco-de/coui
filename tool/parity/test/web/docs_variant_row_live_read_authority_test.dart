@TestOn('browser')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:coui_web/coui_web.dart' as coui;
import 'package:coui_web/src/base/surface_refraction_host.dart';
import 'package:docs_core/site_head.dart' show docsContentTheme;
import 'package:jaspr/client.dart';
import 'package:jaspr/dom.dart' show Style;
import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/docs_surface_capture_request.dart';
import '../../src/model/docs_surface_observation.dart';
import '../../src/source/docs_live_source_run.dart';
import '../../src/source/docs_shared_variant_row_case.dart';
import '../../src/web/capture_settling.dart';
import '../../src/web/docs_variant_row_body.dart';
import '../../src/web/docs_variant_row_live_read_authority.dart';
import '../../src/web/docs_variant_row_surface.dart';
import 'fixtures/docs_variant_row_body_controls.dart';

const _kDeadline = Duration(seconds: 5);
const _kEmpty = Component.fragment([]);

// Requires the actual full body book/descriptor and ordinary normal CSS/fonts.
// Each document chooses its original descriptor, never a passing-value input.
// The controller here is an explicit unit controller, not a production bridge.
final class _Mounted {
  _Mounted(this.declaration) {
    registry = DocsSharedVariantRowCaseRegistry(
      book: declaration.book,
      scenesByVariant: {
        for (final value in declaration.book.cases)
          value.originalScene.reference: value.originalScene,
      },
    );
    original = registry.bindingForCase(
      declaration.book.caseFor(declaration.entry),
    );
    delegate = WebDocsVariantRowLiveReadAuthority(binding: original);
    controller = DocsLiveSourceRunController(
      registry: registry,
      runId: 'unit-browser-owned-run',
      registrations: [
        DocsLiveSourceEndpointRegistration(
          endpoint: delegate.endpoint,
          ownedChannel: channel,
        ),
      ],
    );
    enrollment = controller.enrollmentFor(
      endpoint: delegate.endpoint,
      ownedChannel: channel,
    );
    delegate.attachEnrollment(enrollment);
    // Enrollment is fixed before this sole actual normal factory call.
    input = delegate.createNormalInput();
    final normalApp = Component.fragment([
      Style(styles: docsContentTheme().styles),
      coui.CoUIWeb(theme: .coui, child: input.host),
    ]);
    app = StatefulBuilder(
      builder: (context, setter) {
        _setAppState = setter;
        return _visible ? normalApp : _kEmpty;
      },
    );
  }

  final DocsVariantRowBodyFixtureInput declaration;
  final Object channel = Object();
  late final DocsSharedVariantRowCaseRegistry registry;
  late final DocsSharedVariantRowCase original;
  late final WebDocsVariantRowLiveReadAuthority delegate;
  late final DocsLiveSourceRunController controller;
  late final DocsLiveSourceEnrollment enrollment;
  late final WebDocsVariantRowBodyInput input;
  late final Component app;
  late final ClientAppBinding binding;
  late StateSetter _setAppState;
  bool _visible = true;
  bool _readyAttempted = false;
  bool _empty = false;
  late final WebDocsVariantRowSurfaceRead _read;
  Future<void>? _cleanup;

  WebDocsVariantRowSurfaceRead get read => _read;

  Future<void> ready() async {
    if (_readyAttempted) throw StateError('Unit ready cannot recache.');
    _readyAttempted = true;
    declaration.requireCurrent();
    final clock = Stopwatch()..start();
    Duration remaining() {
      final left = _kDeadline - clock.elapsed;
      if (left <= Duration.zero) {
        throw TimeoutException('Normal authority unit readiness timed out.');
      }
      return left;
    }

    await web.document.fonts.ready.toDart.timeout(remaining());
    await _frames().timeout(remaining());
    Object checkpoint;
    while (true) {
      checkpoint = await SurfaceRefractionHost.whenSettled(
        timeout: remaining(),
      ).timeout(remaining());
      await settleFiniteCaptureAnimations(
        timeout: remaining(),
      ).timeout(remaining());
      if (SurfaceRefractionHost.isCurrentSettlement(checkpoint)) break;
    }
    declaration.requireCurrent();
    final body = WebDocsVariantRowBodyWitness.bind(
      input: input,
      hostElement: _element(input.host),
    );
    final surface = delegate.bindOriginalOwner(
      body: body,
      normalHostSettlement: checkpoint,
    );
    expect(enrollment.historyFor(original).toJson()['status'], 'registered');
    final source = _read = surface.read(
      actualPhase: 'actual-normal-Web-source-before-live-unit-proposal',
    );
    // Seal the one actual selected read before any fallible claim operation.
    delegate.retainCompletedRead(source);
    source.requireFor(surface, original.request);
    expect(input.sceneFactoryCalls, 1);
    expect(source.record.observation.fields, hasLength(17));
    expect(source.record.observation.localEvidence.frameId, isNull);
    expect(source.record.observation.localEvidence.sourceProofId, isNull);
    expect(delegate.retainedSourceLiteral, jsonEncode(source.record.toJson()));
  }

  DocsLiveSourcePendingClaim propose() {
    String? published;
    final proposal = delegate.prepareClaim(
      publishRawSource: (literal) {
        expect(
          enrollment.historyFor(original).toJson()['status'],
          'registered',
        );
        published = literal;
      },
    );
    expect(published, delegate.retainedSourceLiteral);
    expect(proposal.history.toJson()['status'], 'pending');
    _unproved(proposal.history);
    return proposal;
  }

  DocsLiveSourceAcceptedRead accept(DocsLiveSourcePendingClaim proposal) =>
      controller.accept(
        claim: proposal,
        endpoint: delegate.endpoint,
        ownedChannel: channel,
      );

  Future<void> removeNormally() async {
    if (_empty) return;
    final render = _element(input.originalReturn).slot.target?.renderObject;
    if (render is! DomRenderElement) {
      throw StateError('Normal cleanup requires the retained actual node.');
    }
    final node = render.node;
    _setAppState(() => _visible = false);
    await _frames().timeout(_kDeadline);
    final parent = _element(app);
    final direct = <Element>[];
    parent.visitChildren(direct.add);
    expect(direct, hasLength(1));
    expect(identical(direct.single.component, _kEmpty), true);
    final remaining = <Element>[];
    direct.single.visitChildren(remaining.add);
    expect(remaining, isEmpty);
    expect(node.isConnected, false);
    _empty = true;
  }

  Future<void> cleanup() => _cleanup ??= _cleanupNormally();

  Future<void> _cleanupNormally() async {
    final literal = delegate.retainedSourceLiteral;
    controller.close();
    await removeNormally();
    SurfaceRefractionHost.uninstall();
    final checkpoint = await SurfaceRefractionHost.whenSettled(
      timeout: _kDeadline,
    ).timeout(_kDeadline);
    expect(SurfaceRefractionHost.isCurrentSettlement(checkpoint), true);
    binding.detachRootComponent();
    expect(delegate.retainedSourceLiteral, literal);
    expect(input.sceneFactoryCalls, 1);
  }

  Element _element(Component component) {
    final found = <Element>[];
    void visit(Element element) {
      if (identical(element.component, component)) found.add(element);
      element.visitChildren(visit);
    }

    visit(binding.rootElement!);
    if (found.length != 1) {
      throw StateError('One exact normal declaration mount required.');
    }
    return found.single;
  }
}

void _unproved(DocsLiveSourceHistory history) {
  for (final gate in [
    'sourceAuthenticated',
    'sharedCaseAuthenticated',
    'sharedFrameProved',
    'constraintCorrespondenceProved',
    'textScaleEquivalenceProved',
    'cropCorrespondenceProved',
    'wholePaintExtentProved',
    'pairEligible',
  ]) {
    expect(history.toJson()[gate], false, reason: gate);
  }
}

Matcher _state(String marker) => throwsA(
  isA<StateError>().having((error) => error.message, 'marker', marker),
);

Future<void> _frames() async {
  for (var i = 0; i < 2; i++) {
    final done = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
    await done.future;
  }
}

void main() {
  for (final command in [
    'held-source-once',
    'source-mutation-terminal',
    'real-owner-unmount',
    'raw-publication-failure',
    'foreign-enrollment-zero-factory',
    'same-endpoint-new-run',
    'closed-root-pending',
    'closed-root-before-factory',
    'accepted-source-local17',
    'foreign-source-local17',
  ]) {
    testClient('actual normal live source foundation $command', (tester) async {
      final mounted = _Mounted(DocsVariantRowBodyFixtureInput.fromDocument());
      tester.pumpComponent(mounted.app);
      mounted.binding = tester.binding;
      addTearDown(mounted.cleanup);
      await mounted.ready();
      final source = mounted.read.record;
      final literal = mounted.delegate.retainedSourceLiteral;
      switch (command) {
        case 'held-source-once':
          final proposal = mounted.propose();
          final accepted = mounted.accept(proposal);
          expect(identical(accepted.sourceRecord, source), true);
          expect(accepted.sourceLiteral, literal);
          _unproved(accepted.history);
          expect(
            () => mounted.accept(proposal),
            _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
          );
        case 'source-mutation-terminal':
          final attributes = mounted.original.originalScene.attributes;
          final old = attributes['label'];
          attributes['label'] = '$old changed after actual read';
          try {
            expect(mounted.propose, throwsFormatException);
            final history = mounted.enrollment.historyFor(mounted.original);
            expect(history.toJson()['status'], 'failed');
            expect(history.toJson()['sourceLiteral'], literal);
          } finally {
            if (old == null) {
              attributes.remove('label');
            } else {
              attributes['label'] = old;
            }
          }
          mounted.original.requireCurrent();
          expect(
            () => mounted.enrollment.prepare(binding: mounted.original),
            _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
          );
        case 'real-owner-unmount':
          final proposal = mounted.propose();
          await mounted.removeNormally();
          expect(() => mounted.accept(proposal), throwsStateError);
          expect(proposal.history.toJson()['status'], 'failed');
          expect(proposal.history.toJson()['sourceLiteral'], literal);
          expect(
            () => mounted.accept(proposal),
            _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
          );
        case 'raw-publication-failure':
          final failure = StateError('unit raw writer rejected publication');
          expect(
            () => mounted.delegate.prepareClaim(
              publishRawSource: (_) => throw failure,
            ),
            throwsA(same(failure)),
          );
          expect(
            () => mounted.enrollment.prepare(binding: mounted.original),
            _state('DOCS_LIVE_SOURCE_TERMINAL_ATTEMPT'),
          );
          final history = mounted.enrollment.historyFor(mounted.original);
          expect(history.toJson()['sourceLiteral'], literal);
          expect(history.toJson()['failure'], contains('raw writer'));
        case 'foreign-enrollment-zero-factory':
          final foreign = WebDocsVariantRowLiveReadAuthority(
            binding: mounted.original,
          );
          expect(
            () => foreign.attachEnrollment(mounted.enrollment),
            _state('DOCS_LIVE_SOURCE_FOREIGN_ENDPOINT'),
          );
          expect(
            foreign.createNormalInput,
            _state('DOCS_LIVE_WEB_ROOT_ENROLLMENT_REQUIRED'),
          );
          expect(foreign.retainedSourceLiteral, isNull);
          mounted.accept(mounted.propose());
        case 'same-endpoint-new-run':
          final proposal = mounted.propose();
          expect(
            () => DocsLiveSourceRunController(
              registry: mounted.registry,
              runId: 'unit-foreign-replayed-run',
              registrations: [
                DocsLiveSourceEndpointRegistration(
                  endpoint: mounted.delegate.endpoint,
                  ownedChannel: Object(),
                ),
              ],
            ),
            _state('DOCS_LIVE_SOURCE_ENDPOINT_ALREADY_ENROLLED'),
          );
          expect(mounted.accept(proposal).sourceLiteral, literal);
        case 'closed-root-pending':
          final proposal = mounted.propose();
          final before = proposal.history.toJson();
          mounted.controller.close();
          mounted.read.requireFor(
            mounted.read.surface,
            mounted.original.request,
          );
          expect(
            () => mounted.accept(proposal),
            _state('DOCS_LIVE_SOURCE_RUN_CLOSED'),
          );
          expect(
            () => mounted.enrollment.prepare(binding: mounted.original),
            _state('DOCS_LIVE_SOURCE_RUN_CLOSED'),
          );
          expect(proposal.history.toJson(), before);
        case 'closed-root-before-factory':
          final endpoint = WebDocsVariantRowLiveReadAuthority(
            binding: mounted.original,
          );
          final channel = Object();
          final root = DocsLiveSourceRunController(
            registry: mounted.registry,
            runId: 'unit-close-before-factory',
            registrations: [
              DocsLiveSourceEndpointRegistration(
                endpoint: endpoint.endpoint,
                ownedChannel: channel,
              ),
            ],
          );
          endpoint.attachEnrollment(
            root.enrollmentFor(
              endpoint: endpoint.endpoint,
              ownedChannel: channel,
            ),
          );
          root.close();
          expect(
            endpoint.createNormalInput,
            _state('DOCS_LIVE_SOURCE_RUN_CLOSED'),
          );
          expect(endpoint.retainedSourceLiteral, isNull);
        case 'accepted-source-local17':
          final accepted = mounted.accept(mounted.propose());
          final binding = mounted.controller.bindAcceptedSource(accepted);
          final verifier = mounted.controller.originAuthenticator;
          final request = verifier.pairRequestFor(mounted.original.request);
          final observation = binding.sourceRecord.observation;
          binding.requireCurrent();
          expect(identical(binding.sourceRecord, source), true);
          expect(observation.fields, hasLength(17));
          for (final field in observation.fields) {
            final reason = verifier.rejectionReason(
              request: request,
              observation: observation,
              field: field,
            );
            if (field is DocsUnprovedField) {
              expect(reason, startsWith('SOURCE_FIELD_UNPROVED:'));
            } else {
              expect(
                field.dependencies,
                mounted.original.request.dependencies[field.field],
              );
            }
          }
          binding.requireCurrent();
          final history = accepted.history.toJson();
          mounted.controller.close();
          for (final field in observation.fields) {
            expect(
              verifier.rejectionReason(
                request: request,
                observation: observation,
                field: field,
              ),
              'DOCS_SOURCE_ORIGIN_RUN_CLOSED',
            );
          }
          expect(accepted.history.toJson(), history);
          expect(binding.sourceLiteral, literal);
        case 'foreign-source-local17':
          final accepted = mounted.accept(mounted.propose());
          final binding = mounted.controller.bindAcceptedSource(accepted);
          final verifier = mounted.controller.originAuthenticator;
          final request = verifier.pairRequestFor(binding.originalRequest);
          final observation = binding.sourceRecord.observation;
          final foreignRequest = DocsSurfaceCaptureRequest.fromJson(
            jsonDecode(jsonEncode(binding.originalRequest.toJson())),
          );
          final foreignObservation = DocsSurfaceObservation.fromJson(
            jsonDecode(jsonEncode(observation.toJson())),
          );
          expect(foreignRequest.toJson(), binding.originalRequest.toJson());
          expect(foreignObservation.toJson(), observation.toJson());
          for (final field in observation.fields) {
            final foreignField = DocsFieldObservation.fromJson(
              jsonDecode(jsonEncode(field.toJson())),
            );
            expect(
              binding.sourceFieldRejectionReason(
                request: foreignRequest,
                observation: observation,
                field: field,
              ),
              'FOREIGN_ACCEPTED_SOURCE_OBJECT',
            );
            expect(
              binding.sourceFieldRejectionReason(
                request: binding.originalRequest,
                observation: observation,
                field: foreignField,
              ),
              'FOREIGN_ACCEPTED_SOURCE_OBJECT',
            );
            expect(
              verifier.rejectionReason(
                request: request,
                observation: foreignObservation,
                field: foreignObservation[field.field],
              ),
              'DOCS_SOURCE_ORIGIN_UNBOUND_OBSERVATION',
            );
          }
          binding.requireCurrent();
          expect(binding.sourceLiteral, literal);
      }
      expect(mounted.delegate.retainedSourceLiteral, literal);
      expect(identical(mounted.read.record, source), true);
      expect(mounted.input.sceneFactoryCalls, 1);
    });
  }
}
