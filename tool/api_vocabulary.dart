#!/usr/bin/env dart

/// Cross-component API vocabulary: inventory and ratchet.
///
/// Components name the same concept in different ways: `open` and `expanded`,
/// `value` and `checked`, `onChanged` and `onToggle`. Each name is defensible
/// on its own, and together they make the next parameter name a guess.
/// `docs/contributing/api-vocabulary.md` writes down one name for each
/// concept where the kit already agrees with itself, and this tool keeps new
/// public parameters to it.
///
/// What it reads: the public constructors of every exported component class
/// of `coui_flutter` and `coui_web`. A class is exported when the public API
/// snapshot of its package (`tool/test/public_api/`) holds its name, and it
/// is a component when its superclass chain ends in a widget or component
/// class of a framework.
///
/// What it reports: for each component, the constructor parameters that fall
/// under a concept of the vocabulary, and whether each follows the rule. A
/// parameter that deviates from a rule is allowed only when the committed
/// baseline (`tool/test/api_vocabulary/baseline.txt`) holds it, as
/// `package::Component::name`. The baseline is the deviations that existed
/// when the rules were written. This tool removes entries from it and never
/// adds one, and it does not write the file when it is missing.
///
/// The parse is syntactic. Nothing is resolved, so a type is the text a
/// constructor or a field writes, and a class of a framework is known by its
/// name.
///
/// Usage:
///   dart run tool/api_vocabulary.dart            # inventory and summary
///   dart run tool/api_vocabulary.dart --ci       # exit 1 on a new deviation
///   dart run tool/api_vocabulary.dart --update   # shrink the baseline, rewrite the counts in the guide
///   dart run tool/api_vocabulary.dart --table    # the counts as a Markdown table
///
/// Exit codes: 0 nothing to report · 1 a new deviation, a stale baseline
/// entry, stale counts in the guide or a superclass it cannot classify ·
/// 2 an input cannot be read · 64 wrong usage.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

/// The packages whose components are read, with the name each has in a
/// report.
const Map<String, String> kVocabularyPackages = {
  'coui_flutter': 'Flutter',
  'coui_web': 'Web',
};

/// The committed deviations. One id for each line.
const String kVocabularyBaselinePath = 'tool/test/api_vocabulary/baseline.txt';

/// The guide that defines the vocabulary and shows the counts.
const String kVocabularyGuidePath = 'docs/contributing/api-vocabulary.md';

/// The command a failure message tells the reader to run.
const String kVocabularyUpdateCommand =
    'dart run tool/api_vocabulary.dart --update';

/// The lines of the guide between which the counts are generated.
const String kCountsStart = '<!-- api-vocabulary:counts:start -->';

/// See [kCountsStart].
const String kCountsEnd = '<!-- api-vocabulary:counts:end -->';

/// The share of the components of a concept that must use one spelling, on
/// each platform, before the guide declares that spelling the rule.
const double kRuleShare = 0.75;

void main(List<String> args) {
  exitCode = runApiVocabulary(args, out: stdout, err: stderr);
}

/// The command line. Returns the exit code.
///
/// [root] is the repository root. Tests pass a temporary directory.
int runApiVocabulary(
  List<String> args, {
  required StringSink out,
  required StringSink err,
  String root = '.',
}) {
  const usage =
      'Usage: dart run tool/api_vocabulary.dart [--ci | --update | --table]';
  if (args.length == 1 && const {'--help', '-h'}.contains(args.single)) {
    out.writeln(usage);

    return 0;
  }
  const modes = {'--ci', '--update', '--table'};
  if (args.length > 1 || args.any((arg) => !modes.contains(arg))) {
    err.writeln(usage);

    return 64;
  }
  final mode = args.firstOrNull;

  final VocabularyInventory inventory;
  try {
    inventory = readVocabularyInventory(root: root);
  } on FormatException catch (error) {
    err.writeln('❌ ${error.message}');

    return 2;
  }
  final counts = renderCounts(inventory);
  if (mode == '--table') {
    out.write(counts);

    return 0;
  }

  // Both files are committed. One that is missing is restored from git and
  // not written again from the tree, which would take today's deviations
  // for the baseline.
  final baselineFile = File('$root/$kVocabularyBaselinePath');
  final guideFile = File('$root/$kVocabularyGuidePath');
  for (final file in [baselineFile, guideFile]) {
    if (file.existsSync()) continue;
    err.writeln(
      '❌ ${file.path.substring(root.length + 1)}: the file is missing. '
      'Restore it from git.',
    );

    return 2;
  }
  final baseline = parseBaseline(baselineFile.readAsStringSync());
  final check = checkVocabulary(inventory, baseline);
  final guide = guideFile.readAsStringSync();
  if (countsIn(guide) == null) {
    err.writeln(
      '❌ $kVocabularyGuidePath: the lines `$kCountsStart` and '
      '`$kCountsEnd` are missing.',
    );

    return 2;
  }

  if (mode == '--update') {
    final updated = replaceCounts(guide, counts)!;
    if (updated != guide) guideFile.writeAsStringSync(updated);
    // The baseline shrinks here and never grows.
    final kept = baseline.intersection(check.deviations);
    if (kept.length != baseline.length) {
      baselineFile.writeAsStringSync(renderBaseline(kept));
    }
    out.writeln(
      '✅ ${kept.length} deviations in $kVocabularyBaselinePath, '
      '${check.stale.length} removed.',
    );
  } else if (mode == null) {
    _printInventory(inventory, baseline, out);
  }

  var failed = false;
  if (inventory.unclassified.isNotEmpty) {
    for (final entry in inventory.unclassified) {
      err.writeln('❌ $entry: is the last class a widget?');
    }
    err.writeln(
      'The tool reads names and cannot tell. Add the name to `kWidgetBases` '
      'or to `kOtherBases` in tool/api_vocabulary.dart.',
    );
    failed = true;
  }
  if (check.added.isNotEmpty) {
    for (final id in check.added) {
      final use = inventory.uses.firstWhere(
        (use) => use.id == id && use.status == VocabularyStatus.deviates,
      );
      err.writeln('❌ $id: ${use.concept.title}. ${use.concept.rule}');
    }
    err.writeln(
      'A new public parameter follows $kVocabularyGuidePath. The baseline '
      'holds the deviations that existed when the rule was written, and no '
      'entry is added to it.',
    );
    failed = true;
  }
  if (mode != '--update') {
    if (check.stale.isNotEmpty) {
      for (final id in check.stale) {
        err.writeln('❌ $id: in the baseline, and no longer a deviation.');
      }
      err.writeln('Remove them with `$kVocabularyUpdateCommand`.');
      failed = true;
    }
    if (countsIn(guide) != counts) {
      err.writeln(
        '❌ $kVocabularyGuidePath: the counts differ from the inventory. '
        'Rewrite them with `$kVocabularyUpdateCommand`.',
      );
      failed = true;
    }
  }
  if (failed) return 1;

  if (mode != '--update') {
    out.writeln(
      '✅ ${inventory.components.length} components, '
      '${inventory.uses.length} parameters under the vocabulary, '
      '${check.deviations.length} deviations, all in the baseline.',
    );
  }

  return 0;
}

