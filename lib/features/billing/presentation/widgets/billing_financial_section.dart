import 'package:flutter/material.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_entity_cursor_page_state.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_cursor_collection_section.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/lists/custom_collection_filter_state.dart';

class BillingFinancialSection<T> extends StatelessWidget {
  const BillingFinancialSection({
    required this.title,
    required this.emptyTitle,
    required this.page,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.loadMoreLabel,
    required this.filterState,
    this.statusOptions = const [],
    required this.onSearchChanged,
    this.onStatusChanged,
    required this.onRefresh,
    this.searchHint,
    super.key,
  });

  final String title;
  final String emptyTitle;
  final BillingEntityCursorPage<T> page;
  final Widget Function(T record) itemBuilder;
  final VoidCallback onLoadMore;
  final String loadMoreLabel;
  final CustomCollectionFilterState filterState;
  final List<DropdownItem<String>> statusOptions;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?>? onStatusChanged;
  final VoidCallback onRefresh;
  final String? searchHint;

  @override
  Widget build(BuildContext context) => BillingCursorCollectionSection<T>(
    title: title,
    emptyTitle: emptyTitle,
    page: page,
    itemBuilder: itemBuilder,
    onLoadMore: onLoadMore,
    loadMoreLabel: loadMoreLabel,
    filterState: filterState,
    statusOptions: statusOptions,
    onSearchChanged: onSearchChanged,
    onStatusChanged: onStatusChanged,
    onRefresh: onRefresh,
    searchHint: searchHint,
  );
}
