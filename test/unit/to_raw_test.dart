import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';
import 'package:zikzak_json/zikzak_json.dart';

void main() {
  group('toRaw', () {
    test('strips Json5 wrappers recursively through objects and arrays', () {
      final parsed = Json5.parseAny('{a: {b: [1, {c: 2}]}}');
      expect(parsed, isA<Json5>());

      final raw = toRaw(parsed);
      expect(raw, isA<Map<String, dynamic>>());
      expect(raw, isNot(isA<Json5>()));

      final a = raw['a'];
      expect(a, isA<Map<String, dynamic>>());
      expect(a, isNot(isA<Json5>()));

      final b = a['b'];
      expect(b, isA<List<dynamic>>());
      expect(b[0], 1);
      expect(b[1], isA<Map<String, dynamic>>());
      expect(b[1], isNot(isA<Json5>()));
      expect(b[1]['c'], 2);
    });

    test('maps lists element-wise', () {
      final wrapped = Json5.parseAny('{k: 1}');
      final raw = toRaw([
        wrapped,
        2,
        [wrapped],
      ]);
      expect(raw, isA<List<dynamic>>());
      expect(raw[0], {'k': 1});
      expect(raw[1], 2);
      expect(raw[2][0], {'k': 1});
      expect(raw[2][0], isNot(isA<Json5>()));
    });

    test('passes primitives and other objects through untouched', () {
      final marker = Object();
      expect(toRaw(null), isNull);
      expect(toRaw(1), 1);
      expect(toRaw(1.5), 1.5);
      expect(toRaw('x'), 'x');
      expect(toRaw(true), true);
      expect(identical(toRaw(marker), marker), isTrue);
    });

    test('empty containers stay empty', () {
      expect(toRaw(Json5.parseAny('{}')), isEmpty);
      expect(toRaw(<dynamic>[]), isEmpty);
    });
  });
}
