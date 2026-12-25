// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'coach_mark.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<CoachMark, StoryArgs<CoachMark>>;
typedef _Scenario = CoachMarkScenario;
typedef _Defaults = CoachMarkDefaults;
typedef _Story = CoachMarkStory;
typedef _Args = CoachMarkInputArgs;
final CoachMarkComponent = Component<CoachMark, StoryArgs<CoachMark>>(
  name: kComponentMeta.name ?? 'CoachMark',
  path: kComponentMeta.path ?? 'component/coach_mark',
  docsBuilder: kComponentMeta.docsBuilder,
  docComment:
      r'''A card that points at one control on the screen and explains it — one stop
of a product tour or an onboarding tutorial.

```dart
CoachMark(
  stepLabel: '1 of 3',
  title: 'Pick a template',
  description: 'Start from a template and change only what you need.',
  arrowSide: CoreCoachMarkArrowSide.top,
  leadingAction: Button(
    variant: CoreButtonVariant.ghost,
    onPressed: skip,
    child: const Text('Skip'),
  ),
  trailingAction: Button(onPressed: next, child: const Text('Next')),
  onDismiss: skip,
)
```

The card grows with its text and never cuts it; two actions that no longer
fit side by side wrap onto two lines. The arrow adds its own depth to the
widget's size on [arrowSide], so a host lines up the arrow's tip, not the
card's edge, with the target.

With [expanded] `false` the card folds to one row — step label over title,
[trailingAction] beside them. Keep passing [description] and
[leadingAction]: they are left out until the card is expanded again, and
[trailingAction] keeps its state and its focus across the change.

The card does not place itself and draws no scrim. Put it over the page in
a `Stack` or an `Overlay`, above a [CoachMarkSpotlight].

It is announced as a dialog named by [title], and stays non-modal: it does
not take the focus or trap it, so the reader can still use the control it
points at. Move the focus into the card yourself when a tour starts from
the keyboard — `Escape` calls [onDismiss] only while focus is inside.

`CoachMark` is render-only — every colour / size / gap is pre-resolved by
[resolveCoachMark] into a [ResolvedCoachMark].''',
  stories: [
    $Default..$generatedName = 'Default',
    $WithoutArrow..$generatedName = 'WithoutArrow',
    $LongText..$generatedName = 'LongText',
    $Collapsed..$generatedName = 'Collapsed',
    $Spotlight..$generatedName = 'Spotlight',
  ],
);
typedef CoachMarkScenario = Scenario<CoachMark, CoachMarkInputArgs>;
typedef CoachMarkDefaults = Defaults<CoachMark, CoachMarkInputArgs>;

class CoachMarkStory extends Story<CoachMark, CoachMarkInputArgs> {
  CoachMarkStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    CoachMarkInputArgs? args,
    StoryWidgetBuilder<CoachMark, CoachMarkInputArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? CoachMarkInputArgs(),
         builder: builder ?? defaults.builder!,
       );
}

class CoachMarkInputArgs extends StoryArgs<CoachMark> {
  CoachMarkInputArgs({
    Arg<String>? stepLabel,
    Arg<String>? title,
    Arg<String>? description,
    Arg<CoreCoachMarkArrowSide>? arrowSide,
    Arg<bool>? hasLeadingAction,
    Arg<bool>? expanded,
  }) : this.stepLabelArg = $initArg(
         'stepLabel',
         stepLabel,
         StringArg('1 of 3'),
       )!,
       this.titleArg = $initArg('title', title, StringArg('Pick a template'))!,
       this.descriptionArg = $initArg(
         'description',
         description,
         StringArg('Start from a template and change only what you need.'),
       )!,
       this.arrowSideArg = $initArg(
         'arrowSide',
         arrowSide,
         EnumArg<CoreCoachMarkArrowSide>(
           CoreCoachMarkArrowSide.top,
           values: CoreCoachMarkArrowSide.values,
         ),
       )!,
       this.hasLeadingActionArg = $initArg(
         'hasLeadingAction',
         hasLeadingAction,
         BoolArg(true),
       )!,
       this.expandedArg = $initArg('expanded', expanded, BoolArg(true))!;

  CoachMarkInputArgs.fixed({
    String stepLabel = '1 of 3',
    String title = 'Pick a template',
    String description = 'Start from a template and change only what you need.',
    CoreCoachMarkArrowSide arrowSide = CoreCoachMarkArrowSide.top,
    bool hasLeadingAction = true,
    bool expanded = true,
  }) : this.stepLabelArg = $initArg('stepLabel', Arg.fixed(stepLabel), null)!,
       this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.arrowSideArg = $initArg('arrowSide', Arg.fixed(arrowSide), null)!,
       this.hasLeadingActionArg = $initArg(
         'hasLeadingAction',
         Arg.fixed(hasLeadingAction),
         null,
       )!,
       this.expandedArg = $initArg('expanded', Arg.fixed(expanded), null)!;

  final Arg<String> stepLabelArg;

  final Arg<String> titleArg;

  final Arg<String> descriptionArg;

  final Arg<CoreCoachMarkArrowSide> arrowSideArg;

  final Arg<bool> hasLeadingActionArg;

  final Arg<bool> expandedArg;

  String get stepLabel => stepLabelArg.value;

  String get title => titleArg.value;

  String get description => descriptionArg.value;

  CoreCoachMarkArrowSide get arrowSide => arrowSideArg.value;

  bool get hasLeadingAction => hasLeadingActionArg.value;

  bool get expanded => expandedArg.value;

  @override
  List<Arg?> get list => [
    stepLabelArg,
    titleArg,
    descriptionArg,
    arrowSideArg,
    hasLeadingActionArg,
    expandedArg,
  ];
}
