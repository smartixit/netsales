import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/auth/domain/repositories/auth_repository.dart';
import 'package:netsales/features/auth/domain/usecases/get_directorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/get_governorates_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/create_network_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/create_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/update_network_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/update_pos_use_case.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_form_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_form_controller.dart';

const _governorate = GovernorateEntity(governorateId: 3, governorateName: 'إب');
const _directorate = DirectorateEntity(
  directorateId: 9,
  governorateId: 3,
  directorateName: 'الظهار',
);

const _pos = PosEntity(
  posId: 7,
  ownerId: 1,
  posUuid: 'POS-7',
  posName: 'نقطة الأمل',
  posPhoneNumber: '770000000',
  posAddress: 'شارع الحرية',
  governorateId: 3,
  directorateId: 9,
  governorate: _governorate,
  directorate: _directorate,
);

const _network = NetworkEntity(
  networkId: 5,
  ownerId: 1,
  networkName: 'شبكة النور',
  networkPhoneNumber: '771111111',
  networkAddress: 'شارع المستشفى',
  governorateId: 3,
  directorateId: 9,
  governorate: _governorate,
  directorate: _directorate,
);

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.governorates = const [],
    this.directorates = const [],
    this.failGovernorates = false,
    this.failDirectorates = false,
  });

  final List<GovernorateEntity> governorates;
  final List<DirectorateEntity> directorates;
  final bool failGovernorates;
  final bool failDirectorates;

  @override
  Future<List<GovernorateEntity>> getGovernorates() async {
    if (failGovernorates) {
      throw const AppException('تعذر تحميل المحافظات');
    }
    return governorates;
  }

  @override
  Future<List<DirectorateEntity>> getDirectorates(int governorateId) async {
    if (failDirectorates) {
      throw const AppException('تعذر تحميل المديريات');
    }
    return directorates
        .where((item) => item.governorateId == governorateId)
        .toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCommercialRepository implements CommercialRepository {
  _FakeCommercialRepository({this.pos, this.network});

  final PosEntity? pos;
  final NetworkEntity? network;
  int createCalls = 0;
  int updateCalls = 0;

  @override
  Future<PosEntity> getPosDetails(int posId) async => pos!;

  @override
  Future<NetworkEntity> getNetworkDetails(int networkId) async => network!;

  @override
  Future<PosEntity> createPos(Map<String, dynamic> payload) async {
    createCalls++;
    return pos!;
  }

  @override
  Future<PosEntity> updatePos(int posId, Map<String, dynamic> payload) async {
    updateCalls++;
    return pos!;
  }

  @override
  Future<NetworkEntity> createNetwork(Map<String, dynamic> payload) async {
    createCalls++;
    return network!;
  }

  @override
  Future<NetworkEntity> updateNetwork(
    int networkId,
    Map<String, dynamic> payload,
  ) async {
    updateCalls++;
    return network!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PosFormController _buildPosController({
  required _FakeAuthRepository auth,
  required _FakeCommercialRepository repo,
}) {
  return PosFormController(
    getGovernorates: GetGovernoratesUseCase(auth),
    getDirectorates: GetDirectoratesUseCase(auth),
    createPos: CreatePosUseCase(repo),
    updatePos: UpdatePosUseCase(repo),
    getPosDetails: GetPosDetailsUseCase(repo),
  );
}

NetworkFormController _buildNetworkController({
  required _FakeAuthRepository auth,
  required _FakeCommercialRepository repo,
}) {
  return NetworkFormController(
    getGovernorates: GetGovernoratesUseCase(auth),
    getDirectorates: GetDirectoratesUseCase(auth),
    createNetwork: CreateNetworkUseCase(repo),
    updateNetwork: UpdateNetworkUseCase(repo),
    getNetworkDetails: GetNetworkDetailsUseCase(repo),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
    Get.parameters = const {};
  });

  tearDown(Get.reset);

  group('PosFormController P0 correctness', () {
    test(
      'governorate load failure keeps the form usable instead of blocking it',
      () async {
        final controller = _buildPosController(
          auth: _FakeAuthRepository(failGovernorates: true),
          repo: _FakeCommercialRepository(pos: _pos),
        );

        controller.onInit();
        await pumpEventQueue();

        expect(controller.errorMessage.value, isNull);
        expect(controller.governoratesErrorMessage.value, isNotNull);
        expect(controller.isLoading.value, isFalse);
      },
    );

    test(
      'edit mode resolves location from the entity when reference lists fail',
      () async {
        Get.parameters = const {'id': '7'};
        final controller = _buildPosController(
          auth: _FakeAuthRepository(
            failGovernorates: true,
            failDirectorates: true,
          ),
          repo: _FakeCommercialRepository(pos: _pos),
        );

        controller.onInit();
        await pumpEventQueue();

        expect(controller.errorMessage.value, isNull);
        expect(controller.governoratesErrorMessage.value, isNotNull);
        expect(controller.selectedGovernorate.value, _governorate);
        expect(controller.selectedDirectorate.value, _directorate);
        expect(controller.governorates, contains(_governorate));
        expect(controller.directorates, contains(_directorate));
        expect(controller.nameController.text, 'نقطة الأمل');
        expect(controller.addressController.text, 'شارع الحرية');
      },
    );

    test(
      'edit mode selects matching reference entries when lists load',
      () async {
        Get.parameters = const {'id': '7'};
        final controller = _buildPosController(
          auth: _FakeAuthRepository(
            governorates: const [_governorate],
            directorates: const [_directorate],
          ),
          repo: _FakeCommercialRepository(pos: _pos),
        );

        controller.onInit();
        await pumpEventQueue();

        expect(controller.governoratesErrorMessage.value, isNull);
        expect(controller.directoratesErrorMessage.value, isNull);
        expect(controller.selectedGovernorate.value, _governorate);
        expect(controller.selectedDirectorate.value, _directorate);
      },
    );

    test(
      'save reports failure and never calls the API when the form is invalid',
      () async {
        final repo = _FakeCommercialRepository(pos: _pos);
        final controller = _buildPosController(
          auth: _FakeAuthRepository(),
          repo: repo,
        );

        controller.onInit();
        await pumpEventQueue();

        final saved = await controller.save();

        expect(saved, isFalse);
        expect(repo.createCalls, 0);
        expect(repo.updateCalls, 0);
        expect(controller.isSaving.value, isFalse);
      },
    );
  });

  group('NetworkFormController P0 correctness', () {
    test(
      'governorate load failure keeps the form usable instead of blocking it',
      () async {
        final controller = _buildNetworkController(
          auth: _FakeAuthRepository(failGovernorates: true),
          repo: _FakeCommercialRepository(network: _network),
        );

        controller.onInit();
        await pumpEventQueue();

        expect(controller.errorMessage.value, isNull);
        expect(controller.governoratesErrorMessage.value, isNotNull);
        expect(controller.isLoading.value, isFalse);
      },
    );

    test(
      'edit mode resolves location from the entity when reference lists fail',
      () async {
        Get.parameters = const {'id': '5'};
        final controller = _buildNetworkController(
          auth: _FakeAuthRepository(
            failGovernorates: true,
            failDirectorates: true,
          ),
          repo: _FakeCommercialRepository(network: _network),
        );

        controller.onInit();
        await pumpEventQueue();

        expect(controller.errorMessage.value, isNull);
        expect(controller.governoratesErrorMessage.value, isNotNull);
        expect(controller.selectedGovernorate.value, _governorate);
        expect(controller.selectedDirectorate.value, _directorate);
        expect(controller.nameController.text, 'شبكة النور');
        expect(controller.addressController.text, 'شارع المستشفى');
      },
    );

    test(
      'save reports failure and never calls the API when the form is invalid',
      () async {
        final repo = _FakeCommercialRepository(network: _network);
        final controller = _buildNetworkController(
          auth: _FakeAuthRepository(),
          repo: repo,
        );

        controller.onInit();
        await pumpEventQueue();

        final saved = await controller.save();

        expect(saved, isFalse);
        expect(repo.createCalls, 0);
        expect(repo.updateCalls, 0);
        expect(controller.isSaving.value, isFalse);
      },
    );
  });
}
