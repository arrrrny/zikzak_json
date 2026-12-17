import 'dart:convert';
import 'vendor/json5_plus/json5_plus.dart';
import 'engine.dart';
import 'fast_path.dart';
import 'simdjson_engine.dart';
import 'json5_engine.dart';
import 'to_raw.dart' as raw;

class ZikZakJson {
  // ═══════════════════════════════════════════════════════
  // Decode — primary entry point
  // ═══════════════════════════════════════════════════════

  /// Decodes a JSON/JSON5 string into raw Dart types.
  /// Uses simdjson for speed on standard JSON, falls back to
  /// json5_plus for comments, trailing commas, unquoted keys.
  static dynamic decode(String source, {ZikZakJsonOptions? options}) {
    options ??= const ZikZakJsonOptions();
    final stopwatch = Stopwatch()..start();

    dynamic executeSimdjson() {
      try {
        final start = stopwatch.elapsedMicroseconds;
        final res = decodeWithSimdjson(
          source,
          extractPaths: options!.extractPaths,
        );
        if (options.verbose) {
          print(
            '[ZikZakJson] simdjson: ${(stopwatch.elapsedMicroseconds - start) / 1000}ms -> SUCCESS',
          );
        }
        return res;
      } catch (e) {
        if (options!.verbose) {
          print(
            '[ZikZakJson] simdjson: ${stopwatch.elapsedMicroseconds / 1000}ms -> FAIL ($e)',
          );
        }
        rethrow;
      }
    }

    dynamic executeJson5([bool isFallback = false]) {
      final start = stopwatch.elapsedMicroseconds;
      final res = decodeWithJson5(source, extractPaths: options!.extractPaths);
      if (options.verbose) {
        print(
          '[ZikZakJson] json5_plus: ${(stopwatch.elapsedMicroseconds - start) / 1000}ms -> SUCCESS',
        );
      }
      return res;
    }

    if (options.forceEngine == ZikZakJsonEngine.simdjson) {
      return executeSimdjson();
    } else if (options.forceEngine == ZikZakJsonEngine.json5) {
      return executeJson5();
    }

    // Auto mode
    final trimmed = source.trimLeft();
    if (trimmed.isEmpty) return null;

    // Check fast heuristics if the document structure is object/array
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      if (hasJson5Indicators(source) && !options.strict) {
        if (options.verbose) {
          print('[ZikZakJson] fast-path: detected JSON5 -> skipped simdjson');
        }
        return executeJson5();
      }
    }

    // Default to simdjson
    try {
      return executeSimdjson();
    } catch (e) {
      if (options.strict) rethrow;
      return executeJson5(true);
    }
  }

  // ═══════════════════════════════════════════════════════
  // Encode — serialization
  // ═══════════════════════════════════════════════════════

  /// Encodes a Dart object to a JSON string.
  ///
  /// [pretty] switches to two-space indentation.
  static String encode(dynamic obj, {bool pretty = false}) {
    if (!pretty) return jsonEncode(obj);
    return const JsonEncoder.withIndent('  ').convert(obj);
  }

  // ═══════════════════════════════════════════════════════
  // toRaw / extractJson
  // ═══════════════════════════════════════════════════════

  /// Recursively converts Json5 wrapper objects into raw Dart types
  /// (Map, List, primitives). Passthrough for everything else.
  static dynamic toRaw(dynamic obj) => raw.toRaw(obj);

  /// Extracts a JSON-compatible object from any input, best-effort.
  ///
  /// - `Json5` objects are recursively converted to raw maps
  /// - `Map` / `List` are returned as-is
  /// - `String` is decoded as JSON or JSON5; an undecodable string yields
  ///   `null` (extraction never validates)
  /// - everything else passes through
  static Object? extractJson(Object? obj) {
    if (obj is Json5) return toRaw(obj);
    if (obj is Map || obj is List) return obj;
    if (obj is String) {
      try {
        return decode(obj);
      } catch (_) {
        return null;
      }
    }
    return obj;
  }

  // ═══════════════════════════════════════════════════════
  // Typed convenience
  // ═══════════════════════════════════════════════════════

  /// Decodes a document whose top level must be a string.
  static String decodeString(String source) {
    final result = decode(source);
    if (result is! String) throw FormatException('Expected top-level string');
    return result;
  }

  /// Decodes a document whose top level must be an object.
  static Map<String, dynamic> decodeMap(String source) {
    final result = decode(source);
    if (result is! Map) throw FormatException('Expected top-level object');
    return Map<String, dynamic>.from(result);
  }

  /// Decodes a document whose top level must be an array.
  static List<dynamic> decodeList(String source) {
    final result = decode(source);
    if (result is! List) throw FormatException('Expected top-level array');
    return result;
  }

  // ═══════════════════════════════════════════════════════
  // Detection, type checks and safe accessors
  // ═══════════════════════════════════════════════════════

  /// True when the trimmed input starts with `{` or `[`.
  static bool isJson(String source) => _startsStructured(source);

  /// True when the input is valid JSON5 but NOT valid strict JSON.
  static bool isJson5(String source) {
    try {
      decode(
        source,
        options: const ZikZakJsonOptions(
          forceEngine: ZikZakJsonEngine.simdjson,
          strict: true,
        ),
      );
      return false;
    } catch (_) {
      try {
        decode(
          source,
          options: const ZikZakJsonOptions(
            forceEngine: ZikZakJsonEngine.json5,
            strict: true,
          ),
        );
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  /// True for a Map, a List, or a string that looks like JSON.
  static bool jsonLike(Object? value) {
    if (value is Map || value is List) return true;
    if (value is String) return _startsStructured(value);
    return false;
  }

  static bool _startsStructured(String source) {
    final trimmed = source.trimLeft();
    return trimmed.startsWith('{') || trimmed.startsWith('[');
  }

  // Type checks
  static bool isMap(Object? v) => v is Map;
  static bool isList(Object? v) => v is List;
  static bool isString(Object? v) => v is String;
  static bool isNum(Object? v) => v is num;
  static bool isInt(Object? v) => v is int;
  static bool isDouble(Object? v) => v is double;
  static bool isBool(Object? v) => v is bool;
  static bool isNull(Object? v) => v == null;

  // Safe type accessors (return null instead of throwing)
  static Map<String, dynamic>? asMap(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : null;
  static List? asList(Object? v) => v is List ? v : null;
  static String? asString(Object? v) => v is String ? v : null;
  static int? asInt(Object? v) => v is int ? v : null;
  static double? asDouble(Object? v) => v is double ? v : null;
  static bool? asBool(Object? v) => v is bool ? v : null;

  /// Safely reads a nested value from a JSON tree using dot notation.
  /// Returns `null` if any segment is missing or the path doesn't exist.
  ///
  /// Example: `ZikZakJson.get(json, 'itemList.0.product.brand')`.
  static dynamic get(Object? json, String path) {
    if (json == null || path.isEmpty) return null;
    dynamic current = json;
    for (final part in path.split('.')) {
      if (current is Map) {
        current = current[part];
      } else if (current is List) {
        final index = int.tryParse(part);
        if (index == null || index < 0 || index >= current.length) {
          return null;
        }
        current = current[index];
      } else {
        return null;
      }
    }
    return current;
  }
}
