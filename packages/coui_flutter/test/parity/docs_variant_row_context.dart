import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../../tool/parity/src/model/docs_normal_capture_context.dart';
import '../../../../tool/parity/src/model/docs_surface_context_audit.dart';
import 'docs_variant_row_body.dart';
import 'docs_variant_row_surface.dart';

/// The opt-in host belongs inside the ordinary test shell's MediaQuery.
/// It retains platform preferences and adds no text-scaling override.
final class NativeDocsNormalCaptureHost extends StatelessWidget {
  const NativeDocsNormalCaptureHost({
    required this.profile,
    required this.child,
    super.key,
  });

  final DocsNormalCaptureProfile profile;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData.fromView(
      View.of(context),
      platformData: MediaQuery.of(context),
    ),
    child: child,
  );
}

/// Actual host identities are held before the source read, never rebaselined.
/// A receipt is acquired only after the caller has sealed the selected source.
final class NativeDocsNormalCaptureContext {
  NativeDocsNormalCaptureContext._(
    this.host,
    this.hostElement,
    this.body,
    this._initial,
  );

  factory NativeDocsNormalCaptureContext.bind({
    required NativeDocsNormalCaptureHost host,
    required Element hostElement,
    required NativeDocsVariantRowBodyWitness body,
  }) {
    final initial = _readHost(host, hostElement, body);
    return NativeDocsNormalCaptureContext._(
      host,
      hostElement,
      body,
      initial,
    )..requireCurrent();
  }

  final NativeDocsNormalCaptureHost host;
  final Element hostElement;
  final NativeDocsVariantRowBodyWitness body;
  final _ContextSnapshot _initial;
  NativeDocsVariantRowSurfaceRead? _selected;
  _ContextSnapshot? _roles;
  DocsNormalCaptureContextReceipt? _receipt;
  String? _checkpointJson;
  Object? _failure;
  StackTrace? _failureStack;

  /// Historical receipt data survives currentness rejection or normal unmount.
  DocsNormalCaptureContextReceipt? get retainedReceipt => _receipt;

  void requireCurrent() {
    _initial.requireSame(_readHost(host, hostElement, body));
    final selected = _selected;
    final roles = _roles;
    if (selected != null && roles != null) {
      roles.requireSame(_readRoles(selected, host.profile));
    }
  }

  void requireFor({
    required NativeDocsVariantRowBodyWitness actualBody,
    required NativeDocsVariantRowSurfaceRead selectedRead,
  }) {
    if (!identical(actualBody, body) ||
        !identical(selectedRead.surface.body, body) ||
        (_selected != null && !identical(selectedRead, _selected))) {
      throw StateError('DOCS_NORMAL_CONTEXT_FOREIGN_OWNER');
    }
    selectedRead.requireFor(
      selectedRead.surface,
      body.input.bodyCase.originalRequest,
    );
    requireCurrent();
  }

  /// One source/context acquisition; failure and success are both terminal.
  DocsNormalCaptureContextReceipt read({
    required NativeDocsVariantRowSurfaceRead selectedRead,
    required Map<String, Object?> checkpoint,
  }) {
    final serialized = jsonEncode(checkpoint);
    if ((_selected != null && !identical(selectedRead, _selected)) ||
        (_checkpointJson != null && _checkpointJson != serialized)) {
      throw StateError('DOCS_NORMAL_CONTEXT_ACQUISITION_CHANGED');
    }
    _selected = selectedRead;
    _checkpointJson = serialized;
    final failure = _failure;
    if (failure != null) {
      Error.throwWithStackTrace(failure, _failureStack!);
    }
    final held = _receipt;
    if (held != null) {
      requireFor(actualBody: body, selectedRead: selectedRead);
      return held;
    }
    try {
      requireFor(actualBody: body, selectedRead: selectedRead);
      final roles = _readRoles(selectedRead, host.profile);
      final consumed = Map<String, Object?>.of(_initial.json)
        ..['roles'] = roles.json['roles'];
      final locale = Map<String, Object?>.from(consumed['locale']! as Map)
        ..addAll(roles.json['locale']! as Map<String, Object?>);
      final direction = Map<String, Object?>.from(consumed['direction']! as Map)
        ..addAll(roles.json['direction']! as Map<String, Object?>);
      final scaling = Map<String, Object?>.from(consumed['textScaling']! as Map)
        ..addAll(roles.json['textScaling']! as Map<String, Object?>);
      consumed
        ..['locale'] = locale
        ..['direction'] = direction
        ..['textScaling'] = scaling;
      final receipt = DocsNormalCaptureContextReceipt(
        profile: host.profile,
        request: body.input.bodyCase.originalRequest,
        sourceRecord: selectedRead.record,
        bodyCaseValueSha256: body.input.bodyCase.caseSha256,
        platform: 'flutter',
        consumed: consumed,
        checkpoint: checkpoint,
      );
      _roles = roles;
      requireFor(actualBody: body, selectedRead: selectedRead);
      return _receipt = receipt;
    } on Object catch (error, stack) {
      _failure = error;
      _failureStack = stack;
      rethrow;
    }
  }
}

