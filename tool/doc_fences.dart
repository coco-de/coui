#!/usr/bin/env dart

/// Kit names in the documentation's Dart code fences.
///
/// A fenced `dart` block in a page under `docs_core/content/`, in the README
/// of the repository or of a package, in an agent skill under
/// `packages/coui/skills/`, or in what the MCP server carries under
/// `packages/coui_mcp/data/`, is prose. Nothing compiles it, so it can keep
/// naming a class after the class was renamed or removed. The pages also
/// write code with the `<Code language="dart">` component of the
/// documentation site, and such a block is read like a fence. This tool
/// reads every such fence and reports each capitalised name that is none of:
///
///  * a name the kit exports, according to the public API snapshots under
///    `tool/test/public_api/`;
///  * a name listed in `tool/test/doc_fences/allowed_names.txt`, which holds
///    what a fence may use from elsewhere: SDK types, and placeholders for
///    the reader's own code;
///  * a name that a fence of the same file declares.
///
/// A fence inside `<TabItem value="flutter">` or `<TabItem value="web">` is
/// written for one side of the kit and is checked against what that side
/// offers. So is every fence of the README of a platform package, of the
/// skill named after one, of an MCP example in the directory of one, and of
/// an MCP guide under a heading that names one. A fence outside the tabs of
/// any other file passes when either side has the name.
///
/// What is checked is that a name exists. Members, parameters and argument
/// types are not, so a fence that passes can still fail to compile.
///
/// The scan is textual, like `tool/public_api.dart`. It skips comments and
/// the text of string literals, reads the code inside `${…}`, and leaves out
/// a name that follows a `.`: that is a member, or a name behind an import
/// prefix. A name of one letter is read as a type parameter.
///
/// Usage:
///   dart run tool/doc_fences.dart    # exit 1 when a fence names something unknown
library;

import 'dart:io';

import 'public_api.dart';

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

/// The documentation pages, relative to the repository root. Every `.md`
/// file below this directory is read.
const String kContentDirectory = 'docs_core/content';

/// The agent skills, relative to the repository root. Every `.md` file below
/// this directory is read. A skill is a directory, and the skill named after
/// a platform package, with `-` for `_`, is written for that side.
const String kSkillsDirectory = 'packages/coui/skills';

/// The component examples the MCP server carries, relative to the repository
/// root. Every `.md` file below this directory is read. The directory holds
/// one directory for each platform, named in [kMcpExampleSides].
const String kMcpExamplesDirectory =
    'packages/coui_mcp/data/components/examples';

/// The side each directory of [kMcpExamplesDirectory] is written for.
const Map<String, FenceSide> kMcpExampleSides = {
  'flutter': FenceSide.flutter,
  'jaspr': FenceSide.web,
};

/// The guides the MCP server hands out whole, relative to the repository
/// root. Every `.md` file below this directory is read. A guide shows code
/// for both platforms, each under a heading named in [kMcpGuideSides].
const String kMcpGuidesDirectory = 'packages/coui_mcp/data/docs';

/// The side a heading of an MCP guide states for the fences below it, by the
/// text of the heading.
const Map<String, FenceSide> kMcpGuideSides = {
  'Flutter': FenceSide.flutter,
  'Jaspr': FenceSide.web,
};

/// The directory that holds the packages, relative to the repository root.
/// The files of each package below it that [packageDocsOf] lists are read.
const String kPackagesDirectory = 'packages';

/// The files at the top of a package that are read: what a reader of the
/// package opens first.
const List<String> kPackageDocNames = ['EXAMPLES.md', 'README.md'];

/// The directory of a package whose `README.md` files are read at any depth.
/// Such a file describes the code next to it.
const String kPackageSourceDirectory = 'lib';

/// The names a fence may use that the kit does not export, relative to the
/// repository root.
const String kAllowedNamesPath = 'tool/test/doc_fences/allowed_names.txt';

/// The command that runs this check.
const String kFenceCheckCommand = 'dart run tool/doc_fences.dart';

/// The page that explains the check to contributors.
const String kFenceGuidePath = 'docs/contributing/doc-fences.md';

/// The side of the kit a fence is written for.
enum FenceSide {
  /// Flutter.
  flutter('Flutter'),

  /// Web.
  web('Web'),

  /// No side is stated. A name of either side passes.
  either('either');

  const FenceSide(this.label);

  /// How messages name this side.
  final String label;

  /// Whether something stated for this side holds for a fence of [fence]'s
  /// side.
  bool appliesTo(FenceSide fence) =>
      this == FenceSide.either || fence == FenceSide.either || this == fence;
}

/// The public libraries a fence of each side imports. What a side offers is
/// what their snapshots list, together with the snapshots of the kit
/// libraries they re-export whole.
const Map<FenceSide, List<String>> kSideLibraries = {
  FenceSide.flutter: [
    'package:coui_flutter/coui_flutter.dart',
    'package:coui_flutter/coui_flutter_extension.dart',
  ],
  FenceSide.web: ['package:coui_web/coui_web.dart'],
};

// ---------------------------------------------------------------------------
// CLI
// ---------------------------------------------------------------------------

void main(List<String> args) {
  exitCode = runDocFences(args, out: stdout, err: stderr);
}

