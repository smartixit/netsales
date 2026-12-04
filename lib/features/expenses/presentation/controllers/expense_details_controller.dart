import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/media_gallery_item_model.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/expenses/domain/entities/expense_entity.dart';
import 'package:netsales/features/expenses/domain/usecases/delete_expense_use_case.dart';
import 'package:netsales/features/expenses/domain/usecases/expense_document_use_case.dart';
import 'package:netsales/features/expenses/domain/usecases/get_expense_details_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/media_gallery/media_gallery_viewer.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم تفاصيل المصروف التشغيلي ومرفقاته (ExpenseDetailsController)
///
/// يدير جلب بيانات المصروف، معاينة المستندات والمرفقات عبر المحرك الموحد [MediaGalleryViewer]،
/// والطباعة والمشاركة والحفظ في الجهاز والحذف المعتمد مع استرداد رصيد المحفظة.
class ExpenseDetailsController extends GetxController {
  ExpenseDetailsController({
    required this.getExpenseDetailsUseCase,
    required this.deleteExpenseUseCase,
    this.expenseDocumentUseCase,
  });

  final GetExpenseDetailsUseCase getExpenseDetailsUseCase;
  final DeleteExpenseUseCase deleteExpenseUseCase;
  final ExpenseDocumentUseCase? expenseDocumentUseCase;

  final expense = Rxn<ExpenseEntity>();
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final isPrinting = false.obs;
  final isSharing = false.obs;
  final isExporting = false.obs;
  final isDeleting = false.obs;
  final isSaving = false.obs;
  final isAuditExpanded = false.obs;

  void toggleAuditExpanded() => isAuditExpanded.toggle();

  int? _expenseId;

  bool get canDeleteExpense {
    if (Get.isRegistered<PermissionService>()) {
      return PermissionService.instance.can(AppPermissions.expensesDelete);
    }
    return false;
  }

  bool get canEditExpense {
    if (Get.isRegistered<PermissionService>()) {
      return PermissionService.instance.can(AppPermissions.expensesEdit);
    }
    return false;
  }

  void onEditCurrentExpense() {
    if (!canEditExpense) return;
    final exp = expense.value;
    if (exp == null) return;
    Get.toNamed<void>(
      AppRoutes.createOperatingExpense,
      arguments: {'expense': exp},
    );
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      if (args['expense'] is ExpenseEntity) {
        expense.value = args['expense'] as ExpenseEntity;
        _expenseId = expense.value?.expenseId;
      }
      if (args['expense_id'] is int) {
        _expenseId = args['expense_id'] as int;
      }
    }

