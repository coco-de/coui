import 'dart:math' as math;

import 'package:coui_flutter/coui_flutter.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:url_launcher/link.dart' as launcher;

import '../../../../internal/preview/flutter_playground_controls.dart';
import '../../mockup_control_icons.dart';
import '../../mockup_inspection.dart';
import '../../mockup_rotation.dart';
import '../../mockup_fold_interaction.dart';
import 'mockup_checkout_screen.dart';

/// The same device controls drive the documentation inspector and its playground.
class MockupInspectorExample extends StatefulWidget {
  const MockupInspectorExample({super.key}) : props = null, frameColor = null;
  const MockupInspectorExample.playground({required Map<String, String> this.props, this.frameColor, super.key});

  final Map<String, String>? props;
  final CoreColor? frameColor;

  @override
  State<MockupInspectorExample> createState() => _InspectorState();
}

class _InspectorState extends State<MockupInspectorExample> with SingleTickerProviderStateMixin {
  late MockupInspection inspection;
  bool detailsOpen = false;
  final rotation = MockupRotationTransition();
  final foldMotion = MockupFoldInteraction();
  late final _animation = AnimationController(vsync: this, duration: CoreMockupFoldableStyle.defaultDuration)
    ..addListener(_tick);

  void _tick() {
    final target = foldMotion.target;
    if (target == null && !rotation.moving) return;
    setState(() {
      if (rotation.moving) {
        rotation.advance(_animation.value);
      } else {
        foldMotion.advance(inspection, _animation.value);
      }
    });
    if (!rotation.moving && foldMotion.target == null && compact) {
      FlutterPlaygroundControls.publish(context, inspection.playgroundProps);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if ((rotation.moving || foldMotion.target != null) && MediaQuery.disableAnimationsOf(context)) _animation.value = 1;
  }

  bool get compact => widget.props != null;

  @override
  void initState() {
    super.initState();
    inspection = _initial();
    for (final entry in mockupControlPaths.entries) {
      final id = _docsIcon(entry.key).id;
      if (!IconResolver.instance.has(id)) {
        IconResolver.instance.register(
          id,
          IconSvgData(
            width: 24,
            height: 24,
            body:
                '<path d="${entry.value}" fill="none" stroke="currentColor" stroke-width="2" '
                'stroke-linecap="round" stroke-linejoin="round"/>',
          ),
        );
      }
    }
  }

  IconName _docsIcon(IconName name) => IconName('coui-docs', 'mockup-${name.name}');

  MockupInspection _initial() => widget.props == null ? MockupInspection() : MockupInspection.playground(widget.props!);

  @override
  void didUpdateWidget(MockupInspectorExample oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(oldWidget.props, widget.props) && !mapEquals(inspection.playgroundProps, widget.props)) {
      _animation.stop();
      foldMotion.stop();
      rotation.advance(1);
      inspection = _initial();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    foldMotion.stop();
    super.dispose();
  }

  void _posture(double target) {
    if (target == inspection.angle || MediaQuery.disableAnimationsOf(context)) {
      _change(() => inspection.selectPosture(target));
      return;
    }
    rotation.advance(1);
    foldMotion.beginMove(inspection, target);
    _animation.duration = foldMotion.duration;
    _animation.forward(from: 0);
  }

  void _rotate({required bool left}) {
    final change = left ? inspection.rotateLeft : inspection.rotateRight;
    if (MediaQuery.disableAnimationsOf(context)) {
      _change(change);
      return;
    }
    foldMotion.stop();
    rotation.begin(mockupPreviewSize(inspection), left: left);
    setState(change);
    _animation.duration = MockupRotationTransition.duration;
    _animation.forward(from: 0);
  }

  void _slide(double angle) {
    if (!foldMotion.dragging) {
      _change(() => inspection.setSliderAngle(angle));
      return;
    }
    setState(() => foldMotion.dragTo(inspection, angle));
  }

  void _change(VoidCallback update) {
    _animation.stop();
    foldMotion.stop();
    rotation.advance(1);
    setState(update);
    if (compact) FlutterPlaygroundControls.publish(context, inspection.playgroundProps);
  }

  Widget _choice(InspectorChoice choice) {
    final options = compact && choice.label == '기기' ? inspection.compactModels : choice.options;
    return Select<String>(
      label: choice.label,
      size: .sm,
      value: choice.selected,
      enabled: options.length > 1,
      items: [for (final item in options.entries) CoreSelectItem(value: item.key, label: item.value)],
      onChanged: (value) => _change(() => choice.change(value)),
    );
  }

  Widget _switch(InspectorSwitch item) => Toggle(
    size: .sm,
    label: item.label,
    value: item.value,
    enabled: item.enabled,
    onChanged: (on) => _change(() => item.change(on)),
  );

  Widget _preview() {
    final fit = inspection.fitSafeArea ? MockupContentFit.safeArea : MockupContentFit.fullScreen;
    if (inspection.folds) {
      final padding = foldMotion.appPadding(inspection);
      return Mockup.foldable(
        width: inspection.previewWidth,
        frameColor: widget.frameColor,
        foldAngle: inspection.angle,
        mockupFoldableStyle: const CoreMockupFoldableStyle(duration: Duration.zero),
        profile: inspection.selection,
        contentFit: fit,
        showSafeArea: inspection.safeArea,
        measurements: inspection.measurements,
        showSystemBars: inspection.systemBars,
        showCutouts: inspection.cutouts,
        showCamera: inspection.camera,
        showHinge: inspection.hinge,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            padding?.left ?? 0,
            padding?.top ?? 0,
            padding?.right ?? 0,
            padding?.bottom ?? 0,
          ),
          child: const MockupCheckoutScreen(),
        ),
      );
    }
    return Mockup.device(
      width: inspection.previewWidth,
      frameColor: widget.frameColor,
      profile: inspection.selection,
      contentFit: fit,
      showSafeArea: inspection.safeArea,
      measurements: inspection.measurements,
      showSystemBars: inspection.systemBars,
      showCutouts: inspection.cutouts,
      showCamera: inspection.camera,
      showHinge: inspection.hinge,
      child: const MockupCheckoutScreen(),
    );
  }

  Widget _canvas() {
    final body = mockupPreviewSize(inspection);
    final box = rotation.size(body);
    final background = Theme.of(
      context,
    ).colorScheme.resolve(const CoreColor.token(CoreColors.surfaceContainerLow)).toValue();
    return Semantics(
      container: true,
      label: '기기 미리보기',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CoreRadiusRole.panel),
        child: ColoredBox(
          color: background,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fitWidth = inspection.folds && compact ? mockupFoldableWidth : mockupPhoneWidth;
              final canvasHeight = (22 + (box.canvasHeight - 22) * math.min(1.0, constraints.maxWidth / fitWidth))
                  .clamp(220.0, box.canvasHeight);
              return SizedBox(
                height: canvasHeight,
                child: SingleChildScrollView(
                  primary: false,
                  child: SingleChildScrollView(
                    primary: false,
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: constraints.maxWidth, minHeight: canvasHeight),
                      child: Padding(
                        padding: EdgeInsets.zero,
                        child: Center(
                          child: SizedBox(
                            width: inspection.fitsPreview ? math.min(box.width, constraints.maxWidth) : box.width,
                            child: FittedBox(
                              child: SizedBox(
                                width: box.width,
                                height: box.height,
                                child: OverflowBox(
                                  minWidth: body.width,
                                  maxWidth: body.width,
                                  minHeight: body.height,
                                  maxHeight: body.height,
                                  child: Transform.rotate(
                                    angle: rotation.radians,
                                    child: Transform.scale(scale: rotation.scale(body), child: _preview()),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _action(String label, Widget child, VoidCallback? action, {bool? selected}) => Tooltip(
    message: label,
    child: Semantics(
      label: label,
      selected: selected,
      child: Button(
        size: .sm,
        variant: selected == true ? .secondary : .ghost,
        shape: .square,
        enabled: action != null,
        onPressed: action,
        child: ExcludeSemantics(child: child),
      ),
    ),
  );

  Widget _toolbar(double spacing) {
    final folds = inspection.folds;
    final partial = inspection.model.partialAngle;
    Widget posture(String label, IconName icon, double angle) => _action(
      label,
      Icon(_docsIcon(icon)),
      () => _posture(angle),
      selected: inspection.angle == angle,
    );
    final scheme = Theme.of(context).colorScheme;
    Widget group(List<Widget> actions) => DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.resolve(const CoreColor.token(CoreColors.surfaceContainerLowest)).toValue(),
        border: Border.all(color: scheme.resolve(const CoreColor.token(CoreColors.outlineVariant)).toValue()),
        borderRadius: BorderRadius.circular(CoreRadius.radius12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(mainAxisSize: .min, children: actions),
      ),
    );
    return Wrap(
      alignment: .center,
      crossAxisAlignment: .center,
      spacing: spacing,
      runSpacing: spacing,
      children: [
        group([
          _action(
            '축소',
            const Icon(LucideIcons.minus),
            inspection.canZoomOut ? () => _change(inspection.zoomOut) : null,
          ),
          _action(
            inspection.actualSize ? '화면에 맞춤' : '실제 크기 (1:1)',
            const Text('1:1'),
            () => _change(inspection.toggleActualSize),
            selected: inspection.actualSize,
          ),
          _action('확대', const Icon(LucideIcons.plus), inspection.canZoomIn ? () => _change(inspection.zoomIn) : null),
          Text(inspection.fitsPreview ? '맞춤' : '${inspection.zoomPercent}%').labelSmall.onSurfaceVariant,
        ]),
        group([
          _action('왼쪽으로 회전', Icon(_docsIcon(LucideIcons.rotateCcw)), () => _rotate(left: true)),
          _action('오른쪽으로 회전', const Icon(LucideIcons.rotateCw), () => _rotate(left: false)),
        ]),
        if (folds)
          group([
            posture('닫힘', LucideIcons.smartphone, 0),
            posture('부분 열림', LucideIcons.bookOpen, partial),
            posture('펼침', LucideIcons.columns2, 180),
          ]),
      ],
    );
  }

  Widget _choices(double spacing) {
    const headerChoices = {'기기', '기준 기록', '분할 윈도', '내비게이션'};
    final choices = inspection.choices.where((choice) => headerChoices.contains(choice.label)).toList();
    if (choices.every((choice) => choice.label != '기준 기록')) {
      choices.insert(1, (label: '기준 기록', selected: '', options: const {'': '기본 조건'}, change: (_) {}));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ((constraints.maxWidth + spacing) / (150 + spacing)).floor().clamp(1, choices.length);
        final width = math.max(0.0, (constraints.maxWidth - spacing * (columns - 1)) / columns);
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [for (final choice in choices) SizedBox(width: width, child: _choice(choice))],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const spacing = CoreSpace.space8;
    final topSwitches = [
      ...inspection.deviceModeSwitches,
      if (compact) ...inspection.inspectionSwitches.where((item) => item.label == '안전 영역 채우기'),
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: spacing,
          children: [
            _choices(spacing),
            if (topSwitches.isNotEmpty)
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [for (final item in topSwitches) _switch(item)],
              ),
            _canvas(),
            Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final item in inspection.measurementSwitches) _switch(item),
              ],
            ),
            for (final reading in inspection.measurementReadings) Text(reading).labelSmall.onSurfaceVariant,
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.toValue())),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: spacing + 1),
                child: _toolbar(spacing),
              ),
            ),
            if (inspection.folds)
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: '접힘 각도',
                      child: Slider(
                        value: inspection.angle,
                        min: 0,
                        max: 180,
                        step: 1,
                        onChangeStart: (_) {
                          _animation.stop();
                          rotation.advance(1);
                          foldMotion.beginDrag();
                        },
                        onChanged: _slide,
                        onChangeEnd: (value) => _change(() => inspection.setSliderAngle(value)),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text('${inspection.angle.round()}°', textAlign: .end).labelMedium.onSurfaceVariant,
                  ),
                ],
              ),
            Wrap(
              spacing: spacing,
              runSpacing: spacing,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    [
                      MockupInspection.displayLabel(inspection.viewport.display),
                      MockupInspection.rotationLabel(inspection.condition.rotation),
                      if (inspection.viewport.capture == null) inspection.measurementStatus,
                    ].join(' · '),
                  ).labelSmall.onSurfaceVariant,
                ),
                launcher.Link(
                  uri: Uri.parse(inspection.referenceUrl),
                  target: launcher.LinkTarget.blank,
                  builder: (context, follow) => Button(
                    size: .sm,
                    variant: .ghost,
                    onPressed: follow,
                    child: Text('${inspection.model.label} 측정 자료 ↗'),
                  ),
                ),
                Button(
                  size: .sm,
                  variant: .outline,
                  onPressed: () => setState(() => detailsOpen = true),
                  child: const Text('상세보기'),
                ),
              ],
            ),
            Dialog(
              open: detailsOpen,
              onClose: () => setState(() => detailsOpen = false),
              title: const Text('측정 조건과 영역'),
              content: Builder(
                builder: (_) => DescriptionCard(
                  layout: .vertical,
                  variant: .ghost,
                  rows: [
                    for (final row in inspection.readings().entries) DescriptionRow(label: row.key, value: row.value),
                  ],
                ),
              ),
              actions: [
                Button(size: .sm, onPressed: () => setState(() => detailsOpen = false), child: const Text('닫기')),
              ],
            ),
            if (!compact) ...[
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [for (final item in inspection.inspectionSwitches) _switch(item)],
              ),
              CodeSnippet(code: inspection.code, mode: 'dart'),
            ],
          ],
        ),
      ),
    );
  }
}
