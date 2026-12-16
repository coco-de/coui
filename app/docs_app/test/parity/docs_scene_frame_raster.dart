import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:coui_flutter/coui_flutter.dart' as coui;
import 'package:docs_app/src/markdown/docs_tag.dart';
import 'package:docs_app/src/markdown/docs_tag_registry.dart';
import 'package:docs_app/src/markdown/tags/docs_tags.dart';
import 'package:docs_core/internal/preview/flutter_card_view.dart'
    show FlutterDocsCardsLayout;
import 'package:docs_core/internal/preview/flutter_stage.dart'
    show DocsStage, FlutterDocsSizeSpec;
import 'package:docs_core/internal/preview/scene_file.dart';
import 'package:docs_core/previews/props/flutter_prop_previews.dart'
    show kFlutterPropPreviews;
import 'package:docs_core/shared/playground_spec.dart'
    show DocsPlaygroundChoice, DocsPlaygroundSpec, kDocsPlaygrounds;
import 'package:flutter/rendering.dart' as rendering;
import 'package:flutter/widgets.dart' as widgets;

import '../../../../packages/coui_flutter/test/parity/docs_original_button_role_surface.dart';
import '../../../../packages/coui_flutter/test/parity/docs_root_raster_geometry.dart';
import '../../../../packages/coui_flutter/test/parity/native_docs_authored_button_declaration.dart';
import '../../../../packages/coui_flutter/test/parity/native_original_role_lifecycle.dart';
import '../../../../tool/parity/src/model/box_observation_source_spec.dart';
import '../../../../tool/parity/src/model/docs_original_button_role_capture.dart';
import '../../../../tool/parity/src/model/docs_scene_frame_context.dart';
import '../../../../tool/parity/src/model/docs_surface_capture_request.dart';
import '../../../../tool/parity/src/source/docs_live_source_run.dart';
import '../../../../tool/parity/src/source/docs_original_button_role.dart';
import '../../../../tool/parity/src/source/docs_original_button_role_registry.dart';
import '../../../../tool/parity/src/source/docs_original_native_variant_row.dart';
import 'docs_button_root_read.dart';

typedef _OriginalButtonRole = ({
  String role,
  widgets.Element element,
  coui.Button button,
});
typedef _OriginalButtonRoles = ({
  widgets.Element frame,
  List<_OriginalButtonRole> roots,
});

