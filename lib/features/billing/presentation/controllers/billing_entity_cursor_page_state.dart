import 'package:get/get.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_cursor_page_state.dart';

/// Reactive presentation state for a typed domain cursor page.
class BillingEntityCursorPage<T> implements BillingCollectionPage<T> {
  BillingEntityCursorPage({required this.identityOf});

  final Object? Function(T item) identityOf;

  @override
  final RxList<T> items = <T>[].obs;
  @override
  final RxBool isLoadingMore = false.obs;
  @override
  final RxnString loadMoreError = RxnString();
  @override
  final RxBool isLoadingFirstPage = false.obs;
  @override
  final RxnString firstPageError = RxnString();

  String? nextCursor;
  int _revision = 0;
  bool _hasLoadedFirstPage = false;
  final Set<String> _seenCursors = <String>{};

  @override
  bool get hasMore => nextCursor != null && nextCursor!.isNotEmpty;

  bool get hasLoadedFirstPage => _hasLoadedFirstPage;
  int get revision => _revision;

  int beginRefresh({bool clearItems = false}) {
    _revision++;
    if (clearItems) {
      items.clear();
      nextCursor = null;
      _seenCursors.clear();
      _hasLoadedFirstPage = false;
    }
    isLoadingMore.value = false;
    loadMoreError.value = null;
    isLoadingFirstPage.value = true;
    firstPageError.value = null;
    return _revision;
  }

  int reset() {
    final revision = beginRefresh(clearItems: true);
    isLoadingFirstPage.value = false;
    return revision;
  }

  void failFirstPage(String message, {required int revision}) {
    if (revision != _revision) return;
    firstPageError.value = message;
    isLoadingFirstPage.value = false;
  }

  void replace(BillingCursorPageEntity<T> page, {required int revision}) {
    if (revision != _revision) return;
    items.assignAll(_deduplicate(page.items));
    nextCursor = page.nextCursor;
    _seenCursors
      ..clear()
      ..addAll(nextCursor == null ? const <String>[] : [nextCursor!]);
    isLoadingFirstPage.value = false;
    firstPageError.value = null;
    loadMoreError.value = null;
    _hasLoadedFirstPage = true;
  }

  void append(
    BillingCursorPageEntity<T> page, {
    required int revision,
    required String requestedCursor,
  }) {
    if (revision != _revision) return;
    final next = page.nextCursor;
    if (next != null && (next == requestedCursor || !_seenCursors.add(next))) {
      throw StateError('The billing API returned a repeated cursor.');
    }

    final known = items.map(_identity).whereType<String>().toSet();
    for (final item in page.items) {
      final identity = _identity(item);
      if (identity == null || known.add(identity)) {
        items.add(item);
      }
    }
    nextCursor = next;
    loadMoreError.value = null;
  }

  String? _identity(T item) {
    final value = identityOf(item);
    if (value == null) return null;
    return value.toString();
  }

  List<T> _deduplicate(List<T> source) {
    final seen = <String>{};
    return source
        .where((item) {
          final identity = _identity(item);
          return identity == null || seen.add(identity);
        })
        .toList(growable: false);
  }
}