void _printInventory(
  VocabularyInventory inventory,
  Set<String> baseline,
  StringSink out,
) {
  for (final component in inventory.components) {
    final uses = [
      for (final use in inventory.uses)
        if (use.component == component) use,
    ];
    if (uses.isEmpty) continue;
    out.writeln('${component.package} ${component.name}');
    for (final use in uses) {
      final status = switch (use.status) {
        VocabularyStatus.follows => 'follows',
        VocabularyStatus.open => 'open question',
        VocabularyStatus.deviates =>
          baseline.contains(use.id) ? 'deviates (baseline)' : 'DEVIATES',
      };
      final via = use.parameter.declaredBy == component.name
          ? ''
          : ' (from ${use.parameter.declaredBy})';
      out.writeln('  ${use.label}: ${use.concept.id}, $status$via');
    }
  }
  out.writeln();
}

// ---------------------------------------------------------------------------
// The vocabulary
// ---------------------------------------------------------------------------

/// A concept that more than one component has a parameter for.
final class VocabularyConcept {
  /// A concept.
  const VocabularyConcept({
    required this.id,
    required this.title,
    required this.rule,
    required this.inFamily,
    this.conforms,
    this.spelling,
  });

  /// A short name, used in reports and in the guide.
  final String id;

  /// What the concept is, in a few words.
  final String title;

  /// The rule in one sentence, or what is open.
  final String rule;

  /// Whether a parameter is a way of writing this concept.
  final bool Function(ApiParameter parameter) inFamily;

  /// Whether a parameter of the family follows the rule. A concept without
  /// it is an open question: the spellings are counted and none is a
  /// deviation.
  final bool Function(ApiParameter parameter)? conforms;

  /// The spelling a parameter is counted under. The name itself unless the
  /// concept groups names, as `on<Property>Changed` does.
  final String Function(ApiParameter parameter)? spelling;

  /// Whether the guide declares a rule for this concept.
  bool get isDecided => conforms != null;

  /// The spelling [parameter] is counted under.
  String spellingOf(ApiParameter parameter) =>
      spelling?.call(parameter) ?? parameter.name;
}

bool _isBool(ApiParameter parameter) {
  final type = parameter.type;

  return type == null || type == 'bool' || type == 'bool?';
}

bool _isInt(ApiParameter parameter) {
  final type = parameter.type;

  return type == null || type == 'int' || type == 'int?';
}

/// A handler of a raw DOM event on the Web side (`UiInputEventHandler`).
/// Those keep the name of their event.
final RegExp _domHandlerType = RegExp(r'^Ui[A-Za-z]*EventHandler\??$');

/// Whether a parameter named `on…` is a callback of the kit: every one is,
/// whatever its type is written as, but a handler of a DOM event.
bool _isCallback(ApiParameter parameter) {
  final type = parameter.type;

  return type == null || !_domHandlerType.hasMatch(type);
}

final RegExp _changeName = RegExp(r'^on([A-Z][A-Za-z0-9]*)?Changed?$');
final RegExp _changedName = RegExp(r'^on([A-Z][A-Za-z0-9]*)?Changed$');
final RegExp _selectName = RegExp(r'^on([A-Z][A-Za-z0-9]*)?Select(ed)?$');

bool _isToggle(ApiParameter parameter) =>
    (parameter.name == 'onToggle' || parameter.name == 'onToggled') &&
    (parameter.type?.contains('bool') ?? true);

