import 'package:equatable/equatable.dart';
import 'package:netsales/core/enums/pos_status.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';

/// كيان نقطة البيع التجارية (POS Entity)
class PosEntity extends Equatable {
  const PosEntity({
    required this.posId,
    required this.ownerId,
    required this.posUuid,
    required this.posName,
    required this.posPhoneNumber,
    this.posEmail,
    this.posAddress,
    this.governorateId,
    this.directorateId,
    this.governorate,
    this.directorate,
    this.status,
    this.statusLabel,
    this.ownerName,
    this.posProfileLogoUrl,
    this.createdAt,
    this.updatedAt,
  });

  final int posId;
  final int ownerId;
  final String posUuid;
  final String posName;
  final String posPhoneNumber;
  final String? posEmail;
  final String? posAddress;
  final int? governorateId;
  final int? directorateId;
  final GovernorateEntity? governorate;
  final DirectorateEntity? directorate;
  final String? status;
  final String? statusLabel;
  final String? ownerName;
  final String? posProfileLogoUrl;
  final String? createdAt;
  final String? updatedAt;

  String get displayReference {
    if (posUuid.trim().isNotEmpty) {
      return posUuid.trim();
    }
    return '#$posId';
  }

  String get displayName =>
      posName.trim().isNotEmpty ? posName.trim() : 'نقطة بيع #$posId';

  String get displayPhone =>
      posPhoneNumber.trim().isNotEmpty ? posPhoneNumber.trim() : 'غير متوفر';

  String get displayOwnerName =>
      ownerName != null && ownerName!.trim().isNotEmpty
      ? ownerName!.trim()
      : 'غير محدد';

  String get displayLocation {
    final segments = <String>[
      if (governorate != null && governorate!.governorateName.trim().isNotEmpty)
        governorate!.governorateName.trim(),
      if (directorate != null && directorate!.directorateName.trim().isNotEmpty)
        directorate!.directorateName.trim(),
    ];
    final area = segments.join(' - ');
    final addr = posAddress?.trim();
    if (area.isNotEmpty && addr != null && addr.isNotEmpty) {
      return '$area ($addr)';
    }
    if (area.isNotEmpty) return area;
    if (addr != null && addr.isNotEmpty) return addr;
    return 'غير محدد';
  }

  DateTime? get parsedCreatedAt => DateTime.tryParse(createdAt ?? '');

  String get formattedCreatedAt => parsedCreatedAt != null
      ? DateFormatter.date(parsedCreatedAt!)
      : (createdAt ?? 'غير متوفر');

  PosStatus get typedStatus => PosStatus.fromWire(status);
  bool get isActive => typedStatus == PosStatus.active;

  @override
  List<Object?> get props => [
    posId,
    ownerId,
    posUuid,
    posName,
    posPhoneNumber,
    posEmail,
    posAddress,
    governorateId,
    directorateId,
    governorate,
    directorate,
    status,
    statusLabel,
    ownerName,
    posProfileLogoUrl,
    createdAt,
    updatedAt,
  ];
}
