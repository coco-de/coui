/// The key a name is compared by: lower case, without `-`, `_` and spaces.
///
/// The bundled metadata names a component in snake case (`date_picker`). The
/// documentation and the agent skills use its slug (`date-picker`), and the
/// metadata shows its display name (`DatePicker`). All of them give the same
/// key, in any letter case.
String componentKey(String name) =>
    name.toLowerCase().replaceAll(_separators, '');

final RegExp _separators = RegExp(r'[-_\s]+');

/// The component of [components] that [name] asks for, or null.
///
/// A component is found by its name. A display name or a class name that
/// differs from the name (`DragScope` for `drag`) finds it too, when it
/// belongs to one component only.
Map<String, dynamic>? findComponent(
  Iterable<Map<String, dynamic>> components,
  String name,
) {
  final key = componentKey(name);
  for (final component in components) {
    if (componentKey(component['name'] as String) == key) return component;
  }

  final named = [
    for (final component in components)
      if (_otherNamesOf(component).any((other) => componentKey(other) == key))
        component,
  ];

  return named.length == 1 ? named.single : null;
}

/// How many components a search returns at most.
const int kSearchLimit = 10;

/// The components of [components] that a search for [query] finds: the first
/// [kSearchLimit] of them, in the order of the metadata.
List<Map<String, dynamic>> searchComponents(
  Iterable<Map<String, dynamic>> components,
  String query,
) => components
    .where((component) => componentMatches(component, query))
    .take(kSearchLimit)
    .toList();

/// Whether a search for [query] finds [component].
///
/// The query is looked for in the description as it is written, and in the
/// name, the display name and the class names by [componentKey]. So
/// `date picker`, `date-picker` and `DatePicker` all find `date_picker`.
bool componentMatches(Map<String, dynamic> component, String query) {
  final text = query.trim().toLowerCase();
  final description = component['description'];
  if (description is String && description.toLowerCase().contains(text)) {
    return true;
  }

  final name = component['name'] as String;
  final key = componentKey(text);
  // A query of separators only (`_`) has no key. It is looked for as written.
  if (key.isEmpty) return name.toLowerCase().contains(text);

  return [
    name,
    ..._otherNamesOf(component),
  ].any((known) => componentKey(known).contains(key));
}

/// The display name of [component] and its class name on each platform.
Iterable<String> _otherNamesOf(Map<String, dynamic> component) sync* {
  final displayName = component['displayName'];
  if (displayName is String) yield displayName;

  final platforms = component['platforms'];
  if (platforms is! Map<String, dynamic>) return;
  for (final platform in platforms.values) {
    if (platform is! Map<String, dynamic>) continue;
    final className = platform['className'];
    if (className is String) yield className;
  }
}
