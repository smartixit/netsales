import 'package:netsales/core/domain/value_object.dart';
import 'package:netsales/core/enums/network_status.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/commercial/domain/value_objects/commercial_location.dart';

/// كيان مزود الشبكة التجاري (Network Entity)
class NetworkEntity extends ValueObject {
  const NetworkEntity({
    required this.networkId,
    required this.ownerId,
    required this.networkName,
    required this.networkPhoneNumber,
    this.networkUuid,
    this.networkEmail,
    this.networkAddress,
    this.governorateId,
    this.directorateId,
    this.governorate,
    this.directorate,
    this.status,
    this.statusLabel,
    this.ownerName,
    this.networkProfileLogoUrl,
    this.createdAt,
    this.updatedAt,
  });

  final int networkId;
  final int ownerId;
  final String networkName;
  final String networkPhoneNumber;
  final String? networkUuid;
  final String? networkEmail;
  final String? networkAddress;
  final int? governorateId;
  final int? directorateId;
  final GovernorateEntity? governorate;
  final DirectorateEntity? directorate;
  final String? status;
  final String? statusLabel;
  final String? ownerName;
  final String? networkProfileLogoUrl;
  final String? createdAt;
  final String? updatedAt;

  String get displayReference {
    if (networkUuid != null && networkUuid!.trim().isNotEmpty) {
      return networkUuid!.trim();
    }
    return '#$networkId';
  }

  String get displayName =>
      networkName.trim().isNotEmpty ? networkName.trim() : 'شبكة #$networkId';

  bool get hasPhoneNumber => networkPhoneNumber.trim().isNotEmpty;

  String get displayPhone =>
      hasPhoneNumber ? networkPhoneNumber.trim() : 'غير متوفر';

  bool get hasEmail => networkEmail?.trim().isNotEmpty ?? false;

  String get displayEmail => hasEmail ? networkEmail!.trim() : 'غير محدد';

  String get displayOwnerName =>
      ownerName != null && ownerName!.trim().isNotEmpty
      ? ownerName!.trim()
      : 'غير محدد';

  CommercialLocation get commercialLocation => CommercialLocation(
    governorate: governorate,
    directorate: directorate,
    address: networkAddress,
  );

  String get displayAdministrativeArea =>
      commercialLocation.displayAdministrativeArea;

  String get displayAddress => commercialLocation.displayAddress;

  String get displayLocation => commercialLocation.displayLocation;

  DateTime? get parsedCreatedAt => DateTime.tryParse(createdAt ?? '');

  String get formattedCreatedAt => parsedCreatedAt != null
      ? DateFormatter.dateTime(parsedCreatedAt!)
      : (createdAt?.trim().isNotEmpty ?? false
            ? createdAt!.trim()
            : 'غير متوفر');

  String? get formattedUpdatedAt {
    final rawValue = updatedAt?.trim() ?? '';
    if (rawValue.isEmpty) return null;
    final parsedValue = DateTime.tryParse(rawValue);
    return parsedValue != null ? DateFormatter.dateTime(parsedValue) : rawValue;
  }

  NetworkStatus get typedStatus => NetworkStatus.fromWire(status);
  bool get isActive => typedStatus == NetworkStatus.active;

  @override
  List<Object?> get props => [
    networkId,
    ownerId,
    networkUuid,
    networkName,
    networkPhoneNumber,
    networkEmail,
    networkAddress,
    governorateId,
    directorateId,
    governorate,
    directorate,
    status,
    statusLabel,
    ownerName,
    networkProfileLogoUrl,
    createdAt,
    updatedAt,
  ];
}
