import 'dart:typed_data';

import 'package:netsales/core/domain/value_object.dart';

/// معاملات تحديث الملف الشخصي.
class UpdateProfileParams extends ValueObject {
  const UpdateProfileParams({
    required this.userId,
    this.fullName,
    this.phoneNumber,
    this.email,
  });

  final int userId;
  final String? fullName;
  final String? phoneNumber;
  final String? email;

  @override
  List<Object?> get props => [userId, fullName, phoneNumber, email];
}

/// معاملات رفع الصورة الشخصية.
class UpdateAvatarParams extends ValueObject {
  UpdateAvatarParams({
    required this.userId,
    required Uint8List avatarBytes,
    required this.fileName,
  }) : _avatarBytes = Uint8List.fromList(avatarBytes) {
    if (_avatarBytes.isEmpty) {
      throw ArgumentError.value(
        avatarBytes,
        'avatarBytes',
        'Must not be empty.',
      );
    }
    if (fileName.trim().isEmpty) {
      throw ArgumentError.value(fileName, 'fileName', 'Must not be empty.');
    }
  }

  final int userId;
  final Uint8List _avatarBytes;
  final String fileName;

  Uint8List get avatarBytes => Uint8List.fromList(_avatarBytes);

  @override
  List<Object?> get props => [userId, _avatarBytes, fileName];
}