/// Opt-in local raster fixture.
/// It is not a source, field, case or pair authenticator.
/// All six tags use the actual normal app return and its declared public edges.
/// The normal app registry owns nested Markdown; no supplied builder can enter.
final class NativeDocsSceneFrameMount
    implements NativeDocsOriginalRoleLifecycle {
  NativeDocsSceneFrameMount({
    required this.originalTag,
    this.contextProfile,
    this.originalVariantRowSource,
    List<DocsOriginalButtonRoleDeclaration>? originalRoleDeclarations,
  }) : originalRoleDeclarations = List.unmodifiable(
         originalRoleDeclarations ??
             const <DocsOriginalButtonRoleDeclaration>[],
       ) {
    if (originalTag.runtimeType != DocsTag ||
        !const {
          'Preview',
          'Anatomy',
          'VariantRow',
          'Playground',
          'SizeSpec',
          'Card',
        }.contains(originalTag.name)) {
      throw UnsupportedError('No normal scene-frame binding for this tag.');
    }
    _inputLiteral = _tagLiteral();
    _registry = buildDocsTagRegistry(onInternalLink: _handleIgnoreInternalLink);
    final builder = _registry.builderFor(originalTag.name);
    if (builder == null) throw StateError('DOCS_SCENE_FRAME_NO_NORMAL_BUILDER');
    _builder = builder;
    if (originalRoleDeclarations != null) {
      if (this.originalRoleDeclarations.isEmpty) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_COMPLETE_INPUTS_REQUIRED');
      }
      _originalRoleInput = this.originalRoleDeclarations.first.roleCase;
      for (final declaration in this.originalRoleDeclarations) {
        if (_originalRoleStates.containsKey(declaration)) {
          throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_DUPLICATE_DECLARATION');
        }
        _originalRoleStates[declaration] = _NativeOriginalButtonRoleState(
          declaration,
        );
      }
      _requirePrefactoryRoleInput();
    }
    if (originalTag.name == 'Playground') {
      final component = originalTag.attributes['component'];
      _playgroundSpec = kDocsPlaygrounds[component];
      _playgroundBuilder = kFlutterPropPreviews[component];
    }
  }

  static const maximumWireBytes = 16777216;
  static const unproved = <String, Object?>{
    'sourceAuthenticated': false,
    'pairEligible': false,
    'sharedCaseAuthenticated': false,
    'sharedFrameProved': false,
    'constraintCorrespondenceProved': false,
    'textScaleEquivalenceProved': false,
    'cropCorrespondenceProved': false,
    'wholePaintExtentProved': false,
  };

  final DocsTag originalTag;
  final DocsOriginalNativeVariantRowSource? originalVariantRowSource;
  final DocsSceneFrameContextProfile? contextProfile;

  /// Root-selected input, retained before the sole ordinary app factory.
  /// The legacy capture path leaves this absent and cannot enroll a read.
  @override
  final List<DocsOriginalButtonRoleDeclaration> originalRoleDeclarations;
  final widgets.GlobalKey _resultKey = widgets.GlobalKey();
  final widgets.GlobalKey _boundaryKey = widgets.GlobalKey();
  late final String _inputLiteral;
  late final DocsTagRegistry _registry;
  late final DocsTagBuilder _builder;
  DocsPlaygroundSpec? _playgroundSpec;
  Object? _playgroundBuilder;
  late final widgets.Widget widget = widgets.Builder(builder: _mount);
  widgets.Widget? _normalResult;
  widgets.KeyedSubtree? _keyedResult;
  _FrameBoundary? _boundary;
  _FrameSnapshot? _held;
  widgets.Element? _mountedReturnElement;
  widgets.Element? _mountedBoundaryElement;
  var _factoryCalls = 0;
  var _attempted = false;
  var _completed = false;
  var _retired = false;
  Object? _failure;
  Uint8List? _png;
  DocsOriginalButtonRoleCase? _originalRoleInput;
  DocsOriginalButtonRoleCapture? _originalRoleCapture;
  late final List<NativeDocsOriginalButtonRoleSurface> _originalRoleSurfaces;
  String? _originalRolePhase;
  late final Map<String, DocsSurfaceCaptureRecord> _originalRoleRecords = {};
  DocsLiveSourceEnrollment? _originalRoleEnrollment;
  final _originalRoleStates =
      Map<
        DocsOriginalButtonRoleDeclaration,
        _NativeOriginalButtonRoleState
      >.identity();

  Object? originalRoleProposalFailure(
    DocsOriginalButtonRoleDeclaration declaration,
  ) => _originalRoleState(declaration).proposalFailure;

  Object? originalRoleAbortFailure(
    DocsOriginalButtonRoleDeclaration declaration,
  ) => _originalRoleState(declaration).abortFailure;

  @override
  String? originalRoleSourceLiteral(
    DocsOriginalButtonRoleDeclaration declaration,
  ) => _originalRoleState(declaration).read?.retainedSourceLiteral;

  @override
  bool originalRoleOwnerRegistered(
    DocsOriginalButtonRoleDeclaration declaration,
  ) => _originalRoleState(declaration).registeredOwner != null;

  @override
  DocsOriginalButtonRoleCase get roleCase =>
      _originalRoleInput ??
      (throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_PREFACTORY_INPUT_REQUIRED'));

  @override
  void requireUnstarted() {
    _requireOpen();
    _requirePrefactoryRoleInput();
    if (originalRoleDeclarations.isEmpty ||
        _factoryCalls != 0 ||
        _originalRoleEnrollment != null ||
        _held != null ||
        _originalRoleStates.values.any(
          (state) => state.read != null || state.proposalAttempted,
        )) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_UNSTARTED_ENDPOINT_REQUIRED');
    }
  }

  @override
  void requireOriginalRoleCurrent(
    DocsOriginalButtonRoleDeclaration declaration,
  ) => resolveRead(declaration).requireCurrent();

  /// Reads constructor facts from the same exact protected source owner.
  /// The frame supplies no declaration, verifier, factory or authority receipt.
  @override
  Map<String, Object?> readOriginalRoleAuthoredButtonDeclaration(
    DocsOriginalButtonRoleDeclaration declaration,
  ) {
    try {
      _requireOpen();
      final state = _originalRoleState(declaration);
      final read = state.read;
      final enrollment = _originalRoleEnrollment;
      if (read == null ||
          enrollment == null ||
          state.proposalFailure != null ||
          state.abortFailure != null ||
          read.retainedSourceLiteral.isEmpty ||
          !identical(state.registeredOwner, read.surface)) {
        throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_COMPLETED_READ_REQUIRED');
      }
      final surface = read.surface;
      final original = surface.button;
      final child = original.child;
      if (child.runtimeType != coui.Text) {
        throw StateError('DOCS_AUTHORED_CASE_ORIGINAL_TEXT_REQUIRED');
      }
      void requireSameOwner() {
        enrollment.requireEndpoint(this);
        read.requireCurrent();
        if (_retired ||
            _failure != null ||
            _factoryCalls != 1 ||
            !identical(_originalRoleEnrollment, enrollment) ||
            !identical(_originalRoleState(declaration), state) ||
            !identical(state.declaration, declaration) ||
            !identical(state.read, read) ||
            !identical(state.registeredOwner, surface) ||
            !identical(read.frame, this) ||
            !identical(read.declaration, declaration) ||
            !identical(read.witness, _held) ||
            !identical(read.normalReturn, _normalResult) ||
            !identical(state.factoryRequest, declaration.request) ||
            !identical(surface.recipe, declaration.recipe) ||
            !identical(surface.button, original) ||
            !identical(original.child, child) ||
            !identical(surface.componentElement.widget, original) ||
            !identical(
              _originalRoleRecords[declaration.sourceRole],
              read.retainedSourceRecord,
            ) ||
            state.proposalFailure != null ||
            state.abortFailure != null) {
          throw StateError('DOCS_ORIGINAL_ROLE_AUTHORED_OWNER_CHANGED');
        }
      }

      requireSameOwner();
      final literal = jsonEncode(
        nativeDocsAuthoredButtonDeclaration(original),
      );
      requireSameOwner();
      return (jsonDecode(literal) as Map).cast<String, Object?>();
    } on Object catch (error) {
      _failure ??= error;
      close();
      rethrow;
    }
  }

  @override
  void requireOwnersUnmounted() {
    final returned = _mountedReturnElement;
    final boundary = _mountedBoundaryElement;
    if (returned == null ||
        boundary == null ||
        returned.mounted ||
        boundary.mounted ||
        _originalRoleStates.values.any(
          (state) => state.registeredOwner?.componentElement.mounted ?? false,
        )) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_ACTUAL_UNMOUNT_REQUIRED');
    }
  }

  @override
  void revoke() => close();

  _NativeOriginalButtonRoleState _originalRoleState(
    DocsLiveSourceCaseDeclaration declaration,
  ) {
    final state = _originalRoleStates[declaration];
    if (state == null) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_LIVE_DECLARATION');
    }
    return state;
  }

  @override
  String get platform => 'flutter';

  /// Only the controller's retained enrollment can precede the real factory.
  @override
  void attachOriginalRoleEnrollment(DocsLiveSourceEnrollment enrollment) {
    _requireOpen();
    if (originalRoleDeclarations.isEmpty ||
        _originalRoleEnrollment != null ||
        _factoryCalls != 0 ||
        _originalRoleStates.values.any((state) => state.proposalAttempted)) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_ENROLLMENT_NOT_AVAILABLE');
    }
    enrollment.requireEndpoint(this);
    _originalRoleEnrollment = enrollment;
  }

  void _requirePrefactoryRoleInput() {
    if (originalRoleDeclarations.isEmpty) return;
    final roleCase = _originalRoleInput;
    if (roleCase == null ||
        originalRoleDeclarations.length != roleCase.roles.length ||
        _originalRoleStates.length != originalRoleDeclarations.length) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_COMPLETE_INPUTS_REQUIRED');
    }
    final scene = roleCase.scene;
    if (originalTag.name != scene.tag ||
        (scene.tag != 'VariantRow' &&
            (!identical(
                  originalTag.attributes,
                  scene.nativeCardAttributes ?? scene.attributes,
                ) ||
                originalTag.innerMarkdown != scene.nativeCardBody))) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_PREFACTORY_INPUT_CHANGED');
    }
    final registry = originalRoleDeclarations.first.registry;
    // Validate every recipe and its request values once in this guard. The
    // declaration loop below then checks the exact retained registry edges.
    roleCase.requireCurrent();
    for (final (index, declaration) in originalRoleDeclarations.indexed) {
      final state = _originalRoleState(declaration);
      registry.requireBindingIdentity(declaration);
      if (!identical(declaration.registry, registry) ||
          !identical(declaration.roleCase, roleCase) ||
          !identical(declaration.recipe, roleCase.roles[index]) ||
          !identical(state.declaration, declaration) ||
          (_factoryCalls != 0 &&
              !identical(state.factoryRequest, declaration.request))) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_PREFACTORY_INPUT_CHANGED');
      }
    }
    if (scene.tag == 'VariantRow') {
      final source = originalVariantRowSource;
      if (source == null ||
          !identical(source.scene, scene) ||
          !identical(source.tag, originalTag)) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_PREFACTORY_INPUT_CHANGED');
      }
      source.requireFor(scene, originalTag);
    }
  }

  @override
  int get normalFactoryCalls => _factoryCalls;
  String get logicalUnitId => switch (originalTag.name) {
    'Playground' => BoxObservationSourceSpec.docsPlayground.logicalUnitId,
    'SizeSpec' => BoxObservationSourceSpec.docsSizePreview.logicalUnitId,
    'Card' => BoxObservationSourceSpec.wholeDocCard.logicalUnitId,
    _ => BoxObservationSourceSpec.docsStage.logicalUnitId,
  };

  static void _handleIgnoreInternalLink(String _) {}

  widgets.Widget _mount(widgets.BuildContext context) {
    _requireOpen();
    _requirePrefactoryRoleInput();
    final originalSource = originalVariantRowSource;
    if (originalSource != null) {
      originalSource.requireFor(originalSource.scene, originalTag);
    }
    if (_boundary != null) return _boundary!;
    if (_factoryCalls != 0 ||
        !identical(_registry.builderFor(originalTag.name), _builder) ||
        _tagLiteral() != _inputLiteral) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_INPUT_CHANGED');
    }
    if (originalRoleDeclarations.isNotEmpty) {
      final enrollment = _originalRoleEnrollment;
      if (enrollment == null) {
        throw StateError(
          'DOCS_ORIGINAL_BUTTON_ROLE_PREFACTORY_ENROLLMENT_REQUIRED',
        );
      }
      enrollment.requireEndpoint(this);
      for (final declaration in originalRoleDeclarations) {
        final state = _originalRoleState(declaration)
          ..factoryRequest = declaration.request;
        declaration.recipe.requireRequest(state.factoryRequest!);
      }
    }
    _factoryCalls++;
    final result = _builder(context, originalTag);
    _requirePrefactoryRoleInput();
    if (originalRoleDeclarations.isNotEmpty) {
      for (final declaration in originalRoleDeclarations) {
        declaration.recipe.requireRequest(
          _originalRoleState(declaration).factoryRequest!,
        );
      }
      _originalRoleEnrollment!.requireEndpoint(this);
    }
    if (originalSource != null) {
      originalSource.requireFor(originalSource.scene, originalTag);
    }
    if (result == null) throw StateError('DOCS_SCENE_FRAME_NO_NORMAL_RETURN');
    _normalResult = result;
    _keyedResult = widgets.KeyedSubtree(key: _resultKey, child: result);
    return _boundary = _FrameBoundary(
      key: _boundaryKey,
      child: _keyedResult,
    );
  }

  /// Bind only after the ordinary app mount and finite readiness
  /// have completed.
  void bindCurrent() {
    _requireOpen();
    if (_held != null) throw StateError('DOCS_SCENE_FRAME_ALREADY_BOUND');
    try {
      final keyed = _resultKey.currentContext;
      final boundary = _boundaryKey.currentContext;
      if (keyed is widgets.Element && boundary is widgets.Element) {
        _mountedReturnElement = _single(keyed);
        _mountedBoundaryElement = boundary;
      }
      _held = _read();
    } on Object catch (error) {
      _failure ??= error;
      _retired = true;
      rethrow;
    }
  }

  void _requireOpen() {
    if (_retired || _failure != null) {
      throw StateError('DOCS_SCENE_FRAME_RETIRED');
    }
  }

  /// Retirement is synchronous and cannot be undone by restoring equal values.
  void close() {
    _retired = true;
    originalVariantRowSource?.close();
  }

  void requireCurrent() {
    try {
      _requireOpen();
      _requirePrefactoryRoleInput();
      final held = _held;
      if (held == null || !held.same(_read())) {
        throw StateError('DOCS_SCENE_FRAME_CHANGED');
      }
    } on Object catch (error) {
      _failure ??= error;
      _retired = true;
      rethrow;
    }
  }

  /// Optional child-layout diagnostics, separate from the PNG/frame quantity.
  /// The returned cached read never authenticates fields, fonts or pairs.
  NativeDocsOwnedChildLayoutRead bindOwnedChildLayout() {
    if (!const {'SizeSpec', 'Card'}.contains(originalTag.name)) {
      throw UnsupportedError('No owned-child diagnostic for this scene.');
    }
    final before = _readOwnedChildLayout();
    final after = _readOwnedChildLayout();
    if (!before.same(after)) {
      throw StateError('DOCS_OWNED_CHILD_LAYOUT_CHANGED');
    }
    return NativeDocsOwnedChildLayoutRead._(this, before);
  }

  /// Optional original Button roots; never the documentation frame as paint.
  NativeDocsButtonRootRead bindButtonPaintRoots() {
    // The existing root-only diagnostic remains SizeSpec/Card-only.
    if (!const {'SizeSpec', 'Card'}.contains(originalTag.name)) {
      throw UnsupportedError('No original Button root roles for this scene.');
    }
    final original = _originalButtonRoles();
    return NativeDocsButtonRootRead.bind(
      sceneTag: originalTag.name,
      logicalUnitId: logicalUnitId,
      frame: original.frame,
      requireFrameCurrent: requireCurrent,
      roots: original.roots,
    );
  }

  // Shared original normal factory tuple extraction. The old root diagnostic
  // and new consumed-role entry use the same public edges and Button objects.
  _OriginalButtonRoles _originalButtonRoles() {
    requireCurrent();
    if (originalTag.attributes['component'] != 'button' ||
        !const {'SizeSpec', 'Card', 'VariantRow'}.contains(originalTag.name)) {
      throw UnsupportedError('No original Button root roles for this scene.');
    }
    final roles = _OwnedChildRoles();
    final current = _read(ownedChildren: roles);
    if (!_held!.same(current)) {
      throw StateError('DOCS_BUTTON_ROOT_ORIGINAL_FRAME_CHANGED');
    }
    final roots =
        <({String role, widgets.Element element, coui.Button button})>[];
    void retain(String role, widgets.Element element) {
      final button = element.widget;
      if (button.runtimeType != coui.Button) {
        throw StateError('DOCS_BUTTON_ROOT_ORIGINAL_BUTTON_REQUIRED');
      }
      roots.add((role: role, element: element, button: button as coui.Button));
    }

    if (originalTag.name == 'SizeSpec') {
      for (final (index, row) in roles.rows.indexed) {
        retain('size-row:$index.preview', row.preview);
      }
    } else if (originalTag.name == 'VariantRow') {
      final stage = roles.variantStage;
      final variantName = originalTag.attributes['name'];
      if (stage == null ||
          roles.variantFrame == null ||
          !kOriginalButtonVariantRowReferences.containsKey(variantName)) {
        throw StateError('DOCS_ORIGINAL_VARIANT_WHOLE_ROW_REQUIRED');
      }
      final constrainedElement = _normalStage(stage, <Object>[], compact: true);
      final constrained = _constrained(constrainedElement, <Object>[]);
      final containerElement = _single(constrainedElement);
      final container = containerElement.widget;
      if (container is! widgets.Container ||
          !identical(constrained.child, container) ||
          container.child is! widgets.Center) {
        throw StateError('DOCS_ORIGINAL_VARIANT_DECLARED_CONTAINER_REQUIRED');
      }
      final center = container.child! as widgets.Center;
      final centerElement = _ownedSlotElement(
        containerElement,
        center,
        <Object?>[],
      );
      final button = _single(centerElement);
      if (!identical(center.child, button.widget)) {
        throw StateError('DOCS_ORIGINAL_VARIANT_DECLARED_BUTTON_REQUIRED');
      }
      retain('variant-$variantName.preview', button);
    } else {
      final cardElement = _single(roles.card!);
      final card = cardElement.widget;
      if (originalTag.attributes['href'] != null ||
          card is! coui.Card ||
          card.media is! DocsStage) {
        throw UnsupportedError('No direct original preview Card media.');
      }
      final held = <Object?>[];
      final media = _ownedSlotElement(cardElement, card.media!, held);
      final stage = media.widget as DocsStage;
      if (!stage.flatBottom || stage.compact) {
        throw StateError('DOCS_BUTTON_ROOT_CARD_STAGE_CHANGED');
      }
      final constrainedElement = _single(media);
      final constrained = _constrained(constrainedElement, <Object>[]);
      final containerElement = _single(constrainedElement);
      final container = containerElement.widget;
      if (container is! widgets.Container ||
          !identical(constrained.child, container) ||
          container.child is! widgets.Center) {
        throw StateError('DOCS_BUTTON_ROOT_CARD_CONTAINER_CHANGED');
      }
      final center = container.child! as widgets.Center;
      final centerElement = _ownedSlotElement(containerElement, center, held);
      final button = _single(centerElement);
      if (!identical(center.child, button.widget)) {
        throw StateError('DOCS_BUTTON_ROOT_CARD_PREVIEW_CHANGED');
      }
      retain('card-preview', button);
    }
    return (
      frame: originalTag.name == 'VariantRow'
          ? roles.variantFrame!
          : roles.unit!,
      roots: List.unmodifiable(roots),
    );
  }

  /// Completed local rows survive a later role/currentness failure.
  Map<String, DocsSurfaceCaptureRecord> get originalButtonRoleRecordsHistory =>
      Map.unmodifiable(_originalRoleRecords);

  /// Separate selected-component field17 reads; the frame PNG is unchanged.
  DocsOriginalButtonRoleCapture bindOriginalButtonRoles(
    DocsOriginalButtonRoleCase actualCase, {
    String actualPhase = 'actual-original-Native-docs-Button-role-read',
  }) {
    try {
      requireCurrent();
      actualCase.requireCurrent();
      final completed = _originalRoleCapture;
      if (completed != null) {
        if (!identical(_originalRoleInput, actualCase) ||
            actualPhase != _originalRolePhase) {
          throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_CAPTURE');
        }
        for (final surface in _originalRoleSurfaces) {
          surface
              .read(actualPhase: actualPhase)
              .requireFor(surface, surface.recipe.request);
        }
        return completed;
      }
      final liveInput = originalRoleDeclarations.isNotEmpty;
      // Every live recipe belongs to the exact complete input selected before
      // the factory. Legacy local captures can bind the current source later.
      if (liveInput && !identical(actualCase, _originalRoleInput)) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_PREFACTORY_CASE');
      }
      final scene = liveInput
          ? actualCase.scene
          : resolveDocsScene(
              'button',
              actualCase.originalRequest.descriptor['variant']! as String,
            );
      final attributes = scene.nativeCardAttributes ?? scene.attributes;
      if (scene.tag == 'VariantRow') {
        final source = originalVariantRowSource;
        if (source == null) {
          throw StateError('DOCS_ORIGINAL_VARIANT_FULL_SOURCE_REQUIRED');
        }
        source.requireFor(scene, originalTag);
      }
      if (scene.tag != originalTag.name ||
          docsSurfaceJsonSha256(attributes) !=
              docsSurfaceJsonSha256(originalTag.attributes) ||
          (scene.tag != 'VariantRow' &&
              scene.nativeCardBody != originalTag.innerMarkdown)) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_NORMAL_INPUT_CHANGED');
      }
      final boundCase = liveInput
          ? actualCase
          : actualCase.forActualScene(scene);
      final original = _originalButtonRoles();
      final frame = original.frame.findRenderObject();
      if (frame is! rendering.RenderBox ||
          original.roots.length != boundCase.roles.length) {
        throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_COMPLETE_OWNERS_REQUIRED');
      }
      void requireRolesCurrent() {
        requireCurrent();
        actualCase.requireCurrent();
        boundCase.requireCurrent();
        final current = _originalButtonRoles();
        final theme = coui.Theme.of(current.frame);
        final style = coui.SurfaceStyleScope.of(current.frame);
        if (!identical(current.frame, original.frame) ||
            !identical(current.frame.findRenderObject(), frame) ||
            current.roots.length != original.roots.length ||
            current.roots.indexed.any(
              (row) =>
                  row.$2.role != original.roots[row.$1].role ||
                  !identical(row.$2.element, original.roots[row.$1].element) ||
                  !identical(row.$2.button, original.roots[row.$1].button),
            ) ||
            theme.coreBrightness.name !=
                actualCase.originalRequest.descriptor['theme'] ||
            style.name !=
                actualCase.originalRequest.descriptor['surfaceStyle']) {
          throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_NORMAL_OWNERS_CHANGED');
        }
      }

      requireRolesCurrent();
      final surfaces = <NativeDocsOriginalButtonRoleSurface>[];
      for (final (index, recipe) in boundCase.roles.indexed) {
        final root = original.roots[index];
        if (root.role != recipe.role) {
          throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_NORMAL_ORDER_CHANGED');
        }
        final surface = NativeDocsOriginalButtonRoleSurface.bind(
          recipe: recipe,
          originalButtonElement: root.element,
          originalButton: root.button,
          frameCoordinateRoot: frame,
          requireOriginalRoleCurrent: requireRolesCurrent,
        );
        surfaces.add(surface);
        final state = liveInput
            ? _originalRoleState(originalRoleDeclarations[index])
            : null;
        if (state != null) {
          final declaration = state.declaration;
          if (!identical(recipe, declaration.recipe) ||
              !identical(recipe.request, state.factoryRequest)) {
            throw StateError(
              'DOCS_ORIGINAL_BUTTON_ROLE_FOREIGN_FACTORY_REQUEST',
            );
          }
          _originalRoleEnrollment!.registerOriginalOwner(
            binding: declaration,
            originalInput: originalTag,
            bodyWitness: _held!,
            originalReturn: _normalResult!,
            owner: surface,
            request: state.factoryRequest!,
          );
          state.registeredOwner = surface;
        }
        final read = surface.read(
          actualPhase: actualPhase,
          request: state?.factoryRequest ?? recipe.request,
        );
        _originalRoleRecords[recipe.role] = read.record;
        if (state != null) {
          state.read = _NativeOriginalButtonRoleLiveRead(
            this,
            state.declaration,
            _held!,
            _normalResult!,
            surface,
            read,
            jsonEncode(read.record.toJson()),
          );
        }
      }
      for (final surface in surfaces) {
        surface
            .read(actualPhase: actualPhase)
            .requireFor(surface, surface.recipe.request);
      }
      requireRolesCurrent();
      // All live checks precede sealing; the completed DTO stays historical.
      final capture = DocsOriginalButtonRoleCapture.complete(
        roleCase: boundCase,
        platform: 'flutter',
        records: _originalRoleRecords,
      );
      _originalRoleInput = actualCase;
      _originalRoleSurfaces = List.unmodifiable(surfaces);
      _originalRolePhase = actualPhase;
      return _originalRoleCapture = capture;
    } on Object catch (error) {
      _failure ??= error;
      _retired = true;
      rethrow;
    }
  }

  /// Proposes one already held protected read; Root accepts independently.
  @override
  DocsLiveSourcePendingClaim prepareOriginalRoleClaim({
    required DocsOriginalButtonRoleDeclaration declaration,
    required void Function(String sourceLiteral) publishRawSource,
  }) {
    _requireOpen();
    final state = _originalRoleState(declaration);
    if (state.proposalAttempted) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_PROPOSAL_ALREADY_ATTEMPTED');
    }
    state.proposalAttempted = true;
    final enrollment = _originalRoleEnrollment;
    final read = state.read;
    if (enrollment == null || read == null) {
      _retired = true;
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_COMPLETED_SOURCE_REQUIRED');
    }
    try {
      publishRawSource(read.retainedSourceLiteral);
      return enrollment.prepare(binding: declaration);
    } on Object catch (error) {
      _failure ??= error;
      state.proposalFailure = error;
      try {
        enrollment.abort(binding: declaration, cause: error);
      } on Object catch (abortError) {
        state.abortFailure = abortError;
      } finally {
        _retired = true;
      }
      rethrow;
    }
  }

  @override
  DocsOriginalLiveSourceRead resolveRead(
    DocsLiveSourceCaseDeclaration binding,
  ) {
    final read = _originalRoleState(binding).read;
    if (read == null) {
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_COMPLETED_SOURCE_REQUIRED');
    }
    // Keep completed history resolvable after close; its guard stays retired.
    return read;
  }

  _OwnedChildSnapshot _readOwnedChildLayout() {
    requireCurrent();
    final roles = _OwnedChildRoles();
    final frame = _read(ownedChildren: roles);
    if (!_held!.same(frame)) {
      throw StateError('DOCS_OWNED_CHILD_FRAME_CHANGED');
    }
    final unit = roles.unit!;
    final root = _ownedChildBox(unit);
    final held = <Object?>[...frame.identities];
    // Ambient/parent changes must not reuse a read of the original child path.
    unit.visitAncestorElements((element) {
      held.addAll([element, element.widget]);
      return true;
    });
    final data = <String, Object?>{
      'sceneTag': originalTag.name,
      'logicalUnitId': logicalUnitId,
      'scope': 'original-mounted-child-layout-only',
      'frame': _ownedChildBoxData(unit, root, held),
      'shapingLocaleProved': false,
      'fontIdentityProved': false,
      ...unproved,
    };
    if (originalTag.name == 'SizeSpec') {
      data['previewPadding'] = _ownedChildPadding(roles.padding!, root, held);
      data['wrap'] = _ownedChildBoxData(roles.wrap!, root, held);
      data['rows'] = [
        for (final (index, row) in roles.rows.indexed)
          {
            'index': index,
            'row': _ownedChildBoxData(row.row, root, held),
            'preview': _ownedChildBoxData(row.preview, root, held),
            'caption': _ownedChildBoxData(row.caption, root, held),
            'text': _ownedCaptionText(row.caption, root, held),
          },
      ];
      data['tableRead'] = false;
    } else {
      final wrapper = roles.card!;
      final cardElement = _single(wrapper);
      final input = cardElement.widget;
      // This diagnostic covers the existing original non-link preview Card.
      // Other normal Card branches keep their existing capture behavior.
      if (originalTag.attributes['href'] != null ||
          input.runtimeType != coui.Card) {
        throw UnsupportedError('No direct original public Card slot return.');
      }
      final card = input as coui.Card;
      final media = card.media;
      final body = card.body;
      if (media is! DocsStage ||
          !identical(media.attributes, originalTag.attributes) ||
          body is! widgets.Column ||
          card.child != null ||
          card.header != null ||
          card.footer != null ||
          card.overlay != null ||
          card.onTap != null) {
        throw UnsupportedError('The original preview Card slots are required.');
      }
      held.addAll([cardElement, card, media, body]);
      final mediaElement = _ownedSlotElement(cardElement, media, held);
      final bodyElement = _ownedSlotElement(cardElement, body, held);
      final declarations = <Object>[];
      final captionChildren = _column(bodyElement, declarations);
      held.addAll(declarations);
      data['media'] = _ownedChildBoxData(mediaElement, root, held);
      data['body'] = _ownedChildBoxData(bodyElement, root, held);
      data['mediaPaddingPath'] = _ownedSlotPaddingPath(
        mediaElement,
        cardElement,
        root,
        held,
      );
      data['bodyPaddingPath'] = _ownedSlotPaddingPath(
        bodyElement,
        cardElement,
        root,
        held,
      );
      data['captionChildren'] = [
        for (final (index, child) in captionChildren.indexed)
          {'index': index, 'box': _ownedChildBoxData(child, root, held)},
      ];
      data['paragraph'] = {
        'observed': false,
        'reason': 'Card text interiors have no retained paragraph role.',
      };
    }
    requireCurrent();
    return _OwnedChildSnapshot(
      List<Object?>.unmodifiable(held),
      jsonEncode(data),
    );
  }

  /// The caller uses the existing WidgetTester.runAsync image-read barrier.
  /// No pump, rebuild, layout flush, focus operation or metrics setter occurs.
  Future<NativeDocsSceneFramePng> capture() async {
    if (_attempted) throw StateError('DOCS_SCENE_FRAME_ALREADY_ATTEMPTED');
    _attempted = true;
    ui.Image? image;
    ui.Codec? codec;
    ui.FrameInfo? decoded;
    Object? primary;
    StackTrace? primaryStack;
    try {
      requireCurrent();
      final held = _held!;
      final ratio = contextProfile?.rasterPixelsPerLogicalPixel ?? 1.0;
      final width = (held.bounds.width * ratio).ceil();
      final height = (held.bounds.height * ratio).ceil();
      if ((width * 4 + 1) * height > maximumWireBytes) {
        throw StateError('DOCS_SCENE_FRAME_DECODED_BYTE_LIMIT');
      }
      image = await held.layer.toImage(held.bounds, pixelRatio: ratio);
      requireCurrent();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('DOCS_SCENE_FRAME_PNG_ENCODE_FAILED');
      _png = Uint8List.fromList(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      requireCurrent();
      if (_png!.length > maximumWireBytes) {
        throw StateError('DOCS_SCENE_FRAME_ENCODED_BYTE_LIMIT');
      }
      codec = await ui.instantiateImageCodec(_png!);
      requireCurrent();
      decoded = await codec.getNextFrame();
      if (codec.frameCount != 1 ||
          image.width != width ||
          image.height != height ||
          decoded.image.width != image.width ||
          decoded.image.height != image.height) {
        throw StateError('DOCS_SCENE_FRAME_PNG_DIMENSIONS_CHANGED');
      }
      requireCurrent();
    } on Object catch (error, stack) {
      primary = error;
      primaryStack = stack;
      _failure ??= error;
      _retired = true;
    } finally {
      // A failure in one disposal cannot strand later acquired image handles.
      try {
        decoded?.image.dispose();
      } on Object catch (error, stack) {
        primary ??= error;
        primaryStack ??= stack;
      }
      try {
        codec?.dispose();
      } on Object catch (error, stack) {
        primary ??= error;
        primaryStack ??= stack;
      }
      try {
        image?.dispose();
      } on Object catch (error, stack) {
        primary ??= error;
        primaryStack ??= stack;
      }
    }
    if (primary != null) {
      _failure ??= primary;
      _retired = true;
      Error.throwWithStackTrace(primary, primaryStack!);
    }
    // Image disposal and a concurrent close must not precede healthy promotion.
    requireCurrent();
    _completed = true;
    return NativeDocsSceneFramePng._(_png!, _held!.factsLiteral);
  }

  Map<String, Object?> history() => {
    'sceneTag': originalTag.name,
    'logicalUnitId': logicalUnitId,
    'normalFactoryCalls': _factoryCalls,
    'attempted': _attempted,
    'completed': _completed,
    'retired': _retired,
    'failure': _failure?.toString(),
    'retainedPngBytes': _png?.length,
    ...unproved,
  };

  String _tagLiteral() => jsonEncode({
    'name': originalTag.name,
    'attributes': {
      for (final key in originalTag.attributes.keys.toList()..sort())
        key: originalTag.attributes[key],
    },
    'innerMarkdown': originalTag.innerMarkdown,
  });

  _FrameSnapshot _read({_OwnedChildRoles? ownedChildren}) {
    _requireOpen();
    final originalSource = originalVariantRowSource;
    if (originalSource != null) {
      originalSource.requireFor(originalSource.scene, originalTag);
    }
    final keyedElement = _resultKey.currentContext;
    final boundaryElement = _boundaryKey.currentContext;
    if (_factoryCalls != 1 ||
        _tagLiteral() != _inputLiteral ||
        !identical(_registry.builderFor(originalTag.name), _builder) ||
        keyedElement is! widgets.Element ||
        boundaryElement is! widgets.Element ||
        !keyedElement.mounted ||
        !boundaryElement.mounted ||
        !identical(keyedElement.widget, _keyedResult) ||
        !identical(boundaryElement.widget, _boundary) ||
        !identical(_boundary?.child, _keyedResult) ||
        !identical(_keyedResult?.child, _normalResult)) {
      throw StateError('DOCS_SCENE_FRAME_ORIGINAL_MOUNT_REQUIRED');
    }
    final actualKeyed = _single(boundaryElement);
    final result = _single(keyedElement);
    if (!identical(actualKeyed, keyedElement) ||
        !identical(result.widget, _normalResult)) {
      throw StateError('DOCS_SCENE_FRAME_ORIGINAL_RETURN_CHANGED');
    }
    final identities = <Object>[
      _registry,
      _builder,
      originalTag,
      originalTag.attributes,
      boundaryElement,
      keyedElement,
      result,
    ];
    final route = <String, Object?>{};
    final unit = _normalUnit(
      result,
      identities,
      route,
      ownedChildren: ownedChildren,
    );
    ownedChildren?.unit = unit;
    final frame = unit.findRenderObject();
    final boundary = boundaryElement.findRenderObject();
    if (frame is! rendering.RenderBox ||
        boundary is! _FrameRenderBoundary ||
        !frame.attached ||
        !frame.hasSize ||
        !boundary.attached ||
        !boundary.hasSize ||
        frame.debugNeedsLayout ||
        frame.debugNeedsPaint ||
        boundary.debugNeedsLayout ||
        boundary.debugNeedsPaint) {
      throw StateError('DOCS_SCENE_FRAME_UNSETTLED_OR_CHANGED_RENDER');
    }
    _retainTree(result, identities);
    identities.addAll([
      unit,
      unit.widget,
      frame,
      boundary,
      boundary.captureLayer,
    ]);
    final geometry = docsRootRasterGeometry(root: frame, boundary: boundary);
    final view = widgets.View.of(unit);
    final context = _contextFacts(unit, frame, identities);
    final ratio = contextProfile?.rasterPixelsPerLogicalPixel ?? 1.0;
    final facts = {
      'sceneTag': originalTag.name,
      'logicalUnitId': logicalUnitId,
      'normalEntry': 'buildDocsTagRegistry/builderFor',
      'normalFactoryCalls': _factoryCalls,
      'originalTag': jsonDecode(_inputLiteral),
      'unitBoundsInBoundary': {
        'left': geometry.bounds.left,
        'top': geometry.bounds.top,
        'width': geometry.bounds.width,
        'height': geometry.bounds.height,
      },
      'rootToBoundaryTransform': geometry.matrix,
      'boundaryLogicalSize': _size(boundary.size),
      'rootLogicalSize': _size(frame.size),
      'rootConstraints': {
        'minWidth': _number(frame.constraints.minWidth),
        'maxWidth': _number(frame.constraints.maxWidth),
        'minHeight': _number(frame.constraints.minHeight),
        'maxHeight': _number(frame.constraints.maxHeight),
      },
      'view': {
        'physicalSize': _size(view.physicalSize),
        'devicePixelRatio': _number(view.devicePixelRatio),
      },
      if (contextProfile == null) 'pixelRatio': 1 else 'pixelRatio': ratio,
      'declaredContext': ?context,
      'rounding': 'ceil-width-and-height',
      'pixelWidth': (geometry.bounds.width * ratio).ceil(),
      'pixelHeight': (geometry.bounds.height * ratio).ceil(),
      'normalAnatomyAnnotationsRemainMounted': originalTag.name == 'Anatomy',
      'declaredNormalRoute': route,
      'wholeNormalBodyRemainsMounted': true,
      'paintAndTextChannelsRead': false,
      ...unproved,
    };
    return _FrameSnapshot(
      List.unmodifiable(identities),
      boundary.captureLayer,
      geometry.bounds,
      jsonEncode(facts),
    );
  }

  Map<String, Object?>? _contextFacts(
    widgets.Element unit,
    rendering.RenderBox frame,
    List<Object> identities,
  ) {
    final profile = contextProfile;
    if (profile == null) return null;
    final view = widgets.View.of(unit);
    rendering.RenderObject? current = frame;
    while (current != null && current is! rendering.RenderView) {
      current = current.parent;
    }
    final mediaElement = unit
        .getElementForInheritedWidgetOfExactType<widgets.MediaQuery>();
    final directionElement = unit
        .getElementForInheritedWidgetOfExactType<widgets.Directionality>();
    final media = mediaElement?.widget as widgets.MediaQuery?;
    final direction = directionElement?.widget as widgets.Directionality?;
    final locale = widgets.Localizations.maybeLocaleOf(unit);
    final logicalSize = view.physicalSize / view.devicePixelRatio;
    if (current is! rendering.RenderView ||
        !current.hasConfiguration ||
        !identical(current.flutterView, view) ||
        current.size != logicalSize ||
        logicalSize !=
            widgets.Size(
              profile.logicalWidth.toDouble(),
              profile.logicalHeight.toDouble(),
            ) ||
        view.devicePixelRatio != profile.devicePixelRatio ||
        current.configuration.devicePixelRatio != profile.devicePixelRatio ||
        !current.configuration.logicalConstraints.isTight ||
        current.configuration.logicalConstraints.smallest != logicalSize ||
        !current.configuration.physicalConstraints.isTight ||
        current.configuration.physicalConstraints.smallest !=
            view.physicalSize ||
        media == null ||
        media.data.size != logicalSize ||
        media.data.devicePixelRatio != profile.devicePixelRatio ||
        locale?.toLanguageTag() != profile.localeTag ||
        direction == null ||
        direction.textDirection.name != profile.textDirection) {
      throw StateError('DOCS_SIX_CONTEXT_PROFILE_NOT_CONSUMED');
    }
    identities.addAll([
      profile,
      view,
      current,
      current.configuration,
      mediaElement!,
      media,
      directionElement!,
      direction,
    ]);
    return {
      'profile': profile.toJson(),
      'consumptionScope': 'actual-frame-host-view-and-raster-only',
      'viewLogicalSize': _size(logicalSize),
      'viewPhysicalSize': _size(view.physicalSize),
      'viewDevicePixelRatio': view.devicePixelRatio,
      'mediaQuerySize': _size(media.data.size),
      'ambientLocaleAtFrame': locale?.toLanguageTag(),
      'ambientDirectionAtFrame': direction.textDirection.name,
      'usedParagraphLocaleOrScalerProved': false,
      'existingAnimationAndTextScalingPoliciesUnchanged': true,
    };
  }

  // These are the original normal builders' direct declaration edges, not a
  // descendant search by type, text, dimensions or visual similarity.
  widgets.Element _normalUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route, {
    _OwnedChildRoles? ownedChildren,
  }) => switch (originalTag.name) {
    'Preview' => _normalStage(result, identities, compact: false),
    'Anatomy' => _anatomyUnit(result, identities),
    'VariantRow' => _variantUnit(
      result,
      identities,
      route,
      ownedChildren: ownedChildren,
    ),
    'Playground' => _playgroundUnit(result, identities, route),
    'SizeSpec' => _sizeUnit(
      result,
      identities,
      route,
      ownedChildren: ownedChildren,
    ),
    'Card' => _cardUnit(
      result,
      identities,
      route,
      ownedChildren: ownedChildren,
    ),
    _ => throw UnsupportedError('No normal scene-frame binding for this tag.'),
  };

  widgets.Element _normalStage(
    widgets.Element stage,
    List<Object> identities, {
    required bool compact,
  }) {
    final stageInput = stage.widget;
    if (stageInput.runtimeType != DocsStage) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_STAGE_REQUIRED');
    }
    final stageWidget = stageInput as DocsStage;
    if (!identical(stageWidget.attributes, originalTag.attributes) ||
        stageWidget.compact != compact ||
        stageWidget.flatBottom) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_STAGE_REQUIRED');
    }
    final constrainedElement = _single(stage);
    final constrained = _constrained(constrainedElement, identities);
    final container = _single(constrainedElement);
    if (!identical(container.widget, constrained.child) ||
        container.widget.runtimeType != widgets.Container) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONTAINER_ROUTE_CHANGED');
    }
    identities.addAll([stage, stageWidget, container, container.widget]);
    return constrainedElement;
  }

  widgets.ConstrainedBox _constrained(
    widgets.Element element,
    List<Object> identities,
  ) {
    final input = element.widget;
    if (input.runtimeType != widgets.ConstrainedBox) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONSTRAINT_ROUTE_CHANGED');
    }
    final declaration = input as widgets.ConstrainedBox;
    final render = element.findRenderObject();
    if (render is! rendering.RenderConstrainedBox ||
        render.additionalConstraints != declaration.constraints) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CONSTRAINT_ROUTE_CHANGED');
    }
    identities.addAll([element, input, render]);
    return declaration;
  }

  List<widgets.Element> _column(
    widgets.Element element,
    List<Object> identities,
  ) {
    final column = element.widget;
    if (column.runtimeType != widgets.Column) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_COLUMN_REQUIRED');
    }
    final declarations = (column as widgets.Column).children;
    final children = _children(element);
    if (children.length != declarations.length ||
        children.indexed.any(
          (entry) => !identical(entry.$2.widget, declarations[entry.$1]),
        )) {
      throw StateError('DOCS_SCENE_FRAME_DECLARED_CHILDREN_CHANGED');
    }
    identities.addAll([element, column, ...declarations, ...children]);
    return children;
  }

  widgets.Element _anatomyUnit(
    widgets.Element result,
    List<Object> identities,
  ) {
    final column = _single(result);
    final children = _column(column, identities);
    final items = findDocsTags(
      originalTag.innerMarkdown ?? '',
    ).where((match) => match.tag.name == 'AnatomyItem').toList(growable: false);
    if (items.isEmpty ||
        children.length != items.length + 1 ||
        children
            .skip(1)
            .any((child) => child.widget.runtimeType != widgets.Row)) {
      throw StateError('DOCS_SCENE_FRAME_NORMAL_ANATOMY_BODY_REQUIRED');
    }
    return _normalStage(children[0], identities, compact: false);
  }

  widgets.Element _variantUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route, {
    _OwnedChildRoles? ownedChildren,
  }) {
    final paddingElement = _single(result);
    final padding = paddingElement.widget;
    if (padding.runtimeType != widgets.Padding) {
      throw StateError('DOCS_SCENE_FRAME_VARIANT_PADDING_REQUIRED');
    }
    final layout = _single(paddingElement);
    if (!identical((padding as widgets.Padding).child, layout.widget) ||
        layout.widget.runtimeType != widgets.LayoutBuilder) {
      throw StateError('DOCS_SCENE_FRAME_VARIANT_LAYOUT_REQUIRED');
    }
    final branch = _single(layout);
    final widgets.Element stage;
    if (branch.widget.runtimeType == widgets.Column) {
      final children = _column(branch, identities);
      if (children.length != 2 ||
          children[1].widget.runtimeType != widgets.Column) {
        throw StateError('DOCS_SCENE_FRAME_VARIANT_NARROW_BODY_REQUIRED');
      }
      stage = children[0];
      route['variantLayout'] = 'normal-narrow-column';
    } else if (branch.widget.runtimeType == widgets.Row) {
      final row = branch.widget as widgets.Row;
      final children = _children(branch);
      if (row.children.length != 2 ||
          children.length != 2 ||
          children.indexed.any(
            (entry) => !identical(entry.$2.widget, row.children[entry.$1]),
          ) ||
          children[0].widget.runtimeType != widgets.SizedBox ||
          children[1].widget.runtimeType != widgets.Expanded) {
        throw StateError('DOCS_SCENE_FRAME_VARIANT_WIDE_BODY_REQUIRED');
      }
      final allocated = children[0].widget as widgets.SizedBox;
      stage = _single(children[0]);
      final text = _single(children[1]);
      if (!identical(allocated.child, stage.widget) ||
          !identical(
            (children[1].widget as widgets.Expanded).child,
            text.widget,
          ) ||
          text.widget.runtimeType != widgets.Column) {
        throw StateError('DOCS_SCENE_FRAME_VARIANT_BODY_EDGE_CHANGED');
      }
      identities.addAll([branch, row, ...row.children, ...children, text]);
      route['variantLayout'] = 'normal-wide-row';
    } else {
      throw StateError('DOCS_SCENE_FRAME_VARIANT_NORMAL_BRANCH_REQUIRED');
    }
    identities.addAll([paddingElement, padding, layout, layout.widget]);
    route['captionAndMarkdownRemainMounted'] = true;
    ownedChildren?.variantFrame = paddingElement;
    ownedChildren?.variantStage = stage;
    return _normalStage(stage, identities, compact: true);
  }

  widgets.Element _playgroundUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route,
  ) {
    final component = originalTag.attributes['component'];
    final spec = _playgroundSpec;
    if (spec == null ||
        _playgroundBuilder == null ||
        !identical(kDocsPlaygrounds[component], spec) ||
        !identical(kFlutterPropPreviews[component], _playgroundBuilder)) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_ORIGINAL_SPEC_REQUIRED');
    }
    final column = _single(result);
    final children = _column(column, identities);
    final hasControls = component == 'mockup';
    final stageIndex = hasControls ? 1 : 0;
    if (children.length != stageIndex + 2 ||
        children.last.widget.runtimeType != coui.CodeSnippet) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_BODY_REQUIRED');
    }
    if (hasControls) {
      final controls = children[0].widget;
      if (controls.runtimeType != widgets.Wrap ||
          (controls as widgets.Wrap).children.length !=
              spec.controls.whereType<DocsPlaygroundChoice>().length) {
        throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_CONTROLS_CHANGED');
      }
    }
    final stage = children[stageIndex];
    final constrained = _constrained(stage, identities);
    final decoration = _single(stage);
    if (!identical(constrained.child, decoration.widget) ||
        decoration.widget.runtimeType != widgets.DecoratedBox) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_STAGE_REQUIRED');
    }
    final center = _single(decoration);
    if (!identical(
          (decoration.widget as widgets.DecoratedBox).child,
          center.widget,
        ) ||
        center.widget.runtimeType != widgets.Center) {
      throw StateError('DOCS_SCENE_FRAME_PLAYGROUND_CENTER_REQUIRED');
    }
    identities.addAll([
      spec,
      spec.initial,
      spec.controls,
      spec.code,
      decoration,
      decoration.widget,
      center,
      center.widget,
    ]);
    route['controlsAndCodeRemainMounted'] = true;
    route['externalControlGroupPresent'] = hasControls;
    route['originalInitialProps'] = spec.initial;
    route['originalControlCount'] = spec.controls.length;
    return stage;
  }

  widgets.Element _sizeUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route, {
    _OwnedChildRoles? ownedChildren,
  }) {
    final input = result.widget;
    if (input.runtimeType != FlutterDocsSizeSpec) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_SPEC_ORIGINAL_RETURN_REQUIRED');
    }
    final sizeInput = input as FlutterDocsSizeSpec;
    if (!identical(sizeInput.attributes, originalTag.attributes) ||
        sizeInput.component != originalTag.attributes['component']) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_SPEC_ORIGINAL_RETURN_REQUIRED');
    }
    final column = _single(result);
    final children = _column(column, identities);
    if (children.length != 2 ||
        children[0].widget.runtimeType != widgets.DecoratedBox ||
        children[1].widget.runtimeType != widgets.Column) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_PREVIEW_AND_TABLE_REQUIRED');
    }
    final preview = children[0];
    final padding = _single(preview);
    final wrap = _single(padding);
    if (!identical(
          (preview.widget as widgets.DecoratedBox).child,
          padding.widget,
        ) ||
        padding.widget.runtimeType != widgets.Padding ||
        !identical((padding.widget as widgets.Padding).child, wrap.widget) ||
        wrap.widget.runtimeType != widgets.Wrap) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_PREVIEW_ROUTE_CHANGED');
    }
    final rows = _children(wrap);
    final declarations = (wrap.widget as widgets.Wrap).children;
    if (rows.length != sizeInput.spec.rows.length ||
        declarations.length != rows.length ||
        rows.indexed.any(
          (entry) => !identical(entry.$2.widget, declarations[entry.$1]),
        )) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_ORIGINAL_ROWS_REQUIRED');
    }
    for (final row in rows) {
      final children = _column(row, identities);
      if (children.length != 2) {
        throw StateError('DOCS_SCENE_FRAME_SIZE_CAPTION_REQUIRED');
      }
      ownedChildren?.rows.add((
        row: row,
        preview: children[0],
        caption: children[1],
      ));
    }
    ownedChildren?.padding = padding;
    ownedChildren?.wrap = wrap;
    if (_column(children[1], identities).length !=
        sizeInput.spec.rows.length + 1) {
      throw StateError('DOCS_SCENE_FRAME_SIZE_ORIGINAL_TABLE_REQUIRED');
    }
    identities.addAll([
      sizeInput.spec,
      sizeInput.spec.rows,
      sizeInput.spec.columns,
      padding,
      padding.widget,
      wrap,
      wrap.widget,
      ...declarations,
    ]);
    route['allSizePreviewsAndCaptions'] = true;
    route['fullTableRemainsMountedOutsideUnit'] = true;
    route['originalSizeColumns'] = sizeInput.spec.columns;
    route['originalSizeRows'] = [
      for (final row in sizeInput.spec.rows)
        {'size': row.size.name, 'cells': row.cells},
    ];
    return preview;
  }

  widgets.Element _cardUnit(
    widgets.Element result,
    List<Object> identities,
    Map<String, Object?> route, {
    _OwnedChildRoles? ownedChildren,
  }) {
    // Normal standalone Card returns _DocsCards, whose direct public layout
    // retains exactly the original _DocsCard declaration. No private name or
    // getter is consulted. Its complete mounted return is the declared unit.
    final layoutElement = _single(result);
    final layout = layoutElement.widget;
    if (layout.runtimeType != FlutterDocsCardsLayout) {
      throw StateError('DOCS_SCENE_FRAME_SINGLE_ORIGINAL_CARD_REQUIRED');
    }
    final cardsLayout = layout as FlutterDocsCardsLayout;
    if (cardsLayout.cards.length != 1) {
      throw StateError('DOCS_SCENE_FRAME_SINGLE_ORIGINAL_CARD_REQUIRED');
    }
    final builder = _single(layoutElement);
    if (builder.widget.runtimeType != widgets.LayoutBuilder) {
      throw StateError('DOCS_SCENE_FRAME_CARD_LAYOUT_REQUIRED');
    }
    final wrap = _single(builder);
    final wrapInput = wrap.widget;
    if (wrapInput.runtimeType != widgets.Wrap ||
        (wrapInput as widgets.Wrap).children.length != 1) {
      throw StateError('DOCS_SCENE_FRAME_CARD_WRAP_REQUIRED');
    }
    final wrapDeclaration = wrapInput;
    final allocated = _single(wrap);
    final allocation = allocated.widget;
    if (!identical(wrapDeclaration.children.single, allocation) ||
        allocation.runtimeType != widgets.SizedBox) {
      throw StateError('DOCS_SCENE_FRAME_CARD_ALLOCATION_CHANGED');
    }
    final card = _single(allocated);
    if (!identical(
          (allocation as widgets.SizedBox).child,
          cardsLayout.cards.single,
        ) ||
        !identical(card.widget, cardsLayout.cards.single)) {
      throw StateError('DOCS_SCENE_FRAME_ORIGINAL_CARD_RETURN_CHANGED');
    }
    identities.addAll([
      layoutElement,
      layout,
      ...cardsLayout.cards,
      builder,
      builder.widget,
      wrap,
      wrapInput,
      allocated,
      allocation,
      card,
    ]);
    route['wholeOriginalCardIncludingCaptionAndBody'] = true;
    ownedChildren?.card = card;
    return card;
  }
}