/// Runs the command line and returns its exit code: 0 when every fence
/// passes, 1 when there is something to fix, 2 when an input cannot be read,
/// and 64 when [args] is not empty. There is one mode, so an argument is a
/// mistake and must not pass.
int runDocFences(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
}) {
  if (args.isNotEmpty) {
    err
      ..writeln('Unknown arguments: ${args.join(' ')}')
      ..writeln('Usage: $kFenceCheckCommand');

    return 64;
  }

  final FenceReport report;
  try {
    report = checkDocFences(root: root);
  } on FormatException catch (error) {
    err.writeln('❌ ${error.message}');

    return 2;
  }

  if (report.problems.isNotEmpty) {
    report.problems.forEach(err.writeln);
    err
      ..writeln()
      ..writeln('❌ ${report.problems.length} problem(s). $kFenceAdvice');

    return 1;
  }
  out.writeln('✅ doc fences: ${report.summary}.');

  return 0;
}

/// What to do about a reported name.
const String kFenceAdvice =
    'A name the kit no longer has: correct the fence. A name from elsewhere, '
    "such as an SDK type or a placeholder for the reader's own code: add it "
    'to $kAllowedNamesPath. See $kFenceGuidePath.';

// ---------------------------------------------------------------------------
// Fences
// ---------------------------------------------------------------------------

/// How a file writes a block of Dart code.
enum FenceForm {
  /// A Markdown fence that opens with ```` ```dart ````.
  fence('dart fence'),

  /// A `<Code language="dart">` block of the documentation site.
  codeTag('<Code> block');

  const FenceForm(this.label);

  /// How messages name a block of this form.
  final String label;
}

/// A `dart` fence of a documentation file. A `<Code language="dart">` block
/// is one too: [form] says which of the two the file wrote.
final class DartFence {
  /// Creates a fence.
  const DartFence({
    required this.path,
    required this.line,
    required this.side,
    required this.code,
    this.form = FenceForm.fence,
  });

  /// The file, relative to the repository root.
  final String path;

  /// The line of the opening fence or tag, counted from 1. The first line of
  /// [code] is the next one.
  final int line;

  /// The side this fence is written for.
  final FenceSide side;

  /// The lines between the opening and the closing fence or tag.
  final String code;

  /// Whether the file wrote a Markdown fence or a `<Code>` block.
  final FenceForm form;
}

final RegExp _fenceOpen = RegExp(r'^[ \t]*(`{3,}|~{3,})[ \t]*([^`]*)$');
final RegExp _tabTag = RegExp(r'<TabItem\b[^>]*>|</TabItem>|</Tabs>');
final RegExp _tabValue = RegExp(r'\bvalue="([^"]*)"');

// An ATX heading: one to six `#`, a space, and the text. A closing run of
// `#` is not part of the text.
final RegExp _heading = RegExp(
  r'^ {0,3}(#{1,6})[ \t]+(.*?)(?:[ \t]+#+)?[ \t]*$',
);

// The documentation site reads a `<Code>` block with these two lines
// (`docs_core/lib/markdown/code_tag_block_syntax.dart`): the opening tag
// alone on its line, indented by at most three spaces, and the closing tag
// alone on a later line. The lines between are code as written, blank lines
// and `<` included.
final RegExp _codeOpen = RegExp(r'^ {0,3}<Code(?:\s[^>]*)?>\s*$');
final RegExp _codeClose = RegExp(r'^\s*</Code>\s*$');
final RegExp _codeTagStart = RegExp(r'<Code\s');
final RegExp _dartLanguage = RegExp(
  r"""\blanguage\s*=\s*["']?dart(?![\w-])""",
  caseSensitive: false,
);
final RegExp _attribute = RegExp(
  r"""([^\s"'=<>/]+)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>]+)))?""",
);

/// The value of the `language` attribute of the opening line [line] of a
/// `<Code>` block, or null. The attributes are read in order, so the text of
/// a quoted `title` is never taken for an attribute.
String? _languageOf(String line) {
  final tag = line.trim();
  final attributes = tag.substring('<Code'.length, tag.length - 1);
  for (final match in _attribute.allMatches(attributes)) {
    if (match[1]!.toLowerCase() == 'language') {
      return (match[2] ?? match[3] ?? match[4] ?? '').trim();
    }
  }

  return null;
}

final RegExp _codeSpan = RegExp(r'(`+).*?\1');

/// Whether [line] holds a `<Code>` tag that states `dart` as its language.
/// The match is loose on purpose. Such a line that opens no block stops the
/// check, so a tag the scan cannot read is never passed by. A tag inside a
/// code span is the text of that span, and is left alone.
bool _statesDartTag(String line) {
  final text = line.replaceAll(_codeSpan, '');
  final start = text.indexOf(_codeTagStart);

  return start >= 0 && _dartLanguage.hasMatch(text.substring(start));
}

