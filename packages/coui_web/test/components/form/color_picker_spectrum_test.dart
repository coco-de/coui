// The `spectrum` presentation of the Web ColorPicker: a colour box drawn in
// place, with a filled hex input under it — and the default presentation
// left as it was.
//
// Pointer and key handling is not run here: `dart test` runs this suite on
// the VM, where `universal_web`'s `Event.target`, `MouseEvent` geometry and
// `KeyboardEvent.key` are unsupported. What the VM can see — the markup,
// the handlers each state wires up, the arrow keys' arithmetic
// (`colorPickerSpectrumKeyTarget`) and the colour math they call — is
// pinned below; the math itself is pinned in coui_core.
import 'package:coui_web/coui_web.dart';
import 'package:coui_web/src/components/form/color_picker/color_picker_spectrum_keys.dart';
import 'package:jaspr_test/jaspr_test.dart';

import '../../helpers/pump_with_theme.dart';

const String _kStart = '#6750A4';

/// English chrome strings — the spectrum's accessible name and empty value.
const String _kLabel = 'Select color';
const String _kNoColour = 'No colour picked';

/// Captures the ambient themed [BuildContext] so resolver-level tests can
/// call `resolveColorPicker` directly.
class _ContextCapture extends StatelessComponent {
  const _ContextCapture(this.onBuild);

  final void Function(BuildContext context) onBuild;

  @override
  Component build(BuildContext context) {
    onBuild(context);
    return const div([]);
  }
}

BuildContext _themedContext(ComponentTester tester) {
  late BuildContext context;
  pumpWithTheme(tester, _ContextCapture((c) => context = c));
  return context;
}

/// Rebuilds the picker in place with a new colour, so it reaches
/// `didUpdateComponent` rather than mounting afresh.
class _ColorHost extends StatefulComponent {
  const _ColorHost({required this.onState});

  final void Function(_ColorHostState state) onState;

  @override
  State<_ColorHost> createState() => _ColorHostState();
}

class _ColorHostState extends State<_ColorHost> {
  String color = _kStart;

  void setColor(String next) => setState(() => color = next);

  @override
  Component build(BuildContext context) {
    component.onState(this);
    return ColorPicker(color: color, showHexInput: true, promptMode: .spectrum);
  }
}

List<DomComponent> _dom(bool Function(DomComponent c) test) => find
    .byComponentPredicate((c) => c is DomComponent && test(c))
    .evaluate()
    .map((e) => e.component as DomComponent)
    .toList();

/// The spectrum box — the slider that carries a value text (the hue bar of
/// the popover panel carries none).
List<DomComponent> _spectrum() => _dom(
  (c) =>
      c.attributes?['role'] == 'slider' &&
      (c.attributes?.containsKey('aria-valuetext') ?? false),
);

/// The handle — the disc placed by `left` / `top` and filled with [hex].
List<DomComponent> _handles(String hex) => _dom(
  (c) =>
      c.styles?.properties['background-color'] == hex &&
      (c.styles?.properties.containsKey('left') ?? false),
);

List<TextField> _fields() => find
    .byType(TextField)
    .evaluate()
    .map((e) => e.component as TextField)
    .toList();

String _percent(double fraction) => '${(fraction * 100).clamp(0, 100)}%';

