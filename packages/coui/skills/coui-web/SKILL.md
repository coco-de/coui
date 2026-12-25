---
name: coui-web
description: Build UI with CoUI in a Jaspr web app, using the coui_web package. Shows how to set the app up, indexes every CoUI component with a one-line summary, and routes to a reference that holds the examples its documentation page runs. Use when adding, choosing or wiring a CoUI component in a Jaspr web app.
---

# CoUI for Jaspr

> CoUI is a cross-platform UI component library for Dart: the same components, with the same named-properties API and the same design tokens, render on Flutter (mobile/desktop) and on the web via Jaspr.

This skill covers `coui_web`. For a Flutter app, use the `coui-flutter` skill.

- Import one barrel: `package:coui_web/coui_web.dart`.
- Visual overrides go through a single `xxxStyle: CoreXxxStyle?` parameter per component; semantic choices such as `variant` and `size` are plain parameters.
- The linked documentation pages are written in Korean; component names, parameters and code samples are English.

## How to use this skill

1. Set the app up once, as shown under Setup.
2. Find the component under Components. Each line gives its name and what it is for.
3. Open its reference under `references/`. It holds the examples that the documentation page runs, each with the imports of its file.
4. Write code with the names you find there. Do not guess a class name. If the reference does not show what you need, read the documentation page it links to.

## Setup

