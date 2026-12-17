# Contract: native build hook

Entry point: `hook/build.dart` (`main(List<String> args)` through
`package:hooks` `build`).

## Inputs

- `input.config.buildCodeAssets`: when false (a build only wants other asset
  types) the hook returns without doing anything.
- `input.config.code.targetOS`, `targetArchitecture`: the compilation target.
- `input.packageRoot`, `input.packageName`, `input.outputDirectory`.

## Prebuilt selection

```
key  = '<os.name>-<arch.name>'          e.g. macos-arm64
file = <os.dylibFileName('simdjson_shim')>   // libsimdjson_shim.so|dylib, simdjson_shim.dll
path = <packageRoot>/prebuilt/<key>/<file>
```

If `path` exists:

1. Copy it into the output directory.
2. Declare `CodeAsset(package: packageName,
   name: 'src/vendor/simdjson_dart/src/bindings.dart',
   linkMode: DynamicLoadingBundled(), file: destination)`.
3. Add the prebuilt file to `output.dependencies`.
4. Print `zikzak_json: using prebuilt simdjson <path> for <key>`.
5. Return.

Shipped keys: `linux-x64`, `linux-arm64`, `macos-x64`, `macos-arm64`,
`windows-x64`. Their bytes are frozen.

## Compile fallback

When no prebuilt matches, `CBuilder.library` builds `simdjson_shim`:

- asset name: `src/vendor/simdjson_dart/src/bindings.dart`
- sources: `src/simdjson_shim.cpp`, `src/third_party/simdjson/simdjson.cpp`
- language: C++, standard C++17 (translated per compiler)
- `cppLinkStdLib: 'c++_static'` on Android only (avoids a `DT_NEEDED` on
  `libc++_shared.so` the app does not ship); null elsewhere.

If the compile throws, the hook throws `StateError` naming:

1. the target key,
2. the exact prebuilt path that was looked for,
3. the underlying compiler error.

## Native C ABI

The `SJ_EXPORT` symbols in `src/simdjson_shim.cpp` are the contract with
`lib/src/vendor/simdjson_dart/src/bindings.dart`:
`sj_parse`, `sj_parse_ndjson`, `sj_alloc`, `sj_free`, `sj_count_allocations`,
`sj_live_allocations`, `sj_peak_bytes`, `sj_reset_peak_bytes`, `sj_open`,
`sj_open_file`, `sj_at`, `sj_at_many`, `sj_close`. Every binding must resolve.

## Provenance

`vendor/simdjson_dart/UPSTREAM.md` records the upstream repository and the
pinned revision; vendored Dart files must match it byte-for-byte, and the
prebuilt binaries must match upstream's `prebuilt/` artifacts.
