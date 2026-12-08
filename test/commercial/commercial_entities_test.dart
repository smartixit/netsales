import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/core/enums/linking_challenge_status.dart';
import 'package:netsales/core/enums/network_status.dart';
import 'package:netsales/core/enums/pos_status.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/commercial/data/models/network_model.dart';
import 'package:netsales/features/commercial/data/models/pos_model.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_challenge_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';

void main() {
  group('Commercial Entities & Models Invariant Tests', () {
    test('NetworkEntity formats displayReference and getters accurately', () {
      const entityWithUuid = NetworkEntity(
        networkId: 10,
        ownerId: 1,
        networkUuid: 'NET-2026-UUID-1234',
        networkName: 'شبكة الأمل',
        networkPhoneNumber: '771234567',
        governorate: GovernorateEntity(
          governorateId: 1,
          governorateName: 'صنعاء',
        ),
        directorate: DirectorateEntity(
          directorateId: 1,
          governorateId: 1,
          directorateName: 'حدة',
        ),
        status: 'ACTIVE',

        networkAddress: 'شارع حدة',
      );

      expect(entityWithUuid.displayReference, equals('NET-2026-UUID-1234'));
      expect(entityWithUuid.displayName, equals('شبكة الأمل'));
      expect(entityWithUuid.displayPhone, equals('771234567'));
      expect(entityWithUuid.displayAdministrativeArea, equals('صنعاء - حدة'));
      expect(entityWithUuid.displayAddress, equals('شارع حدة'));
      expect(entityWithUuid.displayLocation, equals('صنعاء - حدة (شارع حدة)'));
      expect(entityWithUuid.typedStatus, equals(NetworkStatus.active));
      expect(entityWithUuid.isActive, isTrue);

      const entityWithoutUuid = NetworkEntity(
        networkId: 5,
        ownerId: 2,
        networkName: 'شبكة النور',
        networkPhoneNumber: '779876543',
        status: 'INACTIVE',
      );

      expect(entityWithoutUuid.displayReference, equals('#5'));
      expect(entityWithoutUuid.displayAdministrativeArea, equals('غير محدد'));
      expect(entityWithoutUuid.displayAddress, equals('غير محدد'));
      expect(entityWithoutUuid.displayLocation, equals('غير محدد'));
      expect(entityWithoutUuid.isActive, isFalse);
    });

    test('PosEntity preserves raw UUID without truncation', () {
      const pos = PosEntity(
        posId: 25,
        ownerId: 3,
        posUuid: 'POS-2026-LONG-SOVEREIGN-UUID-98765',
        posName: 'نقطة بيع النصر',
        posPhoneNumber: '773333333',
        status: 'ACTIVE',
      );

      expect(
        pos.displayReference,
        equals('POS-2026-LONG-SOVEREIGN-UUID-98765'),
      );
      expect(pos.displayName, equals('نقطة بيع النصر'));
      expect(pos.typedStatus, equals(PosStatus.active));
      expect(pos.isActive, isTrue);
    });

    test('PosEntity formats administrative area and address consistently', () {
      const pos = PosEntity(
        posId: 26,
        ownerId: 3,
        posUuid: 'POS-LOCATION-26',
        posName: 'نقطة بيع الموقع',
        posPhoneNumber: '773333334',
        posAddress: '  شارع المنصورة  ',
        governorate: GovernorateEntity(
          governorateId: 3,
          governorateName: 'عدن',
        ),
        directorate: DirectorateEntity(
          directorateId: 4,
          governorateId: 3,
          directorateName: 'المنصورة',
        ),
      );

      expect(pos.displayAdministrativeArea, equals('عدن - المنصورة'));
      expect(pos.displayAdministrativeArea, equals('شارع المنصورة'));
      expect(
        pos.displayAdministrativeArea,
        equals('عدن - المنصورة (شارع المنصورة)'),
      );

      const unresolvedPos = PosEntity(
        posId: 27,
        ownerId: 3,
        posUuid: 'POS-LOCATION-27',
        posName: 'نقطة بلا علاقات جغرافية محملة',
        posPhoneNumber: '773333335',
        governorateId: 3,
        directorateId: 4,
        posAddress: '   ',
      );

      expect(unresolvedPos.displayAdministrativeArea, equals('غير محدد'));
      expect(unresolvedPos.displayAdministrativeArea, equals('غير محدد'));
      expect(unresolvedPos.displayAdministrativeArea, equals('غير محدد'));
    });

    test('NetworkPosLinkEntity resolves both partner names and getters', () {
      const link = NetworkPosLinkEntity(
        networkPosId: 100,
        networkId: 1,
        posId: 2,
        status: true,
        createdAt: '2026-05-15T10:00:00Z',
        network: NetworkEntity(
          networkId: 1,
          ownerId: 10,
          networkUuid: 'NET-UUID-01',
          networkName: 'شبكة الجنوب',
          networkPhoneNumber: '771111111',
        ),
        pos: PosEntity(
          posId: 2,
          ownerId: 20,
          posUuid: 'POS-UUID-02',
          posName: 'مركز المدينة',
          posPhoneNumber: '772222222',
        ),
      );

      expect(link.isActive, isTrue);
      expect(link.displayNetworkName, equals('شبكة الجنوب'));
      expect(link.displayNetworkReference, equals('NET-UUID-01'));
      expect(link.displayPosName, equals('مركز المدينة'));
      expect(link.displayPosReference, equals('POS-UUID-02'));
      expect(link.networkPhone, equals('771111111'));
      expect(link.posPhone, equals('772222222'));
      expect(link.formattedLinkedDate, isNotEmpty);
    });

    test('NetworkPosLinkChallengeEntity parses statuses correctly', () {
      const pendingChallenge = NetworkPosLinkChallengeEntity(
        challengeId: 1,
        challengeUuid: 'CHALLENGE-UUID-001',
        payload: 'NETSALES:LINK:001',
        networkId: 1,
        posId: 2,
        status: 'PENDING',
      );

      expect(pendingChallenge.isPending, isTrue);
      expect(pendingChallenge.isConsumed, isFalse);
      expect(pendingChallenge.isRevoked, isFalse);
      expect(
        pendingChallenge.typedStatus,
        equals(LinkingChallengeStatus.pending),
      );
    });

    test('NetworkModel fromJson and toJson serialization', () {
      final json = {
        'network_id': 10,
        'owner_id': 1,
        'network_uuid': 'NET-UUID-10',
        'network_name': 'شبكة الرواد',
        'network_phone_number': '770000000',
        'status': 'ACTIVE',
        'status_label': 'نشط',
        'created_at': '2026-01-01',
      };

      final model = NetworkModel.fromJson(json);
      expect(model.networkId, equals(10));
      expect(model.networkUuid, equals('NET-UUID-10'));
      expect(model.networkName, equals('شبكة الرواد'));

      final backToJson = model.toJson();
      expect(backToJson['network_id'], equals(10));
      expect(backToJson['network_uuid'], equals('NET-UUID-10'));

      final locatedModel = NetworkModel.fromJson({
        ...json,
        'network_address': 'شارع التحرير',
        'governorate_id': 1,
        'directorate_id': 2,
        'governorate': {'governorate_id': 1, 'governorate_name': 'صنعاء'},
        'directorate': {
          'directorate_id': 2,
          'governorate_id': 1,
          'directorate_name': 'التحرير',
        },
      });
      final locatedJson = locatedModel.toJson();
      expect(locatedJson['governorate'], isA<Map<String, dynamic>>());
      expect(locatedJson['directorate'], isA<Map<String, dynamic>>());
      final restored = NetworkModel.fromJson(locatedJson);
      expect(restored.governorate?.governorateName, 'صنعاء');
      expect(restored.directorate?.directorateName, 'التحرير');
      expect(restored.displayAdministrativeArea, 'صنعاء - التحرير');
      expect(restored.displayAddress, 'شارع التحرير');
      expect(restored.displayLocation, 'صنعاء - التحرير (شارع التحرير)');
    });

    test('PosModel fromJson and toJson serialization', () {
      final json = {
        'pos_id': 20,
        'owner_id': 2,
        'pos_uuid': 'POS-UUID-20',
        'pos_name': 'نقطة المجد',
        'pos_phone_number': '778888888',
        'status': 'ACTIVE',
        'status_label': 'نشط',
      };

      final model = PosModel.fromJson(json);
      expect(model.posId, equals(20));
      expect(model.posUuid, equals('POS-UUID-20'));
      expect(model.posName, equals('نقطة المجد'));

      final backToJson = model.toJson();
      expect(backToJson['pos_id'], equals(20));
      expect(backToJson['pos_uuid'], equals('POS-UUID-20'));

      final locatedModel = PosModel.fromJson({
        ...json,
        'pos_address': 'شارع المنصورة',
        'governorate_id': 3,
        'directorate_id': 4,
        'governorate': {'governorate_id': 3, 'governorate_name': 'عدن'},
        'directorate': {
          'directorate_id': 4,
          'governorate_id': 3,
          'directorate_name': 'المنصورة',
        },
      });
      final locatedJson = locatedModel.toJson();
      expect(locatedJson['governorate'], isA<Map<String, dynamic>>());
      expect(locatedJson['directorate'], isA<Map<String, dynamic>>());
      final restored = PosModel.fromJson(locatedJson);
      expect(restored.governorate?.governorateName, 'عدن');
      expect(restored.directorate?.directorateName, 'المنصورة');
      expect(restored.displayAdministrativeArea, 'عدن - المنصورة');
      expect(restored.displayAdministrativeArea, 'شارع المنصورة');
      expect(
        restored.displayAdministrativeArea,
        'عدن - المنصورة (شارع المنصورة)',
      );
    });

    test('PaginatedList handles items and cursors accurately', () {
      final page = PaginatedList<NetworkPosLinkEntity>(
        items: const [
          NetworkPosLinkEntity(
            networkPosId: 1,
            networkId: 10,
            posId: 20,
            status: true,
          ),
        ],
        nextCursor: 'cursor-abc',
        prevCursor: null,
      );

      expect(page.hasMore, isTrue);
      expect(page.length, equals(1));
      expect(page.nextCursor, equals('cursor-abc'));
    });
  });
}
