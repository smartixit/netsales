import 'package:get/get.dart';
import 'package:netsales/core/services/request_status_change_notifier.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/features/requests/domain/entities/request_entity.dart';
import 'package:netsales/features/requests/domain/usecases/approve_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/cancel_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/delete_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_request_details_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/reject_request_use_case.dart';
import 'package:netsales/features/requests/presentation/controllers/pos_new_procurement_order_controller.dart';
import 'package:netsales/features/requests/presentation/widgets/procurement_action_dialogs.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم تفاصيل طلب التوريد وعرض البنود والتسلسل الزمني وإجراءات القرار
class ProcurementRequestDetailsController extends GetxController {
  final GetRequestDetailsUseCase getRequestDetailsUseCase;
  final CancelRequestUseCase? cancelRequestUseCase;
  final ApproveRequestUseCase? approveRequestUseCase;
  final RejectRequestUseCase? rejectRequestUseCase;
  final DeleteRequestUseCase? deleteRequestUseCase;

  ProcurementRequestDetailsController({
    required this.getRequestDetailsUseCase,
    this.cancelRequestUseCase,
    this.approveRequestUseCase,
    this.rejectRequestUseCase,
    this.deleteRequestUseCase,
  });

  final request = Rxn<RequestEntity>();
  final isLoading = false.obs;
  final isProcessingDecision = false.obs;
  final errorMessage = RxnString();

  /// فهرس البند المفتوح حالياً بنظام الأكورديون الحصري (فتح بند يغلق البنود الأخرى تلقائياً)
  final expandedItemIndex = Rxn<int>();

  void toggleItemExpansion(int index) {
    if (expandedItemIndex.value == index) {
      expandedItemIndex.value = null;
    } else {
      expandedItemIndex.value = index;
    }
  }

  bool isItemExpanded(int index) => expandedItemIndex.value == index;

