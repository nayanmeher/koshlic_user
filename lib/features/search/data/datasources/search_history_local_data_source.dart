import 'package:shared_preferences/shared_preferences.dart';

/// Stores recent search terms on the device.
abstract interface class SearchHistoryLocalDataSource {
  Future<List<String>> read();

  Future<void> write(List<String> terms);
}

class SharedPreferencesSearchHistoryLocalDataSource
    implements SearchHistoryLocalDataSource {
  SharedPreferencesSearchHistoryLocalDataSource(this._preferences);

  static const storageKey = 'search.recent_terms';

  final SharedPreferencesAsync _preferences;

  @override
  Future<List<String>> read() async =>
      await _preferences.getStringList(storageKey) ?? const [];

  @override
  Future<void> write(List<String> terms) =>
      _preferences.setStringList(storageKey, terms);
}