/// The `dart` fences of the Markdown text [markdown], and its
/// `<Code language="dart">` blocks.
///
/// A fence inside `<TabItem value="flutter">` or `<TabItem value="web">` is
/// of that side. So is a fence under a heading whose text is a key of
/// [headingSides], until a heading of the same level or of a higher one. Any
/// other fence is of [side], the side of the whole file.
/// A fence that never closes fails: the rest of the file would be read as
/// its code. So does a `<Code>` block that never closes, and a
/// `<Code language="dart">` tag that is not the opening line of a block:
/// its code would not be read at all.
List<DartFence> dartFencesOf(
  String markdown, {
  required String path,
  FenceSide side = FenceSide.either,
  Map<String, FenceSide> headingSides = const {},
}) {
  final lines = markdown.replaceAll('\r\n', '\n').split('\n');
  final fences = <DartFence>[];
  FenceSide? tab;
  FenceSide? section;
  var sectionLevel = 0;
  var index = 0;
  while (index < lines.length) {
    final open = _fenceOpen.firstMatch(lines[index]);
    if (open == null && _codeOpen.hasMatch(lines[index])) {
      var end = index + 1;
      while (end < lines.length && !_codeClose.hasMatch(lines[end])) {
        end++;
      }
      if (end == lines.length) {
        throw FormatException(
          '$path:${index + 1}: this <Code> block never closes. Close it with '
          'a </Code> line of its own.',
        );
      }
      if (_languageOf(lines[index])?.toLowerCase() == 'dart') {
        fences.add(
          DartFence(
            path: path,
            line: index + 1,
            side: tab ?? section ?? side,
            code: lines.sublist(index + 1, end).join('\n'),
            form: FenceForm.codeTag,
          ),
        );
      }
      index = end + 1;
      continue;
    }
    if (open == null) {
      if (_statesDartTag(lines[index])) {
        throw FormatException(
          '$path:${index + 1}: this <Code language="dart"> tag does not '
          'open a block, so its code would not be read. Put the tag on a '
          'line of its own, indented by at most three spaces.',
        );
      }
      for (final tag in _tabTag.allMatches(lines[index])) {
        tab = switch (_tabValue.firstMatch(tag[0]!)?[1]) {
          'flutter' => FenceSide.flutter,
          'web' => FenceSide.web,
          _ => null,
        };
      }
      final heading = _heading.firstMatch(lines[index]);
      if (heading != null && headingSides.isNotEmpty) {
        final level = heading[1]!.length;
        // A heading of the same level or of a higher one ends the section.
        if (level <= sectionLevel) section = null;
        final stated = headingSides[heading[2]];
        if (stated != null) {
          section = stated;
          sectionLevel = level;
        }
      }
      index++;
      continue;
    }

    final marker = open[1]!;
    final close = RegExp(
      '^[ \\t]*${RegExp.escape(marker[0])}{${marker.length},}[ \\t]*\$',
    );
    var end = index + 1;
    while (end < lines.length && !close.hasMatch(lines[end])) {
      end++;
    }
    if (end == lines.length) {
      throw FormatException(
        '$path:${index + 1}: this code fence never closes.',
      );
    }
    final language = open[2]!.trim().split(RegExp(r'\s+')).first;
    if (language.toLowerCase() == 'dart') {
      fences.add(
        DartFence(
          path: path,
          line: index + 1,
          side: tab ?? section ?? side,
          code: lines.sublist(index + 1, end).join('\n'),
        ),
      );
    }
    index = end + 1;
  }

  return fences;
}

// ---------------------------------------------------------------------------
// Names in a fence
// ---------------------------------------------------------------------------

/// A capitalised name a fence uses, and the line of the file it is on.
typedef NameUse = ({String name, int line});

/// What the code of one fence names.
final class FenceNames {
  /// Creates the names of a fence.
  const FenceNames({
    required this.uses,
    required this.declared,
    required this.unclosed,
  });

  /// The capitalised names in type, constructor or static-access position,
  /// in source order.
  final List<NameUse> uses;

  /// The names the fence declares: classes, mixins, enums, extensions,
  /// extension types and type aliases.
  final Set<String> declared;

  /// What the fence opens and never closes: a block comment, a multi-line
  /// string or an interpolation. The names after it were not read.
  final List<({String what, int line})> unclosed;
}

/// Reads the names in the code of [fence].
FenceNames namesOf(DartFence fence) {
  final scanner = _FenceScanner(fence.code, fence.line + 1).._code(0, 0);

  return FenceNames(
    uses: scanner.uses,
    declared: scanner.declared,
    unclosed: scanner.unclosed,
  );
}

const int _kLineFeed = 0x0A;
const int _kDoubleQuote = 0x22;
const int _kDollar = 0x24;
const int _kSingleQuote = 0x27;
const int _kAsterisk = 0x2A;
const int _kDot = 0x2E;
const int _kSlash = 0x2F;
const int _kDigit0 = 0x30;
const int _kDigit9 = 0x39;
const int _kUpperA = 0x41;
const int _kUpperZ = 0x5A;
const int _kBackslash = 0x5C;
const int _kUnderscore = 0x5F;
const int _kLowerA = 0x61;
const int _kLowerZ = 0x7A;
const int _kOpenBrace = 0x7B;
const int _kCloseBrace = 0x7D;

bool _isUpper(int c) => c >= _kUpperA && c <= _kUpperZ;

bool _isDigit(int c) => c >= _kDigit0 && c <= _kDigit9;

bool _isWordStart(int c) =>
    _isUpper(c) ||
    (c >= _kLowerA && c <= _kLowerZ) ||
    c == _kUnderscore ||
    c == _kDollar;

bool _isWordChar(int c) => _isWordStart(c) || _isDigit(c);

bool _isSpace(int c) => c == 0x20 || c == 0x09 || c == 0x0D || c == _kLineFeed;

