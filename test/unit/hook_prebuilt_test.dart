import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:test/test.dart';

import '../../hook/build.dart';

void main() {
  group('prebuilt helpers', () {
    test('target key spells <os>-<arch>', () {
      expect(prebuiltTargetKey(OS.linux, Architecture.x64), 'linux-x64');
      expect(prebuiltTargetKey(OS.linux, Architecture.arm64), 'linux-arm64');
      expect(prebuiltTargetKey(OS.macOS, Architecture.x64), 'macos-x64');
      expect(prebuiltTargetKey(OS.macOS, Architecture.arm64), 'macos-arm64');
      expect(prebuiltTargetKey(OS.windows, Architecture.x64), 'windows-x64');
    });

    test('file name follows the platform', () {
      expect(prebuiltFileName(OS.linux), 'libsimdjson_shim.so');
      expect(prebuiltFileName(OS.macOS), 'libsimdjson_shim.dylib');
      expect(prebuiltFileName(OS.windows), 'simdjson_shim.dll');
    });

    test('lookup finds a shipped library and misses an absent target', () {
      final root = Uri.directory('${Directory.current.path}/');
      expect(prebuiltLibrary(root, OS.macOS, Architecture.x64), isNotNull);
      expect(prebuiltLibrary(root, OS.windows, Architecture.arm64), isNull);
    });
  });

  group('compile fallback error', () {
    test('names the target, the looked-for path and the cause', () {
      final error = compileFallbackError(
        OS.macOS,
        Architecture.x64,
        'clang: error',
      );
      expect(error, isA<StateError>());
      expect(error.message, contains('macos-x64'));
      expect(
        error.message,
        contains('prebuilt/macos-x64/libsimdjson_shim.dylib'),
      );
      expect(error.message, contains('clang: error'));
    });
  });
}
