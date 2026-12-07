import 'dart:async';
import 'dart:collection';

import 'package:coui_web/src/internal/surface_dom_owner_contract.dart';
import 'package:coui_web/src/internal/surface_dom_owner_stub.dart'
    if (dart.library.js_interop) 'package:coui_web/src/internal/surface_dom_owner_web.dart'
    as platform;
import 'package:jaspr/dom.dart' show RawText, Styles;
import 'package:jaspr/jaspr.dart';

const _kStartBoundary = RawText('<!--coui-surface-owner:start:v1-->');
const _kEndBoundary = RawText('<!--coui-surface-owner:end:v1-->');

/// Adds normal renderer ownership to an already-authored DOM declaration.
///
/// Internal, not barrel-exported. The first callsite is Button's null-key root;
/// keyed seats need a separately reviewed migration. It does not allocate ids,
/// apply material effects, or decide whether this surface draws a material.
Component ownSurfaceDomComponent(DomComponent base) {
  if (!const {'button', 'a'}.contains(base.tag.toLowerCase())) return base;
  if (base.key != null) {
    throw UnsupportedError('Keyed surface declaration seats are unsupported.');
  }
  return _SurfaceDomOwner(base: base);
}

class _SurfaceDomOwner extends StatefulComponent {
  const _SurfaceDomOwner({required this.base});

  final DomComponent base;

  @override
  State<_SurfaceDomOwner> createState() => _SurfaceDomOwnerState();
}

// Keep every authored child object and the live source list. Metadata lives
// inside the named root, so its public slot still targets one DomElement.
@immutable
class _SurfaceOwnerChildren extends ListBase<Component> {
  const _SurfaceOwnerChildren(this._source);

  final List<Component>? _source;

  @override
  int get length => (_source?.length ?? 0) + 2;

  @override
  Component operator [](int index) {
    RangeError.checkValidIndex(index, this);
    if (index == 0) return _kStartBoundary;
    if (index == length - 1) return _kEndBoundary;
    return _source![index - 1];
  }

  @override
  set length(int value) =>
      throw UnsupportedError('Normal boundary child view is read-only.');

  @override
  void operator []=(int index, Component value) =>
      throw UnsupportedError('Normal boundary child view is read-only.');
}

// A private snapshot of actual authored channels shadowed by an owned patch.
// This is source currentness, not a measured or expected style value.
class _SurfaceAuthoredInputs {
  _SurfaceAuthoredInputs(DomComponent base)
    : id = base.id,
      hasRawId = base.attributes?.containsKey('id') ?? false,
      rawId = base.attributes?['id'],
      hasRawStyle = base.attributes?.containsKey('style') ?? false,
      rawStyle = base.attributes?['style'],
      hasStyles = base.styles != null,
      properties = [
        for (final entry
            in base.styles?.properties.entries ??
                const <MapEntry<String, String>>[])
          (key: entry.key, value: entry.value),
      ];

  final String? id;
  final bool hasRawId;
  final String? rawId;
  final bool hasRawStyle;
  final String? rawStyle;
  final bool hasStyles;
  final List<({String key, String value})> properties;

  bool matches(DomComponent base) {
    if (id != base.id ||
        hasRawId != (base.attributes?.containsKey('id') ?? false) ||
        rawId != base.attributes?['id'] ||
        hasRawStyle != (base.attributes?.containsKey('style') ?? false) ||
        rawStyle != base.attributes?['style'] ||
        hasStyles != (base.styles != null)) {
      return false;
    }
    final current =
        base.styles?.properties.entries.toList() ??
        const <MapEntry<String, String>>[];
    if (current.length != properties.length) return false;
    for (var index = 0; index < current.length; index++) {
      if (current[index].key != properties[index].key ||
          current[index].value != properties[index].value) {
        return false;
      }
    }
    return true;
  }
}

// Only owned id/style overrides differ. The base phase passes the original
// caller map directly; an overlay delegates equality to that same source pair.
@immutable
class _SurfacePatchedAttributes extends MapBase<String, String> {
  const _SurfacePatchedAttributes(
    this.source,
    this.id,
    this.style,
    this.requireCurrentAuthoredInputs,
  );

