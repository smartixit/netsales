import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/routing/middlewares/auth_guard.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/routing/middlewares/workspace_guard.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/features/about_developer/presentation/bindings/about_developer_binding.dart';
import 'package:netsales/features/about_developer/presentation/screens/about_developer_screen.dart';
import 'package:netsales/features/about_developer/presentation/screens/privacy_policy_screen.dart';
import 'package:netsales/features/about_developer/presentation/screens/terms_and_licenses_screen.dart';
import 'package:netsales/features/profile/presentation/bindings/profile_binding.dart';
import 'package:netsales/features/auth/presentation/bindings/forgot_password_binding.dart';
import 'package:netsales/features/auth/presentation/bindings/login_binding.dart';
import 'package:netsales/features/auth/presentation/bindings/register_network_binding.dart';
import 'package:netsales/features/auth/presentation/bindings/register_pos_binding.dart';
import 'package:netsales/features/auth/presentation/bindings/reset_password_binding.dart';
import 'package:netsales/features/auth/presentation/bindings/two_factor_auth_binding.dart';
import 'package:netsales/features/auth/presentation/bindings/verify_otp_binding.dart';
import 'package:netsales/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:netsales/features/profile/presentation/screens/profile_screen.dart';
import 'package:netsales/features/profile/presentation/screens/profile_two_factor_verification_screen.dart';
import 'package:netsales/features/user_devices/presentation/bindings/user_devices_binding.dart';
import 'package:netsales/features/user_devices/presentation/screens/user_devices_screen.dart';
import 'package:netsales/features/user_sessions/presentation/bindings/user_sessions_binding.dart';
import 'package:netsales/features/user_sessions/presentation/screens/user_sessions_screen.dart';
import 'package:netsales/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:netsales/features/auth/presentation/screens/login_screen.dart';
import 'package:netsales/features/auth/presentation/screens/register_network_screen.dart';
import 'package:netsales/features/auth/presentation/screens/register_pos_screen.dart';
import 'package:netsales/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:netsales/features/auth/presentation/screens/two_factor_auth_screen.dart';
import 'package:netsales/features/auth/presentation/screens/verify_otp_screen.dart';
import 'package:netsales/features/catalog/presentation/bindings/package_catalog_binding.dart';
import 'package:netsales/features/catalog/presentation/bindings/package_details_binding.dart';
import 'package:netsales/features/catalog/presentation/bindings/package_form_binding.dart';
import 'package:netsales/features/catalog/presentation/screens/package_catalog_screen.dart';
import 'package:netsales/features/catalog/presentation/screens/package_details_screen.dart';
import 'package:netsales/features/catalog/presentation/screens/package_form_screen.dart';
import 'package:netsales/features/requests/presentation/bindings/procurement_request_binding.dart';
import 'package:netsales/features/requests/presentation/bindings/network_procurement_review_binding.dart';
import 'package:netsales/features/requests/presentation/bindings/pos_procurement_orders_binding.dart';
import 'package:netsales/features/requests/presentation/bindings/pos_new_procurement_order_binding.dart';
import 'package:netsales/features/requests/presentation/screens/pos_new_procurement_order_screen.dart';
import 'package:netsales/features/requests/presentation/screens/procurement_orders_screen.dart';
import 'package:netsales/features/requests/presentation/screens/procurement_request_details_screen.dart';
import 'package:netsales/features/commercial/presentation/bindings/commercial_binding.dart';
import 'package:netsales/features/commercial/presentation/bindings/network_directory_binding.dart';
import 'package:netsales/features/commercial/presentation/bindings/network_details_binding.dart';
import 'package:netsales/features/commercial/presentation/bindings/network_relationships_binding.dart';
import 'package:netsales/features/commercial/presentation/bindings/pos_relationships_binding.dart';
import 'package:netsales/features/commercial/presentation/bindings/network_pos_lifecycle_binding.dart';
import 'package:netsales/features/commercial/presentation/screens/network_pos_lifecycle_screen.dart';
import 'package:netsales/features/membership/presentation/bindings/membership_binding.dart';
import 'package:netsales/features/membership/presentation/bindings/network_entity_membership_binding.dart';
import 'package:netsales/features/membership/presentation/bindings/pos_entity_membership_binding.dart';
import 'package:netsales/features/membership/presentation/screens/memberships_screen.dart';
import 'package:netsales/features/commercial/presentation/bindings/network_form_binding.dart';
import 'package:netsales/features/commercial/presentation/screens/network_form_screen.dart';
import 'package:netsales/features/commercial/presentation/bindings/pos_details_binding.dart';
import 'package:netsales/features/commercial/presentation/bindings/pos_form_binding.dart';
import 'package:netsales/features/commercial/presentation/screens/pos_form_screen.dart';
import 'package:netsales/features/commercial/presentation/screens/network_details_screen.dart';
import 'package:netsales/features/commercial/presentation/screens/pos_details_screen.dart';

