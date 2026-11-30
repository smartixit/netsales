import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/config/app_environment.dart';
import 'package:netsales/core/services/api_service.dart';

void main() {
  group('Production TLS trust boundary', () {
    test(
      'rejects a self-signed MITM before a substituted server keyset is delivered',
      () async {
        expect(AppEnvironment.allowBadCertificates, isFalse);

        final certificate = File(
          'test/fixtures/security/untrusted_tls_cert.pem',
        ).readAsBytesSync();
        final privateKey = base64.decode(
          File(
            'test/fixtures/security/untrusted_tls_key.b64',
          ).readAsStringSync().trim(),
        );

        final serverContext = SecurityContext()
          ..useCertificateChainBytes(certificate)
          ..usePrivateKeyBytes(privateKey);

        final server = await HttpServer.bindSecure(
          InternetAddress.loopbackIPv4,
          0,
          serverContext,
        );

        var attackerReceivedRequest = false;
        final subscription = server.listen((request) async {
          attackerReceivedRequest = true;
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'success': true,
              'data': {
                'keys': [
                  {
                    'kid': 'attacker-key',
                    'crv': 'X25519',
                    'public_key': List.filled(64, 'a').join(),
                  },
                  {
                    'kid': 'attacker-signing-key',
                    'crv': 'Ed25519',
                    'public_key': List.filled(64, 'b').join(),
                  },
                ],
              },
            }),
          );
          await request.response.close();
        });

        final api = ApiService.instance.dio;
        final originalBaseUrl = api.options.baseUrl;
        // The connectivity guard checks public internet access, which is
        // unrelated to this loopback TLS test. Remove only that guard so the
        // real Dio adapter and remaining ApiService interceptors are exercised.
        final connectivityGuard = api.interceptors.first;
        api.interceptors.removeAt(0);
        api.options.baseUrl = 'https://127.0.0.1:${server.port}';

        try {
          await expectLater(
            api.get<dynamic>('/security/public-keys'),
            throwsA(
              isA<DioException>().having(
                (error) => error.type,
                'Dio error type',
                DioExceptionType.connectionError,
              ),
            ),
          );

          expect(
            attackerReceivedRequest,
            isFalse,
            reason:
                'ApiService must reject the untrusted TLS peer before any interceptor can accept the substituted keyset.',
          );
        } finally {
          api.options.baseUrl = originalBaseUrl;
          api.interceptors.insert(0, connectivityGuard);
          await subscription.cancel();
          await server.close(force: true);
        }
      },
    );
  });
}
