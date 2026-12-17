import 'dart:convert';

import 'extract.dart';
import 'vendor/simdjson_dart/simdjson_dart.dart';

/// Decodes [source] with the strict native engine.
///
/// With no [extractPaths] the whole document is materialized. Plain pointer
/// paths (dot notation or RFC 6901) are resolved straight off the native
/// document without materializing the rest; if any path is a JSONPath
/// expression the document is materialized once and every path resolves
/// through JSONPath, so the result matches what the lenient engine produces.
dynamic decodeWithSimdjson(String source, {List<String>? extractPaths}) {
  final bytes = utf8.encode(source);

  if (extractPaths == null || extractPaths.isEmpty) {
    return simdJsonDecodeBytes(bytes);
  }

  if (extractPaths.any((path) => !isPlainPointerPath(path))) {
    return queryJsonPaths(simdJsonDecodeBytes(bytes), extractPaths);
  }

  final document = SimdJsonDocument.parseBytes(bytes);
  try {
    if (extractPaths.length == 1) {
      return document.at(_toPointer(extractPaths.first));
    }
    return {
      for (final path in extractPaths) path: document.at(_toPointer(path)),
    };
  } finally {
    document.close();
  }
}

/// Converts a simple dot-notation path into an RFC 6901 JSON Pointer.
String _toPointer(String path) {
  if (path.startsWith('/')) return path;
  return '/${path.replaceAll('.', '/')}';
}
