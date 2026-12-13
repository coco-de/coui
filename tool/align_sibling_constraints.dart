#!/usr/bin/env dart

/// Raises the constraints between released packages that a release leaves
/// behind.
///
/// Release Please (`release-type: dart`) raises the `version:` of each
/// package it releases and nothing else. When a release takes `coui_core` to
/// the next 0.x minor, `coui_core: ^0.200.0` in `coui_flutter` and `coui_web`
/// no longer allows the `coui_core` beside it. Merged as it is, the release
/// stops the workspace from resolving on `main`, and the platform packages
/// published from it resolve against the older `coui_core`.
///
/// This tool reads every `pubspec.yaml` the repository tracks. In its
/// `dependencies`, `dev_dependencies` and `dependency_overrides`, a `^x.y.z`
/// written on the line of a package that Release Please releases
/// ([kReleaseConfigPath]) has to allow that package's `version:` in the same
/// tree. One that does not is raised to `^<version>`. One that allows it stays
/// as it is, so a patch release keeps the lower bound, as the releases before
/// this tool did.
///
/// The Release workflow runs it on the release branch before the workspace
/// resolves, which is why it reads text and imports only `dart:` libraries.
/// A constraint in any other form is left to `flutter pub get
/// --no-example --enforce-lockfile`, which the workflow runs next.
///
/// Usage:
///   dart tool/align_sibling_constraints.dart          # raise, one line each
///   dart tool/align_sibling_constraints.dart --check  # exit 1 when one lags
library;

import 'dart:convert';
import 'dart:io';

/// The Release Please configuration whose `packages` are released together.
const String kReleaseConfigPath = 'release-please-config.json';

/// The pubspec sections whose entries are read.
const Set<String> kDependencySections = {
  'dependencies',
  'dev_dependencies',
  'dependency_overrides',
};

void main(List<String> args) {
  exitCode = runAlignSiblingConstraints(args, out: stdout, err: stderr);
}

/// Runs the command line and returns its exit code: 0 when every constraint
/// allows its package's version, after raising those that did not; 1 when
/// `--check` finds one to raise, or a constraint asks for more than its
/// package's version; 2 when an input cannot be read; 64 for an unknown
/// argument.
int runAlignSiblingConstraints(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
}) {
  final unknown = [
    for (final arg in args)
      if (arg != '--check') arg,
  ];
  if (unknown.isNotEmpty) {
    err
      ..writeln('Unknown arguments: ${unknown.join(' ')}')
      ..writeln('Usage: dart tool/align_sibling_constraints.dart [--check]');

    return 64;
  }
  final check = args.contains('--check');

  final Map<String, String> versions;
  final List<String> pubspecs;
  try {
    versions = releasedVersions(root: root);
    pubspecs = trackedPubspecs(root: root);
  } on FormatException catch (error) {
    err.writeln('❌ ${error.message}');

    return 2;
  }

  final raised = <String>[];
  final problems = <String>[];
  for (final path in pubspecs) {
    final file = File('$root/$path');
    final text = file.readAsStringSync();
    final alignment = alignPubspec(text, versions);
    raised.addAll([for (final change in alignment.raised) '$path: $change']);
    problems.addAll([
      for (final problem in alignment.problems) '$path: $problem',
    ]);
    if (!check && alignment.text != text) {
      file.writeAsStringSync(alignment.text);
    }
  }

  final verb = check ? 'lags' : 'raised';
  for (final line in raised) {
    out.writeln('$verb $line');
  }
  if (problems.isNotEmpty) {
    problems.forEach(err.writeln);
    err.writeln(
      '❌ ${problems.length} constraint(s) cannot be raised to the version '
      'beside them.',
    );

    return 1;
  }
  if (check && raised.isNotEmpty) {
    err.writeln(
      '❌ ${raised.length} constraint(s) do not allow the version beside them. '
      'Run dart tool/align_sibling_constraints.dart.',
    );

    return 1;
  }
  out.writeln(
    '✅ sibling constraints: ${raised.length} raised, '
    '${pubspecs.length} pubspecs read, released packages '
    '${versions.entries.map((e) => '${e.key} ${e.value}').join(', ')}.',
  );

  return 0;
}

/// The `version:` of each package [kReleaseConfigPath] releases, by package
/// name.
Map<String, String> releasedVersions({String root = '.'}) {
  final config = File('$root/$kReleaseConfigPath');
  if (!config.existsSync()) {
    throw FormatException('$kReleaseConfigPath not found under $root');
  }
  final decoded = jsonDecode(config.readAsStringSync());
  final packages = decoded is Map<String, Object?> ? decoded['packages'] : null;
  if (packages is! Map<String, Object?> || packages.isEmpty) {
    throw const FormatException('$kReleaseConfigPath lists no packages');
  }

  return {
    for (final path in packages.keys) ..._nameAndVersion(root, path),
  };
}

Map<String, String> _nameAndVersion(String root, String path) {
  final pubspec = File('$root/$path/pubspec.yaml');
  if (!pubspec.existsSync()) {
    throw FormatException('$path/pubspec.yaml not found');
  }
  String? field(String key) => RegExp(
    '^$key:[ \\t]*[\'"]?([^\\s\'"#]+)',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync())?[1];
  final name = field('name');
  final version = field('version');
  if (name == null || version == null || _Version.tryParse(version) == null) {
    throw FormatException('$path/pubspec.yaml has no name and version');
  }

  return {name: version};
}

