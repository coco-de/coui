import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:universal_web/web.dart' as web;

import '../../../src/model/property_field.dart';
import '../../../src/web/docs_capture_sample.dart';
import '../../../src/web/docs_text_role_output.dart';
import 'docs_button_surface_controls.dart';

/// Both callers use the once-mounted normal factory. Only negative commands
/// change an input; every command restores the exact input before returning.
final class DocsTextRoleOutputFixture {
  final DocsButtonSurfaceFixture owner = DocsButtonSurfaceFixture();
  WebDocsCaptureSample? _sample;
  WebDocsTextRoleOutput? _output;

  Future<Map<String, Object?>> ready() async {
    final ownerEvidence = await owner.ready();
    await web.document.fonts.ready.toDart;
    for (var index = 0; index < 2; index++) {
      final done = Completer<void>();
      web.window.requestAnimationFrame(((JSNumber _) => done.complete()).toJS);
      await done.future;
    }
    final sample = WebDocsCaptureSample.read(owner.currentWitness);
    final before = jsonEncode(sample.raw);
    final selection = _SelectionState.read();
    final output = WebDocsTextRoleOutput.read(sample: sample);
    final leaf = sample.surface.textLeaf.node;
    final actual = leaf.ownerDocument!.createRange()
      ..setStart(leaf, 0)
      ..setEnd(leaf, leaf.length);
    final boxes = actual.getClientRects();
    final range = output.raw['textRange']! as Map<String, Object?>;
    _require(range['text'] == leaf.data, 'ACTUAL_TEXT');
    _require(range['startOffsetUTF16'] == 0, 'RANGE_START');
    _require(range['endOffsetUTF16'] == leaf.length, 'RANGE_END');
    _require(range['coordinateOrigin'] == 'CSS viewport', 'RANGE_ORIGIN');
    _requireSame(range['clientRectangles'], [
      for (var index = 0; index < boxes.length; index++)
        _rect(boxes.item(index)!),
    ], 'EVERY_ACTUAL_RANGE_RECTANGLE');
    _requireSame(
      range['boundingRectangle'],
      _rect(actual.getBoundingClientRect()),
      'ACTUAL_RANGE_UNION',
    );
    final raw = output.raw;
    final metrics = raw['lineMetrics']! as Map<String, Object?>;
    _require(metrics['availability'] == 'unavailable', 'NO_LINE_METRICS');
    for (final flag in [
      'sourceAuthenticated',
      'sharedFrameProved',
      'wholePaintExtentProved',
      'cropCorrespondenceProved',
    ]) {
      _require(raw[flag] == false, 'FALSE_$flag');
    }
    final fields = {...sample.values.keys, ...sample.unproved.keys};
    _require(
      fields.length == PropertyField.values.length &&
          fields.containsAll(PropertyField.values) &&
          !sample.values.keys.any(sample.unproved.containsKey),
      'ORIGINAL_ALL17',
    );
    _require(jsonEncode(sample.raw) == before, 'V1_SAMPLE_UNCHANGED');
    _require(owner.normalSceneFactoryCalls == 1, 'ONE_NORMAL_FACTORY_CALL');
    selection.requireUnchanged();
    output.requireCurrent();
    final detached = output.raw..clear();
    _require(detached.isEmpty, 'DETACHED_COPY');
    _require(
      output.raw['quantity'] == 'docs-owned-role-output-v1',
      'HELD_COPY_UNCHANGED',
    );
    _sample = sample;
    _output = output;
    return {
      'command': 'ready',
      'owner': ownerEvidence,
      'allRangeRectanglesExact': true,
      'rangeUnionExact': true,
      'selectionStateUnchanged': true,
      'v1SampleUnchanged': true,
      'v1FieldCount': fields.length,
      'v1ValueCount': sample.values.length,
      'v1UnprovedCount': sample.unproved.length,
      'v1Raw': sample.raw,
      'outputFacts': output.raw,
    };
  }