final class _NativeOriginalButtonRoleState {
  _NativeOriginalButtonRoleState(this.declaration);

  final DocsOriginalButtonRoleDeclaration declaration;
  DocsSurfaceCaptureRequest? factoryRequest;
  NativeDocsOriginalButtonRoleSurface? registeredOwner;
  _NativeOriginalButtonRoleLiveRead? read;
  bool proposalAttempted = false;
  Object? proposalFailure;
  Object? abortFailure;
}

final class _NativeOriginalButtonRoleLiveRead
    implements DocsOriginalLiveSourceRead {
  _NativeOriginalButtonRoleLiveRead(
    this.frame,
    this.declaration,
    this.witness,
    this.normalReturn,
    this.surface,
    this.read,
    this.retainedSourceLiteral,
  );

  final NativeDocsSceneFrameMount frame;
  final DocsOriginalButtonRoleDeclaration declaration;
  final _FrameSnapshot witness;
  final widgets.Widget normalReturn;
  final NativeDocsOriginalButtonRoleSurface surface;
  final NativeDocsOriginalButtonRoleSurfaceRead read;

  @override
  Object get originalInput => frame.originalTag;
  @override
  Object get bodyWitness => witness;
  @override
  Object get originalReturn => normalReturn;
  @override
  Object get owner => surface;
  @override
  DocsSurfaceCaptureRequest get request => declaration.request;
  @override
  Object get readIdentity => read;
  @override
  DocsSurfaceCaptureRecord get retainedSourceRecord => read.record;
  @override
  final String retainedSourceLiteral;

  @override
  void requireCurrent() {
    frame.requireCurrent();
    final state = frame._originalRoleState(declaration);
    if (!identical(state.declaration, declaration) ||
        !identical(state.read, this) ||
        !identical(frame._held, witness) ||
        !identical(frame._normalResult, normalReturn) ||
        !identical(state.factoryRequest, request) ||
        !identical(surface.recipe, declaration.recipe) ||
        !identical(read.surface, surface) ||
        !identical(
          frame._originalRoleRecords[declaration.sourceRole],
          read.record,
        ) ||
        frame._factoryCalls != 1) {
      frame.close();
      throw StateError('DOCS_ORIGINAL_BUTTON_ROLE_LIVE_OWNER_CHANGED');
    }
    read.requireFor(surface, request);
    frame.requireCurrent();
  }
}

