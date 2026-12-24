import 'package:coui_web/src/base/web_element_chrome.dart';
import 'package:coui_web/src/base/web_layout.dart';
import 'package:coui_web/src/util/core_to_css.dart';
import 'package:jaspr/dom.dart';

/// Layout that puts a form control on the **first line** of the text beside
/// it — shared by `Checkbox` and `Radio`, the Web twin of Flutter's
/// `FirstLineRow`.
///
/// Each slot is at least one line of text tall (`1lh`, read from the
/// typography the slot wears or inherits) and centres what it holds, so the
/// control's place does not depend on how many lines follow.
class FirstLineChrome {
  /// Chrome for a control [controlHeight] tall.
  ///
  /// [typographyClassName] / [typographyInline] name the first line's
  /// typography when it is not the one the root already sets — a description
  /// with no label over it.
  FirstLineChrome({
    required double controlHeight,
    String typographyClassName = '',
    Map<String, String>? typographyInline,
  }) : slot = WebElementChrome(
         className: _join([
           WebLayout.flexItemsCenter,
           WebLayout.shrinkZero,
           typographyClassName,
         ]),
         inlineStyles: Styles(
           raw: {...?typographyInline, 'min-height': '1lh'},
         ),
       ),
       contentClassName = typographyClassName,
       contentInline = {
         ...?typographyInline,
         // A control taller than its line pushes the text down to its
         // middle; zero for every size whose line holds the control.
         'margin-top':
             'max(${pinnedLengthCss(0)}, '
             'calc((${pinnedLengthCss(controlHeight)} - 1lh) / 2))',
       };

  /// Row holding just the control and a label with no description. Its own
  /// box, so the outer row can still centre it in a stated `minHeight` or
  /// beside a taller `trailing`.
  static const row = WebElementChrome(
    className:
        '${WebLayout.inlineFlex} ${WebLayout.itemsStart} '
        '${WebLayout.minWZero}',
  );

  /// Slot around the control — and around `prefix` / `trailing` once a
  /// description pins them to the first line too.
  final WebElementChrome slot;

  /// Classes the text block adds to its own.
  final String contentClassName;

  /// Inline CSS the text block adds to its own.
  final Map<String, String> contentInline;

  static String _join(List<String> classes) =>
      classes.where((cls) => cls.isNotEmpty).join(' ');
}