final class _ContextSnapshot {
  const _ContextSnapshot(this.json, this.identities);

  final Map<String, Object?> json;
  final List<Object?> identities;

  void requireSame(_ContextSnapshot current) {
    if (jsonEncode(json) != jsonEncode(current.json) ||
        identities.length != current.identities.length ||
        identities.indexed.any(
          (entry) => !identical(entry.$2, current.identities[entry.$1]),
        )) {
      throw StateError('DOCS_NORMAL_CONTEXT_CHANGED');
    }
  }
}

_ContextSnapshot _readHost(
  NativeDocsNormalCaptureHost host,
  Element hostElement,
  NativeDocsVariantRowBodyWitness body,
) {
  body.requireCurrent();
  if (!hostElement.mounted || !identical(hostElement.widget, host)) {
    throw StateError('DOCS_NORMAL_CONTEXT_HOST_CHANGED');
  }
  final request = body.input.bodyCase.originalRequest;
  if (!identical(DocsNormalCaptureProfile.fromRequest(request), host.profile)) {
    throw StateError('DOCS_NORMAL_CONTEXT_PROFILE_CHANGED');
  }
  final ancestors = <Element>[];
  body.stageElement.visitAncestorElements((element) {
    ancestors.add(element);
    return true;
  });
  if (!ancestors.contains(hostElement)) {
    throw StateError('DOCS_NORMAL_CONTEXT_HOST_ANCESTRY_CHANGED');
  }
  final stage = body.stageElement.findRenderObject();
  if (stage is! RenderConstrainedBox || !stage.attached || !stage.hasSize) {
    throw StateError('DOCS_NORMAL_CONTEXT_STAGE_NOT_LAID_OUT');
  }
  final renderView = _viewFor(stage);
  final view = View.of(body.stageElement);
  if (renderView == null ||
      !renderView.hasConfiguration ||
      !identical(renderView.flutterView, view)) {
    throw StateError('DOCS_NORMAL_CONTEXT_VIEW_OWNER_CHANGED');
  }
  final mediaElement = body.stageElement
      .getElementForInheritedWidgetOfExactType<MediaQuery>();
  final directionElement = body.stageElement
      .getElementForInheritedWidgetOfExactType<Directionality>();
  final media = mediaElement?.widget as MediaQuery?;
  final direction = directionElement?.widget as Directionality?;
  final locale = Localizations.maybeLocaleOf(body.stageElement);
  final profile = host.profile;
  final logical = view.physicalSize / view.devicePixelRatio;
  final configuration = renderView.configuration;
  if (media == null ||
      media.data.size != logical ||
      media.data.devicePixelRatio != view.devicePixelRatio ||
      logical.width != profile.logicalWidth ||
      logical.height != profile.logicalHeight ||
      view.devicePixelRatio != profile.devicePixelRatio ||
      renderView.size != logical ||
      configuration.devicePixelRatio != view.devicePixelRatio ||
      !configuration.logicalConstraints.isTight ||
      configuration.logicalConstraints.smallest != logical ||
      !configuration.physicalConstraints.isTight ||
      configuration.physicalConstraints.smallest != view.physicalSize ||
      locale?.toLanguageTag() != profile.localeTag ||
      direction?.textDirection.name != profile.textDirection) {
    throw StateError('DOCS_NORMAL_CONTEXT_PROFILE_NOT_CONSUMED');
  }
  final incoming = stage.constraints;
  if (incoming.minWidth != 0 ||
      incoming.maxWidth != profile.logicalWidth ||
      incoming.minHeight != 0 ||
      incoming.maxHeight != double.infinity) {
    throw StateError('DOCS_NORMAL_CONTEXT_ALLOCATION_NOT_CONSUMED');
  }
  return _ContextSnapshot(
    {
      'host': {
        'origin': 'actual-normal-inner-MediaQuery-host',
        'widgetType': host.runtimeType.toString(),
        'retainedHostAndStageMounted': true,
        'ancestorCountToRoot': ancestors.length,
      },
      'view': {
        'origin': 'actual-RenderView-and-FlutterView',
        'physicalSize': _size(view.physicalSize),
        'devicePixelRatio': view.devicePixelRatio,
        'logicalSize': _size(logical),
        'renderViewSize': _size(renderView.size),
        'logicalConstraints': _constraints(configuration.logicalConstraints),
        'physicalConstraints': _constraints(configuration.physicalConstraints),
        'ambientMediaQuerySize': _size(media.data.size),
        'ambientMediaQueryDevicePixelRatio': media.data.devicePixelRatio,
      },
      'stage': {
        'origin': 'actual-retained-stage-RenderConstrainedBox',
        'incomingConstraints': _constraints(incoming),
        'additionalConstraints': _constraints(stage.additionalConstraints),
        'outputSize': _size(stage.size),
      },
      'roles': <String, Object?>{},
      'locale': {'ambientAtStage': locale?.toLanguageTag()},
      'direction': {'ambientAtStage': direction?.textDirection.name},
      'textScaling': {
        'hostOverride': 'none',
        'ambientAtStage': _scaler(media.data.textScaler),
        'arbitraryMappingReconstructed': false,
      },
    },
    [
      hostElement,
      host,
      host.child,
      body.stageElement,
      stage,
      ...ancestors,
      ...ancestors.map((element) => element.widget),
      renderView,
      configuration,
      view,
      mediaElement,
      media,
      media.data.textScaler,
      directionElement,
      direction,
    ],
  );
}

