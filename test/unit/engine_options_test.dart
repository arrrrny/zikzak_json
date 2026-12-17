import 'package:test/test.dart';
import 'package:zikzak_json/zikzak_json.dart';

void main() {
  group('ZikZakJsonEngine', () {
    test('exposes exactly auto, simdjson and json5', () {
      expect(ZikZakJsonEngine.values, [
        ZikZakJsonEngine.auto,
        ZikZakJsonEngine.simdjson,
        ZikZakJsonEngine.json5,
      ]);
    });
  });

  group('ZikZakJsonOptions', () {
    test('defaults are auto, lax, quiet and no extraction', () {
      const options = ZikZakJsonOptions();
      expect(options.forceEngine, ZikZakJsonEngine.auto);
      expect(options.strict, isFalse);
      expect(options.verbose, isFalse);
      expect(options.extractPaths, isNull);
    });

    test('is const-constructible and canonicalized', () {
      const a = ZikZakJsonOptions();
      const b = ZikZakJsonOptions();
      expect(identical(a, b), isTrue);
    });

    test('carries every supplied field unchanged', () {
      const options = ZikZakJsonOptions(
        forceEngine: ZikZakJsonEngine.json5,
        strict: true,
        verbose: true,
        extractPaths: ['a.b', '/c'],
      );
      expect(options.forceEngine, ZikZakJsonEngine.json5);
      expect(options.strict, isTrue);
      expect(options.verbose, isTrue);
      expect(options.extractPaths, ['a.b', '/c']);
    });

    test('extractPaths is nullable and empty lists are distinct', () {
      const empty = ZikZakJsonOptions(extractPaths: []);
      expect(empty.extractPaths, isEmpty);
      expect(const ZikZakJsonOptions().extractPaths, isNull);
    });
  });
}
