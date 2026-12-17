import 'vendor/json5_plus/json5_plus.dart';
import 'extract.dart';
import 'to_raw.dart';

/// Decodes [source] with the lenient JSON5 engine.
///
/// The document is parsed and un-wrapped to plain Dart types first. When
/// [extractPaths] is non-empty each path is resolved against that tree: one
/// path yields the bare value, several yield a map keyed by the original path
/// strings. An empty or null list returns the whole document.
dynamic decodeWithJson5(String source, {List<String>? extractPaths}) {
  final raw = toRaw(Json5.parseAny(source));
  if (extractPaths == null || extractPaths.isEmpty) return raw;
  return queryJsonPaths(raw, extractPaths);
}
