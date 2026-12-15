import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/config/app_config.dart';
import 'package:koshilc_user/core/services/supabase_bootstrap.dart';

void main() {
  test('returns no client when the build has no Supabase keys', () async {
    final client = await SupabaseBootstrap.initialize(
      const AppConfig(apiBaseUrl: ''),
    );
    expect(client, isNull);
  });
}
