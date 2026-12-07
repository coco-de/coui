import 'dart:collection';

import 'package:jaspr/jaspr.dart' show DomComponent, immutable;

/// Snapshot of the authored channels shadowed by a normal owner patch.
/// This retains source values, not resolved or measured component styles.
@immutable
final class SurfaceAuthoredInputs {
  /// Copies only the authored channels which an owned patch can shadow.
  SurfaceAuthoredInputs(DomComponent base)
    : _id = base.id,
      _hasRawId = base.attributes?.containsKey('id') ?? false,
      _rawId = base.attributes?['id'],
      _hasRawStyle = base.attributes?.containsKey('style') ?? false,
      _rawStyle = base.attributes?['style'],
      _hasStyles = base.styles != null,
      _properties = List<({String key, String value})>.unmodifiable([
        for (final entry
            in base.styles?.properties.entries ??
                const <MapEntry<String, String>>[])
          (key: entry.key, value: entry.value),
      ]);

  final String? _id;
  final bool _hasRawId;
  final String? _rawId;
  final bool _hasRawStyle;
  final String? _rawStyle;
  final bool _hasStyles;
  final List<({String key, String value})> _properties;

  /// Uses the same presence, value and ordered property comparisons as owner.
  bool matches(DomComponent base) {
    if (_id != base.id ||
        _hasRawId != (base.attributes?.containsKey('id') ?? false) ||
        _rawId != base.attributes?['id'] ||
        _hasRawStyle != (base.attributes?.containsKey('style') ?? false) ||
        _rawStyle != base.attributes?['style'] ||
        _hasStyles != (base.styles != null)) {
      return false;
    }
    final current =
        base.styles?.properties.entries.toList() ??
        const <MapEntry<String, String>>[];
    if (current.length != _properties.length) {
      return false;
    }
    for (var index = 0; index < current.length; index++) {
      if (current[index].key != _properties[index].key ||
          current[index].value != _properties[index].value) {
        return false;
      }
    }
    return true;
  }
}

/// Read-only, live overlay of only the owner's ID and style declarations.
/// Equality delegates to the original source maps in their original direction.
@immutable
final class SurfacePatchedAttributes extends MapBase<String, String> {
  /// Retains the caller source and the actual owned declaration overrides.
  const SurfacePatchedAttributes(
    this.source,
    this.id,
    this.style,
    this.requireCurrentAuthoredInputs,
  );

  /// The unchanged, live caller map. Null remains distinct from an empty map.
  final Map<String, String>? source;

  /// The owned ID override; null delegates to the caller map.
  final String? id;

  /// The owned style override; null delegates to the caller map.
  final String? style;

  /// Checks the current declaration before any live channel read.
  final void Function() requireCurrentAuthoredInputs;

  @override
  String? operator [](Object? key) {
    requireCurrentAuthoredInputs();
    return switch (key) {
      'id' when id != null => id,
      'style' when style != null => style,
      _ => source?[key],
    };
  }

  @override
  Iterable<String> get keys sync* {
    requireCurrentAuthoredInputs();
    yield* source?.keys ?? const <String>[];
    if (id != null && !(source?.containsKey('id') ?? false)) {
      yield 'id';
    }
    if (style != null && !(source?.containsKey('style') ?? false)) {
      yield 'style';
    }
  }

  @override
  bool operator ==(Object other) =>
      other is SurfacePatchedAttributes &&
      source == other.source &&
      id == other.id &&
      style == other.style;

  @override
  int get hashCode => Object.hash(source, id, style);

  @override
  void operator []=(String key, String value) =>
      throw UnsupportedError('Owned effect declaration view is read-only.');

  @override
  void clear() =>
      throw UnsupportedError('Owned effect declaration view is read-only.');

  @override
  String? remove(Object? key) =>
      throw UnsupportedError('Owned effect declaration view is read-only.');
}
