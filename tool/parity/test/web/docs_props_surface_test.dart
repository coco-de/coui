@TestOn('browser')
library;

import 'package:coui_web/coui_web.dart' as coui;
import 'package:jaspr_test/client_test.dart';

import '../../src/model/property_field.dart';
import 'fixtures/docs_props_surface_controls.dart';

void main() {
  for (final component in [
    'badge',
    'validation-badge',
    'chip',
    'outlined-container',
    'label',
    'text',
    'text-block',
  ]) {
    testClient('normal $component props return owns declared roles', (
      tester,
    ) async {
      final fixture = DocsPropsSurfaceFixture(
        component,
        props: component == 'chip' ? {'pair': 'false'} : {},
      );
      tester.pumpComponent(fixture.app);
      fixture.binding = tester.binding;
      addTearDown(tester.binding.detachRootComponent);
      await fixture.ready();
      expect(fixture.normalSceneFactoryCalls, 1);
      expect(fixture.sample.values.length + fixture.sample.unproved.length, 17);
      expect(fixture.surface.text, isNotNull);
      expect(fixture.surface.primaryText, isNotEmpty);
      if (fixture.contract.isTextOnly) {
        expect(fixture.surface.paint, null);
        for (final field in [
          PropertyField.backgroundColor,
          PropertyField.borderColor,
          PropertyField.borderWidthPx,
          PropertyField.borderRadiusPx,
          PropertyField.paddingPx,
          PropertyField.boxShadow,
        ]) {
          expect(fixture.sample.unproved.containsKey(field), true);
        }
      }
      fixture.sample.requireCurrent();
    });
  }
  testClient('Badge dot retains real geometry/paint and unproved text', (
    tester,
  ) async {
    final fixture = DocsPropsSurfaceFixture('badge', props: {'form': 'dot'});
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    expect(fixture.surface.text, null);
    expect(fixture.surface.paint, isNotNull);
    for (final field in [
      PropertyField.fontFamily,
      PropertyField.fontWeight,
      PropertyField.fontSizePx,
      PropertyField.lineHeightPx,
      PropertyField.letterSpacingPx,
      PropertyField.color,
    ]) {
      expect(fixture.sample.unproved.containsKey(field), true);
    }
  });
  testClient('Label primary text is separate from required asterisk', (
    tester,
  ) async {
    final fixture = DocsPropsSurfaceFixture(
      'label',
      props: {'isRequired': 'true', 'icon': 'star'},
    );
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    expect(
      fixture.surface.primaryText,
      (fixture.surface.selectedComponent as coui.Label).text,
    );
    expect(fixture.surface.primaryText, isNot('*'));
    fixture.replacePrimaryText();
    expect(fixture.surface.requireCurrent, throwsStateError);
    expect(fixture.sample.requireCurrent, throwsStateError);
  });
  testClient('Text geometry belongs to actual Text, not normal width wrapper', (
    tester,
  ) async {
    final fixture = DocsPropsSurfaceFixture('text');
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    expect(fixture.surface.componentElement.component, isA<coui.Text>());
    expect(fixture.surface.geometry, same(fixture.surface.text));
  });
  testClient('TextBlock preset observes normal Builder output without replay', (
    tester,
  ) async {
    final fixture = DocsPropsSurfaceFixture(
      'text-block',
      props: {'presets': 'lead'},
    );
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    expect(fixture.surface.componentElement.component, isA<coui.TextBlock>());
    expect(fixture.normalSceneFactoryCalls, 1);
  });
  testClient('Text rejects an equal-valued foreign selected div wrapper', (
    tester,
  ) async {
    final fixture = DocsPropsSurfaceFixture('text');
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    await fixture.ready();
    final result = fixture.replaceSelectedWrapperAndReject();
    expect(result['cachedRejected'], true);
    expect(result['freshRejected'], true);
  });
  testClient('compound Chip remains unsupported and is never collapsed', (
    tester,
  ) async {
    final fixture = DocsPropsSurfaceFixture('chip', props: {'pair': 'true'});
    tester.pumpComponent(fixture.app);
    fixture.binding = tester.binding;
    addTearDown(tester.binding.detachRootComponent);
    expect(fixture.contract.supportsPlayground, false);
    // This is a declaration exclusion, not a successful selected owner bind.
    expect(
      () => fixture.contract.requireSupportedPlayground(),
      throwsStateError,
    );
  });
  for (final component in [
    'badge',
    'validation-badge',
    'chip',
    'outlined-container',
  ]) {
    testClient(
      '$component cached proof rejects equal-valued foreign primary Text',
      (tester) async {
        final fixture = DocsPropsSurfaceFixture(
          component,
          props: component == 'chip'
              ? {'pair': 'false', 'prefixLabel': 'prefix', 'removable': 'true'}
              : {},
        );
        tester.pumpComponent(fixture.app);
        fixture.binding = tester.binding;
        addTearDown(tester.binding.detachRootComponent);
        await fixture.ready();
        fixture.replacePrimaryText();
        expect(fixture.surface.requireCurrent, throwsStateError);
        expect(fixture.sample.requireCurrent, throwsStateError);
      },
    );
  }
}
