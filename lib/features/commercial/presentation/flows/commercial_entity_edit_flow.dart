import 'package:get/get.dart';
import 'package:netsales/core/routing/app_navigation.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_commercial_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_commercial_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_directory_controller.dart';

/// مسار تعديل الكيان التجاري (شبكة / نقطة بيع).
///
/// يملك فتح نموذج التعديل، وقراءة نتيجة الحفظ، وتحديث دلائل الكيانات المسجّلة.
/// الشاشات لا تعرف أي دليل مسجّل ولا تتعامل مع نتيجة الملاحة يدوياً.
class CommercialEntityEditFlow {
  const CommercialEntityEditFlow._();

  /// يفتح نموذج الشبكة ويعيد `true` فقط عند حفظ التعديلات فعلياً.
  static Future<bool> openNetwork(NetworkEntity network) async {
    final saved =
        await AppNavigation.toNamedResult<bool>(
          AppRoutes.networkEntityEdit.replaceFirst(
            ':id',
            network.networkId.toString(),
          ),
          arguments: network,
        ) ??
        false;
    if (!saved) return false;

    await _refreshNetworkDirectories();
    return true;
  }

  /// يفتح نموذج نقطة البيع ويعيد `true` فقط عند حفظ التعديلات فعلياً.
  static Future<bool> openPos(PosEntity pos) async {
    final saved =
        await AppNavigation.toNamedResult<bool>(
          AppRoutes.posEntityEdit.replaceFirst(':id', pos.posId.toString()),
          arguments: pos,
        ) ??
        false;
    if (!saved) return false;

    await _refreshPosDirectories();
    return true;
  }

  static Future<void> _refreshNetworkDirectories() async {
    if (Get.isRegistered<NetworkDirectoryController>()) {
      await Get.find<NetworkDirectoryController>().refreshDirectory();
    }
    if (Get.isRegistered<NetworkCommercialDirectoryController>()) {
      await Get.find<NetworkCommercialDirectoryController>().refreshDirectory();
    }
  }

  static Future<void> _refreshPosDirectories() async {
    if (Get.isRegistered<PosDirectoryController>()) {
      await Get.find<PosDirectoryController>().refreshDirectory();
    }
    if (Get.isRegistered<PosCommercialDirectoryController>()) {
      await Get.find<PosCommercialDirectoryController>().refreshDirectory();
    }
  }
}
