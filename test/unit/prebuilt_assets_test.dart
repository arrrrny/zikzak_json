import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('every shipped target carries its native library', () {
    const expected = {
      'linux-x64': 'libsimdjson_shim.so',
      'linux-arm64': 'libsimdjson_shim.so',
      'macos-x64': 'libsimdjson_shim.dylib',
      'macos-arm64': 'libsimdjson_shim.dylib',
      'windows-x64': 'simdjson_shim.dll',
    };
    for (final entry in expected.entries) {
      final file = File('prebuilt/${entry.key}/${entry.value}');
      expect(file.existsSync(), isTrue, reason: 'missing ${file.path}');
      expect(file.lengthSync(), greaterThan(0), reason: 'empty ${file.path}');
    }
  });
}
