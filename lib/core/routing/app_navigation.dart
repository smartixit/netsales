import 'package:get/get.dart';

/// Typed result boundary for GetX named-route navigation.
///
/// GetX normalizes named routes through its route tree before Navigator creates
/// the route. The normalized route is dynamic, so requesting a narrower
/// Navigator route type can fail before the destination is opened.
/// Keep the Navigator contract dynamic and validate the popped result here.
abstract final class AppNavigation {
  AppNavigation._();

  /// Opens [route] and validates its result after the route is popped.
  ///
  /// A route dismissed without a result returns null. A non-null result must
  /// match [T], otherwise a StateError reports a route contract violation.
  static Future<T?> toNamedResult<T extends Object>(
    String route, {
    Object? arguments,
  }) async {
    final dynamic result = await Get.toNamed<dynamic>(
      route,
      arguments: arguments,
    );

    if (result == null) return null;
    if (result is T) return result;

    throw StateError(
      'Named route "$route" returned ${result.runtimeType}; expected $T or null.',
    );
  }
}
