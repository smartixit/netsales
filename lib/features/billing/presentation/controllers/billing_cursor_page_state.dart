import 'package:get/get.dart';

/// Observable contract shared by legacy and typed billing collections.
abstract interface class BillingCollectionPage<T> {
  RxList<T> get items;
  RxBool get isLoadingMore;
  RxnString get loadMoreError;
  RxBool get isLoadingFirstPage;
  RxnString get firstPageError;
  bool get hasMore;
}

/// Cursor-backed state for one independently pageable billing collection.
class BillingCursorPageState
    implements BillingCollectionPage<Map<String, dynamic>> {
  BillingCursorPageState({required this.identityKey});

  final String identityKey;
  @override
  final RxList<Map<String, dynamic>> items = <Map<String, dynamic>>[].obs;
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

  int beginRefresh({bool clearItems = false, bool clearCursor = false}) {
    _revision++;
    if (clearItems) {
      items.clear();
      _hasLoadedFirstPage = false;
    }
    if (clearCursor || clearItems) {
      nextCursor = null;
      _seenCursors.clear();
    }
    isLoadingMore.value = false;
    loadMoreError.value = null;
    isLoadingFirstPage.value = true;
    firstPageError.value = null;
    return _revision;
  }

  int reset() {
    final revision = beginRefresh(clearItems: true, clearCursor: true);
    isLoadingFirstPage.value = false;
    return revision;
  }

  void failFirstPage(String message, {required int revision}) {
    if (revision != _revision) return;
    firstPageError.value = message;
    isLoadingFirstPage.value = false;
  }

  int replace(Map<String, dynamic> page) {
    final revision = beginRefresh(clearItems: true, clearCursor: true);
    final rows = _extractRows(page);
    items.assignAll(_deduplicate(rows));
    nextCursor = _extractNextCursor(page);
    if (nextCursor != null) _seenCursors.add(nextCursor!);
    isLoadingFirstPage.value = false;
    firstPageError.value = null;
    _hasLoadedFirstPage = true;
    return revision;
  }

  void append(
    Map<String, dynamic> page, {
    required int revision,
    required String requestedCursor,
  }) {
    if (revision != _revision) return;
    final next = _extractNextCursor(page);
    if (next != null && (next == requestedCursor || !_seenCursors.add(next))) {
      throw StateError('The billing API returned a repeated cursor.');
    }
    final known = items
        .map((row) => row[identityKey]?.toString())
        .whereType<String>()
        .toSet();
    for (final row in _extractRows(page)) {
      final identity = row[identityKey]?.toString();
      if (identity == null || known.add(identity)) {
        items.add(row);
      }
    }
    nextCursor = next;
    loadMoreError.value = null;
  }

  int get revision => _revision;

  static List<Map<String, dynamic>> _extractRows(Map<String, dynamic> page) {
    dynamic raw = page['data'] ?? page['items'];
    if (raw is Map<String, dynamic>) {
      raw = raw['data'] ?? raw['items'];
    }
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList(growable: false);
  }

  List<Map<String, dynamic>> _deduplicate(List<Map<String, dynamic>> rows) {
    final seen = <String>{};
    return rows
        .where((row) {
          final identity = row[identityKey]?.toString();
          return identity == null || seen.add(identity);
        })
        .toList(growable: false);
  }

  static String? _extractNextCursor(Map<String, dynamic> page) {
    dynamic next = page['next_page_url'];
    dynamic links = page['links'];
    if (next == null && links is Map) next = links['next'];
    if (next == null && page['data'] is Map) {
      final nested = Map<String, dynamic>.from(page['data'] as Map);
      next = nested['next_page_url'];
      final nestedLinks = nested['links'];
      if (next == null && nestedLinks is Map) next = nestedLinks['next'];
    }
    if (next is! String || next.isEmpty) return null;
    return Uri.tryParse(next)?.queryParameters['cursor'];
  }
}
