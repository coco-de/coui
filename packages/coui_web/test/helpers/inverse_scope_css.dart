/// [css] without the rules of an inverse scope (`data-theme="inverse"`).
///
/// The tests that read a stylesheet mode by mode — the light rules against
/// the dark ones — sort a selector by the brightness it names. An inverse
/// scope names a relation instead, and its selectors mention `dark` to say
/// what the page is, not what they paint, so they belong to neither side.
/// `inverse_brightness_scope_test.dart` reads them.
String withoutInverseScopes(String css) {
  final out = StringBuffer();
  var i = 0;
  while (i < css.length) {
    final open = css.indexOf('{', i);
    if (open < 0) {
      out.write(css.substring(i));
      break;
    }
    var depth = 1;
    var j = open + 1;
    for (; j < css.length && depth > 0; j++) {
      if (css[j] == '{') depth++;
      if (css[j] == '}') depth--;
    }
    final head = css.substring(i, open);
    final inner = css.substring(open + 1, j - 1);
    if (head.contains('@media')) {
      final kept = withoutInverseScopes(inner);
      if (kept.trim().isNotEmpty) out.write('$head{$kept}');
    } else if (!head.contains('[data-theme="inverse"]')) {
      out.write(css.substring(i, j));
    }
    i = j;
  }

  return out.toString();
}
