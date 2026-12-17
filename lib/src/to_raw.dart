import 'vendor/json5_plus/json5_plus.dart';

/// Recursively un-wraps `Json5` wrapper objects into pure Dart types.
///
/// `Json5` objects become `Map<String, dynamic>`, lists are mapped
/// element-wise, and every other value passes through untouched.
dynamic toRaw(dynamic obj) {
  if (obj is Json5) {
    return <String, dynamic>{
      for (final entry in obj.entries) entry.key: toRaw(entry.value),
    };
  }
  if (obj is List) {
    return [for (final item in obj) toRaw(item)];
  }
  return obj;
}