/// A cached in-process diagnostic of original child layout, never a PNG owner.
/// An observed failed guard permanently retires this read, even after repair.
final class NativeDocsOwnedChildLayoutRead {
  NativeDocsOwnedChildLayoutRead._(this._frame, this._held);

  final NativeDocsSceneFrameMount _frame;
  final _OwnedChildSnapshot _held;
  bool _retired = false;

  /// Returns a copy only while the original frame and child parameters match.
  Map<String, Object?> read() {
    requireCurrent();
    return (jsonDecode(_held.literal) as Map).cast<String, Object?>();
  }

  void requireCurrent() {
    try {
      if (_retired) throw StateError('DOCS_OWNED_CHILD_LAYOUT_RETIRED');
      final before = _frame._readOwnedChildLayout();
      final after = _frame._readOwnedChildLayout();
      if (!_held.same(before) || !before.same(after)) {
        throw StateError('DOCS_OWNED_CHILD_LAYOUT_CHANGED');
      }
    } on Object {
      _retired = true;
      rethrow;
    }
  }
}

final class _OwnedChildRoles {
  widgets.Element? unit;
  widgets.Element? variantFrame;
  widgets.Element? variantStage;
  widgets.Element? padding;
  widgets.Element? wrap;
  widgets.Element? card;
  final List<
    ({
      widgets.Element row,
      widgets.Element preview,
      widgets.Element caption,
    })
  >
  rows = [];
}