/// Words after which a capitalised name is being declared.
const Set<String> _kDeclaringWords = {'class', 'mixin', 'enum', 'typedef'};

/// A lexer for the code of one fence. A fence is prose and may be a
/// fragment, so the lexer does not parse: it tells code from comments and
/// string text, and reads the words of the code.
final class _FenceScanner {
  _FenceScanner(this.source, this.line);

  final String source;

  /// The line of the file the scan is on.
  int line;

  final List<NameUse> uses = [];
  final Set<String> declared = {};
  final List<({String what, int line})> unclosed = [];

  /// Whether the last token was a `.` or a `..`: the next word is a member.
  bool _afterDot = false;

  /// The words since the last token that was not a word.
  final List<String> _words = [];

  /// Scans code from [start]. At [depth] 0 it runs to the end of the fence.
  /// At a higher depth it is inside `${`, and returns the index after the
  /// `}` that closes it.
  int _code(int start, int depth) {
    final opened = line;
    var braces = depth;
    var i = start;
    while (i < source.length) {
      final c = source.codeUnitAt(i);
      if (c == _kLineFeed) {
        line++;
        i++;
      } else if (_isSpace(c)) {
        i++;
      } else if (c == _kSlash && _at(i + 1) == _kSlash) {
        i = _endOfLine(i);
      } else if (c == _kSlash && _at(i + 1) == _kAsterisk) {
        i = _blockComment(i);
      } else if (c == _kSingleQuote || c == _kDoubleQuote) {
        i = _string(i, raw: false);
        _other();
      } else if (_isWordStart(c)) {
        final end = _endOfWord(i);
        final next = _at(end);
        if (end == i + 1 &&
            source[i] == 'r' &&
            (next == _kSingleQuote || next == _kDoubleQuote)) {
          i = _string(end, raw: true);
          _other();
        } else {
          _word(source.substring(i, end));
          i = end;
        }
      } else if (_isDigit(c)) {
        // A number, with any letters that belong to it: `0xFF`, `1e3`.
        i = _endOfWord(i);
        _other();
      } else if (c == _kDot) {
        var end = i;
        while (_at(end) == _kDot) {
          end++;
        }
        // One dot reaches a member and two start a cascade. Three spread a
        // collection, and what follows is an expression of its own.
        _words.clear();
        _afterDot = end - i < 3;
        i = end;
      } else {
        if (depth > 0 && c == _kOpenBrace) braces++;
        if (depth > 0 && c == _kCloseBrace) {
          braces--;
          if (braces == 0) {
            _other();

            return i + 1;
          }
        }
        _other();
        i++;
      }
    }
    if (depth > 0) unclosed.add((what: 'an interpolation', line: opened));

    return i;
  }

  /// Takes one word of code. A capitalised word is a name, unless it is a
  /// member or has one letter: `T` is a type parameter.
  void _word(String word) {
    final member = _afterDot;
    _afterDot = false;
    if (!member && _isUpper(word.codeUnitAt(0)) && word.length > 1) {
      if (_declares()) {
        declared.add(word);
      } else {
        uses.add((name: word, line: line));
      }
    }
    _words.add(word);
  }

  /// Whether the words before the current one declare it:
  /// `class`, `mixin`, `enum`, `typedef`, `extension`, and `extension type`
  /// with or without `const`.
  bool _declares() {
    if (_words.isEmpty) return false;
    final last = _words.last;
    if (_kDeclaringWords.contains(last) || last == 'extension') return true;
    final before = _words.length > 1 ? _words[_words.length - 2] : null;
    if (last == 'type') return before == 'extension';

    return last == 'const' &&
        before == 'type' &&
        _words.length > 2 &&
        _words[_words.length - 3] == 'extension';
  }

  /// Takes a token that is neither a word nor a dot.
  void _other() {
    _afterDot = false;
    _words.clear();
  }

  int _at(int index) => index < source.length ? source.codeUnitAt(index) : -1;

  int _endOfLine(int start) {
    final end = source.indexOf('\n', start);

    return end < 0 ? source.length : end;
  }

  int _endOfWord(int start) {
    var end = start;
    while (end < source.length && _isWordChar(source.codeUnitAt(end))) {
      end++;
    }

    return end;
  }

  /// Skips the block comment at [start]. Block comments nest.
  int _blockComment(int start) {
    final opened = line;
    var depth = 0;
    var i = start;
    while (i < source.length) {
      final c = source.codeUnitAt(i);
      if (c == _kSlash && _at(i + 1) == _kAsterisk) {
        depth++;
        i += 2;
      } else if (c == _kAsterisk && _at(i + 1) == _kSlash) {
        depth--;
        i += 2;
        if (depth == 0) return i;
      } else {
        if (c == _kLineFeed) line++;
        i++;
      }
    }
    unclosed.add((what: 'a block comment', line: opened));

    return i;
  }

