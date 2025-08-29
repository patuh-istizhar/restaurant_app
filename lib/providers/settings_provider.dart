import 'package:flutter/material.dart';

import '../utils/notification_helper.dart';
import '../utils/preferences_helper.dart';

class SettingsProvider with ChangeNotifier {
  bool _isDailyReminderEnabled = false;
  bool get isDailyReminderEnabled => _isDailyReminderEnabled;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      _isDailyReminderEnabled =
          await PreferencesHelper.getDailyReminderSetting();
    } catch (e) {
      _isDailyReminderEnabled = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setDailyReminder(bool isEnabled) async {
    _isLoading = true;
    notifyListeners();

    try {
      await PreferencesHelper.saveDailyReminderSetting(isEnabled);
      _isDailyReminderEnabled = isEnabled;

      if (isEnabled) {
        await NotificationHelper.scheduleDailyReminder();
      } else {
        await NotificationHelper.cancelDailyReminder();
      }
    } catch (e) {
      _isDailyReminderEnabled = !isEnabled;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