final class _OwnedChildSnapshot {
  const _OwnedChildSnapshot(this.identities, this.literal);
  final List<Object?> identities;
  final String literal;

  bool same(_OwnedChildSnapshot other) =>
      literal == other.literal &&
      identities.length == other.identities.length &&
      identities.indexed.every(
        (entry) => identical(entry.$2, other.identities[entry.$1]),
      );
}

rendering.RenderBox _ownedChildBox(widgets.Element element) {
  final box = element.findRenderObject();
  if (!element.mounted ||
      box is! rendering.RenderBox ||
      !box.attached ||
      !box.hasSize ||
      box.debugNeedsLayout ||
      box.debugNeedsPaint) {
    throw StateError('DOCS_OWNED_CHILD_LAYOUT_UNSETTLED');
  }
  return box;
}

Map<String, Object?> _ownedChildBoxData(
  widgets.Element element,
  rendering.RenderBox root,
  List<Object?> held,
) {
  final box = _ownedChildBox(element);
  final matrix = box.getTransformTo(root);
  final bounds = rendering.MatrixUtils.transformRect(
    matrix,
    ui.Offset.zero & box.size,
  );
  if (!bounds.isFinite || matrix.storage.any((value) => !value.isFinite)) {
    throw StateError('DOCS_OWNED_CHILD_NONFINITE_GEOMETRY');
  }
  held.addAll([element, element.widget, box, box.parent]);
  return {
    'size': _size(box.size),
    'constraints': {
      'minWidth': _number(box.constraints.minWidth),
      'maxWidth': _number(box.constraints.maxWidth),
      'minHeight': _number(box.constraints.minHeight),
      'maxHeight': _number(box.constraints.maxHeight),
    },
    'transformToFrame': [for (final value in matrix.storage) _number(value)],
    'boundsInFrame': {
      'left': _number(bounds.left),
      'top': _number(bounds.top),
      'width': _number(bounds.width),
      'height': _number(bounds.height),
    },
  };
}

