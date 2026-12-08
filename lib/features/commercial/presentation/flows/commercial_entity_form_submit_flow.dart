import 'package:flutter/material.dart';
import 'package:netsales/widgets/forms/form_validation_scroller.dart';

abstract final class CommercialEntityFormSubmitFlow {
  static Future<void> submit({
    required GlobalKey<FormState> formKey,
    required Future<bool> Function() save,
  }) async {
    final saved = await save();
    if (saved) return;

    final formContext = formKey.currentContext;
    if (formContext == null || !formContext.mounted) return;

    await FormValidationScroller.revealFirstInvalidField(formContext);
  }
}
