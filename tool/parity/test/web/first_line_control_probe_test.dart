// Where Chrome puts a checkbox's box and a radio's ring beside their text —
// the browser half of `first_line_alignment_test.dart` (#425). The unit tests
// read a `min-height: 1lh` and an `items-start`; whether they add up to "the
// control sits on the first line" is layout, so this file measures it at every
// size, with one, two and three lines of description, a label that wraps and a
// description on its own.
import 'dart:convert';
import 'dart:io';

import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:path/path.dart' as p;
import 'package:puppeteer/puppeteer.dart' as pptr;

import '../../src/web/local_fonts.dart';
import '../../src/web/offline_tailwind_harness.dart';

/// Layout holds lengths in 1/64 px, on both edges of both boxes.
const double _kEpsilon = 0.05;

const String _kLabel = '환불 제한에 동의합니다';
const String _kDescription = '열람을 시작하면 환불이 제한돼요.';

String? _systemChromePath() {
  const candidates = [
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    '/usr/bin/google-chrome',
    '/usr/bin/google-chrome-stable',
    '/usr/bin/chromium-browser',
    '/usr/bin/chromium',
  ];
  for (final path in candidates) {
    if (File(path).existsSync()) return path;
  }

  return null;
}

/// Per probe: the control's middle, and the middle of the first line — the
/// first glyph's own box, which the line centres its content on.
const String _kMeasureJs = '''
() => {
  const out = {};
  for (const el of document.querySelectorAll('[data-first-line]')) {
    const control = el.querySelector('.co-checkbox-box, [role=radio]');
    const c = control.getBoundingClientRect();
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT, {
      acceptNode: (n) => n.parentElement.closest('style') || !n.data.trim()
        ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT,
    });
    const node = walker.nextNode();
    let line = null;
    let lines = 0;
    if (node) {
      const range = document.createRange();
      range.setStart(node, 0);
      range.setEnd(node, 1);
      const r = range.getBoundingClientRect();
      line = (r.top + r.bottom) / 2;
      range.selectNodeContents(node);
      lines = new Set([...range.getClientRects()].map((q) => q.top)).size;
    }
    out[el.id] = {
      control: (c.top + c.bottom) / 2,
      left: c.left - el.getBoundingClientRect().left,
      line,
      lines,
      row: el.firstElementChild.getBoundingClientRect().height,
      height: c.height,
    };
  }
  return JSON.stringify(out);
}
''';

void main() {
  final repoRoot = Directory.current.path;
  final vendoredScript = loadVendoredTailwindScript(repoRoot: repoRoot);
  final themeConfig = ThemeConfig.defaults();
  final chromePath = _systemChromePath();

  // The kit leaves Tailwind's preflight off, so the page brings the reset a
  // consuming app does — without it a bordered control outgrows its size.
  const reset =
      '*,::before,::after{box-sizing:border-box;border-width:0;'
      'border-style:solid;}';

  Component page(Component child) => .fragment([
    Document.head(
      children: [
        const Component.element(tag: 'style', children: [RawText(reset)]),
        Component.element(tag: 'script', children: [RawText(vendoredScript)]),
        Component.element(
          tag: 'script',
          children: [RawText(themeConfig.tailwindConfig)],
        ),
        Component.element(
          tag: 'style',
          children: [RawText(themeConfig.cssVariables)],
        ),
        Component.element(
          tag: 'style',
          children: [RawText(buildLocalFontFaceCss())],
        ),
      ],
    ),
    CoUIWeb(theme: .coui, child: child),
  ]);

  Component probe(String id, Component child, {String? width}) => div(
    [child],
    id: id,
    attributes: const {'data-first-line': ''},
    styles: width == null ? null : Styles(raw: {'width': width}),
  );

  final texts = <String, (String?, String?)>{
    'label': (_kLabel, null),
    'one': (_kLabel, _kDescription),
    'two': (_kLabel, List.filled(8, _kDescription).join(' ')),
    'wrapped': (List.filled(8, _kLabel).join(' '), null),
    'alone': (null, _kDescription),
  };

  testServer(
    'the control sits on the first line at every size',
    (tester) async {
      tester.pumpComponent(
        page(
          div([
            for (final size in CoreComponentSize.values)
              for (final MapEntry(key: name, value: (label, description))
                  in texts.entries) ...[
                probe(
                  'checkbox-${size.name}-$name',
                  Checkbox(
                    size: size,
                    label: label,
                    description: description,
                  ),
                  width: '320px',
                ),
                for (final variant in CoreRadioGroupVariant.values)
                  probe(
                    'radio-${variant.name}-${size.name}-$name',
                    Radio(
                      value: 'a',
                      groupSize: size,
                      groupVariant: variant,
                      label: label,
                      description: description,
                    ),
                    width: '320px',
                  ),
              ],
            probe('bare', const Checkbox()),
          ]),
        ),
      );
      final html = (await tester.request('/')).body;

      final tempDir = Directory.systemTemp.createTempSync(
        'coui-parity-first-line-probe-',
      );
      final browser = await pptr.puppeteer.launch(executablePath: chromePath);
      final Map<String, dynamic> measured;
      try {
        final file = File(p.join(tempDir.path, 'first-line.html'))
          ..writeAsStringSync(html);
        final chrome = await browser.newPage();
        await chrome.setOfflineMode(true);
        final _ = await chrome.goto(
          Uri.file(file.path).toString(),
          wait: pptr.Until.load,
        );
        await chrome.evaluate<void>(
          '() => document.fonts.ready.then(() => {})',
        );
        measured =
            jsonDecode(await chrome.evaluate<String>(_kMeasureJs))
                as Map<String, dynamic>;
      } finally {
        await browser.close();
        tempDir.deleteSync(recursive: true);
      }

      // The glyph box may sit up to half a pixel off its line's middle — the
      // browser floors the leading above it — so the line is read off the
      // one-line label, where the control is centred on the row itself, and
      // every other pose is held to the same distance.
      final off = <String>[];
      double gap(String id) {
        final read = measured[id] as Map<String, dynamic>;

        return (read['control'] as num).toDouble() -
            (read['line'] as num).toDouble();
      }

      for (final id in measured.keys.where((id) => id != 'bare')) {
        final prefix = id.substring(0, id.lastIndexOf('-'));
        final pose = id.substring(id.lastIndexOf('-') + 1);
        if (gap(id).abs() > 1) off.add('$id is ${gap(id)} off its first line');
        if (pose != 'alone' &&
            (gap(id) - gap('$prefix-label')).abs() > _kEpsilon) {
          off.add(
            '$id is ${gap(id)} off, the lone label ${gap('$prefix-label')}',
          );
        }
        if (pose == 'wrapped' && ((measured[id] as Map)['lines'] as num) < 2) {
          off.add('$id did not wrap');
        }
      }
      expect(off, isEmpty);
      final bare = measured['bare'] as Map<String, dynamic>;
      expect(bare['height'], 16);
    },
    skip: chromePath == null,
  );
}
