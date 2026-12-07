// Ratchet: public names a published package exports and nothing in the
// monorepo consumes.
//
// The de-prefix sweep removed public top-level symbols that the barrels
// re-exported yet nothing referenced: dead public leftover (a `Co`-prefixed
// twin, an orphaned helper). This guard keeps that cleanup from regrowing. It
// takes the names each published package exports from the inventory of
// `tool/public_api.dart`, then fails when a name that is used nowhere in the
// monorepo appears that is not already in the frozen baseline
// (`tool/exported_consumers_baseline.txt`). Net-new 0; the baseline only
// shrinks as real dead exports get deleted.
//
// The inventory is the one the public API snapshots are written from, so the
// guard sees what a consumer of the package sees: an `export` directive that
// runs over several lines, an export nested inside `lib/src/`, a declaration
// in a `part` file, with `show` and `hide` applied at every step.
//
// "Consumer" means a USE site: an occurrence of the name on a line that is
// not its own declaration header or a constructor of it, outside `export`
// directives and outside the public libraries. So a public type that only its
// own file refers to (a `CoreXxxVariantStyle` named by its own
// `defaultsByVariant` map) counts as consumed and is NOT flagged. Only a name
// declared and then referenced nowhere at all is dead leftover.
//
// Scope notes (intentional, conservative: the scan over-counts consumers so
// the gate never false-fails, and only misses a dead name that shares its
// spelling with something else):
//   * what a package re-exports from another package or the SDK is not its
//     own surface and is skipped;
//   * comments and strings count as uses (safe direction);
//   * a named `extension` is used through its members and not by its name,
//     so it is left out. An `extension type` is a type and is kept.
//
// Usage:
//   dart run tool/check_exported_consumers.dart           # list current set
//   dart run tool/check_exported_consumers.dart --ci      # fail on net-new
//   dart run tool/check_exported_consumers.dart --update  # rewrite baseline
import 'dart:io';

import 'public_api.dart';

/// Where the accepted names live, relative to the repository root.
const String kExportedConsumersBaselinePath =
    'tool/exported_consumers_baseline.txt';

/// The command that rewrites the baseline.
const String kExportedConsumersUpdateCommand =
    'dart run tool/check_exported_consumers.dart --update';

/// Directories whose `.dart` files count as potential consumers.
const List<String> kConsumerScanRoots = [
  'packages',
  'docs_core',
  'docs_site',
  'app',
  'tool',
];

final _identifier = RegExp(r'[A-Za-z_$][A-Za-z0-9_$]*');

/// An `export` directive, over as many lines as it takes.
final _exportDirective = RegExp(r'^export\s[^;]*;', multiLine: true);

void main(List<String> args) {
  exitCode = runExportedConsumers(args);
}

/// Runs the command line and returns its exit code: 0 when the set was
/// listed or written or holds nothing net-new, 1 when `--ci` finds a net-new
/// name, 2 when the tree cannot be read, and 64 when [args] is not a known
/// mode. A mistyped `--ci` must not fall through to the listing and pass.
int runExportedConsumers(
  List<String> args, {
  String root = '.',
  List<String> packageDirectories = kPublishedPackageDirectories,
  List<String> scanRoots = kConsumerScanRoots,
  StringSink? out,
  StringSink? err,
}) {
  final output = out ?? stdout;
  final errors = err ?? stderr;
  const modes = {'--ci', '--update'};
  if (args.length > 1 || (args.isNotEmpty && !modes.contains(args.first))) {
    errors.writeln(
      'Usage: dart run tool/check_exported_consumers.dart [--ci | --update]',
    );

    return 64;
  }

  final List<String> current;
  try {
    current = unconsumedExports(
      root: root,
      packageDirectories: packageDirectories,
      scanRoots: scanRoots,
    );
  } on FormatException catch (error) {
    errors.writeln('❌ exported-0 ratchet: ${error.message}');

    return 2;
  }
  final baselineFile = File(_join(root, kExportedConsumersBaselinePath));

  switch (args.firstOrNull) {
    case null:
      output.writeln('Exported-but-0-consumer symbols: ${current.length}');
      for (final entry in current) {
        output.writeln('  $entry');
      }
    case '--update':
      baselineFile.writeAsStringSync('${current.join('\n')}\n');
      output.writeln(
        'Wrote baseline (${current.length}) → '
        '$kExportedConsumersBaselinePath',
      );
    default:
      final baseline = _readBaseline(baselineFile);
      final netNew = current.where((e) => !baseline.contains(e)).toList();
      final removed = baseline.where((e) => !current.contains(e)).length;
      if (netNew.isNotEmpty) {
        errors.writeln(
          '❌ exported-0 ratchet: ${netNew.length} net-new dead public '
          'export(s):',
        );
        for (final entry in netNew) {
          errors.writeln('     $entry');
        }
        errors.writeln(
          '   A published package exports this public symbol but nothing in\n'
          '   the monorepo consumes it. Either wire/use it, stop exporting\n'
          '   it, or (if it is genuinely external-only API) run\n'
          '     $kExportedConsumersUpdateCommand\n'
          '   to accept it into the baseline.',
        );

        return 1;
      }
      output.writeln(
        '✅ exported-0 ratchet: ${current.length} '
        '(baseline ${baseline.length}, no net-new).',
      );
      if (removed > 0) {
        output.writeln(
          '   ℹ $removed baseline entr${removed == 1 ? 'y is' : 'ies are'} '
          'now consumed/removed — run --update to shrink the baseline.',
        );
      }
  }

  return 0;
}

