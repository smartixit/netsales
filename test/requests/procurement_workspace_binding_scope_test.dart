import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/features/requests/presentation/bindings/network_procurement_review_binding.dart';
import 'package:netsales/features/requests/presentation/bindings/procurement_request_binding.dart';
import 'package:netsales/features/requests/presentation/controllers/network_procurement_review_controller.dart';
import 'package:netsales/features/requests/presentation/controllers/pos_procurement_orders_controller.dart';
import 'package:netsales/features/workspace/presentation/bindings/network_workspace_binding.dart';
import 'package:netsales/features/workspace/presentation/bindings/pos_workspace_binding.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(Get.reset);

  test(
    'shared request dependencies do not register a workspace controller',
    () {
      ProcurementRequestBinding().dependencies();

      expect(Get.isPrepared<NetworkProcurementReviewController>(), isFalse);
      expect(Get.isPrepared<PosProcurementOrdersController>(), isFalse);
    },
  );

  test('POS workspace registers the POS procurement controller only', () {
    PosWorkspaceBinding().dependencies();

    expect(Get.isPrepared<PosProcurementOrdersController>(), isTrue);
    expect(Get.isPrepared<NetworkProcurementReviewController>(), isFalse);
  });

  test('Network and POS workspaces keep separate procurement controllers', () {
    NetworkWorkspaceBinding().dependencies();
    PosWorkspaceBinding().dependencies();

    expect(Get.isPrepared<NetworkProcurementReviewController>(), isTrue);
    expect(Get.isPrepared<PosProcurementOrdersController>(), isTrue);
  });

  test(
    'network review binding registers its controller with shared dependencies',
    () {
      NetworkProcurementReviewBinding().dependencies();

      expect(Get.isPrepared<NetworkProcurementReviewController>(), isTrue);
      expect(Get.isPrepared<PosProcurementOrdersController>(), isFalse);
    },
  );
}
