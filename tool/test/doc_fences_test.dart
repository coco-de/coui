// A `dart` fence in the documentation names kit classes in prose that nothing
// compiles. So does a `<Code language="dart">` block, which is how the pages
// of the documentation site write most of their code. The last group checks
// the fences and blocks of this repository; the groups before it pin what
// that check rests on: which text is a fence or a block and for which side of
// the kit, which words of it are names, what each side offers, and how the
// allowed names are read. A name the scan passes by is a name that is never
// checked, and nothing else would notice.
//
// Runs from the repo root (`melos run test:tool`), like the tool itself.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';

import '../doc_fences.dart';
import '../public_api.dart';

DartFence _fence(String code, {int line = 1}) =>
    DartFence(path: 'page.md', line: line, side: FenceSide.either, code: code);

List<String> _uses(String code) => [
  for (final use in namesOf(_fence(code)).uses) use.name,
];

Set<String> _declared(String code) => namesOf(_fence(code)).declared;

/// The problems of [report], each up to where it names its fence.
List<String> _heads(FenceReport report) => [
  for (final problem in report.problems) problem.split(' (dart fence').first,
];

/// The fences of [markdown], as `side line code`.
List<String> _fences(String markdown, {FenceSide side = FenceSide.either}) => [
  for (final fence in dartFencesOf(markdown, path: 'page.md', side: side))
    '${fence.side.name} ${fence.line} ${fence.code}',
];

/// The fences and `<Code>` blocks of [markdown], as `form side line code`.
List<String> _blocks(String markdown) => [
  for (final fence in dartFencesOf(markdown, path: 'page.md'))
    '${fence.form.name} ${fence.side.name} ${fence.line} ${fence.code}',
];

const String _kAllowed = '''
== Dart SDK (either)
# Core types.
String

== Flutter (flutter)
# The Flutter SDK.
Widget

== Jaspr (web)
# Jaspr.
Component
''';

const String _kBasePage = '''
<Tabs>
  <TabItem label="Flutter" value="flutter">

```dart
Widget build(String label) => Button(color: CoreColor.red);
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
Component build(String label) => Button(color: CoreColor.red);
```

  </TabItem>
</Tabs>
''';

/// A throwaway repository laid out like this one: snapshots of a small kit,
/// the allowed names, one page that needs every allowed name, and a skills
/// directory with no skill in it.
final class _Fixture {
  _Fixture() : root = Directory.systemTemp.createTempSync('doc_fences_test_') {
    addTearDown(() => root.deleteSync(recursive: true));
    snapshot('coui_core/coui_core', 'CoreColor\n');
    snapshot(
      'coui_flutter/coui_flutter',
      'Button\nSheet\n'
          'package:coui_core/coui_core.dart\n'
          'package:file_drop/file_drop.dart show XFile\n'
          'package:flutter/widgets.dart hide Banner\n',
    );
    snapshot('coui_flutter/coui_flutter_extension', 'WidgetExtension\n');
    snapshot(
      'coui_web/coui_web',
      'Button\nDialog\npackage:coui_core/coui_core.dart\n',
    );
    for (final name in const ['coui_core', 'coui_flutter', 'coui_web']) {
      write('packages/$name/pubspec.yaml', 'name: $name\nversion: 1.0.0\n');
    }
    write(kAllowedNamesPath, _kAllowed);
    page('base', _kBasePage);
    Directory('${root.path}/$kSkillsDirectory').createSync(recursive: true);
    Directory(
      '${root.path}/$kMcpExamplesDirectory',
    ).createSync(recursive: true);
    Directory('${root.path}/$kMcpGuidesDirectory').createSync(recursive: true);
  }

  final Directory root;

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  void snapshot(String stem, String content) =>
      write('$kSnapshotDirectory/$stem.txt', content);

  void page(String name, String markdown) =>
      write('$kContentDirectory/$name.md', markdown);

  /// A page that is one fence outside the tabs.
  void fence(String name, String code) => page(name, '```dart\n$code\n```\n');

  /// A file of an agent skill, at [path] below the skills directory.
  void skill(String path, String markdown) =>
      write('$kSkillsDirectory/$path', markdown);

  /// An example of the MCP server, at [path] below the examples directory.
  void mcpExample(String path, String markdown) =>
      write('$kMcpExamplesDirectory/$path', markdown);

  /// A guide of the MCP server, at [path] below the guides directory.
  void mcpGuide(String path, String markdown) =>
      write('$kMcpGuidesDirectory/$path', markdown);

  FenceReport check() => checkDocFences(root: root.path);

  ({int code, String out, String err}) run([List<String> args = const []]) {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = runDocFences(args, out: out, err: err, root: root.path);

    return (code: code, out: out.toString(), err: err.toString());
  }
}

