import 'package:test/test.dart';
import 'package:zikzak_json/src/fast_path.dart';

void main() {
  group('hasJson5Indicators', () {
    test('empty and whitespace-only input has no indicators', () {
      expect(hasJson5Indicators(''), isFalse);
      expect(hasJson5Indicators('   \n\t '), isFalse);
    });

    test('clean JSON has no indicators', () {
      expect(hasJson5Indicators('{"a": 1, "b": [true, null, "x"]}'), isFalse);
      expect(hasJson5Indicators('[1, 2, 3]'), isFalse);
      expect(hasJson5Indicators('"just a string"'), isFalse);
      expect(hasJson5Indicators('42'), isFalse);
    });

    test('line and block comments are indicators', () {
      expect(hasJson5Indicators('{"a": 1} // tail'), isTrue);
      expect(hasJson5Indicators('{/* leading */ "a": 1}'), isTrue);
    });

    test('single quotes are an indicator', () {
      expect(hasJson5Indicators("{'a': 1}"), isTrue);
    });

    test('trailing commas before } and ] are indicators', () {
      expect(hasJson5Indicators('{"a": 1,}'), isTrue);
      expect(hasJson5Indicators('[1, 2, ]'), isTrue);
      expect(hasJson5Indicators('[1, 2,\n]'), isTrue);
    });

    test('unquoted keys are indicators', () {
      expect(hasJson5Indicators('{a: 1}'), isTrue);
      expect(hasJson5Indicators('{_x: 1}'), isTrue);
      expect(hasJson5Indicators(r'{$y: 1}'), isTrue);
      expect(hasJson5Indicators('{a1: 1}'), isTrue);
      expect(hasJson5Indicators('[1, b: 2]'), isTrue);
    });

    test('uppercase letters inside unquoted keys are recognized', () {
      // Each position of the identifier class, so an A-Z range mutation in
      // either character class is caught.
      expect(hasJson5Indicators('{B: 1}'), isTrue);
      expect(hasJson5Indicators('{aB: 1}'), isTrue);
      expect(hasJson5Indicators('{ABC: 1}'), isTrue);
    });

    test('numeric keys are indicators', () {
      expect(hasJson5Indicators('{102717: "x"}'), isTrue);
      expect(hasJson5Indicators('{"a": 1, 7: 2}'), isTrue);
    });

    test('the scan stops at the first 4 KiB', () {
      // The token must fit entirely inside the window (indices < 4096).
      expect(hasJson5Indicators('${'a' * 4094}//'), isTrue);
      // Straddling the boundary: only one of the two slashes is scanned.
      expect(hasJson5Indicators('${'a' * 4095}//'), isFalse);
      // Entirely outside the window.
      expect(hasJson5Indicators('${'a' * 4096}//'), isFalse);
      // Leading whitespace counts toward the window; the heuristic scans the
      // raw source, not the trimmed one.
      expect(hasJson5Indicators('${' ' * 5000}//'), isFalse);
      // A long but clean document stays clean.
      expect(hasJson5Indicators('{"a": "${'x' * 5000}"}'), isFalse);
    });
  });
}
