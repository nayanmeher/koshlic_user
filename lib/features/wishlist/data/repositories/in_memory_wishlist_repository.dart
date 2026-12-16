import 'dart:async';

import '../../../../core/utils/current_then_changes.dart';
import '../../domain/repositories/wishlist_repository.dart';

/// Keeps the wishlist in memory, for tests and builds without Supabase keys.
class InMemoryWishlistRepository implements WishlistRepository {
  InMemoryWishlistRepository({List<String> initialProductIds = const []})
    : _ids = [...initialProductIds];

  final List<String> _ids;
  final _changes = StreamController<List<String>>.broadcast();

  @override
  Stream<List<String>> watchProductIds() =>
      currentThenChanges(() => List.unmodifiable(_ids), _changes.stream);

  @override
  Future<List<String>> getProductIds() async => List.unmodifiable(_ids);

  @override
  Future<bool> toggle(String productId) async {
    final saved = !_ids.remove(productId);
    if (saved) _ids.insert(0, productId);
    _notify();
    return saved;
  }

  @override
  Future<void> remove(String productId) async {
    if (_ids.remove(productId)) _notify();
  }

  void _notify() => _changes.add(List.unmodifiable(_ids));
}
