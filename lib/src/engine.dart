/// Which parser backs `ZikZakJson.decode`.
enum ZikZakJsonEngine {
  /// Try the strict native engine first, then fall back to the lenient
  /// pure-Dart engine. This is the default.
  auto,

  /// Force the strict native engine (simdjson). Failures propagate.
  simdjson,

  /// Force the lenient pure-Dart engine (JSON5). Failures propagate.
  json5,
}

/// Tuning knobs for `ZikZakJson.decode`.
///
/// Immutable: construct a new instance per call. All fields are optional and
/// default to the documented "just parse it" behavior.
class ZikZakJsonOptions {
  /// Which engine to run. Defaults to [ZikZakJsonEngine.auto].
  final ZikZakJsonEngine forceEngine;

  /// If true, never fall back to the lenient engine: the first failure is
  /// rethrown. Defaults to false.
  final bool strict;

  /// If true, log the chosen engine, its timing and its outcome. Logging
  /// never changes the result. Defaults to false.
  final bool verbose;

  /// Paths to resolve instead of returning the whole document.
  ///
  /// Each entry is plain dot notation (`itemList.0.brand`), an explicit
  /// RFC 6901 pointer (`/itemList/0/brand`), or a full JSONPath expression
  /// (`$.itemList[?@.price > 10].brand`). One path resolves to the bare
  /// value; several resolve to a map keyed by the original strings. Misses
  /// and malformed paths yield null.
  ///
  /// Defaults to null: the whole document is returned.
  final List<String>? extractPaths;

  /// Creates an options object; every field defaults to the documented
  /// behavior.
  const ZikZakJsonOptions({
    this.forceEngine = ZikZakJsonEngine.auto,
    this.strict = false,
    this.verbose = false,
    this.extractPaths,
  });
}
