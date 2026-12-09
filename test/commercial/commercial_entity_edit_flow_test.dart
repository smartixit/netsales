import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/flows/commercial_entity_edit_flow.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_entity_picker_controller.dart';

class _PickerRepository implements CommercialRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PickerController extends WorkspaceEntityPickerController {
  _PickerController()
    : super(
        getMyNetworksUseCase: GetMyNetworksUseCase(_PickerRepository()),
        getMyPosUseCase: GetMyPosUseCase(_PickerRepository()),
      );

  int refreshCount = 0;
  bool? lastForceSkeleton;

  @override
  Future<void> loadEntities({bool forceSkeleton = false}) async {
    refreshCount++;
    lastForceSkeleton = forceSkeleton;
  }
}

void main() {
  tearDown(Get.reset);

  testWidgets(
    'starts the network detail reload as soon as the edit route returns saved',
    (tester) async {
      const network = NetworkEntity(
        networkId: 12,
        ownerId: 4,
        networkName: 'Test network',
        networkPhoneNumber: '700000001',
      );
      var detailReloadStarted = false;
      Future<bool>? editFlow;
      final pickerController = _PickerController();
      Get.put<WorkspaceEntityPickerController>(pickerController);

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/edit-flow-test',
          getPages: [
            GetPage<void>(
              name: '/edit-flow-test',
              page: () => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      editFlow = CommercialEntityEditFlow.openNetwork(
                        network,
                        onSaved: () async {
                          detailReloadStarted = true;
                        },
                      );
                    },
                    child: const Text('Open network edit'),
                  ),
                ),
              ),
            ),
            GetPage<void>(
              name: AppRoutes.networkEntityEdit.replaceFirst(':id', '12'),
              page: () => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    child: const Text('Save network'),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open network edit'));
      await tester.pumpAndSettle();
      expect(detailReloadStarted, isFalse);

      await tester.tap(find.text('Save network'));
      await tester.pumpAndSettle();
      await editFlow;

      expect(detailReloadStarted, isTrue);
      expect(pickerController.refreshCount, 1);
      expect(pickerController.lastForceSkeleton, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'starts the POS detail reload as soon as the edit route returns saved',
    (tester) async {
      const pos = PosEntity(
        posId: 8,
        ownerId: 2,
        posUuid: 'POS-0008',
        posName: 'Test POS',
        posPhoneNumber: '700000008',
      );
      var detailReloadStarted = false;
      Future<bool>? editFlow;
      final pickerController = _PickerController();
      Get.put<WorkspaceEntityPickerController>(pickerController);

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/edit-flow-test',
          getPages: [
            GetPage<void>(
              name: '/edit-flow-test',
              page: () => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      editFlow = CommercialEntityEditFlow.openPos(
                        pos,
                        onSaved: () async {
                          detailReloadStarted = true;
                        },
                      );
                    },
                    child: const Text('Open POS edit'),
                  ),
                ),
              ),
            ),
            GetPage<void>(
              name: AppRoutes.posEntityEdit.replaceFirst(':id', '8'),
              page: () => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    child: const Text('Save POS'),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open POS edit'));
      await tester.pumpAndSettle();
      expect(detailReloadStarted, isFalse);

      await tester.tap(find.text('Save POS'));
      await tester.pumpAndSettle();
      await editFlow;

      expect(detailReloadStarted, isTrue);
      expect(pickerController.refreshCount, 1);
      expect(pickerController.lastForceSkeleton, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
