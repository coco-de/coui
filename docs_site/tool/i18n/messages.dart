import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;

/// Work on rendered pages: Markdown extensions, navigation and showcases all
/// contribute prose. Code, examples' inputs and Jaspr hydration data stay intact.
final korean = RegExp('[가-힣ㄱ-ㅎㅏ-ㅣ]');
final whitespace = RegExp(r'\s+');
final slot = RegExp(r'⟦(\d+):[^⟧]*⟧');
const attributesToTranslate = [
  'aria-label',
  'title',
  'alt',
  'placeholder',
  'data-copy-label',
  'data-copied-label',
  'data-failed-label',
  'data-catalog-count',
];

String messageId(String source) => 'm${sha256.convert(utf8.encode(source)).toString().substring(0, 16)}';

Iterable<File> pageFiles(Directory build) => build
    .listSync(recursive: true, followLinks: false)
    .whereType<File>()
    .where((f) => f.path.endsWith('/index.html'))
    .where(
      (f) => !RegExp(r'^/(en|ko|widgetbook|versions|assets|packages)/').hasMatch(f.path.substring(build.path.length)),
    );

Document readPage(File page) => html.parse(page.readAsStringSync());

/// Inline links and code are movable slots. A translator can put them in
/// English reading order without recreating tags, URLs or event attributes.
void visitMessages(Element element, String Function(String) translate, {void Function(Element)? mark}) {
  if (const {'code', 'pre', 'script', 'style', 'svg', 'textarea', 'template', 'noscript'}.contains(element.localName) ||
      element.attributes['translate'] == 'no' ||
      element.attributes.containsKey('contenteditable')) {
    return;
  }
  String text(String value) {
    if (!korean.hasMatch(value)) return value;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return value;
    mark?.call(element);
    return value.replaceRange(
      value.indexOf(trimmed),
      value.indexOf(trimmed) + trimmed.length,
      translate(trimmed.replaceAll(whitespace, ' ')),
    );
  }

  for (final key in attributesToTranslate) {
    final value = element.attributes[key];
    if (value != null) element.attributes[key] = text(value);
  }
  if (element.localName == 'meta' &&
      const {
        'description',
        'og:title',
        'og:description',
        'twitter:title',
        'twitter:description',
      }.contains(element.attributes['name'] ?? element.attributes['property'])) {
    element.attributes['content'] = text(element.attributes['content'] ?? '');
  }
  final children = element.nodes.toList();
  final inline = element.children.toList();
  if (const {'p', 'li', 'td', 'th', 'blockquote'}.contains(element.localName) &&
      inline.isNotEmpty &&
      inline.every(
        (e) => const {'code', 'a', 'em', 'strong', 'b', 'i', 'kbd'}.contains(e.localName) && !e.text.contains('⟧'),
      ) &&
      children.every((n) => n is Text || n is Element) &&
      children.whereType<Text>().any((n) => korean.hasMatch(n.data))) {
    final original = StringBuffer();
    for (final node in children) {
      if (node is Text) original.write(node.data);
      if (node is Element) original.write('⟦${inline.indexOf(node)}:${node.text}⟧');
    }
    final source = original.toString().trim().replaceAll(whitespace, ' ');
    if (mark != null) {
      mark(element);
      element.attributes['data-lang-inline'] = '';
      for (var i = 0; i < inline.length; i++) {
        inline[i].attributes['data-lang-slot'] = '$i';
      }
    }
    final translated = translate(source);
    for (final node in inline) {
      visitMessages(node, translate, mark: mark);
    }
    if (translated == source) return;
    final expected = slot.allMatches(source).map((m) => m[0]!).toList()..sort();
    final matches = slot.allMatches(translated).toList();
    final actual = matches.map((m) => m[0]!).toList()..sort();
    if (expected.join() != actual.join()) throw FormatException('Inline slots changed for ${messageId(source)}');
    element.nodes.clear();
    var end = 0;
    for (final m in matches) {
      element.append(Text(translated.substring(end, m.start)));
      element.append(inline[int.parse(m[1]!)]);
      end = m.end;
    }
    element.append(Text(translated.substring(end)));
    return;
  }
  for (final node in children) {
    if (node is Element) visitMessages(node, translate, mark: mark);
    if (node is Text) node.data = text(node.data);
  }
}
