// Shared original Lucide bytes for Native and Web capture tooling.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// Version-pinned original collection; provenance is in vendor/iconify/README.
const String kVendoredLucideCollectionRelativePath =
    'tool/parity/vendor/iconify/lucide-1.2.121.json';

/// SHA256 of that exact original vendored collection, before JSON decoding.
const String kVendoredLucideCollectionSha256 =
    '428633667745fc16b264451b5d9bab478e7a648720a7d40c01e756b21346fe97';

/// Reads the original collection without a text/JSON round trip.
Uint8List loadVendoredLucideCollectionBytes({String? repoRoot}) {
  final root = repoRoot ?? Directory.current.path;
  final file = File(p.join(root, kVendoredLucideCollectionRelativePath));
  if (!file.existsSync()) {
    throw StateError(
      '벤더 파일을 찾지 못함: ${file.path}\n저장소 루트에서 실행 중인지 확인하라.',
    );
  }
  return file.readAsBytesSync();
}

/// Reads the original JSON text for Web's existing addCollection call.
String loadVendoredLucideCollectionJson({String? repoRoot}) => utf8.decode(
  loadVendoredLucideCollectionBytes(repoRoot: repoRoot),
);