The code of the [quick start](https://coui.cocode.im/getting-started), in the order of its steps.

```bash
dart pub add coui_web
```

`app.dart`

```dart
class App extends StatelessComponent {
  const App({super.key});
  @override
  Component build(BuildContext context) {
    return CoUIWeb(
      theme: ThemeData.coui,
      child: const HomePage(),
    );
  }
}
```

`head.dart`

```dart
final config = ThemeConfig.defaults();
final head = [
  Component.element(
    tag: 'script',
    attributes: {'src': 'https://cdn.tailwindcss.com/3.4.17'},
  ),
  Component.element(tag: 'script', children: [RawText(config.tailwindConfig)]),
  Component.element(tag: 'style', children: [RawText(config.cssVariables)]),
];
```

`home_page.dart`

```dart
Button(
  variant: CoreButtonVariant.primary,
  onPressed: save,
  child: Text('저장하기'),
)
```

## Guides

- [Overview](https://coui.cocode.im/overview): What CoUI does and how these docs are organized
- [Quick start](https://coui.cocode.im/getting-started): Install CoUI, wrap the app root and render a first component
- [Design principles](https://coui.cocode.im/principles): Why the API is shaped the way it is, and what that changes in your code
- [Accessibility](https://coui.cocode.im/accessibility): What CoUI guarantees across every component, and where each component documents its own behavior
- [Theming](https://coui.cocode.im/guides/theming)
- [Surface styles](https://coui.cocode.im/guides/surface-styles)
- [Cross-platform](https://coui.cocode.im/guides/cross-platform)
- [State control](https://coui.cocode.im/guides/state)
- [Glossary](https://coui.cocode.im/guides/glossary)
- [Design tokens](https://coui.cocode.im/tokens/overview): Shared coui_core tokens: color, typography, spacing, shape, effects, layering and motion
- [Colors](https://coui.cocode.im/guides/colors)
- [Typography](https://coui.cocode.im/guides/typography)
- [Icons](https://coui.cocode.im/guides/icons)
- [Layout](https://coui.cocode.im/guides/layout)
- [Shape](https://coui.cocode.im/guides/shape)
- [Shadows and effects](https://coui.cocode.im/guides/effect)
- [Motion](https://coui.cocode.im/guides/animation)
- [Layers](https://coui.cocode.im/guides/layering)

## Components

### Control

Buttons, toggles, and interactive controls.

- [Button](references/button.md): Clickable button
- [Command](references/command.md): Command palette
- [FAB](references/fab.md): Floating action button
- [Hover](references/hover.md): Hover effect wrapper
- [ThemeController](references/theme-controller.md): Theme picker swatches
- [Filter](references/filter.md): Segmented filter control
- [ToggleGroup](references/toggle-group.md): Grouped toggle with a raised chosen segment
- [CommandSearch](references/command-search.md): Command palette trigger

### Form

Form inputs and data entry components.

- [TextField](references/text-field.md): Text input field
- [TextArea](references/text-area.md): Multi-line text
- [RichEditor](references/rich-editor.md): Markdown post / comment composer
- [Select](references/select.md): Dropdown select
- [Checkbox](references/checkbox.md): Select one or more options, with an indeterminate state
- [Toggle](references/toggle.md): On/off toggle
- [Slider](references/slider.md): Range slider
- [DatePicker](references/date-picker.md): Date selector
- [TimePicker](references/time-picker.md): Hour, minute, and second picker
- [ColorPicker](references/color-picker.md): Pick and edit a color
- [AutoComplete](references/autocomplete.md): Auto-suggestions
- [InputOtp](references/input-otp.md): OTP input
- [RadioGroup](references/radio-group.md): Radio selection
- [MultipleChoice](references/multiple-choice.md): Single-select option group
- [StarRating](references/star-rating.md): Star rating
- [Range](references/range.md): Dual-handle range slider
- [ItemPicker](references/item-picker.md): Searchable item picker
- [MultiAnswerCard](references/multi-answer-card.md): Selectable answer card
- [OptionItem](references/option-item.md): One choosable row of a list of options — a check for single, a checkbox for multiple
- [OptionList](references/option-list.md): Option list — OptionItems stacked in one column
- [BottomSheet](references/bottom-sheet.md): Bottom sheet — the panel that rises from the bottom of a phone screen: handle, title, content and a bottom bar
- [FormattedInput](references/formatted-input.md): Masked / segmented input
- [NumberInput](references/number-input.md): Stepper-style number field
- [ObjectInput](references/object-input.md): Key-value field input
- [PhoneInput](references/phone-input.md): Phone number
- [ChipInput](references/chip-input.md): Tag input
- [SwitchField](references/switch-field.md): Switch toggle
- [Drag](references/drag.md): Drag, drop and reorder primitives
- [Sortable](references/sortable.md): Drag to reorder
- [Fieldset](references/fieldset.md): Field grouping
- [FileInput](references/file-input.md): File upload
- [Form](references/form.md): Form container
- [FormLabel](references/form-label.md): Form field label
- [FormField](references/form-field.md): Form field wrapper (used inside Form)
- [Formatter](references/formatter.md): Input formatter factories
- [Validated](references/validated.md): Validation ring wrapper
- [ValidatorHint](references/validator-hint.md): Validation message

### Display

Content and data display components.

- [Avatar](references/avatar.md): User avatar
- [Badge](references/badge.md): Status badge
- [Tag](references/tag.md): Category tag
- [Progress](references/progress.md): Progress bar
- [Calendar](references/calendar.md): Calendar view
- [Banner](references/banner.md): Banner message
- [Carousel](references/carousel.md): Image carousel
- [CarouselBanner](references/carousel-banner.md): Promotional strip for a banner carousel
- [Chat](references/chat.md): Chat bubbles
- [Chip](references/chip.md): Info chip
- [ChipGroup](references/chip-group.md): Selectable chip group
- [CodeDiff](references/code-diff.md): Line-by-line code diff
- [Diff](references/diff.md): Before/after split-view
- [CodeSnippet](references/code-snippet.md): Code display
- [Divider](references/divider.md): Content divider
- [DotIndicator](references/dot-indicator.md): Dot indicator
- [EmptyState](references/empty-state.md): Empty placeholder
- [Indicator](references/indicator.md): Corner badge wrapper
- [Kbd](references/kbd.md): Keyboard key
- [Label](references/label.md): Form field label
- [NumberTicker](references/number-ticker.md): Animated number
- [AspectRatioBox](references/aspect-ratio-box.md): Fixed width:height container
- [Skeleton](references/skeleton.md): Loading skeleton
- [LoadingRegion](references/loading-region.md): Announces loading once for an area
- [Stat](references/stat.md): Statistics
- [Status](references/status.md): Status indicator
- [Countdown](references/countdown.md): Count down timer
- [DescriptionCard](references/description-card.md): Card summarizing label/value metadata
- [Loading](references/loading.md): Loading spinner
- [HoverGallery](references/hover-gallery.md): Hover gallery
- [ValidationBadge](references/validation-badge.md): Validation status
- [Tracker](references/tracker.md): Status tracker
- [CategoryBreakdown](references/category-breakdown.md): Category share — bars or donut
- [TrendChart](references/trend-chart.md): Time-series trend chart
- [Mockup](references/mockup.md): Device, foldable, desktop and browser preview frames
- [MockupBrowser](references/mockup-browser.md): Browser and app window frame
- [MockupCode](references/mockup-code.md): Code editor frame
- [MockupDevice](references/mockup-device.md): Phone and tablet bezel frame
- [MockupFoldable](references/mockup-foldable.md): Folding device frame with an adjustable fold angle
- [Timeline](references/timeline.md): Event timeline
- [Swap](references/swap.md): Swap animation
- [DisclosureBadge](references/disclosure-badge.md): Static badge stating whether a source can be opened now

### Layout

Structure, containers, and layout components.

- [Accordion](references/accordion.md): Expandable sections
- [Collapsible](references/collapsible.md): Collapsible panel
- [Disclosure](references/disclosure.md): Native <details> section that opens without JavaScript
- [Card](references/card.md): Slot-based content card
- [CardImage](references/card-image.md): Card with an image plus title/subtitle
- [Table](references/table.md): Data table
- [Stepper](references/stepper.md): Step indicator
- [Steps](references/steps.md): Steps display
- [StepItem](references/step-item.md): One step row — the unit Steps (list) stacks
- [Tree](references/tree.md): Tree view
- [Resizable](references/resizable.md): Resizable panel
- [ScrollArea](references/scroll-area.md): Styled scrollable viewport
- [FadeScroll](references/fade-scroll.md): Scroll edge fade wrapper
- [ScrollableClient](references/scrollable-client.md): 2D scrollable viewport with offset-aware builder
- [OverflowMarquee](references/overflow-marquee.md): Scrolling marquee for overflow text
- [Stacks](references/stack-layout.md): Layered children with per-layer offset
- [StageContainer](references/stage-container.md): Responsive container with breakpoint padding
- [Window](references/window.md): Window manager with drag, resize, and snap
- [WindowPanel](references/window-panel.md): Window-style panel with title bar + controls
- [DraggablePanel](references/draggable-panel.md): Floating, draggable, edge-docking tool palette
- [Join](references/join.md): Join elements
- [Basic](references/basic.md): Slot-based row layout
- [Frame](references/frame.md): Layout primitive mirroring a Figma frame 1:1
- [Hidden](references/hidden.md): Collapse toggle wrapper with fade + size animation
- [Listing](references/listing.md): Row-based list container with smart column grow
- [SwipeActions](references/swipe-actions.md): List row that reveals actions when swiped sideways
- [Gap](references/gap.md): Spacing utility
- [Mask](references/mask.md): Clip content to a shape
- [MediaQuery](references/media-query.md): Responsive visibility by breakpoint
- [Breakpoint](references/breakpoint.md): Current viewport tier accessor (mobile/tablet/desktop)
- [ResponsiveContainer](references/responsive-container.md): Centred, max-width layout wrapper
- [ResponsiveGrid](references/responsive-grid.md): CSS-Grid-based responsive grid with col/row span
- [ResponsiveRowColumn](references/responsive-row-column.md): Row↔Column layout that flips at a breakpoint tier
- [Scaffold](references/scaffold.md): Screen layout structure
- [PageHeader](references/page-header.md): Page head — eyebrow, title and actions
- [PanelHeader](references/panel-header.md): Panel head — a title and one trailing action
- [BottomActionBar](references/bottom-action-bar.md): Bottom action bar — the primary and secondary actions at the foot of a screen

### Navigation

Navigation and wayfinding components.

- [AppBar](references/app-bar.md): Application bar with leading / title / trailing clusters
- [Dock](references/dock.md): Bottom navigation bar
- [Tabs](references/tabs.md): Tab navigation
- [TabPane](references/tab-pane.md): Tabbed content panels
- [NavigationBar](references/navigation-bar.md): Bottom nav bar
- [NavigationBarItem](references/navigation-bar-item.md): Navigation item — one sidebar row, usable outside the bar
- [Sidebar](references/sidebar.md): Sidebar — side navigation with identity, search, rows and the account
- [Breadcrumb](references/breadcrumb.md): Breadcrumb trail
- [Pagination](references/pagination.md): Page navigation
- [Switcher](references/switcher.md): View switcher
- [IndexedSwitcher](references/indexed-switcher.md): Destination switcher that keeps every view

### Menu

Menus and contextual actions.

- [Menu](references/menu.md): Menu list
- [MenuItem](references/menu-item.md): A single menu row — the unit Menu and Select lay out
- [ContextMenu](references/context-menu.md): Right-click menu
- [DropdownMenu](references/dropdown-menu.md): Dropdown actions
- [Menubar](references/menubar.md): App menu bar
- [ToolbarGroup](references/toolbar-group.md): Related toolbar controls on one shared surface
- [NavigationMenu](references/navigation-menu.md): Horizontal mega-menu

### Overlay

Dialogs, popovers, and overlays.

- [Dialog](references/dialog.md): Modal dialog
- [Drawer](references/drawer.md): Side drawer
- [CoachMark](references/coach-mark.md): Card that points at one control and explains it
- [HoverCard](references/hover-card.md): Hover popup
- [Popover](references/popover.md): Popover panel
- [Toast](references/toast.md): Notification toast
- [Tooltip](references/tooltip.md): Tooltip hint
- [Swiper](references/swiper.md): Swipe gesture
- [RefreshTrigger](references/refresh-trigger.md): Pull to refresh
- [Alert](references/alert.md): Alert message

### Icon

Iconography components.

- [Icon](references/icon.md): Icon display

### Text

Typography and text components.

- [Text](references/text.md): Typography
- [Selectable Text](references/selectable-text.md): User-selectable text
- [TextBlock](references/text-block.md): Semantic prose text block
- [Link](references/link.md): Styled link
- [DefinitionList](references/definition-list.md): Definition list pairing terms with descriptions

### Infra

Low-level building-block components.

- [Clickable](references/clickable.md): Interaction wrapper
- [FocusOutline](references/focus-outline.md): Focus ring around a control
- [OutlinedContainer](references/outlined-container.md): Bordered container box
- [SubfocusScope](references/subfocus.md): Keyboard focus traversal scope
- [ScrollViewInterceptor](references/scrollview.md): Desktop scroll interception
- [Popup](references/popup.md): Floating panel container
- [Scrollbar](references/scrollbar.md): Themed scrollbar
