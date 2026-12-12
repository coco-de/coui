import 'package:coui_web/coui_web.dart';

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
}
