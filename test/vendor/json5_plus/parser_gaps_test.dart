import 'dart:io';

import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';

void main() {
  late Directory dir;
  late File includeFile;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('json5-include-');
    includeFile = File('${dir.path}/inc.json5')..writeAsStringSync('{x: 1}');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('leading whitespace and comments before a document', () {
    expect(Json5.fromString('  {a: 1}')['a'], 1);
    expect(Json5.fromString('// lead\n{a: 1}')['a'], 1);
  });

  test('leading comment in decodeMultiple', () {
    final result = Json5.decodeMultiple(jsonString: '// lead\n{a: 1}\n{b: 2}');
    expect(result.jsonList, hasLength(2));
  });

  test('whitespace around array elements and object members', () {
    expect(Json5.parseAny('[ 1, 2 ]'), [1, 2]);
    expect((Json5.parseAny('{ a : 1 }') as Json5)['a'], 1);
  });

  test('comments at structural positions are registered', () {
    expect(Json5.parseAny('[ /* c */ 1, /* d */ 2 /* e */ ]'), [1, 2]);
    expect((Json5.parseAny('{a /* c */ : 1 /* d */ }') as Json5)['a'], 1);
  });

  test('function-call error paths', () {
    expect(() => Json5.parseAny(r'$include('), throwsFormatException);
    expect(() => Json5.parseAny(r'$include(1)'), throwsFormatException);
    expect(() => Json5.parseAny(r'$include("x"'), throwsFormatException);
    expect(() => Json5.parseAny(r'$bogus()'), throwsFormatException);
    // `$include` without a following '(' restores the parser state.
    expect(() => Json5.parseAny(r'[1, $include]'), throwsFormatException);
  });

  test('include with a trailing comma parses the file', () {
    final json = Json5.parseAny('\$include("${includeFile.path}",)');
    expect((json as Json5)['x'], 1);
  });

  test('include with a params object and a trailing comma', () {
    final json = Json5.parseAny('\$include("${includeFile.path}", {p: 1},)');
    expect((json as Json5)['x'], 1);
  });

  test('include spanning CRLF lines strips carriage returns', () {
    final source = '[1,\n\$include(\r\n"${includeFile.path}"\r\n)]';
    final result = Json5.parseAny(source) as List<dynamic>;
    expect(result[0], 1);
    expect((result[1] as Json5)['x'], 1);
  });

  test('include spanning CRLF lines with a blank leading line', () {
    final source = '[1,\r\n\r\n  \$include("${includeFile.path}")\r\n]';
    final result = Json5.parseAny(source) as List<dynamic>;
    expect(result[0], 1);
    expect((result[1] as Json5)['x'], 1);
  });

  test('incomplete hex escape', () {
    expect(() => Json5.parseAny('"\\x'), throwsFormatException);
  });

  test('params are resolved in strings', () {
    final flat = Json5.parseAny(
      r'{a: "${params.total}"}',
      params: {'total': 42},
    );
    expect(flat['a'], '42');
    final nested = Json5.parseAny(
      r'{a: "${params.nested.value}"}',
      params: {
        'nested': {'value': 7},
      },
    );
    expect(nested['a'], '7');
  });

  test('a bare slash is rejected, never spun on', () {
    expect(() => Json5.parseAny('{a: 1 / 2}'), throwsFormatException);
    // The exact guard: a bare "/" where whitespace/comments are skipped.
    expect(() => Json5.parseAny('[ / ]'), throwsFormatException);
  });
}
