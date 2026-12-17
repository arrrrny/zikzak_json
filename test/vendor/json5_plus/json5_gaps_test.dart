import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';
import 'package:zikzak_json/src/vendor/json5_plus/src/json5_comment_registry.dart';

class _FakeEnum {
  @override
  String toString() => '_FakeEnum.x';
}

Json5 _doc() => Json5()
  ..set('bool', true)
  ..set('int', 3)
  ..set('double', 1.5)
  ..set('string', 'abc')
  ..set('map', {'k': 1})
  ..set('intList', [1, 2])
  ..set('boolList', [true, 'yes', 0, null])
  ..set('dtList', [1000, '2026-01-02'])
  ..set('doubleList', [1, '2.5'])
  ..set('stringList', [1, null, 'x'])
  ..set('jsonList', [Json5.emptyJson, 1])
  ..set('dynamicList', [1, 'a'])
  ..set('intSet', {1, 2});

void main() {
  test('empty collections are exposed', () {
    expect(Json5.emptyBoolList, isEmpty);
    expect(Json5.emptyBoolSet, isEmpty);
    expect(Json5.emptyDateTimeList, isEmpty);
    expect(Json5.emptyDateTimeSet, isEmpty);
    expect(Json5.emptyDoubleList, isEmpty);
    expect(Json5.emptyDoubleSet, isEmpty);
    expect(Json5.emptyDynamicList, isEmpty);
    expect(Json5.emptyDynamicSet, isEmpty);
    expect(Json5.emptyIntList, isEmpty);
    expect(Json5.emptyIntSet, isEmpty);
    expect(Json5.emptyJson, isEmpty);
    expect(Json5.emptyJsonList, isEmpty);
    expect(Json5.emptyJsonSet, isEmpty);
    expect(Json5.emptyStringList, isEmpty);
    expect(Json5.emptyStringSet, isEmpty);
  });

  group('key matching', () {
    test('keys match case-insensitively by default', () {
      final j = Json5()..set('AbC', 1);
      expect(j['abc'], 1);
      expect(j['ABC'], 1);
      expect(j['ab'], isNull); // length mismatch
      expect(j['abd'], isNull); // same length, different code unit
    });

    test('non-ASCII keys fall back to toLowerCase', () {
      final j = Json5()..set('é', 2);
      expect(j['É'], 2);
    });

    test(
      'sortedKeys orders case-insensitively and collapses case variants',
      () {
        final j = Json5(sortedKeys: true)
          ..set('b', 1)
          ..set('A', 2)
          ..set('a', 3);
        expect(j.keys.toList(), ['A', 'b']);
        expect(j['A'], 3); // 'a' landed on the 'A' slot
      },
    );

    test('sortedKeys + caseSensitiveKeys uses plain ordering', () {
      final j = Json5(sortedKeys: true, caseSensitiveKeys: true)
        ..set('b', 1)
        ..set('a', 2)
        ..set('A', 3);
      expect(j.keys.toList(), ['A', 'a', 'b']);
    });
  });

  group('typed collection accessors', () {
    late Json5 doc;
    setUp(() => doc = _doc());

    test('asBoolList / asBoolSet', () {
      expect(doc.asBoolList('boolList'), [true, true, false]);
      expect(doc.asBoolSet('boolList'), {true, false});
    });

    test('asDateTimeList / asDateTimeSet', () {
      expect(doc.asDateTimeList('dtList'), [
        DateTime.fromMillisecondsSinceEpoch(1000),
        DateTime(2026, 1, 2),
      ]);
      expect(doc.asDateTimeSet('dtList'), hasLength(2));
    });

    test('asDoubleList / asDoubleSet', () {
      expect(doc.asDoubleList('doubleList'), [1.0, 2.5]);
      expect(doc.asDoubleSet('doubleList'), {1.0, 2.5});
    });

    test('asIntList / asIntSet', () {
      expect(doc.asIntList('intList'), [1, 2]);
      expect(doc.asIntSet('intSet'), {1, 2});
    });

    test('asStringList / asStringSet', () {
      expect(doc.asStringList('stringList'), ['1', 'x']);
      expect(doc.asStringSet('stringList'), {'1', 'x'});
    });

    test('asJsonList / asJsonSet / asJson', () {
      expect(doc.asJsonList('jsonList'), [Json5.emptyJson]);
      expect(doc.asJsonSet('jsonList'), {Json5.emptyJson});
      expect(doc.asJson('map'), isA<Json5>());
      expect(doc.asJson('missing'), same(Json5.emptyJson));
      expect(doc.asJsonOrNull('map'), isA<Json5>());
      expect(doc.asJsonOrNull('missing'), isNull);
    });

    test('asDynamicList converts a non-list iterable', () {
      final j = Json5()..set('s', {1, 2});
      expect(j.asDynamicList('s'), [1, 2]);
    });

    test('asIntList stringifies non-numeric string elements', () {
      final j = Json5()..set('mixed', [1, 'x']);
      expect(j.asIntList('mixed'), [1, 0]);
    });

    test('asJsonList keeps only Json5 elements', () {
      final j = Json5()..set('items', [Json5.emptyJson, 1]);
      expect(j.asJsonList('items'), [Json5.emptyJson]);
    });

    test('asDynamicList / asDynamicSet', () {
      expect(doc.asDynamicList('dynamicList'), [1, 'a']);
      expect(doc.asDynamicSet('dynamicList'), {1, 'a'});
    });

    test('OrNull variants distinguish missing from present', () {
      expect(doc.asBoolListOrNull('boolList'), isNotNull);
      expect(doc.asBoolListOrNull('missing'), isNull);
      expect(doc.asBoolSetOrNull('boolList'), isNotNull);
      expect(doc.asBoolSetOrNull('missing'), isNull);
      expect(doc.asDateTimeListOrNull('dtList'), isNotNull);
      expect(doc.asDateTimeListOrNull('missing'), isNull);
      expect(doc.asDateTimeSetOrNull('dtList'), isNotNull);
      expect(doc.asDateTimeSetOrNull('missing'), isNull);
      expect(doc.asDoubleListOrNull('doubleList'), isNotNull);
      expect(doc.asDoubleListOrNull('missing'), isNull);
      expect(doc.asDoubleSetOrNull('doubleList'), isNotNull);
      expect(doc.asDoubleSetOrNull('missing'), isNull);
      expect(doc.asIntListOrNull('intList'), isNotNull);
      expect(doc.asIntListOrNull('missing'), isNull);
      expect(doc.asIntSetOrNull('intSet'), isNotNull);
      expect(doc.asIntSetOrNull('missing'), isNull);
      expect(doc.asStringListOrNull('stringList'), isNotNull);
      expect(doc.asStringListOrNull('missing'), isNull);
      expect(doc.asStringSetOrNull('stringList'), isNotNull);
      expect(doc.asStringSetOrNull('missing'), isNull);
      expect(doc.asJsonListOrNull('jsonList'), isNotNull);
      expect(doc.asJsonListOrNull('missing'), isNull);
      expect(doc.asJsonSetOrNull('jsonList'), isNotNull);
      expect(doc.asJsonSetOrNull('missing'), isNull);
      expect(doc.asDynamicListOrNull('dynamicList'), isNotNull);
      expect(doc.asDynamicListOrNull('missing'), isNull);
      expect(doc.asDynamicSetOrNull('dynamicList'), isNotNull);
      expect(doc.asDynamicSetOrNull('missing'), isNull);
    });
  });

  group('read-only accessors', () {
    test('a read-only document returns the shared empty collections', () {
      final ro = Json5.emptyJson;
      expect(ro.asIntList('missing'), same(Json5.emptyIntList));
      expect(ro.asIntSet('missing'), same(Json5.emptyIntSet));
    });
  });

  group('ephemeral keys', () {
    test('a missing accessor creates an ephemeral key hidden from views', () {
      final j = Json5();
      expect(j.asIntList('ghost'), isEmpty);
      expect(j.keys, isNot(contains('ghost')));
      expect(j.entries, isEmpty);
      expect(j.isEmpty, isTrue);
      j.set('real', 1);
      expect(j.isEmpty, isFalse);
      expect(j.toMap(), {'real': 1});
    });

    test('an ephemeral key with content becomes visible', () {
      final j = Json5();
      final list = j.asIntList('later');
      list.add(7);
      expect(j.keys, contains('later'));
      expect(j.isEmpty, isFalse);
    });
  });

  group('set and addAll', () {
    test('set converts DateTime and Map, null removes', () {
      final j = Json5()
        ..set('d', DateTime.utc(2026, 1, 2))
        ..set('m', {'a': 1})
        ..set('x', 1)
        ..set('x', null);
      expect(j['d'], '2026-01-02T00:00:00Z');
      expect(j['m'], isA<Json5>());
      expect(j.containsKey('x'), isFalse);
    });

    test('operator []= delegates to set', () {
      final j = Json5()..['a'] = 1;
      expect(j['a'], 1);
    });

    test('addAll ignores null and empty maps and converts nested values', () {
      final j = Json5()
        ..addAll(null)
        ..addAll({});
      j.addAll({
        'm': {'a': 1},
        'l': [
          {'b': 2},
          [3],
        ],
        's': {
          {'c': 4},
          [5],
        },
      });
      expect(j['m'], isA<Json5>());
      expect(j['l'][0], isA<Json5>());
      expect(j['s'], isA<Set>());
      expect((j['s'] as Set).whereType<Json5>(), isNotEmpty);
    });

    test('clear empties the object', () {
      final j = Json5()..set('a', 1);
      j.clear();
      expect(j.isEmpty, isTrue);
    });
  });

  group('copying', () {
    test('fromJson5 deep-copies maps, lists and sets', () {
      final source = Json5()
        ..set('m', {'a': 1})
        ..set('l', [Json5.fromString('{b: 2}'), 3])
        ..set('s', {1, 2});
      final copy = Json5.fromJson5(source);
      expect(copy['m'], isA<Json5>());
      expect(copy['l'][0], isA<Json5>());
      expect(copy['s'], {1, 2});
    });

    test('setFromMap converts entries', () {
      final j = Json5()
        ..setFromMap({
          'a': 1,
          'b': {'c': 2},
        });
      expect(j['a'], 1);
      expect(j['b'], isA<Json5>());
    });

    test('setFromKeyAndValueLists validates lengths and tolerates null', () {
      final j = Json5()..setFromKeyAndValueLists(['a', 'b'], [1, 2]);
      expect(j['a'], 1);
      expect(j['b'], 2);
      j.setFromKeyAndValueLists(null, null);
      expect(() => j.setFromKeyAndValueLists(['a'], []), throwsException);
    });

    test('setFromKeyToIndexAndValueList maps indexes', () {
      final j = Json5()
        ..setFromKeyToIndexAndValueList({'a': 0, 'b': 2}, [10, 20, 30]);
      expect(j['a'], 10);
      expect(j['b'], 30);
      j.setFromKeyToIndexAndValueList(null, null);
    });
  });

  group('conditional setters', () {
    test('setIfChanged writes only when the value changed', () {
      final j = Json5()..set('a', 1);
      final old = Json5()..set('a', 1);
      j.setIfChanged('a', old, 1);
      expect(j['a'], 1);
      j.setIfChanged('a', old, 2);
      expect(j['a'], 2);
    });

    test('setIfNewValueIsNotEmpty skips null and empty values', () {
      final j = Json5()
        ..setIfNewValueIsNotEmpty('a', null)
        ..setIfNewValueIsNotEmpty('b', '')
        ..setIfNewValueIsNotEmpty('c', [])
        ..setIfNewValueIsNotEmpty('d', {})
        ..setIfNewValueIsNotEmpty('e', Json5());
      expect(j.isEmpty, isTrue);
      j
        ..setIfNewValueIsNotEmpty('f', 'x')
        ..setIfNewValueIsNotEmpty('g', [1])
        ..setIfNewValueIsNotEmpty('h', {'k': 1})
        ..setIfNewValueIsNotEmpty('i', Json5.fromString('{a: 1}'));
      expect(j.keys, containsAll(['f', 'g', 'h', 'i']));
    });

    test('setIfNotEqual compares scalars, maps, iterables and Json5', () {
      final j = Json5();
      j.setIfNotEqual('a', newValue: 1, oldValue: 1);
      expect(j.containsKey('a'), isFalse);
      j.setIfNotEqual('a', newValue: 2, oldValue: 1);
      expect(j['a'], 2);

      // Identical instance.
      final same = Object();
      j.setIfNotEqual('ident', newValue: same, oldValue: same);
      expect(j.containsKey('ident'), isFalse);

      // Maps.
      j.setIfNotEqual('b', newValue: {'x': 1}, oldValue: {'x': 1});
      expect(j.containsKey('b'), isFalse);
      j.setIfNotEqual('c', newValue: {'x': 1}, oldValue: {'x': 2});
      expect(j['c'], isA<Json5>());

      // Iterables.
      j.setIfNotEqual('d', newValue: [1, 2], oldValue: [1, 2]);
      expect(j.containsKey('d'), isFalse);
      j.setIfNotEqual('e', newValue: [1, 2], oldValue: [1, 3]);
      expect(j['e'], [1, 2]);

      // Json5 objects.
      final json1 = Json5.fromString('{a: {b: 1}}');
      final json2 = Json5.fromString('{a: {b: 1}}');
      j.setIfNotEqual('f', newValue: json1, oldValue: json2);
      expect(j.containsKey('f'), isFalse);
      j.setIfNotEqual(
        'g',
        newValue: Json5.fromString('{a: {b: 2}}'),
        oldValue: json2,
      );
      expect(j.containsKey('g'), isTrue);
      j.setIfNotEqual(
        'h',
        newValue: Json5.fromString('{a: {b: 1}, c: 2}'),
        oldValue: json2,
      );
      expect(j.containsKey('h'), isTrue);
      j.setIfNotEqual(
        'i',
        newValue: Json5.fromString('{a: {b: 1}, z: 3}'),
        oldValue: json2,
      );
      expect(j.containsKey('i'), isTrue);
    });

    test('setIfNewValueIsNotNull', () {
      final j = Json5()
        ..setIfNewValueIsNotNull('a', null)
        ..setIfNewValueIsNotNull('b', 1);
      expect(j.containsKey('a'), isFalse);
      expect(j['b'], 1);
    });
  });

  group('non-string keys', () {
    test('are stringified to their last dotted segment', () {
      final j = Json5()
        ..set(1, 'int key')
        ..set(EDateTimeFormat.iso8601, 'enum key');
      expect(j['1'], 'int key');
      expect(j['iso8601'], 'enum key');
    });
  });

  group('formatting', () {
    test('toFormattedString renders every value kind', () {
      final j = Json5()
        ..set('json', {'a': 1})
        ..set('list', [
          1,
          'two',
          [3],
          {'four': 4},
        ])
        ..set('string', 'five')
        ..set('number', 6)
        ..set('object', Object());
      final formatted = j.toFormattedString();
      expect(formatted, contains('json:'));
      expect(formatted, contains('"two"'));
      expect(formatted, contains('Instance of'));
    });

    test('toFormattedString as strict JSON quotes every key', () {
      final j = Json5()
        ..set('abc', 1)
        ..set('a b', 2)
        ..set('a"b', 3);
      final json = j.toFormattedString(json5: false);
      expect(json, contains('"abc"'));
      expect(json, contains('"a b"'));
      expect(json, contains('"a\\"b"'));
    });

    test('formatted output renders a Json5 element inside a list', () {
      final j = Json5()..set('l', [Json5.fromString('{a: 1}')]);
      expect(j.toFormattedString(), contains('a: 1'));
    });

    test('toJsonString serializes every value kind', () {
      final j = Json5()
        ..set('str', 'a"b')
        ..set('num', 1)
        ..set('bool', true)
        ..set('dt', [DateTime.utc(2026, 1, 2)])
        ..set('json', {'a': 1})
        ..set('list', [1, 'x'])
        ..set('enum', EDateTimeFormat.iso8601)
        ..set('fakeEnum', _FakeEnum())
        ..set('obj', Object())
        ..set('nul', [null]);
      final s = j.toJsonString();
      expect(s, contains('"a\\"b"'));
      expect(s, contains('"2026-01-02T00:00:00Z"'));
      expect(s, contains('"iso8601"'));
      expect(s, contains('"x"'));
      expect(s, contains('null'));
      expect(s, contains('Instance of'));
      final strict = j.toJsonString(json5: false);
      expect(strict, contains('"str"'));
    });

    test('toString is the compact JSON5 form', () {
      final j = Json5()..set('a', 1);
      expect(j.toString(), '{a:1}');
    });

    test('toMap copies and filters ephemerals', () {
      final j = Json5()..set('a', 1);
      expect(j.toMap(), {'a': 1});
      j.asIntList('ghost');
      expect(j.toMap(), {'a': 1});
    });
  });

  group('comments in formatted output', () {
    test('renders registered comments with and without preceding newlines', () {
      final j = Json5()..set('a', 1);
      final registry = Json5CommentRegistry();
      registry
        ..add(
          comment: Json5Comment(
            '// before',
            blockComment: false,
            precededByNewline: true,
          ),
          commentLocation: ECommentLocation.beforeColon,
          container: j,
          index: 0,
        )
        ..add(
          comment: Json5Comment(
            '/* inline */',
            blockComment: true,
            precededByNewline: false,
          ),
          commentLocation: ECommentLocation.beforeColon,
          container: j,
          index: 0,
        )
        ..add(
          comment: Json5Comment(
            '// after colon',
            blockComment: false,
            precededByNewline: true,
          ),
          commentLocation: ECommentLocation.afterColon,
          container: j,
          index: 0,
        );
      j.commentRegistry = registry;
      final formatted = j.toFormattedString();
      expect(formatted, contains('// before'));
      expect(formatted, contains('/* inline */'));
      expect(formatted, contains('// after colon'));
      // Comments are dropped when asked to.
      expect(
        j.toFormattedString(includeComments: false),
        isNot(contains('// before')),
      );
    });
  });
}
