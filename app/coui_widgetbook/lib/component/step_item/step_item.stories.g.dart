// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'step_item.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StepItem, StoryArgs<StepItem>>;
typedef _Scenario = StepItemScenario;
typedef _Defaults = StepItemDefaults;
typedef _Story = StepItemStory;
typedef _Args = StepItemInputArgs;
final StepItemComponent = Component<StepItem, StoryArgs<StepItem>>(
  name: kComponentMeta.name ?? 'StepItem',
  path: kComponentMeta.path ?? 'component/step_item',
  docsBuilder: kComponentMeta.docsBuilder,
  docComment:
      r'''One row of a step list — a status glyph, the step's title on one line,
and an optional note pinned to the end of the row.

The row [Steps] stacks with `variant: CoreStepsVariant.list`, public so
a screen can place rows one by one. Not `Stepper`'s step — that one
(`CoreStepItem`) is an input flow; this row only reports where a step
stands.

```dart
StepItem(
  title: 'Build',
  status: CoreStepStatus.done,
  trailing: '1m 12s',
)
```

The glyph is the [status]'s own (`CoreStepStatus.glyph`); its colour,
the title's and the trailing note's are the status row of
`CoreStepItemStyle.defaultsByStatus`. The title takes the space left
and ends with an ellipsis; the trailing note keeps its width at the end
of the row (the start in a right-to-left locale). The row fills the
width it is given.

A checklist entry adds a [description] under the title, a [stepNumber]
drawn in a circle in place of the glyph, and a card of its own:

```dart
StepItem(
  variant: CoreStepItemVariant.card,
  stepNumber: 2,
  title: 'Invite your team',
  description: 'They can comment right away.',
  status: CoreStepStatus.current,
  titleWraps: true,
  trailingAction: Button(
    size: CoreComponentSize.sm,
    onPressed: invite,
    child: const Text('Start'),
  ),
)
```

[trailingAction] sits after the trailing note and is the only part of the
row that takes presses. [titleWraps] lets a long title run onto more lines
instead of being cut.

A row on its own announces nothing beyond its text; inside a list
[Steps] marks it as a list entry.

`StepItem` is render-only — every colour / size / gap is pre-resolved
by [resolveStepItem] into a [ResolvedStepItem].''',
  stories: [
    $Default..$generatedName = 'Default',
    $Done..$generatedName = 'Done',
    $Current..$generatedName = 'Current',
    $Failed..$generatedName = 'Failed',
    $WithoutTrailing..$generatedName = 'WithoutTrailing',
    $LongTitle..$generatedName = 'LongTitle',
    $ChecklistCard..$generatedName = 'ChecklistCard',
    $ChecklistAction..$generatedName = 'ChecklistAction',
  ],
);
typedef StepItemScenario = Scenario<StepItem, StepItemInputArgs>;
typedef StepItemDefaults = Defaults<StepItem, StepItemInputArgs>;

class StepItemStory extends Story<StepItem, StepItemInputArgs> {
  StepItemStory({
    super.name,
    super.designLink,
    SetupBuilder<StepItem, StepItemInputArgs>? setup,
    super.modes,
    StepItemInputArgs? args,
    StoryWidgetBuilder<StepItem, StepItemInputArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? StepItemInputArgs(),
         builder: builder ?? defaults.builder!,
         setup: setup ?? defaults.setup!,
       );
}

class StepItemInputArgs extends StoryArgs<StepItem> {
  StepItemInputArgs({
    Arg<String>? title,
    Arg<CoreStepStatus>? status,
    Arg<String>? trailing,
    Arg<CoreStepItemVariant>? variant,
    Arg<String>? description,
    Arg<bool>? numbered,
    Arg<bool>? titleWraps,
    Arg<String>? action,
  }) : this.titleArg = $initArg('title', title, StringArg('Run tests'))!,
       this.statusArg = $initArg(
         'status',
         status,
         EnumArg<CoreStepStatus>(
           CoreStepStatus.defaultStatus,
           values: CoreStepStatus.values,
         ),
       )!,
       this.trailingArg = $initArg('trailing', trailing, StringArg('41s'))!,
       this.variantArg = $initArg(
         'variant',
         variant,
         EnumArg<CoreStepItemVariant>(
           CoreStepItemVariant.defaultVariant,
           values: CoreStepItemVariant.values,
         ),
       )!,
       this.descriptionArg = $initArg(
         'description',
         description,
         StringArg(''),
       )!,
       this.numberedArg = $initArg('numbered', numbered, BoolArg(false))!,
       this.titleWrapsArg = $initArg('titleWraps', titleWraps, BoolArg(false))!,
       this.actionArg = $initArg('action', action, StringArg(''))!;

  StepItemInputArgs.fixed({
    String title = 'Run tests',
    CoreStepStatus status = CoreStepStatus.defaultStatus,
    String trailing = '41s',
    CoreStepItemVariant variant = CoreStepItemVariant.defaultVariant,
    String description = '',
    bool numbered = false,
    bool titleWraps = false,
    String action = '',
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.statusArg = $initArg('status', Arg.fixed(status), null)!,
       this.trailingArg = $initArg('trailing', Arg.fixed(trailing), null)!,
       this.variantArg = $initArg('variant', Arg.fixed(variant), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.numberedArg = $initArg('numbered', Arg.fixed(numbered), null)!,
       this.titleWrapsArg = $initArg(
         'titleWraps',
         Arg.fixed(titleWraps),
         null,
       )!,
       this.actionArg = $initArg('action', Arg.fixed(action), null)!;

  final Arg<String> titleArg;

  final Arg<CoreStepStatus> statusArg;

  final Arg<String> trailingArg;

  final Arg<CoreStepItemVariant> variantArg;

  final Arg<String> descriptionArg;

  final Arg<bool> numberedArg;

  final Arg<bool> titleWrapsArg;

  final Arg<String> actionArg;

  String get title => titleArg.value;

  CoreStepStatus get status => statusArg.value;

  String get trailing => trailingArg.value;

  CoreStepItemVariant get variant => variantArg.value;

  String get description => descriptionArg.value;

  bool get numbered => numberedArg.value;

  bool get titleWraps => titleWrapsArg.value;

  String get action => actionArg.value;

  @override
  List<Arg?> get list => [
    titleArg,
    statusArg,
    trailingArg,
    variantArg,
    descriptionArg,
    numberedArg,
    titleWrapsArg,
    actionArg,
  ];
}
