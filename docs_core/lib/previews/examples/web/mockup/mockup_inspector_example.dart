import 'package:coui_web/coui_web.dart';
import 'package:docs_core/internal/preview/web_playground_actions.dart';
import 'package:docs_core/shared/preview_constraints.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../../mockup_control_icons.dart';
import '../../mockup_inspection.dart';
import '../../mockup_rotation.dart';
import '../../mockup_fold_interaction.dart';
import 'mockup_checkout_screen.dart';

/// Inspect a preview window, or embed its device controls in the Playground.
class MockupInspectorExample extends StatefulComponent {
  const MockupInspectorExample({super.key}) : props = null, frameColor = null;
  const MockupInspectorExample.playground({required Map<String, String> this.props, this.frameColor, super.key});

  final Map<String, String>? props;
  final CoreColor? frameColor;

  @override
  State<MockupInspectorExample> createState() => _InspectorState();
}

class _InspectorState extends State<MockupInspectorExample> {
  late MockupInspection inspection;
  bool detailsOpen = false;
  final rotation = MockupRotationTransition();
  final foldMotion = MockupFoldInteraction();
  int? _frame;
  double _startTime = 0;

  bool get _reduceMotion => web.window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  void _tick(double timestamp) {
    _frame = null;
    if (!mounted || (!rotation.moving && foldMotion.target == null)) return;
    final duration = rotation.moving ? MockupRotationTransition.duration : foldMotion.duration;
    final progress = _reduceMotion ? 1.0 : ((timestamp - _startTime) / duration.inMilliseconds).clamp(0.0, 1.0);
    setState(() {
      if (rotation.moving) {
        rotation.advance(progress);
      } else {
        foldMotion.advance(inspection, progress);
      }
    });
    if (rotation.moving || foldMotion.target != null) {
      _frame = web.window.requestAnimationFrame(_tick.toJS);
    } else if (compact) {
      WebPlaygroundActions.maybeOf(context)?.setProps(inspection.playgroundProps);
    }
  }

  void _cancelFrame() {
    if (_frame case final id?) web.window.cancelAnimationFrame(id);
    _frame = null;
  }

  static int _nextDetailsId = 0;
  late final String _detailsTriggerId = 'mockup-details-${_nextDetailsId++}';

  web.MutationObserver? _focusObserver;

  void _closeDetails() {
    setState(() => detailsOpen = false);
    if (!kIsWeb) return;
    final trigger = web.document.getElementById(_detailsTriggerId) as web.HTMLElement?;
    if (trigger == null) return;
    final background = trigger.closest('[inert]');
    if (background == null) {
      trigger.focus();
      return;
    }
    // The portal releases the background after the dialog's exit transition.
    _focusObserver?.disconnect();
    _focusObserver = web.MutationObserver(
      ((JSArray<web.MutationRecord> _, web.MutationObserver observer) {
        if (background.hasAttribute('inert')) return;
        observer.disconnect();
        _focusObserver = null;
        if (mounted && !detailsOpen && trigger.isConnected) trigger.focus();
      }).toJS,
    )..observe(background, web.MutationObserverInit(attributes: true, attributeFilter: ['inert'.toJS].toJS));
  }

  bool get compact => component.props != null;

  @override
  void initState() {
    super.initState();
    inspection = component.props == null ? MockupInspection() : MockupInspection.playground(component.props!);
  }

  @override
  void didUpdateComponent(MockupInspectorExample oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (component.props != oldComponent.props) {
      _cancelFrame();
      foldMotion.stop();
      rotation.advance(1);
      inspection = component.props == null ? MockupInspection() : MockupInspection.playground(component.props!);
    }
  }

  @override
  void dispose() {
    _cancelFrame();
    _focusObserver?.disconnect();
    foldMotion.stop();
    super.dispose();
  }

  void _posture(double target) {
    _cancelFrame();
    if (!const bool.fromEnvironment('dart.library.js_interop') || target == inspection.angle || _reduceMotion) {
      _change(() => inspection.selectPosture(target));
      return;
    }
    rotation.advance(1);
    foldMotion.beginMove(inspection, target);
    _startTime = web.window.performance.now();
    _frame = web.window.requestAnimationFrame(_tick.toJS);
  }