/// The concepts of the vocabulary, in the order the guide shows them.
final List<VocabularyConcept> kVocabularyConcepts = [
  VocabularyConcept(
    id: 'enabled',
    title: 'Whether the component reacts to input',
    rule: 'Name it `enabled`.',
    inFamily: (parameter) =>
        const {
          'enabled',
          'disabled',
          'isEnabled',
          'isDisabled',
        }.contains(parameter.name) &&
        _isBool(parameter),
    conforms: (parameter) => parameter.name == 'enabled',
  ),
  VocabularyConcept(
    id: 'value',
    title: 'The current value',
    rule: 'Name it `value`.',
    inFamily: (parameter) => const {
      'value',
      'checked',
      'isChecked',
      'toggled',
      'currentValue',
      'selectedValue',
    }.contains(parameter.name),
    conforms: (parameter) => parameter.name == 'value',
  ),
  VocabularyConcept(
    id: 'initial-value',
    title: 'The value a component starts with when it keeps its own state',
    rule: 'Name it `initialValue`.',
    inFamily: (parameter) => const {
      'initialValue',
      'defaultValue',
      'initValue',
    }.contains(parameter.name),
    conforms: (parameter) => parameter.name == 'initialValue',
  ),
  VocabularyConcept(
    id: 'selected',
    title: 'Whether one item of a group is the selected one',
    rule: 'Name it `selected`.',
    inFamily: (parameter) =>
        const {
          'selected',
          'isSelected',
          'active',
          'isActive',
        }.contains(parameter.name) &&
        _isBool(parameter),
    conforms: (parameter) => parameter.name == 'selected',
  ),
  VocabularyConcept(
    id: 'change',
    title: 'A callback that reports a new value',
    rule:
        'Name it `onChanged` for the value of the component and '
        '`on<Property>Changed` for a named property.',
    inFamily: (parameter) =>
        _isCallback(parameter) &&
        (_changeName.hasMatch(parameter.name) || _isToggle(parameter)),
    conforms: (parameter) =>
        _changedName.hasMatch(parameter.name) &&
        parameter.name != 'onValueChanged',
    spelling: (parameter) {
      final name = parameter.name;
      if (name == 'onChanged' ||
          name == 'onChange' ||
          name == 'onValueChanged' ||
          _isToggle(parameter)) {
        return name;
      }

      return name.endsWith('Changed')
          ? 'on<Property>Changed'
          : 'on<Property>Change';
    },
  ),
  VocabularyConcept(
    id: 'open-state',
    title: 'Whether a part that opens is open',
    rule: 'Open: `open` and `expanded` are both in use.',
    inFamily: (parameter) =>
        const {
          'open',
          'isOpen',
          'opened',
          'expanded',
          'isExpanded',
          'collapsed',
          'isCollapsed',
        }.contains(parameter.name) &&
        _isBool(parameter),
  ),
  VocabularyConcept(
    id: 'close-request',
    title: 'A callback that asks the owner to close the component',
    rule: 'Open: `onClose` and `onDismiss` are both in use.',
    inFamily: (parameter) =>
        const {
          'onClose',
          'onClosed',
          'onDismiss',
          'onDismissed',
        }.contains(parameter.name) &&
        _isCallback(parameter),
  ),
  VocabularyConcept(
    id: 'selected-index',
    title: 'Which item is current, by position',
    rule: 'Open: no spelling leads.',
    inFamily: (parameter) =>
        const {
          'index',
          'selectedIndex',
          'activeIndex',
          'currentIndex',
          'currentStep',
          'currentPage',
          'page',
        }.contains(parameter.name) &&
        _isInt(parameter),
  ),
  VocabularyConcept(
    id: 'select-callback',
    title: 'A callback that reports the item a person picked',
    rule: 'Open: `onSelected` and `onSelect` are both in use.',
    inFamily: (parameter) =>
        _isCallback(parameter) && _selectName.hasMatch(parameter.name),
    spelling: (parameter) {
      final name = parameter.name;
      if (name == 'onSelected' || name == 'onSelect') return name;

      return name.endsWith('Selected') ? 'on<Item>Selected' : 'on<Item>Select';
    },
  ),
  VocabularyConcept(
    id: 'multiple-selection',
    title: 'Whether more than one item can be selected',
    rule: 'Open: no spelling leads.',
    inFamily: (parameter) => const {
      'multiple',
      'allowMultiple',
      'multiSelect',
      'selectionMode',
    }.contains(parameter.name),
  ),
  VocabularyConcept(
    id: 'empty-selection',
    title: 'Whether the selection can be empty',
    rule: 'Open: `allowUnselect` and `allowDeselect` are both in use.',
    inFamily: (parameter) => const {
      'allowUnselect',
      'allowDeselect',
      'allowEmpty',
      'allowNone',
    }.contains(parameter.name),
  ),
];

// ---------------------------------------------------------------------------
// The model
// ---------------------------------------------------------------------------

/// A parameter a component takes, as a caller of its constructor sees it.
final class ApiParameter {
  /// A parameter.
  const ApiParameter({
    required this.name,
    required this.type,
    required this.constructor,
    required this.declaredBy,
  });

  /// The name a caller writes. A named parameter that initializes a private
  /// field (`this._open`) is called without the underscore, and is read
  /// that way.
  final String name;

  /// The type as the source writes it, or null when nothing writes one.
  final String? type;

  /// The constructor of the component that takes it. Empty for the unnamed
  /// one.
  final String constructor;

  /// The class whose constructor declares the parameter: the component, or
  /// the class a `super.` parameter reaches.
  final String declaredBy;
}

/// An exported component class.
final class ApiComponent {
  /// A component.
  const ApiComponent({
    required this.package,
    required this.name,
    required this.parameters,
  });

  /// The package that exports it.
  final String package;

  /// The name of the class.
  final String name;

  /// The parameters its public constructors take. One that several
  /// constructors take with the same type is listed once. `key` is left
  /// out, and so is anything deprecated.
  final List<ApiParameter> parameters;
}

/// How a parameter stands to the vocabulary.
enum VocabularyStatus {
  /// It follows the rule of its concept.
  follows,

  /// It is a way of writing the concept that the rule does not allow.
  deviates,

