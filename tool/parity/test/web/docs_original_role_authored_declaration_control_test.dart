@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';
import 'package:universal_web/web.dart' as web;

import '../../src/model/docs_original_role_authored_case.dart';
import '../../src/model/docs_original_role_source_origin_group.dart';
import '../../src/model/docs_surface_capture_request.dart';
import '../../src/source/docs_original_button_role.dart';
import '../../src/source/docs_original_role_source_origin_control.dart';
import '../../src/web/client_docs_live_source_control.dart';

@JS('__COUI_DOCS_ORIGINAL_ROLE_AUTHORED_CASE_BOOTSTRAP_V1__')
external JSFunction? get _bootstrap;
@JS('__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_BOOTSTRAP_V2__')
external JSFunction? get _sourceBootstrap;
@JS('Object.isFrozen')
external bool _frozen(JSObject value);
@JS('Object.getOwnPropertyNames')
external JSArray<JSString> _names(JSObject value);
@JS('Function')
external JSFunction _function(String parameter, String body);

extension type _Facade(JSObject _) implements JSObject {
  external JSPromise<JSAny?> command(JSString literal);
  external JSPromise<JSAny?> queryOriginProof();
  external JSPromise<JSAny?> queryAuthoredCase();
  external JSPromise<JSAny?> requireAuthoredCaseCurrent();
}

extension type _Raw(JSObject _) implements JSObject {
  external JSString takeRawSnapshot();
}

String _literal(JSAny? value) => (value! as JSString).toDart;
Map<String, Object?> _decoded(JSAny? value) =>
    (jsonDecode(_literal(value)) as Map).cast<String, Object?>();