    if (_expenseId != null) {
      loadExpenseDetails(_expenseId!);
    } else if (expense.value != null) {
      _expenseId = expense.value!.expenseId;
    }
  }

  /// جلب تفاصيل المصروف وتحديث حالته
  Future<void> loadExpenseDetails(int id) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await getExpenseDetailsUseCase(id);
      expense.value = result;
    } catch (e) {
      errorMessage.value = AppException.sanitizeMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  /// بناء عناصر المعرض مع تمرير نوع الملف من MIME واسم الملف لا من امتداد الرابط فقط.
  List<MediaGalleryItemModel> buildMediaGalleryItems() {
    final exp = expense.value;
    if (exp == null || exp.attachments.isEmpty) return [];

    return exp.attachments.map((attachment) {
      final mime = attachment.attachmentMime.toLowerCase();
      final name = attachment.attachmentName.toLowerCase();
      final type = mime.startsWith('image/') ||
              attachment.isImage ||
              _hasAnyExtension(name, const ['.jpg', '.jpeg', '.png', '.webp', '.gif', '.bmp', '.svg'])
          ? MediaGalleryType.image
          : (mime.contains('pdf') || attachment.isPdf || name.endsWith('.pdf')
              ? MediaGalleryType.pdf
              : (mime.contains('spreadsheet') ||
                      mime.contains('excel') ||
                      _hasAnyExtension(name, const ['.xlsx', '.xls', '.csv'])
                  ? MediaGalleryType.spreadsheet
                  : MediaGalleryType.document));

      return MediaGalleryItemModel(
        url: attachment.fileUrl?.trim() ?? '',
        title: attachment.attachmentName,
        subtitle: attachment.formattedSize,
        heroTag: 'expense_att_${attachment.attachmentId}',
        type: type,
        metadata: {
          'mimeType': attachment.attachmentMime,
          'fileName': attachment.attachmentName,
          'sizeBytes': attachment.attachmentSize,
        },
      );
    }).toList(growable: false);
  }

  bool _hasAnyExtension(String value, List<String> extensions) =>
      extensions.any(value.endsWith);

  /// الصور تفتح معرض الصور فقط، بينما المستندات تفتح منفردة في عارضها المخصص.
  void openAttachment(BuildContext context, int index) {
    final allItems = buildMediaGalleryItems();
    if (index < 0 || index >= allItems.length) return;

    final selected = allItems[index];
    if (selected.url.trim().isEmpty) return;

    if (!selected.isImage) {
      MediaGalleryViewer.showSingle(context, selected);
      return;
    }

    final imageItems = allItems
        .where((item) => item.isImage && item.url.trim().isNotEmpty)
        .toList(growable: false);
    final galleryIndex = imageItems.indexWhere((item) => item.url == selected.url);
    if (imageItems.isEmpty || galleryIndex < 0) return;

    MediaGalleryViewer.show(
      context,
      items: imageItems,
      initialIndex: galleryIndex,
      defaultTitle: 'صور مرفقات سند المصروف',
    );
  }

  /// طباعة سند المصروف مباشرة
  Future<void> printCurrentExpense() async {
    final exp = expense.value;
    if (exp == null) return;

    if (expenseDocumentUseCase == null) {
      CustomSnackbar.show(
        title: 'طباعة السند',
        message: 'خدمة الطباعة غير متوفرة.',
        type: SnackType.warning,
      );
      return;
    }

    isPrinting.value = true;
    try {
      await expenseDocumentUseCase!.printExpense(exp);
    } catch (e) {
      CustomSnackbar.show(
        title: 'تعذر الطباعة',
        message: AppException.sanitizeMessage(e),
        type: SnackType.error,
      );
    } finally {
      isPrinting.value = false;
    }
  }

  /// مشاركة سند المصروف كملف PDF
  Future<void> shareCurrentExpense() async {
    final exp = expense.value;
    if (exp == null) return;

    if (expenseDocumentUseCase == null) {
      CustomSnackbar.show(
        title: 'مشاركة السند',
        message: 'خدمة المشاركة غير متوفرة.',
        type: SnackType.warning,
      );
      return;
    }

    isSharing.value = true;
    try {
      await expenseDocumentUseCase!.shareExpense(exp);
    } catch (e) {
      CustomSnackbar.show(
        title: 'تعذر المشاركة',
        message: AppException.sanitizeMessage(e),
        type: SnackType.error,
      );
    } finally {
      isSharing.value = false;
    }
  }

  /// تصدير وحفظ سند المصروف كملف PDF في ذاكرة الجهاز
  Future<void> saveCurrentExpense() async {
    final exp = expense.value;
    if (exp == null) return;

    if (expenseDocumentUseCase == null) {
      CustomSnackbar.show(
        title: 'حفظ السند',
        message: 'خدمة حفظ الملفات غير متوفرة.',
        type: SnackType.warning,
      );
      return;
    }

    isSaving.value = true;
    try {
      final success = await expenseDocumentUseCase!.saveExpense(exp);
      if (success) {
        CustomSnackbar.show(
          title: 'تم الحفظ بنجاح',
          message: 'تم حفظ ملف PDF لسند المصروف في جهازك بنجاح.',
          type: SnackType.success,
        );
      }
    } catch (e) {
      CustomSnackbar.show(
        title: 'تعذر حفظ السند',
        message: AppException.sanitizeMessage(e),
        type: SnackType.error,
      );
    } finally {
      isSaving.value = false;
    }
  }

  /// تأكيد وحذف المصروف واسترداد مبلغه للمحفظة
  Future<void> confirmDelete(BuildContext context) async {
    if (!canDeleteExpense || isDeleting.value || isClosed) return;
    final exp = expense.value;
    if (exp == null) return;

    final confirmed = await CustomDialog.show(
      type: DialogType.danger,
      title: 'حذف سند المصروف',
      message:
          'هل أنت متأكد من حذف سند المصروف رقم (${exp.displayReference}) بمبلغ ${AmountFormatter.formatValue(exp.expenseTotalAmount)} ر.ي؟\nسيتم استرداد المبلغ وإيداعه في محفظة الشبكة.',
      confirmLabel: 'نعم، حذف واسترداد',
      cancelLabel: 'إلغاء',
    );

    if (confirmed != true || isClosed || isDeleting.value) return;

    var deleted = false;
    isDeleting.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading(
          message: 'جاري حذف سند المصروف واسترداد المبلغ...',
        );
        await deleteExpenseUseCase(exp.expenseId);
        deleted = true;
      } on AppException catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر حذف المصروف',
            message: error.message,
            type: SnackType.error,
          );
        }
      } catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر حذف المصروف',
            message: AppException.sanitizeMessage(
              error,
              fallback: 'تعذر حذف سند المصروف واسترداد مبلغه.',
            ),
            type: SnackType.error,
          );
        }
      } finally {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
      }

      if (!deleted || isClosed) return;
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم حذف سند المصروف واسترداد مبلغه لمحفظة الشبكة بنجاح.',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم حذف سند المصروف',
          message: 'تم الحذف والاسترداد، لكن تعذر عرض حركة النجاح.',
          type: SnackType.info,
        );
      }

      if (!isClosed) {
        try {
          Get.back(result: true);
        } catch (_) {
          CustomSnackbar.show(
            title: 'تم حذف المصروف',
            message: 'تم الحذف والاسترداد، لكن تعذر إغلاق التفاصيل تلقائياً.',
            type: SnackType.info,
          );
        }
      }
    } finally {
      if (!isClosed) isDeleting.value = false;
    }
  }
}
