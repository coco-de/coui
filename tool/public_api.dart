#!/usr/bin/env dart

/// Public API surface of the published CoUI packages.
///
/// `coui_core`, `coui_flutter` and `coui_web` are published to pub.dev, and
/// every name their public libraries export is something a consumer can
/// depend on. This tool inventories those names and compares them with the
/// committed snapshots under `tool/test/public_api/`, so a name cannot become
/// public, or stop being public, without the change showing up in review as a
/// snapshot diff.
///
/// A public library is a `.dart` file under a package's `lib/` and outside
/// `lib/src/`. Its surface is:
///
///  * every public top-level name it declares or exports from its own
///    package, through any depth of `export` and `part` directives, with
///    `show` and `hide` applied;
///  * every library of another package or of the SDK that it re-exports,
///    recorded as the directive and not as names. What a dependency declares
///    is that dependency's surface. What is pinned here is that it is
///    re-exported, and with which `show` or `hide`.
///
/// The scan is textual. It resolves nothing and needs no dependency, so it
/// runs wherever `dart test` runs. It lexes each file, so comments and string
/// literals are skipped and a code sample inside a string is never read as a
/// declaration, and it fails on a top-level construct it does not recognise
/// instead of skipping it.
///
/// Usage:
///   dart run tool/public_api.dart            # summary
///   dart run tool/public_api.dart --check    # exit 1 when a snapshot is stale
///   dart run tool/public_api.dart --update   # rewrite the snapshots
library;

import 'dart:io';

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

/// Directory of each published package, relative to the repository root.
///
/// A package belongs here when its `pubspec.yaml` does not say
/// `publish_to: none`. `tool/test/public_api_test.dart` checks that the two
/// agree.
const List<String> kPublishedPackageDirectories = [
  'packages/coui_core',
  'packages/coui_flutter',
  'packages/coui_web',
];

/// Where the committed snapshots live, relative to the repository root.
const String kSnapshotDirectory = 'tool/test/public_api';

/// The command that rewrites the snapshots.
const String kUpdateCommand = 'dart run tool/public_api.dart --update';

/// The page that explains the snapshots to contributors.
const String kGuidePath = 'docs/contributing/public-api.md';

// ---------------------------------------------------------------------------
// CLI
// ---------------------------------------------------------------------------

void main(List<String> args) {
  exitCode = runPublicApi(args, out: stdout, err: stderr);
}

/// Runs the command line and returns its exit code: 0 when the snapshots are
/// current or were written, 1 when `--check` finds one stale, 2 when the tree
/// cannot be read, and 64 when [args] is not a known mode. A mistyped
/// `--check` must not fall through to the summary and pass.
int runPublicApi(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
  List<String> packageDirectories = kPublishedPackageDirectories,
}) {
  final mode = args.isEmpty ? null : args.first;
  if (args.length > 1 ||
      (mode != null && mode != '--check' && mode != '--update')) {
    err
      ..writeln('Unknown arguments: ${args.join(' ')}')
      ..writeln('Usage: dart run tool/public_api.dart [--check | --update]');

    return 64;
  }

  final List<LibrarySurface> surfaces;
  try {
    surfaces = collectSurfaces(
      root: root,
      packageDirectories: packageDirectories,
    );
  } on FormatException catch (error) {
    err.writeln('❌ ${error.message}');

    return 2;
  }

  switch (mode) {
    case '--update':
      final written = writeSnapshots(surfaces, root: root);
      out.writeln(
        'Wrote ${surfaces.length} snapshot(s) under $kSnapshotDirectory '
        '(${written.length} changed).',
      );
      for (final path in written) {
        out.writeln('  $path');
      }
    case '--check':
      final drift = [
        for (final surface in surfaces) ?describeDrift(surface, root: root),
        ...describeStraySnapshots(surfaces, root: root),
      ];
      if (drift.isNotEmpty) {
        drift.forEach(err.writeln);

        return 1;
      }
      out.writeln(
        '✅ public API: ${surfaces.length} libraries match their snapshots.',
      );
    default:
      for (final surface in surfaces) {
        out.writeln(
          '${surface.uri}: ${surface.names.length} names, '
          '${surface.reexports.length} re-export entries',
        );
      }
  }

  return 0;
}

// ---------------------------------------------------------------------------
// Declarations
// ---------------------------------------------------------------------------

/// What kind of top-level declaration a name belongs to.
enum DeclarationKind {
  /// `class` behind any modifiers, and a mixin application
  /// (`class A = B with C`).
  classDeclaration,

  /// `mixin`.
  mixinDeclaration,

  /// `enum`.
  enumDeclaration,

  /// A named `extension` on a type. An unnamed one declares no name.
  extensionDeclaration,

  /// `extension type`.
  extensionType,

  /// `typedef`, in either syntax.
  typeAlias,

  /// A function.
  function,

  /// A getter.
  getter,

  /// A setter.
  setter,

  /// A variable or constant.
  variable,
}

/// A named top-level declaration.
typedef TopLevelDeclaration = ({String name, DeclarationKind kind});

/// One `show` or `hide` clause of an `export` directive.
final class ExportCombinator {
  /// A `show` clause naming [names].
  const ExportCombinator.show(this.names) : isShow = true;

  /// A `hide` clause naming [names].
  const ExportCombinator.hide(this.names) : isShow = false;

  /// Whether this is `show`. Otherwise it is `hide`.
  final bool isShow;

  /// The names the clause lists.
  final Set<String> names;
}

/// An `export` directive.
final class ExportDirective {
  /// Creates a directive.
  const ExportDirective({
    required this.uri,
    this.configurations = const {},
    this.combinators = const [],
  });

  /// The URI exported when no condition holds.
  final String uri;

  /// The conditional alternatives, as condition to URI in source order:
  /// `export 'a.dart' if (dart.library.io) 'b.dart'` holds
  /// `{'dart.library.io': 'b.dart'}`.
  final Map<String, String> configurations;

