import 'package:flutter/material.dart';

/// Scrolls a long form to the first field that failed validation.
abstract final class FormValidationScroller {
  static Future<void> revealFirstInvalidField(BuildContext formContext) async {
    final target = _firstInvalidFieldContext(formContext);
    if (target == null || !target.mounted) return;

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
