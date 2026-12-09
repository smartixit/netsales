import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/profile/domain/entities/update_profile_params.dart';

void main() {
  group('UpdateAvatarParams', () {
    test('copies input bytes and exposes defensive copies', () {
      final input = Uint8List.fromList([1, 2, 3]);
      final params = UpdateAvatarParams(
        userId: 17,
        avatarBytes: input,
        fileName: 'avatar.png',
      );

      input[0] = 9;
      final exposedBytes = params.avatarBytes;
      exposedBytes[1] = 9;

      expect(params.avatarBytes, [1, 2, 3]);
      expect(params.fileName, 'avatar.png');
    });

    test('compares image bytes and metadata as value data', () {
      final first = UpdateAvatarParams(
        userId: 17,
        avatarBytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'avatar.png',
      );
      final second = UpdateAvatarParams(
        userId: 17,
        avatarBytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'avatar.png',
      );

      expect(first, equals(second));
      expect(first.hashCode, second.hashCode);
    });

    test('rejects empty image data and an empty file name', () {
      expect(
        () => UpdateAvatarParams(
          userId: 17,
          avatarBytes: Uint8List(0),
          fileName: 'avatar.png',
        ),
        throwsArgumentError,
      );
      expect(
        () => UpdateAvatarParams(
          userId: 17,
          avatarBytes: Uint8List.fromList([1]),
          fileName: '  ',
        ),
        throwsArgumentError,
      );
    });
  });
}
