// The `spectrum` presentation of `ColorPicker`, driven in a browser.
//
// The VM suite cannot dispatch a key or a mouse event: it pins the markup,
// the handlers each state wires up and the arrow keys' arithmetic in
// `color_picker_spectrum_test.dart`. This file runs the handlers
// themselves. It is a browser test, so `dart test` leaves it out unless a
// browser platform is asked for:
//
//     dart test -p chrome test/components/form/color_picker_spectrum_browser_test.dart
//
// The events are synthetic `keydown` / `mousedown` / `mousemove` events
// dispatched on the spectrum box. What the browser itself does with a key
// (Tab, scrolling the page) is not run here.
@TestOn('browser')
library;

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

/// A colour of the spectrum, so its point is the one it was picked at.
final String _start = colorPickerSpectrumHex(x: 0.5, y: 0.5);

/// A picker that keeps the colour it is handed back, as a form state would.
class _Host extends StatefulComponent {
  const _Host({required this.log, this.enabled = true});

  final List<String> log;
  final bool enabled;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String _value = _start;

  @override
  Component build(BuildContext context) => div(
    styles: const Styles(raw: {'width': '200px'}),
    [
      ColorPicker(
        id: 'picker',
        color: _value,
        enabled: component.enabled,
        showHexInput: true,
        promptMode: .spectrum,
        onChanged: (next) {
          component.log.add(next);
          setState(() => _value = next);
        },
      ),
    ],
  );
}

Component _page(Component child) => CoUIWeb(theme: .coui, child: child);

web.HTMLElement _box() =>
    web.document.querySelector('#picker [role="slider"]')! as web.HTMLElement;

/// Whether the focus ring around the box shows: its `FocusOutline` wrapper
/// paints the outline at alpha 0 when it is hidden.
bool _ringShown() {
  final ring = _box().parentElement!;
  final style = ring.getAttribute('style') ?? '';
  final color = RegExp(r'outline-color:\s*([^;]+)').firstMatch(style);
  return color != null && !color.group(1)!.trim().endsWith('/ 0)');
}

/// Dispatches a `keydown` on the focused element, and says whether a
/// handler took it.
Future<bool> _press(String key, {bool shift = false}) async {
  final event = web.KeyboardEvent(
    'keydown',
    web.KeyboardEventInit(
      key: key,
      bubbles: true,
      cancelable: true,
      shiftKey: shift,
    ),
  );
  final _ = web.document.activeElement!.dispatchEvent(event);
  await pumpEventQueue();
  return event.defaultPrevented;
}

/// Dispatches a mouse [type] on the box at ([x], [y]) of its size, and
/// returns the point of the box it landed on, as the picker reads it.
Future<({double x, double y})> _mouse(
  String type,
  double x,
  double y, {
  int buttons = 1,
}) async {
  final box = _box();
  final rect = box.getBoundingClientRect();
  final clientX = (rect.left + rect.width * x).round();
  final clientY = (rect.top + rect.height * y).round();
  final _ = box.dispatchEvent(
    web.MouseEvent(
      type,
      web.MouseEventInit(
        bubbles: true,
        cancelable: true,
        buttons: buttons,
        clientX: clientX,
        clientY: clientY,
      ),
    ),
  );
  await pumpEventQueue();
  return (
    x: ((clientX - rect.left) / rect.width).clamp(0.0, 1.0),
    y: ((clientY - rect.top) / rect.height).clamp(0.0, 1.0),
  );
}

void main() {
  testClient('the arrow keys move the picked point, Shift by ten steps, and '
      'stop at the edge', (tester) async {
    final log = <String>[];
    tester.pumpComponent(_page(_Host(log: log)));
    await pumpEventQueue();
    final start = colorPickerSpectrumPoint(_start);
    _box().focus();
    await pumpEventQueue();
    expect(web.document.activeElement, _box());

    expect(await _press('ArrowRight'), isTrue);
    expect(await _press('ArrowDown', shift: true), isTrue);
    final moved = colorPickerSpectrumHex(
      x: start.x + kColorPickerSpectrumStep,
      y: start.y + kColorPickerSpectrumLargeStep,
    );
    expect(log, [
      colorPickerSpectrumHex(x: start.x + kColorPickerSpectrumStep, y: start.y),
      moved,
    ]);
    expect(_box().getAttribute('aria-valuetext'), moved);
    expect(
      _box().getAttribute('aria-valuenow'),
      '${((start.x + kColorPickerSpectrumStep) * 100).round()}',
    );
    expect(_ringShown(), isTrue);

    // Up from the top row stays on it and reports nothing new.
    for (var press = 0; press < 8; press++) {
      await _press('ArrowUp', shift: true);
    }
    final atTop = log.length;
    expect(await _press('ArrowUp'), isTrue);
    expect(log, hasLength(atTop));
    expect(
      log.last,
      colorPickerSpectrumHex(x: start.x + kColorPickerSpectrumStep, y: 0),
    );

    // A key the spectrum does not own is left to the page.
    expect(await _press('a'), isFalse);
    expect(await _press('Enter'), isFalse);
    expect(log, hasLength(atTop));
  });

  testClient('a press picks the colour under the pointer and hides the ring; '
      'a drag follows it', (tester) async {
    final log = <String>[];
    tester.pumpComponent(_page(_Host(log: log)));
    await pumpEventQueue();
    _box().focus();
    await pumpEventQueue();
    await _press('ArrowLeft');
    expect(_ringShown(), isTrue);

    final pressed = await _mouse('mousedown', 0.25, 0.75);
    expect(log.last, colorPickerSpectrumHex(x: pressed.x, y: pressed.y));
    expect(_ringShown(), isFalse);

    final dragged = await _mouse('mousemove', 0.9, 0.1);
    expect(log.last, colorPickerSpectrumHex(x: dragged.x, y: dragged.y));

    // A hover with no button held picks nothing.
    final count = log.length;
    await _mouse('mousemove', 0.5, 0.5, buttons: 0);
    expect(log, hasLength(count));

    // Back to the keys: the ring shows again.
    await _press('ArrowRight');
    expect(_ringShown(), isTrue);
  });

  testClient('disabled, the box takes neither focus nor input', (
    tester,
  ) async {
    final log = <String>[];
    tester.pumpComponent(_page(_Host(log: log, enabled: false)));
    await pumpEventQueue();
    _box().focus();
    await pumpEventQueue();
    expect(web.document.activeElement, isNot(_box()));

    await _mouse('mousedown', 0.25, 0.25);
    final _ = _box().dispatchEvent(
      web.KeyboardEvent(
        'keydown',
        web.KeyboardEventInit(key: 'ArrowRight', bubbles: true),
      ),
    );
    await pumpEventQueue();
    expect(log, isEmpty);
    expect(_box().getAttribute('aria-valuetext'), _start);
  });
}
