import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';

Json5 _doc() => Json5()
  ..set('bool', true)
  ..set('bools', [true, false])
  ..set('boolSet', {true})
  ..set('dt', 1000)
  ..set('dts', [1000, 2000])
  ..set('dtSet', {1000})
  ..set('double', 1.5)
  ..set('doubles', [1.5, 2.5])
  ..set('doubleSet', {1.5})
  ..set('dynamic', 1)
  ..set('dynamics', [1, 'a'])
  ..set('dynamicSet', {1})
  ..set('int', 3)
  ..set('ints', [1, 2])
  ..set('intSet', {1})
  ..set('json', {'x': 1})
  ..set('jsons', [Json5.emptyJson])
  ..set('jsonSet', {Json5.emptyJson})
  ..set('string', 'abc')
  ..set('strings', ['a', 'b'])
  ..set('stringSet', {'a'});

void main() {
  late Json5 j;
  setUp(() => j = _doc());

  test('bool removals', () {
    expect(j.removeBool('bool'), isTrue);
    expect(j.containsKey('bool'), isFalse);
    expect(j.removeBool('missing', defaultValue: true), isTrue);
    expect(j.removeBoolOrNull('boolSet'), isFalse);
    expect(j.removeBoolOrNull('missing'), isNull);
    j.set('boolSet', {true});
    // A Set is stringified by asBool, not treated as truthy.
    expect(j.removeBoolOrNull('boolSet'), isFalse);
    expect(j.removeBoolList('bools'), [true, false]);
    expect(j.removeBoolListOrNull('bools'), isNull);
    j.set('bools', [true]);
    expect(j.removeBoolListOrNull('bools'), [true]);
    j.set('boolSet', {true});
    expect(j.removeBoolSet('boolSet'), {true});
    expect(j.removeBoolSetOrNull('boolSet'), isNull);
    j.set('boolSet', {false});
    expect(j.removeBoolSetOrNull('boolSet'), {false});
  });

  test('date/time removals', () {
    expect(j.removeDateTime('dt'), DateTime.fromMillisecondsSinceEpoch(1000));
    expect(
      j.removeDateTime('missing', defaultValue: DateTime.utc(2000)),
      DateTime.utc(2000),
    );
    j.set('dt2', 1000);
    expect(j.removeDateTimeOrNull('dt2'), isNotNull);
    expect(j.removeDateTimeOrNull('missing'), isNull);
    j.set('dts', [1000, 2000]);
    expect(j.removeDateTimeList('dts'), hasLength(2));
    expect(j.removeDateTimeListOrNull('dts'), isNull);
    j.set('dts', [1000]);
    expect(j.removeDateTimeListOrNull('dts'), hasLength(1));
    expect(j.removeDateTimeSet('dtSet'), {
      DateTime.fromMillisecondsSinceEpoch(1000),
    });
    expect(j.removeDateTimeSetOrNull('dtSet'), isNull);
    j.set('dtSet', {1000});
    expect(j.removeDateTimeSetOrNull('dtSet'), hasLength(1));
    j.set('utc', '2026-01-02');
    expect(j.removeDateTimeUtc('utc'), DateTime(2026, 1, 2).toUtc());
    expect(j.removeDateTimeUtcOrNull('missing'), isNull);
    j.set('utc', '2026-01-02');
    expect(j.removeDateTimeUtcOrNull('utc'), isNotNull);
  });

  test('double removals', () {
    expect(j.removeDouble('double'), 1.5);
    expect(j.removeDouble('missing', defaultValue: 9.5), 9.5);
    expect(j.removeDoubleOrNull('doubles'), isNotNull);
    expect(j.removeDoubleOrNull('missing'), isNull);
    j.set('doubles', [1.5]);
    expect(j.removeDoubleList('doubles'), [1.5]);
    expect(j.removeDoubleListOrNull('doubles'), isNull);
    j.set('doubles', [2.5]);
    expect(j.removeDoubleListOrNull('doubles'), [2.5]);
    expect(j.removeDoubleSet('doubleSet'), {1.5});
    expect(j.removeDoubleSetOrNull('doubleSet'), isNull);
    j.set('doubleSet', {2.5});
    expect(j.removeDoubleSetOrNull('doubleSet'), {2.5});
  });

  test('dynamic removals', () {
    expect(j.removeDynamicList('dynamics'), [1, 'a']);
    expect(j.removeDynamicListOrNull('dynamics'), isNull);
    j.set('dynamics', [1]);
    expect(j.removeDynamicListOrNull('dynamics'), [1]);
    expect(j.removeDynamicSet('dynamicSet'), {1});
    expect(j.removeDynamicSetOrNull('dynamicSet'), isNull);
    j.set('dynamicSet', {2});
    expect(j.removeDynamicSetOrNull('dynamicSet'), {2});
  });

  test('int removals', () {
    expect(j.removeInt('int'), 3);
    expect(j.removeInt('missing', defaultValue: 7), 7);
    expect(j.removeIntOrNull('ints'), isNotNull);
    expect(j.removeIntOrNull('missing'), isNull);
    j.set('ints', [1, 2]);
    expect(j.removeIntList('ints'), [1, 2]);
    expect(j.removeIntListOrNull('ints'), isNull);
    j.set('ints', [3]);
    expect(j.removeIntListOrNull('ints'), [3]);
    expect(j.removeIntSet('intSet'), {1});
    expect(j.removeIntSetOrNull('intSet'), isNull);
    j.set('intSet', {2});
    expect(j.removeIntSetOrNull('intSet'), {2});
  });

  test('Json5 removals', () {
    expect(j.removeJsonOrNull('json'), isA<Json5>());
    expect(j.removeJsonOrNull('missing'), isNull);
    expect(j.removeJsonList('jsons'), [Json5.emptyJson]);
    expect(j.removeJsonListOrNull('jsons'), isNull);
    j.set('jsons', [Json5.emptyJson]);
    expect(j.removeJsonListOrNull('jsons'), hasLength(1));
    expect(j.removeJsonSet('jsonSet'), {Json5.emptyJson});
    expect(j.removeJsonSetOrNull('jsonSet'), isNull);
    j.set('jsonSet', {Json5.emptyJson});
    expect(j.removeJsonSetOrNull('jsonSet'), hasLength(1));
  });

  test('string removals', () {
    expect(j.removeString('string'), 'abc');
    expect(j.removeString('missing', defaultValue: 'z'), 'z');
    expect(j.removeStringOrNull('strings'), isNotNull);
    expect(j.removeStringOrNull('missing'), isNull);
    j.set('strings', ['a', 'b']);
    expect(j.removeStringList('strings'), ['a', 'b']);
    expect(j.removeStringListOrNull('strings'), isNull);
    j.set('strings', ['c']);
    expect(j.removeStringListOrNull('strings'), ['c']);
    expect(j.removeStringSet('stringSet'), {'a'});
    expect(j.removeStringSetOrNull('stringSet'), isNull);
    j.set('stringSet', {'b'});
    expect(j.removeStringSetOrNull('stringSet'), {'b'});
  });

  test('remove returns the raw value', () {
    expect(j.remove('dynamic'), 1);
    expect(j.remove('dynamic'), isNull);
  });
}
