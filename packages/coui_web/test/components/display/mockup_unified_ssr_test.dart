import 'package:coui_web/coui_web.dart';
import 'package:jaspr_test/server_test.dart';

const _kSource = MockupSource(
  kind: .estimate,
  reference: 'test fixture',
  date: '2026-11-30',
  version: '1',
);
const _kPortrait = MockupCondition(osBuild: 'test', sdk: 'test');
const CoreMockupDeviceRect _kWindow = (
  left: 0.0,
  top: 0.0,
  width: 393.0,
  height: 852.0,
);
const _kFixture = MockupProfile(
  id: 'test-phone',
  label: 'Test phone',
  platform: .ios,
  kind: .phone,
  displays: {
    .main: MockupDisplaySpec(
      width: 393,
      height: 852,
      scale: 3,
      source: _kSource,
    ),
  },
  defaultCondition: _kPortrait,
  captures: [
    MockupCapture(
      id: 'portrait',
      condition: _kPortrait,
      source: _kSource,
      window: _kWindow,
      safeInsets: MockupInsets(top: 59, right: 0, bottom: 34, left: 0),
      regions: [
        MockupRegion(.cutout, (left: 150, top: 14, width: 90, height: 20)),
      ],
    ),
  ],
);

void main() {
  testServer(
    'unified constructors preserve HTML attributes and independent paints',
    (
      tester,
    ) async {
      const rail = CoreColor(0xff334155);
      final previews = <Mockup>[
        Mockup.device(
          id: 'device',
          frameColor: rail,
          child: Mockup.browser(
            id: 'browser',
            addressBar: null,
            frameColor: CoreColor.primary,
            child: MockupCode.fromString(
              '  command\n\n',
              tag: 'section',
              id: 'code',
              attributes: const {'aria-label': 'Example'},
              frameColor: CoreColor.secondary,
            ),
          ),
        ),
        const Mockup.desktop(id: 'desktop', child: Text('주문 확인')),
        const Mockup.browser(id: 'default-browser'),
        const Mockup.foldable(child: div([])),
      ];
      tester.pumpComponent(CoUIWeb(theme: .coui, child: div(previews)));
      final document = (await tester.request('/')).document!;
      final desktop = document.querySelector('#desktop')!;
      expect(desktop.text, contains('주문 확인'));
      expect(
        desktop.text,
        isNot(contains(CoreMockupBrowserContract.defaultAddressBar)),
      );
      final device = document.querySelector('#device')!;
      final browser = device.querySelector('#browser')!;
      final code = browser.querySelector('section[aria-label="Example"]')!;
      expect(device.outerHtml, contains('background-color: rgb(51, 65, 85)'));
      expect(
        browser.outerHtml,
        contains('background-color: rgb(var(--coui-primary))'),
      );
      expect(
        code.parent!.attributes['style'],
        contains('box-sizing: border-box'),
      );
      expect(
        code.outerHtml,
        contains('outline: 1px solid rgb(var(--coui-secondary))'),
      );
      expect(
        code.querySelectorAll('span').map((element) => element.text),
        ['1', '  command', '2', '', '3', ''],
      );
      expect(
        document.querySelector('#default-browser')!.text,
        contains('example.com'),
      );
      expect(browser.text, isNot(contains('example.com')));
    },
  );

  testServer(
    'generic resolution chooses oriented native width inside the styled frame',
    (tester) async {
      const style = CoreMockupDeviceStyle(
        systemBarReferenceWidth: 400,
        landscapeSystemBarReferenceWidth: 800,
        screenAspectWidth: 1,
        screenAspectHeight: 2,
        railWidth: 0,
        bezelWidth: 0,
      );
      tester.pumpComponent(
        CoUIWeb(
          theme: .coui,
          child: div([
            for (final (id, orientation, native) in [
              ('portrait', CoreMockupOrientation.portrait, true),
              ('landscape', CoreMockupOrientation.landscape, true),
              ('legacy', CoreMockupOrientation.portrait, false),
            ])
              Mockup.device(
                width: 200,
                finish: .flat,
                orientation: orientation,
                useDeviceResolution: native,
                mockupDeviceStyle: style,
                child: div(const [], id: id),
              ),
          ]),
        ),
      );
      final document = (await tester.request('/')).document!;
      String styleOf(String id) =>
          document.querySelector('#$id')!.parent!.attributes['style']!;
      expect(styleOf('portrait'), contains('width: 25.0rem'));
      expect(styleOf('portrait'), contains('height: 50.0rem'));
      expect(styleOf('portrait'), contains('scale(0.5)'));
      expect(styleOf('landscape'), contains('width: 50.0rem'));
      expect(styleOf('landscape'), contains('height: 25.0rem'));
      expect(styleOf('landscape'), contains('scale(0.25)'));
      expect(styleOf('legacy'), isNot(contains('transform')));
      expect(
        const MockupDevice(
          useDeviceResolution: true,
          child: div([]),
        ).copyWith().useDeviceResolution,
        isTrue,
      );
    },
  );

  testServer(
    'Flip rotates the pose and keeps its content and fold bounds upright',
    (tester) async {
      final model = MockupProfiles.galaxyZFlip7;
      final base = model.defaultCondition;
      final portrait = MockupProfileSelection(
        model: model,
        condition: base.copyWith(rotation: .portrait),
      );
      final landscape = MockupProfileSelection(
        model: model,
        condition: base.copyWith(rotation: .landscapeLeft),
      );
      tester.pumpComponent(
        CoUIWeb(
          theme: .coui,
          child: div([
            for (final (id, selection, angle) in [
              ('partial', portrait, 90.0),
              ('closing', portrait, 45.0),
              ('open', portrait, 180.0),
              ('cover', portrait, 0.0),
              ('turned', landscape, 90.0),
            ])
              Mockup.foldable(
                id: id,
                width: 220,
                profile: selection,
                foldAngle: angle,
                child: const _FoldBounds(),
              ),
          ]),
        ),
      );
      final document = (await tester.request('/')).document!;
      for (final id in ['partial', 'open', 'cover']) {
        final root = document.querySelector('#$id')!;
        expect(
          root.children.single.attributes['style'],
          contains('rotate(90deg)'),
        );
        expect(
          root
              .querySelector('[data-mockup-display="inner"]')!
              .parent!
              .attributes['style'],
          contains('rotate(-90deg)'),
        );
      }
      final open = document.querySelector('#open')!;
      for (final name in ['open', 'partial', 'turned', 'cover']) {
        final buttons = document.querySelectorAll(
          '#$name [data-mockup-hardware="side-button"]',
        );
        expect(buttons, hasLength(2), reason: name);
        expect(
          buttons.every((element) => element.attributes['points']!.isNotEmpty),
          isTrue,
        );
      }
      final flatRails = open.querySelectorAll('[data-mockup-layer="chassis"]');
      expect(flatRails, hasLength(2));
      for (final rail in flatRails) {
        expect(rail.querySelector('polygon[fill^="url("]'), isNotNull);
      }
      expect(open.querySelector('[data-mockup-mesh="slab-base"]'), isNull);
      final reflection = document.querySelector(
        '#partial [data-mockup-mesh="right-reflection"]',
      );
      expect(reflection?.querySelector('polygon[fill^="url("]'), isNotNull);
      final line = open.querySelector('[data-fold-width]')!;
      expect(double.parse(line.attributes['data-fold-width']!), greaterThan(0));
      expect(double.parse(line.attributes['data-fold-height']!), 0);
      final closing = document.querySelector('#closing')!.children.single;
      expect(closing.children.last.classes, contains('hidden'));
      final backing = closing.querySelector('[data-mockup-layer="backing"]')!;
      for (final half in backing.children.where(
        (e) => e.attributes.containsKey('inert'),
      )) {
        expect(half.classes, isNot(contains('hidden')));
      }
      final closed = document.querySelector('#cover')!;
      final hinge = closed.querySelector('[data-mockup-hardware="hinge"]')!;
      final clippedSlabs = closed.querySelector(
        '[data-mockup-layer="backing"]',
      )!;
      expect(clippedSlabs.contains(hinge), isFalse);
      expect(hinge.attributes['points'], isNotEmpty);
      final outerGlass = closed.querySelector(
        '[data-mockup-mesh="outer-glass"]',
      )!;
      expect(
        outerGlass.querySelectorAll('polygon[fill="#080d14"]'),
        hasLength(2),
      );
      expect(
        closed
            .querySelector('[data-mockup-layer="backing"]')!
            .contains(outerGlass),
        isFalse,
      );
      expect(
        closing.querySelector('[data-mockup-mesh="left-glass"]'),
        isNotNull,
      );
      expect(
        closing.querySelector('[data-mockup-mesh="right-glass"]'),
        isNotNull,
      );
      final partial = document.querySelector('#partial')!;
      expect(
        partial.querySelectorAll('svg[data-mockup-layer="chassis"] polygon'),
        isNotEmpty,
      );
      final turned = document.querySelector('#turned')!;
      expect(
        turned.children.single.attributes['style'],
        contains('rotate(180deg)'),
      );
      expect(
        turned
            .querySelector('[data-mockup-layer="backing"]')!
            .children
            .where((e) => !e.attributes.containsKey('data-mockup-mesh')),
        hasLength(4),
      );
      expect(
        document
            .querySelector('#cover [data-mockup-layer="backing"]')!
            .attributes['style'],
        contains('clip-path: polygon('),
      );
      expect(
        partial
            .querySelector('[data-mockup-layer="backing"]')!
            .attributes['style'],
        isNot(contains('clip-path')),
      );
      final vertical = turned.querySelector('[data-fold-width]')!;
      expect(double.parse(vertical.attributes['data-fold-width']!), 0);
      expect(
        double.parse(vertical.attributes['data-fold-height']!),
        greaterThan(0),
      );
    },
  );

  testServer('Flip artwork and the measured cutout toggle independently', (
    tester,
  ) async {
    final flip = MockupProfiles.galaxyZFlip7;
    final cover = MockupProfileSelection(
      model: flip,
      condition: flip.defaultCondition,
    ).resolve(foldAngle: 0);
    final selection = MockupProfileSelection(
      model: flip,
      condition: cover.condition,
    );
    tester.pumpComponent(
      CoUIWeb(
        theme: .coui,
        child: div([
          for (final camera in [true, false])
            Mockup.device(
              id: camera ? 'with-lenses' : 'without-lenses',
              profile: selection,
              contentFit: .safeArea,
              showCutouts: true,
              showCamera: camera,
              child: const div([]),
            ),
        ]),
      ),
    );
    final page = (await tester.request('/')).document!;
    final visible = page.querySelector('#with-lenses')!;
    final hidden = page.querySelector('#without-lenses')!;
    final lenses = visible.querySelectorAll('[data-mockup-layer="hardware"]');
    expect(lenses, hasLength(2));
    for (final lens in lenses) {
      expect(lens.attributes['style'], contains('border-radius: 9999px'));
    }
    expect(hidden.querySelector('[data-mockup-layer="hardware"]'), isNull);
    for (final layer in ['cutout', 'content']) {
      final selector = '[data-mockup-layer="$layer"]';
      expect(
        hidden.querySelector(selector)!.attributes['style'],
        visible.querySelector(selector)!.attributes['style'],
      );
    }
  });
  testServer('one transform scales native safe bounds and overlays', (
    tester,
  ) async {
    final cases = <Component>[
      for (final show in [true, false])
        Mockup.device(
          id: show ? 'visible' : 'hidden',
          width: 200.5,
          profile: const MockupProfileSelection(
            model: _kFixture,
            condition: _kPortrait,
          ),
          contentFit: .safeArea,
          showSafeArea: show,
          showCamera: show,
          showCutouts: show,
          child: const div([]),
        ),
      Mockup.device(
        id: 'missing',
        width: 200.5,
        profile: MockupProfileSelection(
          model: _kFixture,
          condition: _kPortrait.copyWith(rotation: .landscapeRight),
        ),
        contentFit: .safeArea,
        showSafeArea: true,
        showCutouts: true,
        child: const div([]),
      ),
    ];
    tester.pumpComponent(CoUIWeb(theme: .coui, child: div(cases)));
    final document = (await tester.request('/')).document!;
    final visible = document.querySelector('#visible')!;
    final hidden = document.querySelector('#hidden')!;
    final missing = document.querySelector('#missing')!;
    const content = '[data-mockup-layer="content"]';
    const safe = '[data-mockup-layer="safe-area"]';
    final style = visible.querySelector(content)!.attributes['style'];
    expect(style, contains('top: 3.6875rem'));
    expect(style, contains('height: 47.4375rem'));
    expect(hidden.querySelector(content)!.attributes['style'], style);
    expect(visible.outerHtml, contains('scale(0.5)'));
    final fill = visible.querySelector(safe)!;
    final paint = fill.attributes['style']!;
    expect(paint, contains('pointer-events: none'));
    expect(paint, contains('background-color:'));
    expect(paint, isNot(contains('outline')));
    expect(fill.attributes['aria-hidden'], 'true');
    const margin = '[data-mockup-layer="safe-area-margin"]';
    final margins = visible.querySelectorAll(margin);
    expect(margins.length, 2);
    expect(margins.first.attributes['style'], contains('height: 3.6875rem'));
    expect(margins.last.attributes['style'], contains('height: 2.125rem'));
    expect(hidden.querySelector(margin), isNull);
    expect(missing.querySelector(margin), isNull);
    expect(hidden.querySelector(safe), isNull);
    expect(missing.querySelector(safe), isNull);
    expect(
      missing.querySelector(content)!.attributes['style'],
      contains('width: 53.25rem'),
    );
  });

  testServer(
    'Duo split right uses its native origin and independent window mask',
    (tester) async {
      final model = MockupProfiles.iphoneDuo;
      final condition = model.captures
          .singleWhere((entry) => entry.id == 'duo-reference-open-split-right')
          .condition;
      tester.pumpComponent(
        CoUIWeb(
          theme: .coui,
          child: Mockup.foldable(
            profile: MockupProfileSelection(model: model, condition: condition),
            foldAngle: 180,
            contentFit: .safeArea,
            showSafeArea: true,
            child: const div([], id: 'target'),
          ),
        ),
      );
      final document = (await tester.request('/')).document!;
      final window = document.querySelector(
        '[data-mockup-display="inner"] [data-mockup-layer="window"]',
      )!;
      final content = window.querySelector('[data-mockup-layer="content"]')!;
      expect(content.querySelector('#target'), isNotNull);
      expect(window.attributes['style'], contains('left: 30.125rem'));
      expect(
        window.attributes['style'],
        contains('border-radius: 1.875rem 3.4375rem 3.4375rem 1.875rem'),
      );
      expect(content.attributes['style'], contains('left: 0.0rem'));
      expect(content.attributes['style'], contains('width: 24.0625rem'));
      final fill = window.querySelector('[data-mockup-layer="safe-area"]')!;
      expect(fill.attributes['style'], contains('left: 0.0rem'));
      expect(fill.attributes['style'], contains('width: 24.0625rem'));
    },
  );

  testServer('each bent Duo face paints over a continuous tinted chassis', (
    tester,
  ) async {
    final model = MockupProfiles.iphoneDuo;
    tester.pumpComponent(
      CoUIWeb(
        theme: .coui,
        child: Mockup.foldable(
          id: 'duo',
          foldAngle: 135,
          profile: MockupProfileSelection(
            model: model,
            condition: model.defaultCondition,
          ),
          frameColor: CoreColor.primary,
          child: const div([]),
        ),
      ),
    );
    final root = (await tester.request('/')).document!.querySelector('#duo')!;
    final shells = root.querySelectorAll('svg[data-mockup-layer="chassis"]');
    expect(shells, hasLength(2));
    expect(
      root.querySelectorAll('[data-mockup-hardware="rear-camera"]'),
      hasLength(1),
    );
    expect(
      root.querySelectorAll('[data-mockup-hardware="side-button"]'),
      hasLength(2),
    );
    expect(
      shells.first.children.reversed
          .take(2)
          .map((e) => e.attributes['data-mockup-hardware']),
      everyElement('side-button'),
    );
    for (final shell in shells) {
      expect(shell.attributes['aria-hidden'], 'true');
      expect(shell.attributes['style'], contains('pointer-events: none'));
      expect(shell.attributes['style'], contains('overflow: visible'));
      expect(
        shell.previousElementSibling!.previousElementSibling!
            .querySelector('polygon')!
            .attributes['fill'],
        'rgb(var(--coui-primary))',
      );
      final strips = shell.querySelectorAll('polygon[fill^="url("]');
      expect(strips, isNotEmpty);
      for (final strip in strips) {
        final id = strip.attributes['fill']!.substring(
          5,
          strip.attributes['fill']!.length - 1,
        );
        final gradient = shell.querySelector('[id="$id"]')!;
        expect(gradient.attributes['gradientUnits'], 'userSpaceOnUse');
        expect(gradient.querySelectorAll('stop'), hasLength(4));
      }
      expect(shell.querySelectorAll('polygon[fill-opacity]'), isEmpty);
      expect(shell.previousElementSibling!.attributes['inert'], '');
    }
  });

  testServer('token, fixed and cleared frame paint on every mode', (
    tester,
  ) async {
    const content = div([]);
    const token = CoreColor.tertiary;
    const fixed = CoreColor(0xff123456);
    List<Mockup> modes(CoreColor? frame) => [
      Mockup.browser(frameColor: frame),
      Mockup.device(frameColor: frame, child: content),
      Mockup.foldable(frameColor: frame, child: content),
    ];
    final legacy = <Component>[
      const MockupBrowser(),
      const MockupDevice(child: content),
      const MockupFoldable(child: content),
    ];
    tester.pumpComponent(
      CoUIWeb(
        theme: .coui,
        child: div([
          for (final (kind, previews) in [
            ('legacy', legacy),
            ('clear', modes(null)),
            ('token', modes(token)),
            ('fixed', modes(fixed)),
          ])
            for (final (index, preview) in previews.indexed)
              div([preview], id: '$kind-$index'),
        ]),
      ),
    );
    final document = (await tester.request('/')).document!;
    for (var index = 0; index < legacy.length; index++) {
      String markup(String kind) =>
          document.querySelector('#$kind-$index')!.innerHtml;
      expect(markup('clear'), markup('legacy'));
      expect(markup('token'), contains('rgb(var(--coui-tertiary))'));
      expect(markup('fixed'), contains('rgb(18, 52, 86)'));
    }
  });

  for (final angle in [0.0, 144.0, 180.0]) {
    testServer('fold rail and edge use instance paint at $angle degrees', (
      tester,
    ) async {
      tester.pumpComponent(
        CoUIWeb(
          theme: .coui,
          child: Mockup.foldable(
            foldAngle: angle,
            frameColor: const CoreColor(0xff123456),
            child: const div([]),
          ),
        ),
      );
      final body = (await tester.request('/')).document!.body!;
      final faces = body.querySelectorAll(
        'div[style*="background-image: none"]',
      );
      expect(faces.length, greaterThanOrEqualTo(2));
      for (final face in faces) {
        expect(face.attributes['style'], contains('rgb(18, 52, 86)'));
      }
      final chassis = body.querySelectorAll('svg[data-mockup-layer="chassis"]');
      for (final shell in chassis) {
        if (angle == 180) {
          expect(shell.children, isEmpty);
        } else {
          expect(shell.children.first.attributes['fill'], 'rgb(18, 52, 86)');
        }
      }
    });
  }

  test('legacy code and browser copies keep input and can clear overrides', () {
    const frame = CoreColor.primary;
    final legacy = MockupCode.fromList(const [
      CoreCodeLine(text: 'a', prefix: '>'),
    ]);
    expect(legacy, isNot(isA<Mockup>()));
    expect(legacy.copyWith().lines.single.prefix, '>');
    const browser = MockupBrowser(frameColor: frame);
    expect(browser.copyWith().frameColor, frame);
    final cleared = browser.copyWith(
      addressBar: () => null,
      frameColor: () => null,
    );
    expect(cleared.frameColor, isNull);
    expect(cleared.addressBar, isNull);
  });
}

class _FoldBounds extends StatelessComponent {
  const _FoldBounds();
  @override
  Component build(BuildContext context) {
    final folds = FoldScope.of(context).folds;
    return div(
      const [],
      attributes: {
        if (folds.isNotEmpty) ...{
          'data-fold-width': '${folds.first.bounds.width}',
          'data-fold-height': '${folds.first.bounds.height}',
        },
      },
    );
  }
}
