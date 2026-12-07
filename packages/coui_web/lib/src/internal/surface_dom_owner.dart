import 'dart:collection';

import 'package:coui_web/src/internal/surface_dom_owner_contract.dart';
import 'package:coui_web/src/internal/surface_dom_owner_inputs.dart';
import 'package:coui_web/src/internal/surface_dom_owner_lifecycle.dart';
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

class _SurfaceDomOwnerState extends State<_SurfaceDomOwner> {
  final _lifecycle =
      SurfaceDomOwnerLifecycle<DomComponent, SurfaceDomCommitAck>(
        sequenceOf: (ack) => ack.sequence,
        declarationOf: (ack) => ack.declaration,
        requireCurrent: (ack) => ack.requireCurrent(),
      );
  SurfaceDomPatch? _patch;
  SurfaceAuthoredInputs? _authoredInputs;
  void Function()? _revokeNode;

  void _invalidateSource() {
    _lifecycle.invalidateSource(
      clearSourceValues: () {
        _patch = null;
        _authoredInputs = null;
      },
    );
    _revokeNode?.call();
    _revokeNode = null;
  }

  void _requireSource(Object epoch, DomComponent base) {
    if (!mounted ||
        !_lifecycle.isSource(epoch) ||
        !identical(component.base, base)) {
      throw StateError('Normal surface source lifetime changed.');
    }
    if (!(_authoredInputs?.matches(base) ?? false)) {
      throw StateError('Normal surface authored inputs changed.');
    }
  }

  Future<SurfaceDomCommitAck> _commitPatch(SurfaceDomPatch patch) {
    _requireSource(patch.sourceEpoch, component.base);
    final pending = _lifecycle.beginCommit();
    setState(() => _patch = patch);
    return pending;
  }

  @override
  Component build(BuildContext context) {
    final base = component.base;
    final authored = _authoredInputs;
    if (authored != null && !authored.matches(base)) _invalidateSource();
    _authoredInputs ??= SurfaceAuthoredInputs(base);
    final epoch = _lifecycle.sourceEpoch;
    final patch = _patch;
    late final DomComponent declaration;
    void requireCurrentAuthoredInputs() {
      // Retired views remain readable for Jaspr's ordinary old/new diff. The
      // unchanged cached declaration identity guard rejects them after update.
      _lifecycle.guardCurrentDeclaration(
        epoch,
        declaration,
        () => _requireSource(epoch, base),
      );
    }

    final hasPatch = patch?.generatedId != null || patch?.styleText != null;
    final attributes = hasPatch
        ? SurfacePatchedAttributes(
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
    final sequence = _lifecycle.declare(declaration);
    if (platform.kSupportsSurfaceDomRegistration && context.binding.isClient) {
      context.binding.addPostFrameCallback(() {
        if (!mounted ||
            !_lifecycle.isCurrentDeclaration(epoch, declaration, sequence)) {
          return;
        }
        _lifecycle.acknowledgedSequence = sequence;
        try {
          _lifecycle.acknowledgment = platform.readSurfaceDomCommit(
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
            readCommit: _lifecycle.readCurrent,
            commitPatch: _commitPatch,
          );
          _lifecycle.completePending();
        } on Object catch (error, stack) {
          if (!_lifecycle.failPending(error, stack)) {
            rethrow;
          }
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
