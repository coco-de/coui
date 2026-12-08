import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'docs_button_consumed_padding.dart';
import 'docs_button_consumed_surface.dart';
import 'docs_capture_surface.dart';

/// Legacy concrete facade over the same consumed padding reader.
final class NativeDocsCapturePadding
    implements NativeButtonConsumedPaddingRoles {
  NativeDocsCapturePadding._(this.surface, this._consumed);

  factory NativeDocsCapturePadding.bind({
    required NativeDocsCaptureSurface surface,
  }) => NativeDocsCapturePadding._(
    surface,
    NativeButtonConsumedPadding.bind(surface: surface),
  );

  static const String quantity = NativeButtonConsumedPadding.quantity;
  @override
  final NativeDocsCaptureSurface surface;
  final NativeButtonConsumedPadding _consumed;
  Element get containerElement => _consumed.containerElement;
  Container get container => _consumed.container;
  Element? get animationElement => _consumed.animationElement;
  AnimatedContainer? get animationTarget => _consumed.animationTarget;
  Element get paddingElement => _consumed.paddingElement;
  Padding get paddingDeclaration => _consumed.paddingDeclaration;
  RenderPadding get renderPadding => _consumed.renderPadding;
  Element get contentElement => _consumed.contentElement;
  @override
  TextDirection? get textDirection => _consumed.textDirection;
  @override
  EdgeInsets get ownPadding => _consumed.ownPadding;
  @override
  EdgeInsets get borderInsets => _consumed.borderInsets;
  @override
  EdgeInsets get renderedPadding => _consumed.renderedPadding;
  bool get expandedConstraintProvenanceProved => false;
  @override
  void requireCurrent() => _consumed.requireCurrent();
}