  /// Its concept has no rule yet.
  open,
}

/// A parameter of a component that falls under a concept.
final class VocabularyUse {
  /// A use.
  const VocabularyUse({
    required this.component,
    required this.parameter,
    required this.concept,
  });

  /// The component whose constructor takes the parameter.
  final ApiComponent component;

  /// The parameter.
  final ApiParameter parameter;

  /// The concept it is a way of writing.
  final VocabularyConcept concept;

  /// See [VocabularyStatus].
  VocabularyStatus get status {
    final conforms = concept.conforms;
    if (conforms == null) return VocabularyStatus.open;

    return conforms(parameter)
        ? VocabularyStatus.follows
        : VocabularyStatus.deviates;
  }

  /// `Component.name`, or `Component.constructor.name`.
  String get label => parameter.constructor.isEmpty
      ? '${component.name}.${parameter.name}'
      : '${component.name}.${parameter.constructor}.${parameter.name}';

  /// The id of the parameter in the baseline: the component and the name,
  /// which is what a caller depends on. Which constructor takes it and
  /// which class declares it are not part of it, so moving a field into a
  /// base class changes nothing, and a new component that forwards a
  /// deviating parameter is a new deviation.
  String get id => '${component.package}::${component.name}::${parameter.name}';
}

/// The components and the parameters that fall under the vocabulary.
final class VocabularyInventory {
  /// An inventory.
  const VocabularyInventory({
    required this.components,
    required this.uses,
    this.unclassified = const [],
  });

  /// Every exported component, by package and name.
  final List<ApiComponent> components;

  /// One entry for each parameter of a component under each concept it falls
  /// under, in the order of [components].
  final List<VocabularyUse> uses;

  /// Exported classes this tool cannot tell from a component, as
  /// `package::Class extends Base`. See [kOtherBases].
  final List<String> unclassified;

  /// The ids of the parameters that deviate from a rule.
  Set<String> get deviations => {
    for (final use in uses)
      if (use.status == VocabularyStatus.deviates) use.id,
  };
}

/// The inventory against the baseline.
final class VocabularyCheck {
  /// A check.
  const VocabularyCheck({
    required this.deviations,
    required this.added,
    required this.stale,
  });

  /// Every deviation of the inventory.
  final Set<String> deviations;

  /// Deviations the baseline does not hold. Sorted.
  final List<String> added;

  /// Baseline entries that are no longer deviations. Sorted.
  final List<String> stale;

  /// Whether the inventory and the baseline agree.
  bool get isClean => added.isEmpty && stale.isEmpty;
}

// ---------------------------------------------------------------------------
// Reading
// ---------------------------------------------------------------------------

