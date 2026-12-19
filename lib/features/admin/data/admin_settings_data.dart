
import 'package:flutter/foundation.dart';

import '../models/admin_settings_model.dart';

class AdminSettingsData extends ChangeNotifier {
  // Shared settings instance
  static final AdminSettingsData instance =
      AdminSettingsData._();

  AdminSettingsData._();

  // Current application settings
  AdminSettingsModel _settings =
      const AdminSettingsModel();

  AdminSettingsModel get settings => _settings;

  // Check whether Arabic language is selected
  bool get isArabic {
    return _settings.language ==
        AdminLanguage.arabic;
  }

  // Translate supported interface text
  String translate(
    String english,
    String arabic,
  ) {
    return isArabic ? arabic : english;
  }

  // Enable or disable new order notifications
  void setNewOrderNotifications(bool enabled) {
    if (_settings.newOrderNotifications == enabled) {
      return;
    }

    _settings = _settings.copyWith(
      newOrderNotifications: enabled,
    );

    notifyListeners();
  }

  // Enable or disable low stock notifications
  void setLowStockNotifications(bool enabled) {
    if (_settings.lowStockNotifications == enabled) {
      return;
    }

    _settings = _settings.copyWith(
      lowStockNotifications: enabled,
    );

    notifyListeners();
  }

  // Enable or disable out-of-stock notifications
  void setOutOfStockNotifications(bool enabled) {
    if (_settings.outOfStockNotifications == enabled) {
      return;
    }

    _settings = _settings.copyWith(
      outOfStockNotifications: enabled,
    );

    notifyListeners();
  }

  // Update low stock threshold
  bool setLowStockThreshold(int value) {
    if (value < 1 || value > 999) {
      return false;
    }

    if (_settings.lowStockThreshold == value) {
      return true;
    }

    _settings = _settings.copyWith(
      lowStockThreshold: value,
    );

    notifyListeners();

    return true;
  }

  // Update application language
  void setLanguage(AdminLanguage language) {
    if (_settings.language == language) {
      return;
    }

    _settings = _settings.copyWith(
      language: language,
    );

    notifyListeners();
  }

  // Restore default application settings
  void resetSettings() {
    _settings = const AdminSettingsModel();

    notifyListeners();
  }
}