Map<String, Object?> _ownedChildPadding(
  widgets.Element element,
  rendering.RenderBox root,
  List<Object?> held,
) {
  final box = _ownedChildBox(element);
  if (element is! widgets.RenderObjectElement ||
      element.widget is! widgets.Padding ||
      box is! rendering.RenderPadding ||
      !identical(element.renderObject, box)) {
    throw StateError('DOCS_OWNED_CHILD_PADDING_OWNER_REQUIRED');
  }
  final parameter = box.padding;
  final direction = box.textDirection;
  held.addAll([parameter, direction]);
  final resolved = parameter.resolve(direction);
  return {
    'box': _ownedChildBoxData(element, root, held),
    'direction': direction?.name,
    'currentRenderPadding': {
      'left': _number(resolved.left),
      'top': _number(resolved.top),
      'right': _number(resolved.right),
      'bottom': _number(resolved.bottom),
    },
    'quantity': 'current-public-render-padding-parameter-only',
  };
}

widgets.Element _ownedSlotElement(
  widgets.Element owner,
  widgets.Widget declaration,
  List<Object?> held,
) {
  final matches = <widgets.Element>[];
  void visit(widgets.Element element) {
    if (!element.mounted) {
      throw StateError('DOCS_OWNED_CHILD_SLOT_UNMOUNTED');
    }
    held.addAll([element, element.widget]);
    if (identical(element.widget, declaration)) {
      matches.add(element);
      return;
    }
    element.visitChildren((child) {
      held.addAll([element, child]);
      visit(child);
    });
  }

  visit(owner);
  if (matches.length != 1) {
    throw StateError('DOCS_OWNED_CHILD_EXACT_SLOT_REQUIRED');
  }
  return matches.single;
}

