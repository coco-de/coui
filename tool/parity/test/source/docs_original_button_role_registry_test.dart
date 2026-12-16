import 'package:test/test.dart';

import '../../src/source/docs_original_button_role.dart';
import '../../src/source/docs_original_button_role_registry.dart';
import '../fixtures/docs_original_button_role_fixture.dart';

List<DocsOriginalButtonRoleCase> _wholeRoster() => [
  for (final tag in ['SizeSpec', 'Card', 'VariantRow'])
    for (final name
        in tag == 'VariantRow'
            ? kOriginalButtonVariantRowReferences.keys
            : ['primary'])
      for (final theme in ['light', 'dark'])
        for (final style in [
          'defaultStyle',
          'liquidGlass',
          'neoBrutalism',
          'claymorphism',
          'neumorphism',
        ])
          originalRoleFixture(
            tag,
            variantName: name,
            theme: theme,
            style: style,
          ),
];

Matcher _error(String marker) => throwsA(
  isA<StateError>().having((error) => error.message, 'marker', marker),
);

void main() {
  test('one realm retains its exact prefactory case, recipe and request', () {
    final roleCase = originalRoleFixture('VariantRow');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final binding = registry.bindingForCase(roleCase);
    expect(registry.cases.single, same(roleCase));
    expect(binding.roleCase, same(roleCase));
    expect(binding.recipe, same(roleCase.roles.single));
    expect(binding.request, same(roleCase.roles.single.request));
    expect(registry.originalRequests.single, same(binding.request));
    expect(binding.key, roleCase.originalKey);
    expect(binding.request.descriptor, roleCase.originalRequest.descriptor);
    expect(binding.sourceRole, 'variant-primary.preview');
    expect(
      registry.bindingForRole(roleCase, roleCase.roles.single),
      same(binding),
    );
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
      expect(binding.declaration()[gate], false);
    }
    expect(registry.cases.clear, throwsUnsupportedError);
    expect(registry.originalRequests.clear, throwsUnsupportedError);
  });

  test('all 90 original cases and 140 roles survive 70 live declarations', () {
    final cases = _wholeRoster();
    requireOriginalVariantRowRoleCohort(cases);
    final registry = DocsOriginalButtonRoleRegistry(cases: cases);
    expect(registry.cases, hasLength(90));
    expect(registry.originalRequests, hasLength(140));
    expect(registry.supportedCases, hasLength(70));
    var requestIndex = 0;
    for (final (index, roleCase) in cases.indexed) {
      expect(registry.cases[index], same(roleCase));
      for (final recipe in roleCase.roles) {
        expect(registry.originalRequests[requestIndex++], same(recipe.request));
        if (roleCase.scene.tag == 'VariantRow') {
          final binding = registry.bindingForRole(roleCase, recipe);
          expect(binding.roleCase, same(roleCase));
          expect(binding.recipe, same(recipe));
          expect(binding.request, same(recipe.request));
          expect(binding.key, roleCase.originalKey);
          expect(binding.sourceRole, recipe.role);
        } else {
          expect(
            () => registry.bindingForRole(roleCase, recipe),
            _error('DOCS_ORIGINAL_BUTTON_ROLE_UNSUPPORTED_ORIGIN'),
          );
        }
      }
    }
    cases.clear();
    expect(registry.cases, hasLength(90));
    expect(registry.originalRequests, hasLength(140));
  });

  test(
    'equal copied cases and recipes never enroll in the retained registry',
    () {
      final roleCase = originalRoleFixture('VariantRow');
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
      final recipeCopy = DocsOriginalButtonRoleCase(
        originalRequest: roleCase.originalRequest,
        scene: roleCase.scene,
      ).roles.single;
      expect(copy.toJson(), roleCase.toJson());
      expect(recipeCopy.declaration(), roleCase.roles.single.declaration());
      expect(
        () => registry.bindingForCase(copy),
        _error('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_DECLARATION'),
      );
      expect(
        () => registry.bindingForRole(roleCase, recipeCopy),
        _error('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_DECLARATION'),
      );
      final foreign = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      expect(
        () => registry.requireBinding(foreign.bindingForCase(roleCase)),
        _error('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_REGISTRY'),
      );
      registry.requireBinding(registry.bindingForCase(roleCase));
    },
  );

  test(
    'changed role inputs retire permanently while declaration data survives',
    () {
      final roleCase = originalRoleFixture('VariantRow');
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final binding = registry.bindingForCase(roleCase);
      final before = binding.declaration();
      final name = roleCase.scene.attributes['name'];
      roleCase.scene.attributes['name'] = 'changed-after-declaration';
      try {
        expect(
          () => registry.requireBinding(binding),
          _error('DOCS_ORIGINAL_BUTTON_ROLE_CHANGED'),
        );
      } finally {
        roleCase.scene.attributes['name'] = name!;
      }
      expect(
        () => registry.requireBinding(binding),
        _error('DOCS_ORIGINAL_BUTTON_ROLE_CHANGED'),
      );
      registry.requireBindingIdentity(binding);
      expect(binding.declaration(), before);
    },
  );

  test('registry rejects empty and duplicate original roster entries', () {
    expect(
      () => DocsOriginalButtonRoleRegistry(cases: []),
      throwsFormatException,
    );
    final roleCase = originalRoleFixture('VariantRow');
    expect(
      () => DocsOriginalButtonRoleRegistry(cases: [roleCase, roleCase]),
      throwsFormatException,
    );
  });
}
