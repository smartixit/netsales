import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_effective_gateway_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_test_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_provider_global_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';
import 'package:netsales/features/sms_settings/domain/usecases/get_sms_network_settings_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/get_sms_settings_overview_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/test_sms_network_gateway_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_network_settings_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_provider_global_use_case.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_gateway_advanced_settings_section.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_network_tile.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_settings_switch_tile.dart';
import 'package:netsales/widgets/inputs/custom_switch.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_settings_controller.dart';

class _SmsSettingsRepository implements SmsSettingsRepository {
  SmsSettingsOverviewEntity overview = _overview();
  SmsNetworkSettingsEntity settings = _networkSettings();

  Completer<SmsSettingsOverviewEntity>? nextOverview;
  Completer<SmsProviderGlobalUpdateResultEntity>? nextGlobalUpdate;
  Completer<SmsNetworkSettingsUpdateResultEntity>? nextNetworkUpdate;

  int globalUpdateCalls = 0;
  int gatewayTestCalls = 0;
  int overviewCalls = 0;
  final List<SmsNetworkSettingsUpdateEntity> networkUpdates = [];

  @override
  Future<SmsSettingsOverviewEntity> getOverview() {
    overviewCalls++;
    final pending = nextOverview;
    if (pending != null) {
      nextOverview = null;
      return pending.future;
    }
    return Future.value(overview);
  }

  @override
  Future<SmsProviderGlobalUpdateResultEntity> updateProviderGlobal(
    bool enabled,
  ) {
    globalUpdateCalls++;
    final pending = nextGlobalUpdate;
    if (pending != null) {
      nextGlobalUpdate = null;
      return pending.future;
    }
    return Future.value(
      SmsProviderGlobalUpdateResultEntity(
        enabled: enabled,
        updatedNetworks: 1,
        message: 'global update completed',
      ),
    );
  }

  @override
  Future<SmsNetworkSettingsEntity> getNetworkSettings(int networkId) {
    return Future.value(settings);
  }

  @override
  Future<SmsNetworkSettingsUpdateResultEntity> updateNetworkSettings(
    int networkId,
    SmsNetworkSettingsUpdateEntity update,
  ) {
    networkUpdates.add(update);
    final pending = nextNetworkUpdate;
    if (pending != null) {
      nextNetworkUpdate = null;
      return pending.future;
    }
    return Future.value(
      SmsNetworkSettingsUpdateResultEntity(
        settings: settings,
        message: 'network settings updated',
      ),
    );
  }

  @override
  Future<SmsGatewayTestResultEntity> testGateway(
    int networkId,
    String phoneNumber,
  ) {
    gatewayTestCalls++;
    return Future.value(
      SmsGatewayTestResultEntity(
        networkId: networkId,
        phoneNumber: phoneNumber,
        sent: true,
        message: 'test message sent',
      ),
    );
  }
}

SmsSettingsOverviewEntity _overview({
  bool networkEnabled = true,
  bool providerEnabled = true,
}) => SmsSettingsOverviewEntity(
  platformSmsEnabled: true,
  providerEnabled: providerEnabled,
  networks: [
    SmsNetworkEntity(
      networkId: 7,
      name: 'Network 7',
      status: 'ACTIVE',
      isActive: true,
      isEnabled: networkEnabled,
      hasEnabledTypes: true,
      effectiveEnabled: networkEnabled && providerEnabled,
      useCustomGateway: true,
    ),
  ],
);