/// The public names the packages in [packageDirectories] export and nothing
/// under [scanRoots] uses, as sorted `package::Name` entries.
///
/// Throws a [FormatException] when the inventory cannot read a package.
List<String> unconsumedExports({
  String root = '.',
  List<String> packageDirectories = kPublishedPackageDirectories,
  List<String> scanRoots = kConsumerScanRoots,
}) {
  // 1. What each package exports, and the libraries that export it.
  final exported = <String, Set<String>>{};
  final publicLibraries = <String>{};
  final surfaces = collectSurfaces(
    root: root,
    packageDirectories: packageDirectories,
  );
  for (final surface in surfaces) {
    final package = Uri.parse(surface.uri).pathSegments.first;
    final names = exported[package] ??= {};
    for (final MapEntry(key: name, value: kinds) in surface.kinds.entries) {
      if (!_isPlainExtension(kinds)) names.add(name);
    }
    for (final directory in packageDirectories) {
      if (directory.endsWith('/$package') || directory == package) {
        final file = Uri.parse(surface.uri).pathSegments.skip(1).join('/');
        publicLibraries.add(_normalize('$directory/lib/$file'));
      }
    }
  }

  // 2. Which of them have at least one use site.
  final candidates = {for (final names in exported.values) ...names};
  final consumed = _consumedSymbols(
    candidates,
    publicLibraries,
    root: root,
    scanRoots: scanRoots,
  );

  // 3. A name is dead leftover when it is exported and never used.
  return [
    for (final MapEntry(key: package, value: names) in exported.entries)
      for (final name in names)
        if (!consumed.contains(name)) '$package::$name',
  ]..sort();
}

/// A plain named `extension X on Y` is consumed through its members, not its
/// name, so a search for the name cannot see whether it is used.
bool _isPlainExtension(Set<DeclarationKind> kinds) =>
    kinds.length == 1 && kinds.single == DeclarationKind.extensionDeclaration;

final _typeRe = RegExp(
  r'^(?:abstract\s+|final\s+|base\s+|sealed\s+|interface\s+|mixin\s+)*'
  r'(?:class|enum|mixin|extension\s+type|extension|typedef)\s+([A-Za-z_]\w*)',
);
final _getterRe = RegExp(r'^[\w<>,?\s]+\bget\s+([A-Za-z_]\w*)');
final _varRe = RegExp(
  r'^(?:const|final)\s+(?:[\w<>,?\s]+\s+)?([A-Za-z_]\w*)\s*=',
);
final _fnRe = RegExp(r'^[\w<>,?\s]+\s+([A-Za-z_]\w*)\s*(?:<[^>]*>\s*)?\(');

/// The declared name if [line] is a top-level declaration header, else null.
///
/// A top-level function, getter or variable starts in column 0, and the
/// formatter keeps it there, so an indented line is never one: `return
/// resolve(` inside a body reads like a function header once its indentation
/// is gone. A type is different. `class`, `enum`, `mixin` and `typedef` in
/// front of a name declare it wherever the line starts, and the only indented
/// ones are source samples in a string or a comment, which are not uses.
String? _declNameOf(String line) {
  if (line.isEmpty) return null;
  final isIndented = line.startsWith(' ') || line.startsWith('\t');
  final name = isIndented
      ? _typeRe.firstMatch(line.trimLeft())?.group(1)
      : _typeRe.firstMatch(line)?.group(1) ??
            _getterRe.firstMatch(line)?.group(1) ??
            _varRe.firstMatch(line)?.group(1) ??
            _fnRe.firstMatch(line)?.group(1);
  if (name == null || _kKeywords.contains(name)) return null;

  return name;
}

