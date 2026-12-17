import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/src/json5.dart';
import 'package:zikzak_json/src/vendor/json5_plus/src/json5_io_stub.dart';

void main() {
  test('fromFile is unsupported on the web stub', () {
    expect(
      () => fromFile(
        caseSensitiveKeys: false,
        dateTimeFormat: EDateTimeFormat.iso8601,
        path: 'x.json5',
        readOnly: false,
        sortedKeys: false,
      ),
      throwsUnsupportedError,
    );
  });

  test('toFile is unsupported on the web stub', () {
    final json = Json5.parseAny('{a: 1}') as Json5;
    expect(() => toFile(json, 'x.json5'), throwsUnsupportedError);
    expect(
      () => toFile(json, 'x.json5', includeComments: false, json5: false),
      throwsUnsupportedError,
    );
  });
}
