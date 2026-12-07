import 'dart:collection';

import 'package:coui_web/src/internal/surface_dom_owner_stub.dart'
    if (dart.library.js_interop)
      'package:coui_web/src/internal/surface_dom_owner_web.dart'
    as platform;
import 'package:jaspr/jaspr.dart';

const _kSurfaceOwnerAttribute = 'data-coui-surface-owner';
const _kSurfaceOwnerValue = 'true';

/// Adds normal renderer ownership to an already-authored DOM declaration.
///
/// Internal, not barrel-exported. The first callsite is Button's null-key root;
/// keyed seats need a separately reviewed migration. It does not allocate ids,
/// apply material effects, or decide whether this surface draws a material.
Component ownSurfaceDomComponent(DomComponent base) {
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

// Keep authored values live. Jaspr compares OLD attributes != NEW attributes;
// delegate that comparison to the same original map pair, including null.
// Only the view handle is immutable; its caller-owned backing values stay live.
@immutable
class _SurfaceOwnerAttributes extends MapBase<String, String> {
  const _SurfaceOwnerAttributes(this._source);

  final Map<String, String>? _source;

  void _checkReserved() {
    if (_source?.containsKey(_kSurfaceOwnerAttribute) ?? false) {
      throw StateError('Normal surface ownership attribute is reserved.');
    }
  }

  @override
  String? operator [](Object? key) {
    _checkReserved();
    return key == _kSurfaceOwnerAttribute ? _kSurfaceOwnerValue : _source?[key];
  }

  @override
  Iterable<String> get keys sync* {
    _checkReserved();
    yield* _source?.keys ?? const <String>[];
    yield _kSurfaceOwnerAttribute;
  }

  @override
  bool operator ==(Object other) =>
      other is _SurfaceOwnerAttributes && _source == other._source;

  @override
  int get hashCode => _source?.hashCode ?? 0;

  @override
  void operator []=(String key, String value) =>
      throw UnsupportedError('Normal declaration attribute view is read-only.');

  @override
  void clear() =>
      throw UnsupportedError('Normal declaration attribute view is read-only.');

  @override
  String? remove(Object? key) =>
      throw UnsupportedError('Normal declaration attribute view is read-only.');
}

class _SurfaceDomCommit {
  const _SurfaceDomCommit(this.base);

  final DomComponent base;
}

class _SurfaceDomOwnerState extends State<_SurfaceDomOwner> {
  _SurfaceDomCommit? _pending;
  void Function()? _revokeNode;

  void _revoke() {
    _pending = null;
    _revokeNode?.call();
    _revokeNode = null;
  }

  @override
  Component build(BuildContext context) {
    _revoke();
    final base = component.base;
    final attributes = _SurfaceOwnerAttributes(base.attributes)
      .._checkReserved();
    final declaration =
        Component.element(
              tag: base.tag,
              id: base.id,
              classes: base.classes,
              styles: base.styles,
              attributes: attributes,
              events: base.events,
              children: base.children,
              key: base.key,
            )
            as DomComponent;
    final commit = _SurfaceDomCommit(base);
    _pending = commit;
    if (platform.kSupportsSurfaceDomRegistration && context.binding.isClient) {
      context.binding.addPostFrameCallback(() {
        if (!mounted || !identical(_pending, commit)) return;
        void requireCommitCurrent() {
          if (!mounted ||
              !identical(_pending, commit) ||
              !identical(component.base, commit.base)) {
            throw StateError('Normal surface declaration commit changed.');
          }
        }

        _revokeNode = platform.registerSurfaceDomComponent(
          context,
          declaration,
          requireCommitCurrent,
        );
      });
    }
    return declaration;
  }

  @override
  void didUpdateComponent(_SurfaceDomOwner oldComponent) {
    _revoke();
    super.didUpdateComponent(oldComponent);
  }

  @override
  void deactivate() {
    _revoke();
    super.deactivate();
  }

  @override
  void activate() {
    _revoke();
    super.activate();
  }

  @override
  void dispose() {
    _revoke();
    super.dispose();
  }
}
