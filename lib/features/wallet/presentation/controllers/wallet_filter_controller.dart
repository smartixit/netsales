import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';

/// واجهة مشتركة للمتحكمات التي تدعم فلترة قيود دفاتر الأستاذ المالية
abstract interface class WalletFilterController {
  Rxn<WalletOperationType> get selectedOperationType;
  void setOperationFilter(WalletOperationType? type);
  TextEditingController get searchController;
  RxString get searchQuery;
  RxnString get fromDate;
  RxnString get toDate;
  void onSearchChanged(String query);
  void clearSearch();
  void clearFilters();
  void setDateFilter(String? from, String? to);
}
