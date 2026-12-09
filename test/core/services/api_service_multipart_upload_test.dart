import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/services/api_service.dart';
import 'package:netsales/features/commercial/data/models/network_model.dart';
import 'package:netsales/features/commercial/data/models/pos_model.dart';

void main() {
  group('ApiService multipart uploads', () {
    test(
      'parses network and POS models from dynamic Dio multipart responses',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        final requestMethods = <String>[];
        final uploadPaths = <String>[];
        final subscription = server.listen((request) async {
          requestMethods.add(request.method);
          if (request.method == 'POST') {
            uploadPaths.add(request.uri.path);
            await request.drain<void>();
          }

          final data = switch (request.uri.path) {
            '/networks/1' => <String, dynamic>{
              'network_id': 1,
              'owner_id': 10,
              'network_name': 'Test network',
              'network_phone_number': '700000001',
            },
            '/pos/2' => <String, dynamic>{
              'pos_id': 2,
              'owner_id': 10,
              'pos_uuid': 'test-pos-uuid',
              'pos_name': 'Test POS',
              'pos_phone_number': '700000002',
            },
            _ => null,
          };

          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({
              'success': true,
              'message': 'Upload completed',
              'data': data,
            }),
          );
          await request.response.close();
        });

        final api = ApiService.instance;
        final dio = api.dio;
        final originalBaseUrl = dio.options.baseUrl;
        final originalInterceptors = List.of(dio.interceptors);
        final temporaryDirectory = await Directory.systemTemp.createTemp(
          'netsales-multipart-upload-test-',
        );

        dio.interceptors.clear();
        dio.options.baseUrl =
            'http://${server.address.address}:${server.port}';

        try {
          final networkLogo = File(
            '${temporaryDirectory.path}/network.png',
          );
          await networkLogo.writeAsBytes([1, 2, 3]);

          final networkResponse = await api.uploadFile<NetworkModel>(
            '/networks/1',
            filePath: networkLogo.path,
            fileField: 'network_profile_logo',
            fromJson: (json) =>
                NetworkModel.fromJson(json as Map<String, dynamic>),
          );

          expect(networkResponse.success, isTrue, reason: networkResponse.message);
          expect(networkResponse.data?.networkId, 1);

          final posLogo = File('${temporaryDirectory.path}/pos.png');
          await posLogo.writeAsBytes([4, 5, 6]);

          final posResponse = await api.uploadFile<PosModel>(
            '/pos/2',
            filePath: posLogo.path,
            fileField: 'pos_profile_logo',
            fromJson: (json) =>
                PosModel.fromJson(json as Map<String, dynamic>),
          );

          expect(posResponse.success, isTrue, reason: posResponse.message);
          expect(posResponse.data?.posId, 2);

          expect(requestMethods, ['GET', 'POST', 'GET', 'POST']);
          expect(uploadPaths, ['/networks/1', '/pos/2']);
        } finally {
          dio.options.baseUrl = originalBaseUrl;
          dio.interceptors
            ..clear()
            ..addAll(originalInterceptors);
          await subscription.cancel();
          await server.close(force: true);
          await temporaryDirectory.delete(recursive: true);
        }
      },
    );
  });
}