  /// The `show` and `hide` clauses in source order.
  final List<ExportCombinator> combinators;
}

/// What one Dart file declares and which files it pulls in.
final class DartUnit {
  /// Creates a unit.
  const DartUnit({
    required this.declarations,
    required this.exports,
    required this.parts,
    required this.isPart,
  });

  /// Every named top-level declaration, private ones included, in source
  /// order. A getter and a setter of the same name are two entries.
  final List<TopLevelDeclaration> declarations;

  /// The `export` directives in source order.
  final List<ExportDirective> exports;

  /// The URIs of the `part` directives in source order.
  final List<String> parts;

  /// Whether the file is a part of another library (`part of`).
  final bool isPart;

  /// The public names the file declares.
  Set<String> get publicNames => {
    for (final declaration in declarations)
      if (!declaration.name.startsWith('_')) declaration.name,
  };
}

/// Parses the top level of a Dart file.
///
/// Throws a [FormatException] carrying the offset when the source is not
/// lexically well formed or holds a top-level construct this parser does not
/// know. A silent skip would be a name missing from the snapshot.
DartUnit parseUnit(String source) {
  final declarations = <TopLevelDeclaration>[];
  final exports = <ExportDirective>[];
  final parts = <String>[];
  var isPart = false;

  for (final chunk in _chunks(_lex(source), source)) {
    final tokens = _withoutMetadata(chunk.tokens, source);
    final first = tokens.first;

    if (first.isWord('export') && tokens.length > 1 && tokens[1].isString) {
      exports.add(_exportDirective(tokens, source));
      continue;
    }
    if (first.isWord('import') && tokens.length > 1 && tokens[1].isString) {
      continue;
    }
    if (first.isWord('part') && tokens.length > 1) {
      if (tokens[1].isString) {
        parts.add(_uriOf(tokens[1], source));
        continue;
      }
      if (tokens[1].isWord('of')) {
        isPart = true;
        continue;
      }
    }
    if (first.isWord('library') && (tokens.length == 1 || tokens[1].isWord())) {
      continue;
    }

    declarations.addAll(_declarationsOf(tokens, chunk.hasBody, source));
  }

  return DartUnit(
    declarations: declarations,
    exports: exports,
    parts: parts,
    isPart: isPart,
  );
}

// ---------------------------------------------------------------------------
// Lexer
// ---------------------------------------------------------------------------

enum _TokenKind { word, string, punctuation, group }

/// A piece of source outside comments. A `group` stands for a bracketed
/// run, from its opening bracket to the matching closing one.
final class _Token {
  const _Token(this.kind, this.text, this.offset, this.end);

  final _TokenKind kind;

  /// The identifier, keyword or number of a word, the single character of a
  /// punctuation mark, the opening bracket of a group, or the whole literal
  /// of a string.
  final String text;
  final int offset;
  final int end;

  bool get isString => kind == _TokenKind.string;

  bool isWord([String? value]) =>
      kind == _TokenKind.word && (value == null || text == value);

  bool isPunctuation(String value) =>
      kind == _TokenKind.punctuation && text == value;

  bool isGroup(String open) => kind == _TokenKind.group && text == open;
}

const int _kTab = 0x09;
const int _kLineFeed = 0x0A;
const int _kCarriageReturn = 0x0D;
const int _kSpace = 0x20;
const int _kDoubleQuote = 0x22;
const int _kDollar = 0x24;
const int _kSingleQuote = 0x27;
const int _kAsterisk = 0x2A;
const int _kSlash = 0x2F;
const int _kDigit0 = 0x30;
const int _kDigit9 = 0x39;
const int _kUpperA = 0x41;
const int _kUpperZ = 0x5A;
const int _kBackslash = 0x5C;
const int _kUnderscore = 0x5F;
const int _kLowerA = 0x61;
const int _kLowerR = 0x72;
const int _kLowerZ = 0x7A;
const int _kOpenBrace = 0x7B;
const int _kCloseBrace = 0x7D;

bool _isWhitespace(int c) =>
    c == _kSpace || c == _kLineFeed || c == _kTab || c == _kCarriageReturn;

bool _isQuote(int c) => c == _kSingleQuote || c == _kDoubleQuote;

bool _isWordChar(int c) =>
    (c >= _kLowerA && c <= _kLowerZ) ||
    (c >= _kUpperA && c <= _kUpperZ) ||
    (c >= _kDigit0 && c <= _kDigit9) ||
    c == _kUnderscore ||
    c == _kDollar;

/// Splits [source] into words, string literals and punctuation marks,
/// dropping whitespace and comments.
List<_Token> _lex(String source) {
  final tokens = <_Token>[];
  var start = 0;
  if (source.startsWith('#!')) {
    final lineEnd = source.indexOf('\n');
    start = lineEnd < 0 ? source.length : lineEnd;
  }
  _lexCode(source, start, tokens: tokens);

  return tokens;
}

