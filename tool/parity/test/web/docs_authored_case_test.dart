@TestOn('browser')
library;

import 'package:jaspr_test/client_test.dart';
import 'fixtures/docs_authored_case_controls.dart';

void main() {
  testClient('normal held authored case docs_authored_case_test', (_) async {
    final control = DocsAuthoredCaseControl.acquire();
    addTearDown(control.closeIfNeeded);
    await control.open();
    await control.start();
    final accepted = await control.accept();
    final origin = await control.queryOrigin();
    final projection = await control.queryCase();
    final guard = await control.requireCurrent();
    expect(projection['originalKey'], origin['originalKey']);
    expect(projection['sourceSha256'], origin['sourceSha256']);
    expect(projection['normalSceneFactoryCalls'], 1);
    expect(
      (projection['semanticDeclaration']! as Map)['hasButtonStyleOverride'],
      false,
    );
    expect(guard['authoredCaseSha256'], projection['authoredCaseSha256']);
    for (final key in [
      'sourceAuthenticated',
      'sharedCaseAuthenticated',
      'sharedFrameProved',
      'constraintCorrespondenceProved',
      'textScaleEquivalenceProved',
      'cropCorrespondenceProved',
      'wholePaintExtentProved',
      'pairEligible',
    ]) {
      expect(projection[key], false);
    }
    await expectLater(control.queryCase(), throwsA(anything));
    final closed = await control.close();
    expect(closed['history'], accepted['history']);
    expect(closed['factoryCalls'], 1);
    await expectLater(control.requireCurrent(), throwsA(anything));
  });
}
