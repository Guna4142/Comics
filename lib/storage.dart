import 'package:shared_preferences/shared_preferences.dart';
import 'sample.dart';

/// Saved scripts, kept on the phone only.
class StoryStore {
  static const _key = 'scripts_v1';

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [sampleScript];
  }

  static Future<void> save(List<String> scripts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, scripts);
  }
}
