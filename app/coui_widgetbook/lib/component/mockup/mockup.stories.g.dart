// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'mockup.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<MockupInspectorExample, StoryArgs<MockupInspectorExample>>;
typedef _Scenario = MockupInspectorExampleScenario;
typedef _Defaults = MockupInspectorExampleDefaults;
typedef _Story = MockupInspectorExampleStory;
typedef _Args = MockupInspectorExampleArgs;
final MockupInspectorExampleComponent =
    Component<MockupInspectorExample, StoryArgs<MockupInspectorExample>>(
      name: kComponentMeta.name ?? 'MockupInspectorExample',
      path: kComponentMeta.path ?? 'component/mockup',
      docsBuilder: kComponentMeta.docsBuilder,
      docComment:
          r'''Inspect one preview window and reproduce its settings in Dart.''',
      stories: [$Inspector..$generatedName = 'Inspector'],
    );
typedef MockupInspectorExampleScenario =
    Scenario<MockupInspectorExample, MockupInspectorExampleArgs>;
typedef MockupInspectorExampleDefaults =
    Defaults<MockupInspectorExample, MockupInspectorExampleArgs>;

class MockupInspectorExampleStory
    extends Story<MockupInspectorExample, MockupInspectorExampleArgs> {
  MockupInspectorExampleStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    MockupInspectorExampleArgs? args,
    StoryWidgetBuilder<MockupInspectorExample, MockupInspectorExampleArgs>?
    builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? MockupInspectorExampleArgs(),
         builder:
             builder ??
             (context, args) => MockupInspectorExample(key: args.key),
       );
}

class MockupInspectorExampleArgs extends StoryArgs<MockupInspectorExample> {
  MockupInspectorExampleArgs({Arg<Key?>? key})
    : this.keyArg = $initArg('key', key, null);

  MockupInspectorExampleArgs.fixed({Key? key})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null);

  final Arg<Key?>? keyArg;

  Key? get key => keyArg?.value;

  @override
  List<Arg?> get list => [keyArg];
}
