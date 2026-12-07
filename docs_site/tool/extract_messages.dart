import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'i18n/messages.dart';

void main() {
  final messages = SplayTreeMap<String, String>();
  final files = pageFiles(Directory('build/jaspr')).toList();
  if (files.isEmpty) throw StateError('Run jaspr build in docs_site first.');
  for (final file in files) {
    visitMessages(readPage(file).documentElement!, (text) {
      messages[messageId(text)] = text;
      return text;
    });
  }
  File(
    'i18n/docs_ko.i18n.json',
  ).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert({'messages(map)': messages})}\n');
  print('${messages.length} Korean messages from ${files.length} pages.');
}
