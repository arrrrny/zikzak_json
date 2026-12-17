import 'dart:math';

import 'package:test/test.dart';
import 'package:zikzak_json/zikzak_json.dart';

String _scalar(Random rng) {
  const scalars = ['1', '"x"', 'true', 'null', '1.5', '// c\n1', "'q'"];
  return scalars[rng.nextInt(scalars.length)];
}

String _value(Random rng, int depth) {
  if (depth <= 0) return _scalar(rng);
  switch (rng.nextInt(5)) {
    case 0:
      return _scalar(rng);
    case 1:
    case 2:
      final items = [
        for (var i = 0; i < rng.nextInt(4); i++) _value(rng, depth - 1),
      ];
      return '[${items.join(',')}]';
    case 3:
      final items = [
        for (var i = 0; i < rng.nextInt(4); i++)
          '"k$i": ${_value(rng, depth - 1)}',
      ];
      return '{${items.join(',')}}';
    default:
      return '{k${rng.nextInt(3)}: ${_value(rng, depth - 1)}}';
  }
}

void main() {
  test('seeded random documents decode deterministically', () {
    final rng = Random(42);
    for (var i = 0; i < 300; i++) {
      final source = _value(rng, 4);

      Object? first;
      Object? firstError;
      try {
        first = ZikZakJson.decode(source);
      } catch (e) {
        firstError = e;
      }

      Object? second;
      Object? secondError;
      try {
        second = ZikZakJson.decode(source);
      } catch (e) {
        secondError = e;
      }

      expect(
        secondError?.runtimeType,
        firstError?.runtimeType,
        reason: 'non-deterministic error for: $source',
      );
      expect(second, first, reason: 'non-deterministic value for: $source');
    }
  }, timeout: const Timeout(Duration(seconds: 30)));
}
