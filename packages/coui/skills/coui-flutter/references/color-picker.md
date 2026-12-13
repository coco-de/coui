# ColorPicker

Pick and edit a color

- Package: `coui_flutter`
- Group: Form
- Documentation: https://coui.cocode.im/components/color-picker
- Related: [TextField](text-field.md), [Slider](slider.md)

## Examples

Each example is the code of a preview on the documentation page, with the imports of its file.

### Default

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ColorPickerDefaultExample extends StatefulWidget {
  const ColorPickerDefaultExample({super.key});

  @override
  State<ColorPickerDefaultExample> createState() => _ColorPickerDefaultExampleState();
}

class _ColorPickerDefaultExampleState extends State<ColorPickerDefaultExample> {
  Color _color = const Color(0xFF3B82F6);

  @override
  Widget build(BuildContext context) {
    return ColorPicker(
      color: _color,
      showHexInput: true,
      onChanged: (value) {
        setState(() => _color = value);
      },
    );
  }
}
```

### `chain`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ColorPickerChainExample extends StatefulWidget {
  const ColorPickerChainExample({super.key});

  @override
  State<ColorPickerChainExample> createState() => _ColorPickerChainExampleState();
}

class _ColorPickerChainExampleState extends State<ColorPickerChainExample> {
  Color _color = const Color(0xFF3B82F6);

  @override
  Widget build(BuildContext context) {
    return ColorPicker(
      color: _color,
      showHexInput: true,
      onChanged: (value) {
        setState(() => _color = value);
      },
    ).withStyle(
      const CoreColorPickerStyle(
        swatchSize: CoreSpace.space48,
        hexInputWidth: CoreSpace.space112,
        swatchGapStyle: CoreGapStyle(size: CoreSpace.space12),
        swatchBorderRadius: CoreBorderRadius.all(CoreRadius.radius16),
        borderColor: CoreColor.token(CoreColors.primary),
        borderWidth: CoreStrokeWidth.stroke2,
      ),
    );
  }
}
```

### `inline`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ColorPickerInlineExample extends StatefulWidget {
  const ColorPickerInlineExample({super.key});

  @override
  State<ColorPickerInlineExample> createState() => _ColorPickerInlineExampleState();
}

class _ColorPickerInlineExampleState extends State<ColorPickerInlineExample> {
  Color _color = const Color(0xFF6750A4);

  @override
  Widget build(BuildContext context) {
    return ColorPicker(
      color: _color,
      promptMode: CoreColorPickerPromptMode.inline,
      onChanged: (value) {
        setState(() => _color = value);
      },
    );
  }
}
```

### `spectrum`

```dart
import 'package:coui_flutter/coui_flutter.dart';

class ColorPickerSpectrumExample extends StatefulWidget {
  const ColorPickerSpectrumExample({super.key});

  @override
  State<ColorPickerSpectrumExample> createState() => _ColorPickerSpectrumExampleState();
}

class _ColorPickerSpectrumExampleState extends State<ColorPickerSpectrumExample> {
  Color _color = const Color(0xFF6750A4);

  @override
  Widget build(BuildContext context) {
    return ColorPicker(
      color: _color,
      promptMode: CoreColorPickerPromptMode.spectrum,
      showHexInput: true,
      onChanged: (value) {
        setState(() => _color = value);
      },
    );
  }
}
```
