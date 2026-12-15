/// The customer's saved products. Methods throw a `Failure` on error.
abstract interface class WishlistRepository {
  /// Saved product ids, most recently saved first. Emits the current list
  /// on listen and again after every change.
  Stream<List<String>> watchProductIds();

  Future<List<String>> getProductIds();

  /// Saves [productId] if it is not saved, otherwise removes it. Returns
  /// whether it is saved afterwards.
  Future<bool> toggle(String productId);

  Future<void> remove(String productId);
}