_ContextSnapshot _readRoles(
  NativeDocsVariantRowSurfaceRead selected,
  DocsNormalCaptureProfile profile,
) {
  selected.requireFor(selected.surface, selected.surface.recipe.request);
  final surface = selected.surface;
  final owners = <RenderObjectElement>[];
  void visit(Element element) {
    if (element is RenderObjectElement &&
        identical(element.renderObject, surface.text)) {
      owners.add(element);
    }
    element.visitChildren(visit);
  }

  visit(surface.textElement);
  if (owners.length != 1 || owners.single.widget is! RichText) {
    throw StateError('DOCS_NORMAL_CONTEXT_TEXT_OWNER_CHANGED');
  }
  final textOwner = owners.single;
  final richText = textOwner.widget as RichText;
  final mediaElement = textOwner
      .getElementForInheritedWidgetOfExactType<MediaQuery>();
  final directionElement = textOwner
      .getElementForInheritedWidgetOfExactType<Directionality>();
  final media = mediaElement?.widget as MediaQuery?;
  final direction = directionElement?.widget as Directionality?;
  final locale = Localizations.maybeLocaleOf(textOwner);
  requireNativeDocsNormalTextProfile(
    profile: profile,
    textOwner: textOwner,
    paragraph: surface.text,
  );
  final roles = <String, Object?>{};
  final expectedView = _viewFor(surface.geometry);
  final identities = <Object?>[
    textOwner,
    richText,
    richText.textScaler,
    surface.text.textScaler,
    mediaElement,
    media,
    media?.data.textScaler,
    directionElement,
    direction,
  ];
  for (final entry in {
    'geometry': surface.geometry,
    'paint': surface.paint,
    'text': surface.text,
  }.entries) {
    final box = entry.value;
    final view = _viewFor(box);
    if (!box.attached ||
        !box.hasSize ||
        view == null ||
        !identical(view, expectedView)) {
      throw StateError('DOCS_NORMAL_CONTEXT_ROLE_NOT_LAID_OUT');
    }
    roles[entry.key] = {
      'incomingConstraints': _constraints(box.constraints),
      'renderViewReached': true,
    };
    identities
      ..add(box)
      ..add(box.owner);
    RenderObject? ancestor = box.parent;
    final ancestors = <RenderObject>{box};
    while (ancestor != null) {
      if (!ancestors.add(ancestor)) {
        throw StateError('DOCS_NORMAL_CONTEXT_RENDER_PARENT_CYCLE');
      }
      identities.add(ancestor);
      ancestor = ancestor.parent;
    }
  }
  return _ContextSnapshot(
    {
      'roles': roles,
      'locale': {
        'ambientAtRichText': locale?.toLanguageTag(),
        'declaredRichText': richText.locale?.toLanguageTag(),
        'usedParagraph': surface.text.locale?.toLanguageTag(),
      },
      'direction': {
        'ambientAtRichText': direction?.textDirection.name,
        'declaredRichText': richText.textDirection?.name,
        'usedParagraph': surface.text.textDirection.name,
      },
      'textScaling': {
        'ambientAtRichText': media == null
            ? null
            : _scaler(media.data.textScaler),
        'declaredRichText': _scaler(richText.textScaler),
        'usedParagraph': _scaler(surface.text.textScaler),
      },
    },
    identities,
  );
}

