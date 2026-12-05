/// ============================================================================
/// ثوابت الصلاحيات والأدوار المعتمدة لنظام NetSales
/// ============================================================================
/// مطابقة 100% لمصفوفة الصلاحيات (PermissionSeeder) والأدوار (RoleKey) في netsales_api.
abstract final class AppRoles {
  AppRoles._();

  static const String superAdmin = 'SUPER_ADMIN';
  static const String networkOwner = 'NETWORK_OWNER';
  static const String networkUser = 'NETWORK_USER';
  static const String networkAccountant = 'NETWORK_ACCOUNTANT';
  static const String posAgent = 'POS_AGENT';
  static const String posUser = 'POS_USER';
  static const String posAccountant = 'POS_ACCOUNTANT';
  static const String supportAgent = 'SUPPORT_AGENT';
  static const String accountant = 'ACCOUNTANT';
}

abstract final class AppPermissions {
  AppPermissions._();

  // 1. الأمان والجلسات (auth)
  static const String authView = 'auth.view';
  static const String authManage = 'auth.manage';

  // 2. المستخدمون (users)
  static const String usersView = 'users.view';
  static const String usersCreate = 'users.create';
  static const String usersEdit = 'users.edit';
  static const String usersDelete = 'users.delete';
  static const String usersExport = 'users.export';

  // 3. الأدوار والصلاحيات (roles)
  static const String rolesView = 'roles.view';
  static const String rolesCreate = 'roles.create';
  static const String rolesEdit = 'roles.edit';
  static const String rolesDelete = 'roles.delete';
  static const String rolesManage = 'roles.manage';

  // 4. الجغرافيا والمواقع (geography)
  static const String geographyView = 'geography.view';
  static const String geographyCreate = 'geography.create';
  static const String geographyEdit = 'geography.edit';
  static const String geographyDelete = 'geography.delete';

  // 5. الشبكات (networks)
  static const String networksView = 'networks.view';
  static const String networksCreate = 'networks.create';
  static const String networksEdit = 'networks.edit';
  static const String networkCreatePosLink = 'networks.create_pos_link';
  static const String networkUpdatePosLink = 'networks.update_pos_link';
  static const String networkDeletePosLink = 'networks.delete_pos_link';
  static const String networkTogglePosLink = 'networks.toggle_pos_link';
  static const String networkViewPosAgreements = 'networks.view_pos_agreements';
  static const String networkManagePosAgreements =
      'networks.manage_pos_agreements';
  static const String networkViewPosLinkEvents =
      'networks.view_pos_link_events';
  static const String networkRestorePosLink = 'networks.restore_pos_link';
  static const String posViewNetworkAgreements = 'pos.view_network_agreements';
  static const String posManageNetworkAgreements =
      'pos.manage_network_agreements';
  static const String posViewNetworkLinkEvents = 'pos.view_network_link_events';
  static const String posRestoreNetworkLink = 'pos.restore_network_link';
  static const String voucherPackageDiscountsView =
      'voucher_package_discounts.view';
  static const String voucherPackageDiscountsCreate =
      'voucher_package_discounts.create';
  static const String voucherPackageDiscountsEdit =
      'voucher_package_discounts.edit';
  static const String voucherPackageDiscountsToggleStatus =
      'voucher_package_discounts.toggle_status';
  static const String voucherPackageDiscountsDelete =
      'voucher_package_discounts.delete';
  static const String voucherPackageDiscountsRestore =
      'voucher_package_discounts.restore';
  static const String networkCreateLinkChallenge =
      'networks.create_link_challenge';
  static const String networkRevokeLinkChallenge =
      'networks.revoke_link_challenge';
  static const String networksDelete = 'networks.delete';
  static const String networksRestore = 'networks.restore';
  static const String networksApprove = 'networks.approve';
  static const String networksReject = 'networks.reject';
  static const String networksReport = 'networks.report';
  static const String networksExport = 'networks.export';

  // 5.1. عضويات الشبكات (network_members)
  static const String networkMembersView = 'network_members.view';
  static const String networkMembersCreate = 'network_members.create';
  static const String networkMembersChangeRole = 'network_members.change_role';
  static const String networkMembersChangeStatus =
      'network_members.change_status';
  static const String networkMembersDelete = 'network_members.delete';

  // 6. محافظ الشبكات (network_wallets)
  static const String networkWalletsView = 'network_wallets.view';
  static const String networkWalletsCreate = 'network_wallets.create';
  static const String networkWalletsEdit = 'network_wallets.edit';
  static const String networkWalletsReport = 'network_wallets.report';
  static const String networkWalletsExport = 'network_wallets.export';
  static const String networkWalletsManage = 'network_wallets.manage';
  static const String networkWalletsDeposit = 'network_wallets.deposit';
  static const String networkWalletsWithdraw = 'network_wallets.withdraw';

  // 7. نقاط البيع (pos)
  static const String posView = 'pos.view';
  static const String posCreate = 'pos.create';
  static const String posEdit = 'pos.edit';
  static const String posDelete = 'pos.delete';
  static const String posRestore = 'pos.restore';
  static const String posPreviewLinkChallenge = 'pos.preview_link_challenge';
  static const String posConfirmLinkChallenge = 'pos.confirm_link_challenge';
  static const String posReport = 'pos.report';
  static const String posExport = 'pos.export';

