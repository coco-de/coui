# CoUI quick reference

> CoUI is a cross-platform UI component library for Dart: the same components, with the same named-properties API and the same design tokens, render on Flutter (mobile/desktop) and on the web via Jaspr.

| Platform | Package | Import | `target` |
|---|---|---|---|
| Flutter | `coui_flutter` | `package:coui_flutter/coui_flutter.dart` | `flutter` |
| Jaspr | `coui_web` | `package:coui_web/coui_web.dart` | `jaspr` |

Each row below is one component: the name this server knows it by, and its class on each platform. `—` means the platform does not have it. Read the examples of a component from `coui://component/{name}/examples/{target}`, and its documentation address from `coui://component/{name}/overview`.

Visual overrides go through a single `xxxStyle: CoreXxxStyle?` parameter per component; semantic choices such as `variant` and `size` are plain parameters.

## Control

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `button` | Button | `Button` | `Button` |
| `command` | Command | `Command` | `Command` |
| `fab` | FAB | `Fab` | `Fab` |
| `hover` | Hover | `Hover` | `Hover` |
| `theme_controller` | ThemeController | `ThemeController` | `ThemeController` |
| `filter` | Filter | `Filter` | `Filter` |
| `toggle_group` | ToggleGroup | `ToggleGroup` | `ToggleGroup` |
| `command_search` | CommandSearch | `CommandSearch` | `CommandSearch` |

## Form

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `text_field` | TextField | `TextField` | `TextField` |
| `text_area` | TextArea | `TextArea` | `TextArea` |
| `rich_editor` | RichEditor | `RichEditor` | `RichEditor` |
| `select` | Select | `Select` | `Select` |
| `checkbox` | Checkbox | `Checkbox` | `Checkbox` |
| `toggle` | Toggle | `Toggle` | `Toggle` |
| `slider` | Slider | `Slider` | `Slider` |
| `date_picker` | DatePicker | `DatePicker` | `DatePicker` |
| `time_picker` | TimePicker | `TimePicker` | `TimePicker` |
| `color_picker` | ColorPicker | `ColorPicker` | `ColorPicker` |
| `autocomplete` | AutoComplete | `Autocomplete` | `Autocomplete` |
| `input_otp` | InputOtp | `InputOtp` | `InputOtp` |
| `radio_group` | RadioGroup | `RadioGroup` | `RadioGroup` |
| `multiple_choice` | MultipleChoice | `MultipleChoice` | `MultipleChoice` |
| `star_rating` | StarRating | `StarRating` | `StarRating` |
| `range` | Range | `Range` | `Range` |
| `item_picker` | ItemPicker | `ItemPicker` | `ItemPicker` |
| `multi_answer_card` | MultiAnswerCard | `MultiAnswerCard` | `MultiAnswerCard` |
| `option_item` | OptionItem | `OptionItem` | `OptionItem` |
| `option_list` | OptionList | `OptionList` | `OptionList` |
| `bottom_sheet` | BottomSheet | `BottomSheet` | `BottomSheet` |
| `formatted_input` | FormattedInput | `FormattedInput` | `FormattedInput` |
| `number_input` | NumberInput | `NumberInput` | `NumberInput` |
| `object_input` | ObjectInput | `ObjectInput` | `ObjectInput` |
| `phone_input` | PhoneInput | `PhoneInput` | `PhoneInput` |
| `chip_input` | ChipInput | `ChipInput` | `ChipInput` |
| `switch_field` | SwitchField | `SwitchField` | `SwitchField` |
| `drag` | Drag | `DragScope` | `DragScope` |
| `sortable` | Sortable | `Sortable` | `Sortable` |
| `fieldset` | Fieldset | `Fieldset` | `Fieldset` |
| `file_input` | FileInput | `FileInput` | `FileInput` |
| `form` | Form | `Form` | `Form` |
| `form_label` | FormLabel | `FormLabel` | `FormLabel` |
| `form_field` | FormField | `FormField` | `FormField` |
| `formatter` | Formatter | `TextInputFormatters` | `TextInputFormatters` |
| `validated` | Validated | `Validated` | `Validated` |
| `validator_hint` | ValidatorHint | `ValidatorHint` | `ValidatorHint` |

