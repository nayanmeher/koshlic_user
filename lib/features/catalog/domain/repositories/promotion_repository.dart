import '../entities/promo_banner.dart';
import '../entities/seasonal_edit.dart';

/// Reads merchandising content for the home screen. Methods throw a
/// `Failure` on error.
abstract interface class PromotionRepository {
  Future<List<PromoBanner>> getBanners();

  Future<List<SeasonalEdit>> getSeasonalEdits();

  /// Throws `NotFoundFailure` when there is no such edit.
  Future<SeasonalEdit> getSeasonalEdit(String id);
}
