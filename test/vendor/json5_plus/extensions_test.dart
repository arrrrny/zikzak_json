import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';

void main() {
  group('Json5DateTimeExtension', () {
    test('formats ISO 8601 with zero padding', () {
      expect(
        DateTime(2026, 1, 2, 3, 4, 5).format(EDateTimeFormat.iso8601),
        '2026-01-02T03:04:05Z',
      );
      expect(
        DateTime(2026, 11, 12, 13, 14, 15).format(EDateTimeFormat.iso8601),
        '2026-11-12T13:14:15Z',
      );
    });

    test('formats compact YYYYMMDDHHMMSS', () {
      expect(
        DateTime(2026, 1, 2, 3, 4, 5).format(EDateTimeFormat.yyyymmddhhmmss),
        '20260102030405',
      );
      expect(
        DateTime(
          2026,
          11,
          12,
          13,
          14,
          15,
        ).format(EDateTimeFormat.yyyymmddhhmmss),
        '20261112131415',
      );
    });

    test('null date/time is an ArgumentError', () {
      const DateTime? none = null;
      expect(() => none.format(EDateTimeFormat.iso8601), throwsArgumentError);
      expect(
        () => none.format(EDateTimeFormat.yyyymmddhhmmss),
        throwsArgumentError,
      );
      expect(() => none.formatIso8601(), throwsArgumentError);
      expect(() => none.formatYyyymmddhhmmss(), throwsArgumentError);
    });
  });

  group('Json5StringExtension', () {
    test('compareToIgnoreCase ignores ASCII case', () {
      expect('abc'.compareToIgnoreCase('ABC'), 0);
      expect('a'.compareToIgnoreCase('b'), lessThan(0));
      expect('b'.compareToIgnoreCase('a'), greaterThan(0));
      expect('abc'.compareToIgnoreCase('ab'), 1);
    });

    test('compareToIgnoreCase falls back for non-ASCII', () {
      expect('é'.compareToIgnoreCase('É'), 0);
    });

    test('compareToIgnoreCase handles null', () {
      const String? none = null;
      expect(none.compareToIgnoreCase('a'), -1);
      expect('a'.compareToIgnoreCase(null), 1);
    });

    test('isBlank and isNotBlank', () {
      const String? none = null;
      expect(none.isBlank, isTrue);
      expect(''.isBlank, isTrue);
      expect('  \n'.isBlank, isTrue);
      expect(' a '.isBlank, isFalse);
      expect('a'.isNotBlank, isTrue);
      expect(' '.isNotBlank, isFalse);
    });

    test('toBool', () {
      const String? none = null;
      expect(none.toBool(), isFalse);
      expect(none.toBool(defaultValue: true), isTrue);
      expect('y'.toBool(), isTrue);
      expect('Yes'.toBool(), isTrue);
      expect('true'.toBool(), isTrue);
      expect('TRUE'.toBool(), isTrue);
      expect('1'.toBool(), isTrue);
      expect('no'.toBool(), isFalse);
      expect('0'.toBool(), isFalse);
    });

    test('toDateTime parses ISO and compact forms', () {
      expect('2026-01-02'.toDateTime(), DateTime(2026, 1, 2));
      expect('260102'.toDateTime(), DateTime(2026, 1, 2));
      expect('2026.01.02'.toDateTime(), DateTime(2026, 1, 2));
      expect(
        '2026.01.02 13:04:05'.toDateTime(),
        DateTime(2026, 1, 2, 13, 4, 5),
      );
      expect(
        '2026.01.02 13:04:05.123'.toDateTime(),
        DateTime(2026, 1, 2, 13, 4, 5, 123),
      );
      // Dotted forms miss DateTime.tryParse and take the manual yymmdd path.
      expect('26.01.02 13:04'.toDateTime(), DateTime(2026, 1, 2, 13, 4));
      expect('26.01.02 13:04:05'.toDateTime(), DateTime(2026, 1, 2, 13, 4, 5));
    });

    test('toDateTime returns the default on blank or unparsable input', () {
      final fallback = DateTime(2000);
      const String? none = null;
      expect(none.toDateTime(fallback), fallback);
      expect('2026_01_02'.toDateTime(fallback), fallback);
      expect('abcd'.toDateTime(fallback), fallback);
    });

    test('toDateTimeUtc parses as UTC', () {
      expect('2026-01-02'.toDateTimeUtc(), DateTime(2026, 1, 2).toUtc());
      expect('2026.01.02'.toDateTimeUtc(), DateTime.utc(2026, 1, 2));
      expect(
        '2026.01.02 13:04:05.123'.toDateTimeUtc(),
        DateTime.utc(2026, 1, 2, 13, 4, 5, 123),
      );
    });

    test('toDouble', () {
      expect('1.5'.toDouble(), 1.5);
      expect('x'.toDouble(), 0.0);
      expect('x'.toDouble(9.5), 9.5);
      const String? none = null;
      // Upstream returns 0 for a null receiver, ignoring the default.
      expect(none.toDouble(9.5), 0.0);
    });

    test('toInt', () {
      expect('42'.toInt(), 42);
      expect('x'.toInt(), 0);
      expect('x'.toInt(9), 9);
      const String? none = null;
      // Upstream returns 0 for a null receiver, ignoring the default.
      expect(none.toInt(9), 0);
    });
  });
}
