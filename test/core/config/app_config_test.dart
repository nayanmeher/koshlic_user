import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/config/app_config.dart';

void main() {
  group('AppEnvironment.parse', () {
    test('recognises each environment name', () {
      expect(AppEnvironment.parse('dev'), AppEnvironment.dev);
      expect(AppEnvironment.parse('staging'), AppEnvironment.staging);
      expect(AppEnvironment.parse('PROD'), AppEnvironment.prod);
      expect(AppEnvironment.parse('production'), AppEnvironment.prod);
    });

    test('falls back to dev for empty or unknown values', () {
      expect(AppEnvironment.parse(''), AppEnvironment.dev);
      expect(AppEnvironment.parse('live'), AppEnvironment.dev);
    });
  });

  group('AppConfig', () {
    test('defaults to dev with no Supabase project', () {
      final config = AppConfig.fromEnvironment();
      expect(config.environment, AppEnvironment.dev);
      expect(config.hasSupabase, isFalse);
    });

    test('needs both the Supabase URL and publishable key', () {
      const urlOnly = AppConfig(
        apiBaseUrl: '',
        supabaseUrl: 'https://ref.supabase.co',
      );
      const both = AppConfig(
        apiBaseUrl: '',
        supabaseUrl: 'https://ref.supabase.co',
        supabasePublishableKey: 'anon-key',
      );
      expect(urlOnly.hasSupabase, isFalse);
      expect(both.hasSupabase, isTrue);
    });

    test('never prints the publishable key', () {
      const config = AppConfig(
        apiBaseUrl: '',
        environment: AppEnvironment.staging,
        supabaseUrl: 'https://ref.supabase.co',
        supabasePublishableKey: 'secret-anon-key',
      );
      expect(config.toString(), isNot(contains('secret-anon-key')));
      expect(config.toString(), contains('staging'));
    });
  });
}