void main() {
  group('ColorPicker default presentation', () {
    testComponents('stays the field trigger with the hex input beside it', (
      tester,
    ) async {
      expect(
        CoreColorPickerContract.defaultPromptMode,
        CoreColorPickerPromptMode.popover,
      );
      pumpWithTheme(
        tester,
        const ColorPicker(color: _kStart, showHexInput: true),
      );
      await tester.pump();
      expect(find.byType(Popover), findsOneComponent);
      expect(_spectrum(), isEmpty);
      final field = _fields().single;
      expect(field.variant, isNull);
      const width = '${CoreColorPickerStyle.defaultHexInputWidth / 16}rem';
      expect(
        _dom((c) => c.styles?.properties['width'] == width),
        isNotEmpty,
        reason: 'the hex input keeps its fixed trigger-row width',
      );
    });
  });

  group('ColorPicker spectrum resolver', () {
    testComponents('a 160 box with an 8 corner, both gradients and the hex '
        'input 14 under it', (tester) async {
      final context = _themedContext(tester);
      final resolved = resolveColorPicker(context, scopeId: 'co-spectrum');

      expect(
        resolved.spectrumRoot.className.split(' '),
        containsAll(['flex', 'flex-col', 'w-full']),
      );
      expect(
        resolved.spectrumRoot.inlineStyles!.properties['gap'],
        spaceCss(CoreColorPickerStyle.defaultSpectrumSpacing),
      );
      expect(
        resolved.spectrum.className.split(' '),
        containsAll(['relative', 'w-full', 'cursor-crosshair', 'outline-none']),
      );
      final box = resolved.spectrum.inlineStyles!.properties;
      expect(box['height'], '10.0rem');
      expect(box['border-radius'], contains('radius-8'));
      expect(
        box['background'],
        'linear-gradient(to bottom, rgba(0, 0, 0, 0), '
        'rgba(0, 0, 0, 0.85)), '
        'linear-gradient(to right, rgb(255, 52, 52), rgb(254, 218, 52), '
        'rgb(50, 190, 104), rgb(61, 92, 220))',
      );
      expect(resolved.spectrumHexInputWrap.className, 'w-full');
      expect(
        resolved.spectrumFocusOutlineStyle.borderRadius,
        CoreColorPickerStyle.defaultSpectrumBorderRadius,
      );
    });

    testComponents('the style sets the height, corner radius and spacing', (
      tester,
    ) async {
      final context = _themedContext(tester);
      final resolved = resolveColorPicker(
        context,
        scopeId: 'co-spectrum',
        colorPickerStyle: const CoreColorPickerStyle(
          spectrumHeight: 100,
          spectrumBorderRadius: CoreBorderRadius.all(CoreRadius.radius4),
          spectrumSpacing: 8,
        ),
      );
      final box = resolved.spectrum.inlineStyles!.properties;
      expect(box['height'], '6.25rem');
      expect(box['border-radius'], contains('radius-4'));
      expect(
        resolved.spectrumRoot.inlineStyles!.properties['gap'],
        spaceCss(8),
      );
      expect(
        resolved.spectrumFocusOutlineStyle.borderRadius,
        const CoreBorderRadius.all(CoreRadius.radius4),
      );
    });
  });

  group('ColorPicker spectrum presentation', () {
    testComponents('draws a slider named for picking a colour, its value '
        'the hex', (tester) async {
      pumpWithTheme(
        tester,
        const ColorPicker(
          color: _kStart,
          showHexInput: true,
          promptMode: .spectrum,
        ),
      );
      await tester.pump();
      expect(find.byType(Popover), findsNothing);

      final root = _dom((c) => c.attributes?['role'] == 'group').single;
      expect(
        root.classes!.split(' '),
        containsAll(['flex', 'flex-col', 'w-full']),
      );

      final box = _spectrum().single;
      final point = colorPickerSpectrumPoint(_kStart);
      expect(box.attributes, containsPair('aria-label', _kLabel));
      expect(box.attributes, containsPair('aria-valuemin', '0'));
      expect(box.attributes, containsPair('aria-valuemax', '100'));
      expect(
        box.attributes,
        containsPair('aria-valuenow', '${(point.x * 100).round()}'),
      );
      expect(box.attributes, containsPair('aria-valuetext', _kStart));
      expect(box.attributes, containsPair('tabindex', '0'));
      expect(box.attributes!.containsKey('aria-disabled'), isFalse);
      expect(
        box.events!.keys,
        containsAll(['focus', 'blur', 'mousedown', 'mousemove', 'keydown']),
      );
      expect(
        box.styles!.properties['background'],
        contains('linear-gradient(to right'),
      );

      final handle = _handles(_kStart).single;
      expect(handle.styles!.properties['left'], _percent(point.x));
      expect(handle.styles!.properties['top'], _percent(point.y));

      final outline = find.byType(FocusOutline).evaluate().first.component;
      expect((outline as FocusOutline).focused, isFalse);

      final field = _fields().single;
      expect(field.variant, CoreTextFieldVariant.filled);
      expect(field.initialValue, _kStart);
      expect(field.enabled, isTrue);
    });

    testComponents("the caller's id, classes and css land on the root", (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        const ColorPicker(
          color: _kStart,
          promptMode: .spectrum,
          id: 'brand-colour',
          classes: 'brand-picker',
          css: Styles(raw: {'margin': '1rem'}),
        ),
      );
      await tester.pump();
      final root = _dom((c) => c.attributes?['role'] == 'group').single;
      expect(root.id, 'brand-colour');
      expect(
        root.classes!.split(' '),
        containsAll(['flex', 'flex-col', 'brand-picker']),
      );
      expect(root.styles!.properties, containsPair('margin', '1rem'));
      expect(
        root.styles!.properties['gap'],
        spaceCss(CoreColorPickerStyle.defaultSpectrumSpacing),
      );
    });

    testComponents('a typed hex is committed as it is typed and moves the '
        'handle to it', (tester) async {
      final changes = <String>[];
      pumpWithTheme(
        tester,
        ColorPicker(
          color: _kStart,
          onChanged: changes.add,
          showHexInput: true,
          promptMode: .spectrum,
        ),
      );
      await tester.pump();

      // Not a colour yet: nothing is committed.
      _fields().single.onChanged!('#3D5C');
      await tester.pump();
      expect(changes, isEmpty);
      expect(_spectrum().single.attributes!['aria-valuetext'], _kStart);

      // Six digits, without the hash and in lower case.
      _fields().single.onChanged!('3d5cdc');
      await tester.pump();
      expect(changes, ['#3D5CDC']);
      expect(
        _spectrum().single.attributes,
        containsPair('aria-valuetext', '#3D5CDC'),
      );
      // The last spectrum colour: the top-right corner.
      final handle = _handles('#3D5CDC').single;
      expect(handle.styles!.properties['left'], _percent(1));
      expect(handle.styles!.properties['top'], _percent(0));
      expect(_fields().single.initialValue, '#3D5CDC');
    });

    testComponents('the press and blur handlers are inert without a browser', (
      tester,
    ) async {
      final changes = <String>[];
      pumpWithTheme(
        tester,
        ColorPicker(
          color: _kStart,
          onChanged: changes.add,
          promptMode: .spectrum,
        ),
      );
      await tester.pump();
      final spectrum = find.byComponentPredicate(
        (c) =>
            c is DomComponent &&
            (c.attributes?.containsKey('aria-valuetext') ?? false),
      );
      // The SSR stubs read no pointer position, so nothing is picked.
      tester
        ..dispatchEvent(spectrum, 'mousedown')
        ..dispatchEvent(spectrum, 'mousemove')
        ..dispatchEvent(spectrum, 'blur');
      await tester.pump();
      expect(changes, isEmpty);
      expect(_spectrum().single.attributes!['aria-valuetext'], _kStart);
    });

    testComponents('without showHexInput the spectrum stands alone', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        const ColorPicker(color: _kStart, promptMode: .spectrum),
      );
      await tester.pump();
      expect(_spectrum(), hasLength(1));
      expect(_fields(), isEmpty);
    });

    testComponents('no colour: no handle, an empty hex input and the '
        'placeholder as the value text', (tester) async {
      pumpWithTheme(
        tester,
        const ColorPicker(color: '', showHexInput: true, promptMode: .spectrum),
      );
      await tester.pump();
      final box = _spectrum().single;
      expect(box.attributes, containsPair('aria-valuetext', _kNoColour));
      expect(
        _dom((c) => c.styles?.properties.containsKey('left') ?? false),
        isEmpty,
      );
      expect(_fields().single.initialValue, '');
    });

    testComponents('disabled, it stays in view and takes no input', (
      tester,
    ) async {
      pumpWithTheme(
        tester,
        const ColorPicker(
          color: _kStart,
          enabled: false,
          showHexInput: true,
          promptMode: .spectrum,
        ),
      );
      await tester.pump();
      final root = _dom((c) => c.attributes?['role'] == 'group').single;
      expect(root.attributes, containsPair('aria-disabled', 'true'));

      final box = _spectrum().single;
      expect(box.attributes, containsPair('aria-disabled', 'true'));
      expect(box.attributes!.containsKey('tabindex'), isFalse);
      expect(box.classes!.split(' '), contains('pointer-events-none'));
      expect(box.events!.keys, unorderedEquals(['focus', 'blur']));
      expect(_handles(_kStart), hasLength(1));
      expect(_fields().single.enabled, isFalse);
    });

    testComponents('a colour handed in moves the handle and the value', (
      tester,
    ) async {
      late _ColorHostState host;
      pumpWithTheme(tester, _ColorHost(onState: (state) => host = state));
      await tester.pump();
      expect(_spectrum().single.attributes!['aria-valuetext'], _kStart);

      // The last spectrum colour: the top-right corner.
      host.setColor('#3D5CDC');
      await tester.pump();
      final box = _spectrum().single;
      expect(box.attributes, containsPair('aria-valuetext', '#3D5CDC'));
      expect(box.attributes, containsPair('aria-valuenow', '100'));
      final handle = _handles('#3D5CDC').single;
      expect(handle.styles!.properties['left'], _percent(1));
      expect(handle.styles!.properties['top'], _percent(0));
      expect(_fields().single.initialValue, '#3D5CDC');

      // An invalid colour empties the spectrum.
      host.setColor('');
      await tester.pump();
      expect(
        _spectrum().single.attributes,
        containsPair('aria-valuetext', _kNoColour),
      );
      expect(_handles('#3D5CDC'), isEmpty);
    });
  });

  group('colorPickerSpectrumKeyTarget', () {
    /// A spectrum point within float rounding of ([x], [y]).
    Matcher point(double x, double y) => isA<({double x, double y})>()
        .having((target) => target.x, 'x', closeTo(x, 1e-9))
        .having((target) => target.y, 'y', closeTo(y, 1e-9));

    const centre = (x: 0.5, y: 0.5);

    test('Left and Right move across the colours, Up lighter and Down '
        'darker, by one step', () {
      expect(
        colorPickerSpectrumKeyTarget('ArrowLeft', from: centre),
        point(0.49, 0.5),
      );
      expect(
        colorPickerSpectrumKeyTarget('ArrowRight', from: centre),
        point(0.51, 0.5),
      );
      expect(
        colorPickerSpectrumKeyTarget('ArrowUp', from: centre),
        point(0.5, 0.49),
      );
      expect(
        colorPickerSpectrumKeyTarget('ArrowDown', from: centre),
        point(0.5, 0.51),
      );
    });

    test('with Shift, by ten steps', () {
      expect(
        colorPickerSpectrumKeyTarget('ArrowLeft', from: centre, shift: true),
        point(0.4, 0.5),
      );
      expect(
        colorPickerSpectrumKeyTarget('ArrowRight', from: centre, shift: true),
        point(0.6, 0.5),
      );
      expect(
        colorPickerSpectrumKeyTarget('ArrowUp', from: centre, shift: true),
        point(0.5, 0.4),
      );
      expect(
        colorPickerSpectrumKeyTarget('ArrowDown', from: centre, shift: true),
        point(0.5, 0.6),
      );
    });

    test('the point stops at the edges', () {
      expect(
        colorPickerSpectrumKeyTarget('ArrowLeft', from: (x: 0.005, y: 0.3)),
        point(0, 0.3),
      );
      expect(
        colorPickerSpectrumKeyTarget('ArrowUp', from: (x: 0.3, y: 0)),
        point(0.3, 0),
      );
      expect(
        colorPickerSpectrumKeyTarget(
          'ArrowRight',
          from: (x: 0.95, y: 1),
          shift: true,
        ),
        point(1, 1),
      );
      expect(
        colorPickerSpectrumKeyTarget(
          'ArrowDown',
          from: (x: 1, y: 0.95),
          shift: true,
        ),
        point(1, 1),
      );
    });

    test('any other key moves nothing', () {
      for (final key in ['Enter', ' ', 'Tab', 'Home', 'End', 'PageUp', 'a']) {
        expect(
          colorPickerSpectrumKeyTarget(key, from: centre),
          isNull,
          reason: key,
        );
        expect(
          colorPickerSpectrumKeyTarget(key, from: centre, shift: true),
          isNull,
          reason: 'Shift + $key',
        );
      }
    });
  });
}
