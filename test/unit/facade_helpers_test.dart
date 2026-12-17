import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';
import 'package:zikzak_json/zikzak_json.dart';

void main() {
  group('encode', () {
    test('compact by default', () {
      expect(
        ZikZakJson.encode({
          'a': 1,
          'b': [true, null],
        }),
        '{"a":1,"b":[true,null]}',
      );
    });

    test('pretty with two-space indentation', () {
      expect(ZikZakJson.encode({'a': 1}, pretty: true), '{\n  "a": 1\n}');
    });
  });

  group('toRaw', () {
    test('delegates to the raw converter', () {
      expect(ZikZakJson.toRaw(Json5.parseAny('{a: [1, {b: 2}]}')), {
        'a': [
          1,
          {'b': 2},
        ],
      });
    });
  });

  group('extractJson', () {
    test('converts a Json5 object', () {
      final result = ZikZakJson.extractJson(Json5.parseAny('{a: 1}'));
      expect(result, {'a': 1});
      expect(result, isNot(isA<Json5>()));
    });

    test('passes maps and lists through as the same instance', () {
      final map = {'a': 1};
      final list = [1, 2];
      expect(identical(ZikZakJson.extractJson(map), map), isTrue);
      expect(identical(ZikZakJson.extractJson(list), list), isTrue);
    });

    test('decodes a JSON string', () {
      expect(ZikZakJson.extractJson('{"a": 1}'), {'a': 1});
      expect(ZikZakJson.extractJson('[1, 2]'), [1, 2]);
    });

    test('an undecodable string yields null, never throws', () {
      expect(ZikZakJson.extractJson('not json at all'), isNull);
      expect(ZikZakJson.extractJson('Eg0I0bZlGQAAAAAAABBA'), isNull);
    });

    test('everything else passes through', () {
      expect(ZikZakJson.extractJson(42), 42);
      expect(ZikZakJson.extractJson('"a quoted string"'), 'a quoted string');
      expect(ZikZakJson.extractJson(null), isNull);
    });
  });

  group('typed decoders', () {
    test('decodeString', () {
      expect(ZikZakJson.decodeString('"hello"'), 'hello');
      expect(
        () => ZikZakJson.decodeString('[1]'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Expected top-level string',
          ),
        ),
      );
    });

    test('decodeMap', () {
      expect(ZikZakJson.decodeMap('{"a": 1}'), {'a': 1});
      expect(
        () => ZikZakJson.decodeMap('[1]'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Expected top-level object',
          ),
        ),
      );
    });

    test('decodeList', () {
      expect(ZikZakJson.decodeList('[1, 2]'), [1, 2]);
      expect(
        () => ZikZakJson.decodeList('{"a": 1}'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Expected top-level array',
          ),
        ),
      );
    });
  });

  group('detection helpers', () {
    test('isJson checks only the leading brace or bracket', () {
      expect(ZikZakJson.isJson('  {  }'), isTrue);
      expect(ZikZakJson.isJson('  [  }'), isTrue);
      expect(ZikZakJson.isJson('hello'), isFalse);
      expect(ZikZakJson.isJson(''), isFalse);
    });

    test('isJson5 is true only for JSON5 that is not strict JSON', () {
      expect(ZikZakJson.isJson5('{a: 1}'), isTrue);
      expect(ZikZakJson.isJson5('{"a": 1}'), isFalse);
      expect(ZikZakJson.isJson5('completely invalid []}'), isFalse);
    });

    test('jsonLike accepts collections and JSON-looking strings', () {
      expect(ZikZakJson.jsonLike({'a': 1}), isTrue);
      expect(ZikZakJson.jsonLike([1]), isTrue);
      expect(ZikZakJson.jsonLike('{"a"'), isTrue);
      expect(ZikZakJson.jsonLike('[1'), isTrue);
      expect(ZikZakJson.jsonLike('x'), isFalse);
      expect(ZikZakJson.jsonLike(1), isFalse);
      expect(ZikZakJson.jsonLike(null), isFalse);
    });
  });

  group('type checks', () {
    test('each check accepts its type and rejects another', () {
      expect(ZikZakJson.isMap({'a': 1}), isTrue);
      expect(ZikZakJson.isMap([]), isFalse);
      expect(ZikZakJson.isList([1]), isTrue);
      expect(ZikZakJson.isList({}), isFalse);
      expect(ZikZakJson.isString('x'), isTrue);
      expect(ZikZakJson.isString(1), isFalse);
      expect(ZikZakJson.isNum(1), isTrue);
      expect(ZikZakJson.isNum(1.5), isTrue);
      expect(ZikZakJson.isNum('1'), isFalse);
      expect(ZikZakJson.isInt(1), isTrue);
      expect(ZikZakJson.isInt(1.0), isFalse);
      expect(ZikZakJson.isDouble(1.0), isTrue);
      expect(ZikZakJson.isDouble(1), isFalse);
      expect(ZikZakJson.isBool(true), isTrue);
      expect(ZikZakJson.isBool(1), isFalse);
      expect(ZikZakJson.isNull(null), isTrue);
      expect(ZikZakJson.isNull(0), isFalse);
    });
  });

  group('safe accessors', () {
    test('asMap copies into a string-keyed map', () {
      expect(ZikZakJson.asMap({'a': 1}), {'a': 1});
      expect(ZikZakJson.asMap([1]), isNull);
      expect(ZikZakJson.asMap(null), isNull);
    });

    test('asList, asString and asBool return the value or null', () {
      final list = [1];
      expect(identical(ZikZakJson.asList(list), list), isTrue);
      expect(ZikZakJson.asList('x'), isNull);
      expect(ZikZakJson.asString('x'), 'x');
      expect(ZikZakJson.asString(1), isNull);
      expect(ZikZakJson.asBool(false), isFalse);
      expect(ZikZakJson.asBool('false'), isNull);
    });

    test('asInt accepts int only; asDouble accepts double only', () {
      expect(ZikZakJson.asInt(1), 1);
      expect(ZikZakJson.asInt(1.0), isNull);
      expect(ZikZakJson.asInt('1'), isNull);
      expect(ZikZakJson.asDouble(1.5), 1.5);
      expect(ZikZakJson.asDouble(1), isNull);
      expect(ZikZakJson.asDouble('1.5'), isNull);
    });
  });

  group('get', () {
    final doc = {
      'a': {
        'b': [10, 20],
      },
      'items': [
        {'name': 'first'},
      ],
      'scalar': 1,
    };

    test('walks maps and list indices', () {
      expect(ZikZakJson.get(doc, 'a.b.1'), 20);
      expect(ZikZakJson.get(doc, 'items.0.name'), 'first');
      expect(ZikZakJson.get(doc, 'scalar'), 1);
    });

    test('missing keys yield null', () {
      expect(ZikZakJson.get(doc, 'a.missing'), isNull);
      expect(ZikZakJson.get(doc, 'nope.nope'), isNull);
    });

    test('negative, out-of-range and non-numeric indices yield null', () {
      expect(ZikZakJson.get(doc, 'a.b.-1'), isNull);
      expect(ZikZakJson.get(doc, 'a.b.9'), isNull);
      expect(ZikZakJson.get(doc, 'a.b.x'), isNull);
    });

    test('empty path and null document yield null', () {
      expect(ZikZakJson.get(doc, ''), isNull);
      expect(ZikZakJson.get(null, 'a'), isNull);
      // An empty path is rejected before segment lookup, even when the map
      // has an empty key.
      expect(ZikZakJson.get({'': 5}, ''), isNull);
    });

    test('an index equal to the list length yields null', () {
      // Guards the >= bound: a > mutant would read past the end.
      expect(ZikZakJson.get(doc, 'a.b.2'), isNull);
    });

    test('a scalar mid-path yields null', () {
      expect(ZikZakJson.get(doc, 'scalar.deeper'), isNull);
    });
  });
}
