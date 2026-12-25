import 'package:coui_flutter/coui_flutter.dart';
import 'package:widgetbook/widgetbook.dart';

part 'coach_mark.stories.g.dart';

/// Knob input for [CoachMark] stories.
class CoachMarkInput {
  /// Creates a [CoachMarkInput].
  const CoachMarkInput({
    this.stepLabel = '1 of 3',
    this.title = 'Pick a template',
    this.description = 'Start from a template and change only what you need.',
    this.arrowSide = CoreCoachMarkArrowSide.top,
    this.hasLeadingAction = true,
    this.expanded = true,
  });

  /// Short note above the title — hidden when empty.
  final String stepLabel;

  /// The card's title.
  final String title;

  /// Explanation under the title — hidden when empty.
  final String description;

  /// The card edge the arrow grows from.
  final CoreCoachMarkArrowSide arrowSide;

  /// Whether the quiet action at the start is drawn.
  final bool hasLeadingAction;

  /// Whether the whole card is drawn, or one row of it.
  final bool expanded;
}

/// Builds a [CoachMark] from [args].
CoachMark _card(_Args args) => CoachMark(
  stepLabel: args.stepLabel.isEmpty ? null : args.stepLabel,
  title: args.title,
  description: args.description.isEmpty ? null : args.description,
  expanded: args.expanded,
  arrowSide: args.arrowSide,
  leadingAction: args.hasLeadingAction
      ? Button(
          variant: CoreButtonVariant.ghost,
          size: CoreComponentSize.sm,
          onPressed: () {},
          child: const Text('Skip'),
        )
      : null,
  trailingAction: Button(
    size: CoreComponentSize.sm,
    onPressed: () {},
    child: const Text('Next'),
  ),
);

/// Navigation metadata for the CoachMark component.
const kComponentMeta = ComponentMeta(name: 'CoachMark', path: 'overlay');

/// Story metadata for [CoachMark].
const kMeta = Meta(CoachMark.new, argsType: CoachMarkInput.new);

/// Default builder mapping [CoachMarkInput] args to a [CoachMark].
final CoachMarkDefaults defaults = _Defaults(
  builder: (context, args) => _card(args),
);

/// A card whose target sits above it. Walk the arrow knob through every edge.
final $Default = _Story();

/// No arrow and a single action, which keeps the end of the row.
final $WithoutArrow = _Story(
  name: 'Without Arrow',
  args: _Args(
    arrowSide: EnumArg(
      CoreCoachMarkArrowSide.none,
      values: CoreCoachMarkArrowSide.values,
    ),
    hasLeadingAction: BoolArg(false),
  ),
);

/// Text that takes several lines — the card grows and cuts nothing.
final $LongText = _Story(
  name: 'Long Text',
  args: _Args(
    title: StringArg('Pick the template that is closest to what you need'),
    description: StringArg(
      'You can switch to another one at any time, and everything you have '
      'already written stays where it is.',
    ),
  ),
);

/// One row — label, title and the trailing action — while the step is done.
final $Collapsed = _Story(args: _Args(expanded: BoolArg(false)));

/// The card over a spotlight — everything but the button is dimmed.
final $Spotlight = _Story(
  setup: (context, child, args) => _SpotlightStage(child: child),
);

/// A small page with one button to point at.
class _SpotlightStage extends StatelessWidget {
  const _SpotlightStage({required this.child});

  static const _target = Rect.fromLTWH(104, 16, 144, 40);

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 352,
    height: 280,
    child: Stacks(
      children: [
        Position(
          left: _target.left,
          top: _target.top,
          width: _target.width,
          height: _target.height,
          child: Button(onPressed: () {}, child: const Text('New project')),
        ),
        const Position.fill(child: CoachMarkSpotlight(target: _target)),
        Position(
          left: 16,
          top: _target.bottom + CoreSpace.space8,
          child: child,
        ),
      ],
    ),
  );
}
