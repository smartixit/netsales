import 'package:get/get.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';

class AboutDeveloperBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AboutDeveloperController>()) {
      Get.lazyPut<AboutDeveloperController>(
        () => AboutDeveloperController(),
      );
    }
  }
}
