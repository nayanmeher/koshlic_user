import '../../../../core/error/failures.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/entities/seasonal_edit.dart';
import '../../domain/repositories/promotion_repository.dart';
import '../datasources/catalog_sample_data.dart';

/// Serves the local sample banners and seasonal edits. Admin-managed
/// content replaces these in T-057.
class InMemoryPromotionRepository implements PromotionRepository {
  InMemoryPromotionRepository({
    List<PromoBanner>? banners,
    List<SeasonalEdit>? edits,
  }) : _banners = banners ?? CatalogSampleData.banners,
       _edits = edits ?? CatalogSampleData.edits;

  final List<PromoBanner> _banners;
  final List<SeasonalEdit> _edits;

  @override
  Future<List<PromoBanner>> getBanners() async => _banners;

  @override
  Future<List<SeasonalEdit>> getSeasonalEdits() async => _edits;

  @override
  Future<SeasonalEdit> getSeasonalEdit(String id) async {
    for (final edit in _edits) {
      if (edit.id == id) return edit;
    }
    throw const NotFoundFailure('This edit has ended.');
  }
}
