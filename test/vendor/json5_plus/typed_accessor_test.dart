import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';

/// A plain collection using the mixin, to exercise the generic paths.
class _Accessors with TypedAccessorMixin {
  _Accessors(this.data);

  final Map<String, dynamic> data;

  @override
  dynamic asType(dynamic key) => data[key];
}

class _JsonWithDateTime extends Json5 {
  @override
  dynamic asType(dynamic key) => DateTime.utc(2026, 1, 2);
}

void main() {
  group('TypedAccessorMixin via a plain collection', () {
    late _Accessors a;
    setUp(() {
      a = _Accessors({
        'bool': true,
        'num': 2,
        'zero': 0,
        'dt': DateTime.utc(2026, 1, 2),
        'ms': 1000,
        'str': 'hello',
        'yes': 'yes',
        'blank': '   ',
        'bad': 'not a date',
      });
    });

    test('operator [] reads through asType', () {
      expect(a['str'], 'hello');
      expect(a['missing'], isNull);
    });

    test('asBool', () {
      expect(a.asBool('bool'), isTrue);
      expect(a.asBool('num'), isTrue);
      expect(a.asBool('zero'), isFalse);
      expect(a.asBool('yes'), isTrue);
      expect(a.asBool('missing'), isFalse);
      expect(a.asBool('missing', defaultValue: true), isTrue);
    });

    test('asBoolOrNull', () {
      expect(a.asBoolOrNull('zero'), isFalse);
      expect(a.asBoolOrNull('missing'), isNull);
    });

    test('asDateTime', () {
      expect(a.asDateTime('dt'), DateTime.utc(2026, 1, 2));
      expect(a.asDateTime('ms'), DateTime.fromMillisecondsSinceEpoch(1000));
      expect(a.asDateTime('str', defaultValue: DateTime(2000)), DateTime(2000));
      expect(a.asDateTime('bad', defaultValue: DateTime(2000)), DateTime(2000));
      // No default: an unparsable string falls back to the epoch.
      expect(a.asDateTime('bad'), TypedAccessorMixin.epochUtc);
    });

    test('asDateTime uses the default for a missing key', () {
      expect(
        a.asDateTime('missing', defaultValue: DateTime.utc(2000)),
        DateTime.utc(2000),
      );
      // No default: the current time is the last resort.
      expect(a.asDateTime('missing'), isA<DateTime>());
    });

    test('asDateTimeOrNull', () {
      expect(a.asDateTimeOrNull('dt'), DateTime.utc(2026, 1, 2));
      expect(
        a.asDateTimeOrNull('ms'),
        DateTime.fromMillisecondsSinceEpoch(1000),
      );
      expect(a.asDateTimeOrNull('str'), isNull);
      expect(a.asDateTimeOrNull('missing'), isNull);
    });

    test('asDateTimeUtc', () {
      expect(a.asDateTimeUtc('str', DateTime.utc(2000)), DateTime.utc(2000));
      expect(a.asDateTimeUtc('bad', DateTime.utc(2000)), DateTime.utc(2000));
      expect(a.asDateTimeUtc('bad'), TypedAccessorMixin.epochUtc);
      final b = _Accessors({'d': '2026-01-02'});
      expect(b.asDateTimeUtc('d'), DateTime(2026, 1, 2).toUtc());
    });

    test('asDateTimeUtcOrNull', () {
      expect(a.asDateTimeUtcOrNull('missing'), isNull);
      expect(a.asDateTimeUtcOrNull('str'), isNull);
    });

    test('asDouble', () {
      expect(a.asDouble('bool'), 1);
      expect(
        a.asDouble('dt'),
        DateTime.utc(2026, 1, 2).millisecondsSinceEpoch.toDouble(),
      );
      expect(a.asDouble('num'), 2.0);
      expect(a.asDouble('str', defaultValue: 9), 9);
      expect(a.asDouble('missing'), 0);
      expect(a.asDouble('missing', defaultValue: 7.5), 7.5);
    });

    test('asDoubleOrNull', () {
      expect(a.asDoubleOrNull('num'), 2.0);
      expect(a.asDoubleOrNull('missing'), isNull);
    });

    test('asInt', () {
      expect(a.asInt('bool'), 1);
      expect(a.asInt('dt'), DateTime.utc(2026, 1, 2).millisecondsSinceEpoch);
      expect(a.asInt('num'), 2);
      expect(a.asInt('str', defaultValue: 9), 9);
      expect(a.asInt('missing'), 0);
    });

    test('asIntOrNull', () {
      expect(a.asIntOrNull('num'), 2);
      expect(a.asIntOrNull('missing'), isNull);
    });

    test('asString', () {
      expect(a.asString('bool'), 'true');
      // A DateTime on a non-Json5 mixin formats as ISO 8601.
      expect(a.asString('dt'), DateTime.utc(2026, 1, 2).formatIso8601());
      expect(a.asString('num'), '2');
      expect(a.asString('missing'), '');
      expect(a.asString('missing', defaultValue: 'x'), 'x');
    });

    test('asStringOrNull', () {
      expect(a.asStringOrNull('num'), '2');
      expect(a.asStringOrNull('missing'), isNull);
    });

    test('containsKey, isNull and isNotNull', () {
      expect(a.containsKey('str'), isTrue);
      expect(a.containsKey('missing'), isFalse);
      expect(a.isNull('missing'), isTrue);
      expect(a.isNotNull('str'), isTrue);
    });

    test('joinStrings skips empties and joins with the separator', () {
      // 'blank' is whitespace, not empty: it is kept verbatim.
      expect(
        a.joinStrings(['str', 'yes', 'blank', 'missing']),
        'hello,yes,   ',
      );
      expect(a.joinStrings(['str', 'yes'], separator: '|'), 'hello|yes');
      expect(a.joinStrings([]), '');
    });
  });

  group('TypedAccessorMixin via Json5', () {
    test('asString formats a DateTime with the Json5 date format', () {
      final json = Json5.fromKeyAndValueLists(
        keyList: ['d'],
        valueList: [DateTime(2026, 1, 2, 3, 4, 5)],
        dateTimeFormat: EDateTimeFormat.iso8601,
      );
      expect(json.asString('d'), '2026-01-02T03:04:05Z');
    });

    test('asString formats a DateTime exposed by a Json5 override', () {
      // Json5.set converts DateTime values to strings, so a DateTime reaches
      // asString only through an overridden asType.
      final json = _JsonWithDateTime();
      expect(json.asString('x'), '2026-01-02T00:00:00Z');
    });

    test('asString uses the compact format when configured', () {
      final json = Json5.fromKeyAndValueLists(
        keyList: ['d'],
        valueList: [DateTime(2026, 1, 2, 3, 4, 5)],
        dateTimeFormat: EDateTimeFormat.yyyymmddhhmmss,
      );
      expect(json.asString('d'), '20260102030405');
    });

    test('epochUtc is the Unix epoch in UTC', () {
      expect(TypedAccessorMixin.epochUtc, DateTime.utc(1970));
    });
  });
}
