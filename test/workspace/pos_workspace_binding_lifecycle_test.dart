import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_by_network_and_pos_use_case.dart';
import 'package:netsales/features/workspace/presentation/bindings/pos_workspace_binding.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(Get.reset);
  tearDown(Get.reset);

  test(
    'POS wallet use case can be recreated after its route-scoped instance is disposed',
    () {
      PosWorkspaceBinding().dependencies();

      final first = Get.find<GetPosWalletByNetworkAndPosUseCase>();
      expect(first, isA<GetPosWalletByNetworkAndPosUseCase>());

      expect(Get.delete<GetPosWalletByNetworkAndPosUseCase>(), isTrue);

      // PosWorkspaceController is retained with fenix and can be recreated
      // after a workspace route is removed. Its UseCase factory must have the
      // same lifecycle so the controller factory never points at a dead key.
      final recreated = Get.find<GetPosWalletByNetworkAndPosUseCase>();
      expect(recreated, isA<GetPosWalletByNetworkAndPosUseCase>());
      expect(recreated, isNot(same(first)));
    },
  );
}
