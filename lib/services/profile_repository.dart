import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the user's own details (name, CNIC...) so forms fill themselves.
class ProfileRepository {
  ProfileRepository(this._prefs);

  final SharedPreferences _prefs;

  static const keys = ['name', 'father_name', 'cnic', 'phone', 'address', 'city'];

  String? get(String key) => _prefs.getString('profile_$key');

  Future<void> save(String key, String value) async {
    if (!keys.contains(key)) return;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return; // Never wipe a saved detail with an empty box.
    await _prefs.setString('profile_$key', trimmed);
  }
}
