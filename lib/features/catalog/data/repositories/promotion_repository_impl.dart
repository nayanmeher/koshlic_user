import '../../../../core/error/failures.dart';
import '../../../../core/network/supabase_guard.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/entities/seasonal_edit.dart';
import '../../domain/repositories/promotion_repository.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../models/catalog_models.dart';

class PromotionRepositoryImpl implements PromotionRepository {
  PromotionRepositoryImpl(this._remote);

  final CatalogRemoteDataSource _remote;

  @override
  Future<List<PromoBanner>> getBanners() => SupabaseGuard.run(() async {
    final rows = await _remote.getBanners();
    return [for (final row in rows) PromoBannerModel(row).toEntity()];
  });

  @override
  Future<List<SeasonalEdit>> getSeasonalEdits() => SupabaseGuard.run(() async {
    final rows = await _remote.getSeasonalEdits();
    return [for (final row in rows) SeasonalEditModel(row).toEntity()];
  });

  @override
  Future<SeasonalEdit> getSeasonalEdit(String id) =>
      SupabaseGuard.run(() async {
        final row = await _remote.getSeasonalEdit(id);
        if (row == null) throw const NotFoundFailure('This edit has ended.');
        return SeasonalEditModel(row).toEntity();
      });
}