const _kKeywords = {
  'get',
  'set',
  'class',
  'enum',
  'mixin',
  'extension',
  'typedef',
  'on',
  'extends',
  'implements',
  'with',
  'return',
  'final',
  'const',
  'void',
  'if',
  'for',
  'while',
  'switch',
  'late',
  'static',
  'external',
  'type',
};

/// The subset of [candidates] that have at least one USE occurrence under
/// [scanRoots]: an identifier hit on a line that is not a declaration header
/// or constructor for that symbol, outside `export` directives and outside
/// [publicLibraries].
Set<String> _consumedSymbols(
  Set<String> candidates,
  Set<String> publicLibraries, {
  required String root,
  required List<String> scanRoots,
}) {
  final consumed = <String>{};
  final prefix = _normalize(root);
  for (final scanRoot in scanRoots) {
    final dir = Directory(_join(root, scanRoot));
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true, followLinks: false)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      var path = _normalize(entity.path);
      if (prefix.isNotEmpty && path.startsWith('$prefix/')) {
        path = path.substring(prefix.length + 1);
      }
      if (path.contains('/.dart_tool/') || path.contains('/build/')) continue;
      // A public library is exports and what describes them.
      if (publicLibraries.contains(path)) continue;
      // An export directive names a symbol without using it.
      final lines = entity
          .readAsStringSync()
          .replaceAll(_exportDirective, '')
          .split('\n');
      // A constructor is declared in the file that declares its class, so a
      // line that starts with the name is one only there. Anywhere else it
      // is a call or a pattern: `CoreFoldRotation(:final radians) =>`.
      final declaredHere = {
        for (final line in lines) ?_declNameOf(line.trimRight()),
      };
      for (final line in lines) {
        for (final match in _identifier.allMatches(line)) {
          final name = match[0]!;
          if (!candidates.contains(name) || consumed.contains(name)) continue;
          if (_declNameOf(line.trimRight()) == name) continue;
          if (declaredHere.contains(name) && _isConstructorOf(line, name)) {
            continue;
          }
          consumed.add(name);
        }
      }
    }
  }

  return consumed;
}

final _ctorTail = RegExp(
  r'^(?:const\s+|factory\s+)?[A-Za-z_]\w*(?:\.\w+)?\s*\(',
);
final _ctorName = RegExp(r'^(?:const\s+|factory\s+)?([A-Za-z_]\w*)');

/// Whether [line] opens a constructor of the class [name]:
/// `[const|factory] Name[.named](`.
///
/// Only a class has one, and a class name starts with an upper-case letter.
/// Without that gate a top-level function whose only calls open a line
/// (`buildPhoneFlagBackground(...)` as a list element) would be read as its
/// own constructor and flagged as a dead export.
bool _isConstructorOf(String line, String name) {
  final stripped = line.trimLeft();
  final isPlausibleConstructorName =
      name.isNotEmpty && name[0].toUpperCase() == name[0];
  if (!isPlausibleConstructorName) return false;
  if (!stripped.startsWith(name) &&
      !stripped.startsWith('const $name') &&
      !stripped.startsWith('factory $name')) {
    return false;
  }

  return _ctorTail.hasMatch(stripped) &&
      _ctorName.firstMatch(stripped)!.group(1) == name;
}

Set<String> _readBaseline(File file) {
  if (!file.existsSync()) return {};

  return file
      .readAsLinesSync()
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toSet();
}

String _join(String root, String path) =>
    root == '.' || root.isEmpty ? path : '$root/$path';

/// Collapses `a/b/../c` and `./` segments to a stable comparable path.
String _normalize(String path) {
  final parts = <String>[];
  for (final segment in path.split('/')) {
    if (segment == '.' || segment.isEmpty) continue;
    if (segment == '..') {
      if (parts.isNotEmpty) parts.length -= 1;
    } else {
      parts.add(segment);
    }
  }

  return parts.join('/');
}