  void _rotate({required bool left}) {
    final change = left ? inspection.rotateLeft : inspection.rotateRight;
    if (!kIsWeb || _reduceMotion) {
      _change(change);
      return;
    }
    _cancelFrame();
    foldMotion.stop();
    rotation.begin(mockupPreviewSize(inspection), left: left);
    setState(change);
    _startTime = web.window.performance.now();
    _frame = web.window.requestAnimationFrame(_tick.toJS);
  }

  void _slide(double angle) {
    if (!foldMotion.dragging) {
      _change(() => inspection.setSliderAngle(angle));
      return;
    }
    setState(() => foldMotion.dragTo(inspection, angle));
  }

  void _change(void Function() update) {
    _cancelFrame();
    foldMotion.stop();
    rotation.advance(1);
    setState(update);
    if (compact) WebPlaygroundActions.maybeOf(context)?.setProps(inspection.playgroundProps);
  }

  Component _preview() {
    final fit = inspection.fitSafeArea ? MockupContentFit.safeArea : MockupContentFit.fullScreen;
    if (inspection.folds) {
      final padding = foldMotion.appPadding(inspection);
      return Mockup.foldable(
        width: inspection.previewWidth,
        frameColor: component.frameColor,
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
        child: div(
          classes: 'h-full w-full',
          styles: Styles(
            raw: {
              'box-sizing': 'border-box',
              if (padding != null)
                'padding': '${padding.top}px ${padding.right}px ${padding.bottom}px ${padding.left}px',
            },
          ),
          [const MockupCheckoutScreen()],
        ),
      );
    }
    return Mockup.device(
      width: inspection.previewWidth,
      frameColor: component.frameColor,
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

  Component _select(String label, String selected, Map<String, String> options, void Function(String)? change) =>
      Select<String>(
        label: label,
        size: .sm,
        value: selected,
        enabled: change != null && options.length > 1,
        css: const Styles(raw: {'min-width': '0', 'max-width': '100%'}),
        items: [for (final item in options.entries) CoreSelectItem(value: item.key, label: item.value)],
        onChanged: change == null ? null : (value) => _change(() => change(value)),
      );

  Component _switches(Iterable<InspectorSwitch> switches) => div(classes: 'flex flex-wrap gap-2', [
    for (final item in switches)
      Toggle(
        size: .sm,
        label: item.label,
        value: item.value,
        enabled: item.enabled,
        onChanged: item.enabled ? (on) => _change(() => item.change(on)) : null,
      ),
  ]);

  Component _icon(IconName name) {
    final path = mockupControlPaths[name];
    if (path == null) return Icon(name, iconStyle: const CoreIconStyle(size: 16));
    return Component.element(
      tag: 'svg',
      attributes: const {
        'aria-hidden': 'true',
        'focusable': 'false',
        'width': '16',
        'height': '16',
        'viewBox': '0 0 24 24',
        'stroke': 'currentColor',
        'stroke-width': '1.875',
        'stroke-linecap': 'round',
        'stroke-linejoin': 'round',
        'fill': 'none',
      },
      children: [
        Component.element(tag: 'path', attributes: {'d': path}),
      ],
    );
  }

  Component _tool(String label, Component child, void Function()? activate, {bool? pressed}) => Button(
    variant: pressed == true ? .secondary : .ghost,
    size: .sm,
    shape: .square,
    attributes: {'aria-label': label, 'title': label, if (pressed != null) 'aria-pressed': '$pressed'},
    onPressed: activate,
    child: child,
  );

  Component _group(String label, List<Component> controls) => div(
    attributes: {'role': 'group', 'aria-label': label},
    classes: 'flex items-center',
    styles: const Styles(
      raw: {
        'border': '1px solid rgb(var(--coui-outline-variant))',
        'border-radius': 'var(--coui-radius-12)',
        'padding': '2px',
        'background-color': 'rgb(var(--coui-surface-container-lowest))',
      },
    ),
    controls,
  );

  Component _toolbar() => div(
    classes: 'flex min-w-0 flex-col gap-2',
    styles: const Styles(raw: {'border-top': '1px solid rgb(var(--coui-outline-variant))', 'padding-top': '8px'}),
    [
      div(classes: 'flex flex-wrap items-center justify-center gap-2', [
        _group('미리보기 배율', [
          _tool('축소', _icon(LucideIcons.minus), inspection.canZoomOut ? () => _change(inspection.zoomOut) : null),
          _tool(
            inspection.actualSize ? '화면에 맞춤' : '실제 크기 (1:1)',
            const Text('1:1'),
            () => _change(inspection.toggleActualSize),
            pressed: inspection.actualSize,
          ),
          _tool('확대', _icon(LucideIcons.plus), inspection.canZoomIn ? () => _change(inspection.zoomIn) : null),
          Text(inspection.fitsPreview ? '맞춤' : '${inspection.zoomPercent}%').labelSmall.onSurfaceVariant,
        ]),
        _group('기기 회전', [
          _tool('왼쪽으로 회전', _icon(LucideIcons.rotateCcw), () => _rotate(left: true)),
          _tool('오른쪽으로 회전', _icon(LucideIcons.rotateCw), () => _rotate(left: false)),
        ]),
        if (inspection.folds)
          _group('접힘 자세', [
            for (final (label, icon, angle) in [
              ('닫힘', LucideIcons.smartphone, 0.0),
              ('부분 열림', LucideIcons.bookOpen, inspection.model.partialAngle),
              ('펼침', LucideIcons.columns2, 180.0),
            ])
              _tool(
                label,
                _icon(icon),
                () => _posture(angle),
                pressed: inspection.angle == angle,
              ),
          ]),
      ]),
      if (inspection.folds)
        div(classes: 'flex min-w-0 items-center', [
          div(classes: 'min-w-0 flex-1', [
            _AngleSlider(
              value: inspection.angle,
              onChangeStart: (_) {
                _cancelFrame();
                rotation.advance(1);
                foldMotion.beginDrag();
              },
              onChanged: _slide,
              onChangeEnd: (value) => _change(() => inspection.setSliderAngle(value)),
            ),
          ]),
          div(classes: 'w-12 shrink-0 text-end', [Text('${inspection.angle.round()}°').labelMedium.onSurfaceVariant]),
        ]),
    ],
  );

  @override
  Component build(BuildContext context) {
    final choices = inspection.choices;
    final model = choices.firstWhere((choice) => choice.label == '기기');
    final record = choices.where((choice) => choice.label == '기준 기록').firstOrNull;
    final toggles = [
      ...inspection.deviceModeSwitches,
      if (compact) inspection.inspectionSwitches.singleWhere((item) => item.label == '안전 영역 채우기'),
    ];
    final stage = docsPreviewConstraintsFor('mockup', 'inspector').maxHeight - 2 * kDocsPreviewContentInset;
    final body = mockupPreviewSize(inspection);
    final box = rotation.size(body);
    return div(
      classes: 'flex w-full min-w-0 flex-col gap-2 text-start',
      styles: Styles(
        raw: {
          'max-width': '640px',
          if (!compact) ...{'max-height': '${stage}px', 'overflow-y': 'auto'},
          'container-type': 'inline-size',
          'overflow-wrap': 'anywhere',
          'box-sizing': 'border-box',
        },
      ),
      attributes: {'data-mockup-controls': compact ? 'playground' : 'inspector'},
      [
        div(
          styles: const Styles(
            raw: {
              'display': 'grid',
              'grid-template-columns': 'repeat(auto-fit, minmax(min(100%, 150px), 1fr))',
              'gap': '8px',
            },
          ),
          [
            _select(model.label, model.selected, compact ? inspection.compactModels : model.options, model.change),
            _select('기준 기록', record?.selected ?? '', record?.options ?? const {'': '기본 조건'}, record?.change),
            for (final choice in choices.where((item) => item.label == '내비게이션' || item.label == '분할 윈도'))
              _select(choice.label, choice.selected, choice.options, choice.change),
          ],
        ),
        if (toggles.isNotEmpty) _switches(toggles),
        div(
          attributes: const {'data-mockup-canvas': '', 'tabindex': '0', 'role': 'region', 'aria-label': '기기 미리보기'},
          styles: Styles(
            raw: {
              'width': '100%',
              'min-width': '0',
              'height':
                  'clamp(220px, calc(22px + min(100cqw, ${inspection.folds && compact ? mockupFoldableWidth : mockupPhoneWidth}px) * '
                  '${(box.canvasHeight - 22) / (inspection.folds && compact ? mockupFoldableWidth : mockupPhoneWidth)}), ${box.canvasHeight}px)',
              'flex': 'none',
              'overflow': 'auto',
              'container-type': 'inline-size',
              'overscroll-behavior': 'contain',
              'border-radius': 'var(--coui-radius-12)',
              'background-color': 'rgb(var(--coui-surface-container-low))',
            },
          ),
          [
            div(
              styles: const Styles(
                raw: {
                  'display': 'flex',
                  'align-items': 'center',
                  'justify-content': 'center',
                  'width': 'max-content',
                  'min-width': '100%',
                  'min-height': '100%',
                  'box-sizing': 'border-box',
                },
              ),
              [
                div(
                  styles: Styles(
                    raw: {
                      'position': 'relative',
                      'width': '${box.width}px',
                      'height': '${box.height}px',
                      if (inspection.fitsPreview) 'zoom': 'min(1, tan(atan2(100cqw, ${box.width}px)))',
                    },
                  ),
                  [
                    div(
                      attributes: const {'data-mockup-rotation': ''},
                      styles: Styles(
                        raw: {
                          'position': 'absolute',
                          'left': '50%',
                          'top': '50%',
                          'width': '${body.width}px',
                          'height': '${body.height}px',
                          'transform':
                              'translate(-50%, -50%) rotate(${rotation.radians}rad) scale(${rotation.scale(body)})',
                        },
                      ),
                      [_preview()],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        _switches(inspection.measurementSwitches),
        for (final reading in inspection.measurementReadings) Text(reading).labelSmall.onSurfaceVariant,
        _toolbar(),
        div(classes: 'flex flex-wrap items-center gap-2', [
          div(
            attributes: const {'role': 'status'},
            [
              Text(
                [
                  MockupInspection.displayLabel(inspection.viewport.display),
                  MockupInspection.rotationLabel(inspection.condition.rotation),
                  if (inspection.viewport.capture == null) inspection.measurementStatus,
                ].join(' · '),
              ).labelSmall.onSurfaceVariant,
            ],
          ),
          Link(
            href: inspection.referenceUrl,
            external: true,
            child: Text('${inspection.model.label} 측정 자료').labelSmall,
          ),
          Button(
            id: _detailsTriggerId,
            size: .sm,
            variant: .outline,
            attributes: const {'aria-haspopup': 'dialog'},
            onPressed: () => setState(() => detailsOpen = true),
            child: const Text('상세보기'),
          ),
        ]),
        Dialog(
          open: detailsOpen,
          onClose: _closeDetails,
          title: const Text('측정 조건과 영역'),
          content: Builder(
            builder: (_) => DescriptionCard(
              layout: .vertical,
              variant: .ghost,
              rows: [for (final row in inspection.readings().entries) DescriptionRow(label: row.key, value: row.value)],
            ),
          ),
          actions: [
            Button(size: .sm, attributes: const {'autofocus': ''}, onPressed: _closeDetails, child: const Text('닫기')),
          ],
        ),
        if (!compact) ...[
          _switches(inspection.inspectionSwitches),
          CodeSnippet(code: inspection.code, mode: 'dart'),
        ],
      ],
    );
  }
}

class _AngleSlider extends Slider {
  const _AngleSlider({
    required super.value,
    required super.onChanged,
    required super.onChangeStart,
    required super.onChangeEnd,
  }) : super(min: 0, max: 180, step: 1);

  @override
  void configureAttributes(UiComponentAttributes attributes) {
    super.configureAttributes(attributes);
    attributes
      ..addAria('label', '접힘 각도')
      ..addAria('valuetext', '${value.round()}°');
  }
}
