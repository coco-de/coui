@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/source/docs_live_source_control.dart';
import '../../src/web/client_docs_live_source_control.dart';

@JS('__COUI_DOCS_LIVE_SOURCE_BOOTSTRAP_V1__')
external JSFunction? get _bootstrap;
@JS('__COUI_DOCS_SOURCE_ORIGIN_PROOF_BOOTSTRAP_V1__')
external JSFunction? get _originBootstrap;
@JS('Object.isFrozen')
external bool _frozen(JSObject value);
@JS('Object.getOwnPropertyNames')
external JSArray<JSString> _names(JSObject value);

extension type _Facade(JSObject _) implements JSObject {
  external JSPromise<JSAny?> command(JSString literal);
}
extension type _Slot(JSObject _) implements JSObject {
  external JSString takeRawSnapshot();
}

const _kGates = [
  'sourceAuthenticated',
  'sharedCaseAuthenticated',
  'sharedFrameProved',
  'constraintCorrespondenceProved',
  'textScaleEquivalenceProved',
  'cropCorrespondenceProved',
  'wholePaintExtentProved',
  'pairEligible',
];

// Root's normal emitter must supply the production new bootstrap route and
// original whole literal books. No fixture fallback or test-only actor is used.
void main() {
  testClient(
    'actual Root facade holds one normal read and preserves accepted history',
    (_) async {
      final route = (jsonDecode(Uri.decodeComponent(Uri.base.fragment)) as Map)
          .cast<String, Object?>();
      final declared = (route['docsLiveSourceControl']! as Map)
          .cast<String, Object?>();
      final runId = declared['runId']! as String;
      final key = declared['originalKey']! as String;
      final slot = declared['slot']! as int;
      installWebDocsLiveSourceControlBootstrap();
      expect(_originBootstrap, isNull);
      final take = _bootstrap;
      expect(take, isNotNull);
      final rawFacade = take!.callAsFunction();
      if (rawFacade == null || !rawFacade.isA<JSObject>()) {
        throw StateError('Actual known Root facade object required.');
      }
      final facade = _Facade(rawFacade as JSObject);
      expect(_frozen(facade), true);
      expect(
        _names(facade).toDart.map((name) => name.toDart).toList(),
        ['command'],
      );
      expect(_bootstrap, isNull);
      void takeBootstrapAgain() {
        take.callAsFunction();
      }

      expect(takeBootstrapAgain, throwsStateError);
      expect(installWebDocsLiveSourceControlBootstrap, throwsStateError);

      Future<JSAny?> call(DocsLiveSourceControlOperation operation) {
        final runLevel =
            operation == DocsLiveSourceControlOperation.open ||
            operation == DocsLiveSourceControlOperation.close;
        final command = DocsLiveSourceControlCommand(
          operation: operation,
          runId: runId,
          originalKey: runLevel ? null : key,
          slot: runLevel ? null : slot,
        );
        return facade.command(jsonEncode(command.toJson()).toJS).toDart;
      }

      Map<String, Object?> result(JSAny? raw) {
        if (raw == null || !raw.isA<JSString>()) {
          throw StateError('Actual historical command literal required.');
        }
        return (jsonDecode((raw as JSString).toDart) as Map)
            .cast<String, Object?>();
      }

      void unproved(Map<String, Object?> value) {
        for (final gate in _kGates) {
          expect(value[gate], false, reason: gate);
        }
      }

      var closed = false;
      addTearDown(() async {
        if (!closed) await call(DocsLiveSourceControlOperation.close);
      });
      final opened = result(await call(DocsLiveSourceControlOperation.open));
      expect(opened['state'], 'open');
      expect(opened['factoryCalls'], 0);
      expect(opened['history'], isNull);
      unproved(opened);

      final rawSlot = await call(DocsLiveSourceControlOperation.startCase);
      if (rawSlot == null || !rawSlot.isA<JSObject>()) {
        throw StateError('Actual Root-created slot view required.');
      }
      final view = _Slot(rawSlot as JSObject);
      expect(_frozen(view), true);
      final literal = view.takeRawSnapshot().toDart;
      void takeRawSnapshotAgain() {
        view.takeRawSnapshot();
      }

      expect(takeRawSnapshotAgain, throwsStateError);
      final snapshot = (jsonDecode(literal) as Map).cast<String, Object?>();
      expect(snapshot['state'], 'pending');
      expect(snapshot['primaryError'], isNull);
      expect(snapshot['contextError'], isNull);
      expect(snapshot['abortError'], isNull);
      expect(snapshot['originalKey'], key);
      expect(snapshot['slot'], slot);
      unproved(snapshot);
      final sourceLiteral = snapshot['sourceLiteral']! as String;
      final source = (jsonDecode(sourceLiteral) as Map).cast<String, Object?>();
      final observation = (source['observation']! as Map)
          .cast<String, Object?>();
      expect(observation['key'], key);
      expect(observation['fields'], hasLength(17));
      final evidence = (observation['localEvidence']! as Map)
          .cast<String, Object?>();
      expect(evidence['frameId'], isNull);
      expect(evidence['sourceProofId'], isNull);
      final accepted = result(
        await call(DocsLiveSourceControlOperation.accept),
      );
      expect(accepted['state'], 'accepted');
      expect(accepted['factoryCalls'], 1);
      final acceptedHistory = (accepted['history']! as Map)
          .cast<String, Object?>();
      expect(acceptedHistory['status'], 'accepted');
      expect(acceptedHistory['sourceLiteral'], sourceLiteral);
      unproved(accepted);
      unproved(acceptedHistory);

      // A real second Root command is terminal
      // without aborting accepted history.
      final replay = result(await call(DocsLiveSourceControlOperation.accept));
      expect(replay['state'], 'failed');
      expect(replay['primaryError'], contains('DOCS_LIVE_WEB_ACCEPT_ORDER'));
      expect(replay['factoryCalls'], 1);
      expect(replay['history'], acceptedHistory);
      expect(replay['cleanupError'], isNull);
      final end = result(await call(DocsLiveSourceControlOperation.close));
      closed = true;
      expect(end['history'], acceptedHistory);
      expect(end['factoryCalls'], 1);
      expect(end['cleanupError'], isNull);
      expect(
        web.document.querySelectorAll('[data-docs-live-source-capture]').length,
        0,
      );
    },
  );
}
