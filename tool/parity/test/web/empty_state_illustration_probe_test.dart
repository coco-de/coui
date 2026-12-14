// The illustration slot of `EmptyState` (#335), rendered — the box a real
// Chrome with the vendored Tailwind gives it.
//
// The slot takes any picture and sizes it itself: an `<img>` and an inline
// `<svg>` state a size of their own, and the stylesheet has to win over both
// without stretching them. A VM test sees the classes, not the pixels.
import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart';
import 'package:path/path.dart' as p;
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

/// A 400 × 300 picture, as a file an `<img>` loads.
const _kImage =
    'data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 '
    'width=%22400%22 height=%22300%22%3E%3Crect width=%22400%22 '
    'height=%22300%22/%3E%3C/svg%3E';

Component _img() => const img(src: _kImage, alt: '');

Component _svg() => const Component.element(
  tag: 'svg',
  attributes: {'viewBox': '0 0 100 100', 'width': '100', 'height': '100'},
  children: [
    Component.element(
      tag: 'rect',
      attributes: {'width': '100', 'height': '100'},
    ),
  ],
);

Component _case(
  String id,
  CoreEmptyStateVariant variant,
  Component picture, {
  int width = 600,
}) => div(
  [
    EmptyState(
      variant: variant,
      illustration: picture,
      title: span([const Text('Nothing here yet')], classes: 'the-title'),
    ),
  ],
  id: id,
  styles: Styles(raw: {'width': '${width}px'}),
);

const _kReadJs = '''
() => {
  const out = {};
  for (const el of document.querySelectorAll('[id]')) {
    const picture = el.querySelector('img, svg');
    const title = el.querySelector('.the-title');
    if (picture === null || title === null) continue;
    const r = (e) => { const b = e.getBoundingClientRect();
      return [b.left, b.top, b.width, b.height]; };
    out[el.id] = {
      host: r(el), picture: r(picture), title: r(title.parentElement),
      fit: getComputedStyle(picture).objectFit,
      fill: getComputedStyle(picture.parentElement).backgroundColor,
      overflow: el.scrollWidth - el.clientWidth,
    };
    const rect = picture.querySelector('rect');
    if (rect) out[el.id].drawn = r(rect);
  }
  return JSON.stringify(out);
}''';

void main() {
  final chrome = _chromePath();

  group('EmptyStateIllustrationProbe', () {
    late pptr.Browser browser;
    late Directory workDir;
    late Map<String, dynamic> cases;

    setUpAll(() async {
      if (chrome == null) return;
      final html = buildOfflineTailwindHarnessHtml(
        bodyHtml: await renderComponentBodyHtml(
          Theme.defaults(
            child: div([
              _case('normal', .normal, _img()),
              _case('compact', .compact, _img()),
              _case('large', .large, _img()),
              _case('square', .normal, _svg()),
              _case('normal380', .normal, _img(), width: 380),
              _case('compact260', .compact, _img(), width: 260),
              _case('large180', .large, _img(), width: 180),
            ]),
          ),
        ),
        themeConfig: ThemeConfig.defaults(),
        vendoredTailwindScript: loadVendoredTailwindScript(),
      );
      browser = await launchCaptureBrowser(
        width: 800,
        height: 1200,
        executablePath: chrome,
      );
      workDir = Directory.systemTemp.createTempSync('empty-state-probe-');
      final file = File(p.join(workDir.path, 'page.html'))
        ..writeAsStringSync(html);
      final page = await browser.newPage();
      await page.goto(Uri.file(file.absolute.path).toString(), wait: .load);
      await page.waitForFunction(
        "() => getComputedStyle(document.querySelector('img'))"
        ".objectFit === 'contain'",
      );
      cases =
          jsonDecode(await page.evaluate<String>(_kReadJs))
              as Map<String, dynamic>;
      await page.close();
    });

    tearDownAll(() async {
      if (chrome == null) return;
      await browser.close();
      workDir.deleteSync(recursive: true);
    });

    List<num> box(String id, String part) =>
        ((cases[id] as Map<String, dynamic>)[part] as List<dynamic>)
            .cast<num>();

    for (final (id, width, height, gap) in [
      ('normal', 160, 120, 24),
      ('compact', 120, 90, 16),
      ('large', 200, 150, 24),
      ('normal380', 160, 120, 24),
      ('compact260', 120, 90, 16),
    ]) {
      test('$id draws the picture $width × $height, $gap over the title', () {
        final picture = box(id, 'picture');
        final host = box(id, 'host');
        expect(picture[2], closeTo(width, 0.5));
        expect(picture[3], closeTo(height, 0.5));
        expect(
          picture[0] + picture[2] / 2,
          closeTo(host[0] + host[2] / 2, 0.5),
        );
        expect(
          box(id, 'title')[1] - picture[1] - picture[3],
          closeTo(gap, 0.5),
        );
        final read = cases[id] as Map<String, dynamic>;
        expect(read['fit'], 'contain');
        expect(read['fill'], 'rgba(0, 0, 0, 0)');
        expect(read['overflow'], 0);
      }, skip: chrome == null ? 'no Chrome' : false);
    }

    test('a square picture keeps its ratio inside the box', () {
      final drawn = box('square', 'drawn');
      expect(drawn[2], closeTo(120, 0.5));
      expect(drawn[3], closeTo(120, 0.5));
    }, skip: chrome == null ? 'no Chrome' : false);

    test('a host narrower than the box does not scroll sideways', () {
      final read = cases['large180'] as Map<String, dynamic>;
      expect(read['overflow'], 0);
      expect(box('large180', 'picture')[2], lessThanOrEqualTo(180));
    }, skip: chrome == null ? 'no Chrome' : false);
  });
}
