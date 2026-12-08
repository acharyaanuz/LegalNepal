import 'package:shared_preferences/shared_preferences.dart';

import 'app_change_notifier.dart';

class AppSettings extends AppChangeNotifier {
  static final AppSettings instance = AppSettings();

  bool notificationsEnabled = true;
  bool darkModeEnabled = false;

  Future<void> loadInitialSettings() async {
    final prefs = await SharedPreferences.getInstance();
    notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    notificationsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
  }

  Future<void> setDarkModeEnabled(bool enabled) async {
    darkModeEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode_enabled', enabled);
  }
}
