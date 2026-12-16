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
    expect(registry.bindingsForCase(roleCase).single, same(binding));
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

  test('all 90 original cases retain all 140 ordered live declarations', () {
    final cases = _wholeRoster();
    requireOriginalVariantRowRoleCohort(cases);
    final registry = DocsOriginalButtonRoleRegistry(cases: cases);
    expect(registry.cases, hasLength(90));
    expect(registry.originalRequests, hasLength(140));
    expect(registry.supportedCases, hasLength(140));
    var requestIndex = 0;
    for (final (index, roleCase) in cases.indexed) {
      expect(registry.cases[index], same(roleCase));
      final declarations = registry.bindingsForCase(roleCase);
      expect(declarations, hasLength(roleCase.roles.length));
      for (final (roleIndex, recipe) in roleCase.roles.indexed) {
        final binding = registry.bindingForRole(roleCase, recipe);
        expect(declarations[roleIndex], same(binding));
        expect(registry.supportedCases[requestIndex], same(binding));
        expect(registry.originalRequests[requestIndex++], same(recipe.request));
        expect(binding.roleCase, same(roleCase));
        expect(binding.recipe, same(recipe));
        expect(binding.request, same(recipe.request));
        expect(binding.key, roleCase.originalKey);
        expect(binding.sourceRole, recipe.role);
      }
    }
    cases.clear();
    expect(registry.cases, hasLength(90));
    expect(registry.originalRequests, hasLength(140));
  });

  test('SizeSpec retains six exact requests in distinct role slots', () {
    final roleCase = originalRoleFixture('SizeSpec');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final bindings = registry.bindingsForCase(roleCase);
    expect(bindings, hasLength(6));
    expect(registry.bindingsForCase(roleCase), same(bindings));
    expect(bindings.map((binding) => binding.key).toSet(), {
      roleCase.originalKey,
    });
    expect(
      bindings.map((binding) => (binding.key, binding.sourceRole)).toSet(),
      hasLength(6),
    );
    expect(
      Set<DocsOriginalButtonRoleDeclaration>.identity()..addAll(bindings),
      hasLength(6),
    );
    for (final (index, binding) in bindings.indexed) {
      final recipe = roleCase.roles[index];
      expect(binding.roleCase, same(roleCase));
      expect(binding.recipe, same(recipe));
      expect(binding.request, same(recipe.request));
      expect(registry.originalRequests[index], same(recipe.request));
      expect(recipe.originalRequest, same(roleCase.originalRequest));
      expect(recipe.selection, same(roleCase.scene.selections[index]));
      expect(recipe.selectionIndex, index);
      expect(recipe.pathFromFrame, [index, 0]);
      expect(binding.sourceRole, 'size-row:$index.preview');
      expect(binding.request.key, roleCase.originalKey);
      expect(binding.request.descriptor, roleCase.originalRequest.descriptor);
      for (final other in bindings.where(
        (value) => !identical(value, binding),
      )) {
        expect(identical(binding.recipe, other.recipe), false);
        expect(identical(binding.request, other.request), false);
      }
      expect(registry.bindingForRole(roleCase, recipe), same(binding));
    }
    expect(
      () => registry.bindingForCase(roleCase),
      _error('DOCS_ORIGINAL_BUTTON_ROLE_AMBIGUOUS_DECLARATION'),
    );
    expect(registry.bindingsForCase(roleCase), same(bindings));
    expect(bindings.clear, throwsUnsupportedError);
    expect(() => bindings[0] = bindings[1], throwsUnsupportedError);
  });

  test('Card single-role lookup retains the original case and recipe', () {
    final roleCase = originalRoleFixture('Card');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final binding = registry.bindingForCase(roleCase);
    expect(registry.bindingsForCase(roleCase).single, same(binding));
    expect(binding.recipe, same(roleCase.roles.single));
    expect(binding.request, same(roleCase.roles.single.request));
    expect(binding.key, roleCase.originalKey);
    expect(binding.sourceRole, 'card-preview');
  });

  test('registry preserves supplied case order and immutable role order', () {
    final card = originalRoleFixture('Card');
    final sizes = originalRoleFixture('SizeSpec');
    final row = originalRoleFixture('VariantRow');
    final cases = [card, sizes, row];
    final registry = DocsOriginalButtonRoleRegistry(cases: cases);
    final bindings = registry.supportedCases;
    expect(registry.cases, orderedEquals(cases));
    expect(bindings.map((binding) => binding.roleCase), [
      card,
      for (var i = 0; i < 6; i++) sizes,
      row,
    ]);
    expect(bindings.map((binding) => binding.sourceRole), [
      'card-preview',
      for (var i = 0; i < 6; i++) 'size-row:$i.preview',
      'variant-primary.preview',
    ]);
    cases[0] = row;
    expect(registry.cases.first, same(card));
    expect(registry.supportedCases.first, same(bindings.first));
    expect(bindings.clear, throwsUnsupportedError);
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
        () => registry.bindingsForCase(copy),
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

  test('SizeSpec copied and foreign roles cannot alias retained slots', () {
    final roleCase = originalRoleFixture('SizeSpec');
    final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final bindings = registry.bindingsForCase(roleCase);
    final copy = DocsOriginalButtonRoleCase.fromJson(roleCase.toJson());
    final recipeCopies = DocsOriginalButtonRoleCase(
      originalRequest: roleCase.originalRequest,
      scene: roleCase.scene,
    ).roles;
    final foreignCase = originalRoleFixture('SizeSpec', theme: 'dark');
    final foreignRegistry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
    final foreignBindings = foreignRegistry.bindingsForCase(roleCase);
    expect(
      () => registry.bindingsForCase(copy),
      _error('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_DECLARATION'),
    );
    for (final (index, binding) in bindings.indexed) {
      expect(recipeCopies[index].declaration(), binding.recipe.declaration());
      for (final recipe in [recipeCopies[index], foreignCase.roles[index]]) {
        expect(
          () => registry.bindingForRole(roleCase, recipe),
          _error('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_DECLARATION'),
        );
      }
      expect(
        () => registry.requireBinding(foreignBindings[index]),
        _error('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_REGISTRY'),
      );
      registry.requireBinding(binding);
    }
    expect(registry.bindingsForCase(roleCase), same(bindings));
  });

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

  for (final tag in ['SizeSpec', 'Card']) {
    test('$tag lookup retires all roles after an original input change', () {
      final roleCase = originalRoleFixture(tag);
      final registry = DocsOriginalButtonRoleRegistry(cases: [roleCase]);
      final bindings = registry.bindingsForCase(roleCase);
      final history = [for (final binding in bindings) binding.declaration()];
      final label = roleCase.scene.attributes['label'];
      roleCase.scene.attributes['label'] = 'changed-after-declaration';
      try {
        expect(
          () => registry.bindingsForCase(roleCase),
          _error('DOCS_ORIGINAL_BUTTON_ROLE_CHANGED'),
        );
      } finally {
        if (label == null) {
          roleCase.scene.attributes.remove('label');
        } else {
          roleCase.scene.attributes['label'] = label;
        }
      }
      expect(
        () => registry.bindingsForCase(roleCase),
        _error('DOCS_ORIGINAL_BUTTON_ROLE_CHANGED'),
      );
      for (final (index, binding) in bindings.indexed) {
        expect(
          () => registry.bindingForRole(roleCase, binding.recipe),
          _error('DOCS_ORIGINAL_BUTTON_ROLE_CHANGED'),
        );
        registry.requireBindingIdentity(binding);
        expect(binding.declaration(), history[index]);
      }
    });
  }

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