  /// Skips the string whose opening quote is at [start], reading the code
  /// of its interpolations. A string of one line that never closes ends with
  /// its line.
  int _string(int start, {required bool raw}) {
    final opened = line;
    final quote = source.codeUnitAt(start);
    final multiLine = _at(start + 1) == quote && _at(start + 2) == quote;
    var i = start + (multiLine ? 3 : 1);
    while (i < source.length) {
      final c = source.codeUnitAt(i);
      if (c == quote) {
        if (!multiLine) return i + 1;
        if (_at(i + 1) == quote && _at(i + 2) == quote) return i + 3;
        i++;
      } else if (c == _kLineFeed) {
        if (!multiLine) return i;
        line++;
        i++;
      } else if (raw) {
        i++;
      } else if (c == _kBackslash) {
        if (_at(i + 1) == _kLineFeed) line++;
        i += 2;
      } else if (c == _kDollar && _at(i + 1) == _kOpenBrace) {
        _other();
        i = _code(i + 2, 1);
      } else if (c == _kDollar &&
          _at(i + 1) != _kDollar &&
          _isWordStart(_at(i + 1))) {
        // `$name` reads one identifier, and `$` is not part of it.
        var end = i + 2;
        while (_isWordChar(_at(end)) && _at(end) != _kDollar) {
          end++;
        }
        _other();
        _word(source.substring(i + 1, end));
        _other();
        i = end;
      } else {
        i++;
      }
    }
    if (multiLine) unclosed.add((what: 'a multi-line string', line: opened));

    return i;
  }
}

// ---------------------------------------------------------------------------
// Names of the kit
// ---------------------------------------------------------------------------

final RegExp _conditions = RegExp(r'( \[[^\]]*\])+$');

/// The names each side of the kit offers, read from the public API
/// snapshots.
final class KitNames {
  KitNames._(this._bySide, this.snapshots);

  /// Reads the snapshots of [kSideLibraries] under [root].
  ///
  /// A snapshot lists names and re-exported libraries. A name counts, and so
  /// does a name a re-export shows. A library re-exported whole counts
  /// through its own snapshot when the kit has one. Any other re-export
  /// brings names this tool cannot list: those a fence uses belong in the
  /// allowed names.
  factory KitNames.read({String root = '.'}) {
    final snapshots = <String>{};
    final bySide = <FenceSide, Set<String>>{};
    for (final MapEntry(key: side, value: uris) in kSideLibraries.entries) {
      final names = <String>{};
      final seen = <String>{};
      for (final uri in uris) {
        final path = snapshotPathOf(uri);
        if (!File(_join(root, path)).existsSync()) {
          throw FormatException(
            '$path: there is no snapshot of $uri. Run `$kUpdateCommand`.',
          );
        }
        _collect(uri, root, names, seen);
      }
      bySide[side] = names;
      snapshots.addAll(seen);
    }

    return KitNames._(bySide, snapshots);
  }

  final Map<FenceSide, Set<String>> _bySide;

  /// The snapshot files that were read, relative to the root.
  final Set<String> snapshots;

  late final Set<String> _all = {
    for (final names in _bySide.values) ...names,
  };

  /// The names a fence of [side] can take from the kit. A fence of either
  /// side can take the names of every side.
  Set<String> of(FenceSide side) =>
      side == FenceSide.either ? _all : _bySide[side] ?? const {};

  /// The sides other than [side] that offer [name].
  List<FenceSide> othersWith(String name, FenceSide side) => [
    for (final MapEntry(key: other, value: names) in _bySide.entries)
      if (other != side && names.contains(name)) other,
  ];

  static void _collect(
    String uri,
    String root,
    Set<String> names,
    Set<String> seen,
  ) {
    final path = snapshotPathOf(uri);
    if (!seen.add(path)) return;
    final content = File(_join(root, path)).readAsStringSync();
    for (final entry in parseSnapshot(content.replaceAll('\r\n', '\n'))) {
      final words = entry.replaceFirst(_conditions, '').split(' ');
      final first = words.first;
      final library = first.startsWith('package:') || first.startsWith('dart:');
      if (!library && words.length == 1) {
        names.add(first);
      } else if (library && words.length == 1) {
        if (File(_join(root, snapshotPathOf(first))).existsSync()) {
          _collect(first, root, names, seen);
        }
      } else if (library && words.length == 3 && words[1] == 'show') {
        names.add(words[2]);
      } else if (!(library && words.length == 3 && words[1] == 'hide')) {
        throw FormatException('$path: cannot read the entry "$entry".');
      }
    }
  }
}

/// Where the snapshot of the public library [uri] lives, relative to the
/// repository root.
String snapshotPathOf(String uri) {
  final path = uri.substring(uri.indexOf(':') + 1);
  final stem = path.endsWith('.dart')
      ? path.substring(0, path.length - '.dart'.length)
      : path;

  return '$kSnapshotDirectory/$stem.txt';
}

// ---------------------------------------------------------------------------
// Allowed names
// ---------------------------------------------------------------------------

/// One group of the allowed names: names that come from one place, and why
/// a fence may use them.
final class AllowedGroup {
  AllowedGroup._(this.title, this.side, this.line);

  /// What the group holds, such as `Flutter`.
  final String title;

  /// The fences the group applies to.
  final FenceSide side;

  /// The line of the group's header.
  final int line;

  /// Why a fence may use these names.
  String get reason => _reason.join(' ');

  final List<String> _reason = [];

  /// The names and the line each is on.
  final Map<String, int> names = {};
}

final RegExp _groupHeader = RegExp(r'^== (.+) \((flutter|web|either)\)$');
final RegExp _allowedName = RegExp(r'^[A-Z][A-Za-z0-9_$]*$');

