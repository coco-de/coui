// GENERATED — cd docs_core && dart run tool/gen_code_samples.dart
// Do not hand-edit: each string is cut from the example its preview runs.
// Edit the example, then regenerate.
// dart format off

/// The code shown beside the Web previews of `color-picker`, by variant.
String colorPickerCode(String? variant) {
  return switch (variant) {
    'chain' => _colorPickerChainExample,
    'inline' => _colorPickerInlineExample,
    'spectrum' => _colorPickerSpectrumExample,
    _ => _colorPickerDefaultExample,
  };
}

// color_picker/color_picker_chain_example.dart
const _colorPickerChainExample = '''
class ColorPickerChainExample extends StatefulComponent {
  const ColorPickerChainExample({super.key});

  @override
  State<ColorPickerChainExample> createState() => _ColorPickerChainExampleState();
}

class _ColorPickerChainExampleState extends State<ColorPickerChainExample> {
  String _color = '#3B82F6';

  @override
  Component build(BuildContext context) {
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
}''';

// color_picker/color_picker_inline_example.dart
const _colorPickerInlineExample = '''
class ColorPickerInlineExample extends StatefulComponent {
  const ColorPickerInlineExample({super.key});

  @override
  State<ColorPickerInlineExample> createState() => _ColorPickerInlineExampleState();
}

class _ColorPickerInlineExampleState extends State<ColorPickerInlineExample> {
  String _color = '#6750A4';

  @override
  Component build(BuildContext context) {
    return ColorPicker(
      color: _color,
      promptMode: CoreColorPickerPromptMode.inline,
      onChanged: (value) {
        setState(() => _color = value);
      },
    );
  }
}''';

// color_picker/color_picker_spectrum_example.dart
const _colorPickerSpectrumExample = '''
class ColorPickerSpectrumExample extends StatefulComponent {
  const ColorPickerSpectrumExample({super.key});

  @override
  State<ColorPickerSpectrumExample> createState() => _ColorPickerSpectrumExampleState();
}

class _ColorPickerSpectrumExampleState extends State<ColorPickerSpectrumExample> {
  String _color = '#6750A4';

  @override
  Component build(BuildContext context) {
    return ColorPicker(
      color: _color,
      promptMode: CoreColorPickerPromptMode.spectrum,
      showHexInput: true,
      onChanged: (value) {
        setState(() => _color = value);
      },
    );
  }
}''';

// color_picker/color_picker_default_example.dart
const _colorPickerDefaultExample = '''
class ColorPickerDefaultExample extends StatefulComponent {
  const ColorPickerDefaultExample({super.key});

  @override
  State<ColorPickerDefaultExample> createState() => _ColorPickerDefaultExampleState();
}

class _ColorPickerDefaultExampleState extends State<ColorPickerDefaultExample> {
  String _color = '#3B82F6';

  @override
  Component build(BuildContext context) {
    return ColorPicker(
      color: _color,
      showHexInput: true,
      onChanged: (value) {
        setState(() => _color = value);
      },
    );
  }
}''';
