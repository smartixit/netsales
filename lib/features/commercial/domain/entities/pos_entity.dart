import 'package:netsales/core/domain/value_object.dart';
import 'package:netsales/core/enums/pos_status.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/commercial/domain/value_objects/commercial_location.dart';

/// كيان نقطة البيع التجارية (POS Entity)
class PosEntity extends ValueObject {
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

  bool get hasPhoneNumber => posPhoneNumber.trim().isNotEmpty;

  String get displayPhone =>
      hasPhoneNumber ? posPhoneNumber.trim() : 'غير متوفر';

  bool get hasEmail => posEmail?.trim().isNotEmpty ?? false;

  String get displayEmail => hasEmail ? posEmail!.trim() : 'غير محدد';

  String get displayOwnerName =>
      ownerName != null && ownerName!.trim().isNotEmpty
      ? ownerName!.trim()
      : 'غير محدد';

  CommercialLocation get commercialLocation => CommercialLocation(
    governorate: governorate,
    directorate: directorate,
    address: posAddress,
  );

  String get displayAdministrativeArea =>
      commercialLocation.displayAdministrativeArea;

  String get displayAddress => commercialLocation.displayAddress;

  String get displayLocation => commercialLocation.displayLocation;

  DateTime? get parsedCreatedAt => DateTime.tryParse(createdAt ?? '');

  String get formattedCreatedAt => parsedCreatedAt != null
      ? DateFormatter.date(parsedCreatedAt!)
      : (createdAt?.trim().isNotEmpty ?? false
            ? createdAt!.trim()
            : 'غير متوفر');

  String? get formattedUpdatedAt {
    final rawValue = updatedAt?.trim() ?? '';
    if (rawValue.isEmpty) return null;
    final parsedValue = DateTime.tryParse(rawValue);
    return parsedValue != null ? DateFormatter.date(parsedValue) : rawValue;
  }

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