  final Map<String, String>? source;
  final String? id;
  final String? style;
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
    if (id != null && !(source?.containsKey('id') ?? false)) yield 'id';
    if (style != null && !(source?.containsKey('style') ?? false)) {
      yield 'style';
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _SurfacePatchedAttributes &&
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

class _SurfaceDomOwnerState extends State<_SurfaceDomOwner> {
  Object _sourceEpoch = Object();
  SurfaceDomPatch? _patch;
  _SurfaceAuthoredInputs? _authoredInputs;
  DomComponent? _declaration;
  SurfaceDomCommitAck? _ack;
  int _sequence = 0;
  int _acknowledgedSequence = -1;
  Completer<SurfaceDomCommitAck>? _pending;
  void Function()? _revokeNode;

  void _invalidateSource() {
    _sourceEpoch = Object();
    _patch = null;
    _authoredInputs = null;
    _declaration = null;
    _ack = null;
    _acknowledgedSequence = -1;
    final pending = _pending;
    _pending = null;
    pending?.completeError(
      StateError('Normal surface source lifetime changed.'),
    );
    _revokeNode?.call();
    _revokeNode = null;
  }

  void _requireSource(Object epoch, DomComponent base) {
    if (!mounted ||
        !identical(_sourceEpoch, epoch) ||
        !identical(component.base, base)) {
      throw StateError('Normal surface source lifetime changed.');
    }
    if (!(_authoredInputs?.matches(base) ?? false)) {
      throw StateError('Normal surface authored inputs changed.');
    }
  }

  SurfaceDomCommitAck _readCurrent() {
    final ack = _ack;
    if (ack == null ||
        _acknowledgedSequence != _sequence ||
        ack.sequence != _sequence ||
        !identical(ack.declaration, _declaration)) {
      throw StateError('Normal surface declaration commit is pending.');
    }
    ack.requireCurrent();
    return ack;
  }

  Future<SurfaceDomCommitAck> _commitPatch(SurfaceDomPatch patch) {
    _requireSource(patch.sourceEpoch, component.base);
    if (_pending != null) {
      throw StateError('One normal surface declaration commit at a time.');
    }
    final pending = Completer<SurfaceDomCommitAck>();
    _pending = pending;
    setState(() => _patch = patch);
    return pending.future;
  }

  @override
  Component build(BuildContext context) {
    final base = component.base;
    final authored = _authoredInputs;
    if (authored != null && !authored.matches(base)) _invalidateSource();
    _authoredInputs ??= _SurfaceAuthoredInputs(base);
    final epoch = _sourceEpoch;
    final patch = _patch;
    late final DomComponent declaration;
    void requireCurrentAuthoredInputs() {
      // Retired views remain readable for Jaspr's ordinary old/new diff. The
      // unchanged cached declaration identity guard rejects them after update.
      if (identical(_sourceEpoch, epoch) &&
          identical(_declaration, declaration)) {
        _requireSource(epoch, base);
      }
    }

    final hasPatch = patch?.generatedId != null || patch?.styleText != null;
    final attributes = hasPatch
        ? _SurfacePatchedAttributes(
            base.attributes,
            patch?.generatedId,
            patch?.styleText,
            requireCurrentAuthoredInputs,
          )
        : base.attributes;
    declaration =
        Component.element(
              tag: base.tag,
              id: patch?.generatedId ?? base.id,
              classes: base.classes,
              // Owned id/style changes are real renderer changes even when a
              // caller map has custom equality. Authored values remain live.
              styles: hasPatch ? Styles.combine([?base.styles]) : base.styles,
              attributes: attributes,
              events: base.events,
              children: _SurfaceOwnerChildren(base.children),
              key: base.key,
            )
            as DomComponent;
    _declaration = declaration;
    final sequence = ++_sequence;
    if (platform.kSupportsSurfaceDomRegistration && context.binding.isClient) {
      context.binding.addPostFrameCallback(() {
        if (!mounted ||
            !identical(_sourceEpoch, epoch) ||
            !identical(_declaration, declaration) ||
            _sequence != sequence) {
          return;
        }
        _acknowledgedSequence = sequence;
        try {
          _ack = platform.readSurfaceDomCommit(
            context,
            declaration,
            epoch,
            sequence,
            () => _requireSource(epoch, base),
          );
          _revokeNode ??= platform.registerSurfaceDomComponent(
            context,
            declaration,
            () => _requireSource(epoch, base),
            readCommit: _readCurrent,
            commitPatch: _commitPatch,
          );
          final pending = _pending;
          final ack = _readCurrent();
          _pending = null;
          pending?.complete(ack);
        } on Object catch (error, stack) {
          final pending = _pending;
          _pending = null;
          if (pending == null) rethrow;
          pending.completeError(error, stack);
        }
      });
    }
    return declaration;
  }

  @override
  void didUpdateComponent(_SurfaceDomOwner oldComponent) {
    _invalidateSource();
    super.didUpdateComponent(oldComponent);
  }

  @override
  void deactivate() {
    _invalidateSource();
    super.deactivate();
  }

  @override
  void activate() {
    _invalidateSource();
    super.activate();
  }

  @override
  void dispose() {
    _invalidateSource();
    super.dispose();
  }
}
