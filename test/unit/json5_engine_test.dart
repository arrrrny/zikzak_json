import 'package:test/test.dart';
import 'package:zikzak_json/src/json5_engine.dart';

void main() {
  group('decodeWithJson5', () {
    test('decodes the whole document to plain Dart types', () {
      final result = decodeWithJson5('{a: 1, b: [2, {c: 3}], d: true}');
      expect(result, {
        'a': 1,
        'b': [
          2,
          {'c': 3},
        ],
        'd': true,
      });
      expect(result, isA<Map<String, dynamic>>());
      expect(result['b'], isA<List<dynamic>>());
      expect(result['b'][1], isA<Map<String, dynamic>>());
    });

    test('characterizes the vendored parser dropping null-valued keys', () {
      // json5_plus omits an object entry whose value is null: `{a: null}`
      // stores no 'a' at all. Pinned here so a vendor upgrade that changes it
      // is a visible decision, and so nobody assumes null round-trips.
      expect(decodeWithJson5('{a: null, b: 1}'), {'b': 1});
    });

    test('handles top-level arrays and scalars', () {
      expect(decodeWithJson5('[1, 2, ]'), [1, 2]);
      expect(decodeWithJson5('42'), 42);
      expect(decodeWithJson5('"x"'), 'x');
    });

    test('keeps numeric object keys as strings', () {
      expect(decodeWithJson5('{102717: "x"}'), {'102717': 'x'});
    });

    test('a null path list returns the whole document', () {
      expect(decodeWithJson5('{a: 1}', extractPaths: null), {'a': 1});
    });

    test('an empty path list returns the whole document', () {
      expect(decodeWithJson5('{a: 1}', extractPaths: []), {'a': 1});
    });

    test('a single path returns the bare value', () {
      expect(decodeWithJson5('{a: {b: 2}}', extractPaths: ['a.b']), 2);
    });

    test('several paths return a map keyed by the original strings', () {
      expect(decodeWithJson5('{a: 1, b: [2]}', extractPaths: ['a', 'b.0']), {
        'a': 1,
        'b.0': 2,
      });
    });

    test('a malformed document throws a FormatException', () {
      expect(() => decodeWithJson5('{a: '), throwsFormatException);
    });
  });
}