## Display

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `avatar` | Avatar | `Avatar` | `Avatar` |
| `badge` | Badge | `Badge` | `Badge` |
| `tag` | Tag | `Tag` | `Tag` |
| `progress` | Progress | `Progress` | `Progress` |
| `calendar` | Calendar | `Calendar` | `Calendar` |
| `banner` | Banner | `Banner` | `Banner` |
| `carousel` | Carousel | `Carousel` | `Carousel` |
| `carousel_banner` | CarouselBanner | `CarouselBanner` | `CarouselBanner` |
| `chat` | Chat | `Chat` | `Chat` |
| `chip` | Chip | `Chip` | `Chip` |
| `chip_group` | ChipGroup | `ChipGroup` | `ChipGroup` |
| `code_diff` | CodeDiff | `CodeDiff` | `CodeDiff` |
| `diff` | Diff | `Diff` | `Diff` |
| `code_snippet` | CodeSnippet | `CodeSnippet` | `CodeSnippet` |
| `divider` | Divider | `Divider` | `Divider` |
| `dot_indicator` | DotIndicator | `DotIndicator` | `DotIndicator` |
| `empty_state` | EmptyState | `EmptyState` | `EmptyState` |
| `indicator` | Indicator | `Indicator` | `Indicator` |
| `kbd` | Kbd | `Kbd` | `Kbd` |
| `label` | Label | `Label` | `Label` |
| `number_ticker` | NumberTicker | `NumberTicker` | `NumberTicker` |
| `aspect_ratio_box` | AspectRatioBox | `AspectRatioBox` | `AspectRatioBox` |
| `skeleton` | Skeleton | `Skeleton` | `Skeleton` |
| `loading_region` | LoadingRegion | `LoadingRegion` | `LoadingRegion` |
| `stat` | Stat | `Stat` | `Stat` |
| `status` | Status | `Status` | `Status` |
| `countdown` | Countdown | `Countdown` | `Countdown` |
| `description_card` | DescriptionCard | `DescriptionCard` | `DescriptionCard` |
| `loading` | Loading | `Loading` | `Loading` |
| `hover_gallery` | HoverGallery | `HoverGallery` | `HoverGallery` |
| `validation_badge` | ValidationBadge | `ValidationBadge` | `ValidationBadge` |
| `tracker` | Tracker | `Tracker` | `Tracker` |
| `category_breakdown` | CategoryBreakdown | `CategoryBreakdown` | `CategoryBreakdown` |
| `trend_chart` | TrendChart | `TrendChart` | `TrendChart` |
| `mockup` | Mockup | `Mockup` | `Mockup` |
| `mockup_browser` | MockupBrowser | `MockupBrowser` | `MockupBrowser` |
| `mockup_code` | MockupCode | `MockupCode` | `MockupCode` |
| `mockup_device` | MockupDevice | `MockupDevice` | `MockupDevice` |
| `mockup_foldable` | MockupFoldable | `MockupFoldable` | `MockupFoldable` |
| `timeline` | Timeline | `Timeline` | `Timeline` |
| `swap` | Swap | `Swap` | `Swap` |
| `disclosure_badge` | DisclosureBadge | `DisclosureBadge` | `DisclosureBadge` |

## Layout

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `accordion` | Accordion | `Accordion` | `Accordion` |
| `collapsible` | Collapsible | `Collapsible` | `Collapsible` |
| `disclosure` | Disclosure | `Disclosure` | `Disclosure` |
| `card` | Card | `Card` | `Card` |
| `card_image` | CardImage | `CardImage` | `CardImage` |
| `table` | Table | `Table` | `Table` |
| `stepper` | Stepper | `Stepper` | `Stepper` |
| `steps` | Steps | `Steps` | `Steps` |
| `step_item` | StepItem | `StepItem` | `StepItem` |
| `tree` | Tree | `Tree` | `Tree` |
| `resizable` | Resizable | `Resizable` | `Resizable` |
| `scroll_area` | ScrollArea | `ScrollArea` | `ScrollArea` |
| `fade_scroll` | FadeScroll | `FadeScroll` | `FadeScroll` |
| `scrollable_client` | ScrollableClient | `ScrollableClient` | `ScrollableClient` |
| `overflow_marquee` | OverflowMarquee | `OverflowMarquee` | `OverflowMarquee` |
| `stack_layout` | Stacks | `Stacks` | `Stacks` |
| `stage_container` | StageContainer | `StageContainer` | `StageContainer` |
| `window` | Window | `Window` | `Window` |
| `window_panel` | WindowPanel | `WindowPanel` | `WindowPanel` |
| `draggable_panel` | DraggablePanel | `DraggablePanel` | `DraggablePanel` |
| `join` | Join | `Join` | `Join` |
| `basic` | Basic | `Basic` | `Basic` |
| `frame` | Frame | `Frame` | `Frame` |
| `hidden` | Hidden | `Hidden` | `Hidden` |
| `listing` | Listing | `Listing` | `Listing` |
| `swipe_actions` | SwipeActions | `SwipeActions` | `SwipeActions` |
| `gap` | Gap | `Gap` | `Gap` |
| `mask` | Mask | `Mask` | `Mask` |
| `media_query` | MediaQuery | `MediaQueryVisibility` | `MediaQueryVisibility` |
| `breakpoint` | Breakpoint | `Breakpoint` | `Breakpoint` |
| `responsive_container` | ResponsiveContainer | `ResponsiveContainer` | `ResponsiveContainer` |
| `responsive_grid` | ResponsiveGrid | `ResponsiveGrid` | `ResponsiveGrid` |
| `responsive_row_column` | ResponsiveRowColumn | `ResponsiveRowColumn` | `ResponsiveRowColumn` |
| `scaffold` | Scaffold | `Scaffold` | `Scaffold` |
| `page_header` | PageHeader | `PageHeader` | `PageHeader` |
| `panel_header` | PanelHeader | `PanelHeader` | `PanelHeader` |
| `bottom_action_bar` | BottomActionBar | `BottomActionBar` | `BottomActionBar` |