  Map<String, Object?> checkCss() {
    final (sample, output) = _healthy();
    final css = output.raw['computedLayoutCss']! as Map<String, Object?>;
    final actual = web.window.getComputedStyle(sample.surface.text.node);
    for (final entry in css.entries) {
      final fact = entry.value! as Map<String, Object?>;
      final value = actual.getPropertyValue(entry.key);
      if (value.isEmpty) {
        _require(
          fact['availability'] == 'unavailable',
          'EMPTY_CSS_UNAVAILABLE',
        );
        _require(!fact.containsKey('value'), 'NO_EMPTY_CSS_DEFAULT');
      } else {
        _require(fact['availability'] == 'available', 'CSS_AVAILABLE');
        _require(fact['value'] == value, 'LITERAL_CSS_VALUE');
      }
    }
    output.requireCurrent();
    return {
      'command': 'css-readback',
      'literalCssReadExact': true,
      'computedLayoutCss': css,
    };
  }

  Map<String, Object?> mutateAndReject(String command) {
    final (sample, output) = _healthy();
    return switch (command) {
      'foreign-text-leaf' ||
      'changed-text-leaf' => _textMutation(command, sample, output),
      'inherited-word-break' => _inheritedWordBreak(sample, output),
      _ => throw ArgumentError.value(command, 'command'),
    };
  }

  (WebDocsCaptureSample, WebDocsTextRoleOutput) _healthy() {
    final sample = _sample;
    final output = _output;
    if (sample == null || output == null) {
      throw StateError('Ready must precede a text-role control.');
    }
    // Broken setup fails outside every negative-control rejection catch.
    sample.requireCurrent();
    output.requireCurrent();
    return (sample, output);
  }
}

Map<String, Object?> _textMutation(
  String command,
  WebDocsCaptureSample sample,
  WebDocsTextRoleOutput output,
) {
  final leaf = sample.surface.textLeaf.node;
  final parent = leaf.parentNode!;
  final originalText = leaf.data;
  final replacement = leaf.cloneNode(true);
  final selection = _SelectionState.read();
  late final Map<String, Object?> result;
  try {
    if (command == 'foreign-text-leaf') {
      parent.replaceChild(replacement, leaf);
    } else {
      leaf.data = '$originalText foreign';
    }
    final rejection = _reject(output.requireCurrent);
    _require(
      rejection.origin == 'upstream-source',
      'TEXT_MUTATION_MUST_REACH_SOURCE_GUARD',
    );
    result = {
      'command': command,
      'rejected': true,
      'rejectionOrigin': rejection.origin,
      'reason': rejection.reason,
      'newHelperIsolationProved': false,
    };
  } finally {
    if (command == 'foreign-text-leaf') {
      parent.replaceChild(leaf, replacement);
    } else {
      leaf.data = originalText;
    }
  }
  sample.requireCurrent();
  output.requireCurrent();
  selection.requireUnchanged();
  return {
    ...result,
    'actualInputRestored': true,
    'selectionStateUnchanged': true,
  };
}

