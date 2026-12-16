import 'package:flutter/foundation.dart';

class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<T> items;
  final bool hasMore;
  final String? nextCursor;
}

/// Reusable pagination & request-deduplication controller for Step 7 live feeds.
class PaginationController<T> extends ChangeNotifier {
  PaginationController({required this.fetchPage, this.pageSize = 20});

  final Future<PagedResult<T>> Function(String? cursor, int limit) fetchPage;
  final int pageSize;

  final List<T> _items = [];
  bool _isFetching = false;
  bool _hasMore = true;
  String? _nextCursor;
  String? _error;

  List<T> get items => List.unmodifiable(_items);
  bool get isFetching => _isFetching;
  bool get hasMore => _hasMore;
  String? get error => _error;

  Future<void> loadInitial() async {
    if (_isFetching) return;
    _items.clear();
    _nextCursor = null;
    _hasMore = true;
    await loadMore();
  }

  Future<void> loadMore() async {
    if (_isFetching || !_hasMore) return;
    _isFetching = true;
    _error = null;
    notifyListeners();

    try {
      final res = await fetchPage(_nextCursor, pageSize);
      _items.addAll(res.items);
      _hasMore = res.hasMore;
      _nextCursor = res.nextCursor;
    } catch (_) {
      _error = 'Unable to load records. Please try again.';
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }
}

