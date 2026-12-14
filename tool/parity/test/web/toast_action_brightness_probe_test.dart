// A toast's action in the opposite of the page's brightness (#332), rendered —
// what a real Chrome with the vendored Tailwind draws for it.
//
// The wrapper names a relation (`data-theme="inverse"`), so nothing in the
// markup says which palette the action reads: the stylesheet answers it from
// the document's attribute, the OS preference or the scope around, under the
// contrast preference, in every combination. A VM test can read the rules but
// not which of them wins, so this file reads the computed style.
//
// It also measures what the toast is for: its height, with and without an
// `sm` action.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:coui_web/coui_web.dart';
import 'package:path/path.dart' as p;
import 'package:puppeteer/protocol/emulation.dart' show MediaFeature;
import 'package:puppeteer/puppeteer.dart' as pptr;
import 'package:test/test.dart';

import '../../../browser_launch.dart';
import '../../src/web/offline_tailwind_harness.dart';
import '../../src/web/ssr_render.dart';

/// `CHROME_EXECUTABLE` when it is set, then the system installs.
String? _chromePath() => [
  if (Platform.environment['CHROME_EXECUTABLE'] case final String chrome
      when chrome.isNotEmpty)
    chrome,
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/google-chrome',
  '/usr/bin/google-chrome-stable',
  '/usr/bin/chromium-browser',
  '/usr/bin/chromium',
].where((path) => File(path).existsSync()).firstOrNull;

/// How a page comes to have its brightness.
enum _Page {
  light('light', false),
  dark('dark', false),
  osDark(null, true),
  osDarkButLight('light', true);

  const _Page(this.attribute, this.prefersDark);

  final String? attribute;
  final bool prefersDark;

  bool get isDark => this == dark || this == osDark;
}

Button _undo(CoreButtonVariant variant) => Button(
  variant: variant,
  size: CoreComponentSize.sm,
  onPressed: () {},
  child: Text('Undo'),
);

Component _case(String id, Component toast) => div(
  [toast],
  id: id,
  styles: const Styles(raw: {'width': '340px', 'margin-bottom': '16px'}),
);

Component _body() => div([
  _case('bare', Toast(message: 'Saved')),
  _case('tonal', Toast(message: 'Saved', action: _undo(.tonal))),
  _case('ghost', Toast(message: 'Saved', action: _undo(.ghost))),
  _case('plain', Toast(message: 'Saved', action: _undo(.plain))),
  _case('bare2', Toast(message: 'Saved', description: 'All saved.')),
  _case(
    'tonal2',
    Toast(message: 'Saved', description: 'All saved.', action: _undo(.tonal)),
  ),
  BrightnessScope(
    brightness: .light,
    child: _case('inLight', Toast(message: 'Saved', action: _undo(.tonal))),
  ),
  BrightnessScope(
    brightness: .dark,
    child: _case('inDark', Toast(message: 'Saved', action: _undo(.tonal))),
  ),
]);

const _kReadJs = '''
() => {
  const out = {};
  for (const el of document.querySelectorAll('[id]')) {
    const toast = el.querySelector('[role="status"]');
    if (toast === null) continue;
    const button = toast.querySelector('button');
    const label = button && [...button.querySelectorAll('*')].find(
      (e) => e.childElementCount === 0 && e.textContent === 'Undo');
    const box = (e) => { const r = e.getBoundingClientRect();
      return [r.top, r.height]; };
    out[el.id] = {
      slab: getComputedStyle(toast).backgroundColor,
      text: getComputedStyle(toast).color,
      box: box(toast),
      fill: button && getComputedStyle(button).backgroundColor,
      ink: label && getComputedStyle(label).color,
      button: button && box(button),
    };
  }
  return JSON.stringify(out);
}''';

/// `rgb(1, 2, 3)` / `rgb(1 2 3 / 1)` → its three channels.
List<int> _rgb(Object? css) =>
    RegExp(
          r'\d+(?:\.\d+)?',
        )
        .allMatches(css! as String)
        .take(3)
        .map((m) => num.parse(m[0]!).round())
        .toList();

