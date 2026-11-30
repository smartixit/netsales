import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/config/app_environment.dart';

void main() {
  group('AppEnvironment security defaults', () {
    test('unknown/default build environment fails closed to production', () {
      expect(AppEnvironment.current, AppEnv.prod);
      expect(AppEnvironment.isProd, isTrue);
      expect(AppEnvironment.isDev, isFalse);
    });

    test('default production build never enables bad TLS certificate acceptance', () {
      expect(AppEnvironment.allowBadCertificates, isFalse);
      expect(AppEnvironment.apiBaseUrl, startsWith('https://'));
    });
  });
}