## Navigation

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `app_bar` | AppBar | `AppBar` | `AppBar` |
| `dock` | Dock | `Dock` | `Dock` |
| `tabs` | Tabs | `Tabs` | `Tabs` |
| `tab_pane` | TabPane | `TabPane` | `TabPane` |
| `navigation_bar` | NavigationBar | `NavigationBar` | `NavigationBar` |
| `navigation_bar_item` | NavigationBarItem | `NavigationBarItem` | `NavigationBarItem` |
| `sidebar` | Sidebar | `Sidebar` | `Sidebar` |
| `breadcrumb` | Breadcrumb | `Breadcrumb` | `Breadcrumb` |
| `pagination` | Pagination | `Pagination` | `Pagination` |
| `switcher` | Switcher | `Switcher` | `Switcher` |
| `indexed_switcher` | IndexedSwitcher | `IndexedSwitcher` | `IndexedSwitcher` |

## Menu

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `menu` | Menu | `Menu` | `Menu` |
| `menu_item` | MenuItem | `MenuItem` | `MenuItem` |
| `context_menu` | ContextMenu | `ContextMenu` | `ContextMenu` |
| `dropdown_menu` | DropdownMenu | `DropdownMenu` | `DropdownMenu` |
| `menubar` | Menubar | `Menubar` | `Menubar` |
| `toolbar_group` | ToolbarGroup | `ToolbarGroup` | `ToolbarGroup` |
| `navigation_menu` | NavigationMenu | `NavigationMenu` | `NavigationMenu` |

## Overlay

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `dialog` | Dialog | `Dialog` | `Dialog` |
| `drawer` | Drawer | `Drawer` | `Drawer` |
| `coach_mark` | CoachMark | `CoachMark` | `CoachMark` |
| `hover_card` | HoverCard | `HoverCard` | `HoverCard` |
| `popover` | Popover | `Popover` | `Popover` |
| `toast` | Toast | `Toast` | `Toast` |
| `tooltip` | Tooltip | `Tooltip` | `Tooltip` |
| `swiper` | Swiper | `Swiper` | `Swiper` |
| `refresh_trigger` | RefreshTrigger | `RefreshTrigger` | `RefreshTrigger` |
| `alert` | Alert | `Alert` | `Alert` |

## Icon

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `icon` | Icon | `Icon` | `Icon` |

## Text

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `text` | Text | `Text` | `Text` |
| `selectable_text` | Selectable Text | `SelectableText` | `SelectableText` |
| `text_block` | TextBlock | `TextBlock` | `TextBlock` |
| `link` | Link | `Link` | `Link` |
| `definition_list` | DefinitionList | `DefinitionList` | `DefinitionList` |

## Infra

| Name | Component | Flutter | Jaspr |
|---|---|---|---|
| `clickable` | Clickable | `Clickable` | `Clickable` |
| `focus_outline` | FocusOutline | `FocusOutline` | `FocusOutline` |
| `outlined_container` | OutlinedContainer | `OutlinedContainer` | `OutlinedContainer` |
| `subfocus` | SubfocusScope | `SubfocusScope` | `SubfocusScope` |
| `scrollview` | ScrollViewInterceptor | `ScrollViewInterceptor` | `ScrollViewInterceptor` |
| `popup` | Popup | `Popup` | `Popup` |
| `scrollbar` | Scrollbar | `Scrollbar` | `Scrollbar` |
