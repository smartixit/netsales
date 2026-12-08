import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/commercial/data/datasources/commercial_remote_data_source.dart';
import 'package:netsales/features/commercial/data/repositories/commercial_repository_impl.dart';

class _DeleteMessageRemoteDataSource implements CommercialRemoteDataSource {
  static const networkMessage = 'تم نقل الشبكة إلى المحذوفات وفق سياسة النظام.';
  static const posMessage = 'تم نقل نقطة البيع إلى المحذوفات وفق سياسة النظام.';

  @override
  Future<String> deleteNetwork(int networkId) async => networkMessage;

  @override
  Future<String> deletePos(int posId) async => posMessage;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('CommercialRepositoryImpl delete operation messages', () {
    late CommercialRepositoryImpl repository;

    setUp(() {
      repository = CommercialRepositoryImpl(_DeleteMessageRemoteDataSource());
    });

    test('preserves the backend network deletion message', () async {
      final result = await repository.deleteNetwork(14);

      expect(
        result.message,
        _DeleteMessageRemoteDataSource.networkMessage,
      );
    });

    test('preserves the backend POS deletion message', () async {
      final result = await repository.deletePos(29);

      expect(
        result.message,
        _DeleteMessageRemoteDataSource.posMessage,
      );
    });
  });
}
