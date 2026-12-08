/// ============================================================================
/// ثوابت مسارات التطبيق (Application Routes)
/// ============================================================================
/// تُعرّف أسماء كافة المسارات في النظام لتفادي استخدام النصوص المباشرة في التوجيه.
abstract final class AppRoutes {
  AppRoutes._();

  // مسار البداية والتحقق الأولي
  static const String initial = '/splash';

  static const String aboutDeveloper = '/about-developer';
  static const String privacyPolicy = '/about-developer/privacy-policy';
  static const String termsAndLicenses = '/about-developer/terms-and-licenses';

  // مسارات المصادقة العامة (Public / Auth Routes)
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String registerNetwork = '/register-network';
  static const String registerPos = '/register-pos';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify-otp';
  static const String resetPassword = '/reset-password';
  static const String twoFactorAuth = '/two-factor-auth';

  // مسار الرفض والتنبيه الأمني
  static const String unauthorized = '/unauthorized';

  // Not Found
  static const String notFound = '/not-found';

  // ============================================================================
  // مسارات مساحات العمل التشغيلية المعتمدة (Workspace Routes)
  // ============================================================================
  /// مسار التوجيه المركزي العام بعد تسجيل الدخول (يتولى حارس WorkspaceGuard توجيهه)
  static const String dashboard = '/dashboard';

  /// Developer-only KPI visual showcase (registered in debug builds only).
  static const String dashboardMetricsShowcase = '/dev/dashboard-metrics';

  /// مساحة عمل مزود شبكة الإنترنت المعتمد (Network Workspace)
  static const String networkWorkspace = '/network-workspace';

  /// مساحة عمل نقطة البيع والوكيل المعتمد (POS Workspace)
  static const String posWorkspace = '/pos-workspace';

  // ----------------------------------------------------------------------------
  // مسارات تشغيلية فرعية لمساحة عمل مزود الشبكة (Network Sub-Routes)
  // ----------------------------------------------------------------------------
  static const String supplyRequestsReview = '/network/supply-requests';
  static const String wholesaleInvoices = '/network/wholesale-invoices';
  static const String networkCreateSaleInvoice = '/network/create-sale-invoice';
  static const String networkWalletStatement = '/network/wallet-statement';
  static const String networkBillingWorkspace = '/network/billing';
  static const String networkBillingReports = '/network/billing/reports';
  static const String posDirectory = '/network/pos-directory';
  static const String networkEntityDirectory = '/network/entities';
  static const String posEntityDirectory = '/pos/entities';
  static const String networkEntityDetails = '/network/entities/:id';
  static const String networkEntityRelationships =
      '/network/entities/:id/relationships';
  static const String networkEntityMembers = '/network/entities/:id/members';
  static const String posEntityDetails = '/pos/entities/:id';
  static const String posEntityRelationships =
      '/pos/entities/:id/relationships';
  static const String networkPosLifecycle = '/network-pos/:id/lifecycle';
  static const String posEntityMembers = '/pos/entities/:id/members';
  static const String networkEntityCreate = '/network/entities/create';
  static const String networkEntityEdit = '/network/entities/:id/edit';
  static const String posEntityCreate = '/pos/entities/create';
  static const String posEntityEdit = '/pos/entities/:id/edit';
  static const String voucherPackagesCatalog = '/network/packages-catalog';
  static const String packageDetails = '/network/packages/details';
  static const String packageForm = '/network/packages/form';
  static const String operatingExpenses = '/network/operating-expenses';
  static const String operatingExpenseDetails =
      '/network/operating-expenses/details';
  static const String createOperatingExpense =
      '/network/operating-expenses/create';
  static const String networkTeamManagement = '/network/team-management';
  static const String voucherRequestDetails =
      '/network/voucher-request-details';
  static const String saleInvoiceDetails = '/network/sale-invoice-details';

  // ----------------------------------------------------------------------------
  // مسارات تشغيلية فرعية لمساحة عمل نقطة البيع (POS Sub-Routes)
  // ----------------------------------------------------------------------------
  static const String newProcurementOrder = '/pos/new-procurement-order';
  static const String purchaseInvoices = '/pos/purchase-invoices';
  static const String posWalletStatement = '/pos/wallet-statement';
  static const String procurementOrders = '/pos/procurement-orders';
  static const String linkedNetworksCatalog = '/pos/linked-networks';
  static const String posStaffManagement = '/pos/staff-management';
  static const String purchaseInvoiceDetails = '/pos/purchase-invoice-details';

  // ----------------------------------------------------------------------------
  // مسار مركز الإشعارات والتنبيهات الموجهة (Notifications Center)
  // ----------------------------------------------------------------------------
  static const String notifications = '/notifications';
  static const String smsSettings = '/sms-settings';
  static const String smsSettingsNetworkRoute = '/sms-settings/networks/:id';
  static String smsSettingsNetwork(int id) => '/sms-settings/networks/$id';

  // ----------------------------------------------------------------------------
  // مسارات الأمان الموحدة لكافة البيئات (Security Routes)
  // ----------------------------------------------------------------------------
  static const String activeSessions = '/security/active-sessions';
  static const String userDevices = '/security/devices';
  static const String userSessions = '/security/sessions';
  static const String profile = '/profile';
  static const String profileTwoFactorVerification =
      '/profile/security/two-factor/verify';
  static const String editProfile = '/profile/edit';

  /// Developer-only reusable DataGrid showcase.
  static const String dataGridShowcase = '/dev/data-grid';

  /// Developer-only reusable Syncfusion Charts showcase.
  static const String chartsShowcase = '/dev/dashboard-charts';
}