/// The names a fence may use that the kit does not export.
final class AllowedNames {
  AllowedNames._(this.path, this.groups);

  /// Reads the allowed names from the text [content] of the file [path].
  ///
  /// The file is a list of groups. A group starts with
  /// `== <title> (<side>)`, where the side is `flutter`, `web` or `either`.
  /// The comment lines under the header give the reason, and at least one
  /// is required. Then one name on each line, sorted. A `#` line anywhere
  /// else is a comment. A name appears once among the groups that apply to
  /// one side.
  factory AllowedNames.parse(
    String content, {
    String path = kAllowedNamesPath,
  }) {
    Never fail(int line, String message) =>
        throw FormatException('$path:$line: $message');

    final groups = <AllowedGroup>[];
    final lines = content.replaceAll('\r\n', '\n').split('\n');
    for (var index = 0; index < lines.length; index++) {
      final number = index + 1;
      final text = lines[index].trim();
      final group = groups.lastOrNull;
      if (text.isEmpty) continue;
      if (text.startsWith('#')) {
        final comment = text.substring(1).trim();
        if (group != null && group.names.isEmpty && comment.isNotEmpty) {
          group._reason.add(comment);
        }
        continue;
      }
      final header = _groupHeader.firstMatch(text);
      if (header != null) {
        if (group != null && group.names.isEmpty) {
          fail(group.line, 'the group "${group.title}" lists no name.');
        }
        groups.add(
          AllowedGroup._(
            header[1]!,
            FenceSide.values.byName(header[2]!),
            number,
          ),
        );
        continue;
      }
      if (text.startsWith('==')) {
        fail(
          number,
          'a group starts with `== <title> (<side>)`, where the side is '
          'flutter, web or either.',
        );
      }
      if (!_allowedName.hasMatch(text)) {
        fail(number, '"$text" is not a capitalised name.');
      }
      if (group == null) fail(number, '"$text" is outside any group.');
      if (group._reason.isEmpty) {
        fail(
          group.line,
          'the group "${group.title}" gives no reason. Say in a comment '
          'under its header why a fence may use these names.',
        );
      }
      final previous = group.names.keys.lastOrNull;
      if (previous != null && previous.compareTo(text) >= 0) {
        fail(
          number,
          previous == text
              ? '"$text" is listed twice in "${group.title}".'
              : 'the names of a group are sorted: "$text" comes before '
                    '"$previous".',
        );
      }
      group.names[text] = number;
    }
    final last = groups.lastOrNull;
    if (last != null && last.names.isEmpty) {
      fail(last.line, 'the group "${last.title}" lists no name.');
    }

    for (final side in const [FenceSide.flutter, FenceSide.web]) {
      final owners = <String, AllowedGroup>{};
      for (final group in groups.where((g) => g.side.appliesTo(side))) {
        for (final MapEntry(key: name, value: line) in group.names.entries) {
          final owner = owners[name];
          if (owner != null) {
            fail(
              line,
              '"$name" is already listed in "${owner.title}", which applies '
              'to the same fences.',
            );
          }
          owners[name] = group;
        }
      }
    }

    return AllowedNames._(path, groups);
  }

  /// The file the names were read from.
  final String path;

  /// The groups, in file order.
  final List<AllowedGroup> groups;

  /// The groups that let a fence of [side] use [name].
  Iterable<AllowedGroup> groupsFor(String name, FenceSide side) => groups.where(
    (group) => group.side.appliesTo(side) && group.names.containsKey(name),
  );
}

// ---------------------------------------------------------------------------
// The check
// ---------------------------------------------------------------------------

/// The result of checking every fence.
final class FenceReport {
  /// Creates a report.
  const FenceReport({
    required this.sources,
    required this.fences,
    required this.codeTags,
    required this.names,
    required this.problems,
  });

  /// The files that hold at least one `dart` fence or `<Code>` block,
  /// relative to the root.
  final List<String> sources;

  /// How many `dart` fences of Markdown were read.
  final int fences;

  /// How many `<Code language="dart">` blocks were read.
  final int codeTags;

  /// How many capitalised names were checked.
  final int names;

  /// What to fix, one message each: names no fence may use, fences that
  /// cannot be read to their end, and entries of the allowed names that are
  /// kit names or that no fence needs.
  final List<String> problems;

  /// The counts, as one phrase.
  String get summary =>
      '$fences dart fences and $codeTags <Code> blocks in ${sources.length} '
      'files, $names names checked';
}

