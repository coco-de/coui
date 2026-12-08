import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr/client.dart';
import 'package:universal_web/web.dart' as web;

import '../../../src/model/docs_surface_capture_request.dart';
import '../../../src/source/docs_variant_row_surface.dart';
import '../../../src/web/docs_variant_row_surface.dart';
import 'docs_variant_row_body_controls.dart';

/// New selected-read controls over the existing actual whole-book fixture.
/// Synthetic body inputs and a replacement normal renderer are not supplied.
final class DocsVariantRowSurfaceFixture {
  DocsVariantRowSurfaceFixture(DocsVariantRowBodyFixtureInput input)
    : body = DocsVariantRowBodyFixture(input);

  final DocsVariantRowBodyFixture body;
  Component get app => body.app;
  WebDocsVariantRowSurface? _surface;
  WebDocsVariantRowSurface? _foreign;
  WebDocsVariantRowSurfaceRead? _read;
  WebDocsVariantRowSurfaceRead? _foreignRead;
  Map<String, Object?>? get retainedRecord => _read?.record.toJson();
  Map<String, Object?>? get retainedForeignRecord =>
      _foreignRead?.record.toJson();

  Future<Map<String, Object?>> ready() async {
    final facts = await body.ready();
    final checkpoint = body.normalHostSettlement;
    final surface = _surface = WebDocsVariantRowSurface.bind(
      recipe: DocsVariantRowSurfaceRecipe(
        bodyCase: body.input.bodyCase,
        scene: body.input.scene,
      ),
      body: body.witness,
      normalHostSettlement: checkpoint,
    );
    // Retain each actually completed record before the second independent read.
    _read = surface.read(actualPhase: 'actual-normal-VariantRow-selected-read');
    final foreign = _foreign = WebDocsVariantRowSurface.bind(
      recipe: DocsVariantRowSurfaceRecipe(
        bodyCase: body.foreignInput.bodyCase,
        scene: body.foreignInput.scene,
      ),
      body: body.foreignWitness,
      normalHostSettlement: checkpoint,
    );
    _foreignRead = foreign.read(
      actualPhase: 'actual-normal-VariantRow-selected-read',
    );
    _read!.requireFor(surface, surface.recipe.request);
    _foreignRead!.requireFor(foreign, foreign.recipe.request);
    return {
      ...facts,
      'selectedRecord': retainedRecord,
      'foreignSelectedRecord': retainedForeignRecord,
      'selectedNormalHostCheckpointIsOriginalBodyCheckpoint': identical(
        surface.normalHostSettlement,
        checkpoint,
      ),
      'selectedPlainTextIsRetainedButtonChild': identical(
        surface.textElement.component,
        surface.button.child,
      ),
      'wholePaintExtentProved': false,
    };
  }

  Future<Map<String, Object?>> mutateAndReject(String command) async {
    final surface = _surface;
    final foreign = _foreign;
    final read = _read;
    final foreignRead = _foreignRead;
    if (surface == null ||
        foreign == null ||
        read == null ||
        foreignRead == null) {
      throw StateError('Healthy selected reads required');
    }
    // Both actual baselines are validated outside the expected error catch.
    read.requireFor(surface, surface.recipe.request);
    foreignRead.requireFor(foreign, foreign.recipe.request);
    final history = jsonEncode([retainedRecord, retainedForeignRecord]);
    void Function() guard;
    void Function()? restore;
    String expected;
    switch (command) {
      case 'foreign-surface':
        guard = () => read.requireFor(foreign, surface.recipe.request);
        expected = 'DOCS_VARIANT_SURFACE_FOREIGN_SAMPLE';
      case 'equal-valued-foreign-request':
        final copied = DocsSurfaceCaptureRequest.fromJson(
          surface.recipe.request.toJson(),
        );
        guard = () => read.requireFor(surface, copied);
        expected = 'DOCS_VARIANT_SURFACE_FOREIGN_REQUEST';
      case 'current-root-cssom':
        final node = surface.paint.node;
        if (!node.isA<web.HTMLElement>()) {
          throw StateError('Actual HTMLElement surface required');
        }
        final old = node.getAttribute('style');
        (node as web.HTMLElement).style.setProperty(
          'outline-offset',
          '1px',
          'important',
        );
        restore = () {
          if (old == null) {
            node.removeAttribute('style');
          } else {
            node.setAttribute('style', old);
          }
        };
        guard = () =>
            surface.read(actualPhase: 'actual-normal-VariantRow-selected-read');
        // The unchanged body DOM-owner guard rejects before scalar isolation.
        expected = 'DOCS_VARIANT_BODY_DOM_DECLARATION_CHANGED';
      case 'actual-text-leaf':
        final leaf = surface.textLeaf.node;
        final old = leaf.data;
        leaf.data = '$old changed';
        restore = () => leaf.data = old;
        guard = () =>
            surface.read(actualPhase: 'actual-normal-VariantRow-selected-read');
        expected = 'DOCS_VARIANT_BODY_STALE';
      default:
        throw ArgumentError.value(
          command,
          'command',
          'Unknown selected control',
        );
    }
    Object? rejection;
    try {
      try {
        guard();
      } on Object catch (error) {
        if (error is! StateError || error.message != expected) {
          rethrow;
        }
        rejection = error;
      }
      if (rejection == null) {
        throw StateError('Actual selected guard accepted $command');
      }
    } finally {
      restore?.call();
    }
    if (jsonEncode([retainedRecord, retainedForeignRecord]) != history ||
        body.input.sceneFactoryCalls != 1 ||
        body.foreignInput.sceneFactoryCalls != 1) {
      throw StateError(
        'Historical record or original scene call count changed',
      );
    }
    return {
      'command': command,
      'healthyIndependentBaselinesBeforeMutation': true,
      'rejection': '$rejection',
      'guardRejected': true,
      'isolatedSampleChannelRejectionProved': false,
      'historicalRecordsUnchanged': true,
      'sceneFactoryCalls': body.input.sceneFactoryCalls,
      'foreignSceneFactoryCalls': body.foreignInput.sceneFactoryCalls,
      'sourceAuthenticated': false,
      'pairEligible': false,
    };
  }

  Future<Map<String, Object?>> cleanup() async {
    final history = jsonEncode([retainedRecord, retainedForeignRecord]);
    final result = await body.cleanup();
    final unchanged =
        history == jsonEncode([retainedRecord, retainedForeignRecord]);
    return {
      ...result,
      'cleanupComplete': result['cleanupComplete'] == true && unchanged,
      'selectedHistoricalRecordsUnchanged': unchanged,
      'retainedSelectedRecord': retainedRecord,
      'retainedForeignSelectedRecord': retainedForeignRecord,
    };
  }
}