  // 7.1. عضويات نقاط البيع (pos_members)
  static const String posMembersView = 'pos_members.view';
  static const String posMembersCreate = 'pos_members.create';
  static const String posMembersChangeRole = 'pos_members.change_role';
  static const String posMembersChangeStatus = 'pos_members.change_status';
  static const String posMembersDelete = 'pos_members.delete';

  // 8. محافظ نقاط البيع (pos_wallets)
  static const String posWalletsView = 'pos_wallets.view';
  static const String posWalletsCreate = 'pos_wallets.create';
  static const String posWalletsEdit = 'pos_wallets.edit';
  static const String posWalletsReport = 'pos_wallets.report';
  static const String posWalletsExport = 'pos_wallets.export';
  static const String posWalletsManage = 'pos_wallets.manage';
  static const String posWalletsDeposit = 'pos_wallets.deposit';
  static const String posWalletsWithdraw = 'pos_wallets.withdraw';
  static const String posWalletsTransferFromNetwork =
      'pos_wallets.transfer_from_network';
  static const String posWalletsTransferToNetwork =
      'pos_wallets.transfer_to_network';

  // 9. باقات الكروت (voucher_packages)
  static const String voucherPackagesView = 'voucher_packages.view';
  static const String voucherPackagesCreate = 'voucher_packages.create';
  static const String voucherPackagesEdit = 'voucher_packages.edit';
  static const String voucherPackagesDelete = 'voucher_packages.delete';
  static const String voucherPackagesExport = 'voucher_packages.export';

  // 10. طلبات الكروت والتعبئة (requests)
  static const String requestsView = 'requests.view';
  static const String requestsCreate = 'requests.create';
  static const String requestsEdit = 'requests.edit';
  static const String requestsCancel = 'requests.cancel';
  static const String requestsDelete = 'requests.delete';
  static const String requestsApprove = 'requests.approve';
  static const String requestsPreviewModification =
      'requests.preview_modification';
  static const String requestsReject = 'requests.reject';
  static const String requestsReport = 'requests.report';

  // 11. المبيعات وفواتير البيع (sales)
  static const String salesView = 'sales.view';
  static const String salesCreate = 'sales.create';
  static const String salesEdit = 'sales.edit';
  static const String salesReport = 'sales.report';
  static const String salesExport = 'sales.export';

  // 12. المصروفات وسندات الصرف (expenses)
  static const String expensesView = 'expenses.view';
  static const String expensesCreate = 'expenses.create';
  static const String expensesEdit = 'expenses.edit';
  static const String expensesDelete = 'expenses.delete';
  static const String expensesApprove = 'expenses.approve';
  static const String expensesReport = 'expenses.report';
  static const String expensesExport = 'expenses.export';

  // 13. اشتراكات المزودين وباقاتها (subscriptions)
  static const String subscriptionsView = 'subscriptions.view';
  static const String subscriptionsCreate = 'subscriptions.create';
  static const String subscriptionsEdit = 'subscriptions.edit';
  static const String subscriptionsDelete = 'subscriptions.delete';
  static const String subscriptionsApprove = 'subscriptions.approve';
  static const String subscriptionsReject = 'subscriptions.reject';
  static const String subscriptionsReport = 'subscriptions.report';

  // 14. الحسابات البنكية ومحافظ السداد (bank_accounts)
  static const String bankAccountsView = 'bank_accounts.view';
  static const String bankAccountsCreate = 'bank_accounts.create';
  static const String bankAccountsEdit = 'bank_accounts.edit';
  static const String bankAccountsDelete = 'bank_accounts.delete';
  static const String bankAccountsManage = 'bank_accounts.manage';

  // 15. تذاكر الدعم والشكاوى (support)
  static const String supportView = 'support.view';
  static const String supportCreate = 'support.create';
  static const String supportEdit = 'support.edit';
  static const String supportDelete = 'support.delete';
  static const String supportManage = 'support.manage';

  // 16. سجل الإشعارات (notifications)
  static const String notificationsView = 'notifications.view';
  static const String notificationsCreate = 'notifications.create';
  static const String notificationsDelete = 'notifications.delete';

  // 17. سجلات النظام والتدقيق (system_logs)
  static const String systemLogsView = 'system_logs.view';
  static const String systemLogsExport = 'system_logs.export';
  static const String systemLogsDelete = 'system_logs.delete';

  // 18. إعدادات النظام (settings)
  static const String settingsView = 'settings.view';
  static const String settingsEdit = 'settings.edit';
  static const String settingsManage = 'settings.manage';

  // إعدادات الرسائل النصية لمزود الشبكة
  static const String smsSettingsView = 'sms_settings.view';
  static const String smsSettingsUpdateGlobal = 'sms_settings.update_global';
  static const String smsSettingsUpdateNetwork = 'sms_settings.update_network';
  static const String smsSettingsTestNetwork = 'sms_settings.test_network';
}
