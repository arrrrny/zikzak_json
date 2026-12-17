import 'dart:async';

import 'package:test/test.dart';
import 'package:zikzak_json/zikzak_json.dart';

(List<String>, dynamic) _verboseDecode(
  String source,
  ZikZakJsonOptions options,
) {
  final lines = <String>[];
  dynamic result;
  runZoned(
    () => result = ZikZakJson.decode(source, options: options),
    zoneSpecification: ZoneSpecification(
      print: (_, _, _, line) => lines.add(line),
    ),
  );
  return (lines, result);
}

void main() {
  group('auto mode', () {
    test('standard JSON succeeds through the native engine', () {
      expect(ZikZakJson.decode('{"a": 1, "b": [true, null]}'), {
        'a': 1,
        'b': [true, null],
      });
    });

    test('falls back to the lenient engine when the native engine fails', () {
      // No fast-path indicator, so the native engine is tried and rejects +1.
      expect(ZikZakJson.decode('{"a": +1}'), {'a': 1});
    });

    test('routes JSON5 indicators to the lenient engine', () {
      expect(ZikZakJson.decode('{a: 1 /* c */,}'), {'a': 1});
    });

    test('empty and whitespace-only input decode to null', () {
      expect(ZikZakJson.decode(''), isNull);
      expect(ZikZakJson.decode('   \n'), isNull);
      expect(
        ZikZakJson.decode('', options: const ZikZakJsonOptions(strict: true)),
        isNull,
      );
    });

    test('top-level primitives decode', () {
      expect(ZikZakJson.decode('null'), isNull);
      expect(ZikZakJson.decode('42'), 42);
      expect(ZikZakJson.decode('"x"'), 'x');
      expect(ZikZakJson.decode('true'), true);
    });
  });

  group('strict and forced engines', () {
    test('strict never falls back', () {
      expect(
        () => ZikZakJson.decode(
          '{a: 1}',
          options: const ZikZakJsonOptions(strict: true),
        ),
        throwsFormatException,
      );
      expect(
        () => ZikZakJson.decode(
          '{"a": +1}',
          options: const ZikZakJsonOptions(strict: true),
        ),
        throwsFormatException,
      );
    });

    test('strict still decodes valid JSON', () {
      expect(
        ZikZakJson.decode(
          '{"a": 1}',
          options: const ZikZakJsonOptions(strict: true),
        ),
        {'a': 1},
      );
    });

    test('forcing simdjson skips the lenient engine', () {
      expect(
        () => ZikZakJson.decode(
          '{a: 1}',
          options: const ZikZakJsonOptions(
            forceEngine: ZikZakJsonEngine.simdjson,
          ),
        ),
        throwsFormatException,
      );
    });

    test('forcing json5 skips the native engine', () {
      expect(
        ZikZakJson.decode(
          '{a: 1}',
          options: const ZikZakJsonOptions(forceEngine: ZikZakJsonEngine.json5),
        ),
        {'a': 1},
      );
      expect(
        () => ZikZakJson.decode(
          '{',
          options: const ZikZakJsonOptions(forceEngine: ZikZakJsonEngine.json5),
        ),
        throwsFormatException,
      );
    });
  });

  group('verbose logging', () {
    test('logs a successful native decode', () {
      final (lines, result) = _verboseDecode(
        '{"a": 1}',
        const ZikZakJsonOptions(verbose: true),
      );
      expect(result, {'a': 1});
      expect(lines, contains(contains('simdjson:')));
      expect(lines, contains(contains('-> SUCCESS')));
    });

    test('logs a native failure followed by the lenient success', () {
      final (lines, result) = _verboseDecode(
        '{"a": +1}',
        const ZikZakJsonOptions(verbose: true),
      );
      expect(result, {'a': 1});
      expect(lines, contains(contains('-> FAIL')));
      expect(lines, contains(contains('json5_plus:')));
      expect(lines, contains(contains('-> SUCCESS')));
    });

    test('logs the fast-path skip', () {
      final (lines, result) = _verboseDecode(
        '{a: 1}',
        const ZikZakJsonOptions(verbose: true),
      );
      expect(result, {'a': 1});
      expect(lines, contains(contains('-> skipped simdjson')));
      expect(lines, isNot(contains(contains('simdjson:'))));
    });

    test('logs the fast-path skip for an array document', () {
      // Starts with `[` rather than `{`: both arms of the structure check
      // must route to the fast path.
      final (lines, result) = _verboseDecode(
        '[{a: 1}]',
        const ZikZakJsonOptions(verbose: true),
      );
      expect(result, [
        {'a': 1},
      ]);
      expect(lines, contains(contains('fast-path: detected JSON5')));
      expect(lines, isNot(contains(contains('simdjson:'))));
    });

    test('quiet by default', () {
      final (lines, _) = _verboseDecode('{"a": 1}', const ZikZakJsonOptions());
      expect(lines, isEmpty);
    });
  });

  group('extraction through the facade', () {
    test('passes extractPaths to the selected engine', () {
      expect(
        ZikZakJson.decode(
          '{"a":{"b":2}}',
          options: const ZikZakJsonOptions(extractPaths: ['a.b']),
        ),
        2,
      );
      expect(
        ZikZakJson.decode(
          '{a: {b: 2}}',
          options: const ZikZakJsonOptions(extractPaths: ['a.b']),
        ),
        2,
      );
    });
  });
}
