import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  SharedPreferencesOnboardingLocalDataSource newDataSource() =>
      SharedPreferencesOnboardingLocalDataSource(SharedPreferencesAsync());

  group('SharedPreferencesOnboardingLocalDataSource', () {
    test('reports not completed when nothing is stored', () async {
      expect(await newDataSource().readCompleted(), isFalse);
    });

    test('stores completion under the onboarding key', () async {
      await newDataSource().writeCompleted();

      expect(
        await SharedPreferencesAsync().getBool(
          SharedPreferencesOnboardingLocalDataSource.completedKey,
        ),
        isTrue,
      );
    });

    test('completion survives a new instance, as after a restart', () async {
      await newDataSource().writeCompleted();

      expect(await newDataSource().readCompleted(), isTrue);
    });
  });
}
