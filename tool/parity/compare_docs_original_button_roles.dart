#!/usr/bin/env dart

import 'dart:convert';
import 'dart:io';

import 'src/model/docs_original_button_role_capture.dart';
import 'src/report/docs_original_button_roles.dart';
import 'src/source/docs_original_button_role.dart';

/// --cases=<JSON case array> --flutter=<capture array> --web=<capture array>
/// --out=<new JSON path>. Exit0 means diagnostics written, never parity PASS.
void main(List<String> args) {
  try {
    final flags = <String, String>{};
    for (final argument in args) {
      final match = RegExp(
        r'^--(cases|flutter|web|out)=(.+)$',
      ).firstMatch(argument);
      if (match == null || flags.containsKey(match[1])) {
        throw const FormatException('Four unique closed file flags required.');
      }
      flags[match[1]!] = match[2]!;
    }
    if (flags.length != 4) {
      throw const FormatException(
        '--cases, --flutter, --web and --out required.',
      );
    }
    List<Object?> read(String name) {
      final value = jsonDecode(File(flags[name]!).readAsStringSync());
      if (value is! List) throw FormatException('$name must be an array.');
      return value;
    }

    final cases = read(
      'cases',
    ).map(DocsOriginalButtonRoleCase.fromJson).toList();
    List<DocsOriginalButtonRoleCapture> captures(String platform) => [
      for (final value in read(platform))
        (() {
          if (value is! Map)
            throw const FormatException('Capture object required.');
          final roleCase = DocsOriginalButtonRoleCase.fromJson(value['case']);
          return DocsOriginalButtonRoleCapture.fromJson(
            value,
            roleCase: roleCase,
            platform: platform,
          );
        })(),
    ];
    final report = compareDocsOriginalButtonRoles(
      expected: cases,
      flutter: captures('flutter'),
      web: captures('web'),
    );
    final output = File(flags['out']!);
    output.createSync(exclusive: true);
    output.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(report)}\n',
    );
    stdout.writeln(
      'Original Button roles: ${report['sourceRoleCount']}; '
      '${report['fieldStatusCountPerPlatform']} statuses/platform; '
      'pairEligible=false.',
    );
  } on Object catch (error) {
    stderr.writeln('[compare_docs_original_button_roles] $error');
    exitCode = 2;
  }
}
