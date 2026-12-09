import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_commercial_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_commercial_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_directory_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/network_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_entity_picker_controller.dart';

/// مسار تعديل الكيان التجاري (شبكة / نقطة بيع).
///
/// يملك فتح نموذج التعديل، وقراءة نتيجة الحفظ، وتحديث دلائل الكيانات المسجّلة.
/// الشاشات لا تعرف أي دليل مسجّل ولا تتعامل مع نتيجة الملاحة يدوياً.
class CommercialEntityEditFlow {
  const CommercialEntityEditFlow._();

  /// يفتح نموذج الشبكة ويعيد `true` فقط عند حفظ التعديلات فعلياً.
  static Future<bool> openNetwork(
    NetworkEntity network, {
    required Future<void> Function() onSaved,
  }) async {
    final saved = await Get.toNamed<dynamic>(
      AppRoutes.networkEntityEdit.replaceFirst(
        ':id',
        network.networkId.toString(),
      ),
      arguments: network,
    );
    if (saved != true) return false;

    // Start the detail reload as soon as the edit route returns. Do not make
    // the details screen wait for unrelated workspace and directory refreshes.
    await onSaved();

    if (Get.isRegistered<NetworkWorkspaceController>()) {
      await Get.find<NetworkWorkspaceController>().refreshNetworkSnapshot(
        network.networkId,
      );
    }
    await _refreshWorkspaceEntityPicker();
    await _refreshNetworkDirectories();
    return true;
  }

  /// يفتح نموذج نقطة البيع ويعيد `true` فقط عند حفظ التعديلات فعلياً.
  static Future<bool> openPos(
    PosEntity pos, {
    required Future<void> Function() onSaved,
  }) async {
    final saved = await Get.toNamed<dynamic>(
      AppRoutes.posEntityEdit.replaceFirst(':id', pos.posId.toString()),
      arguments: pos,
    );
    if (saved != true) return false;

    // Start the detail reload as soon as the edit route returns. Do not make
    // the details screen wait for unrelated workspace and directory refreshes.
    await onSaved();

    if (Get.isRegistered<PosWorkspaceController>()) {
      await Get.find<PosWorkspaceController>().refreshPosSnapshot(pos.posId);
    }
    await _refreshWorkspaceEntityPicker();
    await _refreshPosDirectories();
    return true;
  }

  static Future<void> _refreshWorkspaceEntityPicker() async {
    if (!Get.isRegistered<WorkspaceEntityPickerController>()) return;
    await Get.find<WorkspaceEntityPickerController>().loadEntities(
      forceSkeleton: true,
    );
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
