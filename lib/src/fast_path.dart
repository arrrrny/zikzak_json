/// How many UTF-16 code units of the source the heuristic scans.
///
/// Large valid payloads should not pay for a full-string scan, and JSON5
/// indicators in the head of a document are what predict a native-engine
/// failure. The window is measured on the raw source, leading whitespace
/// included.
const int _scanLength = 4096;

final RegExp _trailingCommaInObject = RegExp(r',\s*\}');
final RegExp _trailingCommaInArray = RegExp(r',\s*\]');
final RegExp _unquotedKey = RegExp(r'[{,]\s*[a-zA-Z_$][a-zA-Z0-9_$]*\s*:');
final RegExp _numericKey = RegExp(r'[{,]\s*\d+\s*:');

/// Fast heuristic to determine if the string contains obvious JSON5 elements.
///
/// True when the first [_scanLength] code units contain a comment, a single
/// quote, a trailing comma, an unquoted key or a numeric key. A false result
/// only means "try the strict engine first", never "this is valid JSON".
bool hasJson5Indicators(String source) {
  if (source.trimLeft().isEmpty) return false;

  final chunk = source.length > _scanLength
      ? source.substring(0, _scanLength)
      : source;

  if (chunk.contains('//') || chunk.contains('/*')) return true;
  if (chunk.contains("'")) return true;
  if (_trailingCommaInObject.hasMatch(chunk)) return true;
  if (_trailingCommaInArray.hasMatch(chunk)) return true;
  if (_unquotedKey.hasMatch(chunk)) return true;
  if (_numericKey.hasMatch(chunk)) return true;

  return false;
}