double _luminance(List<int> rgb) {
  double channel(int value) {
    final s = value / 255;

    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(rgb[0]) +
      0.7152 * channel(rgb[1]) +
      0.0722 * channel(rgb[2]);
}

double _contrast(List<int> a, List<int> b) {
  final la = _luminance(a);
  final lb = _luminance(b);

  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

List<int> _channels(CoreColor? color) {
  final v = color!.value;

  return [(v >> 16) & 255, (v >> 8) & 255, v & 255];
}

void main() {
  final chrome = _chromePath();
  final config = ThemeConfig.defaults();
  final source = CouiColorPresets.source;

  CoreColorScheme schemeFor({required bool dark, required bool contrast}) =>
      switch ((dark, contrast)) {
        (false, false) => source.light(),
        (true, false) => source.dark(),
        (false, true) => source.highContrastLight(),
        (true, true) => source.highContrastDark(),
      };

  group('ToastActionBrightnessProbe', () {
    late pptr.Browser browser;
    late Directory workDir;
    late String html;

    setUpAll(() async {
      if (chrome == null) return;
      html = buildOfflineTailwindHarnessHtml(
        bodyHtml: await renderComponentBodyHtml(
          Theme.defaults(child: _body()),
        ),
        themeConfig: config,
        vendoredTailwindScript: loadVendoredTailwindScript(),
        // The two blocks an app with a dark mode injects.
        additionalHeadHtml:
            '<style>${config.darkVariableBlock}</style>'
            '<style>${config.darkAutoVariableBlock}</style>',
      );
      browser = await launchCaptureBrowser(
        width: 800,
        height: 1200,
        executablePath: chrome,
      );
      workDir = Directory.systemTemp.createTempSync('toast-action-probe-');
    });

    tearDownAll(() async {
      if (chrome == null) return;
      await browser.close();
      workDir.deleteSync(recursive: true);
    });

    Future<Map<String, dynamic>> read(
      _Page mode, {
      required bool contrast,
    }) async {
      final root = RegExp('<html[^>]*>').firstMatch(html)![0]!;
      final bare = root.replaceAll(RegExp(' data-theme="[^"]*"'), '');
      final file = File(p.join(workDir.path, '${mode.name}-$contrast.html'))
        ..writeAsStringSync(
          html.replaceFirst(
            root,
            mode.attribute == null
                ? bare
                : bare.replaceFirst(
                    '<html',
                    '<html data-theme="${mode.attribute}"',
                  ),
          ),
        );
      final page = await browser.newPage();
      try {
        await page.devTools.emulation.setEmulatedMedia(
          features: [
            MediaFeature(
              name: 'prefers-color-scheme',
              value: mode.prefersDark ? 'dark' : 'light',
            ),
            MediaFeature(
              name: 'prefers-contrast',
              value: contrast ? 'more' : 'no-preference',
            ),
          ],
        );
        await page.goto(Uri.file(file.absolute.path).toString(), wait: .load);
        await page.waitForFunction(
          "() => getComputedStyle(document.querySelector('[role=status]'))"
          ".display === 'flex'",
        );

        // The emulation reached the page — without this a preference that did
        // not apply would test the same page twice.
        for (final (query, expected) in [
          ('(prefers-color-scheme:dark)', mode.prefersDark),
          ('(prefers-contrast:more)', contrast),
        ]) {
          expect(
            await page.evaluate<bool>("() => matchMedia('$query').matches"),
            expected,
            reason: query,
          );
        }

        return jsonDecode(await page.evaluate<String>(_kReadJs))
            as Map<String, dynamic>;
      } finally {
        await page.close();
      }
    }

    for (final mode in _Page.values) {
      for (final contrast in [false, true]) {
        test('${mode.name}${contrast ? ', more contrast' : ''}', () async {
          final seen = await read(mode, contrast: contrast);
          // An OS-dark page with the contrast preference is dark with the
          // light raise on top (`_kLightHighContrastSelector` keeps its rank
          // there), so the exact slots are the page's to say; what the action
          // owes is that it reads. Every other page names its scheme.
          final exact = !(mode == _Page.osDark && contrast);

          void expectTonal(String id, {required bool pageDark}) {
            final at = seen[id]! as Map<String, dynamic>;
            final fill = _rgb(at['fill']);
            final ink = _rgb(at['ink']);
            expect(_contrast(ink, fill), greaterThanOrEqualTo(4.5), reason: id);
            if (!exact) return;
            final scheme = schemeFor(dark: !pageDark, contrast: contrast);
            expect(fill, _channels(scheme.primaryContainer), reason: id);
            expect(ink, _channels(scheme.onPrimaryContainer), reason: id);
          }

          expectTonal('tonal', pageDark: mode.isDark);
          expectTonal('tonal2', pageDark: mode.isDark);
          // Inside a scope the scope is what is around, whatever the page.
          expectTonal('inLight', pageDark: false);
          expectTonal('inDark', pageDark: true);

          final ghost = seen['ghost']! as Map<String, dynamic>;
          expect(
            _contrast(_rgb(ghost['ink']), _rgb(ghost['slab'])),
            greaterThanOrEqualTo(4.5),
          );

          // The toast, and a `plain` action on it, stay as they are.
          final plain = seen['plain']! as Map<String, dynamic>;
          final bare = seen['bare']! as Map<String, dynamic>;
          expect(_rgb(plain['ink']), _rgb(plain['text']));
          for (final id in ['tonal', 'ghost', 'plain']) {
            final at = seen[id]! as Map<String, dynamic>;
            expect(at['slab'], bare['slab'], reason: id);
            expect(at['text'], bare['text'], reason: id);
          }
          if (exact) {
            final page = schemeFor(dark: mode.isDark, contrast: contrast);
            expect(_rgb(bare['slab']), _channels(page.inverseSurface));
            expect(_rgb(bare['text']), _channels(page.inverseOnSurface));
          }
        }, skip: chrome == null ? 'no Chrome' : null);
      }
    }

    test('the toast keeps its height when an sm action joins it', () async {
      final seen = await read(_Page.light, contrast: false);
      List<num> box(String id, String key) =>
          ((seen[id]! as Map<String, dynamic>)[key]! as List).cast<num>();

      expect(box('bare', 'box')[1], 48);
      expect(box('tonal', 'box')[1], 48);
      expect(box('plain', 'box')[1], 48);
      expect(box('bare2', 'box')[1], 70);
      expect(box('tonal2', 'box')[1], 70);
      for (final id in ['tonal', 'tonal2']) {
        final [top, height] = box(id, 'box');
        final [buttonTop, buttonHeight] = box(id, 'button');
        expect(buttonHeight, 32);
        expect(
          buttonTop + buttonHeight / 2,
          closeTo(top + height / 2, 0.51),
          reason: '$id is centred',
        );
      }
    }, skip: chrome == null ? 'no Chrome' : null);
  });
}
