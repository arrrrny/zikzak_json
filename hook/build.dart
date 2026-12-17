import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

// Inlined from the fork's hook/prebuilt.dart: pub.dev only allows the
// hook/build.dart entrypoint in hook/, no helper files beside it.

/// Directory, relative to the package root, that holds the prebuilt native
/// libraries this package ships: one subdirectory per `<os>-<arch>` target.
const String prebuiltRoot = 'prebuilt';

/// The base name of the native library the vendored FFI bindings are resolved
/// from.
const String nativeLibraryName = 'simdjson_shim';

/// The `<os>-<arch>` key a prebuilt library is stored under,
/// e.g. `linux-x64` or `macos-arm64`.
String prebuiltTargetKey(OS os, Architecture architecture) =>
    '${os.name}-${architecture.name}';

/// The file name of the native library for [os],
/// e.g. `libsimdjson_shim.so` on Linux or `simdjson_shim.dll` on Windows.
String prebuiltFileName(OS os) => os.dylibFileName(nativeLibraryName);

/// The prebuilt native library for [os]/[architecture] inside [packageRoot],
/// or null when this package does not ship one for that target.
Uri? prebuiltLibrary(Uri packageRoot, OS os, Architecture architecture) {
  final candidate = packageRoot.resolve(
    '$prebuiltRoot/${prebuiltTargetKey(os, architecture)}/'
    '${prebuiltFileName(os)}',
  );
  return File.fromUri(candidate).existsSync() ? candidate : null;
}

/// The error raised when neither a prebuilt library nor a source compile can
/// provide the native shim for [os]/[architecture].
///
/// It names both facts: which prebuilt was looked for, and why the compile
/// fallback could not stand in for it.
StateError compileFallbackError(
  OS os,
  Architecture architecture,
  Object cause,
) {
  final key = prebuiltTargetKey(os, architecture);
  return StateError(
    'No prebuilt native library for $key '
    '(looked for $prebuiltRoot/$key/${prebuiltFileName(os)}), '
    'and compiling from source failed: $cause',
  );
}

/// Provides the simdjson shim (and the vendored simdjson amalgamation) as a
/// dynamic library: the prebuilt library shipped for the target when there is
/// one, otherwise a compile with the host toolchain.
void main(List<String> args) async {
  await build(args, (input, output) async {
    // A build can ask for other asset types only; the code configuration is
    // absent then and reading it throws, so there is nothing to compile.
    if (!input.config.buildCodeAssets) return;

    final targetOS = input.config.code.targetOS;
    final targetArchitecture = input.config.code.targetArchitecture;

    final prebuilt = prebuiltLibrary(
      input.packageRoot,
      targetOS,
      targetArchitecture,
    );
    if (prebuilt != null) {
      final fileName = prebuiltFileName(targetOS);
      final destination = input.outputDirectory.resolve(fileName);
      await File.fromUri(prebuilt).copy(destination.toFilePath());
      output.dependencies.add(prebuilt);
      output.assets.code.add(
        CodeAsset(
          package: input.packageName,
          name: 'src/vendor/simdjson_dart/src/bindings.dart',
          linkMode: DynamicLoadingBundled(),
          file: destination,
        ),
      );
      stdout.writeln(
        'zikzak_json: using prebuilt simdjson $prebuilt '
        'for ${prebuiltTargetKey(targetOS, targetArchitecture)}',
      );
      return;
    }

    final builder = CBuilder.library(
      name: nativeLibraryName,
      assetName: 'src/vendor/simdjson_dart/src/bindings.dart',
      sources: [
        'src/simdjson_shim.cpp',
        'src/third_party/simdjson/simdjson.cpp',
      ],
      language: Language.cpp,
      // Translated per compiler (-std= vs /std:); raw flags would be
      // silently ignored by MSVC.
      std: 'c++17',
      // simdjson is C++, and on Android the toolchain links the standard
      // library dynamically by default: the shim comes out with a DT_NEEDED
      // on libc++_shared.so, which an app does not ship unless some other
      // native dependency bundles it. The build stays green and the first
      // call into the shim throws `dlopen failed: library "libc++_shared.so"
      // not found` on the device. Linking it statically makes the shim
      // self-contained. Only Android defaults to the shared form, so the
      // other targets are left alone.
      cppLinkStdLib: targetOS == OS.android ? 'c++_static' : null,
    );
    try {
      await builder.run(input: input, output: output);
    } catch (error) {
      throw compileFallbackError(targetOS, targetArchitecture, error);
    }
  });
}