SmsNetworkSettingsEntity _networkSettings({
  bool expenseNotifications = true,
  bool useCustomGateway = true,
  int simNumber = 1,
  bool skipPhoneValidation = false,
  int deviceActiveWithin = 0,
  SmsGatewaySettingsEntity? customGateway,
}) => SmsNetworkSettingsEntity(
  networkId: 7,
  networkName: 'Network 7',
  status: 'ACTIVE',
  isNetworkActive: true,
  platformSmsEnabled: true,
  effectiveEnabled: true,
  isEnabled: true,
  useCustomGateway: useCustomGateway,
  messageTypes: {
    SmsMessagePreference.receipt: true,
    SmsMessagePreference.payment: true,
    SmsMessagePreference.posWithdraw: false,
    SmsMessagePreference.expense: expenseNotifications,
    SmsMessagePreference.saleInvoice: false,
    SmsMessagePreference.voucherRequest: false,
    SmsMessagePreference.lowBalance: false,
    SmsMessagePreference.dailySummary: false,
    SmsMessagePreference.monthlySummary: false,
  },
  customGateway:
      customGateway ??
      SmsGatewaySettingsEntity(
        serverType: 'cloud',
        baseUrl: 'https://gateway.example',
        authType: 'bearer',
        hasApiToken: true,
        hasRefreshToken: false,
        username: null,
        hasPassword: false,
        deviceId: 'device-7',
        simNumber: simNumber,
        skipPhoneValidation: skipPhoneValidation,
        deviceActiveWithin: deviceActiveWithin,
      ),
  effectiveGateway: const SmsEffectiveGatewayEntity(
    serverType: 'cloud',
    baseUrl: 'https://gateway.example',
    authType: 'bearer',
    deviceId: 'device-7',
    simNumber: 1,
    isCustom: true,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SmsSettingsController', () {
    late _SmsSettingsRepository repository;
    late SmsSettingsController controller;

    setUp(() {
      repository = _SmsSettingsRepository();
      controller = SmsSettingsController(
        getOverviewUseCase: GetSmsSettingsOverviewUseCase(repository),
        updateProviderGlobalUseCase: UpdateSmsProviderGlobalUseCase(repository),
        updateNetworkSettingsUseCase: UpdateSmsNetworkSettingsUseCase(
          repository,
        ),
      );
    });

    tearDown(() {
      controller.onClose();
    });

    test(
      'enables only the network section shimmer during pull-to-refresh',
      () async {
        await controller.loadOverview();
        expect(controller.overview.value, isNotNull);
        expect(controller.isRefreshingNetworks.value, isFalse);

        final pendingRefresh = Completer<SmsSettingsOverviewEntity>();
        repository.nextOverview = pendingRefresh;

        final refresh = controller.loadOverview(showNetworkSkeleton: true);

        expect(controller.isLoading.value, isTrue);
        expect(controller.isRefreshingNetworks.value, isTrue);
        expect(controller.overview.value, isNotNull);

        pendingRefresh.complete(_overview());
        await refresh;

        expect(controller.isRefreshingNetworks.value, isFalse);
        expect(controller.isLoading.value, isFalse);
        expect(controller.overview.value?.networks, hasLength(1));
      },
    );

    test('preserves the last overview snapshot when a refresh fails', () async {
      await controller.loadOverview();
      final previousOverview = controller.overview.value;
      final pendingRefresh = Completer<SmsSettingsOverviewEntity>();
      repository.nextOverview = pendingRefresh;

      final refresh = controller.loadOverview();

      expect(controller.isLoading.value, isTrue);
      expect(controller.overview.value, same(previousOverview));

      pendingRefresh.completeError(Exception('simulated overview failure'));
      await refresh;

      expect(controller.isLoading.value, isFalse);
      expect(controller.overview.value, same(previousOverview));
      expect(controller.errorMessage.value, isNotNull);
      expect(controller.canMutateOverview, isFalse);

      await controller.toggleNetwork(7, false);
      expect(repository.networkUpdates, isEmpty);
    });

    test('locks provider-wide switches until the mutation finishes', () async {
      await controller.loadOverview();
      final pendingUpdate = Completer<SmsProviderGlobalUpdateResultEntity>();
      repository.nextGlobalUpdate = pendingUpdate;

      final first = controller.toggleProviderGlobal(false);
      expect(controller.isMutating.value, isTrue);

      await controller.toggleProviderGlobal(true);
      await Future<void>.delayed(Duration.zero);
      expect(repository.globalUpdateCalls, 1);

      pendingUpdate.complete(
        const SmsProviderGlobalUpdateResultEntity(
          enabled: false,
          updatedNetworks: 1,
          message: 'API global update message',
        ),
      );
      await first;

      expect(controller.isMutating.value, isFalse);
      expect(controller.overview.value, isNotNull);
    });

    test(
      'locks network-row mutations with one shared operation guard',
      () async {
        await controller.loadOverview();
        final pendingUpdate = Completer<SmsNetworkSettingsUpdateResultEntity>();
        repository.nextNetworkUpdate = pendingUpdate;

        final first = controller.toggleNetwork(7, false);
        expect(controller.isMutating.value, isTrue);

        await controller.toggleNetwork(7, true);
        await Future<void>.delayed(Duration.zero);

        expect(repository.networkUpdates, hasLength(1));
        expect(repository.networkUpdates.single.isEnabled, isFalse);

        pendingUpdate.complete(
          SmsNetworkSettingsUpdateResultEntity(
            settings: _networkSettings(),
            message: 'API row update message',
          ),
        );
        await first;

        expect(controller.isMutating.value, isFalse);
        expect(repository.networkUpdates, hasLength(1));
      },
    );
  });

  group('SmsNetworkSettingsController', () {
    late _SmsSettingsRepository repository;
    late SmsNetworkSettingsController controller;

    setUp(() {
      repository = _SmsSettingsRepository();
      controller = SmsNetworkSettingsController(
        networkId: 7,
        getSettingsUseCase: GetSmsNetworkSettingsUseCase(repository),
        updateSettingsUseCase: UpdateSmsNetworkSettingsUseCase(repository),
        testGatewayUseCase: TestSmsNetworkGatewayUseCase(repository),
      );
    });

    tearDown(() {
      controller.onClose();
    });

    test('uses typed preferences and rejects repeated mutations', () async {
      await controller.loadSettings();
      final pendingUpdate = Completer<SmsNetworkSettingsUpdateResultEntity>();
      repository.nextNetworkUpdate = pendingUpdate;

      final first = controller.updateMessagePreference(
        SmsMessagePreference.expense,
        false,
      );

      expect(controller.isMutating.value, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(repository.networkUpdates, hasLength(1));
      expect(
        repository.networkUpdates.single.messagePreference,
        SmsMessagePreference.expense,
      );
      expect(
        repository.networkUpdates.single.messagePreferenceEnabled,
        isFalse,
      );

      final duplicate = await controller.updateNetworkEnabled(false);
      expect(duplicate, isFalse);
      expect(repository.networkUpdates, hasLength(1));

      pendingUpdate.complete(
        SmsNetworkSettingsUpdateResultEntity(
          settings: _networkSettings(expenseNotifications: false),
          message: 'API network update message',
        ),
      );

      expect(await first, isTrue);
      expect(controller.isMutating.value, isFalse);
      expect(controller.isSaving.value, isFalse);
      expect(
        controller.settings.value?.messageTypes[SmsMessagePreference.expense],
        isFalse,
      );
    });

    testWidgets('keeps the SIM selector ordered from left to right in RTL', (
      tester,
    ) async {
      await controller.loadSettings();

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            theme: AppThemes.light,
            home: Scaffold(
              body: Directionality(
                textDirection: TextDirection.rtl,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SmsGatewayAdvancedSettingsSection(
                      controller: controller,
                      enabled: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final simOneCenter = tester.getCenter(find.text('SIM 1'));
      final simThreeCenter = tester.getCenter(find.text('SIM 3'));
      expect(simOneCenter.dx, lessThan(simThreeCenter.dx));

      await tester.tap(find.text('SIM 3'));
      await tester.pumpAndSettle();

      expect(controller.simNumber.value, 3);
      expect(controller.isGatewayDirty.value, isTrue);
    });

    test(
      'blocks gateway testing while gateway form changes are unsaved',
      () async {
        await controller.loadSettings();
        expect(controller.canTestGateway, isTrue);
        expect(controller.isGatewayDirty.value, isFalse);

        controller.phoneController.text = '777123456';
        controller.baseUrlController.text = 'https://draft-gateway.example';

        expect(controller.isGatewayDirty.value, isTrue);
        expect(controller.canTestGateway, isFalse);

        await controller.testGateway();

        expect(repository.gatewayTestCalls, 0);
        expect(
          controller.baseUrlController.text,
          'https://draft-gateway.example',
        );

        controller.baseUrlController.text = 'https://gateway.example';

        expect(controller.isGatewayDirty.value, isFalse);
        expect(controller.canTestGateway, isTrue);
      },
    );

    test(
      'blocks gateway testing when persisted custom credentials are incomplete',
      () async {
        repository.settings = _networkSettings(
          customGateway: const SmsGatewaySettingsEntity(
            serverType: 'cloud',
            baseUrl: 'https://gateway.example',
            authType: 'bearer',
            hasApiToken: false,
            hasRefreshToken: false,
            username: 'saved-user',
            hasPassword: false,
            deviceId: 'device-7',
            simNumber: 1,
            skipPhoneValidation: false,
            deviceActiveWithin: 0,
          ),
        );

        await controller.loadSettings();

        expect(controller.isGatewayDirty.value, isFalse);
        expect(controller.canTestGateway, isFalse);

        controller.phoneController.text = '777123456';
        await controller.testGateway();

        expect(repository.gatewayTestCalls, 0);
      },
    );

    test(
      'keeps an unsaved gateway draft when another SMS setting is updated',
      () async {
        await controller.loadSettings();
        controller.baseUrlController.text = 'https://draft-gateway.example';

        expect(controller.isGatewayDirty.value, isTrue);

        final updated = await controller.updateMessagePreference(
          SmsMessagePreference.expense,
          false,
        );

        expect(updated, isTrue);
        expect(
          controller.baseUrlController.text,
          'https://draft-gateway.example',
        );
        expect(controller.isGatewayDirty.value, isTrue);
        expect(controller.canTestGateway, isFalse);
      },
    );

    testWidgets(
      'marks gateway changes saved only after a successful update response',
      (tester) async {
        await controller.loadSettings();
        await tester.pumpWidget(
          MaterialApp(
            home: Form(
              key: controller.gatewayFormKey,
              child: const SizedBox.shrink(),
            ),
          ),
        );

        controller.baseUrlController.text = 'https://saved-gateway.example';
        repository.settings = _networkSettings(
          customGateway: const SmsGatewaySettingsEntity(
            serverType: 'cloud',
            baseUrl: 'https://saved-gateway.example',
            authType: 'bearer',
            hasApiToken: true,
            hasRefreshToken: false,
            username: null,
            hasPassword: false,
            deviceId: 'device-7',
            simNumber: 1,
            skipPhoneValidation: false,
            deviceActiveWithin: 0,
          ),
        );

        expect(controller.isGatewayDirty.value, isTrue);
        expect(controller.canTestGateway, isFalse);

        await controller.saveGateway();

        expect(repository.networkUpdates, hasLength(1));
        expect(
          repository.networkUpdates.single.gateway?.baseUrl,
          'https://saved-gateway.example',
        );
        expect(
          controller.baseUrlController.text,
          'https://saved-gateway.example',
        );
        expect(controller.isGatewayDirty.value, isFalse);
        expect(controller.canTestGateway, isTrue);
      },
    );

    testWidgets(
      'persists advanced gateway values and synchronizes only the saved response',
      (tester) async {
        await controller.loadSettings();
        await tester.pumpWidget(
          MaterialApp(
            home: Form(
              key: controller.gatewayFormKey,
              child: const SizedBox.shrink(),
            ),
          ),
        );

        controller.setSimNumber(3);
        controller.setSkipPhoneValidation(true);
        controller.setDeviceActiveWithin(24);

        expect(controller.isGatewayDirty.value, isTrue);
        expect(controller.canTestGateway, isFalse);

        // Simulate the authoritative response returned after the server saves.
        repository.settings = _networkSettings(
          simNumber: 3,
          skipPhoneValidation: true,
          deviceActiveWithin: 24,
        );

        await controller.saveGateway();

        final savedGateway = repository.networkUpdates.single.gateway;
        expect(savedGateway?.simNumber, 3);
        expect(savedGateway?.skipPhoneValidation, isTrue);
        expect(savedGateway?.deviceActiveWithin, 24);
        expect(controller.simNumber.value, 3);
        expect(controller.skipPhoneValidation.value, isTrue);
        expect(controller.deviceActiveWithin.value, 24);
        expect(controller.isGatewayDirty.value, isFalse);
        expect(controller.canTestGateway, isTrue);
      },
    );

    testWidgets(
      'keeps gateway testing blocked when saving edited settings fails',
      (tester) async {
        await controller.loadSettings();
        await tester.pumpWidget(
          MaterialApp(
            home: Form(
              key: controller.gatewayFormKey,
              child: const SizedBox.shrink(),
            ),
          ),
        );

        controller.phoneController.text = '777123456';
        controller.baseUrlController.text = 'https://unsaved-gateway.example';
        final pendingSave = Completer<SmsNetworkSettingsUpdateResultEntity>();
        repository.nextNetworkUpdate = pendingSave;

        final save = controller.saveGateway();
        await Future<void>.delayed(Duration.zero);

        expect(controller.isMutating.value, isTrue);
        expect(controller.isGatewayDirty.value, isTrue);
        expect(controller.canTestGateway, isFalse);

        pendingSave.completeError(Exception('simulated save failure'));
        await save;

        expect(controller.isMutating.value, isFalse);
        expect(controller.isGatewayDirty.value, isTrue);
        expect(controller.canTestGateway, isFalse);

        await controller.testGateway();
        expect(repository.gatewayTestCalls, 0);
      },
    );
  });

  group('SMS overview navigation synchronization', () {
    late _SmsSettingsRepository repository;
    late SmsSettingsController controller;

    setUp(() {
      Get.testMode = false;
      Get.reset();
      repository = _SmsSettingsRepository();
      controller = SmsSettingsController(
        getOverviewUseCase: GetSmsSettingsOverviewUseCase(repository),
        updateProviderGlobalUseCase: UpdateSmsProviderGlobalUseCase(repository),
        updateNetworkSettingsUseCase: UpdateSmsNetworkSettingsUseCase(
          repository,
        ),
      );
      Get.put<SmsSettingsController>(controller);
    });

    tearDown(() {
      Get.reset();
      Get.testMode = false;
    });

    testWidgets(
      'reloads authoritative network and provider states after returning from details',
      (tester) async {
        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => GetMaterialApp(
              initialRoute: AppRoutes.smsSettings,
              getPages: [
                GetPage(
                  name: AppRoutes.smsSettings,
                  page: () =>
                      _SmsOverviewNavigationHarness(controller: controller),
                ),
                GetPage(
                  name: AppRoutes.smsSettingsNetworkRoute,
                  page: () => _SmsNetworkDetailsReturnHarness(
                    onSaveAndReturn: () {
                      repository.overview = _overview(
                        networkEnabled: false,
                        providerEnabled: false,
                      );
                      Get.back<void>();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(repository.overviewCalls, 1);
        expect(find.byType(CustomSwitch), findsNWidgets(2));
        var renderedSwitches = tester
            .widgetList<CustomSwitch>(find.byType(CustomSwitch))
            .toList();
        expect(renderedSwitches[0].value, isTrue);
        expect(renderedSwitches[1].value, isTrue);

        final pendingOverview = Completer<SmsSettingsOverviewEntity>();
        repository.nextOverview = pendingOverview;

        await tester.tap(find.text('Open network settings'));
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.smsSettingsNetwork(7));

        await tester.tap(find.text('Save and return'));
        await tester.pumpAndSettle();

        expect(repository.overviewCalls, 2);
        expect(controller.isLoading.value, isTrue);
        expect(controller.isRefreshingNetworks.value, isFalse);
        // Keep the previously rendered state until the authoritative response
        // arrives; do not replace the whole overview with a loading skeleton.
        expect(controller.overview.value?.networks.single.isEnabled, isTrue);
        renderedSwitches = tester
            .widgetList<CustomSwitch>(find.byType(CustomSwitch))
            .toList();
        expect(renderedSwitches[0].value, isTrue);
        expect(renderedSwitches[1].value, isTrue);
        expect(renderedSwitches.every((element) => !element.enabled), isTrue);

        pendingOverview.complete(repository.overview);
        await tester.pumpAndSettle();

        expect(controller.isLoading.value, isFalse);
        expect(controller.overview.value?.networks.single.isEnabled, isFalse);
        expect(controller.overview.value?.providerEnabled, isFalse);
        renderedSwitches = tester
            .widgetList<CustomSwitch>(find.byType(CustomSwitch))
            .toList();
        expect(renderedSwitches[0].value, isFalse);
        expect(renderedSwitches[1].value, isFalse);
        expect(renderedSwitches.every((element) => element.enabled), isTrue);
      },
    );
  });
}

class _SmsOverviewNavigationHarness extends StatelessWidget {
  const _SmsOverviewNavigationHarness({required this.controller});

  final SmsSettingsController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Obx(() {
            final overview = controller.overview.value;
            if (overview == null) return const Text('Loading');
            return Column(
              children: [
                SmsSettingsSwitchTile(
                  title: 'تفعيل الرسائل لجميع شبكاتك',
                  value: overview.providerEnabled,
                  enabled:
                      !controller.isLoading.value &&
                      !controller.isMutating.value &&
                      overview.networks.isNotEmpty,
                  onChanged: controller.toggleProviderGlobal,
                ),
                SmsNetworkTile(
                  network: overview.networks.single,
                  platformSmsEnabled: overview.platformSmsEnabled,
                  isUpdating:
                      controller.isLoading.value || controller.isMutating.value,
                  onTap: () => controller.openNetwork(7),
                  onChanged: (value) => controller.toggleNetwork(7, value),
                ),
              ],
            );
          }),
          ElevatedButton(
            onPressed: () => controller.openNetwork(7),
            child: const Text('Open network settings'),
          ),
        ],
      ),
    );
  }
}

class _SmsNetworkDetailsReturnHarness extends StatelessWidget {
  const _SmsNetworkDetailsReturnHarness({required this.onSaveAndReturn});

  final VoidCallback onSaveAndReturn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: onSaveAndReturn,
          child: const Text('Save and return'),
        ),
      ),
    );
  }
}
