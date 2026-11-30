import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/widgets/indicators/custom_amount_to_words_banner.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';

class CustomAmountField extends StatefulWidget {
  const CustomAmountField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.readOnly = false,
    this.enabled = true,
    this.showCurrency = true,
    this.groupThousands = true,
    this.isRequired = true,
    this.decimalPlaces = 2,
    this.textInputAction = TextInputAction.next,
    this.fieldName = 'المبلغ'
  });

  final TextEditingController controller;
  final TextInputAction textInputAction;
  final String label;
  final String? hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final bool enabled;
  final bool isRequired;
  final bool showCurrency;
  final String fieldName;

  /// إظهار فاصل الآلاف (،) أثناء الكتابة (أفتراضي true لحقول المبالغ).
  final bool groupThousands;

  /// أقصى عدد من الخانات العشرية يقبله الحقل.
  final int decimalPlaces;

  @override
  State<CustomAmountField> createState() => _CustomAmountFieldState();
}

class _CustomAmountFieldState extends State<CustomAmountField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onAmountChanged);
    _onAmountChanged();
  }

  @override
  void didUpdateWidget(covariant CustomAmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_onAmountChanged);
      widget.controller.addListener(_onAmountChanged);
      _onAmountChanged();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onAmountChanged);
    super.dispose();
  }

  void _onAmountChanged() {
    if (widget.groupThousands) {
      final formatted = AmountFormatter.format(
        widget.controller.text,
        decimalPlaces: widget.decimalPlaces,
      );
      if (formatted != widget.controller.text) {
        widget.controller.text = formatted;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextField(
          controller: widget.controller,
          label: widget.label,
          hint: widget.hint,
          textInputAction: widget.textInputAction,
          prefixIcon:
              widget.prefixIcon ??
              Icon(Icons.payments_outlined, color: colors.onSurfaceVariant),
          suffixIcon: widget.suffixIcon,
          validator:
              widget.validator ??
              FormValidators.amountValidator(
                fieldName: widget.fieldName,
                minValue: 0,
              ),
          onChanged: widget.onChanged,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          keyboardType: TextInputType.numberWithOptions(
            decimal: widget.decimalPlaces > 0,
          ),
          isRequired: widget.isRequired,
          inputFormatters: widget.groupThousands
              ? [AmountTextInputFormatter(decimalPlaces: widget.decimalPlaces)]
              : null,
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: widget.controller,
          builder: (context, value, child) => CustomAmountToWordsBanner(
            amount: value.text,
            includeCurrency: widget.showCurrency,
          ),
        ),
      ],
    );
  }
}
