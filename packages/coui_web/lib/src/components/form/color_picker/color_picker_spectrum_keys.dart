/// The arrow-key arithmetic of `ColorPicker`'s `spectrum` presentation.
///
/// Pure Dart so the VM test suite can pin it: `universal_web`'s
/// `KeyboardEvent.key` getter throws outside a browser, so the live
/// `keydown` dispatch is not what the tests exercise (the same split as
/// `base/roving_focus.dart`). The Flutter twin's keys are the
/// `Shortcuts` table of its spectrum, pressed in its widget tests.
library;

import 'package:coui_core/coui_core.dart';

/// Where [key] moves the spectrum's picked point [from], or `null` when
/// [key] is not an arrow key.
///
/// Left and Right move across the colours, Up and Down lighter and darker,
/// by [kColorPickerSpectrumStep] — with [shift] held, by
/// [kColorPickerSpectrumLargeStep]. The point stops at the edges of the
/// spectrum.
({double x, double y})? colorPickerSpectrumKeyTarget(
  String key, {
  required ({double x, double y}) from,
  bool shift = false,
}) {
  final direction = switch (key) {
    'ArrowLeft' => (x: -1, y: 0),
    'ArrowRight' => (x: 1, y: 0),
    'ArrowUp' => (x: 0, y: -1),
    'ArrowDown' => (x: 0, y: 1),
    _ => null,
  };
  if (direction == null) return null;
  final step = shift ? kColorPickerSpectrumLargeStep : kColorPickerSpectrumStep;
  return (
    x: (from.x + direction.x * step).clamp(0.0, 1.0),
    y: (from.y + direction.y * step).clamp(0.0, 1.0),
  );
}