/// Checks real mounted text consumption without rewriting original overrides.
/// A consistent explicit override still cannot claim a different v1 profile.
void requireNativeDocsNormalTextProfile({
  required DocsNormalCaptureProfile profile,
  required RenderObjectElement textOwner,
  required RenderParagraph paragraph,
}) {
  if (!textOwner.mounted ||
      !identical(textOwner.renderObject, paragraph) ||
      textOwner.widget is! RichText ||
      !paragraph.attached ||
      !paragraph.hasSize) {
    throw StateError('DOCS_NORMAL_CONTEXT_TEXT_OWNER_CHANGED');
  }
  final declaration = textOwner.widget as RichText;
  final direction = Directionality.maybeOf(textOwner);
  final locale = Localizations.maybeLocaleOf(textOwner);
  if (declaration.textScaler != paragraph.textScaler ||
      (declaration.textDirection ?? direction) != paragraph.textDirection ||
      (declaration.locale ?? locale) != paragraph.locale) {
    throw StateError('DOCS_NORMAL_CONTEXT_USED_TEXT_CHANGED');
  }
  if (paragraph.textDirection.name != profile.textDirection ||
      paragraph.locale?.toLanguageTag() != profile.localeTag) {
    throw StateError('DOCS_NORMAL_CONTEXT_USED_PROFILE_NOT_CONSUMED');
  }
}

RenderView? _viewFor(RenderObject object) {
  RenderObject? current = object;
  final visited = <RenderObject>{};
  while (current != null) {
    if (!visited.add(current)) {
      throw StateError('DOCS_NORMAL_CONTEXT_RENDER_PARENT_CYCLE');
    }
    if (current is RenderView) {
      return current;
    }
    current = current.parent;
  }
  return null;
}

Map<String, Object?> _constraints(BoxConstraints value) {
  if (!value.isNormalized) {
    throw StateError('DOCS_NORMAL_CONTEXT_CONSTRAINTS_NOT_NORMALIZED');
  }
  Map<String, Object?> bound(double actual) => actual == double.infinity
      ? const DocsContextBound.unbounded().toJson()
      : DocsContextBound.finite(actual).toJson();
  return {
    'minWidth': bound(value.minWidth),
    'maxWidth': bound(value.maxWidth),
    'minHeight': bound(value.minHeight),
    'maxHeight': bound(value.maxHeight),
  };
}

Map<String, Object?> _scaler(TextScaler actual) => {
  'publicNoScalingConstant': identical(actual, TextScaler.noScaling),
  'mapping': identical(actual, TextScaler.noScaling)
      ? 'observed-public-noScaling-constant'
      : 'unproved-arbitrary-scaling-function',
};

Map<String, Object?> _size(Size actual) => {
  'width': actual.width,
  'height': actual.height,
};
