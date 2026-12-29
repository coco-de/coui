import 'dart:math' as math;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';

/// Moving a selection must not flash: no frame of the transition may be
/// darker than both the colour it starts from and the colour it ends on.
///
/// `Color.lerp` mixes the channels of a transparent BLACK into the target,
/// so a face fading in from `0x00000000` reads grey halfway. Only painted
/// pixels show that, so these tests read them back frame by frame.
const _kBoundary = ValueKey<String>('boundary');
const _kFrame = Duration(milliseconds: 10);
const _kFrames = 15;

/// Rounding slack of an 8-bit channel.
const _kSlack = 2.0;

Widget _app(Widget child) => CoUIApp(
  theme: const ThemeData(),
  home: Center(
    child: RepaintBoundary(
      key: _kBoundary,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: SizedBox(width: 360, child: child),
      ),
    ),
  ),
);

/// The mean of the painted RGB channels at each of [points].
Future<List<double>> _read(WidgetTester tester, List<Offset> points) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_kBoundary),
  );
  final origin = boundary.localToGlobal(Offset.zero);
  final values = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData())!;
    final result = [
      for (final point in points)
        () {
          final local = point - origin;
          final offset =
              (local.dy.floor() * image.width + local.dx.floor()) * 4;
          return (bytes.getUint8(offset) +
                  bytes.getUint8(offset + 1) +
                  bytes.getUint8(offset + 2)) /
              3;
        }(),
    ];
    image.dispose();

    return result;
  });

  return values!;
}

/// The darkest value each point takes over the frames that follow.
Future<List<double>> _darkest(WidgetTester tester, List<Offset> points) async {
  var darkest = List<double>.filled(points.length, 255);
  await tester.pump();
  for (var frame = 0; frame < _kFrames; frame++) {
    final values = await _read(tester, points);
    darkest = [
      for (var i = 0; i < points.length; i++) math.min(darkest[i], values[i]),
    ];
    await tester.pump(_kFrame);
  }

  return darkest;
}

void _expectNoDip(
  List<double> darkest,
  List<double> start,
  List<double> end,
) {
  for (var i = 0; i < darkest.length; i++) {
    expect(
      darkest[i],
      greaterThanOrEqualTo(math.min(start[i], end[i]) - _kSlack),
      reason: 'point $i: ${start[i]} -> ${darkest[i]} -> ${end[i]}',
    );
  }
}

/// A point on [face] that is clear of its label and its rounded corners.
Offset _onFace(WidgetTester tester, Finder face) {
  final rect = tester.getRect(face);

  return Offset(rect.left + 3, rect.center.dy);
}

void main() {
  group('pill Tabs', () {
    Finder face(String label) => find
        .ancestor(
          of: find.text(label),
          matching: find.byType(AnimatedContainer),
        )
        .first;

    Future<List<Offset>> pumpTabs(WidgetTester tester) async {
      var selected = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => Tabs(
              selectedIndex: selected,
              onChanged: (index) => setState(() => selected = index),
              tabs: const [
                CoreTabItem<Widget>(label: 'One'),
                CoreTabItem<Widget>(label: 'Two'),
                CoreTabItem<Widget>(label: 'Three'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      return [
        for (final label in ['One', 'Two', 'Three'])
          _onFace(tester, face(label)),
      ];
    }

    testWidgets('switching does not flash', (tester) async {
      final points = await pumpTabs(tester);
      final start = await _read(tester, points);

      await tester.tap(find.text('Two'));
      final darkest = await _darkest(tester, points);
      await tester.pumpAndSettle();

      _expectNoDip(darkest, start, await _read(tester, points));
    });

    testWidgets('releasing a press does not flash', (tester) async {
      final points = await pumpTabs(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Two')),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      final pressed = await _read(tester, points);

      await gesture.up();
      final darkest = await _darkest(tester, points);
      await tester.pumpAndSettle();

      _expectNoDip(darkest, pressed, await _read(tester, points));
    });

    testWidgets('a press still darkens the selected tab', (tester) async {
      final points = await pumpTabs(tester);
      final rest = await _read(tester, points);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('One')),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 200));
      final pressed = await _read(tester, points);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(pressed.first, lessThan(rest.first - 10));
    });
  });

  group('SidebarItem', () {
    Finder face(String label) => find
        .ancestor(
          of: find.text(label),
          matching: find.byType(AnimatedContainer),
        )
        .first;

    testWidgets('moving the selection does not flash', (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, label) in ['One', 'Two', 'Three'].indexed)
                  SidebarItem(
                    label: Text(label),
                    selected: selected == index,
                    onPressed: () => setState(() => selected = index),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final points = [
        for (final label in ['One', 'Two', 'Three'])
          _onFace(tester, face(label)),
      ];
      final start = await _read(tester, points);

      await tester.tap(find.text('Two'));
      final darkest = await _darkest(tester, points);
      await tester.pumpAndSettle();

      _expectNoDip(darkest, start, await _read(tester, points));
    });
  });
}
