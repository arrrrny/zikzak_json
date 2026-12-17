import 'package:test/test.dart';
import 'package:zikzak_json/zikzak_json.dart';

/// Inputs that must never hang the parser. Each may decode to a value or
/// throw, but the throw must be a typed exception (`FormatException`) and the
/// call must finish inside the per-test timeout.
final Map<String, String> hostileInputs = {
  'empty': '',
  'whitespace': ' \n\t ',
  'truncated object': '{',
  'truncated array': '[1,',
  'unclosed string': '{"a": "x}',
  'bad escape': r'{"a": "\q"}',
  'lone surrogate': r'{"a": "\ud800"}',
  'NaN': '{"a": NaN}',
  'Infinity': '{"a": Infinity}',
  'trailing comma': '{"a": 1,}',
  'single quotes': "{'a': 1}",
  'unquoted key': '{a: 1}',
  'numeric key': '{1: 2}',
  'comments': '{/* c */ a: 1 // x\n}',
  'lone slash value': '{re: /}',
  'division': '{a: 1 / 2}',
  'regex-shaped value': '{re: /abc/}',
  'deep nesting': '${'[' * 1100}${']' * 1100}',
  'huge exponent': '{"a": 1e999}',
  'uint64 overflow': '{"a": 18446744073709551616}',
  'leading zeros': '01',
  'plus number': '+1',
  'duplicate keys': '{"a": 1, "a": 2}',
  'unicode key': '{"jé": 1}',
  'empty key': '{"": 1}',
  'byte order mark': '\uFEFF{"a": 1}',
  'control char in string': '{"a": "x\u0001y"}',
  'bare token': 'Eg0I0bZlGQAAAAAAABBA',
  'NUL in string': '{"a": "\u0000"}',
  'trailing backslash': '{"a": "\\',
  'unterminated block comment': '{/*',
};

void main() {
  for (final entry in hostileInputs.entries) {
    test('${entry.key} yields a value or a typed exception', () {
      Object? value;
      Object? error;
      try {
        value = ZikZakJson.decode(entry.value);
      } catch (e) {
        error = e;
      }
      if (error == null) {
        expect(value, anything, reason: 'decoded without an error');
      } else {
        expect(
          error,
          isA<FormatException>(),
          reason: 'unexpected ${error.runtimeType}: $error',
        );
      }
    }, timeout: const Timeout(Duration(seconds: 10)));
  }
}