  bool get isNetworkWorkspace =>
      Get.isRegistered<WorkspaceService>() &&
      WorkspaceService.to.activeWorkspace == AppWorkspace.network;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is RequestEntity) {
      request.value = args;
      loadRequestDetails(args.requestId);
    } else if (args is int && args > 0) {
      loadRequestDetails(args);
    } else if (args is String) {
      final parsed = int.tryParse(args);
      if (parsed != null && parsed > 0) {
        loadRequestDetails(parsed);
      }
    } else if (args is Map<String, dynamic>) {
      if (args['request'] is RequestEntity) {
        request.value = args['request'] as RequestEntity;
      }
      final reqId =
          args['request_id'] as int? ??
          int.tryParse(args['request_id']?.toString() ?? '') ??
          (args['request'] as RequestEntity?)?.requestId;
      if (reqId != null && reqId > 0) {
        loadRequestDetails(reqId);
      }
    }
  }

  Future<void> loadRequestDetails(int requestId) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final details = await getRequestDetailsUseCase(requestId);
      request.value = details;
    } on AppException catch (e) {
      errorMessage.value = e.message;
      CustomSnackbar.show(
        title: 'خطأ في جلب التفاصيل',
        message: e.message,
        type: SnackType.error,
      );
    } catch (e) {
      errorMessage.value = 'تعذر تحميل بيانات الطلب: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// فتح الفاتورة المنشأة من الطلب في منظور مساحة العمل الحالية.
  Future<void> openLinkedInvoice() async {
    final invoiceId = request.value?.invoiceId;
    if (invoiceId == null || invoiceId <= 0) return;

    final route = isNetworkWorkspace
        ? AppRoutes.saleInvoiceDetails
        : AppRoutes.purchaseInvoiceDetails;

    await Get.toNamed<void>(route, arguments: invoiceId);
  }

  /// فتح معالج التعديل للطلب قيد الانتظار
  Future<void> openEditOrder() async {
    final current = request.value;
    if (current == null) return;
    if (Get.isRegistered<PosNewProcurementOrderController>()) {
      await Get.delete<PosNewProcurementOrderController>();
    }
    await Get.toNamed<void>(AppRoutes.newProcurementOrder, arguments: current);
    await loadRequestDetails(current.requestId);
  }

  /// إلغاء الطلب من قبل نقطة البيع
  Future<void> cancelRequest() async {
    final current = request.value;
    if (current == null ||
        current.isPending != true ||
        isNetworkWorkspace ||
        isProcessingDecision.value ||
        isClosed) {
      return;
    }

    var cancelled = false;
    try {
      isProcessingDecision.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري إلغاء طلب التوريد...',
      );
      final cancelUseCase =
          cancelRequestUseCase ??
          (Get.isRegistered<CancelRequestUseCase>()
              ? Get.find<CancelRequestUseCase>()
              : null);
      if (cancelUseCase == null) {
        throw const AppException('إجراء إلغاء الطلب غير متاح حالياً.');
      }

      final result = await cancelUseCase(current.requestId);
      if (isClosed) return;
      request.value = result;
      RequestStatusChangeNotifier.instance.notifyChanged();
      cancelled = true;
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر إلغاء الطلب',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر إلغاء الطلب',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر إلغاء طلب التوريد.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isProcessingDecision.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (!cancelled || isClosed) return;
    if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
      Get.back<void>();
    }
    if (isClosed) return;

    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم إلغاء طلب التوريد بنجاح.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم إلغاء الطلب',
        message: 'تم حفظ الإلغاء، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }
  }

  Future<void> approveRequest({String? note, double? paidAmount}) async {
    final current = request.value;
    if (current == null ||
        current.isPending != true ||
        !isNetworkWorkspace ||
        isProcessingDecision.value ||
        isClosed) {
      return;
    }

    var approved = false;
    try {
      isProcessingDecision.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري اعتماد الطلب وإصدار الفاتورة...',
      );
      final approveUseCase =
          approveRequestUseCase ??
          (Get.isRegistered<ApproveRequestUseCase>()
              ? Get.find<ApproveRequestUseCase>()
              : null);
      if (approveUseCase == null) {
        throw const AppException('إجراء اعتماد الطلب غير متاح حالياً.');
      }

      final result = await approveUseCase(
        current.requestId,
        requestNote: note,
        paidAmount: paidAmount,
      );
      if (isClosed) return;
      request.value = result.request;
      RequestStatusChangeNotifier.instance.notifyChanged();
      approved = true;
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر اعتماد الطلب',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر اعتماد الطلب',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر اعتماد طلب التوريد.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isProcessingDecision.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (!approved || isClosed) return;
    if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
      Get.back<void>();
    }
    if (isClosed) return;

    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم اعتماد الطلب وتوليد الفاتورة بنجاح.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم اعتماد الطلب',
        message: 'تم إصدار الفاتورة، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }
  }

  Future<void> rejectRequest(String reason) async {
    final current = request.value;
    if (current == null ||
        current.isPending != true ||
        !isNetworkWorkspace ||
        isProcessingDecision.value ||
        isClosed) {
      return;
    }

    final normalizedReason = reason.trim();
    if (normalizedReason.isEmpty) {
      CustomSnackbar.show(
        title: 'سبب الرفض مطلوب',
        message: 'يرجى إدخال سبب الرفض لتوثيقه في الطلب.',
        type: SnackType.warning,
      );
      return;
    }

    var rejected = false;
    try {
      isProcessingDecision.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري رفض طلب التوريد وتوثيق السبب...',
      );
      final rejectUseCase =
          rejectRequestUseCase ??
          (Get.isRegistered<RejectRequestUseCase>()
              ? Get.find<RejectRequestUseCase>()
              : null);
      if (rejectUseCase == null) {
        throw const AppException('إجراء رفض الطلب غير متاح حالياً.');
      }

      final result = await rejectUseCase(current.requestId, normalizedReason);
      if (isClosed) return;
      request.value = result;
      RequestStatusChangeNotifier.instance.notifyChanged();
      rejected = true;
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر رفض الطلب',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر رفض الطلب',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر رفض طلب التوريد.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isProcessingDecision.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (!rejected || isClosed) return;
    if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
      Get.back<void>();
    }
    if (isClosed) return;

    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم رفض الطلب وتوثيق السبب بنجاح.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم رفض الطلب',
        message: 'تم حفظ قرار الرفض، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }
  }

  Future<void> promptCancelRequest() async {
    final current = request.value;
    if (current == null) return;
    await ProcurementActionDialogs.showCancelDialog(
      requestUuid: current.requestUuid ?? '-',
      onConfirm: () => cancelRequest(),
    );
  }

  Future<void> promptApproveRequest() async {
    final current = request.value;
    if (current == null) return;
    final isCredit = current.saleType == SaleType.credit;
    await ProcurementActionDialogs.showApprovalDialog(
      requestUuid: current.requestUuid ?? '-',
      isCredit: isCredit,
      maxAmount: current.requestTotalAmount,
      onConfirm: (note, paidAmount) =>
          approveRequest(note: note, paidAmount: paidAmount),
    );
  }

  Future<void> promptRejectRequest() async {
    final current = request.value;
    if (current == null) return;
    await ProcurementActionDialogs.showRejectionDialog(
      requestUuid: current.requestUuid ?? '-',
      onConfirm: (reason) => rejectRequest(reason),
    );
  }
}
