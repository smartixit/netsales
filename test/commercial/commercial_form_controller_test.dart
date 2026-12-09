import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/core/routing/app_pages.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/auth/domain/repositories/auth_repository.dart';
import 'package:netsales/features/auth/presentation/controllers/administrative_location_state.dart';
import 'package:netsales/features/auth/presentation/widgets/forms/administrative_location_fields.dart';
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
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';

const _governorate = GovernorateEntity(governorateId: 3, governorateName: 'إب');
const _directorate = DirectorateEntity(
  directorateId: 9,
  governorateId: 3,
  directorateName: 'الظهار',
);
const _otherGovernorate = GovernorateEntity(
  governorateId: 4,
  governorateName: 'تعز',
);
const _otherDirectorate = DirectorateEntity(
  directorateId: 10,
  governorateId: 4,
  directorateName: 'المظفر',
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
  networkEmail: 'network@example.com',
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
    this.directoratesLoader,
  });

  final List<GovernorateEntity> governorates;
  final List<DirectorateEntity> directorates;
  bool failGovernorates;
  bool failDirectorates;
  final Future<List<DirectorateEntity>> Function(int governorateId)?
  directoratesLoader;

  @override
  Future<List<GovernorateEntity>> getGovernorates() async {
    if (failGovernorates) {
      throw const AppException('تعذر تحميل المحافظات');
    }
    return governorates;
  }

  @override
  Future<List<DirectorateEntity>> getDirectorates(int governorateId) async {
    if (directoratesLoader != null) {
      return directoratesLoader!(governorateId);
    }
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

  group('Commercial entity route result contracts', () {
    test('all Network/POS entity pages declare nullable bool results', () {
      const resultRoutes = [
        AppRoutes.networkEntityCreate,
        AppRoutes.networkEntityEdit,
        AppRoutes.networkEntityDetails,
        AppRoutes.posEntityCreate,
        AppRoutes.posEntityEdit,
        AppRoutes.posEntityDetails,
      ];

      for (final routeName in resultRoutes) {
        final route = AppPages.routes.singleWhere(
          (page) => page.name == routeName,
        );

        expect(
          route,
          isA<GetPage<bool?>>(),
          reason: '$routeName must declare its nullable bool result contract.',
        );
      }
    });
  });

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
        expect(controller.emailController.text, 'network@example.com');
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

  group('AdministrativeLocationState shared lifecycle', () {
    test('successful empty governorate and directorate responses remain empty, not errors', () async {
      final auth = _FakeAuthRepository();
      final state = AdministrativeLocationState(
        getGovernorates: GetGovernoratesUseCase(auth),
        getDirectorates: GetDirectoratesUseCase(auth),
      );

      await state.loadGovernorates();
      expect(state.governorates, isEmpty);
      expect(state.governoratesErrorMessage.value, isNull);
      expect(state.isLoadingGovernorates.value, isFalse);

      await state.onGovernorateChanged(_governorate);
      expect(state.directorates, isEmpty);
      expect(state.directoratesErrorMessage.value, isNull);
      expect(state.isLoadingDirectorates.value, isFalse);
      state.dispose();
    });

    test(
      'reference failure is represented in shared state and retry recovers',
      () async {
        final auth = _FakeAuthRepository(failGovernorates: true);
        final state = AdministrativeLocationState(
          getGovernorates: GetGovernoratesUseCase(auth),
          getDirectorates: GetDirectoratesUseCase(auth),
        );

        await state.loadGovernorates();
        expect(state.governoratesErrorMessage.value, isNotNull);
        expect(state.isLoadingGovernorates.value, isFalse);

        auth.failGovernorates = false;
        await state.retryGovernorates();
        expect(state.governoratesErrorMessage.value, isNull);
        expect(state.governorates, isEmpty);
        state.dispose();
      },
    );

    test(
      'governorate retry preserves a still-valid directorate selection',
      () async {
        final auth = _FakeAuthRepository(
          governorates: const [_governorate],
          directorates: const [_directorate],
        );
        final state = AdministrativeLocationState(
          getGovernorates: GetGovernoratesUseCase(auth),
          getDirectorates: GetDirectoratesUseCase(auth),
        );

        await state.loadGovernorates();
        await state.onGovernorateChanged(_governorate);
        state.onDirectorateChanged(_directorate);
        await state.retryGovernorates();

        expect(state.selectedGovernorate.value, _governorate);
        expect(state.selectedDirectorate.value, _directorate);
        expect(state.hasValidSelection, isTrue);
        state.dispose();
      },
    );

    test(
      'late directorate response from a previous governorate is ignored',
      () async {
        final firstRequest = Completer<List<DirectorateEntity>>();
        final secondRequest = Completer<List<DirectorateEntity>>();
        final auth = _FakeAuthRepository(
          directoratesLoader: (id) => id == _governorate.governorateId
              ? firstRequest.future
              : secondRequest.future,
        );
        final state = AdministrativeLocationState(
          getGovernorates: GetGovernoratesUseCase(auth),
          getDirectorates: GetDirectoratesUseCase(auth),
        );

        final first = state.onGovernorateChanged(_governorate);
        final second = state.onGovernorateChanged(_otherGovernorate);

        secondRequest.complete(const [_otherDirectorate]);
        await second;
        firstRequest.complete(const [_directorate]);
        await first;

        expect(state.selectedGovernorate.value, _otherGovernorate);
        expect(state.selectedDirectorate.value, isNull);
        expect(state.directorates, const [_otherDirectorate]);
        expect(state.isLoadingDirectorates.value, isFalse);
        state.dispose();
      },
    );
  });

  group('AdministrativeLocationFields presentation', () {
    testWidgets(
      'keeps both dropdowns visible and shows loading in their hints',
      (tester) async {
        final auth = _FakeAuthRepository();
        final state = AdministrativeLocationState(
          getGovernorates: GetGovernoratesUseCase(auth),
          getDirectorates: GetDirectoratesUseCase(auth),
        );
        state.isLoadingGovernorates.value = true;
        state.selectedGovernorate.value = _governorate;
        state.isLoadingDirectorates.value = true;

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => MaterialApp(
              home: Scaffold(
                body: Form(child: AdministrativeLocationFields(state: state)),
              ),
            ),
          ),
        );
        await tester.pump();

        final governorateDropdown = tester
            .widget<CustomDropdown<GovernorateEntity>>(
              find.byType(CustomDropdown<GovernorateEntity>),
            );
        final directorateDropdown = tester
            .widget<CustomDropdown<DirectorateEntity>>(
              find.byType(CustomDropdown<DirectorateEntity>),
            );

        expect(governorateDropdown.hint, 'جاري جلب المحافظات...');
        expect(governorateDropdown.enabled, isTrue);
        expect(directorateDropdown.hint, 'جاري جلب المديريات...');
        expect(directorateDropdown.enabled, isFalse);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomStateView &&
                widget.kind == CustomStateKind.loading,
          ),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
        state.dispose();
      },
    );

    testWidgets('shows a consistent empty state for both dependent lists', (
      tester,
    ) async {
      final auth = _FakeAuthRepository();
      final state = AdministrativeLocationState(
        getGovernorates: GetGovernoratesUseCase(auth),
        getDirectorates: GetDirectoratesUseCase(auth),
      );
      await state.loadGovernorates();

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            home: Scaffold(
              body: Form(child: AdministrativeLocationFields(state: state)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('لا توجد محافظات متاحة'), findsOneWidget);
      expect(find.text('اختر المحافظة أولاً'), findsOneWidget);
      expect(tester.takeException(), isNull);
      state.dispose();
    });

    testWidgets(
      'shows the standard empty state after selecting a governorate with no '
      'directorates',
      (tester) async {
        final auth = _FakeAuthRepository(governorates: const [_governorate]);
        final state = AdministrativeLocationState(
          getGovernorates: GetGovernoratesUseCase(auth),
          getDirectorates: GetDirectoratesUseCase(auth),
        );
        await state.loadGovernorates();
        await state.onGovernorateChanged(_governorate);

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => MaterialApp(
              home: Scaffold(
                body: Form(child: AdministrativeLocationFields(state: state)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('لا توجد مديريات لهذه المحافظة'), findsOneWidget);
        expect(find.text('إعادة تحميل'), findsOneWidget);
        expect(tester.takeException(), isNull);
        state.dispose();
      },
    );

    testWidgets(
      'shows the same inline error and retry affordance for governorates',
      (tester) async {
        final auth = _FakeAuthRepository(failGovernorates: true);
        final state = AdministrativeLocationState(
          getGovernorates: GetGovernoratesUseCase(auth),
          getDirectorates: GetDirectoratesUseCase(auth),
        );
        await state.loadGovernorates();

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => MaterialApp(
              home: Scaffold(
                body: Form(child: AdministrativeLocationFields(state: state)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomStateView &&
                widget.kind == CustomStateKind.error,
          ),
          findsOneWidget,
        );
        expect(find.text('إعادة المحاولة'), findsOneWidget);
        expect(tester.takeException(), isNull);

        auth.failGovernorates = false;
        await tester.tap(find.text('إعادة المحاولة'));
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomStateView &&
                widget.kind == CustomStateKind.error,
          ),
          findsNothing,
        );
        expect(find.text('لا توجد محافظات متاحة'), findsOneWidget);
        state.dispose();
      },
    );

    testWidgets(
      'shows and retries the directorate error using the same state presentation',
      (tester) async {
        final auth = _FakeAuthRepository(
          governorates: const [_governorate],
          failDirectorates: true,
        );
        final state = AdministrativeLocationState(
          getGovernorates: GetGovernoratesUseCase(auth),
          getDirectorates: GetDirectoratesUseCase(auth),
        );
        await state.loadGovernorates();
        await state.onGovernorateChanged(_governorate);

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => MaterialApp(
              home: Scaffold(
                body: Form(child: AdministrativeLocationFields(state: state)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomStateView &&
                widget.kind == CustomStateKind.error,
          ),
          findsOneWidget,
        );
        expect(find.text('إعادة المحاولة'), findsOneWidget);
        expect(tester.takeException(), isNull);

        auth.failDirectorates = false;
        await tester.tap(find.text('إعادة المحاولة'));
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is CustomStateView &&
                widget.kind == CustomStateKind.error,
          ),
          findsNothing,
        );
        expect(find.text('لا توجد مديريات لهذه المحافظة'), findsOneWidget);
        state.dispose();
      },
    );
  });
}
