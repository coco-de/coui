@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/docs_original_role_source_origin_group.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/source/docs_original_button_role.dart';
import '../../src/source/docs_original_role_source_origin_control.dart';
import '../../src/web/client_docs_live_source_control.dart';

@JS('__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_BOOTSTRAP_V2__')
external JSFunction? get _bootstrap;
@JS('Object.isFrozen')
external bool _frozen(JSObject value);
@JS('Object.getOwnPropertyNames')
external JSArray<JSString> _names(JSObject value);
@JS('Function')
external JSFunction _function(String parameter, String body);

extension type _Facade(JSObject _) implements JSObject {
  external JSPromise<JSAny?> command(JSString literal);
  external JSPromise<JSAny?> queryOriginProof();
}
extension type _Raw(JSObject _) implements JSObject {
  external JSString takeRawSnapshot();
}

Map<String, Object?> _decoded(JSAny? value) =>
    (jsonDecode((value! as JSString).toDart) as Map).cast();

// This runs only in Root's genuine complete-book HTML/normal configuration.
// Browser assertions do not stand in for the external journal durability test.
void main() {
  testClient('canonical Root owns exact normal role group through unmount', (
    _,
  ) async {
    // The runner accepts its MessagePort only while the iframe URL is intact.
    // Select Root's separate route after that handshake and before its factory.
    final selectionNode = web.document.getElementById(
      '__COUI_DOCS_ORIGINAL_ROLE_TEST_SELECTION_V2__',
    );
    if (selectionNode == null ||
        selectionNode.parentNode != web.document.head ||
        selectionNode.getAttribute('type') != 'application/json') {
      throw StateError('Complete-book Root test selection required.');
    }
    final selection = (jsonDecode(selectionNode.textContent!) as Map)
        .cast<String, Object?>();
    final selectedRoute = (selection['route']! as Map).cast<String, Object?>();
    final control = selection['control']! as String;
    web.window.history.replaceState(
      null,
      '',
      '${web.window.location.pathname}${web.window.location.search}'
          '#${Uri.encodeComponent(jsonEncode(selectedRoute))}',
    );
    final route = (jsonDecode(Uri.decodeComponent(Uri.base.fragment)) as Map)
        .cast<String, Object?>();
    final setup = (route['docsOriginalRoleSourceOriginControl']! as Map)
        .cast<String, Object?>();
    final slot = setup['slot']! as int;
    final head = web.document.getElementById(
      '__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_INPUT_V2__',
    )!;
    final carrier = jsonDecode(head.textContent!) as Map;
    final cases = (jsonDecode(carrier['caseBookLiteral']! as String) as List)
        .map(DocsOriginalButtonRoleCase.fromJson)
        .toList();
    final group = DocsOriginalRoleSourceOriginGroup.fromCase(
      cases[slot],
      slot: slot,
    );
    installWebDocsSourceOriginProofBootstrap();
    final take = _bootstrap!;
    final facade = _Facade(take.callAsFunction()! as JSObject);
    expect(_frozen(facade), true);
    expect(_names(facade).toDart.map((name) => name.toDart), [
      'command',
      'queryOriginProof',
    ]);
    expect(_bootstrap, isNull);
    void takeBootstrapAgain() {
      take.callAsFunction();
    }

    expect(takeBootstrapAgain, throwsStateError);
    Future<JSAny?> call(
      DocsOriginalRoleSourceOriginOperation operation,
    ) => facade
        .command(
          jsonEncode(
            DocsOriginalRoleSourceOriginCommand(
              operation: operation,
              runId: setup['runId']! as String,
              originalKey:
                  operation == DocsOriginalRoleSourceOriginOperation.open ||
                      operation == DocsOriginalRoleSourceOriginOperation.close
                  ? null
                  : group.originalKey,
              slot:
                  operation == DocsOriginalRoleSourceOriginOperation.open ||
                      operation == DocsOriginalRoleSourceOriginOperation.close
                  ? null
                  : slot,
            ).toJson(),
          ).toJS,
        )
        .toDart;
    var closed = false;
    addTearDown(() async {
      if (!closed) await call(DocsOriginalRoleSourceOriginOperation.close);
    });
    final opened = _decoded(
      await call(DocsOriginalRoleSourceOriginOperation.open),
    );
    expect(opened['factoryCalls'], 0);
    expect(opened['state'], 'open');
    final initial = DocsOriginalRoleSourceOriginSources.fromJson(
      jsonDecode(opened['sourcesLiteral']! as String),
      expectedGroup: group,
    );
    expect(
      initial.roles.map((role) => role.status),
      everyElement('not-attempted'),
    );

    if (control == 'query-command') {
      final refused = _decoded(
        await call(DocsOriginalRoleSourceOriginOperation.queryOrigin),
      );
      expect(refused['state'], 'failed');
      expect(refused['factoryCalls'], 0);
      expect(refused['cleanupError'], isNull);
      return;
    }
    final raw = _Raw(
      (await call(DocsOriginalRoleSourceOriginOperation.startGroup))!
          as JSObject,
    );
    expect(_frozen(raw), true);
    final literal = raw.takeRawSnapshot().toDart;
    void takeSnapshotAgain() {
      raw.takeRawSnapshot();
    }

    expect(takeSnapshotAgain, throwsStateError);
    final pending = DocsOriginalRoleSourceOriginSources.fromJson(
      jsonDecode(literal),
      expectedGroup: group,
    );
    expect(pending.failure, isNull);
    expect(pending.roles.map((role) => role.status), everyElement('pending'));
    expect(pending.roles, hasLength(cases[slot].roles.length));
    for (final (index, role) in pending.roles.indexed) {
      expect(role.role.sourceRole, cases[slot].roles[index].role);
      expect(role.role.requestSha256, cases[slot].roles[index].request.sha256);
    }

    if (control == 'clone-before-accept') {
      _function('_', '''
const owner=document.querySelector('[data-parity-client-key] button');
owner.parentNode.replaceChild(owner.cloneNode(true),owner);
''').callAsFunction();
      final refused = _decoded(
        await call(DocsOriginalRoleSourceOriginOperation.acceptGroup),
      );
      expect(refused['state'], 'failed');
      expect(refused['factoryCalls'], 1);
      expect(refused['cleanupError'], isNull);
      final retained = DocsOriginalRoleSourceOriginSources.fromJson(
        jsonDecode(refused['sourcesLiteral']! as String),
        expectedGroup: group,
      );
      expect(
        retained.roles.map((role) => role.sourceLiteral),
        pending.roles.map((role) => role.sourceLiteral),
      );
      expect(
        web.document.querySelectorAll('[data-parity-client-key]').length,
        0,
      );
      return;
    }
    final accepted = _decoded(
      await call(DocsOriginalRoleSourceOriginOperation.acceptGroup),
    );
    expect(accepted['state'], 'accepted');
    expect(accepted['factoryCalls'], 1);
    final held = DocsOriginalRoleSourceOriginSources.fromJson(
      jsonDecode(accepted['sourcesLiteral']! as String),
      expectedGroup: group,
    );
    expect(held.roles.map((role) => role.status), everyElement('accepted'));
    expect(
      held.roles.map((role) => role.sourceLiteral),
      pending.roles.map((role) => role.sourceLiteral),
    );
    final projectionData = _decoded(await facade.queryOriginProof().toDart);
    final projection = DocsOriginalRoleSourceOriginProjection.fromJson(
      projectionData,
      expectedGroup: group,
    );
    for (final (index, role) in projection.roles.indexed) {
      expect(role.fields, hasLength(17));
      expect(
        role.sourceSha256,
        docsSurfaceJsonSha256(jsonDecode(held.roles[index].sourceLiteral!)),
      );
      for (final field in role.fields) {
        expect(
          field.dependencies,
          cases[slot].roles[index].request.dependencies[field.field],
        );
        if (field.sourceStatus != 'observed') {
          expect(field.rejectionReason, isNotNull);
        }
      }
    }
    for (final flag in kDocsOriginalRoleSourceOriginUnprovedGates.keys) {
      expect(projectionData[flag], false);
      expect(accepted[flag], false);
    }
    if (control == 'css-after-query') {
      _function('_', '''
const style=document.createElement('style');style.textContent=
  '[data-parity-client-key] button {opacity:0.375!important;}';
document.head.appendChild(style);globalThis.__originalRootNegativeStyle=style;
''').callAsFunction();
      final refused = _decoded(
        await call(DocsOriginalRoleSourceOriginOperation.requireCurrent),
      );
      _function(
        '_',
        'globalThis.__originalRootNegativeStyle.remove();'
            'delete globalThis.__originalRootNegativeStyle;',
      ).callAsFunction();
      expect(refused['state'], 'failed');
      expect(refused['cleanupError'], isNull);
      final retained = DocsOriginalRoleSourceOriginSources.fromJson(
        jsonDecode(refused['sourcesLiteral']! as String),
        expectedGroup: group,
      );
      expect(
        retained.roles.map((role) => role.sourceLiteral),
        held.roles.map((role) => role.sourceLiteral),
      );
      expect(
        web.document.querySelectorAll('[data-parity-client-key]').length,
        0,
      );
      return;
    }
    final current = _decoded(
      await call(DocsOriginalRoleSourceOriginOperation.requireCurrent),
    );
    expect(current['state'], 'accepted');
    final finished = _decoded(
      await call(DocsOriginalRoleSourceOriginOperation.finishGroup),
    );
    expect(finished['state'], 'closed');
    expect(finished['cleanupError'], isNull);
    expect(web.document.querySelectorAll('[data-parity-client-key]').length, 0);
    closed = true;
    final close = _decoded(
      await call(DocsOriginalRoleSourceOriginOperation.close),
    );
    expect(close['state'], 'closed');
    expect(close['factoryCalls'], 1);
    expect(close['sourcesLiteral'], finished['sourcesLiteral']);
  }, location: web.window.location.pathname);
}