// Root supplies the actual whole manifest, original90 book and authored book.
// Decoded copies below are historical expectations, never live actor inputs.
void main() {
  testClient('same original-role actor guards authored declarations', (
    _,
  ) async {
    final selectionHead = web.document.getElementById(
      '__COUI_DOCS_ORIGINAL_ROLE_AUTHORED_CASE_TEST_SELECTION_V1__',
    );
    if (selectionHead == null ||
        selectionHead.parentNode != web.document.head ||
        selectionHead.getAttribute('type') != 'application/json') {
      throw StateError('Complete-book authored test selection required');
    }
    final selection = (jsonDecode(selectionHead.textContent!) as Map)
        .cast<String, Object?>();
    final route = (selection['route']! as Map).cast<String, Object?>();
    final control = selection['control']! as String;
    expect(
      const {
        'normal',
        'query-before-origin',
        'finish-without-case',
        'finish-without-current',
        'clone-before-case',
        'clone-after-query',
        'head-before-case',
        'caught-reentry',
        'schema-float',
      }.contains(control),
      true,
    );
    if (control == 'schema-float') {
      (route['docsOriginalRoleAuthoredCaseControl']! as Map)['schemaVersion'] =
          1.0;
    }
    // Preserve the runner URL until its MessagePort handshake has finished.
    web.window.history.replaceState(
      null,
      '',
      '${web.window.location.pathname}${web.window.location.search}'
          '#${Uri.encodeComponent(jsonEncode(route))}',
    );
    final setup = (route['docsOriginalRoleAuthoredCaseControl']! as Map)
        .cast<String, Object?>();
    if (control == 'schema-float') {
      final sourceHead = web.document.getElementById(
        '__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_INPUT_V2__',
      );
      final authoredHead = web.document.getElementById(
        '__COUI_DOCS_ORIGINAL_ROLE_AUTHORED_CASE_BOOK_V1__',
      );
      final bodyBefore = web.document.body!.innerHTML;
      expect(sourceHead, isNotNull);
      expect(authoredHead, isNotNull);
      expect(setup['schemaVersion'], isA<double>());
      expect(_bootstrap, isNull);
      expect(installWebDocsAuthoredCaseBootstrap, throwsFormatException);
      expect(_bootstrap, isNull);
      expect(_sourceBootstrap, isNull);
      expect(web.document.body!.innerHTML, bodyBefore);
      expect(
        web.document.querySelectorAll('[data-parity-client-key]').length,
        0,
      );
      expect(
        web.document.getElementById(
          '__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_INPUT_V2__',
        ),
        same(sourceHead),
      );
      expect(
        web.document.getElementById(
          '__COUI_DOCS_ORIGINAL_ROLE_AUTHORED_CASE_BOOK_V1__',
        ),
        same(authoredHead),
      );
      expect(installWebDocsOriginalRoleAuthoredCaseBootstrap, throwsStateError);
      return;
    }
    final carrier =
        jsonDecode(
              web.document
                  .getElementById(
                    '__COUI_DOCS_ORIGINAL_ROLE_SOURCE_ORIGIN_INPUT_V2__',
                  )!
                  .textContent!,
            )
            as Map;
    final cases = (jsonDecode(carrier['caseBookLiteral']! as String) as List)
        .map(DocsOriginalButtonRoleCase.fromJson)
        .toList();
    final groups = [
      for (final (index, roleCase) in cases.indexed)
        DocsOriginalRoleSourceOriginGroup.fromCase(roleCase, slot: index),
    ];
    final authoredHead = web.document.getElementById(
      '__COUI_DOCS_ORIGINAL_ROLE_AUTHORED_CASE_BOOK_V1__',
    )!;
    final expectedBook = DocsOriginalRoleAuthoredCaseBook(
      originalGroups: groups,
    );
    final book = DocsOriginalRoleAuthoredCaseBook.fromJson(
      jsonDecode(authoredHead.textContent!),
      expectedBook: expectedBook,
    );
    expect(book.groups, hasLength(90));
    expect(
      book.groups.fold<int>(0, (sum, group) => sum + group.roles.length),
      140,
    );
    expect(setup['authoredCaseBookSha256'], book.sha256);
    final original = groups[setup['slot']! as int];
    final authored = book.forGroup(original);

    installWebDocsAuthoredCaseBootstrap();
    expect(_sourceBootstrap, isNull);
    final take = _bootstrap!;
    final facade = _Facade(take.callAsFunction()! as JSObject);
    expect(_frozen(facade), true);
    expect(_names(facade).toDart.map((name) => name.toDart), [
      'command',
      'queryOriginProof',
      'queryAuthoredCase',
      'requireAuthoredCaseCurrent',
    ]);
    expect(_bootstrap, isNull);
    void takeAgain() {
      take.callAsFunction();
    }

    expect(takeAgain, throwsStateError);
    expect(installWebDocsOriginalRoleSourceOriginBootstrap, throwsStateError);
    expect(installWebDocsOriginalRoleAuthoredCaseBootstrap, throwsStateError);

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
                  : original.originalKey,
              slot:
                  operation == DocsOriginalRoleSourceOriginOperation.open ||
                      operation == DocsOriginalRoleSourceOriginOperation.close
                  ? null
                  : original.slot,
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
    expect(opened['state'], 'open');
    expect(opened['factoryCalls'], 0);
    expect(opened.containsKey('authoredCaseLiteral'), false);
    final raw = _Raw(
      (await call(
            DocsOriginalRoleSourceOriginOperation.startGroup,
          ))!
          as JSObject,
    );
    final pending = DocsOriginalRoleSourceOriginSources.fromJson(
      jsonDecode(raw.takeRawSnapshot().toDart),
      expectedGroup: original,
    );
    expect(pending.roles.map((role) => role.status), everyElement('pending'));
    final accepted = _decoded(
      await call(
        DocsOriginalRoleSourceOriginOperation.acceptGroup,
      ),
    );
    expect(accepted['state'], 'accepted');
    expect(accepted['factoryCalls'], 1);
    final held = DocsOriginalRoleSourceOriginSources.fromJson(
      jsonDecode(accepted['sourcesLiteral']! as String),
      expectedGroup: original,
    );
    expect(held.roles.map((role) => role.status), everyElement('accepted'));
    if (control != 'query-before-origin') {
      DocsOriginalRoleSourceOriginProjection.fromJson(
        _decoded(await facade.queryOriginProof().toDart),
        expectedGroup: original,
      );
    }
    if (control == 'finish-without-case') {
      final refused = _decoded(
        await call(
          DocsOriginalRoleSourceOriginOperation.finishGroup,
        ),
      );
      expect(refused['state'], 'failed');
      expect(refused['cleanupError'], isNull);
      expect(
        web.document.querySelectorAll('[data-parity-client-key]').length,
        0,
      );
      closed = true;
      return;
    }
    if (control == 'clone-before-case') _cloneNormalButton();
    final originalHeadText = authoredHead.textContent;
    if (control == 'head-before-case') {
      authoredHead.textContent = '$originalHeadText\n';
    }
    JSFunction? restore;
    if (control == 'caught-reentry') {
      final reenter = (() {
        _unawaitedCurrent(facade);
      }).toJS;
      restore =
          _function('reenter', '''
const original=window.getComputedStyle;let entered=false;
window.getComputedStyle=function(...args){
  if(!entered){entered=true;reenter();}
  return original.apply(this,args);
};
return ()=>{window.getComputedStyle=original;};
''').callAsFunction(null, reenter)!
              as JSFunction;
    }
    late String queryLiteral;
    try {
      queryLiteral = _literal(await facade.queryAuthoredCase().toDart);
    } finally {
      restore?.callAsFunction();
      if (control == 'head-before-case') {
        authoredHead.textContent = originalHeadText;
      }
    }
    final projection = DocsOriginalRoleAuthoredCaseProjectionGroup.fromJson(
      jsonDecode(queryLiteral),
      expectedGroup: authored,
    );
    expect(projection.roles, hasLength(original.roles.length));
    for (final flag in kDocsOriginalRoleSourceOriginUnprovedGates.keys) {
      expect((jsonDecode(queryLiteral) as Map)[flag], false);
    }
    if (const {
      'query-before-origin',
      'clone-before-case',
      'head-before-case',
      'caught-reentry',
    }.contains(control)) {
      expect(projection.failure, isNotNull);
      expect(projection.roles.first.status, 'failed');
      expect(
        projection.roles.skip(1).map((role) => role.status),
        everyElement('not-attempted'),
      );
      await expectLater(
        facade.requireAuthoredCaseCurrent().toDart,
        throwsA(anything),
      );
      final close = _decoded(
        await call(DocsOriginalRoleSourceOriginOperation.close),
      );
      expect(close['state'], 'failed');
      expect(close['cleanupError'], isNull);
      expect(
        web.document.querySelectorAll('[data-parity-client-key]').length,
        0,
      );
      closed = true;
      return;
    }
    expect(projection.failure, isNull);
    for (final (index, role) in projection.roles.indexed) {
      expect(role.status, 'completed');
      final value = role.projection!;
      expect(
        value.sourceSha256,
        docsSurfaceJsonSha256(
          jsonDecode(held.roles[index].sourceLiteral!),
        ),
      );
      expect(value.normalSceneFactoryCalls, 1);
      expect(
        value.toJson()['semanticDeclaration'],
        authored.roles[index].semanticDeclaration,
      );
    }
    if (control == 'finish-without-current') {
      final refused = _decoded(
        await call(DocsOriginalRoleSourceOriginOperation.finishGroup),
      );
      expect(refused['state'], 'failed');
      expect(refused['cleanupError'], isNull);
      expect(
        web.document.querySelectorAll('[data-parity-client-key]').length,
        0,
      );
      closed = true;
      return;
    }
    if (control == 'clone-after-query') {
      _cloneNormalButton();
      await expectLater(
        facade.requireAuthoredCaseCurrent().toDart,
        throwsA(anything),
      );
      expect(
        DocsOriginalRoleAuthoredCaseProjectionGroup.fromJson(
          jsonDecode(queryLiteral),
          expectedGroup: authored,
        ).sha256,
        projection.sha256,
      );
    } else {
      expect(
        _literal(await facade.requireAuthoredCaseCurrent().toDart),
        queryLiteral,
      );
      final finished = _decoded(
        await call(DocsOriginalRoleSourceOriginOperation.finishGroup),
      );
      expect(finished['state'], 'closed');
      expect(finished['cleanupError'], isNull);
    }
    final close = _decoded(
      await call(DocsOriginalRoleSourceOriginOperation.close),
    );
    expect(
      close['state'],
      control == 'clone-after-query' ? 'failed' : 'closed',
    );
    expect(close['factoryCalls'], 1);
    expect(close['cleanupError'], isNull);
    expect(web.document.querySelectorAll('[data-parity-client-key]').length, 0);
    final historical = DocsOriginalRoleSourceOriginSources.fromJson(
      jsonDecode(close['sourcesLiteral']! as String),
      expectedGroup: original,
    );
    expect(
      historical.roles.map((role) => role.sourceLiteral),
      held.roles.map((role) => role.sourceLiteral),
    );
    closed = true;
    await expectLater(
      facade.requireAuthoredCaseCurrent().toDart,
      throwsA(anything),
    );
  }, location: web.window.location.pathname);
}

void _cloneNormalButton() {
  _function('_', '''
const button=document.querySelector('[data-parity-client-key] button');
button.parentNode.replaceChild(button.cloneNode(true),button);
''').callAsFunction();
}

void _unawaitedCurrent(_Facade facade) {
  // The real retained current function revokes synchronously on reentry.
  // Consume its eventual rejection while the outer actor keeps its own error.
  facade.requireAuthoredCaseCurrent().toDart.ignore();
}
