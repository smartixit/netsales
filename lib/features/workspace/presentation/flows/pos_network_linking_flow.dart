import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_preview_entity.dart';
import 'package:netsales/features/commercial/presentation/widgets/sheets/network_pos_link_confirm_sheet.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/qr/custom_qr_scanner.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// Coordinates the QR scanner and confirmation UI for linking a POS to a network.
class PosNetworkLinkingFlow {
  PosNetworkLinkingFlow(this.controller);

  final PosWorkspaceController controller;
  bool _isPreviewing = false;
  bool _isConfirming = false;

  Future<void> start() async {
    final activePos = controller.activePos.value;
    final posId = activePos?.posId;
    final posUuid = activePos?.posUuid;
    if (posId == null || posId <= 0 || posUuid == null || posUuid.isEmpty) {
      CustomSnackbar.show(
        title: 'تنبيه',
        message: 'يرجى اختيار وتفعيل نقطة البيع أولاً قبل مسح رمز الارتباط',
        type: SnackType.warning,
      );
      return;
    }

    await HapticFeedback.mediumImpact();
    await Get.to<void>(
      () => CustomQrScanner(
        title: 'مسح رمز ربط شبكة',
        instruction: 'وجّه الكاميرا نحو رمز QR لدعوة شبكة المزود',
        onClose: () => Get.back<void>(),
        onScan: (result) async {
          Get.back<void>();
          await _handleScannedPayload(result.rawValue, posId, posUuid);
        },
      ),
      fullscreenDialog: true,
    );
  }

  Future<void> _handleScannedPayload(
    String payload,
    int posId,
    String posUuid,
  ) async {
    if (_isPreviewing) return;

    _isPreviewing = true;
    NetworkPosLinkPreviewEntity? preview;
    try {
      await CustomAnimationOverlay.showLoading(
        message: 'جاري التحقق من رمز دعوة الشبكة...',
      );
      await HapticFeedback.lightImpact();
      preview = await controller.previewNetworkLinkChallenge(
        payload: payload,
        posId: posId,
        posUuid: posUuid,
      );
    } on AppException catch (error) {
      CustomSnackbar.show(
        title: 'تعذر التحقق من رمز الدعوة',
        message: error.message,
        type: SnackType.error,
      );
    } catch (error) {
      CustomSnackbar.show(
        title: 'تعذر التحقق من رمز الدعوة',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
      _isPreviewing = false;
    }

    if (preview == null) return;
    final previewResult = preview;

    final confirmed = await NetworkPosLinkConfirmSheet.show(
      preview: previewResult,
      onConfirm: () async {
        if (_isConfirming) return false;
        _isConfirming = true;

        try {
          await CustomAnimationOverlay.showLoading(
            message: 'جاري تأكيد ربط نقطة البيع بالشبكة...',
          );
          final linked = await controller.confirmNetworkLinkChallenge(
            challengeUuid: previewResult.challengeUuid,
            posId: posId,
            posUuid: posUuid,
          );
          if (!linked) return false;

          await CustomAnimationOverlay.showSuccess(
            message:
                'تم ربط نقطة البيع بنجاح مع ${previewResult.displayNetworkName}',
          );
          return true;
        } on AppException catch (error) {
          CustomSnackbar.show(
            title: 'تعذر تأكيد الارتباط',
            message: error.message,
            type: SnackType.error,
          );
          return false;
        } catch (error) {
          CustomSnackbar.show(
            title: 'خطأ غير متوقع',
            message: AppException.sanitizeMessage(error),
            type: SnackType.error,
          );
          return false;
        } finally {
          if (CustomAnimationOverlay.isShowing) {
            await CustomAnimationOverlay.hide();
          }
          _isConfirming = false;
        }
      },
    );

    if (confirmed == true) {
      await controller.loadNetworks(posId, refresh: true);
    }
  }
}
