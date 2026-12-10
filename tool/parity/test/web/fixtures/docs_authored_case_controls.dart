import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../../src/source/docs_live_source_control.dart';
import '../../../src/web/client_docs_live_source_control.dart';

@JS('__COUI_DOCS_AUTHORED_CASE_BOOTSTRAP_V1__')
external JSFunction? get _bootstrap;
@JS('__COUI_DOCS_LIVE_SOURCE_BOOTSTRAP_V1__')
external JSFunction? get _v1Bootstrap;
@JS('Object.isFrozen')
external bool _frozen(JSObject value);
@JS('Object.getOwnPropertyNames')
external JSArray<JSString> _names(JSObject value);

extension type _Facade(JSObject _) implements JSObject {
  external JSPromise<JSAny?> command(JSString literal);
  external JSPromise<JSAny?> queryOriginProof();
  external JSPromise<JSAny?> queryAuthoredCase();
  external JSPromise<JSAny?> requireAuthoredCaseCurrent([JSString? operation]);
}

extension type DocsSelectedRootRasterLease(JSObject _) implements JSObject {
  external web.Element get node;
  external JSString requireCurrent();
  external JSString finish(JSBoolean completed);
}

extension type DocsViewportFrameLease(JSObject _) implements JSObject {
  external JSString requireCurrent();
  external JSString finish(JSBoolean completed);
}

extension type _Slot(JSObject _) implements JSObject {
  external JSString takeRawSnapshot();
}

/// Uses only Root's normal whole-book HTML and the production proof installer.
final class DocsAuthoredCaseControl {
  DocsAuthoredCaseControl._(this._facade, this.runId, this.key, this.slot);

  factory DocsAuthoredCaseControl.acquire() {
    final route = (jsonDecode(Uri.decodeComponent(Uri.base.fragment)) as Map)
        .cast<String, Object?>();
    final declared = (route['docsLiveSourceControl']! as Map)
        .cast<String, Object?>();
    installWebDocsAuthoredCaseBootstrap();
    expect(_v1Bootstrap, isNull);
    final take = _bootstrap;
    expect(take, isNotNull);
    final raw = take!.callAsFunction();
    if (raw == null || !raw.isA<JSObject>()) {
      throw StateError('Actual same-session origin capsule required.');
    }
    final facade = _Facade(raw as JSObject);
    expect(_frozen(facade), true);
    expect(_names(facade).toDart.map((name) => name.toDart).toList()..sort(), [
      'command',
      'queryAuthoredCase',
      'queryOriginProof',
      'requireAuthoredCaseCurrent',
    ]);
    expect(_bootstrap, isNull);
    void takeAgain() {
      take.callAsFunction();
    }

    expect(takeAgain, throwsStateError);
    expect(installWebDocsLiveSourceControlBootstrap, throwsStateError);
    expect(installWebDocsSourceOriginProofBootstrap, throwsStateError);
    expect(installWebDocsAuthoredCaseBootstrap, throwsStateError);
    return DocsAuthoredCaseControl._(
      facade,
      declared['runId']! as String,
      declared['originalKey']! as String,
      declared['slot']! as int,
    );
  }

  final _Facade _facade;
  final String runId;
  final String key;
  final int slot;
  bool _closed = false;

  Future<JSAny?> _call(DocsLiveSourceControlOperation operation) {
    final runLevel =
        operation == DocsLiveSourceControlOperation.open ||
        operation == DocsLiveSourceControlOperation.close;
    return _facade
        .command(
          jsonEncode(
            DocsLiveSourceControlCommand(
              operation: operation,
              runId: runId,
              originalKey: runLevel ? null : key,
              slot: runLevel ? null : slot,
            ).toJson(),
          ).toJS,
        )
        .toDart;
  }

  Future<Map<String, Object?>> open() async =>
      _result(await _call(DocsLiveSourceControlOperation.open));

  Future<Map<String, Object?>> start() async {
    final raw = await _call(DocsLiveSourceControlOperation.startCase);
    if (raw == null || !raw.isA<JSObject>()) {
      throw StateError('Actual original source slot required.');
    }
    return (jsonDecode(_Slot(raw as JSObject).takeRawSnapshot().toDart) as Map)
        .cast<String, Object?>();
  }

  Future<Map<String, Object?>> accept() async =>
      _result(await _call(DocsLiveSourceControlOperation.accept));

  Future<Map<String, Object?>> queryOrigin() async =>
      _result(await _facade.queryOriginProof().toDart);

  Future<Map<String, Object?>> queryCase() async =>
      _result(await _facade.queryAuthoredCase().toDart);

  Future<Map<String, Object?>> requireCurrent() async =>
      _result(await _facade.requireAuthoredCaseCurrent().toDart);

  Future<DocsSelectedRootRasterLease> captureSelectedRootRaster() async {
    final raw = await _facade
        .requireAuthoredCaseCurrent('capture-selected-root-raster'.toJS)
        .toDart;
    if (raw == null || !raw.isA<JSObject>()) {
      throw StateError('Actual held selected-root lease required.');
    }
    final lease = raw as JSObject;
    expect(_frozen(lease), true);
    return DocsSelectedRootRasterLease(lease);
  }

  Future<DocsSelectedRootRasterLease> captureSelectedLogicalSurface() async {
    final raw = await _facade
        .requireAuthoredCaseCurrent('capture-selected-logical-surface'.toJS)
        .toDart;
    if (raw == null || !raw.isA<JSObject>()) {
      throw StateError('Actual held selected logical-surface lease required.');
    }
    final lease = raw as JSObject;
    expect(_frozen(lease), true);
    expect(_names(lease).toDart.map((name) => name.toDart).toList()..sort(), [
      'finish',
      'node',
      'requireCurrent',
    ]);
    return DocsSelectedRootRasterLease(lease);
  }

  Future<DocsViewportFrameLease> captureViewportFrame() async {
    final raw = await _facade
        .requireAuthoredCaseCurrent('capture-viewport-frame'.toJS)
        .toDart;
    if (raw == null || !raw.isA<JSObject>()) {
      throw StateError('Actual held viewport lease required.');
    }
    final lease = raw as JSObject;
    expect(_frozen(lease), true);
    expect(_names(lease).toDart.map((name) => name.toDart).toList()..sort(), [
      'finish',
      'requireCurrent',
    ]);
    return DocsViewportFrameLease(lease);
  }

  Future<Map<String, Object?>> close() async {
    _closed = true;
    return _result(await _call(DocsLiveSourceControlOperation.close));
  }

  Future<void> closeIfNeeded() async {
    if (!_closed) await close();
  }
}

Map<String, Object?> _result(JSAny? raw) {
  if (raw == null || !raw.isA<JSString>()) {
    throw StateError('Actual historical JSON literal required.');
  }
  return (jsonDecode((raw as JSString).toDart) as Map).cast<String, Object?>();
}
