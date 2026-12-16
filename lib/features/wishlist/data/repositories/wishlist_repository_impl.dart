import '../../../../core/network/supabase_guard.dart';
import '../../../../core/utils/account_synced.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../catalog/domain/repositories/product_repository.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/wishlist_remote_data_source.dart';

/// Keeps a signed-in customer's wishlist in their account. A guest's
/// wishlist stays on the device and joins the account when they sign in.
class WishlistRepositoryImpl implements WishlistRepository {
  WishlistRepositoryImpl(this._remote, this._products, AuthRepository auth) {
    _ids = AccountSynced(
      empty: const [],
      load: _load,
      userId: auth.currentUser?.id,
      userIdChanges: auth.watchUser().map((user) => user?.id),
    );
  }

  final WishlistRemoteDataSource _remote;
  final ProductRepository _products;
  late final AccountSynced<List<String>> _ids;

  @override
  Stream<List<String>> watchProductIds() => _ids.watch();

  @override
  Future<List<String>> getProductIds() async {
    await _ids.ready();
    return _ids.value;
  }

  @override
  Future<bool> toggle(String productId) async {
    await _ids.ready();
    if (_ids.value.contains(productId)) {
      await _remove(productId);
      return false;
    }
    await _ids.change(
      (ids) => List.unmodifiable([productId, ...ids.where(_isNot(productId))]),
      (userId) => SupabaseGuard.run(() => _remote.add(userId, productId)),
    );
    return true;
  }

  @override
  Future<void> remove(String productId) async {
    await _ids.ready();
    if (_ids.value.contains(productId)) await _remove(productId);
  }

  Future<void> _remove(String productId) => _ids.change(
    (ids) => List.unmodifiable(ids.where(_isNot(productId))),
    (userId) => SupabaseGuard.run(() => _remote.remove(userId, productId)),
  );

  Future<List<String>> _load(String userId, List<String> guestIds) =>
      SupabaseGuard.run(() async {
        final saved = await _remote.getProductIds(userId);
        final missing = guestIds.where((id) => !saved.contains(id)).toList();
        if (missing.isEmpty) return List.unmodifiable(saved);
        // Leaves out products taken down since the guest saved them.
        final products = await _products.getProductsByIds(missing);
        final added = [for (final product in products) product.id];
        // Oldest first, so the account keeps the order they were saved in.
        for (final id in added.reversed) {
          await _remote.add(userId, id);
        }
        return List.unmodifiable([...added, ...saved]);
      });

  static bool Function(String) _isNot(String productId) =>
      (id) => id != productId;
}
