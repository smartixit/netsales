import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_entity_cursor_page_state.dart';

void main() {
  group('BillingEntityCursorPage', () {
    test('replaces a typed page and exposes its cursor', () {
      final state = BillingEntityCursorPage<int>(identityOf: (item) => item);
      final revision = state.beginRefresh();

      state.replace(
        const BillingCursorPageEntity<int>(
          items: [1, 2],
          nextCursor: 'cursor-one',
        ),
        revision: revision,
      );

      expect(state.items, [1, 2]);
      expect(state.nextCursor, 'cursor-one');
      expect(state.hasMore, isTrue);
      expect(state.hasLoadedFirstPage, isTrue);
      expect(state.isLoadingFirstPage.value, isFalse);
    });

    test('preserves prior rows and cursor when refresh fails', () {
      final state = BillingEntityCursorPage<int>(identityOf: (item) => item);
      final initialRevision = state.beginRefresh();
      state.replace(
        const BillingCursorPageEntity<int>(
          items: [7],
          nextCursor: 'cursor-old',
        ),
        revision: initialRevision,
      );

      final refreshRevision = state.beginRefresh();
      state.failFirstPage('تعذر التحديث', revision: refreshRevision);

      expect(state.items, [7]);
      expect(state.nextCursor, 'cursor-old');
      expect(state.hasMore, isTrue);
      expect(state.firstPageError.value, 'تعذر التحديث');
      expect(state.isLoadingFirstPage.value, isFalse);
    });

    test('appends unique records and advances the cursor', () {
      final state = BillingEntityCursorPage<int>(identityOf: (item) => item);
      final revision = state.beginRefresh();
      state.replace(
        const BillingCursorPageEntity<int>(
          items: [1, 2],
          nextCursor: 'cursor-one',
        ),
        revision: revision,
      );

      state.append(
        const BillingCursorPageEntity<int>(
          items: [2, 3],
          nextCursor: 'cursor-two',
        ),
        revision: revision,
        requestedCursor: 'cursor-one',
      );

      expect(state.items, [1, 2, 3]);
      expect(state.nextCursor, 'cursor-two');
      expect(state.loadMoreError.value, isNull);
    });

    test('rejects a repeated cursor before mutating the collection', () {
      final state = BillingEntityCursorPage<int>(identityOf: (item) => item);
      final revision = state.beginRefresh();
      state.replace(
        const BillingCursorPageEntity<int>(
          items: [1],
          nextCursor: 'cursor-one',
        ),
        revision: revision,
      );

      expect(
        () => state.append(
          const BillingCursorPageEntity<int>(
            items: [2],
            nextCursor: 'cursor-one',
          ),
          revision: revision,
          requestedCursor: 'cursor-one',
        ),
        throwsStateError,
      );

      expect(state.items, [1]);
      expect(state.nextCursor, 'cursor-one');
    });

    test('ignores a response from an invalidated generation', () {
      final state = BillingEntityCursorPage<int>(identityOf: (item) => item);
      final oldRevision = state.beginRefresh();
      state.beginRefresh(clearItems: true);

      state.replace(
        const BillingCursorPageEntity<int>(
          items: [99],
          nextCursor: 'cursor-old',
        ),
        revision: oldRevision,
      );

      expect(state.items, isEmpty);
      expect(state.hasMore, isFalse);
      expect(state.hasLoadedFirstPage, isFalse);
    });
  });
}
