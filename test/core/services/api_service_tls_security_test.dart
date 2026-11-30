import 'dart:convert';
import 'dart:io';

import 'package:dio/io.dart';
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

        final adapter =
            ApiService.instance.dio.httpClientAdapter as IOHttpClientAdapter;
        final client = adapter.createHttpClient!();

        try {
          await expectLater(
            () async {
              final request = await client.getUrl(
                Uri.parse(
                  'https://127.0.0.1:${server.port}/security/public-keys',
                ),
              );
              await request.close();
            },
            throwsA(
              anyOf(
                isA<HandshakeException>(),
                isA<TlsException>(),
              ),
            ),
          );

          expect(
            attackerReceivedRequest,
            isFalse,
            reason:
                'The client must reject the untrusted TLS peer before it can deliver a substituted keyset.',
          );
        } finally {
          client.close(force: true);
          await subscription.cancel();
          await server.close(force: true);
        }
      },
    );
  });
}