/// Reads the components of both packages under [root], the repository root.
///
/// A source that does not parse or cannot be read, and a snapshot or a
/// package that is missing, is a [FormatException].
VocabularyInventory readVocabularyInventory({String root = '.'}) {
  final components = <ApiComponent>[];
  final unclassified = <String>[];
  for (final package in kVocabularyPackages.keys) {
    final snapshotPath = 'tool/test/public_api/$package/$package.txt';
    final snapshot = File('$root/$snapshotPath');
    if (!snapshot.existsSync()) {
      throw FormatException(
        '$snapshotPath: the public API snapshot is missing. Write it with '
        '`dart run tool/public_api.dart --update`.',
      );
    }
    final lib = Directory('$root/packages/$package/lib');
    final pubspec = File('$root/packages/$package/pubspec.yaml');
    if (!lib.existsSync() || !pubspec.existsSync()) {
      throw FormatException('packages/$package: the package is missing.');
    }
    final sources = <String, String>{};
    try {
      for (final entity in lib.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final path = entity.path
            .substring(root.length + 1)
            .replaceAll(r'\', '/');
        sources[path] = entity.readAsStringSync();
      }
    } on FileSystemException catch (error) {
      throw FormatException('${error.path}: cannot be read as text.');
    }
    final read = readComponents(
      package: package,
      sources: sources,
      exported: exportedNames(snapshot.readAsStringSync()),
      languageVersion: languageVersionOf(
        pubspec.readAsStringSync(),
        path: 'packages/$package/pubspec.yaml',
      ),
    );
    components.addAll(read.components);
    unclassified.addAll(read.unclassified);
  }

  return buildInventory(components, unclassified: unclassified);
}

/// The language version a package is written in: the floor of the SDK
/// constraint of its [pubspec]. A later version can reject what this one
/// allows, and the sources do not change when the toolchain does.
Version languageVersionOf(String pubspec, {required String path}) {
  final Object? document;
  try {
    document = loadYaml(pubspec);
  } on YamlException catch (error) {
    throw FormatException('$path: is not YAML (${error.message}).');
  }
  final environment = document is Map ? document['environment'] : null;
  final sdk = environment is Map ? environment['sdk'] : null;
  final VersionConstraint constraint;
  try {
    constraint = VersionConstraint.parse(sdk is String ? sdk : '');
  } on FormatException {
    throw FormatException('$path: `environment.sdk` is not a constraint.');
  }
  final floor = constraint is VersionRange ? constraint.min : null;
  if (floor == null) {
    throw FormatException('$path: `environment.sdk` has no lower bound.');
  }

  return Version(floor.major, floor.minor, 0);
}

/// The names a public API snapshot lists. Comment lines and re-exported
/// libraries are not names, and the export conditions a name carries in
/// brackets are not part of it.
Set<String> exportedNames(String snapshot) => {
  for (final raw in snapshot.split('\n'))
    if (raw.trim() case final line
        when line.isNotEmpty &&
            !line.startsWith('#') &&
            !line.startsWith('package:') &&
            !line.startsWith('dart:'))
      line.split(' ').first,
};

/// The uses of the vocabulary in [components].
VocabularyInventory buildInventory(
  List<ApiComponent> components, {
  List<VocabularyConcept>? concepts,
  List<String> unclassified = const [],
}) {
  final sorted = [...components]
    ..sort((a, b) {
      final byPackage = a.package.compareTo(b.package);

      return byPackage == 0 ? a.name.compareTo(b.name) : byPackage;
    });

  return VocabularyInventory(
    components: sorted,
    uses: [
      for (final component in sorted)
        for (final parameter in component.parameters)
          for (final concept in concepts ?? kVocabularyConcepts)
            if (concept.inFamily(parameter))
              VocabularyUse(
                component: component,
                parameter: parameter,
                concept: concept,
              ),
    ],
    unclassified: [...unclassified]..sort(),
  );
}

/// A class as the parser sees it.
final class _Class {
  _Class({
    required this.name,
    required this.superclass,
    required this.isDeprecated,
    this.forwardsConstructors = false,
  });

  final String name;
  final String? superclass;
  final bool isDeprecated;

  /// Whether the class has the constructors of [superclass] and none of its
  /// own: a mixin application (`class A = B with M;`) or a type alias of a
  /// class (`typedef A = B;`).
  final bool forwardsConstructors;
  final Map<String, String?> fields = {};
  final List<_Constructor> constructors = [];
}

final class _Constructor {
  _Constructor({
    required this.name,
    required this.superConstructor,
    required this.isPublic,
  });

  final String name;

  /// The constructor of the superclass this one calls. Empty for the unnamed
  /// one.
  final String superConstructor;

  /// Whether a consumer of the package is meant to call it: not private,
  /// not deprecated and not `@visibleForTesting`.
  final bool isPublic;
  final List<_Parameter> parameters = [];
}

enum _ParameterKind { plain, field, superParameter }

final class _Parameter {
  const _Parameter({
    required this.name,
    required this.kind,
    required this.type,
    required this.isNamed,
    required this.isDeprecated,
  });

  final String name;
  final _ParameterKind kind;
  final String? type;
  final bool isNamed;
  final bool isDeprecated;
}

/// The classes of the frameworks a component class ends in, by the end of
/// their name, and [kWidgetBases].
final RegExp _widgetBaseName = RegExp(r'(Widget|Component)$');

/// Classes of the frameworks that are widgets without the name of one.
const Set<String> kWidgetBases = {'InheritedTheme'};

/// Classes outside the two packages that an exported class extends and that
/// are not widgets.
///
/// The parse does not resolve a name, so it cannot tell `Flex` from
/// `ChangeNotifier`. An exported class whose superclass chain ends in a name
/// that is neither here nor a widget by [kWidgetBases] or by the end of its
/// name fails the check, and the name is added to one of the two sets.
const Set<String> kOtherBases = {
  'Animatable',
  'Animation',
  'ChangeNotifier',
  'ContainerBoxParentData',
  'ContextAction',
  'CoreCarouselTransition',
  'Curve',
  'CustomPainter',
  'Iterable',
  'Listenable',
  'LocalKey',
  'LocalizationsDelegate',
  'Notification',
  'Page',
  'PageRoute',
  'PointerScrollEvent',
  'RawDialogRoute',
  'RectTween',
  'RenderBox',
  'RenderProxyBox',
  'ScrollBehavior',
  'State',
  'TextInputFormatter',
  'Tween',
  'ValueNotifier',
};

bool _hasAnnotation(NodeList<Annotation> metadata, String name) =>
    metadata.any((annotation) => annotation.name.name.toLowerCase() == name);

bool _isDeprecated(NodeList<Annotation> metadata) =>
    _hasAnnotation(metadata, 'deprecated');

/// The components among the classes of [sources], the Dart files of
/// [package] by path, and the exported classes that could not be told from
/// one.
///
/// A class is a component when [exported] holds its name and its superclass
/// chain, followed through the classes of [sources], ends in a widget or
/// component class of a framework. When two files declare a class of one
/// name, as a stub and its implementation do, the parameters of both are
/// read: the parse cannot tell which of them the package exports.
({List<ApiComponent> components, List<String> unclassified}) readComponents({
  required String package,
  required Map<String, String> sources,
  required Set<String> exported,
  Version? languageVersion,
}) {
  final classes = <String, List<_Class>>{};
  final aliases = <_Class>[];
  for (final path in sources.keys.toList()..sort()) {
    final result = parseString(
      content: sources[path]!,
      path: path,
      featureSet: FeatureSet.fromEnableFlags2(
        sdkLanguageVersion: languageVersion ?? Version(3, 11, 0),
        flags: const [],
      ),
      throwIfDiagnostics: false,
    );
    if (result.errors.isNotEmpty) {
      final first = result.errors.first;
      throw FormatException(
        '$path: does not parse (${first.message}, offset ${first.offset}).',
      );
    }
    for (final declaration in result.unit.declarations) {
      final _Class read;
      if (declaration is ClassDeclaration) {
        read = _readClass(declaration);
      } else if (declaration is ClassTypeAlias) {
        read = _Class(
          name: declaration.name.lexeme,
          superclass: declaration.superclass.name.lexeme,
          isDeprecated: _isDeprecated(declaration.metadata),
          forwardsConstructors: true,
        );
      } else if (declaration is GenericTypeAlias) {
        final type = declaration.type;
        if (type is! NamedType) continue;
        // Most aliases name a type that is not a class of this package, and
        // those are dropped once every file is read.
        aliases.add(
          _Class(
            name: declaration.name.lexeme,
            superclass: type.name.lexeme,
            isDeprecated: _isDeprecated(declaration.metadata),
            forwardsConstructors: true,
          ),
        );
        continue;
      } else {
        continue;
      }
      classes.putIfAbsent(read.name, () => []).add(read);
    }
  }
  for (final alias in aliases) {
    if (classes.containsKey(alias.superclass) &&
        !classes.containsKey(alias.name)) {
      classes[alias.name] = [alias];
    }
  }

  /// The name the superclass chain of [declared] ends in outside the
  /// package, or null when the class extends nothing or the chain loops.
  String? baseOf(_Class declared) {
    final seen = <String>{declared.name};
    var current = declared.superclass;
    while (current != null) {
      final next = classes[current];
      if (next == null) return current;
      if (!seen.add(current)) return null;
      current = next.first.superclass;
    }

    return null;
  }

  bool isWidgetBase(String base) =>
      _widgetBaseName.hasMatch(base) || kWidgetBases.contains(base);

  /// The public constructors of [declared] with the class that declares
  /// them: its own, or those of the class it forwards to.
  List<(_Class, _Constructor)> constructorsOf(_Class declared, int depth) {
    if (!declared.forwardsConstructors) {
      return [
        for (final constructor in declared.constructors)
          (declared, constructor),
      ];
    }
    if (depth > classes.length) return const [];

    return [
      for (final parent in classes[declared.superclass] ?? const <_Class>[])
        ...constructorsOf(parent, depth + 1),
    ];
  }

  /// The type of [parameter] of [constructor] of [owner] and the class that
  /// declares it. A `super.` parameter is followed to the class it reaches.
  /// When the chain leaves the package, or reaches nothing, the parameter
  /// is read as it is written.
  ({String? type, String declaredBy}) resolve(
    _Class owner,
    _Constructor constructor,
    _Parameter parameter,
    int depth,
  ) {
    final written = (type: parameter.type, declaredBy: owner.name);
    if (parameter.kind != _ParameterKind.superParameter ||
        depth > classes.length) {
      return written;
    }
    for (final parent in classes[owner.superclass] ?? const <_Class>[]) {
      for (final (declaring, target) in constructorsOf(parent, 0)) {
        if (target.name != constructor.superConstructor) continue;
        final _Parameter? reached;
        if (parameter.isNamed) {
          reached = target.parameters
              .where((other) => other.isNamed && other.name == parameter.name)
              .firstOrNull;
        } else {
          // A positional `super.` parameter takes the place it has among
          // the positional `super.` parameters of its constructor.
          final place = constructor.parameters
              .where(
                (other) =>
                    !other.isNamed &&
                    other.kind == _ParameterKind.superParameter,
              )
              .toList()
              .indexOf(parameter);
          final positional = target.parameters
              .where((other) => !other.isNamed)
              .toList();
          reached = place < positional.length ? positional[place] : null;
        }
        if (reached == null) continue;
        final found = resolve(declaring, target, reached, depth + 1);

        // `bool? super.checked` writes its own type.
        return (
          type: parameter.type ?? found.type,
          declaredBy: found.declaredBy,
        );
      }
    }

    return written;
  }

  final components = <ApiComponent>[];
  final unclassified = <String>[];
  for (final name in classes.keys) {
    if (!exported.contains(name)) continue;
    final declarations = [
      for (final declared in classes[name]!)
        if (!declared.isDeprecated) declared,
    ];
    final parameters = <String, ApiParameter>{};
    var isComponent = false;
    for (final declared in declarations) {
      final base = baseOf(declared);
      if (base == null) continue;
      if (!isWidgetBase(base)) {
        if (!kOtherBases.contains(base)) {
          unclassified.add('$package::$name extends $base');
        }
        continue;
      }
      isComponent = true;
      for (final (owner, constructor) in constructorsOf(declared, 0)) {
        if (!constructor.isPublic) continue;
        for (final parameter in constructor.parameters) {
          if (parameter.name == 'key' || parameter.isDeprecated) continue;
          final resolved = resolve(owner, constructor, parameter, 0);
          parameters.putIfAbsent(
            '${parameter.name} ${resolved.type}',
            () => ApiParameter(
              name: parameter.name,
              type: resolved.type,
              constructor: constructor.name,
              declaredBy: resolved.declaredBy,
            ),
          );
        }
      }
    }
    if (!isComponent) continue;
    components.add(
      ApiComponent(
        package: package,
        name: name,
        parameters: parameters.values.toList(),
      ),
    );
  }

  return (components: components, unclassified: unclassified);
}

_Class _readClass(ClassDeclaration declaration) {
  final namePart = declaration.namePart;
  final read = _Class(
    name: namePart.typeName.lexeme,
    superclass: declaration.extendsClause?.superclass.name.lexeme,
    isDeprecated: _isDeprecated(declaration.metadata),
  );
  final members = declaration.body.members;
  for (final member in members) {
    if (member is! FieldDeclaration || member.isStatic) continue;
    for (final variable in member.fields.variables) {
      read.fields[variable.name.lexeme] = member.fields.type?.toSource();
    }
  }
  // `class Demo(this.open) extends Widget`: the constructor in the header.
  // It calls the unnamed constructor of the superclass unless its body says
  // otherwise, and the body is not read.
  if (namePart is PrimaryConstructorDeclaration) {
    final name = namePart.constructorName?.name.lexeme ?? '';
    read.constructors.add(
      _Constructor(
          name: name,
          superConstructor: '',
          isPublic: !name.startsWith('_'),
        )
        ..parameters.addAll(
          _readParameters(namePart.formalParameters, read.fields),
        ),
    );
  }
  for (final member in members) {
    if (member is! ConstructorDeclaration) continue;
    final name = member.name?.lexeme ?? '';
    read.constructors.add(
      _Constructor(
        name: name,
        superConstructor:
            member.initializers
                .whereType<SuperConstructorInvocation>()
                .firstOrNull
                ?.constructorName
                ?.name ??
            '',
        isPublic:
            !name.startsWith('_') &&
            !_isDeprecated(member.metadata) &&
            !_hasAnnotation(member.metadata, 'visiblefortesting'),
      )..parameters.addAll(_readParameters(member.parameters, read.fields)),
    );
  }

  return read;
}

List<_Parameter> _readParameters(
  FormalParameterList list,
  Map<String, String?> fields,
) => [
  for (final parameter in list.parameters)
    if (parameter.name?.lexeme case final written?)
      _readParameter(parameter, written, fields),
];

_Parameter _readParameter(
  FormalParameter parameter,
  String written,
  Map<String, String?> fields,
) {
  final kind = switch (parameter) {
    FieldFormalParameter() => _ParameterKind.field,
    SuperFormalParameter() => _ParameterKind.superParameter,
    _ => _ParameterKind.plain,
  };
  final suffix = parameter.functionTypedSuffix;
  final type = suffix == null
      ? parameter.type?.toSource()
      // `void onChanged(bool value)`: the old way to write a function type.
      : '${parameter.type?.toSource() ?? 'dynamic'} Function'
            '${suffix.formalParameters.toSource()}'
            '${suffix.question == null ? '' : '?'}';

  return _Parameter(
    // `{this._open}` is called as `open:`.
    name: kind == _ParameterKind.field && written.startsWith('_')
        ? written.substring(1)
        : written,
    kind: kind,
    type: type ?? (kind == _ParameterKind.field ? fields[written] : null),
    isNamed: parameter.isNamed,
    isDeprecated: _isDeprecated(parameter.metadata),
  );
}

// ---------------------------------------------------------------------------
// The baseline
// ---------------------------------------------------------------------------

/// The ids of a baseline file. Lines that start with `#` and empty lines are
/// not ids.
Set<String> parseBaseline(String text) => {
  for (final raw in text.split('\n'))
    if (raw.trim() case final line
        when line.isNotEmpty && !line.startsWith('#'))
      line,
};

/// A baseline file that holds [ids].
String renderBaseline(Set<String> ids) {
  final buffer = StringBuffer()
    ..writeln('# Public parameters that deviate from the API vocabulary.')
    ..writeln('#')
    ..writeln('# Written by `$kVocabularyUpdateCommand`. Do not add a line:')
    ..writeln('# a new parameter follows $kVocabularyGuidePath.')
    ..writeln('# A line leaves when its parameter is renamed or removed.');
  (ids.toList()..sort()).forEach(buffer.writeln);

  return buffer.toString();
}

/// Compares the deviations of [inventory] with [baseline].
VocabularyCheck checkVocabulary(
  VocabularyInventory inventory,
  Set<String> baseline,
) {
  final deviations = inventory.deviations;

  return VocabularyCheck(
    deviations: deviations,
    added: deviations.difference(baseline).toList()..sort(),
    stale: baseline.difference(deviations).toList()..sort(),
  );
}

// ---------------------------------------------------------------------------
// The counts
// ---------------------------------------------------------------------------

/// For each spelling of [concept], the components of each package that take
/// a parameter spelled that way.
Map<String, Map<String, Set<String>>> spellingsOf(
  VocabularyInventory inventory,
  VocabularyConcept concept,
) {
  final spellings = <String, Map<String, Set<String>>>{};
  for (final use in inventory.uses) {
    if (use.concept != concept) continue;
    spellings
        .putIfAbsent(concept.spellingOf(use.parameter), () => {})
        .putIfAbsent(use.component.package, () => {})
        .add(use.component.name);
  }

  return spellings;
}

/// The components of [package] that have a parameter under [concept].
Set<String> componentsWith(
  VocabularyInventory inventory,
  VocabularyConcept concept,
  String package,
) => {
  for (final use in inventory.uses)
    if (use.concept == concept && use.component.package == package)
      use.component.name,
};

/// How far the components of [package] agree on [concept], from 0 to 1.
///
/// For a concept with a rule: the share of the components that have the
/// concept and follow the rule in at least one parameter. For an open
/// concept: the share of the most used spelling. 1 when no component of the
/// package has the concept.
double agreementOn(
  VocabularyInventory inventory,
  VocabularyConcept concept,
  String package,
) {
  final all = componentsWith(inventory, concept, package);
  if (all.isEmpty) return 1;
  if (concept.isDecided) {
    final following = {
      for (final use in inventory.uses)
        if (use.concept == concept &&
            use.component.package == package &&
            use.status == VocabularyStatus.follows)
          use.component.name,
    };

    return following.length / all.length;
  }
  final largest = [
    for (final byPackage in spellingsOf(inventory, concept).values)
      byPackage[package]?.length ?? 0,
  ].fold(0, (most, count) => count > most ? count : most);

  return largest / all.length;
}

/// The concept whose callbacks the guide gives a shape for.
VocabularyConcept get kChangeConcept =>
    kVocabularyConcepts.firstWhere((concept) => concept.id == 'change');

final RegExp _oneArgumentType = RegExp(
  r'^(Core)?Value(Changed|Setter)<.*>\??$',
);
final RegExp _noArgumentType = RegExp(r'^VoidCallback\??$');

/// How the type of a callback is written: how many arguments it takes, and
/// whether the parameter can be left out.
///
/// `arguments` is null when the text does not say, as with a typedef this
/// tool does not know.
({int? arguments, bool nullable}) callbackShapeOf(String type) {
  final text = type.trim();
  final nullable = text.endsWith('?');
  if (_oneArgumentType.hasMatch(text)) {
    return (arguments: 1, nullable: nullable);
  }
  if (_noArgumentType.hasMatch(text)) {
    return (arguments: 0, nullable: nullable);
  }

  // `R Function(A a, {B b})?`: the list of the outermost function type is
  // the last pair of parentheses.
  final close = text.lastIndexOf(')');
  var open = -1;
  var depth = 0;
  for (var i = close; i >= 0; i -= 1) {
    if (text[i] == ')') depth += 1;
    if (text[i] == '(') depth -= 1;
    if (depth == 0) {
      open = i;
      break;
    }
  }
  if (open < 0 || !text.substring(0, open).endsWith('Function')) {
    return (arguments: null, nullable: nullable);
  }
  final list = text.substring(open + 1, close).trim();
  if (list.isEmpty) return (arguments: 0, nullable: nullable);

  // One more than the commas of the list itself. A comma inside a type
  // argument, a record or a function type is nested, and a trailing comma
  // separates nothing. The braces of named parameters do not nest.
  var arguments = 1;
  var nesting = 0;
  for (var i = 0; i < list.length; i += 1) {
    final char = list[i];
    if (char == '(' || char == '<') nesting += 1;
    if (char == ')' || char == '>') nesting -= 1;
    if (char != ',' || nesting != 0) continue;
    final rest = list.substring(i + 1).trim();
    if (rest.isNotEmpty && rest != '}' && rest != ']') arguments += 1;
  }

  return (arguments: arguments, nullable: nullable);
}

/// The rows of the shape table: a title and what a callback must be to be
/// counted in it.
final List<(String, bool Function(({int? arguments, bool nullable})))>
kShapeRows = [
  ('one argument', (shape) => shape.arguments == 1),
  (
    'another number of arguments',
    (shape) => shape.arguments != null && shape.arguments != 1,
  ),
  ('not read from the type', (shape) => shape.arguments == null),
  ('nullable', (shape) => shape.nullable),
  ('required', (shape) => !shape.nullable),
];

/// For each row of [kShapeRows], how many `change` callbacks the components
/// of [package] take that are written that way. A callback is counted once
/// for each component that takes it, whatever number of its constructors
/// do. One without a written type is not counted.
List<int> shapeCounts(VocabularyInventory inventory, String package) {
  final shapes = <String, ({int? arguments, bool nullable})>{};
  for (final use in inventory.uses) {
    if (use.concept != kChangeConcept || use.component.package != package) {
      continue;
    }
    final type = use.parameter.type;
    if (type != null) shapes.putIfAbsent(use.id, () => callbackShapeOf(type));
  }

  return [
    for (final (_, matches) in kShapeRows) shapes.values.where(matches).length,
  ];
}

/// The counts the guide shows: for each concept, each spelling and how many
/// components use it on each platform, and then how the `change` callbacks
/// are written.
String renderCounts(VocabularyInventory inventory) {
  final packages = kVocabularyPackages.keys.toList();
  final platforms = kVocabularyPackages.values.join(' | ');
  final buffer = StringBuffer()
    ..writeln('| Concept | Spelling | $platforms | Rule |')
    ..writeln('|---|---|${'---:|' * packages.length}---|');
  for (final concept in kVocabularyConcepts) {
    final spellings = spellingsOf(inventory, concept);
    List<int> counts(String spelling) => [
      for (final package in packages)
        spellings[spelling]?[package]?.length ?? 0,
    ];
    int total(String spelling) =>
        counts(spelling).fold(0, (sum, count) => sum + count);
    final names = spellings.keys.toList()
      ..sort((a, b) {
        final byCount = total(b).compareTo(total(a));

        return byCount == 0 ? a.compareTo(b) : byCount;
      });
    for (final name in names) {
      final sample = inventory.uses.firstWhere(
        (use) =>
            use.concept == concept && concept.spellingOf(use.parameter) == name,
      );
      final rule = switch (sample.status) {
        VocabularyStatus.follows => 'follows',
        VocabularyStatus.deviates => 'deviates',
        VocabularyStatus.open => 'open',
      };
      buffer.writeln(
        '| ${concept.id} | `$name` | ${counts(name).join(' | ')} | $rule |',
      );
    }
  }

  final shapes = [
    for (final package in packages) shapeCounts(inventory, package),
  ];
  buffer
    ..writeln()
    ..writeln('| A `change` callback is written with | $platforms |')
    ..writeln('|---|${'---:|' * packages.length}');
  for (final (index, (title, _)) in kShapeRows.indexed) {
    final row = [for (final counts in shapes) counts[index]].join(' | ');
    buffer.writeln('| $title | $row |');
  }

  return buffer.toString();
}

/// The generated counts inside [guide], or null when the two marker lines
/// are missing.
String? countsIn(String guide) {
  final start = guide.indexOf('$kCountsStart\n');
  if (start < 0) return null;
  final from = start + kCountsStart.length + 1;
  final end = guide.indexOf(kCountsEnd, from);

  return end < 0 ? null : guide.substring(from, end);
}

/// [guide] with [counts] between the two marker lines, or null when they are
/// missing.
String? replaceCounts(String guide, String counts) {
  final current = countsIn(guide);
  if (current == null) return null;
  final start = guide.indexOf('$kCountsStart\n') + kCountsStart.length + 1;

  return guide.replaceRange(start, start + current.length, counts);
}