List<Map<String, Object?>> _ownedSlotPaddingPath(
  widgets.Element slot,
  widgets.Element owner,
  rendering.RenderBox root,
  List<Object?> held,
) {
  final result = <Map<String, Object?>>[];
  var reached = false;
  // Read the complete ancestor path, not a selected first Padding by type.
  slot.visitAncestorElements((element) {
    held.addAll([element, element.widget]);
    reached = identical(element, owner);
    if (reached) return false;
    if (element is widgets.RenderObjectElement &&
        element.widget is widgets.Padding &&
        element.renderObject is rendering.RenderPadding) {
      result.add(_ownedChildPadding(element, root, held));
    }
    return true;
  });
  if (!reached) throw StateError('DOCS_OWNED_CHILD_SLOT_PATH_CHANGED');
  return result;
}

Map<String, Object?> _ownedCaptionText(
  widgets.Element caption,
  rendering.RenderBox root,
  List<Object?> held,
) {
  final input = caption.widget;
  if (input is! coui.WrappedText || input.child is! widgets.Text) {
    return {'observed': false, 'reason': 'No original caption Text slot.'};
  }
  final textElement = _ownedSlotElement(caption, input.child, held);
  final paragraph = textElement.findRenderObject();
  if (paragraph is! rendering.RenderParagraph) {
    return {
      'observed': false,
      'reason': 'The Text render root is not a paragraph.',
    };
  }
  final owners = <widgets.RenderObjectElement>[];
  void visit(widgets.Element element) {
    if (element is widgets.RenderObjectElement &&
        identical(element.renderObject, paragraph)) {
      owners.add(element);
    }
    element.visitChildren(visit);
  }

  visit(textElement);
  if (owners.length != 1 || owners.single.widget is! widgets.RichText) {
    return {'observed': false, 'reason': 'No exact mounted RichText owner.'};
  }
  final owner = owners.single;
  final richText = owner.widget as widgets.RichText;
  final span = paragraph.text;
  if (!identical(richText.text, span) ||
      !identical(richText.textScaler, paragraph.textScaler) ||
      richText.textAlign != paragraph.textAlign ||
      richText.maxLines != paragraph.maxLines ||
      richText.softWrap != paragraph.softWrap ||
      richText.overflow != paragraph.overflow ||
      richText.strutStyle != paragraph.strutStyle ||
      richText.textWidthBasis != paragraph.textWidthBasis ||
      richText.textHeightBehavior != paragraph.textHeightBehavior ||
      richText.hyphens != paragraph.hyphens ||
      (richText.textDirection ?? widgets.Directionality.of(owner)) !=
          paragraph.textDirection ||
      (richText.locale ?? widgets.Localizations.maybeLocaleOf(owner)) !=
          paragraph.locale) {
    throw StateError('DOCS_OWNED_CHILD_TEXT_CHANNEL_CHANGED');
  }
  final style = span is widgets.TextSpan ? span.style : null;
  held.addAll([
    textElement,
    input.child,
    owner,
    richText,
    paragraph,
    span,
    paragraph.textScaler,
    paragraph.locale,
    style,
    paragraph.textAlign,
    paragraph.textDirection,
    paragraph.maxLines,
    paragraph.softWrap,
    paragraph.overflow,
    paragraph.strutStyle,
    paragraph.textWidthBasis,
    paragraph.textHeightBehavior,
    paragraph.hyphens,
  ]);
  final box = _ownedChildBoxData(owner, root, held);
  final text = span.toPlainText();
  final fragments = paragraph.getBoxesForSelection(
    widgets.TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  final matrix = paragraph.getTransformTo(root);
  final strut = paragraph.strutStyle;
  final heightBehavior = paragraph.textHeightBehavior;
  final fragmentData = <Map<String, Object?>>[];
  for (final fragment in fragments) {
    final rect = rendering.MatrixUtils.transformRect(matrix, fragment.toRect());
    if (!rect.isFinite) {
      throw StateError('DOCS_OWNED_CHILD_NONFINITE_TEXT_FRAGMENT');
    }
    fragmentData.add({
      'left': _number(rect.left),
      'top': _number(rect.top),
      'width': _number(rect.width),
      'height': _number(rect.height),
      'direction': fragment.direction.name,
    });
  }
  return {
    'observed': true,
    'box': box,
    'text': text,
    'fontFamily': style?.fontFamily,
    'fontFamilyFallback': style?.fontFamilyFallback,
    'fontWeight': style?.fontWeight?.value,
    'fontSize': style?.fontSize,
    'height': style?.height,
    'letterSpacing': style?.letterSpacing,
    'paragraphLocale': paragraph.locale?.toLanguageTag(),
    'declaredRichTextLocale': richText.locale?.toLanguageTag(),
    'paragraphDirection': paragraph.textDirection.name,
    'declaredRichTextDirection': richText.textDirection?.name,
    'textAlign': paragraph.textAlign.name,
    'maxLines': paragraph.maxLines,
    'softWrap': paragraph.softWrap,
    'overflow': paragraph.overflow.name,
    'textWidthBasis': paragraph.textWidthBasis.name,
    'hyphens': paragraph.hyphens.name,
    'strutStyle': strut == null
        ? null
        : {
            'fontFamily': strut.fontFamily,
            'fontFamilyFallback': strut.fontFamilyFallback,
            'fontSize': strut.fontSize,
            'height': strut.height,
            'leading': strut.leading,
            'fontWeight': strut.fontWeight?.value,
            'fontStyle': strut.fontStyle?.name,
            'forceStrutHeight': strut.forceStrutHeight,
            'leadingDistribution': strut.leadingDistribution?.name,
          },
    'textHeightBehavior': heightBehavior == null
        ? null
        : {
            'applyHeightToFirstAscent': heightBehavior.applyHeightToFirstAscent,
            'applyHeightToLastDescent': heightBehavior.applyHeightToLastDescent,
            'leadingDistribution': heightBehavior.leadingDistribution.name,
          },
    'noTextScaling': paragraph.textScaler == widgets.TextScaler.noScaling,
    'scaledFontSize': style?.fontSize == null
        ? null
        : paragraph.textScaler.scale(style!.fontSize!),
    'fragmentBoxesInFrame': fragmentData,
    'engineLineMetricsProved': false,
    'shapingLocaleProved': false,
  };
}

/// Retained local bytes/data only; this object has no enrollment/use method.
final class NativeDocsSceneFramePng {
  NativeDocsSceneFramePng._(Uint8List png, this._factsLiteral)
    : _png = Uint8List.fromList(png);
  final Uint8List _png;
  final String _factsLiteral;
  Uint8List get pngBytes => Uint8List.fromList(_png);
  Map<String, Object?> get facts =>
      (jsonDecode(_factsLiteral) as Map).cast<String, Object?>();
}

final class _FrameSnapshot {
  const _FrameSnapshot(
    this.identities,
    this.layer,
    this.bounds,
    this.factsLiteral,
  );
  final List<Object> identities;
  final rendering.OffsetLayer layer;
  final ui.Rect bounds;
  final String factsLiteral;
  bool same(_FrameSnapshot other) =>
      factsLiteral == other.factsLiteral &&
      identities.length == other.identities.length &&
      identities.indexed.every(
        (entry) => identical(entry.$2, other.identities[entry.$1]),
      );
}

final class _FrameBoundary extends widgets.RepaintBoundary {
  const _FrameBoundary({required super.child, super.key});
  @override
  rendering.RenderRepaintBoundary createRenderObject(
    widgets.BuildContext context,
  ) => _FrameRenderBoundary();
}

final class _FrameRenderBoundary extends rendering.RenderRepaintBoundary {
  rendering.OffsetLayer get captureLayer {
    final current = layer;
    if (current is! rendering.OffsetLayer) {
      throw StateError('DOCS_SCENE_FRAME_PAINT_LAYER_REQUIRED');
    }
    return current;
  }
}

List<widgets.Element> _children(widgets.Element element) {
  final result = <widgets.Element>[];
  element.visitChildren(result.add);
  return result;
}

widgets.Element _single(widgets.Element element) {
  final children = _children(element);
  if (children.length != 1) {
    throw StateError('DOCS_SCENE_FRAME_DIRECT_EDGE_CHANGED');
  }
  return children.single;
}

void _retainTree(widgets.Element element, List<Object> identities) {
  if (!element.mounted) throw StateError('DOCS_SCENE_FRAME_TREE_UNMOUNTED');
  identities.addAll([element, element.widget]);
  element.visitChildren((child) {
    identities.addAll([element, child]);
    _retainTree(child, identities);
  });
}

Object _number(double value) {
  if (value == double.infinity) return 'infinity';
  if (!value.isFinite) throw StateError('DOCS_SCENE_FRAME_NONFINITE');
  return value;
}

Map<String, Object> _size(ui.Size value) => {
  'width': _number(value.width),
  'height': _number(value.height),
};
