# simdjson_dart provenance

- **Upstream**: https://github.com/arrrrny/simdjson_dart
- **Pinned revision**: `5449ca23f56333e6db5685a0fbbad863e3a57afd`
  (master, 2026-12-17, "Merge pull request #1 from arrrrny/feat/prebuilt-binaries")
- **License**: MIT (Dart package, see `lib/src/vendor/simdjson_dart/LICENSE`);
  the simdjson amalgamation carries its own Apache-2.0 license at
  `src/third_party/simdjson/LICENSE`.

## File map (upstream → here)

| Upstream | Here | State |
|----------|------|-------|
| `lib/simdjson_dart.dart`, `lib/src/*.dart` | `lib/src/vendor/simdjson_dart/` | byte-identical (plus the local `LICENSE`) |
| `src/simdjson_shim.cpp` | `src/simdjson_shim.cpp` | byte-identical |
| `src/third_party/simdjson/` | `src/third_party/simdjson/` | byte-identical |
| `hook/build.dart` + `hook/prebuilt.dart` | `hook/build.dart` | behavior-identical; `prebuilt.dart` is inlined because pub.dev only allows the `build.dart` entrypoint in `hook/` |
| `prebuilt/<os>-<arch>/` | `prebuilt/<os>-<arch>/` | byte-identical, frozen |
| `test/*.dart` | `test/vendor/simdjson_dart/` | imported; package imports, probe paths and the hook import adapted |
| `example/*.dart`, `bench/*.dart` | `example/simdjson_dart/`, `bench/simdjson_dart/` | imported |

## Verification

```bash
git clone https://github.com/arrrrny/simdjson_dart /tmp/simdjson_dart
git -C /tmp/simdjson_dart checkout 5449ca23f56333e6db5685a0fbbad863e3a57afd
diff -r /tmp/simdjson_dart/lib lib/src/vendor/simdjson_dart   # LICENSE is local-only
diff -r /tmp/simdjson_dart/src src
for f in $(cd /tmp/simdjson_dart/prebuilt && find . -type f); do
  cmp "/tmp/simdjson_dart/prebuilt/$f" "prebuilt/$f"
done
```

The prebuilt binaries are frozen: `git diff --exit-code -- prebuilt/` must stay
clean.
