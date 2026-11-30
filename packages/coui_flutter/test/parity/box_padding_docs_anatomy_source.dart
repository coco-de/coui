import 'package:docs_core/internal/preview/flutter_stage.dart' show DocsStage;
import 'package:flutter/rendering.dart' show RenderDecoratedBox, RenderPadding;
import 'package:flutter/widgets.dart';

import '../../../../tool/parity/src/model/box_observation_source_spec.dart';
import 'box_padding_observation.dart';
import 'box_padding_preview_receipts.dart';
import 'box_padding_scene_units.dart' show SceneBoxSourceBinding;

const kDocsAnatomyNativeAuthority =
    'OfficialPreviewReceipts: actual Anatomy factory return -> '
    'DocsStage.build ConstrainedBox.child -> Container; content opaque';

/// Selects only the current public owned path of a recorded normal operation.
/// The existing current-container reader remains responsible for value reads.
SceneBoxSourceBinding bindDocsAnatomyBoxSource({
  required Element captureRoot,
  required Widget registryResult,
  required BoxObservationSourceSpec source,
  required SceneValueAuthority expectedAuthority,
  required ValidatedPreviewReceipt? receipt,
}) {
  if (source != BoxObservationSourceSpec.docsStage ||
      expectedAuthority.tag != 'Anatomy') {
    throw const BoxObservationError(
      'DOCS_ANATOMY_SOURCE_AUTHORITY_MISMATCH',
      'Only the predeclared Anatomy own-frame source is supported.',
    );
  }
  if (receipt == null) {
    throw const BoxObservationError(
      'MISSING_MOUNTED_PREVIEW_RECEIPT',
      'The original Anatomy operation has no current mounted receipt.',
    );
  }
  receipt.requireCurrent();
  if (!identical(receipt.captureRoot, captureRoot) ||
      !identical(receipt.result, registryResult) ||
      !receipt.sceneValueAuthority.sameValue(expectedAuthority) ||
      captureRoot.runtimeType != StatelessElement ||
      captureRoot.widget.runtimeType != KeyedSubtree) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_MOUNTED_RECEIPT_CHANGED',
      'Keep the existing keyed operation and its declared scene authority.',
    );
  }
  final result = _direct(captureRoot, registryResult);
  if (!identical(result, receipt.registryResultElement) ||
      registryResult.runtimeType != DocsStage ||
      result.runtimeType != StatelessElement) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_NORMAL_FACTORY_REQUIRED',
      'The recorded original operation must return the exact public DocsStage.',
    );
  }
  final stage = registryResult as DocsStage;
  if (stage.compact || stage.flatBottom) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_STAGE_PARAMETERS_CHANGED',
      'The Anatomy factory uses the ordinary noncompact, whole stage.',
    );
  }
  final constrained = _single(result);
  if (constrained.widget.runtimeType != ConstrainedBox ||
      constrained.runtimeType != SingleChildRenderObjectElement) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_DECLARED_CONSTRAINT_ROUTE_CHANGED',
      'Keep the exact normal public ConstrainedBox route.',
    );
  }
  final container = _direct(
    constrained,
    (constrained.widget as ConstrainedBox).child!,
  );
  if (container.widget.runtimeType != Container ||
      container.runtimeType != StatelessElement) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_DECLARED_CONTAINER_ROUTE_CHANGED',
      'Keep the source-owned direct public Container.',
    );
  }
  final frame = container.widget as Container;
  final decoration = frame.decoration;
  final content = frame.child;
  if (frame.padding?.runtimeType != EdgeInsets ||
      decoration.runtimeType != BoxDecoration ||
      (decoration! as BoxDecoration).border != null ||
      frame.color != null ||
      frame.foregroundDecoration != null ||
      frame.alignment != null ||
      frame.constraints != null ||
      frame.margin != null ||
      frame.transform != null ||
      frame.clipBehavior != Clip.none ||
      content?.runtimeType != Center) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_OWN_FRAME_PARAMETERS_CHANGED',
      'The current normal frame must retain its own padding '
          'and border-free route.',
    );
  }
  final body = content!;
  final decorationElement = _single(container);
  if (decorationElement.widget.runtimeType != DecoratedBox ||
      decorationElement.runtimeType != SingleChildRenderObjectElement) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_GENERATED_CONTAINER_SLOTS_CHANGED',
      'The normal Container must retain its declared decoration slot.',
    );
  }
  final decorated = decorationElement.widget as DecoratedBox;
  final paddingElement = _direct(decorationElement, decorated.child!);
  if (!identical(decorated.decoration, decoration) ||
      decorated.position != DecorationPosition.background ||
      paddingElement.widget.runtimeType != Padding ||
      paddingElement.runtimeType != SingleChildRenderObjectElement) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_GENERATED_CONTAINER_SLOTS_CHANGED',
      'The actual direct Padding must belong to this declared decoration.',
    );
  }
  final padding = paddingElement.widget as Padding;
  final contentElement = _direct(paddingElement, body);
  final decorationRender = decorationElement.renderObject;
  final paddingRender = paddingElement.renderObject;
  // Framework setters retain the previous allocation when values are equal.
  // Current parameters use public value equality; owned node edges stay exact.
  if (padding.padding.runtimeType != EdgeInsets ||
      !identical(padding.child, body) ||
      contentElement.runtimeType != SingleChildRenderObjectElement ||
      decorationRender is! RenderDecoratedBox ||
      decorationRender.runtimeType != RenderDecoratedBox ||
      paddingRender is! RenderPadding ||
      paddingRender.runtimeType != RenderPadding ||
      decorationRender.decoration.runtimeType != BoxDecoration ||
      decorationRender.decoration != decoration ||
      decorationRender.position != DecorationPosition.background ||
      !identical(decorationRender.child, paddingRender) ||
      !identical(paddingRender.parent, decorationRender) ||
      paddingRender.padding.runtimeType != EdgeInsets ||
      paddingRender.padding != padding.padding ||
      !identical(paddingRender.child, contentElement.renderObject) ||
      !identical(contentElement.renderObject!.parent, paddingRender)) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_GENERATED_CONTAINER_SLOTS_CHANGED',
      'Keep the public generated parameter '
          'and complete render child identities.',
    );
  }
  // The whole forwarded content is opaque. Neither the demo nor its state,
  // styles, children or render descendants establish this Container's inset.
  final scope = BoxProducerScope(
    producer: result,
    suppliedSlots: [body],
  )..requireOwned(container);
  receipt.requireCurrent();
  return (
    authority: kDocsAnatomyNativeAuthority,
    registryResultElement: result,
    fieldUnitElement: result,
    paddingSource: container,
    frameSource: container,
    scope: scope,
    readerId: 'current-container-v1',
  );
}

Element _single(Element element) {
  final children = <Element>[];
  element.visitChildren(children.add);
  return requireOneBoxOwner(children, 'one declared Anatomy child');
}

Element _direct(Element parent, Widget expected) {
  final child = _single(parent);
  if (!identical(child.widget, expected)) {
    throw const BoxObservationError(
      'DOCS_ANATOMY_DECLARED_CHILD_CHANGED',
      'The current direct child must be the original public declaration.',
    );
  }
  return child;
}
