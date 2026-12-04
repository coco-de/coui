import 'package:docs_core/internal/preview/scenes.dart';
import 'package:docs_core/internal/preview/selection.dart';
import 'package:test/test.dart';

import '../../src/source/docs_capture_surface.dart';

DocsCaptureSurface _contract(
  String component, {
  Map<String, String> props = const {},
  String page = 'unrelated-page',
  String tag = 'Playground',
}) => DocsCaptureSurface(
  DocsScene(
    tag: tag,
    attributes: {'component': component},
    selections: [PreviewSelection.playground(component, props: props)],
    origins: ['synthetic-declaration:1'],
  ),
  sourceComponent: page,
);

void main() {
  for (final entry in <String, DocsSurfaceRecipe>{
    'button': DocsSurfaceRecipe.button,
    'badge': DocsSurfaceRecipe.badge,
    'validation-badge': DocsSurfaceRecipe.validationBadge,
    'chip': DocsSurfaceRecipe.chip,
    'outlined-container': DocsSurfaceRecipe.outlinedContainer,
    'label': DocsSurfaceRecipe.label,
    'text': DocsSurfaceRecipe.text,
    'text-block': DocsSurfaceRecipe.textBlock,
  }.entries) {
    test(
      'recipe dispatches original selection ${entry.key}, not page slug',
      () {
        final contract = _contract(entry.key);
        expect(contract.recipe, entry.value);
        expect(contract.supportsPlayground, true);
        expect(contract.unprovedReason, null);
        expect(contract.sourceComponent, 'unrelated-page');
        contract.requireSupportedPlayground();
      },
    );
  }
  test('Chip pair follows exact normal previewFlag semantics', () {
    expect(_contract('chip', props: {'pair': 'true'}).recipe, null);
    expect(
      _contract('chip', props: {'pair': 'true'}).unprovedReason,
      contains('pair'),
    );
    for (final value in ['false', 'yes', '1', '']) {
      expect(
        _contract('chip', props: {'pair': value}).recipe,
        DocsSurfaceRecipe.chip,
      );
    }
  });
  test('text-only recipes declare no paint capability', () {
    for (final component in ['label', 'text', 'text-block']) {
      expect(_contract(component).isTextOnly, true);
    }
    for (final component in [
      'button',
      'badge',
      'validation-badge',
      'chip',
      'outlined-container',
    ]) {
      expect(_contract(component).isTextOnly, false);
    }
  });
  test('other tags, demos, examples and multi-selection stay unproved', () {
    expect(_contract('badge', tag: 'Preview').recipe, null);
    for (final selections in [
      [
        PreviewSelection.attributes({'demo': 'badge/states'}),
      ],
      [
        PreviewSelection.attributes({
          'component': 'button',
          'example': 'default',
        }),
      ],
      [
        PreviewSelection.playground('badge'),
        PreviewSelection.playground('button'),
      ],
    ]) {
      final c = DocsCaptureSurface(
        DocsScene(
          tag: 'Playground',
          attributes: const {},
          selections: selections,
          origins: ['synthetic-unsupported:1'],
        ),
        sourceComponent: 'button',
      );
      expect(c.recipe, null);
      expect(c.supportsPlayground, false);
      expect(c.requireSupportedPlayground, throwsStateError);
    }
  });
  test('original Button requirement and scene identity remain strict', () {
    final c = _contract('button');
    expect(c.supportsButtonPlayground, true);
    c.requireButtonPlayground();
    expect(
      () => _contract('badge').requireButtonPlayground(),
      throwsStateError,
    );
    expect(() => c.requireCurrent(_contract('button').scene), throwsStateError);
  });
}