/// Checks the `dart` fences and `<Code>` blocks of the pages under
/// [kContentDirectory], of the README files at the top of the repository,
/// of the files [packageDocsOf] lists for each package under
/// [kPackagesDirectory], of the agent skills under [kSkillsDirectory], of
/// the MCP examples under [kMcpExamplesDirectory], and of the MCP guides
/// under [kMcpGuidesDirectory], under [root].
FenceReport checkDocFences({String root = '.'}) {
  final kit = KitNames.read(root: root);
  final allowedFile = File(_join(root, kAllowedNamesPath));
  if (!allowedFile.existsSync()) {
    throw const FormatException('$kAllowedNamesPath: no such file.');
  }
  final allowed = AllowedNames.parse(allowedFile.readAsStringSync());

  final fences = <DartFence>[
    for (final path in [
      ..._pagesUnder(root, kContentDirectory),
      ..._topReadmes(root),
    ])
      ...dartFencesOf(File(_join(root, path)).readAsStringSync(), path: path),
    for (final directory in _packageDirectories(root))
      for (final path in packageDocsOf(root, directory))
        ...dartFencesOf(
          File(_join(root, path)).readAsStringSync(),
          path: path,
          side: _sideOfPackage(root, directory),
        ),
    for (final path in _pagesUnder(root, kSkillsDirectory))
      ...dartFencesOf(
        File(_join(root, path)).readAsStringSync(),
        path: path,
        side: sideOfSkill(path),
      ),
    for (final path in _pagesUnder(root, kMcpExamplesDirectory))
      ...dartFencesOf(
        File(_join(root, path)).readAsStringSync(),
        path: path,
        side: sideOfMcpExample(path),
      ),
    for (final path in _pagesUnder(root, kMcpGuidesDirectory))
      ...mcpGuideFencesOf(
        File(_join(root, path)).readAsStringSync(),
        path: path,
      ),
  ];

  final scans = {for (final fence in fences) fence: namesOf(fence)};
  final declaredIn = <String, Set<String>>{};
  for (final MapEntry(key: fence, value: names) in scans.entries) {
    declaredIn.putIfAbsent(fence.path, () => {}).addAll(names.declared);
  }

  final problems = <String>[];
  final needed = <(AllowedGroup, String)>{};
  var checked = 0;
  for (final MapEntry(key: fence, value: names) in scans.entries) {
    for (final unclosed in names.unclosed) {
      problems.add(
        '${fence.path}:${unclosed.line}: ${unclosed.what} never closes, so '
        'the rest of the ${fence.form.label} at line ${fence.line} was not '
        'read.',
      );
    }
    final own = kit.of(fence.side);
    for (final use in names.uses) {
      checked++;
      if (declaredIn[fence.path]!.contains(use.name)) continue;
      if (own.contains(use.name)) continue;
      final groups = allowed.groupsFor(use.name, fence.side).toList();
      if (groups.isNotEmpty) {
        needed.addAll([for (final group in groups) (group, use.name)]);
        continue;
      }
      problems.add(_describe(use, fence, kit));
    }
  }

  for (final group in allowed.groups) {
    final own = kit.of(group.side);
    for (final MapEntry(key: name, value: line) in group.names.entries) {
      if (own.contains(name)) {
        final where = group.side == FenceSide.either
            ? ''
            : ' on the ${group.side.label} side';
        problems.add(
          '${allowed.path}:$line: the kit exports $name$where, so '
          '"${group.title}" must not list it.',
        );
      } else if (!needed.contains((group, name))) {
        problems.add(
          '${allowed.path}:$line: no fence needs $name from '
          '"${group.title}". Remove it.',
        );
      }
    }
  }

  final codeTags = fences
      .where((fence) => fence.form == FenceForm.codeTag)
      .length;

  return FenceReport(
    sources: {for (final fence in fences) fence.path}.toList(),
    fences: fences.length - codeTags,
    codeTags: codeTags,
    names: checked,
    problems: problems,
  );
}

/// The message for a name no fence of that side may use.
String _describe(NameUse use, DartFence fence, KitNames kit) {
  final sided = fence.side != FenceSide.either;
  final where = sided ? ' on the ${fence.side.label} side' : '';
  final tab = sided ? ', written for ${fence.side.label}' : '';
  final others = kit.othersWith(use.name, fence.side);
  final elsewhere = others.isEmpty
      ? ''
      : ' The ${others.map((side) => side.label).join(' and ')} side has it.';
  final nearest = nearestNames(use.name, kit.of(fence.side));
  final hint = nearest.isEmpty ? '' : ' Nearest names: ${nearest.join(', ')}.';

  return '${fence.path}:${use.line}: the kit exports no ${use.name}$where '
      '(${fence.form.label} at line ${fence.line}$tab).$elsewhere$hint';
}

/// The [count] capitalised names of [candidates] closest to [name], by the
/// number of single-letter edits when case is ignored. Ties go in
/// alphabetical order.
List<String> nearestNames(
  String name,
  Iterable<String> candidates, {
  int count = 3,
}) {
  final target = name.toLowerCase();
  final scored =
      [
        for (final candidate in candidates)
          if (candidate.isNotEmpty && _isUpper(candidate.codeUnitAt(0)))
            (_editDistance(target, candidate.toLowerCase()), candidate),
      ]..sort((a, b) {
        final byDistance = a.$1.compareTo(b.$1);

        return byDistance != 0 ? byDistance : a.$2.compareTo(b.$2);
      });

  return [for (final (_, candidate) in scored.take(count)) candidate];
}

int _editDistance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (index) => index);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, i);
    for (var j = 1; j <= b.length; j++) {
      final substitution =
          previous[j - 1] +
          (a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1);
      final insertion = current[j - 1] + 1;
      final deletion = previous[j] + 1;
      current[j] = [substitution, insertion, deletion].reduce(
        (least, value) => value < least ? value : least,
      );
    }
    previous = current;
  }

  return previous[b.length];
}

