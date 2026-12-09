import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_networks_page_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_page_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_trashed_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_trashed_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/restore_network_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/restore_pos_use_case.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_directory_controller.dart';

const _network = NetworkEntity(
  networkId: 5,
  ownerId: 1,
  networkName: 'شبكة الاختبار',
  networkPhoneNumber: '771111111',
);
const _nextNetwork = NetworkEntity(
  networkId: 6,
  ownerId: 1,
  networkName: 'شبكة أخرى',
  networkPhoneNumber: '772222222',
);
const _pos = PosEntity(
  posId: 7,
  ownerId: 2,
  posUuid: 'POS-7',
  posName: 'نقطة الاختبار',
  posPhoneNumber: '773333333',
);
const _nextPos = PosEntity(
  posId: 8,
  ownerId: 2,
  posUuid: 'POS-8',
  posName: 'نقطة أخرى',
  posPhoneNumber: '774444444',
);

class _DirectoryRepository implements CommercialRepository {
  Completer<PaginatedList<NetworkEntity>>? pendingNetworkRefresh;
  Completer<PaginatedList<PosEntity>>? pendingPosRefresh;
  Completer<PaginatedList<NetworkEntity>>? pendingNetworkPage;
  Completer<PaginatedList<PosEntity>>? pendingPosPage;
  Object? nextNetworkRefreshError;
  Object? nextPosRefreshError;

  @override
  Future<PaginatedList<NetworkEntity>> getNetworksPage({
    String? search,
    String? status,
    String? cursor,
    int perPage = 15,
  }) async {
    if (cursor != null) {
      final pending = pendingNetworkPage;
      pendingNetworkPage = null;
      if (pending != null) return pending.future;
      return const PaginatedList(items: [_nextNetwork]);
    }

    final pending = pendingNetworkRefresh;
    pendingNetworkRefresh = null;
    if (pending != null) return pending.future;
    final error = nextNetworkRefreshError;
    nextNetworkRefreshError = null;
    if (error != null) throw error;
    return const PaginatedList(items: [_network], nextCursor: 'network-next');
  }

  @override
  Future<PaginatedList<NetworkEntity>> getTrashedNetworks({
    String? search,
    String? cursor,
    int perPage = 15,
  }) async => const PaginatedList(items: []);

  @override
  Future<void> restoreNetwork(int networkId) async {}

  @override
  Future<PaginatedList<PosEntity>> getPosPage({
    String? search,
    String? status,
    String? cursor,
    int perPage = 15,
  }) async {
    if (cursor != null) {
      final pending = pendingPosPage;
      pendingPosPage = null;
      if (pending != null) return pending.future;
      return const PaginatedList(items: [_nextPos]);
    }

    final pending = pendingPosRefresh;
    pendingPosRefresh = null;
    if (pending != null) return pending.future;
    final error = nextPosRefreshError;
    nextPosRefreshError = null;
    if (error != null) throw error;
    return const PaginatedList(items: [_pos], nextCursor: 'pos-next');
  }

  @override
  Future<PaginatedList<PosEntity>> getTrashedPos({
    String? search,
    String? cursor,
    int perPage = 15,
  }) async => const PaginatedList(items: []);

  @override
  Future<void> restorePos(int posId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NetworkDirectoryController refresh lifecycle', () {
    late _DirectoryRepository repository;
    late NetworkDirectoryController controller;

    setUp(() {
      repository = _DirectoryRepository();
      controller = NetworkDirectoryController(
        GetNetworksPageUseCase(repository),
        GetTrashedNetworksUseCase(repository),
        RestoreNetworkUseCase(repository),
      );
    });

    tearDown(() => controller.onClose());

    test('clears current rows while a full refresh is pending', () async {
      await controller.refreshDirectory();
      expect(controller.networks, const [_network]);

      final pending = Completer<PaginatedList<NetworkEntity>>();
      repository.pendingNetworkRefresh = pending;
      final refresh = controller.refreshDirectory();

      expect(controller.isLoading.value, isTrue);
      expect(controller.networks, isEmpty);

      pending.complete(const PaginatedList(items: [_nextNetwork]));
      await refresh;

      expect(controller.isLoading.value, isFalse);
      expect(controller.networks, const [_nextNetwork]);
    });

    test('preserves current rows while loading the next cursor page', () async {
      await controller.refreshDirectory();

      final pending = Completer<PaginatedList<NetworkEntity>>();
      repository.pendingNetworkPage = pending;
      final loadMore = controller.loadMore();

      expect(controller.isLoadingMore.value, isTrue);
      expect(controller.networks, const [_network]);

      pending.complete(const PaginatedList(items: [_nextNetwork]));
      await loadMore;

      expect(controller.isLoadingMore.value, isFalse);
      expect(controller.networks, const [_network, _nextNetwork]);
    });

    test(
      'clears stale rows and exposes the error after a failed refresh',
      () async {
        await controller.refreshDirectory();
        repository.nextNetworkRefreshError = const AppException(
          'تعذر تحديث الشبكات',
        );

        await controller.refreshDirectory();

        expect(controller.networks, isEmpty);
        expect(controller.errorMessage.value, isNotNull);
        expect(controller.isLoading.value, isFalse);
      },
    );
  });

  group('PosDirectoryController refresh lifecycle', () {
    late _DirectoryRepository repository;
    late PosDirectoryController controller;

    setUp(() {
      repository = _DirectoryRepository();
      controller = PosDirectoryController(
        GetPosPageUseCase(repository),
        GetTrashedPosUseCase(repository),
        RestorePosUseCase(repository),
      );
    });

    tearDown(() => controller.onClose());

    test('clears current rows while a full refresh is pending', () async {
      await controller.refreshDirectory();
      expect(controller.points, const [_pos]);

      final pending = Completer<PaginatedList<PosEntity>>();
      repository.pendingPosRefresh = pending;
      final refresh = controller.refreshDirectory();

      expect(controller.isLoading.value, isTrue);
      expect(controller.points, isEmpty);

      pending.complete(const PaginatedList(items: [_nextPos]));
      await refresh;

      expect(controller.isLoading.value, isFalse);
      expect(controller.points, const [_nextPos]);
    });

    test('preserves current rows while loading the next cursor page', () async {
      await controller.refreshDirectory();

      final pending = Completer<PaginatedList<PosEntity>>();
      repository.pendingPosPage = pending;
      final loadMore = controller.loadMore();

      expect(controller.isLoadingMore.value, isTrue);
      expect(controller.points, const [_pos]);

      pending.complete(const PaginatedList(items: [_nextPos]));
      await loadMore;

      expect(controller.isLoadingMore.value, isFalse);
      expect(controller.points, const [_pos, _nextPos]);
    });

    test(
      'clears stale rows and exposes the error after a failed refresh',
      () async {
        await controller.refreshDirectory();
        repository.nextPosRefreshError = const AppException(
          'تعذر تحديث نقاط البيع',
        );

        await controller.refreshDirectory();

        expect(controller.points, isEmpty);
        expect(controller.errorMessage.value, isNotNull);
        expect(controller.isLoading.value, isFalse);
      },
    );
  });
}