/// Lexes code from [start]. With [insideInterpolation] it stops after the
/// `}` that closes a `${` and returns the offset past it; otherwise it runs
/// to the end of [source].
int _lexCode(
  String source,
  int start, {
  List<_Token>? tokens,
  bool insideInterpolation = false,
}) {
  var i = start;
  var braceDepth = 0;
  while (i < source.length) {
    final c = source.codeUnitAt(i);
    final next = i + 1 < source.length ? source.codeUnitAt(i + 1) : -1;

    if (_isWhitespace(c)) {
      i += 1;
    } else if (c == _kSlash && next == _kSlash) {
      final lineEnd = source.indexOf('\n', i);
      i = lineEnd < 0 ? source.length : lineEnd;
    } else if (c == _kSlash && next == _kAsterisk) {
      i = _skipBlockComment(source, i);
    } else if (_isQuote(c)) {
      final end = _skipString(source, i, i, raw: false);
      tokens?.add(_Token(_TokenKind.string, source.substring(i, end), i, end));
      i = end;
    } else if (c == _kLowerR && _isQuote(next)) {
      final end = _skipString(source, i, i + 1, raw: true);
      tokens?.add(_Token(_TokenKind.string, source.substring(i, end), i, end));
      i = end;
    } else if (_isWordChar(c)) {
      var end = i + 1;
      while (end < source.length && _isWordChar(source.codeUnitAt(end))) {
        end += 1;
      }
      tokens?.add(_Token(_TokenKind.word, source.substring(i, end), i, end));
      i = end;
    } else {
      if (insideInterpolation) {
        if (c == _kOpenBrace) braceDepth += 1;
        if (c == _kCloseBrace) {
          if (braceDepth == 0) return i + 1;
          braceDepth -= 1;
        }
      }
      tokens?.add(
        _Token(_TokenKind.punctuation, source.substring(i, i + 1), i, i + 1),
      );
      i += 1;
    }
  }
  if (insideInterpolation) {
    throw FormatException('Unterminated string interpolation', source, start);
  }

  return i;
}

/// The offset past the block comment that opens at [start]. Block comments
/// nest.
int _skipBlockComment(String source, int start) {
  var depth = 0;
  var i = start;
  while (i + 1 < source.length) {
    final c = source.codeUnitAt(i);
    final next = source.codeUnitAt(i + 1);
    if (c == _kSlash && next == _kAsterisk) {
      depth += 1;
      i += 2;
    } else if (c == _kAsterisk && next == _kSlash) {
      depth -= 1;
      i += 2;
      if (depth == 0) return i;
    } else {
      i += 1;
    }
  }
  throw FormatException('Unterminated block comment', source, start);
}

/// The offset past the string literal whose opening quote is at [quoteAt].
/// [start] is where the literal begins, which is the `r` of a raw string.
int _skipString(String source, int start, int quoteAt, {required bool raw}) {
  final quote = source.codeUnitAt(quoteAt);
  final isTriple =
      quoteAt + 2 < source.length &&
      source.codeUnitAt(quoteAt + 1) == quote &&
      source.codeUnitAt(quoteAt + 2) == quote;
  var i = quoteAt + (isTriple ? 3 : 1);
  while (i < source.length) {
    final c = source.codeUnitAt(i);
    if (!raw && c == _kBackslash) {
      i += 2;
    } else if (!raw &&
        c == _kDollar &&
        i + 1 < source.length &&
        source.codeUnitAt(i + 1) == _kOpenBrace) {
      i = _lexCode(source, i + 2, insideInterpolation: true);
    } else if (c == quote && !isTriple) {
      return i + 1;
    } else if (c == quote &&
        i + 2 < source.length &&
        source.codeUnitAt(i + 1) == quote &&
        source.codeUnitAt(i + 2) == quote) {
      return i + 3;
    } else if (c == _kLineFeed && !isTriple) {
      break;
    } else {
      i += 1;
    }
  }
  throw FormatException('Unterminated string literal', source, start);
}

// ---------------------------------------------------------------------------
// Top-level chunks
// ---------------------------------------------------------------------------

/// The tokens of one top-level directive or declaration, without the body of
/// a declaration that has one.
typedef _Chunk = ({List<_Token> tokens, bool hasBody});

const Map<String, String> _kClosingBracket = {'(': ')', '[': ']', '{': '}'};

/// Cuts the token stream into top-level chunks. A chunk ends at a `;`
/// outside brackets, or at the `}` of a declaration body: a `{` outside
/// brackets opens a body unless an `=` came before it, in which case it
/// belongs to an initializer or to an `=>` body and the chunk runs on to
/// its `;`.
List<_Chunk> _chunks(List<_Token> tokens, String source) {
  final chunks = <_Chunk>[];
  var current = <_Token>[];
  var hasAssignment = false;
  var i = 0;
  while (i < tokens.length) {
    final token = tokens[i];
    final closing = token.kind == _TokenKind.punctuation
        ? _kClosingBracket[token.text]
        : null;

    if (closing != null) {
      final close = _matchingClose(tokens, i, source);
      if (token.text == '{' && !hasAssignment) {
        if (current.isEmpty) {
          throw FormatException('Unexpected block', source, token.offset);
        }
        chunks.add((tokens: current, hasBody: true));
        current = <_Token>[];
      } else {
        current.add(
          _Token(_TokenKind.group, token.text, token.offset, tokens[close].end),
        );
      }
      i = close + 1;
    } else if (token.kind == _TokenKind.punctuation &&
        _kClosingBracket.containsValue(token.text)) {
      throw FormatException('Unbalanced bracket', source, token.offset);
    } else if (token.isPunctuation(';')) {
      if (current.isNotEmpty) chunks.add((tokens: current, hasBody: false));
      current = <_Token>[];
      hasAssignment = false;
      i += 1;
    } else {
      if (token.isPunctuation('=')) hasAssignment = true;
      current.add(token);
      i += 1;
    }
  }
  if (current.isNotEmpty) {
    throw FormatException(
      'Unterminated declaration',
      source,
      current.first.offset,
    );
  }

  return chunks;
}

/// The index of the bracket that closes the one at [open].
int _matchingClose(List<_Token> tokens, int open, String source) {
  final expected = <String>[];
  for (var i = open; i < tokens.length; i += 1) {
    final token = tokens[i];
    if (token.kind != _TokenKind.punctuation) continue;
    final closing = _kClosingBracket[token.text];
    if (closing != null) {
      expected.add(closing);
    } else if (_kClosingBracket.containsValue(token.text)) {
      if (expected.isEmpty || expected.removeLast() != token.text) {
        throw FormatException('Unbalanced bracket', source, token.offset);
      }
      if (expected.isEmpty) return i;
    }
  }
  throw FormatException('Unbalanced bracket', source, tokens[open].offset);
}

