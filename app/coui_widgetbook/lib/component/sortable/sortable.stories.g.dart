// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'sortable.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<SortableDemo, StoryArgs<SortableDemo>>;
typedef _Scenario = SortableDemoScenario;
typedef _Defaults = SortableDemoDefaults;
typedef _Story = SortableDemoStory;
typedef _Args = SortableDemoArgs;
final SortableDemoComponent = Component<SortableDemo, StoryArgs<SortableDemo>>(
  name: kComponentMeta.name ?? 'SortableDemo',
  path: kComponentMeta.path ?? 'component/sortable',
  docsBuilder: kComponentMeta.docsBuilder,
  docComment: r'''Interactive demo host for [Sortable] stories.

Owns the item list so drag-reordering persists. The list rebuilds
whenever the [itemCount] knob changes, and is made anew when [axis]
changes — the drag's direction lock is set when the list is first built.''',
  stories: [
    $Default..$generatedName = 'Default',
    $Tiles..$generatedName = 'Tiles',
  ],
);
typedef SortableDemoScenario = Scenario<SortableDemo, SortableDemoArgs>;
typedef SortableDemoDefaults = Defaults<SortableDemo, SortableDemoArgs>;

class SortableDemoStory extends Story<SortableDemo, SortableDemoArgs> {
  SortableDemoStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    SortableDemoArgs? args,
    StoryWidgetBuilder<SortableDemo, SortableDemoArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? SortableDemoArgs(),
         builder:
             builder ??
             (context, args) => SortableDemo(
               key: args.key,
               itemCount: args.itemCount,
               axis: args.axis,
               columns: args.columns,
               dragActivation: args.dragActivation,
               showHandles: args.showHandles,
             ),
       );
}

class SortableDemoArgs extends StoryArgs<SortableDemo> {
  SortableDemoArgs({
    Arg<Key?>? key,
    Arg<int>? itemCount,
    Arg<CoreSortableAxis>? axis,
    Arg<int?>? columns,
    Arg<CoreSortableDragActivation>? dragActivation,
    Arg<bool>? showHandles,
  }) : this.keyArg = $initArg('key', key, null),
       this.itemCountArg = $initArg(
         'itemCount',
         itemCount,
         IntArg(_kDefaultItemCount),
       )!,
       this.axisArg = $initArg(
         'axis',
         axis,
         EnumArg<CoreSortableAxis>(
           CoreSortableContract.defaultAxis,
           values: CoreSortableAxis.values,
         ),
       )!,
       this.columnsArg = $initArg('columns', columns, NullableIntArg(null))!,
       this.dragActivationArg = $initArg(
         'dragActivation',
         dragActivation,
         EnumArg<CoreSortableDragActivation>(
           CoreSortableContract.defaultDragActivation,
           values: CoreSortableDragActivation.values,
         ),
       )!,
       this.showHandlesArg = $initArg(
         'showHandles',
         showHandles,
         BoolArg(true),
       )!;

  SortableDemoArgs.fixed({
    Key? key,
    int itemCount = _kDefaultItemCount,
    CoreSortableAxis axis = CoreSortableContract.defaultAxis,
    int? columns = null,
    CoreSortableDragActivation dragActivation =
        CoreSortableContract.defaultDragActivation,
    bool showHandles = true,
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.itemCountArg = $initArg('itemCount', Arg.fixed(itemCount), null)!,
       this.axisArg = $initArg('axis', Arg.fixed(axis), null)!,
       this.columnsArg = $initArg(
         'columns',
         columns == null ? null : Arg.fixed(columns),
         null,
       ),
       this.dragActivationArg = $initArg(
         'dragActivation',
         Arg.fixed(dragActivation),
         null,
       )!,
       this.showHandlesArg = $initArg(
         'showHandles',
         Arg.fixed(showHandles),
         null,
       )!;

  final Arg<Key?>? keyArg;

  final Arg<int> itemCountArg;

  final Arg<CoreSortableAxis> axisArg;

  final Arg<int?>? columnsArg;

  final Arg<CoreSortableDragActivation> dragActivationArg;

  final Arg<bool> showHandlesArg;

  Key? get key => keyArg?.value;

  int get itemCount => itemCountArg.value;

  CoreSortableAxis get axis => axisArg.value;

  int? get columns => columnsArg?.value;

  CoreSortableDragActivation get dragActivation => dragActivationArg.value;

  bool get showHandles => showHandlesArg.value;

  @override
  List<Arg?> get list => [
    keyArg,
    itemCountArg,
    axisArg,
    columnsArg,
    dragActivationArg,
    showHandlesArg,
  ];
}
