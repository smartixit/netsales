import 'package:flutter/material.dart';

/// كشف وتمرير النماذج الطويلة إلى موضع الخلل.
///
/// عندما يفشل التحقق في نموذج أطول من الشاشة، يبقى الحقل غير الصالح خارج
/// نطاق الرؤية فيبدو زر الحفظ كأنه لا يستجيب. هذه الأداة تبحث في شجرة
/// [Form] عن أول [FormFieldState] يحمل خطأً ثم تمرّر إليه.
class FormValidationScroller {
  FormValidationScroller._();

  /// تمرير ناعم إلى أول حقل غير صالح داخل النموذج الجذر [formContext].
  ///
  /// لا يحدث أي تمرير إن لم يوجد حقل يحمل خطأً صريحاً، حتى لا تقفز الصفحة
  /// إلى أعلاها بعد فشل شبكي لا علاقة له بالتحقق.
  static Future<void> revealFirstInvalidField(BuildContext formContext) async {
    final target = _firstInvalidFieldContext(formContext);
    if (target == null || !target.mounted) return;

    // ننتظر انتهاء الإطار الحالي حتى يُثبَّت نص الخطأ ويستقر تخطيط الحقل
    // قبل حساب موضعه داخل القائمة.
    await WidgetsBinding.instance.endOfFrame;
    if (!target.mounted) return;

    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      alignment: 0.15,
    );
  }

  static BuildContext? _firstInvalidFieldContext(BuildContext formContext) {
    if (formContext is! Element) return null;

    FormFieldState<Object?>? invalid;

    void visit(Element element) {
      if (invalid != null) return;
      if (element is StatefulElement) {
        final state = element.state;
        if (state is FormFieldState<Object?> && state.hasError) {
          invalid = state;
          return;
        }
      }
      element.visitChildElements(visit);
    }

    visit(formContext);
    return invalid?.context;
  }
}