Map<String, Object?> _inheritedWordBreak(
  WebDocsCaptureSample sample,
  WebDocsTextRoleOutput output,
) {
  final body = web.document.body;
  if (body == null || !body.contains(sample.surface.geometry.node)) {
    throw StateError('An actual body ancestor is required.');
  }
  final originalStyle = body.getAttribute('style');
  final before = web.window
      .getComputedStyle(sample.surface.text.node)
      .getPropertyValue('word-break');
  final changed = before == 'break-all' ? 'keep-all' : 'break-all';
  final selection = _SelectionState.read();
  late final Map<String, Object?> result;
  try {
    // Negative-only inherited input outside the capture subtree.
    body.setAttribute(
      'style',
      '${originalStyle ?? ''}; word-break: $changed !important;',
    );
    final actual = web.window
        .getComputedStyle(sample.surface.text.node)
        .getPropertyValue('word-break');
    _require(actual == changed && actual != before, 'INHERITED_INPUT_REACHED');
    var upstreamCurrent = true;
    try {
      sample.requireCurrent();
    } on Object catch (error) {
      if (error is! StateError ||
          error.message != 'DOCS_CAPTURE_SAMPLE_CHANGED') {
        rethrow;
      }
      upstreamCurrent = false;
    }
    final rejection = _reject(output.requireCurrent);
    final isolated = upstreamCurrent && rejection.origin == 'new-output-helper';
    if (upstreamCurrent) {
      _require(isolated, 'CHANGED_OUTPUT_FACT_MUST_REJECT');
      final fresh = WebDocsTextRoleOutput.read(sample: sample);
      final css = fresh.raw['computedLayoutCss']! as Map<String, Object?>;
      final wordBreak = css['word-break']! as Map<String, Object?>;
      _require(wordBreak['value'] == changed, 'FRESH_ACTUAL_WORD_BREAK');
      fresh.requireCurrent();
    }
    result = {
      'command': 'inherited-word-break',
      'property': 'word-break',
      'actualBefore': before,
      'actualChanged': actual,
      'rejected': true,
      'rejectionOrigin': rejection.origin,
      'reason': rejection.reason,
      'upstreamSampleRemainedCurrent': upstreamCurrent,
      'newHelperIsolationProved': isolated,
    };
  } finally {
    if (originalStyle == null) {
      body.removeAttribute('style');
    } else {
      body.setAttribute('style', originalStyle);
    }
  }
  _require(body.getAttribute('style') == originalStyle, 'EXACT_STYLE_RESTORED');
  sample.requireCurrent();
  output.requireCurrent();
  selection.requireUnchanged();
  return {
    ...result,
    'actualInputRestored': true,
    'selectionStateUnchanged': true,
  };
}

({String origin, String reason}) _reject(void Function() read) {
  try {
    read();
  } on Object catch (error) {
    if (error is! StateError) rethrow;
    final reason = error.message;
    if (reason == 'DOCS_TEXT_ROLE_OUTPUT_CHANGED') {
      return (origin: 'new-output-helper', reason: reason);
    }
    if (reason == 'DOCS_CAPTURE_SAMPLE_CHANGED') {
      return (origin: 'upstream-sample', reason: reason);
    }
    if (reason.startsWith('DOCS_CAPTURE_SURFACE') ||
        reason.startsWith('CLIENT_PLAYGROUND_SOURCE_CHANGED:')) {
      return (origin: 'upstream-source', reason: reason);
    }
    rethrow;
  }
  throw StateError('Changed actual input was accepted.');
}

final class _SelectionState {
  _SelectionState._(this._nodes, this._offsets);

  factory _SelectionState.read() {
    final selection = web.document.getSelection();
    return _SelectionState._(
      [
        selection?.anchorNode,
        selection?.focusNode,
        if (selection != null)
          for (var index = 0; index < selection.rangeCount; index++) ...[
            selection.getRangeAt(index).startContainer,
            selection.getRangeAt(index).endContainer,
          ],
      ],
      [
        selection?.anchorOffset,
        selection?.focusOffset,
        selection?.rangeCount,
        if (selection != null)
          for (var index = 0; index < selection.rangeCount; index++) ...[
            selection.getRangeAt(index).startOffset,
            selection.getRangeAt(index).endOffset,
          ],
      ],
    );
  }

  final List<web.Node?> _nodes;
  final List<int?> _offsets;

  void requireUnchanged() {
    final current = _SelectionState.read();
    _require(
      _nodes.length == current._nodes.length &&
          _nodes.indexed.every(
            (item) => identical(item.$2, current._nodes[item.$1]),
          ) &&
          jsonEncode(_offsets) == jsonEncode(current._offsets),
      'GLOBAL_SELECTION_UNCHANGED',
    );
  }
}

void _requireSame(Object? actual, Object? expected, String label) =>
    _require(jsonEncode(actual) == jsonEncode(expected), label);

void _require(bool condition, String label) {
  if (!condition) throw StateError('TEXT_ROLE_CONTROL_$label');
}

Map<String, double> _rect(web.DOMRect rect) => {
  'left': rect.left,
  'top': rect.top,
  'right': rect.right,
  'bottom': rect.bottom,
  'width': rect.width,
  'height': rect.height,
};