import 'package:netsales/features/commercial/presentation/bindings/pos_directory_binding.dart';
import 'package:netsales/features/commercial/presentation/screens/network_directory_screen.dart';
import 'package:netsales/features/commercial/presentation/screens/pos_directory_screen.dart';

import 'package:netsales/features/commercial/presentation/screens/commercial_directory_screen.dart';
import 'package:netsales/features/invoices/presentation/bindings/invoice_binding.dart';
import 'package:netsales/features/invoices/presentation/screens/invoice_details_screen.dart';
import 'package:netsales/features/invoices/presentation/screens/invoices_screen.dart';
import 'package:netsales/features/invoices/presentation/screens/network_direct_invoice_screen.dart';
import 'package:netsales/features/expenses/presentation/bindings/expense_binding.dart';
import 'package:netsales/features/expenses/presentation/screens/expense_details_screen.dart';
import 'package:netsales/features/expenses/presentation/screens/expenses_screen.dart';
import 'package:netsales/features/expenses/presentation/screens/network_expense_form_screen.dart';
import 'package:netsales/features/notifications/presentation/bindings/notification_binding.dart';
import 'package:netsales/features/notifications/presentation/screens/notification_center_screen.dart';
import 'package:netsales/features/sms_settings/presentation/bindings/sms_settings_binding.dart';
import 'package:netsales/features/sms_settings/presentation/bindings/sms_network_settings_binding.dart';
import 'package:netsales/features/sms_settings/presentation/screens/sms_settings_screen.dart';
import 'package:netsales/features/sms_settings/presentation/screens/sms_network_settings_screen.dart';
import 'package:netsales/features/onboarding/presentation/bindings/onboarding_binding.dart';
import 'package:netsales/features/onboarding/presentation/bindings/welcome_binding.dart';
import 'package:netsales/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:netsales/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:netsales/features/splash/presentation/bindings/splash_binding.dart';
import 'package:netsales/features/splash/presentation/screens/splash_screen.dart';
import 'package:netsales/features/billing/presentation/bindings/billing_binding.dart';
import 'package:netsales/features/billing/presentation/screens/billing_workspace_screen.dart';
import 'package:netsales/features/billing/presentation/screens/billing_reports_screen.dart';
import 'package:netsales/features/workspace/presentation/bindings/network_workspace_binding.dart';
import 'package:netsales/features/workspace/presentation/bindings/pos_workspace_binding.dart';
import 'package:netsales/features/workspace/presentation/screens/network_workspace_shell_screen.dart';
import 'package:netsales/features/workspace/presentation/screens/pos_workspace_shell_screen.dart';
import 'package:netsales/features/wallet/presentation/bindings/network_wallet_statement_binding.dart';
import 'package:netsales/features/wallet/presentation/bindings/pos_wallet_statement_binding.dart';
import 'package:netsales/features/wallet/presentation/screens/network_wallet_statement_screen.dart';
import 'package:netsales/features/wallet/presentation/screens/pos_wallet_statement_screen.dart';
import 'package:netsales/widgets/charts/showcase/charts_showcase_binding.dart';
import 'package:netsales/widgets/charts/showcase/charts_showcase_screen.dart';
import 'package:netsales/widgets/dashboard_metrics/showcase/dashboard_metrics_showcase_binding.dart';
import 'package:netsales/widgets/dashboard_metrics/showcase/dashboard_metrics_showcase_screen.dart';
import 'package:netsales/widgets/data_grid/showcase/data_grid_showcase_binding.dart';
import 'package:netsales/widgets/data_grid/showcase/data_grid_showcase_screen.dart';
import 'package:netsales/widgets/feedback/states/custom_not_found_state.dart';
import 'package:netsales/widgets/feedback/custom_unauthorized.dart';

