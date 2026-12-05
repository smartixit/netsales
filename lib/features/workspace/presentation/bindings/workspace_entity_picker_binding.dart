import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/commercial/presentation/bindings/commercial_binding.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_entity_picker_controller.dart';

class WorkspaceEntityPickerBinding extends Bindings {
  @override
  void dependencies() {
    // Always register the controller's dependency graph before checking the
    // controller itself; an existing controller must not short-circuit setup.
    CommercialBinding().dependencies();

    registerLazyIfAbsent<WorkspaceEntityPickerController>(
      () => WorkspaceEntityPickerController(
        getMyNetworksUseCase: Get.find<GetMyNetworksUseCase>(),
        getMyPosUseCase: Get.find<GetMyPosUseCase>(),
      ),
      fenix: true,
    );
  }
}
