import 'package:flutter/material.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

/// The single vertical scroll owner for Commercial entity forms.
///
/// This widget deliberately implements [CustomScaffoldScrollable] so
/// [CustomAppScaffold] passes its resolved page insets through
/// [CustomScaffoldManagedPadding] instead of adding a second scroll view.
class CommercialEntityFormScrollView extends StatelessWidget
    implements CustomScaffoldScrollable {
  const CommercialEntityFormScrollView({
    super.key,
    required this.child,
    this.scrollKey,
  });

  final Widget child;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    final scaffoldPadding = CustomScaffoldManagedPadding.maybeOf(context);

    return ListView(
      key: scrollKey,
      padding: scaffoldPadding ?? EdgeInsets.zero,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [child],
    );
  }
}
