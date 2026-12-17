import 'dart:io';

import 'package:test/test.dart';
import 'package:zikzak_json/src/vendor/json5_plus/json5_plus.dart';
import 'package:zikzak_json/src/vendor/json5_plus/src/json5_comment_registry.dart';
import 'package:zikzak_json/src/vendor/json5_plus/src/json5_io_native.dart'
    as io_native;

void main() {
  group('Json5Util.isEnum', () {
    test('builtin types are never enums', () {
      expect(json5Util.isEnum(true), isFalse);
      expect(json5Util.isEnum(1), isFalse);
      expect(json5Util.isEnum(1.5), isFalse);
      expect(json5Util.isEnum('x'), isFalse);
      expect(json5Util.isEnum(null), isFalse);
      expect(json5Util.isEnum([1]), isFalse);
      expect(json5Util.isEnum({'a': 1}), isFalse);
      expect(json5Util.isEnum({1}), isFalse);
    });

    test('enum entries are recognized', () {
      expect(json5Util.isEnum(EDateTimeFormat.iso8601), isTrue);
    });

    test('non-enum objects are rejected', () {
      expect(json5Util.isEnum(Object()), isFalse);
    });
  });

  group('Json5CommentRegistry', () {
    test('adds and retrieves comments by container, index and location', () {
      final registry = Json5CommentRegistry();
      final container = Object();
      final comment = Json5Comment(
        '// hi',
        blockComment: false,
        precededByNewline: true,
      );
      registry.add(
        comment: comment,
        commentLocation: ECommentLocation.afterColon,
        container: container,
        index: 0,
      );
      expect(registry.getComments(container, 0, ECommentLocation.afterColon), [
        comment,
      ]);
      expect(
        registry.getComments(container, 0, ECommentLocation.beforeColon),
        isNull,
      );
      expect(
        registry.getComments(container, 1, ECommentLocation.afterColon),
        isNull,
      );
      expect(
        registry.getComments(Object(), 0, ECommentLocation.afterColon),
        isNull,
      );
      expect(registry.hasComments(container), isTrue);
      expect(registry.hasComments(Object()), isFalse);
      expect(comment.toString(), '// hi');
    });

    test('moveContainer moves the comments and drops the old key', () {
      final registry = Json5CommentRegistry();
      final oldContainer = Object();
      final newContainer = Object();
      final comment = Json5Comment(
        '/* x */',
        blockComment: true,
        precededByNewline: false,
      );
      registry.add(
        comment: comment,
        commentLocation: ECommentLocation.standaloneBefore,
        container: oldContainer,
        index: 2,
      );
      registry.moveContainer(oldContainer, newContainer);
      expect(registry.hasComments(oldContainer), isFalse);
      expect(
        registry.getComments(
          newContainer,
          2,
          ECommentLocation.standaloneBefore,
        ),
        [comment],
      );
    });

    test('moveContainer of an unknown container is a no-op', () {
      final registry = Json5CommentRegistry();
      final target = Object();
      registry.moveContainer(Object(), target);
      expect(registry.hasComments(target), isFalse);
    });
  });

  group('json5_io_native', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('json5-io-');
    });
    tearDown(() async {
      await dir.delete(recursive: true);
    });

    test('fromFile parses an existing file', () {
      final file = File('${dir.path}/in.json5')..writeAsStringSync('{a: 1}');
      final json = io_native.fromFile(
        path: file.path,
        caseSensitiveKeys: false,
        dateTimeFormat: EDateTimeFormat.iso8601,
        readOnly: false,
        sortedKeys: false,
      );
      expect(json['a'], 1);
    });

    test('fromFile throws FileSystemException when missing', () {
      expect(
        () => io_native.fromFile(
          path: '${dir.path}/missing.json5',
          caseSensitiveKeys: false,
          dateTimeFormat: EDateTimeFormat.iso8601,
          readOnly: false,
          sortedKeys: false,
        ),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('toFile writes the formatted representation', () {
      final json = Json5.parseAny('{a: 1}') as Json5;
      final path = '${dir.path}/out.json5';
      io_native.toFile(json, path);
      expect(File(path).readAsStringSync(), contains('a'));
    });
  });
}
