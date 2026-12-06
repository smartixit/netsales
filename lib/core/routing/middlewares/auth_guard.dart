import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// ============================================================================
/// وسائط حماية المسارات (Route Guards Middlewares)
/// ============================================================================

/// حارس المصادقة (AuthGuard): يمنع الدخول للمسارات المحمية لغير المسجلين
class AuthGuard extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<SessionService>() ||
        !SessionService.to.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackbar.show(
          title: 'تسجيل الدخول مطلوب',
          message: AppException.sanitizeMessage(
            const UnauthenticatedException(
              'يرجى تسجيل الدخول للوصول إلى هذه الصفحة',
            ),
          ),
          type: SnackType.warning,
        );
      });
      return const RouteSettings(name: AppRoutes.login);
    }
    if (SessionService.to.isAccessBlocked ||
        SessionService.to.currentUser?.isPlatformUser == true) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }
    if (!SessionService.to.isSessionVerified) {
      return const RouteSettings(name: AppRoutes.initial);
    }

    // الحزام الأمني: منع الوصول لأي صفحة إذا كان تغيير كلمة المرور إلزامياً
    if (SessionService.to.mustChangePassword &&
        route != AppRoutes.resetPassword) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackbar.show(
          title: 'تغيير كلمة المرور إلزامي',
          message: 'يجب تعيين كلمة مرور جديدة لحسابك قبل متابعة استخدام النظام',
          type: SnackType.warning,
        );
      });
      return const RouteSettings(name: AppRoutes.resetPassword);
    }

    return null;
  }
}

/// حارس الضيف (GuestGuard): يمنع المستخدم المسجل من العودة لصفحات تسجيل الدخول
class GuestGuard extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (Get.isRegistered<SessionService>() &&
        (SessionService.to.isAccessBlocked ||
            (SessionService.to.isAuthenticated &&
                SessionService.to.currentUser?.isPlatformUser == true))) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    if (Get.isRegistered<SessionService>() &&
        SessionService.to.isAuthenticated &&
        !SessionService.to.isSessionVerified) {
      return const RouteSettings(name: AppRoutes.initial);
    }

    if (Get.isRegistered<SessionService>() &&
        SessionService.to.isAuthenticated &&
        SessionService.to.isSessionVerified) {
      if (SessionService.to.mustChangePassword) {
        return const RouteSettings(name: AppRoutes.resetPassword);
      }
      return const RouteSettings(name: AppRoutes.dashboard);
    }
    return null;
  }
}

/// حارس الصلاحيات (PermissionGuardMiddleware): يتحقق من امتلاك الصلاحية المطلوبة
class PermissionGuardMiddleware extends GetMiddleware {
  final String? requiredPermission;
  final List<String>? anyPermissions;
  final String? requiredRole;
  final List<String>? anyRoles;
  final RoleScope? requiredTenantScope;

  PermissionGuardMiddleware({
    this.requiredPermission,
    this.anyPermissions,
    this.requiredRole,
    this.anyRoles,
    this.requiredTenantScope,
    int? priority,
  }) : _priority = priority ?? 3;

  final int _priority;

  @override
  int? get priority => _priority;

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<SessionService>() ||
        !SessionService.to.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomSnackbar.show(
          title: 'تسجيل الدخول مطلوب',
          message: AppException.sanitizeMessage(
            const UnauthenticatedException('يرجى تسجيل الدخول للمتابعة'),
          ),
          type: SnackType.warning,
        );
      });
      return const RouteSettings(name: AppRoutes.login);
    }

    if (SessionService.to.isAccessBlocked ||
        SessionService.to.currentUser?.isPlatformUser == true) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    if (!SessionService.to.isSessionVerified) {
      return const RouteSettings(name: AppRoutes.initial);
    }

    if (SessionService.to.mustChangePassword &&
        route != AppRoutes.resetPassword) {
      return const RouteSettings(name: AppRoutes.resetPassword);
    }

    if (!Get.isRegistered<PermissionService>()) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    final perm = PermissionService.to;

    // التحقق من الدور
    if (requiredRole != null && !perm.hasRole(requiredRole!)) {
      _notifyDenied('يتطلب هذا المسار دور: $requiredRole');
      return const RouteSettings(name: AppRoutes.unauthorized);
    }
    if (anyRoles != null && !perm.hasAnyRole(anyRoles!)) {
      _notifyDenied('لا تملك أحد الأدوار المطلوبة للوصول لهذا المسار');
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    // Resolve entity-scoped routes against the exact tenant membership,
    // never against a different globally selected tenant in the same workspace.
    if (requiredPermission != null) {
      final allowed = requiredTenantScope == null
          ? perm.can(requiredPermission!)
          : WorkspaceService.to.hasPermissionForTenant(
              requiredTenantScope!,
              int.tryParse(Get.parameters['id'] ?? '') ?? 0,
              requiredPermission!,
            );
      if (!allowed) {
        _notifyDenied('يتطلب هذا المسار صلاحية: $requiredPermission');
        return const RouteSettings(name: AppRoutes.unauthorized);
      }
    }
    if (anyPermissions != null && !perm.canAny(anyPermissions!)) {
      _notifyDenied('لا تملك أي من الصلاحيات المطلوبة للوصول لهذا المسار');
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    return null;
  }

  void _notifyDenied([String? reason]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CustomSnackbar.show(
        title: 'صلاحية غير متوفرة',
        message: AppException.sanitizeMessage(
          PermissionDeniedException(
            reason ?? 'ليس لديك الصلاحية الكافية للوصول إلى هذا المسار',
          ),
        ),
        type: SnackType.warning,
      );
    });
  }
}
