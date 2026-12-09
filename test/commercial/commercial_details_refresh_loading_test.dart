import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/delete_network_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/delete_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_details_use_case.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_details_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_details_controller.dart';
import 'package:netsales/features/commercial/presentation/screens/network_details_screen.dart';
import 'package:netsales/features/commercial/presentation/screens/pos_details_screen.dart';
import 'package:netsales/features/commercial/presentation/widgets/network_details_content.dart';
import 'package:netsales/features/commercial/presentation/widgets/pos_details_content.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';

class _DetailsRepository implements CommercialRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildTestApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) => GetMaterialApp(
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  testWidgets(
    'shows the detail skeleton during network refresh when the entity is already loaded',
    (tester) async {
      final repository = _DetailsRepository();
      final controller = NetworkDetailsController(
        GetNetworkDetailsUseCase(repository),
        DeleteNetworkUseCase(repository),
      );
      Get.put<NetworkDetailsController>(controller);
      controller
        ..network.value = const NetworkEntity(
          networkId: 12,
          ownerId: 4,
          networkName: 'الشبكة الاختبارية',
          networkPhoneNumber: '771234567',
        )
        ..errorMessage.value = null
        ..isLoading.value = true;

      await tester.pumpWidget(_buildTestApp(const NetworkDetailsScreen()));
      await tester.pump();

      expect(find.byType(CustomStateSkeletonView), findsOneWidget);
      expect(find.byType(NetworkDetailsContent), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'shows the detail skeleton during POS refresh when the entity is already loaded',
    (tester) async {
      final repository = _DetailsRepository();
      final controller = PosDetailsController(
        GetPosDetailsUseCase(repository),
        DeletePosUseCase(repository),
      );
      Get.put<PosDetailsController>(controller);
      controller
        ..pos.value = const PosEntity(
          posId: 8,
          ownerId: 2,
          posUuid: 'POS-0008',
          posName: 'نقطة البيع الاختبارية',
          posPhoneNumber: '772345678',
        )
        ..errorMessage.value = null
        ..isLoading.value = true;

      await tester.pumpWidget(_buildTestApp(const PosDetailsScreen()));
      await tester.pump();

      expect(find.byType(CustomStateSkeletonView), findsOneWidget);
      expect(find.byType(PosDetailsContent), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
