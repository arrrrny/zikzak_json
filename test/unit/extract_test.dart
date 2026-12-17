import 'package:test/test.dart';
import 'package:zikzak_json/src/extract.dart';

void main() {
  group('isPlainPointerPath', () {
    test('empty path is not a pointer', () {
      expect(isPlainPointerPath(''), isFalse);
    });

    test('explicit pointers are plain', () {
      expect(isPlainPointerPath('/'), isTrue);
      expect(isPlainPointerPath('/a/b'), isTrue);
      // The leading slash wins even when the rest holds ambiguous characters.
      expect(isPlainPointerPath('/a?b'), isTrue);
      expect(isPlainPointerPath('/a~1b'), isTrue);
    });

    test('dot notation without structural characters is plain', () {
      expect(isPlainPointerPath('a'), isTrue);
      expect(isPlainPointerPath('a.b.c'), isTrue);
      expect(isPlainPointerPath('items.0.name'), isTrue);
      expect(isPlainPointerPath('a b'), isTrue);
      expect(isPlainPointerPath('a-b'), isTrue);
      expect(isPlainPointerPath('aé'), isTrue);
    });

    test('every ambiguous character sends the path to JSONPath', () {
      const ambiguous = r'''[?*()@'"`,~^$/]''';
      for (final c in ambiguous.split('')) {
        expect(
          isPlainPointerPath('a${c}b'),
          isFalse,
          reason: 'character $c must not take the pointer fast path',
        );
      }
    });
  });

  group('queryJsonPath', () {
    final doc = {
      'a': {'b': 1},
      'items': [
        {'price': 5},
        {'price': 50},
      ],
    };

    test('dot notation is normalized to a JSONPath', () {
      expect(queryJsonPath(doc, 'a.b'), 1);
    });

    test('an explicit JSONPath is used as written', () {
      expect(queryJsonPath(doc, r'$.a.b'), 1);
      expect(queryJsonPath(doc, r'$.a["b"]'), 1);
    });

    test('a filter resolves', () {
      expect(queryJsonPath(doc, r'$.items[?@.price > 10].price'), 50);
    });

    test('several matches return the first', () {
      expect(queryJsonPath(doc, r'$.items[*].price'), 5);
    });

    test('a miss returns null', () {
      expect(queryJsonPath(doc, 'nope.nope'), isNull);
      expect(queryJsonPath(doc, r'$.items[9].price'), isNull);
    });

    test('a malformed expression returns null instead of throwing', () {
      expect(queryJsonPath(doc, r'$.items[?(@.price ===)]'), isNull);
      // SafeEval's nesting limit rejects this rather than overflowing.
      final deep = '\$.items[?(${'(' * 200}@.price${')' * 200})]';
      expect(queryJsonPath(doc, deep), isNull);
    });
  });

  group('queryJsonPaths', () {
    final doc = {
      'a': {'b': 1},
      'items': [
        {'price': 5},
      ],
    };

    test('one path returns the bare value', () {
      expect(queryJsonPaths(doc, ['a.b']), 1);
      expect(queryJsonPaths(doc, ['missing']), isNull);
    });

    test('several paths return a map keyed by the original strings', () {
      expect(queryJsonPaths(doc, ['a.b', 'items.0.price']), {
        'a.b': 1,
        'items.0.price': 5,
      });
      expect(queryJsonPaths(doc, ['missing', 'a.b']), {
        'missing': null,
        'a.b': 1,
      });
    });

    test('an empty list returns an empty map', () {
      expect(queryJsonPaths(doc, []), isEmpty);
    });
  });
}