/// [tokens] without the annotations in front of the declaration.
List<_Token> _withoutMetadata(List<_Token> tokens, String source) {
  var i = 0;
  while (i < tokens.length && tokens[i].isPunctuation('@')) {
    i += 1;
    if (i >= tokens.length || !tokens[i].isWord()) break;
    i += 1;
    while (i + 1 < tokens.length &&
        tokens[i].isPunctuation('.') &&
        tokens[i + 1].isWord()) {
      i += 2;
    }
    if (i < tokens.length && tokens[i].isPunctuation('<')) {
      i = _afterTypeArguments(tokens, i, source);
    }
    // Arguments belong to the annotation only when nothing separates them
    // from its name. `@a (int, int) f()` annotates a record-typed function.
    if (i < tokens.length &&
        tokens[i].isGroup('(') &&
        tokens[i].offset == tokens[i - 1].end) {
      i += 1;
    }
  }
  if (i >= tokens.length) {
    throw FormatException(
      'Annotation without a declaration',
      source,
      tokens.first.offset,
    );
  }

  return tokens.sublist(i);
}

/// The index past the `>` that closes the `<` at [open].
int _afterTypeArguments(List<_Token> tokens, int open, String source) {
  var depth = 0;
  for (var i = open; i < tokens.length; i += 1) {
    if (tokens[i].isPunctuation('<')) depth += 1;
    if (tokens[i].isPunctuation('>')) {
      depth -= 1;
      if (depth == 0) return i + 1;
    }
  }
  throw FormatException(
    'Unbalanced type arguments',
    source,
    tokens[open].offset,
  );
}

// ---------------------------------------------------------------------------
// Directives
// ---------------------------------------------------------------------------