/// The `.md` files under [directory], sorted, relative to [root].
List<String> _pagesUnder(String root, String directory) {
  final base = Directory(_join(root, directory));
  if (!base.existsSync()) {
    throw FormatException('$directory: no such directory.');
  }
  final prefix = base.path.length + 1;

  return [
    for (final entity in base.listSync(recursive: true, followLinks: false))
      if (entity is File && entity.path.endsWith('.md'))
        '$directory/${entity.path.substring(prefix).replaceAll(r'\', '/')}',
  ]..sort();
}

final RegExp _readmeName = RegExp(r'^README(\.[A-Za-z-]+)?\.md$');

/// The README files at the top of [root], sorted: `README.md` and its
/// translations, such as `README.ko-kr.md`.
List<String> _topReadmes(String root) {
  final names = [
    for (final entity in Directory(root).listSync(followLinks: false))
      if (entity is File) entity.uri.pathSegments.last,
  ];

  return names.where(_readmeName.hasMatch).toList()..sort();
}

final RegExp _packageName = RegExp(r'^name:\s*(\S+)', multiLine: true);

/// The side the files of the package in [directory] are written for: the
/// one side whose libraries are that package's, or either.
FenceSide _sideOfPackage(String root, String directory) {
  final pubspec = File(_join(root, '$directory/pubspec.yaml'));
  final name = pubspec.existsSync()
      ? _packageName.firstMatch(pubspec.readAsStringSync())?.group(1)
      : null;
  if (name == null) {
    throw FormatException('$directory/pubspec.yaml: cannot read the name.');
  }
  final sides = [
    for (final MapEntry(key: side, value: uris) in kSideLibraries.entries)
      if (uris.any((uri) => uri.startsWith('package:$name/'))) side,
  ];

  return sides.length == 1 ? sides.single : FenceSide.either;
}

/// The side the skill file at [path] is written for. A skill is a directory
/// under [kSkillsDirectory]; the skill named after the package of one side,
/// with `-` for `_`, is written for that side: `coui-flutter` for
/// `coui_flutter`. A skill of any other name states no side.
FenceSide sideOfSkill(String path) {
  final skill = path.substring(kSkillsDirectory.length + 1).split('/').first;
  final package = skill.replaceAll('-', '_');
  final sides = [
    for (final MapEntry(key: side, value: uris) in kSideLibraries.entries)
      if (uris.any((uri) => uri.startsWith('package:$package/'))) side,
  ];

  return sides.length == 1 ? sides.single : FenceSide.either;
}

/// The side the MCP example at [path] is written for: that of the directory
/// under [kMcpExamplesDirectory] it is in.
///
/// Throws a [FormatException] for a file outside the directories of
/// [kMcpExampleSides]. Reading it for either side would let a name of the
/// other platform pass.
FenceSide sideOfMcpExample(String path) {
  final parts = path.substring(kMcpExamplesDirectory.length + 1).split('/');
  final side = parts.length > 1 ? kMcpExampleSides[parts.first] : null;
  if (side == null) {
    throw FormatException(
      '$path: an MCP example belongs in one of '
      '${kMcpExampleSides.keys.map((name) => '$name/').join(', ')} under '
      '$kMcpExamplesDirectory.',
    );
  }

  return side;
}

/// The `dart` fences of the MCP guide [markdown], each of the side its
/// heading states.
///
/// Throws a [FormatException] for a fence under no heading of
/// [kMcpGuideSides]. A guide shows both platforms in one file, so reading
/// such a fence for either side would let a name of the other platform pass.
List<DartFence> mcpGuideFencesOf(String markdown, {required String path}) {
  final fences = dartFencesOf(
    markdown,
    path: path,
    headingSides: kMcpGuideSides,
  );
  for (final fence in fences) {
    if (fence.side == FenceSide.either) {
      throw FormatException(
        '$path:${fence.line}: a dart fence of an MCP guide belongs under a '
        'heading that names its platform: '
        '${kMcpGuideSides.keys.join(', ')}.',
      );
    }
  }

  return fences;
}

/// The files of the package in [directory] that are read, sorted, relative
/// to [root]: those of [kPackageDocNames] at its top, and every `README.md`
/// under its [kPackageSourceDirectory].
List<String> packageDocsOf(String root, String directory) {
  final source = Directory(_join(root, '$directory/$kPackageSourceDirectory'));
  final prefix = _join(root, directory).length + 1;

  return [
    for (final name in kPackageDocNames)
      if (File(_join(root, '$directory/$name')).existsSync())
        '$directory/$name',
    if (source.existsSync())
      for (final entity in source.listSync(recursive: true, followLinks: false))
        if (entity is File && entity.uri.pathSegments.last == 'README.md')
          '$directory/${entity.path.substring(prefix).replaceAll(r'\', '/')}',
  ]..sort();
}

/// The directories under [kPackagesDirectory] that hold a package, sorted,
/// relative to [root].
List<String> _packageDirectories(String root) {
  final base = Directory(_join(root, kPackagesDirectory));
  if (!base.existsSync()) {
    throw const FormatException('$kPackagesDirectory: no such directory.');
  }

  final prefix = base.path.length + 1;

  return [
    for (final entity in base.listSync(followLinks: false))
      if (entity is Directory &&
          File('${entity.path}/pubspec.yaml').existsSync())
        '$kPackagesDirectory/${entity.path.substring(prefix)}',
  ]..sort();
}

String _join(String root, String path) => root == '.' ? path : '$root/$path';
