import 'package:test/test.dart';
import 'package:zikzak_json/src/simdjson_engine.dart';

void main() {
  group('decodeWithSimdjson', () {
    test('decodes the whole document when no paths are given', () {
      final result = decodeWithSimdjson('{"a":1,"b":[true,null,"x"],"c":1.5}');
      expect(result, {
        'a': 1,
        'b': [true, null, 'x'],
        'c': 1.5,
      });
    });

    test('an empty path list decodes the whole document', () {
      expect(decodeWithSimdjson('{"a":1}', extractPaths: []), {'a': 1});
    });

    test('one dot-notation path returns the bare value', () {
      expect(decodeWithSimdjson('{"a":{"b":2}}', extractPaths: ['a.b']), 2);
    });

    test('one explicit pointer returns the bare value', () {
      expect(decodeWithSimdjson('{"a":{"b":2}}', extractPaths: ['/a/b']), 2);
    });

    test(
      'several pointer paths return a map keyed by the original strings',
      () {
        expect(
          decodeWithSimdjson(
            '{"a":{"b":2,"c":3}}',
            extractPaths: ['a.b', '/a/c'],
          ),
          {'a.b': 2, '/a/c': 3},
        );
      },
    );

    test('a JSONPath path materializes the document and resolves', () {
      const doc =
          '{"items":[{"name":"alpha","price":5},'
          '{"name":"beta","price":50}]}';
      expect(
        decodeWithSimdjson(doc, extractPaths: [r'$.items[?@.price > 10].name']),
        'beta',
      );
    });

    test('mixed pointer and JSONPath paths resolve together', () {
      const doc = '{"meta":{"total":2},"items":[{"price":5},{"price":50}]}';
      expect(
        decodeWithSimdjson(
          doc,
          extractPaths: ['meta.total', r'$.items[?@.price > 10].price'],
        ),
        {'meta.total': 2, r'$.items[?@.price > 10].price': 50},
      );
    });

    test('a missing pointer yields null', () {
      expect(decodeWithSimdjson('{"a":1}', extractPaths: ['nope']), isNull);
    });

    test('a malformed pointer yields null', () {
      // '~2' is not a valid pointer escape; this path takes the fast path.
      expect(decodeWithSimdjson('{"a":1}', extractPaths: ['/a~2b']), isNull);
    });

    test('a malformed pointer does not sink its valid siblings', () {
      expect(
        decodeWithSimdjson('{"a":1,"b":2}', extractPaths: ['/a', '/b~9']),
        {'/a': 1, '/b~9': null},
      );
    });

    test('invalid JSON propagates FormatException', () {
      expect(() => decodeWithSimdjson('{'), throwsFormatException);
    });
  });
}