void main() {
  group('dartFencesOf finds the dart fences of a page', () {
    test('with the line of the opening fence and the code between', () {
      const markdown = '''
# Title

```dart
Button();
Sheet();
```

Text.

```dart
Dialog();
```
''';

      expect(_fences(markdown), [
        'either 3 Button();\nSheet();',
        'either 10 Dialog();',
      ]);
    });

    test('and leaves out a fence of another language, or of none', () {
      const markdown = '''
```text
NotDart()
```

```
NoLanguage()
```

```dartx
NotQuiteDart()
```

```bash
dart run tool/doc_fences.dart
```
''';

      expect(_fences(markdown), isEmpty);
    });

    test('whatever follows the language, and however it is indented', () {
      const markdown = '''
```dart title="a.dart"
One();
```

  ```dart
  Two();
  ```

~~~dart
Three();
~~~
''';

      expect(_fences(markdown), [
        'either 1 One();',
        'either 5   Two();',
        'either 9 Three();',
      ]);
    });

    test('a fence closes on a fence at least as long as its own', () {
      const markdown = '''
````dart
Outer();
```
StillOuter();
````

```dart
Next();
```
''';

      expect(_fences(markdown), [
        'either 1 Outer();\n```\nStillOuter();',
        'either 7 Next();',
      ]);
    });

    test("an opening fence inside another fence is that fence's text", () {
      const markdown = '''
```text
```dart
NotCode();
```

```dart
Code();
```
''';

      expect(_fences(markdown), ['either 6 Code();']);
    });

    test('a fence inside a tab is written for the side of that tab', () {
      const markdown = '''
```dart
Before();
```

<Tabs>
  <TabItem label="Flutter" value="flutter">

```dart
InFlutter();
```

  </TabItem>
  <TabItem label="Web" value="web">

```dart
InWeb();
```

```dart
StillInWeb();
```

  </TabItem>
</Tabs>

```dart
After();
```
''';

      expect(_fences(markdown), [
        'either 1 Before();',
        'flutter 8 InFlutter();',
        'web 15 InWeb();',
        'web 19 StillInWeb();',
        'either 26 After();',
      ]);
    });

    test('a tab of any other value is written for no side', () {
      const markdown = '''
<TabItem label="pubspec" value="yaml">

```dart
InOtherTab();
```

</TabItem>
<TabItem value="web" label="Web">

```dart
InWeb();
```

</TabItem>
''';

      expect(_fences(markdown), ['either 3 InOtherTab();', 'web 10 InWeb();']);
    });

    test('a tab tag inside a fence opens no tab', () {
      const markdown = '''
```text
<TabItem label="Web" value="web">
```

```dart
Outside();
```
''';

      expect(_fences(markdown), ['either 5 Outside();']);
    });

    test('outside the tabs a fence takes the side of its file', () {
      const markdown = '''
```dart
Outside();
```

<TabItem label="Web" value="web">

```dart
InWeb();
```

</TabItem>

```dart
OutsideAgain();
```
''';

      expect(_fences(markdown, side: FenceSide.flutter), [
        'flutter 1 Outside();',
        'web 7 InWeb();',
        'flutter 13 OutsideAgain();',
      ]);
    });

    test('with CRLF line endings', () {
      expect(_fences('```dart\r\nOne();\r\nTwo();\r\n```\r\n'), [
        'either 1 One();\nTwo();',
      ]);
    });

    // A file that shows both platforms outside the documentation site has no
    // tabs. It says which platform a fence is for with a heading.
    group('under a heading that states a side', () {
      const sides = {'Flutter': FenceSide.flutter, 'Jaspr': FenceSide.web};

      List<String> under(
        String markdown, {
        FenceSide side = FenceSide.either,
      }) => [
        for (final fence in dartFencesOf(
          markdown,
          path: 'guide.md',
          side: side,
          headingSides: sides,
        ))
          '${fence.side.name} ${fence.line} ${fence.code}',
      ];

      test('is of that side, until a heading of the same level', () {
        const markdown = '''
```dart
Before();
```

### Flutter

```dart
One();
```

Text.

```dart
Two();
```

### Jaspr

```dart
Three();
```

### Notes

```dart
Four();
```
''';

        expect(under(markdown), [
          'either 1 Before();',
          'flutter 7 One();',
          'flutter 13 Two();',
          'web 19 Three();',
          'either 25 Four();',
        ]);
      });

      test('through a deeper heading, and not past a higher one', () {
        const markdown = '''
## Flutter

#### Details

```dart
Deeper();
```

# Other

```dart
Higher();
```
''';

        expect(under(markdown, side: FenceSide.web), [
          'flutter 5 Deeper();',
          'web 11 Higher();',
        ]);
      });

      test('a deeper heading that states a side takes over, then ends', () {
        const markdown = '''
## Flutter

### Jaspr

```dart
Inner();
```

### Other

```dart
AfterInner();
```

## Next

```dart
Outside();
```
''';

        // The inner section ends at `### Other`. What it replaced is not
        // restored: a fence there states no side.
        expect(under(markdown), [
          'web 5 Inner();',
          'either 11 AfterInner();',
          'either 17 Outside();',
        ]);
      });

      test('reads the text of the heading exactly', () {
        const markdown = '''
### Flutter ###

```dart
Closed();
```

### Flutter and Jaspr

```dart
Both();
```

###Jaspr

```dart
NoSpace();
```

### jaspr

```dart
LowerCase();
```
''';

        expect(under(markdown), [
          'flutter 3 Closed();',
          'either 9 Both();',
          'either 15 NoSpace();',
          'either 21 LowerCase();',
        ]);
      });

      test('does not read a heading inside a fence', () {
        const markdown = '''
### Flutter

```bash
# Jaspr
dart pub add coui_web
```

```dart
StillFlutter();
```

```text
## Other
```

```dart
AndStill();
```
''';

        expect(under(markdown), [
          'flutter 8 StillFlutter();',
          'flutter 16 AndStill();',
        ]);
      });

      test('a tab inside the section states the side of its fences', () {
        const markdown = '''
### Flutter

<TabItem value="web">

```dart
InTab();
```

</TabItem>

```dart
AfterTab();
```
''';

        expect(under(markdown), ['web 5 InTab();', 'flutter 11 AfterTab();']);
      });

      test('a <Code> block is read the same way', () {
        const markdown = '''
### Jaspr

<Code language="dart">
Tagged();
</Code>
''';

        final fences = dartFencesOf(
          markdown,
          path: 'guide.md',
          headingSides: sides,
        );

        expect(fences.single.side, FenceSide.web);
        expect(fences.single.form, FenceForm.codeTag);
      });

      test('no heading states a side unless the caller names them', () {
        expect(_fences('### Flutter\n\n```dart\nOne();\n```\n'), [
          'either 3 One();',
        ]);
      });
    });

    test('and fails on a fence that never closes', () {
      expect(
        () => dartFencesOf('Text.\n\n```dart\nOpen();\n', path: 'page.md'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            'page.md:3: this code fence never closes.',
          ),
        ),
      );
    });
  });

  // The pages write most of their code with the `<Code>` component of the
  // documentation site. The site reads such a block by two lines, the opening
  // tag and the closing tag, each alone on its line.
  group('dartFencesOf also reads the <Code> blocks of a page', () {
    test('with the line of the opening tag and the code between', () {
      const markdown = '''
# Title

<Code language="dart" title="main.dart">
final items = List<Entry>.of(source);

Button();
</Code>

Text.

   <Code title="t" language="dart">
Sheet();
   </Code>
''';

      expect(_blocks(markdown), [
        'codeTag either 3 final items = List<Entry>.of(source);\n\nButton();',
        'codeTag either 11 Sheet();',
      ]);
    });

    test('and leaves out a block of another language, or of none', () {
      const markdown = '''
<Code language="text">
NotDart()
</Code>

<Code>
NoLanguage()
</Code>

<Code language="dartx">
NotQuiteDart()
</Code>

<Code title="dart">
OnlyATitle()
</Code>

<Code title='language="dart"' language="text">
TheTitleIsNotTheLanguage()
</Code>
''';

      expect(_blocks(markdown), isEmpty);
    });

    test('however the language is written', () {
      const markdown = '''
<Code language='dart'>
One();
</Code>

<Code language=dart>
Two();
</Code>

<Code title="x" Language = "Dart" >
Three();
</Code>

<Code title='language="text"' language="dart">
Four();
</Code>
''';

      expect(_blocks(markdown), [
        'codeTag either 1 One();',
        'codeTag either 5 Two();',
        'codeTag either 9 Three();',
        'codeTag either 13 Four();',
      ]);
    });

    test('a block inside a tab is written for the side of that tab', () {
      const markdown = '''
<Tabs>
  <TabItem label="Flutter" value="flutter">

<Code language="dart">
InFlutter();
</Code>

  </TabItem>
  <TabItem label="Web" value="web">

<Code language="dart">
InWeb();
<TabItem label="Flutter" value="flutter">
</Code>

```dart
StillInWeb();
```

  </TabItem>
</Tabs>

<Code language="dart">
After();
</Code>
''';

      expect(_blocks(markdown), [
        'codeTag flutter 4 InFlutter();',
        'codeTag web 11 InWeb();\n<TabItem label="Flutter" value="flutter">',
        'fence web 16 StillInWeb();',
        'codeTag either 23 After();',
      ]);
    });

    test('a block and a fence do not open inside each other', () {
      const markdown = '''
```text
<Code language="dart">
NotCode();
</Code>
```

<Code language="dart">
```dart
Code();
```
</Code>
''';

      expect(_blocks(markdown), ['codeTag either 7 ```dart\nCode();\n```']);
    });

    test('and fails on a block that never closes', () {
      const message =
          'page.md:3: this <Code> block never closes. Close it with a '
          '</Code> line of its own.';

      for (final markdown in const [
        'Text.\n\n<Code language="dart">\nOpen();\n',
        'Text.\n\n<Code language="dart">\nOpen();</Code>\n',
        'Text.\n\n<Code language="text">\nOpen\n',
      ]) {
        expect(
          () => dartFencesOf(markdown, path: 'page.md'),
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              message,
            ),
          ),
          reason: markdown,
        );
      }
    });

    // The site reads none of these as a block of code, and this scan cannot
    // tell where their code ends. Passing them by would leave the code
    // unchecked.
    test('and on a dart tag that opens no block', () {
      const message =
          'page.md:2: this <Code language="dart"> tag does not open a block, '
          'so its code would not be read. Put the tag on a line of its own, '
          'indented by at most three spaces.';

      for (final line in const [
        '<Code language="dart">Inline();</Code>',
        '    <Code language="dart">',
        'Text <Code language="dart">',
        '<Code title="a > b" language=\'dart\'>',
        '<Code LANGUAGE="Dart"> text',
      ]) {
        expect(
          () => dartFencesOf('Text.\n$line\nCode();\n</Code>\n', path: 'p.md'),
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              message.replaceFirst('page.md', 'p.md'),
            ),
          ),
          reason: line,
        );
      }
    });

    test('a tag of another language that opens no block is left alone', () {
      const markdown = '''
Run <Code language="bash">dart test</Code> first, then `<Code>`.

<code language="dart">html</code>

```dart
Button();
```
''';

      expect(_blocks(markdown), ['fence either 5 Button();']);
    });

    test('and so is a dart tag that is the text of a code span', () {
      const markdown = '''
Write `<Code language="dart">` on a line of its own, or ``<Code language="dart">``.

<Code language="dart">
Button();
</Code>
''';

      expect(_blocks(markdown), ['codeTag either 3 Button();']);
      expect(
        () => dartFencesOf(
          'A span `ends` here <Code language="dart"> and `starts` again.\n',
          path: 'page.md',
        ),
        throwsFormatException,
      );
    });
  });

  group('namesOf reads the capitalised names of the code', () {
    test('as a type, a constructor, a static access and a type argument', () {
      const code = '''
final Label label = Button.primary(child: const Icon(Glyphs.add));
final items = <Entry>[for (final Row row in rows) Entry.of<Key>(row)];
if (value is Shape && other as Size != null) {}
@Deprecated('x')
void f() {}
''';

      expect(_uses(code), [
        'Label',
        'Button',
        'Icon',
        'Glyphs',
        'Entry',
        'Row',
        'Entry',
        'Key',
        'Shape',
        'Size',
        'Deprecated',
      ]);
    });

    test('and not a lower-case word or a keyword', () {
      expect(_uses('final value = compute(input, other: true);'), isEmpty);
    });

    test('a word after a dot is a member, across lines and comments', () {
      const code = '''
a.Member;
a?.NullAware;
a..Cascade;
a?..NullAwareCascade;
prefix.Type();
a
    .NextLine;
a. /* note */ AfterComment;
(x ? .Shorthand : y);
''';

      expect(_uses(code), isEmpty);
    });

    test('a word after a spread is an expression of its own', () {
      expect(_uses('[...Defaults.all, ...?Extra.maybe, ... Spaced.out]'), [
        'Defaults',
        'Extra',
        'Spaced',
      ]);
    });

    test('a number is not a name, and a word after its dot is a member', () {
      expect(_uses('f(1.5, 0xFF, 1e3, 1.5E3, 2.Clamp, Limit.max)'), ['Limit']);
    });

    test('comments are skipped', () {
      const code = '''
// InLine()
/// InDoc [Reference]
/* InBlock() /* Nested() */ StillInBlock() */
Code(); // Trailing()
''';

      expect(_uses(code), ['Code']);
    });

    test('the text of a string is skipped', () {
      const code = r'''
f('InSingle()', "InDouble()", 'it\'s Escaped()', "a \" Quote()");
f(r'InRaw()\', r"InRawDouble()", 'Adjacent' 'Strings');
After();
''';

      expect(_uses(code), ['After']);
    });

    test('and so is the text of a multi-line string', () {
      const code = r"""
final a = '''
InMultiLine()
it's 'still' ''inside
''';
final b = r'''
InRawMultiLine() \''';
After();
""";

      expect(_uses(code), ['After']);
    });

    test('the code of an interpolation is read', () {
      const code = r'''
f('gap-${Space.scale.space8} ${items.map((Item i) => '${i.name}-${Kind.of(i)}')}');
f("$lower $Upper ${Outer.of({'key': Inner.value})}");
f(r'${NotRead.raw}');
f('$$Doubled $Ends$');
''';

      expect(_uses(code), [
        'Space',
        'Item',
        'Kind',
        'Upper',
        'Outer',
        'Inner',
        'Doubled',
        'Ends',
      ]);
    });

    test('a name of one letter is a type parameter', () {
      expect(
        _uses('abstract class Contract<W> { T pick<T, K>(Map<K, T> m); }'),
        ['Map'],
      );
    });

    test('with the line of the file each name is on', () {
      const code = '''
First();
/* a
   comment */ Second();
final s = \'\'\'
text
\'\'\'; Third();

Fourth(
  Fifth(),
);
''';

      expect(
        [
          for (final use in namesOf(_fence(code, line: 10)).uses)
            '${use.name}@${use.line}',
        ],
        ['First@11', 'Second@13', 'Third@16', 'Fourth@18', 'Fifth@19'],
      );
    });

    test('a declaration is a declared name, not a use', () {
      const code = '''
class Plain extends Base with Mixed implements Shape {}
abstract interface class Contract {}
mixin Helper on Base {}
mixin class Both {}
enum Kind { a, b }
typedef Callback = void Function(Kind kind);
typedef Pair<A, B> = (A, B);
extension Named on Plain {}
extension type Meters(int value) {}
extension type const Seconds(int value) {}
''';
      final names = namesOf(_fence(code));

      expect(names.declared, {
        'Plain',
        'Contract',
        'Helper',
        'Both',
        'Kind',
        'Callback',
        'Pair',
        'Named',
        'Meters',
        'Seconds',
      });
      expect(
        [for (final use in names.uses) use.name],
        [
          'Base',
          'Mixed',
          'Shape',
          'Base',
          'Function',
          'Kind',
          'Plain',
        ],
      );
    });

    test('an unnamed extension and a constructor declare nothing', () {
      const code = '''
extension on Target {}
class Owner { const Owner(this.type); final Kind type; Owner copy() => this; }
final type = Value();
''';

      expect(_declared(code), {'Owner'});
      expect(_uses(code), ['Target', 'Owner', 'Kind', 'Owner', 'Value']);
    });

    test('a string of one line that never closes ends with its line', () {
      const code = '''
f('never closed, NotRead()
Read();
''';
      final names = namesOf(_fence(code));

      expect([for (final use in names.uses) use.name], ['Read']);
      expect(names.unclosed, isEmpty);
    });

    test('what is opened and never closed is reported with its line', () {
      expect(namesOf(_fence('Read();\n/* open\nNotRead();')).unclosed, [
        (what: 'a block comment', line: 3),
      ]);
      expect(namesOf(_fence("Read();\n\nf('''open\nNotRead();")).unclosed, [
        (what: 'a multi-line string', line: 4),
      ]);
      expect(
        namesOf(
          _fence(
            r"f('${Read.value');"
            '\nAlsoRead();',
          ),
        ).unclosed,
        [(what: 'an interpolation', line: 2)],
      );
    });
  });

  group('KitNames reads what each side offers from the snapshots', () {
    test('its own names, and the names of a kit library it re-exports', () {
      final kit = KitNames.read(root: _Fixture().root.path);

      expect(kit.of(FenceSide.flutter), {
        'Button',
        'Sheet',
        'CoreColor',
        'XFile',
        'WidgetExtension',
      });
      expect(kit.of(FenceSide.web), {'Button', 'Dialog', 'CoreColor'});
    });

    test('a shown name counts, and a hidden or unlisted one does not', () {
      final kit = KitNames.read(root: _Fixture().root.path);

      expect(kit.of(FenceSide.flutter), contains('XFile'));
      expect(kit.of(FenceSide.flutter), isNot(contains('Banner')));
      expect(kit.of(FenceSide.web), isNot(contains('XFile')));
    });

    test('a fence of either side can take the names of both', () {
      final kit = KitNames.read(root: _Fixture().root.path);

      expect(
        kit.of(FenceSide.either),
        kit.of(FenceSide.flutter).union(kit.of(FenceSide.web)),
      );
      expect(kit.othersWith('Dialog', FenceSide.flutter), [FenceSide.web]);
      expect(kit.othersWith('Sheet', FenceSide.web), [FenceSide.flutter]);
      expect(kit.othersWith('Button', FenceSide.web), [FenceSide.flutter]);
      expect(kit.othersWith('Unknown', FenceSide.web), isEmpty);
    });

    test('a name under an export condition counts', () {
      final fixture = _Fixture()
        ..snapshot(
          'coui_web/coui_web',
          'Button\n'
              'Storage [only if dart.library.js_interop]\n'
              'package:web/web.dart show Element [not if dart.library.io]\n'
              'package:coui_core/coui_core.dart [only if dart.library.io]\n',
        );

      expect(KitNames.read(root: fixture.root.path).of(FenceSide.web), {
        'Button',
        'Storage',
        'Element',
        'CoreColor',
      });
    });

    test('kit libraries that re-export each other are read once', () {
      final fixture = _Fixture()
        ..snapshot(
          'coui_core/coui_core',
          'CoreColor\npackage:coui_web/coui_web.dart\n',
        );
      final kit = KitNames.read(root: fixture.root.path);

      expect(kit.of(FenceSide.web), {'Button', 'Dialog', 'CoreColor'});
      expect(kit.of(FenceSide.flutter), containsAll(['Sheet', 'Dialog']));
    });

    test('it lists the snapshots it read', () {
      expect(KitNames.read(root: _Fixture().root.path).snapshots, {
        '$kSnapshotDirectory/coui_core/coui_core.txt',
        '$kSnapshotDirectory/coui_flutter/coui_flutter.txt',
        '$kSnapshotDirectory/coui_flutter/coui_flutter_extension.txt',
        '$kSnapshotDirectory/coui_web/coui_web.txt',
      });
    });

    test('and fails when a library of a side has no snapshot', () {
      final fixture = _Fixture();
      File(
        '${fixture.root.path}/$kSnapshotDirectory/coui_web/coui_web.txt',
      ).deleteSync();

      expect(
        () => KitNames.read(root: fixture.root.path),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            allOf(
              startsWith('$kSnapshotDirectory/coui_web/coui_web.txt: '),
              contains('package:coui_web/coui_web.dart'),
              contains(kUpdateCommand),
            ),
          ),
        ),
      );
    });

    test('and fails on an entry it cannot read', () {
      for (final entry in const [
        'Two Words',
        'package:a/a.dart as prefix',
        'package:a/a.dart show',
        'package:a/a.dart show A B',
      ]) {
        final fixture = _Fixture()
          ..snapshot('coui_web/coui_web', 'Button\n$entry\n');

        expect(
          () => KitNames.read(root: fixture.root.path),
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              '$kSnapshotDirectory/coui_web/coui_web.txt: '
                  'cannot read the entry "$entry".',
            ),
          ),
          reason: entry,
        );
      }
    });
  });

  group('AllowedNames.parse reads the groups', () {
    test('with the side, the reason and the names of each', () {
      final allowed = AllowedNames.parse('''
# A header comment.

== Dart SDK (either)
# Types of the core
# libraries.

DateTime
# A comment between names is not a reason.
String

== Flutter (flutter)
# The Flutter SDK.
Widget
== Jaspr (web)
# Jaspr.
Component
''');

      expect(
        [
          for (final group in allowed.groups)
            [
              group.title,
              group.side.name,
              group.reason,
              group.names.keys.join(','),
            ].join('|'),
        ],
        [
          'Dart SDK|either|Types of the core libraries.|DateTime,String',
          'Flutter|flutter|The Flutter SDK.|Widget',
          'Jaspr|web|Jaspr.|Component',
        ],
      );
      expect(allowed.groups.first.line, 3);
      expect(allowed.groups.first.names, {'DateTime': 7, 'String': 9});
    });

    test('a group applies to its own side and outside the tabs', () {
      final allowed = AllowedNames.parse(_kAllowed);
      List<String> titles(String name, FenceSide side) => [
        for (final group in allowed.groupsFor(name, side)) group.title,
      ];

      expect(titles('Widget', FenceSide.flutter), ['Flutter']);
      expect(titles('Widget', FenceSide.either), ['Flutter']);
      expect(titles('Widget', FenceSide.web), isEmpty);
      expect(titles('String', FenceSide.web), ['Dart SDK']);
      expect(titles('String', FenceSide.flutter), ['Dart SDK']);
      expect(titles('Unknown', FenceSide.either), isEmpty);
    });

    test('one name may be in a group of each side', () {
      final allowed = AllowedNames.parse('''
== Flutter (flutter)
# The Flutter SDK.
BuildContext
== Jaspr (web)
# Jaspr.
BuildContext
''');

      expect(
        [
          for (final group in allowed.groupsFor(
            'BuildContext',
            FenceSide.either,
          ))
            group.title,
        ],
        ['Flutter', 'Jaspr'],
      );
    });

    test('and fails with the file and line of what it cannot accept', () {
      const cases = {
        'String\n': 'allowed.txt:1: "String" is outside any group.',
        '== SDK\n# Why.\nString\n':
            'allowed.txt:1: a group starts with `== <title> (<side>)`, '
            'where the side is flutter, web or either.',
        '== SDK (ios)\n# Why.\nString\n':
            'allowed.txt:1: a group starts with `== <title> (<side>)`, '
            'where the side is flutter, web or either.',
        '== SDK (either)\nString\n':
            'allowed.txt:1: the group "SDK" gives no reason. Say in a '
            'comment under its header why a fence may use these names.',
        '== SDK (either)\n#\nString\n':
            'allowed.txt:1: the group "SDK" gives no reason. Say in a '
            'comment under its header why a fence may use these names.',
        '== Empty (either)\n# Why.\n== SDK (either)\n# Why.\nString\n':
            'allowed.txt:1: the group "Empty" lists no name.',
        '== SDK (either)\n# Why.\nString\n\n== Empty (web)\n# Why.\n':
            'allowed.txt:5: the group "Empty" lists no name.',
        '== SDK (either)\n# Why.\nstring\n':
            'allowed.txt:3: "string" is not a capitalised name.',
        '== SDK (either)\n# Why.\nList<String>\n':
            'allowed.txt:3: "List<String>" is not a capitalised name.',
        '== SDK (either)\n# Why.\nString\nList\n':
            'allowed.txt:4: the names of a group are sorted: "List" comes '
            'before "String".',
        '== SDK (either)\n# Why.\nString\nString\n':
            'allowed.txt:4: "String" is listed twice in "SDK".',
        '== SDK (either)\n# Why.\nString\n== Flutter (flutter)\n# Why.\n'
                'String\n':
            'allowed.txt:6: "String" is already listed in "SDK", which '
            'applies to the same fences.',
        '== Flutter (flutter)\n# Why.\nWidget\n== More (flutter)\n# Why.\n'
                'Widget\n':
            'allowed.txt:6: "Widget" is already listed in "Flutter", which '
            'applies to the same fences.',
      };

      for (final MapEntry(key: content, value: message) in cases.entries) {
        expect(
          () => AllowedNames.parse(content, path: 'allowed.txt'),
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              message,
            ),
          ),
          reason: content,
        );
      }
    });
  });

  group('nearestNames', () {
    test('orders by edits with case ignored, then by name', () {
      const names = ['Button', 'Buttons', 'Mutton', 'button', 'Banner', ''];

      expect(nearestNames('Buton', names), ['Button', 'Buttons', 'Mutton']);
      expect(nearestNames('BUTTON', names, count: 1), ['Button']);
      expect(nearestNames('Banner', names, count: 2), ['Banner', 'Button']);
    });

    test('offers only capitalised names', () {
      expect(nearestNames('Gap', const ['gap', 'gaps', 'Map']), ['Map']);
      expect(nearestNames('Gap', const <String>[]), isEmpty);
    });
  });

  group('checkDocFences', () {
    test('passes a tree whose fences name what their side offers', () {
      final report = _Fixture().check();

      expect(report.problems, isEmpty);
      expect(report.sources, ['$kContentDirectory/base.md']);
      expect(report.fences, 2);
      expect(report.codeTags, 0);
      expect(report.names, 8);
      expect(
        report.summary,
        '2 dart fences and 0 <Code> blocks in 1 files, 8 names checked',
      );
    });

    test('reports a name with its line, its fence and the nearest names', () {
      final fixture = _Fixture()
        ..page('guide/intro', '''
# Intro

Text.

```dart
final a = Button();
final b = Buton();
```
''');

      const message =
          '$kContentDirectory/guide/intro.md:7: the kit exports no Buton '
          '(dart fence at line 5). Nearest names: Button, Dialog, Sheet.';

      expect(fixture.check().problems, [message]);
    });

    test('reads a <Code> block like a fence, and names it as one', () {
      final fixture = _Fixture()
        ..page('tagged', '''
<TabItem label="Web" value="web">

<Code language="dart" title="app.dart">
final a = Dialog();

final b = Sheet();
</Code>

</TabItem>

<Code language="dart">
Button();
/* never closed
Unknown();
</Code>
''');

      const inWebTab =
          '$kContentDirectory/tagged.md:6: the kit exports no Sheet on the '
          'Web side (<Code> block at line 3, written for Web). '
          'The Flutter side has it. Nearest names: Button, Dialog, CoreColor.';
      const unclosed =
          '$kContentDirectory/tagged.md:13: a block comment never closes, so '
          'the rest of the <Code> block at line 11 was not read.';
      final report = fixture.check();

      expect(report.problems, [inWebTab, unclosed]);
      expect(report.fences, 2);
      expect(report.codeTags, 2);
      expect(
        report.summary,
        '2 dart fences and 2 <Code> blocks in 2 files, 11 names checked',
      );
    });

    test('inside a tab, checks against the side of the tab', () {
      final fixture = _Fixture()
        ..page('sided', '''
<TabItem label="Flutter" value="flutter">

```dart
Sheet(child: Dialog());
```

</TabItem>
<TabItem label="Web" value="web">

```dart
Dialog(child: Sheet());
```

</TabItem>

```dart
Dialog(child: Sheet());
```
''');

      const inFlutterTab =
          '$kContentDirectory/sided.md:4: the kit exports no Dialog on the '
          'Flutter side (dart fence at line 3, written for Flutter). '
          'The Web side has it. Nearest names: Button, XFile, Sheet.';
      const inWebTab =
          '$kContentDirectory/sided.md:11: the kit exports no Sheet on the '
          'Web side (dart fence at line 10, written for Web). '
          'The Flutter side has it. Nearest names: Button, Dialog, CoreColor.';

      expect(fixture.check().problems, [inFlutterTab, inWebTab]);
    });

    test('an allowed name of one side does not pass in the other tab', () {
      final fixture = _Fixture()
        ..page('sided', '''
<TabItem label="Flutter" value="flutter">

```dart
Component build() => Button();
```

</TabItem>
<TabItem label="Web" value="web">

```dart
Widget build() => Button();
```

</TabItem>

```dart
Widget one() => Button();
Component two() => Button();
```
''');

      const sided = '$kContentDirectory/sided.md';

      expect(_heads(fixture.check()), [
        '$sided:4: the kit exports no Component on the Flutter side',
        '$sided:11: the kit exports no Widget on the Web side',
      ]);
    });

    test('a name another fence of the same page declares passes', () {
      final fixture = _Fixture()
        ..page('declares', '''
```dart
Button(validator: const Required());
```

Later on the page:

```dart
class Required extends CoreColor {}
```
''')
        ..fence('other', 'const Required();');

      expect(_heads(fixture.check()), [
        '$kContentDirectory/other.md:2: the kit exports no Required',
      ]);
    });

    test('reads the README of each published package for its side', () {
      final fixture = _Fixture()
        ..write(
          'packages/coui_flutter/README.md',
          '```dart\nWidget a = Sheet();\nfinal b = Dialog();\n```\n',
        )
        ..write(
          'packages/coui_web/README.md',
          '```dart\nComponent a = Dialog();\nfinal b = Sheet();\n```\n',
        )
        ..write(
          'packages/coui_core/README.md',
          '```dart\nCoreColor a;\nfinal b = Sheet(child: Dialog());\n```\n',
        );
      final report = fixture.check();

      expect(report.sources, [
        '$kContentDirectory/base.md',
        'packages/coui_core/README.md',
        'packages/coui_flutter/README.md',
        'packages/coui_web/README.md',
      ]);
      const flutter = 'packages/coui_flutter/README.md';
      const web = 'packages/coui_web/README.md';

      expect(_heads(report), [
        '$flutter:3: the kit exports no Dialog on the Flutter side',
        '$web:3: the kit exports no Sheet on the Web side',
      ]);
    });

    // A package that is not published has a README too. A directory without
    // a pubspec is not a package, and a README outside the source directory
    // of a package is not a description of its code.
    test('reads the README of a package that is not published', () {
      final fixture = _Fixture()
        ..write('packages/coui_lints/pubspec.yaml', 'name: coui_lints\n')
        ..write(
          'packages/coui_lints/README.md',
          '```dart\nfinal a = Sheet(child: Dialog());\nButon();\n```\n',
        )
        ..write(
          'packages/coui_lints/example/README.md',
          '```dart\nNotThePackageReadme();\n```\n',
        )
        ..write('packages/notes/README.md', '```dart\nNotAPackage();\n```\n');
      final report = fixture.check();

      expect(report.sources, [
        '$kContentDirectory/base.md',
        'packages/coui_lints/README.md',
      ]);
      expect(_heads(report), [
        'packages/coui_lints/README.md:3: the kit exports no Buton',
      ]);
    });

    // A README next to the code of a package describes that code, and is
    // written for the side of the package.
    test('reads a README under the source directory of a package', () {
      final fixture = _Fixture()
        ..write(
          'packages/coui_web/lib/src/theme/README.md',
          '```dart\nComponent a = Dialog();\nfinal b = Sheet();\n```\n',
        )
        ..write(
          'packages/coui_web/lib/src/theme/NOTES.md',
          '```dart\nNotAReadme();\n```\n',
        )
        ..write(
          'packages/coui_web/test/README.md',
          '```dart\nNotUnderLib();\n```\n',
        );
      const readme = 'packages/coui_web/lib/src/theme/README.md';
      final report = fixture.check();

      expect(report.sources, ['$kContentDirectory/base.md', readme]);
      expect(_heads(report), [
        '$readme:3: the kit exports no Sheet on the Web side',
      ]);
    });

    test('reads the examples file at the top of a package', () {
      final fixture = _Fixture()
        ..write('packages/coui_mcp/pubspec.yaml', 'name: coui_mcp\n')
        ..write(
          'packages/coui_mcp/EXAMPLES.md',
          '```dart\nfinal a = Sheet(child: Dialog());\nPrimaryButon();\n```\n',
        )
        ..write(
          'packages/coui_mcp/CHANGELOG.md',
          '```dart\nNotRead();\n```\n',
        )
        ..write(
          'packages/coui_mcp/data/EXAMPLES.md',
          '```dart\nNotAtTheTop();\n```\n',
        );
      final report = fixture.check();

      expect(report.sources, [
        '$kContentDirectory/base.md',
        'packages/coui_mcp/EXAMPLES.md',
      ]);
      expect(_heads(report), [
        'packages/coui_mcp/EXAMPLES.md:3: the kit exports no PrimaryButon',
      ]);
    });

    test('packageDocsOf lists what is read of a package, sorted', () {
      final fixture = _Fixture()
        ..write('packages/coui_web/README.md', 'Text.\n')
        ..write('packages/coui_web/EXAMPLES.md', 'Text.\n')
        ..write('packages/coui_web/lib/README.md', 'Text.\n')
        ..write('packages/coui_web/lib/src/a/README.md', 'Text.\n')
        ..write('packages/coui_web/lib/src/a/readme.md', 'Text.\n')
        ..write('packages/coui_web/docs/README.md', 'Text.\n');

      expect(packageDocsOf(fixture.root.path, 'packages/coui_web'), [
        'packages/coui_web/EXAMPLES.md',
        'packages/coui_web/README.md',
        'packages/coui_web/lib/README.md',
        'packages/coui_web/lib/src/a/README.md',
      ]);
      expect(packageDocsOf(fixture.root.path, 'packages/coui_core'), isEmpty);
    });

    test('reads the README files at the top, for either side', () {
      final fixture = _Fixture()
        ..write(
          'README.md',
          '```dart\nSheet(child: Dialog());\nButon();\n```\n',
        )
        ..write('README.ko-kr.md', '```dart\nSheeet();\n```\n')
        ..write('CHANGELOG.md', '```dart\nRemovedLongAgo();\n```\n')
        ..write('README_draft.md', '```dart\nNotARelease();\n```\n');
      final report = fixture.check();

      expect(report.sources, [
        '$kContentDirectory/base.md',
        'README.ko-kr.md',
        'README.md',
      ]);
      expect(_heads(report), [
        'README.ko-kr.md:2: the kit exports no Sheeet',
        'README.md:3: the kit exports no Buton',
      ]);
    });

    // A skill is written for one platform, and says so with its name. Its
    // reference files are read too, and a file that is not Markdown is not.
    test(
      'reads an agent skill for the side of the package it is named for',
      () {
        final fixture = _Fixture()
          ..skill(
            'coui-flutter/SKILL.md',
            '```dart\nWidget a = Sheet();\nfinal b = Dialog();\n```\n',
          )
          ..skill(
            'coui-web/references/dialog.md',
            '```dart\nComponent a = Dialog();\nfinal b = Sheet();\n```\n',
          )
          ..skill(
            'coui-core/SKILL.md',
            '```dart\nCoreColor a;\nfinal b = Sheet(child: Dialog());\n```\n',
          )
          ..skill('coui-web/notes.txt', '```dart\nNotMarkdown();\n```\n');
        final report = fixture.check();

        const flutter = '$kSkillsDirectory/coui-flutter/SKILL.md';
        const web = '$kSkillsDirectory/coui-web/references/dialog.md';
        const inFlutterSkill =
            '$flutter:3: the kit exports no Dialog on the Flutter side (dart '
            'fence at line 1, written for Flutter). The Web side has it. '
            'Nearest names: Button, XFile, Sheet.';
        const inWebSkill =
            '$web:3: the kit exports no Sheet on the Web side (dart fence at '
            'line 1, written for Web). The Flutter side has it. '
            'Nearest names: Button, Dialog, CoreColor.';

        expect(report.sources, [
          '$kContentDirectory/base.md',
          '$kSkillsDirectory/coui-core/SKILL.md',
          flutter,
          web,
        ]);
        expect(report.problems, [inFlutterSkill, inWebSkill]);
      },
    );

    // The MCP server carries one directory of examples for each platform.
    test('reads an MCP example for the side of the directory it is in', () {
      final fixture = _Fixture()
        ..mcpExample(
          'flutter/sheet.md',
          '```dart\nWidget a = Sheet();\nfinal b = Dialog();\n```\n',
        )
        ..mcpExample(
          'jaspr/dialog.md',
          '```dart\nComponent a = Dialog();\nfinal b = Sheet();\n```\n',
        )
        ..mcpExample('jaspr/notes.txt', '```dart\nNotMarkdown();\n```\n');
      final report = fixture.check();

      const flutter = '$kMcpExamplesDirectory/flutter/sheet.md';
      const web = '$kMcpExamplesDirectory/jaspr/dialog.md';

      expect(report.sources, ['$kContentDirectory/base.md', flutter, web]);
      expect(_heads(report), [
        '$flutter:3: the kit exports no Dialog on the Flutter side',
        '$web:3: the kit exports no Sheet on the Web side',
      ]);
    });

    // A guide of the MCP server shows both platforms in one file, each
    // under a heading that names it.
    test('reads an MCP guide for the side each heading states', () {
      final fixture = _Fixture()
        ..mcpGuide(
          'guide.md',
          '# Guide\n\n'
              '### Flutter\n\n'
              '```dart\nWidget a = Sheet();\nfinal b = Dialog();\n```\n\n'
              '### Jaspr\n\n'
              '```dart\nComponent a = Dialog();\nfinal b = Sheet();\n```\n',
        )
        ..mcpGuide('tables.md', '# Tables\n\n| `Sheet` | `Dialog` |\n')
        ..mcpGuide('notes.txt', '```dart\nNotMarkdown();\n```\n');
      final report = fixture.check();

      const guide = '$kMcpGuidesDirectory/guide.md';

      expect(report.sources, ['$kContentDirectory/base.md', guide]);
      expect(_heads(report), [
        '$guide:7: the kit exports no Dialog on the Flutter side',
        '$guide:14: the kit exports no Sheet on the Web side',
      ]);
    });

    test('the headings of an MCP guide name both sides', () {
      expect(kMcpGuideSides.values.toSet(), {
        FenceSide.flutter,
        FenceSide.web,
      });
    });

    // Read for either side, a Web name in the Flutter part of a guide would
    // pass. So a fence that no heading places fails.
    test('a fence of an MCP guide under no platform heading is an error', () {
      final atTheTop = _Fixture()
        ..mcpGuide('guide.md', '# Guide\n\n```dart\nButton();\n```\n');
      final afterTheSection = _Fixture()
        ..mcpGuide(
          'guide.md',
          '### Flutter\n\n```dart\nButton();\n```\n\n'
              '### Notes\n\n```dart\nButton();\n```\n',
        );

      for (final (fixture, line) in [(atTheTop, 3), (afterTheSection, 9)]) {
        expect(
          fixture.check,
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              '$kMcpGuidesDirectory/guide.md:$line: a dart fence of an MCP '
                  'guide belongs under a heading that names its platform: '
                  'Flutter, Jaspr.',
            ),
          ),
        );
        expect(fixture.run().code, 2);
      }
    });

    test('sideOfMcpExample takes the side from the directory', () {
      FenceSide side(String path) =>
          sideOfMcpExample('$kMcpExamplesDirectory/$path');

      expect(side('flutter/button.md'), FenceSide.flutter);
      expect(side('jaspr/button.md'), FenceSide.web);
      expect(side('jaspr/forms/input.md'), FenceSide.web);
      expect(kMcpExampleSides.values.toSet(), {
        FenceSide.flutter,
        FenceSide.web,
      });
    });

    // Read for either side, a Web name in an example of a new platform
    // directory would pass. So a file the directories do not place fails.
    test('an MCP example outside the platform directories is an error', () {
      final inNewDirectory = _Fixture()
        ..mcpExample('compose/button.md', '```dart\nButton();\n```\n');
      final atTheTop = _Fixture()
        ..mcpExample('button.md', '```dart\nButton();\n```\n');

      for (final (fixture, path) in [
        (inNewDirectory, 'compose/button.md'),
        (atTheTop, 'button.md'),
      ]) {
        expect(
          fixture.check,
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              startsWith('$kMcpExamplesDirectory/$path: an MCP example '),
            ),
          ),
        );
        expect(fixture.run().code, 2);
      }
    });

    test('sideOfSkill takes the side from the name of the skill', () {
      FenceSide side(String path) => sideOfSkill('$kSkillsDirectory/$path');

      expect(side('coui-flutter/SKILL.md'), FenceSide.flutter);
      expect(side('coui-flutter/references/button.md'), FenceSide.flutter);
      expect(side('coui-web/SKILL.md'), FenceSide.web);
      expect(side('coui-core/SKILL.md'), FenceSide.either);
      expect(side('coui-flutter-extras/SKILL.md'), FenceSide.either);
      expect(side('coui_flutter/SKILL.md'), FenceSide.flutter);
      expect(side('README.md'), FenceSide.either);
    });

    test('reports an allowed name that the kit exports', () {
      final fixture = _Fixture()
        ..write(kAllowedNamesPath, '''
== Dart SDK (either)
# Core types.
Dialog
String

== Flutter (flutter)
# The Flutter SDK.
Sheet
Widget

== Jaspr (web)
# Jaspr.
Component
Sheet
''')
        ..page('uses', '''
<TabItem label="Web" value="web">

```dart
Sheet();
```

</TabItem>
''');

      const inEither =
          '$kAllowedNamesPath:3: the kit exports Dialog, so "Dart SDK" must '
          'not list it.';
      const inFlutter =
          '$kAllowedNamesPath:8: the kit exports Sheet on the Flutter side, '
          'so "Flutter" must not list it.';

      expect(fixture.check().problems, [inEither, inFlutter]);
    });

    test('reports an allowed name that no fence needs', () {
      final fixture = _Fixture()
        ..write(kAllowedNamesPath, '''
== Dart SDK (either)
# Core types.
Duration
String

== Flutter (flutter)
# The Flutter SDK.
Component
Widget

== Jaspr (web)
# Jaspr.
Component
''');

      const unused =
          '$kAllowedNamesPath:3: no fence needs Duration from "Dart SDK". '
          'Remove it.';
      const unusedOnThatSide =
          '$kAllowedNamesPath:8: no fence needs Component from "Flutter". '
          'Remove it.';

      expect(fixture.check().problems, [unused, unusedOnThatSide]);
    });

    test('an allowed name is needed only where nothing else has it', () {
      final fixture = _Fixture()
        ..write(
          kAllowedNamesPath,
          '$_kAllowed\n== Own (either)\n# Why.\nMine\n',
        )
        ..page('declares', '```dart\nclass Mine {}\nfinal m = Mine();\n```\n');

      expect(fixture.check().problems, [
        '$kAllowedNamesPath:15: no fence needs Mine from "Own". Remove it.',
      ]);
    });

    // `Dialog` is a name of the kit on the Web side only, so a group of the
    // Flutter side may list it. A fence outside the tabs takes the name from
    // the kit, so it is not that fence that needs the group.
    test('nor where the kit has the name for that fence', () {
      final fixture = _Fixture()
        ..write(
          kAllowedNamesPath,
          _kAllowed.replaceFirst('Widget\n', 'Dialog\nWidget\n'),
        )
        ..fence('outside', 'Dialog();');

      const unneeded =
          '$kAllowedNamesPath:7: no fence needs Dialog from "Flutter". '
          'Remove it.';

      expect(fixture.check().problems, [unneeded]);

      fixture.page('tab', '''
<TabItem label="Flutter" value="flutter">

```dart
Dialog();
```

</TabItem>
''');

      expect(fixture.check().problems, isEmpty);
    });

    test('reports what a fence opens and never closes', () {
      final fixture = _Fixture()
        ..fence('open', 'Button();\n/* never closed\nUnknown();');

      const message =
          '$kContentDirectory/open.md:3: a block comment never closes, so '
          'the rest of the dart fence at line 1 was not read.';

      expect(fixture.check().problems, [message]);
    });

    test('fails when an input is missing', () {
      final noAllowed = _Fixture();
      File('${noAllowed.root.path}/$kAllowedNamesPath').deleteSync();
      final noContent = _Fixture();
      Directory(
        '${noContent.root.path}/$kContentDirectory',
      ).deleteSync(recursive: true);
      final noSkills = _Fixture();
      Directory('${noSkills.root.path}/$kSkillsDirectory').deleteSync();
      final noExamples = _Fixture();
      Directory(
        '${noExamples.root.path}/$kMcpExamplesDirectory',
      ).deleteSync();
      final noGuides = _Fixture();
      Directory('${noGuides.root.path}/$kMcpGuidesDirectory').deleteSync();

      expect(
        noAllowed.check,
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            '$kAllowedNamesPath: no such file.',
          ),
        ),
      );
      expect(
        noContent.check,
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            '$kContentDirectory: no such directory.',
          ),
        ),
      );
      expect(
        noSkills.check,
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            '$kSkillsDirectory: no such directory.',
          ),
        ),
      );
      expect(
        noExamples.check,
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            '$kMcpExamplesDirectory: no such directory.',
          ),
        ),
      );
      expect(
        noGuides.check,
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            '$kMcpGuidesDirectory: no such directory.',
          ),
        ),
      );
    });

    // With no page left, nothing can be wrong in a fence. The allowed names
    // then have no fence that needs them, which is what keeps an empty read
    // from passing.
    test('does not pass when it reads no fence', () {
      final fixture = _Fixture()..page('base', 'No fence here.\n');
      final report = fixture.check();

      expect(report.fences, 0);
      expect(report.codeTags, 0);
      expect(report.problems, hasLength(3));
      expect(report.problems, everyElement(contains('no fence needs')));
    });
  });

  group('the command line', () {
    test('exits 0 with the counts when every fence passes', () {
      final result = _Fixture().run();

      expect(result.code, 0);
      expect(
        result.out,
        '✅ doc fences: 2 dart fences and 0 <Code> blocks in 1 files, '
        '8 names checked.\n',
      );
      expect(result.err, isEmpty);
    });

    test('exits 1 with each problem and what to do about it', () {
      final fixture = _Fixture()..fence('wrong', 'Buton();');
      final result = fixture.run();

      expect(result.code, 1);
      expect(
        result.err,
        '$kContentDirectory/wrong.md:2: the kit exports no Buton '
        '(dart fence at line 1). Nearest names: Button, Dialog, Sheet.\n'
        '\n'
        '❌ 1 problem(s). $kFenceAdvice\n',
      );
      expect(result.out, isEmpty);
    });

    test('exits 2 with the file and line when it cannot read an input', () {
      final fixture = _Fixture()..write(kAllowedNamesPath, 'String\n');
      final result = fixture.run();

      expect(result.code, 2);
      expect(
        result.err,
        '❌ $kAllowedNamesPath:1: "String" is outside any group.\n',
      );
      expect(result.out, isEmpty);
    });

    test('refuses any argument', () {
      final fixture = _Fixture()..fence('wrong', 'Buton();');

      for (final args in [
        ['--check'],
        ['docs_core/content'],
      ]) {
        final result = fixture.run(args);

        expect(result.code, 64, reason: '$args');
        expect(result.err, contains('Usage: '), reason: '$args');
        expect(result.out, isEmpty, reason: '$args');
      }
    });
  });

  // The messages send the reader to the guide and to the allowed names. A
  // file that moved would leave them pointing nowhere.
  group('the contributor guide', () {
    test('is where the messages point, and names the command', () {
      final guide = File(kFenceGuidePath);

      expect(guide.existsSync(), isTrue, reason: kFenceGuidePath);
      expect(guide.readAsStringSync(), contains(kFenceCheckCommand));
      expect(guide.readAsStringSync(), contains(kAllowedNamesPath));
      expect(kFenceAdvice, contains(kFenceGuidePath));
    });

    test('names the directories and files the check reads', () {
      final guide = File(kFenceGuidePath).readAsStringSync();

      for (final directory in const [
        kContentDirectory,
        kSkillsDirectory,
        kMcpExamplesDirectory,
        kMcpGuidesDirectory,
      ]) {
        expect(guide, contains('`$directory/`'), reason: directory);
      }
      for (final name in kPackageDocNames) {
        expect(guide, contains('`$name`'), reason: name);
      }
      for (final heading in kMcpGuideSides.keys) {
        expect(guide, contains('`$heading`'), reason: heading);
      }
    });

    // The guide used to list notes at the top of a package as unread. None
    // is left, and the last group checks that none comes back.
    test('lists no file of a package as unread', () {
      final guide = File(kFenceGuidePath).readAsStringSync();
      final start = guide.indexOf('\n## 읽지 않는 파일\n');
      final section = guide.substring(start, guide.indexOf('\n## ', start + 1));

      expect(start, isNot(-1));
      expect(
        RegExp(r'`packages/[^`]+\.md`').allMatches(section),
        isEmpty,
        reason: 'a Markdown file of a package is read or removed',
      );
    });
  });

  group('the documentation of this repository', () {
    // A public library whose snapshot no side reads would be a part of the
    // kit that no fence can name.
    test('is checked against every public API snapshot', () {
      final committed = [
        for (final entity in Directory(kSnapshotDirectory).listSync(
          recursive: true,
        ))
          if (entity is File && entity.path.endsWith('.txt'))
            entity.path.replaceAll(r'\', '/'),
      ]..sort();

      expect(committed, isNotEmpty);
      expect(KitNames.read().snapshots.toList()..sort(), committed);
    });

    late final report = checkDocFences();

    test('names in its fences and <Code> blocks only what the kit has', () {
      expect(report.fences, greaterThan(0));
      expect(report.codeTags, greaterThan(0));
      if (report.problems.isNotEmpty) {
        fail(
          '${report.problems.join('\n')}\n\n'
          '$kFenceAdvice\nRun `$kFenceCheckCommand` to see this list.',
        );
      }
    });

    // The pages, the READMEs, the skills and the MCP examples are read by
    // separate lines of the check. One of them that stopped being read would
    // leave the test above green, so each has to show up among the files
    // with a fence.
    test('covers the MCP examples of both sides', () {
      final examples = [
        for (final path in report.sources)
          if (path.startsWith('$kMcpExamplesDirectory/')) path,
      ];

      for (final side in const [FenceSide.flutter, FenceSide.web]) {
        expect(
          examples.where((path) => sideOfMcpExample(path) == side),
          isNotEmpty,
          reason: 'an MCP example written for ${side.label}',
        );
      }
    });

    test('covers the MCP guides, with fences of both sides', () {
      final guides = [
        for (final entity in Directory(kMcpGuidesDirectory).listSync())
          if (entity is File && entity.path.endsWith('.md'))
            entity.path.replaceAll(r'\', '/'),
      ]..sort();
      final sides = {
        for (final path in guides)
          for (final fence in mcpGuideFencesOf(
            File(path).readAsStringSync(),
            path: path,
          ))
            fence.side,
      };

      expect(guides, hasLength(greaterThan(1)));
      expect(sides, {FenceSide.flutter, FenceSide.web});
      expect(
        report.sources.where(
          (path) => path.startsWith('$kMcpGuidesDirectory/'),
        ),
        isNotEmpty,
      );
    });

    // The examples file of the MCP server holds no `dart` fence today, so
    // it does not show among the files with a fence. It is read all the
    // same: a fence added to it is checked.
    test('reads the examples file and the deeper README of a package', () {
      expect(
        packageDocsOf('.', '$kPackagesDirectory/coui_mcp'),
        containsAll([
          '$kPackagesDirectory/coui_mcp/EXAMPLES.md',
          '$kPackagesDirectory/coui_mcp/README.md',
        ]),
      );

      // The sources of a report are the files with a fence or a block. A
      // README without code is read too, and has nothing to show there.
      final deeper = [
        for (final directory in kPublishedPackageDirectories)
          for (final path in packageDocsOf('.', directory))
            if (path.split('/').length > 3 &&
                dartFencesOf(
                  File(path).readAsStringSync(),
                  path: path,
                ).isNotEmpty)
              path,
      ];

      expect(deeper, isNotEmpty);
      expect(report.sources, containsAll(deeper));
    });

    // A Markdown file at the top of a package is what its reader opens
    // first, and a published package ships it: `.pubignore` leaves out
    // directories, not notes. So a published package keeps only the files
    // the check reads and its changelog there. A package that is not
    // published may keep another page, as long as it shows no Dart: a fence
    // there would be code that nothing checks.
    test('finds no unread note at the top of a package', () {
      const changelog = 'CHANGELOG.md';
      final shipped = <String>[];
      final unread = <String>[];
      for (final package in Directory(kPackagesDirectory).listSync()) {
        if (package is! Directory ||
            !File('${package.path}/pubspec.yaml').existsSync()) {
          continue;
        }

        final directory = package.path.replaceAll(r'\', '/');
        for (final entity in package.listSync(followLinks: false)) {
          final name = entity.uri.pathSegments.last;
          // pub leaves out a file whose name starts with a dot.
          if (entity is! File ||
              !name.endsWith('.md') ||
              name.startsWith('.') ||
              name == changelog ||
              kPackageDocNames.contains(name)) {
            continue;
          }

          final path = '$directory/$name';
          if (kPublishedPackageDirectories.contains(directory)) {
            shipped.add(path);
          } else if (dartFencesOf(
            entity.readAsStringSync(),
            path: path,
          ).isNotEmpty) {
            unread.add(path);
          }
        }
      }

      expect(
        shipped,
        isEmpty,
        reason: 'a published package ships every Markdown file at its top',
      );
      expect(
        unread,
        isEmpty,
        reason: 'a dart fence at the top of a package is not checked there',
      );
    });

    test('covers the README of a package that is not published', () {
      expect(
        report.sources.where(
          (path) =>
              path.startsWith('$kPackagesDirectory/') &&
              path.endsWith('/README.md') &&
              path.split('/').length == 3 &&
              !kPublishedPackageDirectories.contains(
                path.substring(0, path.length - '/README.md'.length),
              ),
        ),
        isNotEmpty,
      );
    });

    test('covers the pages, the READMEs and the skills of both sides', () {
      final skills = [
        for (final path in report.sources)
          if (path.startsWith('$kSkillsDirectory/')) path,
      ];

      expect(
        report.sources.where((path) => path.startsWith('$kContentDirectory/')),
        isNotEmpty,
      );
      expect(report.sources, contains('README.md'));
      expect(
        report.sources,
        containsAll([
          for (final directory in kPublishedPackageDirectories)
            '$directory/README.md',
        ]),
      );
      for (final side in const [FenceSide.flutter, FenceSide.web]) {
        expect(
          skills.where((path) => sideOfSkill(path) == side),
          isNotEmpty,
          reason: 'a skill written for ${side.label}',
        );
      }
    });
  });
}