/// The value of a URI string literal.
String _uriOf(_Token token, String source) {
  final text = token.text;
  final isPlain =
      text.length >= 2 &&
      _isQuote(text.codeUnitAt(0)) &&
      text.codeUnitAt(text.length - 1) == text.codeUnitAt(0) &&
      !text.startsWith("'''") &&
      !text.startsWith('"""') &&
      !text.contains(r'$') &&
      !text.contains(r'\');
  if (!isPlain) {
    throw FormatException('Unsupported URI literal', source, token.offset);
  }

  return text.substring(1, text.length - 1);
}

ExportDirective _exportDirective(List<_Token> tokens, String source) {
  final uri = _uriOf(tokens[1], source);
  final configurations = <String, String>{};
  final combinators = <ExportCombinator>[];
  var i = 2;
  while (i < tokens.length) {
    final token = tokens[i];
    if (token.isWord('if') &&
        i + 2 < tokens.length &&
        tokens[i + 1].isGroup('(') &&
        tokens[i + 2].isString) {
      final condition = source
          .substring(tokens[i + 1].offset + 1, tokens[i + 1].end - 1)
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      configurations[condition] = _uriOf(tokens[i + 2], source);
      i += 3;
    } else if (token.isWord('show') || token.isWord('hide')) {
      final names = <String>{};
      i += 1;
      while (i < tokens.length && tokens[i].isWord()) {
        names.add(tokens[i].text);
        i += 1;
        if (i < tokens.length && tokens[i].isPunctuation(',')) i += 1;
        if (i < tokens.length &&
            (tokens[i].isWord('show') || tokens[i].isWord('hide'))) {
          break;
        }
      }
      if (names.isEmpty) {
        throw FormatException('Empty combinator', source, token.offset);
      }
      combinators.add(
        token.isWord('show')
            ? ExportCombinator.show(names)
            : ExportCombinator.hide(names),
      );
    } else {
      throw FormatException(
        'Unrecognised export directive',
        source,
        token.offset,
      );
    }
  }

  return ExportDirective(
    uri: uri,
    configurations: configurations,
    combinators: combinators,
  );
}

// ---------------------------------------------------------------------------
// Declaration headers
// ---------------------------------------------------------------------------

const Set<String> _kClassModifiers = {
  'abstract',
  'base',
  'final',
  'interface',
  'mixin',
  'sealed',
};

/// The names one top-level chunk declares. Only a variable declaration can
/// declare more than one, and an unnamed extension declares none.
List<TopLevelDeclaration> _declarationsOf(
  List<_Token> tokens,
  bool hasBody,
  String source,
) {
  Never unrecognised() => throw FormatException(
    'Unrecognised top-level declaration',
    source,
    tokens.first.offset,
  );

  TopLevelDeclaration named(int index, DeclarationKind kind) {
    if (index < 0 || index >= tokens.length || !tokens[index].isWord()) {
      unrecognised();
    }

    return (name: tokens[index].text, kind: kind);
  }

  final first = tokens.first;

  // class, mixin class and mixin, behind any run of modifiers. A run that
  // leads to neither keyword is something else (`final base = 1;`).
  var modifiers = 0;
  while (modifiers < tokens.length &&
      _kClassModifiers.contains(tokens[modifiers].text) &&
      tokens[modifiers].isWord()) {
    modifiers += 1;
  }
  if (modifiers < tokens.length && tokens[modifiers].isWord('class')) {
    return [
      named(
        _nameAfterConst(tokens, modifiers + 1),
        DeclarationKind.classDeclaration,
      ),
    ];
  }
  // `mixin` cannot name a type, so a word behind it is the name of a mixin,
  // also when the declaration ends in `;` instead of a body.
  if (modifiers > 0 &&
      tokens[modifiers - 1].isWord('mixin') &&
      modifiers < tokens.length &&
      tokens[modifiers].isWord()) {
    return [named(modifiers, DeclarationKind.mixinDeclaration)];
  }

  if (first.isWord('enum')) {
    return [named(_nameAfterConst(tokens, 1), DeclarationKind.enumDeclaration)];
  }

  if (first.isWord('extension') &&
      tokens.length > 1 &&
      !tokens[1].isGroup('(')) {
    return _extension(tokens, named, unrecognised);
  }

  if (first.isWord('typedef') && tokens.length > 1) {
    final assignment = tokens.indexWhere((t) => t.isPunctuation('='));
    if (assignment > 0) return [named(1, DeclarationKind.typeAlias)];
    if (!tokens.last.isGroup('(')) unrecognised();

    return [
      named(
        _nameBeforeParameters(tokens, tokens.length - 1),
        DeclarationKind.typeAlias,
      ),
    ];
  }

  return _member(tokens, hasBody, named, unrecognised);
}

List<TopLevelDeclaration> _extension(
  List<_Token> tokens,
  TopLevelDeclaration Function(int index, DeclarationKind kind) named,
  Never Function() unrecognised,
) {
  final second = tokens[1];
  // `extension type on(int it)` is an extension type called `on`, while
  // `extension type on int` is an extension called `type`.
  final isExtensionType =
      second.isWord('type') &&
      tokens.length > 2 &&
      tokens[2].isWord() &&
      !(tokens[2].isWord('on') && tokens.length > 3 && tokens[3].isWord());
  if (isExtensionType) {
    return [named(_nameAfterConst(tokens, 2), DeclarationKind.extensionType)];
  }
  // `extension on T` and `extension<T> on List<T>` declare no name.
  if (second.isPunctuation('<')) return const [];
  if (second.isWord('on') && !(tokens.length > 2 && tokens[2].isWord('on'))) {
    return const [];
  }
  if (!second.isWord()) unrecognised();

  return [named(1, DeclarationKind.extensionDeclaration)];
}

/// The index of the name that starts at [index]. A primary constructor may
/// put `const` in front of it: `class const Point(final int x)`.
int _nameAfterConst(List<_Token> tokens, int index) =>
    index < tokens.length && tokens[index].isWord('const') ? index + 1 : index;

/// The index of the name in front of the parameter list at [parameters],
/// stepping over a type parameter list between the two.
int _nameBeforeParameters(List<_Token> tokens, int parameters) {
  var i = parameters - 1;
  if (i >= 0 && tokens[i].isPunctuation('>')) {
    var depth = 0;
    for (; i >= 0; i -= 1) {
      if (tokens[i].isPunctuation('>')) depth += 1;
      if (tokens[i].isPunctuation('<')) {
        depth -= 1;
        if (depth == 0) break;
      }
    }
    i -= 1;
  }

  return i;
}

/// A function, getter, setter or variable declaration.
List<TopLevelDeclaration> _member(
  List<_Token> tokens,
  bool hasBody,
  TopLevelDeclaration Function(int index, DeclarationKind kind) named,
  Never Function() unrecognised,
) {
  final assignment = tokens.indexWhere((t) => t.isPunctuation('='));
  final isArrow =
      assignment >= 0 &&
      assignment + 1 < tokens.length &&
      tokens[assignment + 1].isPunctuation('>') &&
      tokens[assignment + 1].offset == tokens[assignment].end;
  var end = assignment < 0 ? tokens.length : assignment;

  // `async`, `async*` and `sync*` sit between a signature and its body. A
  // getter or a variable may itself be called `async`.
  if (hasBody || isArrow) {
    var modifier = end;
    if (modifier > 0 && tokens[modifier - 1].isPunctuation('*')) modifier -= 1;
    if (modifier > 0 &&
        (tokens[modifier - 1].isWord('async') ||
            tokens[modifier - 1].isWord('sync'))) {
      modifier -= 1;
      final isAfterParameters =
          modifier > 0 && tokens[modifier - 1].isGroup('(');
      final isAfterGetter =
          modifier > 1 &&
          tokens[modifier - 1].isWord() &&
          tokens[modifier - 2].isWord('get');
      if (isAfterParameters || isAfterGetter) end = modifier;
    }
  }
  if (end == 0) unrecognised();

  final last = tokens[end - 1];
  final hasCode = hasBody || isArrow;

  if (last.isGroup('(')) {
    // A function or a setter. A variable never ends in a parameter list,
    // and a function type ends in one only behind `Function`.
    if (assignment >= 0 && !isArrow) unrecognised();
    final name = _nameBeforeParameters(tokens, end - 1);
    if (name < 0 || !tokens[name].isWord() || tokens[name].isWord('Function')) {
      unrecognised();
    }
    final isSetter = name > 0 && tokens[name - 1].isWord('set');

    return [
      named(name, isSetter ? DeclarationKind.setter : DeclarationKind.function),
    ];
  }

  if (!last.isWord()) unrecognised();

  final isGetter = end > 1 && tokens[end - 2].isWord('get');
  if (isGetter && (hasCode || assignment < 0)) {
    return [named(end - 1, DeclarationKind.getter)];
  }
  if (hasCode) unrecognised();

  return _variables(tokens, end, named, unrecognised);
}

/// The variables of a declaration whose first declarator ends before [end]:
/// `final a = 1, b = 2;` declares two.
List<TopLevelDeclaration> _variables(
  List<_Token> tokens,
  int end,
  TopLevelDeclaration Function(int index, DeclarationKind kind) named,
  Never Function() unrecognised,
) {
  final names = <int>[];

  // Up to the first initializer every `<` opens type arguments, so a comma
  // outside them separates declarators: `Map<K, V> a, b;`.
  var depth = 0;
  var segmentStart = 0;
  for (var i = 0; i <= end; i += 1) {
    final isBoundary = i == end;
    if (!isBoundary && tokens[i].isPunctuation('<')) depth += 1;
    if (!isBoundary && tokens[i].isPunctuation('>')) depth -= 1;
    if (isBoundary || (depth == 0 && tokens[i].isPunctuation(','))) {
      final length = i - segmentStart;
      // The first declarator carries the type or `var` / `final` / `const`.
      if (length < (names.isEmpty ? 2 : 1)) unrecognised();
      if (names.isNotEmpty && length != 1) unrecognised();
      names.add(i - 1);
      segmentStart = i + 1;
    }
  }

  // Past an initializer a `<` may be a comparison, so a later declarator is
  // taken to be a name between a comma and `=`, `,` or the end.
  for (var i = end; i + 1 < tokens.length; i += 1) {
    if (!tokens[i].isPunctuation(',') || !tokens[i + 1].isWord()) continue;
    final isLast = i + 2 == tokens.length;
    if (isLast ||
        tokens[i + 2].isPunctuation(',') ||
        (tokens[i + 2].isPunctuation('=') &&
            !(i + 3 < tokens.length &&
                tokens[i + 3].isPunctuation('=') &&
                tokens[i + 3].offset == tokens[i + 2].end))) {
      names.add(i + 1);
    }
  }

  return [for (final index in names) named(index, DeclarationKind.variable)];
}

// ---------------------------------------------------------------------------
// Export graph
// ---------------------------------------------------------------------------

/// What a chain of `show` and `hide` clauses lets through.
final class NameFilter {
  /// A filter that lets every name through.
  const NameFilter.all() : shown = null, hidden = const {};

  const NameFilter._(this.shown, this.hidden);

  /// The filter of an `export` directive's clauses, applied in order.
  factory NameFilter.of(List<ExportCombinator> combinators) {
    var filter = const NameFilter.all();
    for (final combinator in combinators) {
      filter = combinator.isShow
          ? filter._show(combinator.names)
          : filter._hide(combinator.names);
    }

    return filter;
  }

  /// The only names let through, or null when every name not in [hidden]
  /// is.
  final Set<String>? shown;

  /// The names held back. Empty when [shown] is set.
  final Set<String> hidden;

  /// Whether [name] gets through.
  bool allows(String name) => shown?.contains(name) ?? !hidden.contains(name);

  /// Whether no name gets through.
  bool get allowsNothing => shown?.isEmpty ?? false;

  /// This filter followed by [outer].
  NameFilter then(NameFilter outer) {
    final outerShown = outer.shown;

    return outerShown == null ? _hide(outer.hidden) : _show(outerShown);
  }

  NameFilter _show(Set<String> names) {
    final current = shown;

    return NameFilter._(
      current == null ? names.difference(hidden) : current.intersection(names),
      const {},
    );
  }

  NameFilter _hide(Set<String> names) {
    final current = shown;

    return current == null
        ? NameFilter._(null, hidden.union(names))
        : NameFilter._(current.difference(names), const {});
  }
}

/// One thing a library exports: a name of its own package, or a library of
/// another package under a filter. [conditions] says under which export
/// conditions it is exported when that is not always.
final class _Export {
  const _Export.name(
    String this.name,
    this.kinds, [
    this.conditions = const [],
  ]) : uri = null,
       filter = const NameFilter.all();

  const _Export.library(
    String this.uri,
    this.filter, [
    this.conditions = const [],
  ]) : name = null,
       kinds = const {};

  final String? name;

  /// What declares [name]. A getter and a setter share one name.
  final Set<DeclarationKind> kinds;
  final String? uri;
  final NameFilter filter;
  final List<String> conditions;

  /// This export seen through [outer], or null when [outer] hides it.
  _Export? through(NameFilter outer) {
    final ownName = name;
    if (ownName != null) return outer.allows(ownName) ? this : null;
    final narrowed = filter.then(outer);

    return narrowed.allowsNothing
        ? null
        : _Export.library(uri!, narrowed, conditions);
  }

  _Export under(String condition) {
    final all = [...conditions, condition];
    final ownName = name;

    return ownName == null
        ? _Export.library(uri!, filter, all)
        : _Export.name(ownName, kinds, all);
  }

  /// The snapshot lines of this export. A filtered library takes one line
  /// for each name shown or hidden, so a change to the list is a one-line
  /// diff.
  Iterable<String> get lines sync* {
    final suffix = conditions.map((c) => ' [$c]').join();
    final ownName = name;
    if (ownName != null) {
      yield '$ownName$suffix';

      return;
    }
    final shown = filter.shown;
    if (shown != null) {
      yield* shown.map((n) => '$uri show $n$suffix');
    } else if (filter.hidden.isNotEmpty) {
      yield* filter.hidden.map((n) => '$uri hide $n$suffix');
    } else {
      yield '$uri$suffix';
    }
  }
}

/// The surface of one public library.
final class LibrarySurface {
  /// Creates a surface.
  const LibrarySurface({
    required this.uri,
    required this.snapshotPath,
    required this.names,
    required this.reexports,
    required this.kinds,
  });

  /// The `package:` URI consumers import.
  final String uri;

  /// Where the snapshot of this library lives, relative to the repository
  /// root.
  final String snapshotPath;

  /// The public names exported from the library's own package, sorted. A
  /// name exported only under some export conditions carries them in
  /// brackets.
  final List<String> names;

  /// The libraries re-exported from other packages or the SDK, sorted: the
  /// bare URI for a whole library, `<uri> show <name>` or
  /// `<uri> hide <name>` for a filtered one.
  final List<String> reexports;

  /// What declares each name of [names], by the name alone, without the
  /// export conditions [names] carries. The snapshots do not record this:
  /// it is for tools that treat one kind differently, such as a named
  /// extension, which is used through its members and not by its name.
  final Map<String, Set<DeclarationKind>> kinds;

  /// Every snapshot entry.
  Set<String> get entries => {...names, ...reexports};

  /// The snapshot file for this surface.
  String render() {
    final buffer = StringBuffer()
      ..writeln('# Public API of $uri')
      ..writeln('#')
      ..writeln('# Generated by tool/public_api.dart. Do not edit by hand:')
      ..writeln('#   $kUpdateCommand')
      ..writeln('# Each line is something consumers of the package can')
      ..writeln('# depend on. See $kGuidePath.')
      ..writeln()
      ..writeln('# Names exported from this package.');
    names.forEach(buffer.writeln);
    if (reexports.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('# Libraries re-exported from other packages.');
      reexports.forEach(buffer.writeln);
    }

    return buffer.toString();
  }
}

/// Collects the surface of every public library of the published packages
/// under [root], sorted by URI.
List<LibrarySurface> collectSurfaces({
  String root = '.',
  List<String> packageDirectories = kPublishedPackageDirectories,
}) {
  final surfaces = <LibrarySurface>[];
  for (final directory in packageDirectories) {
    final package = _Package.read(root, directory);
    for (final library in package.publicLibraries()) {
      final exports = package.exportsOf(library, const []);
      final names = <String>{};
      final reexports = <String>{};
      final kinds = <String, Set<DeclarationKind>>{};
      for (final export in exports) {
        (export.name == null ? reexports : names).addAll(export.lines);
        final name = export.name;
        if (name != null) (kinds[name] ??= {}).addAll(export.kinds);
      }
      final relative = library.substring(package.libPath.length + 1);
      final stem = relative.substring(0, relative.length - '.dart'.length);
      surfaces.add(
        LibrarySurface(
          uri: 'package:${package.name}/$relative',
          snapshotPath: '$kSnapshotDirectory/${package.name}/$stem.txt',
          names: names.toList()..sort(),
          reexports: reexports.toList()..sort(),
          kinds: kinds,
        ),
      );
    }
  }

  return surfaces..sort((a, b) => a.uri.compareTo(b.uri));
}

/// A package being inventoried, with the files read so far.
final class _Package {
  _Package._(this.root, this.name, this.libPath);

  factory _Package.read(String root, String directory) {
    final pubspec = File(_join(root, '$directory/pubspec.yaml'));
    final name = RegExp(
      r'^name:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec.readAsStringSync())?.group(1);
    if (name == null) {
      throw FormatException('No package name in ${pubspec.path}');
    }

    return _Package._(root, name, _normalize('$directory/lib'));
  }

  final String root;
  final String name;

  /// The package's `lib/`, relative to [root].
  final String libPath;

  final Map<String, DartUnit> _units = {};
  final Map<String, List<_Export>> _exports = {};

  /// The `.dart` libraries under `lib/` and outside `lib/src/`, sorted.
  List<String> publicLibraries() {
    final lib = Directory(_join(root, libPath));
    final prefix = _normalize(lib.path);
    final libraries = <String>[];
    for (final entity in lib.listSync(recursive: true, followLinks: false)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final relative = _normalize(entity.path).substring(prefix.length + 1);
      if (relative.startsWith('src/')) continue;
      final path = '$libPath/$relative';
      if (!_unit(path).isPart) libraries.add(path);
    }

    return libraries..sort();
  }

  DartUnit _unit(String path) => _units.putIfAbsent(path, () {
    final file = File(_join(root, path));
    if (!file.existsSync()) {
      throw FormatException('$path does not exist');
    }
    final source = file.readAsStringSync();
    try {
      return parseUnit(source);
    } on FormatException catch (error) {
      final offset = error.offset ?? 0;
      final line = '\n'.allMatches(source.substring(0, offset)).length + 1;
      throw FormatException('$path:$line: ${error.message}');
    }
  });

  /// The path of [uri] as written in [from], or null when it leaves the
  /// package.
  String? _resolve(String uri, String from) {
    if (uri.startsWith('package:$name/')) {
      return _normalize('$libPath/${uri.substring('package:$name/'.length)}');
    }
    if (uri.contains(':')) return null;
    final directory = from.substring(0, from.lastIndexOf('/'));

    return _normalize('$directory/$uri');
  }

  /// The public names [path] declares itself, parts included, each with
  /// what declares it.
  Map<String, Set<DeclarationKind>> _declared(String path) {
    final unit = _unit(path);
    final names = <String, Set<DeclarationKind>>{};
    for (final declaration in unit.declarations) {
      if (declaration.name.startsWith('_')) continue;
      (names[declaration.name] ??= {}).add(declaration.kind);
    }
    for (final part in unit.parts) {
      final partPath =
          _resolve(part, path) ??
          (throw FormatException('$path: part $part leaves the package'));
      // The language allows no directive but `part of` in a part file.
      // Should it come to allow an export there, nothing here follows it.
      if (_unit(partPath).exports.isNotEmpty) {
        throw FormatException('$partPath: export directive in a part file');
      }
      final inPart = _declared(partPath);
      for (final MapEntry(key: name, value: kinds) in inPart.entries) {
        (names[name] ??= {}).addAll(kinds);
      }
    }

    return names;
  }

  /// Everything the library at [path] exports.
  List<_Export> exportsOf(String path, List<String> importing) {
    final known = _exports[path];
    if (known != null) return known;
    if (importing.contains(path)) {
      throw FormatException(
        'Export cycle: ${[...importing, path].join(' -> ')}',
      );
    }
    final chain = [...importing, path];

    final result = <_Export>[
      for (final MapEntry(key: name, value: kinds) in _declared(path).entries)
        _Export.name(name, kinds),
    ];
    for (final directive in _unit(path).exports) {
      final filter = NameFilter.of(directive.combinators);
      final unconditional = _target(directive.uri, path, chain);
      var merged = unconditional;
      for (final MapEntry(key: condition, value: uri)
          in directive.configurations.entries) {
        merged = _mergeConditional(
          merged,
          _target(uri, path, chain),
          condition,
        );
      }
      result.addAll([
        for (final export in merged) ?export.through(filter),
      ]);
    }

    return _exports[path] = result;
  }

  /// What exporting [uri] from [from] brings in.
  List<_Export> _target(String uri, String from, List<String> chain) {
    final path = _resolve(uri, from);

    return path == null
        ? [_Export.library(uri, const NameFilter.all())]
        : exportsOf(path, chain);
  }

  /// [unconditional] with what differs when [condition] selects
  /// [alternative] instead: an export only one side has is marked with the
  /// condition under which it is there.
  List<_Export> _mergeConditional(
    List<_Export> unconditional,
    List<_Export> alternative,
    String condition,
  ) {
    Set<String> linesOf(List<_Export> exports) => {
      for (final export in exports) ...export.lines,
    };
    final unconditionalLines = linesOf(unconditional);
    final alternativeLines = linesOf(alternative);

    return [
      for (final export in unconditional)
        if (export.lines.every(alternativeLines.contains))
          export
        else
          export.under('not if $condition'),
      for (final export in alternative)
        if (!export.lines.every(unconditionalLines.contains))
          export.under('only if $condition'),
    ];
  }
}

// ---------------------------------------------------------------------------
// Snapshots
// ---------------------------------------------------------------------------

/// The entries of the snapshot text [content]: its lines without blank lines
/// and `#` comments.
Set<String> parseSnapshot(String content) => {
  for (final line in content.split('\n'))
    if (line.trim().isNotEmpty && !line.startsWith('#')) line.trim(),
};

/// What is wrong with the snapshot of [surface], or null when it is
/// current.
String? describeDrift(LibrarySurface surface, {String root = '.'}) {
  final file = File(_join(root, surface.snapshotPath));
  if (!file.existsSync()) {
    return '❌ ${surface.uri} has no snapshot at ${surface.snapshotPath}.\n'
        '   Every public library is pinned. Create it with:\n'
        '     $kUpdateCommand';
  }
  final content = _readText(file);
  final recorded = parseSnapshot(content);
  final current = surface.entries;
  final added = current.difference(recorded).toList()..sort();
  final removed = recorded.difference(current).toList()..sort();
  if (added.isEmpty && removed.isEmpty) {
    return content == surface.render()
        ? null
        : '❌ ${surface.snapshotPath} lists the right entries but is not in '
              'the generated form.\n'
              '   Rewrite it with:\n'
              '     $kUpdateCommand';
  }

  return [
    '❌ The public API of ${surface.uri} changed.',
    if (added.isNotEmpty) ...[
      '   Now exported, not in the snapshot (${added.length}):',
      for (final entry in added) '     + $entry',
    ],
    if (removed.isNotEmpty) ...[
      '   In the snapshot, no longer exported (${removed.length}):',
      for (final entry in removed) '     - $entry',
    ],
    '   An added line is something consumers can now depend on, and a',
    '   removed line breaks whoever used it. If the change is intended,',
    '   update ${surface.snapshotPath} with:',
    '     $kUpdateCommand',
    '   See $kGuidePath.',
  ].join('\n');
}

/// One message for each snapshot file that belongs to no public library.
List<String> describeStraySnapshots(
  List<LibrarySurface> surfaces, {
  String root = '.',
}) {
  final expected = {for (final surface in surfaces) surface.snapshotPath};

  return [
    for (final path in _snapshotFiles(root))
      if (!expected.contains(path))
        [
          '❌ $path belongs to no public library.',
          '   Remove it with:',
          '     $kUpdateCommand',
        ].join('\n'),
  ];
}

/// Writes the snapshot of each surface and deletes snapshot files that
/// belong to no surface. Returns the paths written or deleted.
List<String> writeSnapshots(
  List<LibrarySurface> surfaces, {
  String root = '.',
}) {
  final changed = <String>[];
  for (final surface in surfaces) {
    final file = File(_join(root, surface.snapshotPath));
    final content = surface.render();
    if (file.existsSync() && _readText(file) == content) continue;
    file
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
    changed.add(surface.snapshotPath);
  }
  final expected = {for (final surface in surfaces) surface.snapshotPath};
  for (final path in _snapshotFiles(root)) {
    if (expected.contains(path)) continue;
    File(_join(root, path)).deleteSync();
    changed.add(path);
  }

  return changed;
}

/// The text of [file] with `\n` line endings, however Git checked it out.
String _readText(File file) => file.readAsStringSync().replaceAll('\r\n', '\n');

/// The snapshot files under [root], relative to it, sorted. Links are not
/// followed: [writeSnapshots] deletes from this list, and must not reach
/// into another directory.
List<String> _snapshotFiles(String root) {
  final directory = Directory(_join(root, kSnapshotDirectory));
  if (!directory.existsSync()) return const [];
  final prefix = _normalize(directory.path);

  return [
    for (final entity in directory.listSync(
      recursive: true,
      followLinks: false,
    ))
      if (entity is File && entity.path.endsWith('.txt'))
        [
          kSnapshotDirectory,
          _normalize(entity.path).substring(prefix.length + 1),
        ].join('/'),
  ]..sort();
}

// ---------------------------------------------------------------------------
// Paths
// ---------------------------------------------------------------------------

String _join(String root, String path) =>
    root == '.' ? path : '${_normalize(root, keepRoot: true)}/$path';

/// Collapses `.` and `..` segments so two spellings of a path compare equal.
String _normalize(String path, {bool keepRoot = false}) {
  final parts = <String>[];
  for (final segment in path.replaceAll(r'\', '/').split('/')) {
    if (segment == '.' || segment.isEmpty) continue;
    if (segment == '..' && parts.isNotEmpty && parts.last != '..') {
      parts.removeLast();
    } else {
      parts.add(segment);
    }
  }
  final joined = parts.join('/');

  return keepRoot && path.startsWith('/') ? '/$joined' : joined;
}