/// ============================================================================
/// سجل صفحات ومسارات التطبيق (Application Pages Register)
/// ============================================================================
abstract final class AppPages {
  AppPages._();

  static const String initial = AppRoutes.initial;

  static final List<GetPage<dynamic>> routes = [
    // 1. مسار البداية والفحص الأولي (Splash)
    GetPage(
      name: AppRoutes.initial,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: AppRoutes.aboutDeveloper,
      page: () => const AboutDeveloperScreen(),
      binding: AboutDeveloperBinding(),
    ),
    GetPage(
      name: AppRoutes.privacyPolicy,
      page: () => const PrivacyPolicyScreen(),
      binding: AboutDeveloperBinding(),
    ),
    GetPage(
      name: AppRoutes.termsAndLicenses,
      page: () => const TermsAndLicensesScreen(),
      binding: AboutDeveloperBinding(),
    ),

    // Not Found
    GetPage(name: AppRoutes.notFound, page: () => const CustomNotFoundState()),

    // Unauthorized Access Rejection (Deep Link Defense)
    GetPage(
      name: AppRoutes.unauthorized,
      page: () => CustomUnauthorized(
        isSessionBlocked: SessionService.to.isAccessBlocked,
        onSessionBlockedLogout: () async {
          await SessionService.to.terminateSession();
          await Get.offAllNamed<void>(AppRoutes.login);
        },
      ),
    ),

    // ========================================================================
    // 2. جولة التعريف والترحيب (Onboarding & Welcome)
    // ========================================================================
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
      middlewares: [GuestGuard()],
    ),
    GetPage(
      name: AppRoutes.welcome,
      page: () => const WelcomeScreen(),
      binding: WelcomeBinding(),
      middlewares: [GuestGuard()],
    ),

