import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_category_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_promotion_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_vendor_repository.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/promotion_repository.dart';
import 'package:koshilc_user/features/home/presentation/cubit/home_cubit.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/in_memory_wishlist_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockPromotionRepository extends Mock implements PromotionRepository {}

void main() {
  late InMemoryWishlistRepository wishlist;

  HomeCubit build({PromotionRepository? promotions}) => HomeCubit(
    products: InMemoryProductRepository(),
    categories: InMemoryCategoryRepository(),
    vendors: InMemoryVendorRepository(),
    promotions: promotions ?? InMemoryPromotionRepository(),
    wishlist: wishlist,
  );

  setUp(() => wishlist = InMemoryWishlistRepository());

  test('load fills every section', () async {
    final cubit = build();
    await cubit.load();
    final state = cubit.state;
    expect(state.status, HomeStatus.ready);
    expect(state.banners, isNotEmpty);
    expect(state.categories, isNotEmpty);
    expect(state.categories.every((c) => c.isTopLevel), isTrue);
    expect(state.newArrivals, hasLength(8));
    expect(state.featuredVendors.every((v) => v.isFeatured), isTrue);
    expect(state.edits, isNotEmpty);
    await cubit.close();
  });

  test('shows the failure message when a section fails', () async {
    final promotions = _MockPromotionRepository();
    when(promotions.getBanners).thenThrow(const NetworkFailure());
    when(promotions.getSeasonalEdits).thenAnswer((_) async => []);
    final cubit = build(promotions: promotions);
    final statuses = <HomeStatus>[];
    final subscription = cubit.stream.listen((s) => statuses.add(s.status));
    await cubit.load();
    await pumpEventQueue();
    expect(statuses, [HomeStatus.loading, HomeStatus.failure]);
    expect(cubit.state.errorMessage, const NetworkFailure().message);
    await subscription.cancel();
    await cubit.close();
  });

  test('follows the wishlist and toggles hearts', () async {
    final cubit = build();
    await cubit.load();
    await cubit.toggleWishlist('sbp-001');
    await pumpEventQueue();
    expect(cubit.state.wishlistIds, {'sbp-001'});

    await wishlist.toggle('sbp-002'); // changed on another screen
    await pumpEventQueue();
    expect(cubit.state.wishlistIds, {'sbp-001', 'sbp-002'});
    await cubit.close();
  });
}