/// The `pubspec.yaml` files git tracks under [root], as paths relative to it.
/// A symbolic link is skipped: it is read through the file it points to.
List<String> trackedPubspecs({String root = '.'}) {
  final result = Process.runSync('git', [
    'ls-files',
    '-z',
    '--',
    ':(glob)**/pubspec.yaml',
  ], workingDirectory: root);
  if (result.exitCode != 0) {
    throw FormatException('git ls-files failed: ${result.stderr}');
  }

  return [
    for (final path in (result.stdout as String).split('\u0000'))
      if (path.isNotEmpty &&
          !FileSystemEntity.isLinkSync('$root/$path') &&
          File('$root/$path').existsSync())
        path,
  ]..sort();
}

/// What [alignPubspec] made of one pubspec.
class PubspecAlignment {
  /// Creates the result of aligning one pubspec.
  const PubspecAlignment({
    required this.text,
    required this.raised,
    required this.problems,
  });

  /// The pubspec with each lagging constraint raised.
  final String text;

  /// One line for each raised constraint.
  final List<String> raised;

  /// One line for each constraint that asks for more than the version beside
  /// it. Raising cannot align it.
  final List<String> problems;
}

/// A top-level key, which starts a section.
final RegExp _sectionLine = RegExp(r'^([A-Za-z_][A-Za-z0-9_]*)[ \t]*:');

/// An entry written as `name: ^x.y.z`, with the quotes and comment it has.
final RegExp _entryLine = RegExp(
  r'''^([ \t]+)([a-z_][a-z0-9_]*)([ \t]*:[ \t]*)(['"]?)\^'''
  r'''([0-9A-Za-z.+-]+)\4([ \t]*(?:#.*)?\r?)$''',
);

/// Raises each `^x.y.z` in the dependency sections of [pubspec] that does not
/// allow the version [versions] gives its package. A package [versions] does
/// not list is not read, and nothing else in [pubspec] changes.
PubspecAlignment alignPubspec(String pubspec, Map<String, String> versions) {
  final lines = pubspec.split('\n');
  final raised = <String>[];
  final problems = <String>[];
  String? section;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final top = _sectionLine.firstMatch(line);
    if (top != null) {
      section = top[1];
      continue;
    }
    if (!kDependencySections.contains(section)) continue;

    final entry = _entryLine.firstMatch(line);
    final name = entry?[2];
    final version = versions[name];
    if (entry == null || name == null || version == null) continue;

    final written = entry[5]!;
    final minimum = _Version.tryParse(written);
    final current = _Version.tryParse(version)!;
    if (minimum == null) {
      problems.add('$name: cannot read the version of ^$written');
      continue;
    }
    if (allowsCaret(minimum: written, version: version)) continue;
    if (current.compareTo(minimum) < 0) {
      problems.add('$name: ^$written asks for more than $name $version');
      continue;
    }
    final quote = entry[4]!;
    lines[i] = '${entry[1]}$name${entry[3]}$quote^$version$quote${entry[6]}';
    raised.add('$name ^$written → ^$version ($name $version)');
  }

  return PubspecAlignment(
    text: lines.join('\n'),
    raised: raised,
    problems: problems,
  );
}

/// Whether `^[minimum]` allows [version], as pub reads a caret constraint:
/// at least [minimum], and below the first pre-release of its next breaking
/// version.
bool allowsCaret({required String minimum, required String version}) {
  final low = _Version.parse(minimum);
  final value = _Version.parse(version);

  return value.compareTo(low) >= 0 &&
      value.compareTo(low.nextBreaking.firstPreRelease) < 0;
}

/// A semantic version, as far as comparing pubspec versions needs it.
class _Version implements Comparable<_Version> {
  const _Version(this.major, this.minor, this.patch, this.preRelease);

  static final RegExp _pattern = RegExp(
    r'^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
    r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$',
  );

  static _Version parse(String text) =>
      tryParse(text) ?? (throw FormatException('Not a version: $text'));

  static _Version? tryParse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;

    return _Version(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
      match[4]?.split('.') ?? const [],
    );
  }

  final int major;
  final int minor;
  final int patch;

  /// The dot-separated identifiers after `-`; empty for a release.
  final List<String> preRelease;

  /// The version a caret constraint stops below: the next major, or the next
  /// minor while the major is 0.
  _Version get nextBreaking => major == 0
      ? _Version(0, minor + 1, 0, const [])
      : _Version(major + 1, 0, 0, const []);

  /// The lowest pre-release of this version.
  _Version get firstPreRelease => _Version(major, minor, patch, const ['0']);

  @override
  int compareTo(_Version other) {
    for (final (a, b) in [
      (major, other.major),
      (minor, other.minor),
      (patch, other.patch),
    ]) {
      if (a != b) return a.compareTo(b);
    }
    if (preRelease.isEmpty || other.preRelease.isEmpty) {
      return other.preRelease.length.sign - preRelease.length.sign;
    }
    for (var i = 0; i < preRelease.length && i < other.preRelease.length; i++) {
      final a = preRelease[i];
      final b = other.preRelease[i];
      if (a == b) continue;
      final x = int.tryParse(a);
      final y = int.tryParse(b);
      if (x != null && y != null) return x.compareTo(y);
      // A numeric identifier sorts before an alphanumeric one.
      if (x != null) return -1;
      if (y != null) return 1;

      return a.compareTo(b);
    }

    return preRelease.length.compareTo(other.preRelease.length);
  }
}
