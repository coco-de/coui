# CoUI guide for coding agents

> CoUI is a cross-platform UI component library for Dart: the same components, with the same named-properties API and the same design tokens, render on Flutter (mobile/desktop) and on the web via Jaspr.

- Flutter: the `coui_flutter` package. Import one barrel, `package:coui_flutter/coui_flutter.dart`.
- Jaspr: the `coui_web` package. Import one barrel, `package:coui_web/coui_web.dart`.
- Visual overrides go through a single `xxxStyle: CoreXxxStyle?` parameter per component; semantic choices such as `variant` and `size` are plain parameters.
- The linked documentation pages are written in Korean; component names, parameters and code samples are English.

## How to use this guide

1. Set the app up once, as shown under Setup for your platform.
2. Find the component under Components. Each line gives the name this server knows it by, its class on each platform, and what it is for.
3. Read its examples from `coui://component/{name}/examples/{target}`, where `{target}` is `flutter` or `jaspr`. They are the examples that the documentation page runs, each with the imports of its file.
4. Write code with the names you find there. Do not guess a class name. If the examples do not show what you need, read the documentation page the component links to.

## Setup

The code of the [quick start](https://coui.cocode.im/getting-started), in the order of its steps.

### Flutter

```bash
flutter pub add coui_flutter
```

`main.dart`

```dart
void main() {
  runApp(
    CoUIApp(
      theme: ThemeData.fromCore(CoreThemePresets.light),
      home: const HomePage(),
    ),
  );
}
```

`home_page.dart`

```dart
Button(
  variant: CoreButtonVariant.primary,
  onPressed: save,
  child: Text('저장하기'),
)
```

### Jaspr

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

- [Button](https://coui.cocode.im/components/button) (`button`; Flutter `Button`, Jaspr `Button`): Clickable button
- [Command](https://coui.cocode.im/components/command) (`command`; Flutter `Command`, Jaspr `Command`): Command palette
- [FAB](https://coui.cocode.im/components/fab) (`fab`; Flutter `Fab`, Jaspr `Fab`): Floating action button
- [Hover](https://coui.cocode.im/components/hover) (`hover`; Flutter `Hover`, Jaspr `Hover`): Hover effect wrapper
- [ThemeController](https://coui.cocode.im/components/theme-controller) (`theme_controller`; Flutter `ThemeController`, Jaspr `ThemeController`): Theme picker swatches
- [Filter](https://coui.cocode.im/components/filter) (`filter`; Flutter `Filter`, Jaspr `Filter`): Segmented filter control
- [ToggleGroup](https://coui.cocode.im/components/toggle-group) (`toggle_group`; Flutter `ToggleGroup`, Jaspr `ToggleGroup`): Grouped toggle with a raised chosen segment
- [CommandSearch](https://coui.cocode.im/components/command-search) (`command_search`; Flutter `CommandSearch`, Jaspr `CommandSearch`): Command palette trigger

### Form

Form inputs and data entry components.

- [TextField](https://coui.cocode.im/components/text-field) (`text_field`; Flutter `TextField`, Jaspr `TextField`): Text input field
- [TextArea](https://coui.cocode.im/components/text-area) (`text_area`; Flutter `TextArea`, Jaspr `TextArea`): Multi-line text
- [RichEditor](https://coui.cocode.im/components/rich-editor) (`rich_editor`; Flutter `RichEditor`, Jaspr `RichEditor`): Markdown post / comment composer
- [Select](https://coui.cocode.im/components/select) (`select`; Flutter `Select`, Jaspr `Select`): Dropdown select
- [Checkbox](https://coui.cocode.im/components/checkbox) (`checkbox`; Flutter `Checkbox`, Jaspr `Checkbox`): Select one or more options, with an indeterminate state
- [Toggle](https://coui.cocode.im/components/toggle) (`toggle`; Flutter `Toggle`, Jaspr `Toggle`): On/off toggle
- [Slider](https://coui.cocode.im/components/slider) (`slider`; Flutter `Slider`, Jaspr `Slider`): Range slider
- [DatePicker](https://coui.cocode.im/components/date-picker) (`date_picker`; Flutter `DatePicker`, Jaspr `DatePicker`): Date selector
- [TimePicker](https://coui.cocode.im/components/time-picker) (`time_picker`; Flutter `TimePicker`, Jaspr `TimePicker`): Hour, minute, and second picker
- [ColorPicker](https://coui.cocode.im/components/color-picker) (`color_picker`; Flutter `ColorPicker`, Jaspr `ColorPicker`): Pick and edit a color
- [AutoComplete](https://coui.cocode.im/components/autocomplete) (`autocomplete`; Flutter `Autocomplete`, Jaspr `Autocomplete`): Auto-suggestions
- [InputOtp](https://coui.cocode.im/components/input-otp) (`input_otp`; Flutter `InputOtp`, Jaspr `InputOtp`): OTP input
- [RadioGroup](https://coui.cocode.im/components/radio-group) (`radio_group`; Flutter `RadioGroup`, Jaspr `RadioGroup`): Radio selection
- [MultipleChoice](https://coui.cocode.im/components/multiple-choice) (`multiple_choice`; Flutter `MultipleChoice`, Jaspr `MultipleChoice`): Single-select option group
- [StarRating](https://coui.cocode.im/components/star-rating) (`star_rating`; Flutter `StarRating`, Jaspr `StarRating`): Star rating
- [Range](https://coui.cocode.im/components/range) (`range`; Flutter `Range`, Jaspr `Range`): Dual-handle range slider
- [ItemPicker](https://coui.cocode.im/components/item-picker) (`item_picker`; Flutter `ItemPicker`, Jaspr `ItemPicker`): Searchable item picker
- [MultiAnswerCard](https://coui.cocode.im/components/multi-answer-card) (`multi_answer_card`; Flutter `MultiAnswerCard`, Jaspr `MultiAnswerCard`): Selectable answer card
- [OptionItem](https://coui.cocode.im/components/option-item) (`option_item`; Flutter `OptionItem`, Jaspr `OptionItem`): One choosable row of a list of options — a check for single, a checkbox for multiple
- [OptionList](https://coui.cocode.im/components/option-list) (`option_list`; Flutter `OptionList`, Jaspr `OptionList`): Option list — OptionItems stacked in one column
- [BottomSheet](https://coui.cocode.im/components/bottom-sheet) (`bottom_sheet`; Flutter `BottomSheet`, Jaspr `BottomSheet`): Bottom sheet — the panel that rises from the bottom of a phone screen: handle, title, content and a bottom bar
- [FormattedInput](https://coui.cocode.im/components/formatted-input) (`formatted_input`; Flutter `FormattedInput`, Jaspr `FormattedInput`): Masked / segmented input
- [NumberInput](https://coui.cocode.im/components/number-input) (`number_input`; Flutter `NumberInput`, Jaspr `NumberInput`): Stepper-style number field
- [ObjectInput](https://coui.cocode.im/components/object-input) (`object_input`; Flutter `ObjectInput`, Jaspr `ObjectInput`): Key-value field input
- [PhoneInput](https://coui.cocode.im/components/phone-input) (`phone_input`; Flutter `PhoneInput`, Jaspr `PhoneInput`): Phone number
- [ChipInput](https://coui.cocode.im/components/chip-input) (`chip_input`; Flutter `ChipInput`, Jaspr `ChipInput`): Tag input
- [SwitchField](https://coui.cocode.im/components/switch-field) (`switch_field`; Flutter `SwitchField`, Jaspr `SwitchField`): Switch toggle
- [Drag](https://coui.cocode.im/components/drag) (`drag`; Flutter `DragScope`, Jaspr `DragScope`): Drag, drop and reorder primitives
- [Sortable](https://coui.cocode.im/components/sortable) (`sortable`; Flutter `Sortable`, Jaspr `Sortable`): Drag to reorder
- [Fieldset](https://coui.cocode.im/components/fieldset) (`fieldset`; Flutter `Fieldset`, Jaspr `Fieldset`): Field grouping
- [FileInput](https://coui.cocode.im/components/file-input) (`file_input`; Flutter `FileInput`, Jaspr `FileInput`): File upload
- [Form](https://coui.cocode.im/components/form) (`form`; Flutter `Form`, Jaspr `Form`): Form container
- [FormLabel](https://coui.cocode.im/components/form-label) (`form_label`; Flutter `FormLabel`, Jaspr `FormLabel`): Form field label
- [FormField](https://coui.cocode.im/components/form-field) (`form_field`; Flutter `FormField`, Jaspr `FormField`): Form field wrapper (used inside Form)
- [Formatter](https://coui.cocode.im/components/formatter) (`formatter`; Flutter `TextInputFormatters`, Jaspr `TextInputFormatters`): Input formatter factories
- [Validated](https://coui.cocode.im/components/validated) (`validated`; Flutter `Validated`, Jaspr `Validated`): Validation ring wrapper
- [ValidatorHint](https://coui.cocode.im/components/validator-hint) (`validator_hint`; Flutter `ValidatorHint`, Jaspr `ValidatorHint`): Validation message

### Display

Content and data display components.

- [Avatar](https://coui.cocode.im/components/avatar) (`avatar`; Flutter `Avatar`, Jaspr `Avatar`): User avatar
- [Badge](https://coui.cocode.im/components/badge) (`badge`; Flutter `Badge`, Jaspr `Badge`): Status badge
- [Tag](https://coui.cocode.im/components/tag) (`tag`; Flutter `Tag`, Jaspr `Tag`): Category tag
- [Progress](https://coui.cocode.im/components/progress) (`progress`; Flutter `Progress`, Jaspr `Progress`): Progress bar
- [Calendar](https://coui.cocode.im/components/calendar) (`calendar`; Flutter `Calendar`, Jaspr `Calendar`): Calendar view
- [Banner](https://coui.cocode.im/components/banner) (`banner`; Flutter `Banner`, Jaspr `Banner`): Banner message
- [Carousel](https://coui.cocode.im/components/carousel) (`carousel`; Flutter `Carousel`, Jaspr `Carousel`): Image carousel
- [CarouselBanner](https://coui.cocode.im/components/carousel-banner) (`carousel_banner`; Flutter `CarouselBanner`, Jaspr `CarouselBanner`): Promotional strip for a banner carousel
- [Chat](https://coui.cocode.im/components/chat) (`chat`; Flutter `Chat`, Jaspr `Chat`): Chat bubbles
- [Chip](https://coui.cocode.im/components/chip) (`chip`; Flutter `Chip`, Jaspr `Chip`): Info chip
- [ChipGroup](https://coui.cocode.im/components/chip-group) (`chip_group`; Flutter `ChipGroup`, Jaspr `ChipGroup`): Selectable chip group
- [CodeDiff](https://coui.cocode.im/components/code-diff) (`code_diff`; Flutter `CodeDiff`, Jaspr `CodeDiff`): Line-by-line code diff
- [Diff](https://coui.cocode.im/components/diff) (`diff`; Flutter `Diff`, Jaspr `Diff`): Before/after split-view
- [CodeSnippet](https://coui.cocode.im/components/code-snippet) (`code_snippet`; Flutter `CodeSnippet`, Jaspr `CodeSnippet`): Code display
- [Divider](https://coui.cocode.im/components/divider) (`divider`; Flutter `Divider`, Jaspr `Divider`): Content divider
- [DotIndicator](https://coui.cocode.im/components/dot-indicator) (`dot_indicator`; Flutter `DotIndicator`, Jaspr `DotIndicator`): Dot indicator
- [EmptyState](https://coui.cocode.im/components/empty-state) (`empty_state`; Flutter `EmptyState`, Jaspr `EmptyState`): Empty placeholder
- [Indicator](https://coui.cocode.im/components/indicator) (`indicator`; Flutter `Indicator`, Jaspr `Indicator`): Corner badge wrapper
- [Kbd](https://coui.cocode.im/components/kbd) (`kbd`; Flutter `Kbd`, Jaspr `Kbd`): Keyboard key
- [Label](https://coui.cocode.im/components/label) (`label`; Flutter `Label`, Jaspr `Label`): Form field label
- [NumberTicker](https://coui.cocode.im/components/number-ticker) (`number_ticker`; Flutter `NumberTicker`, Jaspr `NumberTicker`): Animated number
- [AspectRatioBox](https://coui.cocode.im/components/aspect-ratio-box) (`aspect_ratio_box`; Flutter `AspectRatioBox`, Jaspr `AspectRatioBox`): Fixed width:height container
- [Skeleton](https://coui.cocode.im/components/skeleton) (`skeleton`; Flutter `Skeleton`, Jaspr `Skeleton`): Loading skeleton
- [LoadingRegion](https://coui.cocode.im/components/loading-region) (`loading_region`; Flutter `LoadingRegion`, Jaspr `LoadingRegion`): Announces loading once for an area
- [Stat](https://coui.cocode.im/components/stat) (`stat`; Flutter `Stat`, Jaspr `Stat`): Statistics
- [Status](https://coui.cocode.im/components/status) (`status`; Flutter `Status`, Jaspr `Status`): Status indicator
- [Countdown](https://coui.cocode.im/components/countdown) (`countdown`; Flutter `Countdown`, Jaspr `Countdown`): Count down timer
- [DescriptionCard](https://coui.cocode.im/components/description-card) (`description_card`; Flutter `DescriptionCard`, Jaspr `DescriptionCard`): Card summarizing label/value metadata
- [Loading](https://coui.cocode.im/components/loading) (`loading`; Flutter `Loading`, Jaspr `Loading`): Loading spinner
- [HoverGallery](https://coui.cocode.im/components/hover-gallery) (`hover_gallery`; Flutter `HoverGallery`, Jaspr `HoverGallery`): Hover gallery
- [ValidationBadge](https://coui.cocode.im/components/validation-badge) (`validation_badge`; Flutter `ValidationBadge`, Jaspr `ValidationBadge`): Validation status
- [Tracker](https://coui.cocode.im/components/tracker) (`tracker`; Flutter `Tracker`, Jaspr `Tracker`): Status tracker
- [CategoryBreakdown](https://coui.cocode.im/components/category-breakdown) (`category_breakdown`; Flutter `CategoryBreakdown`, Jaspr `CategoryBreakdown`): Category share — bars or donut
- [TrendChart](https://coui.cocode.im/components/trend-chart) (`trend_chart`; Flutter `TrendChart`, Jaspr `TrendChart`): Time-series trend chart
- [Mockup](https://coui.cocode.im/components/mockup) (`mockup`; Flutter `Mockup`, Jaspr `Mockup`): Device, foldable, desktop and browser preview frames
- [MockupBrowser](https://coui.cocode.im/components/mockup-browser) (`mockup_browser`; Flutter `MockupBrowser`, Jaspr `MockupBrowser`): Browser and app window frame
- [MockupCode](https://coui.cocode.im/components/mockup-code) (`mockup_code`; Flutter `MockupCode`, Jaspr `MockupCode`): Code editor frame
- [MockupDevice](https://coui.cocode.im/components/mockup-device) (`mockup_device`; Flutter `MockupDevice`, Jaspr `MockupDevice`): Phone and tablet bezel frame
- [MockupFoldable](https://coui.cocode.im/components/mockup-foldable) (`mockup_foldable`; Flutter `MockupFoldable`, Jaspr `MockupFoldable`): Folding device frame with an adjustable fold angle
- [Timeline](https://coui.cocode.im/components/timeline) (`timeline`; Flutter `Timeline`, Jaspr `Timeline`): Event timeline
- [Swap](https://coui.cocode.im/components/swap) (`swap`; Flutter `Swap`, Jaspr `Swap`): Swap animation
- [DisclosureBadge](https://coui.cocode.im/components/disclosure-badge) (`disclosure_badge`; Flutter `DisclosureBadge`, Jaspr `DisclosureBadge`): Static badge stating whether a source can be opened now

### Layout

Structure, containers, and layout components.

- [Accordion](https://coui.cocode.im/components/accordion) (`accordion`; Flutter `Accordion`, Jaspr `Accordion`): Expandable sections
- [Collapsible](https://coui.cocode.im/components/collapsible) (`collapsible`; Flutter `Collapsible`, Jaspr `Collapsible`): Collapsible panel
- [Disclosure](https://coui.cocode.im/components/disclosure) (`disclosure`; Flutter `Disclosure`, Jaspr `Disclosure`): Native <details> section that opens without JavaScript
- [Card](https://coui.cocode.im/components/card) (`card`; Flutter `Card`, Jaspr `Card`): Slot-based content card
- [CardImage](https://coui.cocode.im/components/card-image) (`card_image`; Flutter `CardImage`, Jaspr `CardImage`): Card with an image plus title/subtitle
- [Table](https://coui.cocode.im/components/table) (`table`; Flutter `Table`, Jaspr `Table`): Data table
- [Stepper](https://coui.cocode.im/components/stepper) (`stepper`; Flutter `Stepper`, Jaspr `Stepper`): Step indicator
- [Steps](https://coui.cocode.im/components/steps) (`steps`; Flutter `Steps`, Jaspr `Steps`): Steps display
- [StepItem](https://coui.cocode.im/components/step-item) (`step_item`; Flutter `StepItem`, Jaspr `StepItem`): One step row — the unit Steps (list) stacks
- [Tree](https://coui.cocode.im/components/tree) (`tree`; Flutter `Tree`, Jaspr `Tree`): Tree view
- [Resizable](https://coui.cocode.im/components/resizable) (`resizable`; Flutter `Resizable`, Jaspr `Resizable`): Resizable panel
- [ScrollArea](https://coui.cocode.im/components/scroll-area) (`scroll_area`; Flutter `ScrollArea`, Jaspr `ScrollArea`): Styled scrollable viewport
- [FadeScroll](https://coui.cocode.im/components/fade-scroll) (`fade_scroll`; Flutter `FadeScroll`, Jaspr `FadeScroll`): Scroll edge fade wrapper
- [ScrollableClient](https://coui.cocode.im/components/scrollable-client) (`scrollable_client`; Flutter `ScrollableClient`, Jaspr `ScrollableClient`): 2D scrollable viewport with offset-aware builder
- [OverflowMarquee](https://coui.cocode.im/components/overflow-marquee) (`overflow_marquee`; Flutter `OverflowMarquee`, Jaspr `OverflowMarquee`): Scrolling marquee for overflow text
- [Stacks](https://coui.cocode.im/components/stack-layout) (`stack_layout`; Flutter `Stacks`, Jaspr `Stacks`): Layered children with per-layer offset
- [StageContainer](https://coui.cocode.im/components/stage-container) (`stage_container`; Flutter `StageContainer`, Jaspr `StageContainer`): Responsive container with breakpoint padding
- [Window](https://coui.cocode.im/components/window) (`window`; Flutter `Window`, Jaspr `Window`): Window manager with drag, resize, and snap
- [WindowPanel](https://coui.cocode.im/components/window-panel) (`window_panel`; Flutter `WindowPanel`, Jaspr `WindowPanel`): Window-style panel with title bar + controls
- [DraggablePanel](https://coui.cocode.im/components/draggable-panel) (`draggable_panel`; Flutter `DraggablePanel`, Jaspr `DraggablePanel`): Floating, draggable, edge-docking tool palette
- [Join](https://coui.cocode.im/components/join) (`join`; Flutter `Join`, Jaspr `Join`): Join elements
- [Basic](https://coui.cocode.im/components/basic) (`basic`; Flutter `Basic`, Jaspr `Basic`): Slot-based row layout
- [Frame](https://coui.cocode.im/components/frame) (`frame`; Flutter `Frame`, Jaspr `Frame`): Layout primitive mirroring a Figma frame 1:1
- [Hidden](https://coui.cocode.im/components/hidden) (`hidden`; Flutter `Hidden`, Jaspr `Hidden`): Collapse toggle wrapper with fade + size animation
- [Listing](https://coui.cocode.im/components/listing) (`listing`; Flutter `Listing`, Jaspr `Listing`): Row-based list container with smart column grow
- [SwipeActions](https://coui.cocode.im/components/swipe-actions) (`swipe_actions`; Flutter `SwipeActions`, Jaspr `SwipeActions`): List row that reveals actions when swiped sideways
- [Gap](https://coui.cocode.im/components/gap) (`gap`; Flutter `Gap`, Jaspr `Gap`): Spacing utility
- [Mask](https://coui.cocode.im/components/mask) (`mask`; Flutter `Mask`, Jaspr `Mask`): Clip content to a shape
- [MediaQuery](https://coui.cocode.im/components/media-query) (`media_query`; Flutter `MediaQueryVisibility`, Jaspr `MediaQueryVisibility`): Responsive visibility by breakpoint
- [Breakpoint](https://coui.cocode.im/components/breakpoint) (`breakpoint`; Flutter `Breakpoint`, Jaspr `Breakpoint`): Current viewport tier accessor (mobile/tablet/desktop)
- [ResponsiveContainer](https://coui.cocode.im/components/responsive-container) (`responsive_container`; Flutter `ResponsiveContainer`, Jaspr `ResponsiveContainer`): Centred, max-width layout wrapper
- [ResponsiveGrid](https://coui.cocode.im/components/responsive-grid) (`responsive_grid`; Flutter `ResponsiveGrid`, Jaspr `ResponsiveGrid`): CSS-Grid-based responsive grid with col/row span
- [ResponsiveRowColumn](https://coui.cocode.im/components/responsive-row-column) (`responsive_row_column`; Flutter `ResponsiveRowColumn`, Jaspr `ResponsiveRowColumn`): Row↔Column layout that flips at a breakpoint tier
- [Scaffold](https://coui.cocode.im/components/scaffold) (`scaffold`; Flutter `Scaffold`, Jaspr `Scaffold`): Screen layout structure
- [PageHeader](https://coui.cocode.im/components/page-header) (`page_header`; Flutter `PageHeader`, Jaspr `PageHeader`): Page head — eyebrow, title and actions
- [PanelHeader](https://coui.cocode.im/components/panel-header) (`panel_header`; Flutter `PanelHeader`, Jaspr `PanelHeader`): Panel head — a title and one trailing action
- [BottomActionBar](https://coui.cocode.im/components/bottom-action-bar) (`bottom_action_bar`; Flutter `BottomActionBar`, Jaspr `BottomActionBar`): Bottom action bar — the primary and secondary actions at the foot of a screen

### Navigation

Navigation and wayfinding components.

- [AppBar](https://coui.cocode.im/components/app-bar) (`app_bar`; Flutter `AppBar`, Jaspr `AppBar`): Application bar with leading / title / trailing clusters
- [Dock](https://coui.cocode.im/components/dock) (`dock`; Flutter `Dock`, Jaspr `Dock`): Bottom navigation bar
- [Tabs](https://coui.cocode.im/components/tabs) (`tabs`; Flutter `Tabs`, Jaspr `Tabs`): Tab navigation
- [TabPane](https://coui.cocode.im/components/tab-pane) (`tab_pane`; Flutter `TabPane`, Jaspr `TabPane`): Tabbed content panels
- [NavigationBar](https://coui.cocode.im/components/navigation-bar) (`navigation_bar`; Flutter `NavigationBar`, Jaspr `NavigationBar`): Bottom nav bar
- [NavigationBarItem](https://coui.cocode.im/components/navigation-bar-item) (`navigation_bar_item`; Flutter `NavigationBarItem`, Jaspr `NavigationBarItem`): Navigation item — one sidebar row, usable outside the bar
- [Sidebar](https://coui.cocode.im/components/sidebar) (`sidebar`; Flutter `Sidebar`, Jaspr `Sidebar`): Sidebar — side navigation with identity, search, rows and the account
- [Breadcrumb](https://coui.cocode.im/components/breadcrumb) (`breadcrumb`; Flutter `Breadcrumb`, Jaspr `Breadcrumb`): Breadcrumb trail
- [Pagination](https://coui.cocode.im/components/pagination) (`pagination`; Flutter `Pagination`, Jaspr `Pagination`): Page navigation
- [Switcher](https://coui.cocode.im/components/switcher) (`switcher`; Flutter `Switcher`, Jaspr `Switcher`): View switcher
- [IndexedSwitcher](https://coui.cocode.im/components/indexed-switcher) (`indexed_switcher`; Flutter `IndexedSwitcher`, Jaspr `IndexedSwitcher`): Destination switcher that keeps every view

### Menu

Menus and contextual actions.

- [Menu](https://coui.cocode.im/components/menu) (`menu`; Flutter `Menu`, Jaspr `Menu`): Menu list
- [MenuItem](https://coui.cocode.im/components/menu-item) (`menu_item`; Flutter `MenuItem`, Jaspr `MenuItem`): A single menu row — the unit Menu and Select lay out
- [ContextMenu](https://coui.cocode.im/components/context-menu) (`context_menu`; Flutter `ContextMenu`, Jaspr `ContextMenu`): Right-click menu
- [DropdownMenu](https://coui.cocode.im/components/dropdown-menu) (`dropdown_menu`; Flutter `DropdownMenu`, Jaspr `DropdownMenu`): Dropdown actions
- [Menubar](https://coui.cocode.im/components/menubar) (`menubar`; Flutter `Menubar`, Jaspr `Menubar`): App menu bar
- [ToolbarGroup](https://coui.cocode.im/components/toolbar-group) (`toolbar_group`; Flutter `ToolbarGroup`, Jaspr `ToolbarGroup`): Related toolbar controls on one shared surface
- [NavigationMenu](https://coui.cocode.im/components/navigation-menu) (`navigation_menu`; Flutter `NavigationMenu`, Jaspr `NavigationMenu`): Horizontal mega-menu

### Overlay

Dialogs, popovers, and overlays.

- [Dialog](https://coui.cocode.im/components/dialog) (`dialog`; Flutter `Dialog`, Jaspr `Dialog`): Modal dialog
- [Drawer](https://coui.cocode.im/components/drawer) (`drawer`; Flutter `Drawer`, Jaspr `Drawer`): Side drawer
- [CoachMark](https://coui.cocode.im/components/coach-mark) (`coach_mark`; Flutter `CoachMark`, Jaspr `CoachMark`): Card that points at one control and explains it
- [HoverCard](https://coui.cocode.im/components/hover-card) (`hover_card`; Flutter `HoverCard`, Jaspr `HoverCard`): Hover popup
- [Popover](https://coui.cocode.im/components/popover) (`popover`; Flutter `Popover`, Jaspr `Popover`): Popover panel
- [Toast](https://coui.cocode.im/components/toast) (`toast`; Flutter `Toast`, Jaspr `Toast`): Notification toast
- [Tooltip](https://coui.cocode.im/components/tooltip) (`tooltip`; Flutter `Tooltip`, Jaspr `Tooltip`): Tooltip hint
- [Swiper](https://coui.cocode.im/components/swiper) (`swiper`; Flutter `Swiper`, Jaspr `Swiper`): Swipe gesture
- [RefreshTrigger](https://coui.cocode.im/components/refresh-trigger) (`refresh_trigger`; Flutter `RefreshTrigger`, Jaspr `RefreshTrigger`): Pull to refresh
- [Alert](https://coui.cocode.im/components/alert) (`alert`; Flutter `Alert`, Jaspr `Alert`): Alert message

### Icon

Iconography components.

- [Icon](https://coui.cocode.im/components/icon) (`icon`; Flutter `Icon`, Jaspr `Icon`): Icon display

### Text

Typography and text components.

- [Text](https://coui.cocode.im/components/text) (`text`; Flutter `Text`, Jaspr `Text`): Typography
- [Selectable Text](https://coui.cocode.im/components/selectable-text) (`selectable_text`; Flutter `SelectableText`, Jaspr `SelectableText`): User-selectable text
- [TextBlock](https://coui.cocode.im/components/text-block) (`text_block`; Flutter `TextBlock`, Jaspr `TextBlock`): Semantic prose text block
- [Link](https://coui.cocode.im/components/link) (`link`; Flutter `Link`, Jaspr `Link`): Styled link
- [DefinitionList](https://coui.cocode.im/components/definition-list) (`definition_list`; Flutter `DefinitionList`, Jaspr `DefinitionList`): Definition list pairing terms with descriptions

### Infra

Low-level building-block components.

- [Clickable](https://coui.cocode.im/components/clickable) (`clickable`; Flutter `Clickable`, Jaspr `Clickable`): Interaction wrapper
- [FocusOutline](https://coui.cocode.im/components/focus-outline) (`focus_outline`; Flutter `FocusOutline`, Jaspr `FocusOutline`): Focus ring around a control
- [OutlinedContainer](https://coui.cocode.im/components/outlined-container) (`outlined_container`; Flutter `OutlinedContainer`, Jaspr `OutlinedContainer`): Bordered container box
- [SubfocusScope](https://coui.cocode.im/components/subfocus) (`subfocus`; Flutter `SubfocusScope`, Jaspr `SubfocusScope`): Keyboard focus traversal scope
- [ScrollViewInterceptor](https://coui.cocode.im/components/scrollview) (`scrollview`; Flutter `ScrollViewInterceptor`, Jaspr `ScrollViewInterceptor`): Desktop scroll interception
- [Popup](https://coui.cocode.im/components/popup) (`popup`; Flutter `Popup`, Jaspr `Popup`): Floating panel container
- [Scrollbar](https://coui.cocode.im/components/scrollbar) (`scrollbar`; Flutter `Scrollbar`, Jaspr `Scrollbar`): Themed scrollbar
