/// Platform-independent prompt mode for `ColorPicker`.
library;

/// How the picker UI is presented.
enum CoreColorPickerPromptMode {
  /// A field-shaped trigger that opens the picker in a floating popover
  /// anchored to it, committed with Cancel / Save.
  popover,

  /// Modal dialog overlay covering the screen.
  dialog,

  /// The picker panel drawn in place, always open, with no trigger and no
  /// shadow — for surfaces that keep the picker in view, such as a theme
  /// editor. Every change is committed as it happens, so the panel shows a
  /// previous / current comparison cell instead of Cancel / Save.
  inline,

  /// A colour spectrum drawn in place, filling the width it is given, with
  /// no trigger and no panel box — for a picker that sits in a side panel
  /// of its own. Across, the spectrum runs through the colours of
  /// `kColorPickerSpectrumColors`; down, it darkens toward black. Pressing
  /// or dragging picks the colour under the pointer, and the arrow keys
  /// move the picked point. `showHexInput` (or `showLabel`) adds a filled
  /// hex input below it, full width. Like [inline], every change is
  /// committed as it happens; there are no mode tabs, sliders, recent
  /// colours or eye dropper.
  spectrum,
}
