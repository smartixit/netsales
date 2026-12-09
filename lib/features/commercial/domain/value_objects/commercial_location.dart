import 'package:netsales/core/domain/value_object.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';

/// Value object responsible for presenting administrative and street location.
class CommercialLocation extends ValueObject {
  const CommercialLocation({
    this.governorate,
    this.directorate,
    this.address,
  });

  final GovernorateEntity? governorate;
  final DirectorateEntity? directorate;
  final String? address;

  String get administrativeArea {
    final segments = <String>[];
    final governorateName = governorate?.governorateName.trim();
    final directorateName = directorate?.directorateName.trim();

    if (governorateName != null && governorateName.isNotEmpty) {
      segments.add(governorateName);
    }
    if (directorateName != null && directorateName.isNotEmpty) {
      segments.add(directorateName);
    }

    return segments.join(' - ');
  }

  String get displayAdministrativeArea {
    final value = administrativeArea;
    return value.isEmpty ? 'غير محدد' : value;
  }

  String get displayAddress {
    final value = address?.trim() ?? '';
    return value.isEmpty ? 'غير محدد' : value;
  }

  String get displayLocation {
    final area = administrativeArea;
    final streetAddress = address?.trim() ?? '';

    if (area.isNotEmpty && streetAddress.isNotEmpty) {
      return '$area ($streetAddress)';
    }
    if (area.isNotEmpty) return area;
    if (streetAddress.isNotEmpty) return streetAddress;
    return 'غير محدد';
  }

  @override
  List<Object?> get props => [governorate, directorate, address];
}
