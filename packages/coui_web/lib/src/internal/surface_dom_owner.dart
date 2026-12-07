import 'dart:collection';

import 'package:coui_web/src/internal/surface_dom_owner_stub.dart'
    if (dart.library.js_interop) 'package:coui_web/src/internal/surface_dom_owner_web.dart'
    as platform;
import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';

const _kStartBoundary = RawText('<!--coui-surface-owner:start:v1-->');
const _kEndBoundary = RawText('<!--coui-surface-owner:end:v1-->');

/// Adds normal renderer ownership to an already-authored DOM declaration.
///
/// Internal, not barrel-exported. The first callsite is Button's null-key root;
/// keyed seats need a separately reviewed migration. It does not allocate ids,
/// apply material effects, or decide whether this surface draws a material.
Component ownSurfaceDomComponent(DomComponent base) {
  // Public Button.tag remains unrestricted. Other roots keep the original
  // renderer/legacy path, including void and raw-text HTML content models.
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
    final declaration =
        Component.element(
              tag: base.tag,
              id: base.id,
              classes: base.classes,
              styles: base.styles,
              attributes: base.attributes,
              events: base.events,
              children: _SurfaceOwnerChildren(base.children),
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