    // ========================================================================
    // 3. مسارات المصادقة العامة (Auth Routes)
    // ========================================================================
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
      middlewares: [GuestGuard()],
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: ForgotPasswordBinding(),
      middlewares: [GuestGuard()],
    ),
    GetPage(
      name: AppRoutes.verifyOtp,
      page: () => const VerifyOtpScreen(),
      binding: VerifyOtpBinding(),
    ),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => const ResetPasswordScreen(),
      binding: ResetPasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.twoFactorAuth,
      page: () => const TwoFactorAuthScreen(),
      binding: TwoFactorAuthBinding(),
    ),
    GetPage(
      name: AppRoutes.registerNetwork,
      page: () => const RegisterNetworkScreen(),
      binding: RegisterNetworkBinding(),
      middlewares: [GuestGuard()],
    ),
    GetPage(
      name: AppRoutes.registerPos,
      page: () => const RegisterPosScreen(),
      binding: RegisterPosBinding(),
      middlewares: [GuestGuard()],
    ),

    // ========================================================================
    // 4. مسارات مساحات العمل التشغيلية المحمية (Workspace Shell Routes)
    // ========================================================================
    // مسار التوجيه الافتراضي للوحة التحكم (يتم اعتراضه وتوجيهه حسب مساحة المستخدم)
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const SizedBox.shrink(),
      middlewares: [AuthGuard(), WorkspaceGuard()],
    ),

    // مساحة عمل مزود شبكة الإنترنت (Network Workspace)
    GetPage(
      name: AppRoutes.networkWorkspace,
      page: () => const NetworkWorkspaceShell(),
      binding: NetworkWorkspaceBinding(),
      middlewares: [
        AuthGuard(),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),

    // مساحة إدارة الفوترة والاشتراك الخاصة بمزود الشبكة.
    GetPage(
      name: AppRoutes.networkBillingWorkspace,
      page: () => const BillingWorkspaceScreen(),
      binding: BillingBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredRole: AppRoles.networkOwner),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),

    // تقارير الاشتراكات والفوترة لحساب الشبكة النشط.
    GetPage(
      name: AppRoutes.networkBillingReports,
      page: () => const BillingReportsScreen(),
      binding: BillingBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredRole: AppRoles.networkOwner),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),

    // مساحة عمل نقطة البيع والوكيل (POS Workspace)
    GetPage(
      name: AppRoutes.posWorkspace,
      page: () => const PosWorkspaceShell(),
      binding: PosWorkspaceBinding(),
      middlewares: [
        AuthGuard(),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),

    // ========================================================================
    // 5. مسارات الأمان والجلسات المعتمدة (Security & Active Sessions)
    // ========================================================================
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: AppRoutes.profileTwoFactorVerification,
      page: () => const ProfileTwoFactorVerificationScreen(),
      binding: ProfileBinding(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfileScreen(),
      binding: ProfileBinding(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: AppRoutes.userDevices,
      page: () => const UserDevicesScreen(),
      binding: UserDevicesBinding(),
      middlewares: [AuthGuard()],
    ),
    GetPage(
      name: AppRoutes.userSessions,
      page: () => const UserSessionsScreen(),
      binding: UserSessionsBinding(),
      middlewares: [AuthGuard()],
    ),

    // ========================================================================
    // 5.1 مسار مركز الإشعارات والتنبيهات الموجهة (Notification Center)
    // ========================================================================
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationCenterScreen(),
      binding: NotificationBinding(),
      middlewares: [AuthGuard()],
    ),

    GetPage(
      name: AppRoutes.smsSettings,
      page: () => const SmsSettingsScreen(),
      binding: SmsSettingsBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.smsSettingsView,
          requiredRole: AppRoles.networkOwner,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.smsSettingsNetworkRoute,
      page: () => const SmsNetworkSettingsScreen(),
      binding: SmsNetworkSettingsBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.smsSettingsView,
          requiredRole: AppRoles.networkOwner,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),

    // ========================================================================
    // 6. مسارات الكيانات والعلاقات التجارية (Commercial Entities & Relationships)
    // ========================================================================
    GetPage<bool?>(
      name: AppRoutes.networkEntityCreate,
      page: () => const NetworkFormScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        NetworkFormBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networksCreate,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage<bool?>(
      name: AppRoutes.networkEntityEdit,
      page: () => const NetworkFormScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        NetworkFormBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networksEdit,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage<bool?>(
      name: AppRoutes.networkEntityDetails,
      page: () => const NetworkDetailsScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        NetworkDetailsBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networksView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage<bool?>(
      name: AppRoutes.posEntityCreate,
      page: () => const PosFormScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        PosFormBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.posCreate),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),
    GetPage<bool?>(
      name: AppRoutes.posEntityEdit,
      page: () => const PosFormScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        PosFormBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.posEdit),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),
    GetPage<bool?>(
      name: AppRoutes.posEntityDetails,
      page: () => const PosDetailsScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        PosDetailsBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.posView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),

    GetPage(
      name: AppRoutes.networkEntityRelationships,
      page: () => CommercialDirectoryScreen(
        controllerTag: 'network-relationships-${Get.parameters['id']}',
      ),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        NetworkRelationshipsBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networksView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.posEntityRelationships,
      page: () => CommercialDirectoryScreen(
        controllerTag: 'pos-relationships-${Get.parameters['id']}',
      ),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        PosRelationshipsBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.posView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),

    GetPage(
      name: AppRoutes.networkEntityMembers,
      page: () => MembershipsScreen(
        isNetwork: true,
        controllerTag: 'network-members-${Get.parameters['id']}',
      ),
      binding: BindingsBuilder<void>(() {
        MembershipBinding().dependencies();
        NetworkEntityMembershipBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networkMembersView,
          requiredTenantScope: RoleScope.network,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.posEntityMembers,
      page: () => MembershipsScreen(
        isNetwork: false,
        controllerTag: 'pos-members-${Get.parameters['id']}',
      ),
      binding: BindingsBuilder<void>(() {
        MembershipBinding().dependencies();
        PosEntityMembershipBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.posMembersView,
          requiredTenantScope: RoleScope.pos,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),

    GetPage(
      name: AppRoutes.networkPosLifecycle,
      page: () => NetworkPosLifecycleScreen(
        controllerTag: 'network-pos-lifecycle-${Get.parameters['id']}',
      ),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        NetworkPosLifecycleBinding().dependencies();
      }),
      middlewares: [AuthGuard()],
    ),

    GetPage(
      name: AppRoutes.networkEntityDirectory,
      page: () => const NetworkDirectoryScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        NetworkDirectoryBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networksView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.posEntityDirectory,
      page: () => const PosDirectoryScreen(),
      binding: BindingsBuilder<void>(() {
        CommercialBinding().dependencies();
        PosDirectoryBinding().dependencies();
      }),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.posView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),

    GetPage(
      name: AppRoutes.posDirectory,
      page: () => const CommercialDirectoryScreen(isNetwork: true),
      binding: CommercialBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.posView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.linkedNetworksCatalog,
      page: () => const CommercialDirectoryScreen(isNetwork: false),
      binding: CommercialBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networksView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),

    // ========================================================================
    // 7. مسارات كتالوج الباقات والأسعار (Voucher Packages Catalog M5.1)
    // ========================================================================
    GetPage(
      name: AppRoutes.voucherPackagesCatalog,
      page: () => const PackageCatalogScreen(),
      binding: PackageCatalogBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.voucherPackagesView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.packageDetails,
      page: () => const PackageDetailsScreen(),
      binding: PackageDetailsBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.voucherPackagesView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.packageForm,
      page: () => const PackageFormScreen(),
      binding: PackageFormBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          anyPermissions: [
            AppPermissions.voucherPackagesCreate,
            AppPermissions.voucherPackagesEdit,
          ],
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),

    // ========================================================================
    // 8. مسارات دورة حياة طلبات التوريد والمشتريات (Procurement Requests M6)
    // ========================================================================
    GetPage(
      name: AppRoutes.procurementOrders,
      page: () => const ProcurementOrdersScreen(),
      binding: PosProcurementOrdersBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.requestsView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),
    GetPage(
      name: AppRoutes.newProcurementOrder,
      page: () => const PosNewProcurementOrderScreen(),
      binding: PosNewProcurementOrderBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          anyPermissions: [
            AppPermissions.requestsCreate,
            AppPermissions.requestsEdit,
          ],
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),
    GetPage(
      name: AppRoutes.supplyRequestsReview,
      page: () => const ProcurementOrdersScreen(isNetwork: true),
      binding: NetworkProcurementReviewBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.requestsView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.voucherRequestDetails,
      page: () => const ProcurementRequestDetailsScreen(),
      binding: ProcurementRequestBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.requestsView,
        ),
        WorkspaceGuard(),
      ],
    ),

    // ==========================================
    // 9. فواتير المبيعات والمشتريات والمحاسبة (Invoicing & Accounting)
    // ==========================================
    GetPage(
      name: AppRoutes.networkCreateSaleInvoice,
      page: () => const NetworkDirectInvoiceScreen(),
      binding: InvoiceBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.salesCreate,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.wholesaleInvoices,
      page: () => const InvoicesScreen(isNetwork: true),
      binding: InvoiceBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.salesView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.saleInvoiceDetails,
      page: () => const InvoiceDetailsScreen(isNetworkPerspective: true),
      binding: InvoiceBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.salesView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    GetPage(
      name: AppRoutes.purchaseInvoices,
      page: () => const InvoicesScreen(),
      binding: InvoiceBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.salesView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),
    GetPage(
      name: AppRoutes.purchaseInvoiceDetails,
      page: () => const InvoiceDetailsScreen(isNetworkPerspective: false),
      binding: InvoiceBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(requiredPermission: AppPermissions.salesView),
        WorkspaceGuard(targetWorkspace: AppWorkspace.pos),
      ],
    ),

    // ==========================================
    // 9.5. المصروفات التشغيلية لمزود الشبكة (Network Operating Expenses)
    // ==========================================
    // قائمة وسجل المصروفات التشغيلية لمزود الشبكة
    GetPage(
      name: AppRoutes.operatingExpenses,
      page: () => const ExpensesScreen(),
      binding: ExpenseBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          anyPermissions: [AppPermissions.expensesView],
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    // تفاصيل سند المصروف التشغيلي ومرفقاته
    GetPage(
      name: AppRoutes.operatingExpenseDetails,
      page: () => const ExpenseDetailsScreen(),
      binding: ExpenseBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          anyPermissions: [AppPermissions.expensesView],
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),
    // إنشاء وتسجيل سند مصروف تشغيلي جديد
    GetPage(
      name: AppRoutes.createOperatingExpense,
      page: () => const NetworkExpenseFormScreen(),
      binding: ExpenseBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          anyPermissions: [
            AppPermissions.expensesCreate,
            AppPermissions.expensesEdit,
          ],
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),

    // ==========================================
    // 10. محفظة نقطة البيع ودفتر الأستاذ (POS Wallet & Ledger)
    // ==========================================
    GetPage(
      name: AppRoutes.posWalletStatement,
      page: () => const PosWalletStatementScreen(),
      binding: PosWalletStatementBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.posWalletsView,
        ),
        // Network members may inspect linked POS wallets with their
        // Network-scoped grant; require a valid workspace without forcing POS.
        WorkspaceGuard(),
      ],
    ),
    GetPage(
      name: AppRoutes.networkWalletStatement,
      page: () => const NetworkWalletStatementScreen(),
      binding: NetworkWalletStatementBinding(),
      middlewares: [
        AuthGuard(),
        PermissionGuardMiddleware(
          requiredPermission: AppPermissions.networkWalletsView,
        ),
        WorkspaceGuard(targetWorkspace: AppWorkspace.network),
      ],
    ),

    // Developer-only visual verification; omitted from release builds.
    if (kDebugMode)
      GetPage<dynamic>(
        name: AppRoutes.dashboardMetricsShowcase,
        page: () => const DashboardMetricsShowcaseScreen(),
        binding: DashboardMetricsShowcaseBinding(),
      ),
    // Developer-only Syncfusion Charts showcase; omitted from release builds.
    if (kDebugMode)
      GetPage<dynamic>(
        name: AppRoutes.chartsShowcase,
        page: () => const ChartsShowcaseScreen(),
        binding: ChartsShowcaseBinding(),
      ),
    // Developer-only DataGrid showcase; omitted from release builds.
    if (kDebugMode)
      GetPage<dynamic>(
        name: AppRoutes.dataGridShowcase,
        page: () => const DataGridShowcaseScreen(),
        binding: DataGridShowcaseBinding(),
      ),
  ];
}
