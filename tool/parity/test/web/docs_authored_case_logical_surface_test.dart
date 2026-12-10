@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:jaspr_test/client_test.dart';

import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient('held logical surface keeps the original local17 source proof', (
    _,
  ) async {
    final control = DocsAuthoredCaseControl.acquire();
    addTearDown(control.closeIfNeeded);
    await control.open();
    final started = await control.start();
    final accepted = await control.accept();
    final origin = await control.queryOrigin();
    final projection = await control.queryCase();
    final sourceLiteral = started['sourceLiteral'];
    final source = jsonDecode(sourceLiteral! as String) as Map;
    final observation = source['observation']! as Map;
    final evidence = (source['readEvent']! as Map)['ownerEvidence']! as Map;
    final lease = await control.captureSelectedLogicalSurface();
    final node = lease.node;
    final first = jsonDecode(lease.requireCurrent().toDart) as Map;
    final logical = first['logicalSurface']! as Map;
    expect(logical['kind'], 'historical-held-original-Button-logical-surface');
    expect(logical['sourceOrigin'], origin);
    expect((logical['sourceOrigin']! as Map)['fields'], hasLength(17));
    expect((logical['recipe']! as Map)['recipe'], evidence['recipe']);
    expect(logical['roles'], {
      'normalEntry': 'renderWebScene',
      'geometry': 'original-Button-DomElement',
      'paint': 'same-original-Button-DomElement',
      'text': 'original-Button.child-Text-own-leaf',
    });
    expect((observation['identity']! as Map)['sharedCaseId'], isNull);
    expect((observation['identity']! as Map)['sharedCaseSha256'], isNull);
    expect(lease.node, same(node));
    expect(jsonDecode(lease.requireCurrent().toDart), first);
    // Changing historical data cannot change the private accepted read.
    ((logical['sourceOrigin']! as Map)['fields']! as List).clear();
    expect(
      ((jsonDecode(lease.requireCurrent().toDart) as Map)['logicalSurface']!
              as Map)['sourceOrigin'],
      origin,
    );
    final finished = jsonDecode(lease.finish(true.toJS).toDart) as Map;
    expect((finished['logicalSurface']! as Map)['sourceOrigin'], origin);
    final next = await control.requireCurrent();
    expect(next['authoredCaseSha256'], projection['authoredCaseSha256']);
    final closed = await control.close();
    expect(closed['history'], accepted['history']);
    expect(closed['factoryCalls'], 1);
    expect(closed['primaryError'], isNull);
    expect(node.isConnected, false);
    JSString requireRetiredCurrent() => lease.requireCurrent();
    expect(requireRetiredCurrent, throwsA(anything));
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
      expect(first[gate], false);
      expect((finished['logicalSurface']! as Map)[gate], false);
      expect(origin[gate], false);
    }
  });
}
