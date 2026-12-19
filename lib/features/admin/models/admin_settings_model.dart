
enum AdminLanguage {
  english,
  arabic,
}

extension AdminLanguageExtension on AdminLanguage {
  String get label {
    switch (this) {
      case AdminLanguage.english:
        return 'English';

      case AdminLanguage.arabic:
        return 'العربية';
    }
  }
}

class AdminSettingsModel {
  final bool newOrderNotifications;
  final bool lowStockNotifications;
  final bool outOfStockNotifications;

  final int lowStockThreshold;

  final AdminLanguage language;

  const AdminSettingsModel({
    this.newOrderNotifications = true,
    this.lowStockNotifications = true,
    this.outOfStockNotifications = true,
    this.lowStockThreshold = 5,
    this.language = AdminLanguage.english,
  });

  // Create updated application settings
  AdminSettingsModel copyWith({
    bool? newOrderNotifications,
    bool? lowStockNotifications,
    bool? outOfStockNotifications,
    int? lowStockThreshold,
    AdminLanguage? language,
  }) {
    return AdminSettingsModel(
      newOrderNotifications:
          newOrderNotifications ??
          this.newOrderNotifications,

      lowStockNotifications:
          lowStockNotifications ??
          this.lowStockNotifications,

      outOfStockNotifications:
          outOfStockNotifications ??
          this.outOfStockNotifications,

      lowStockThreshold:
          lowStockThreshold ??
          this.lowStockThreshold,

      language:
          language ?? this.language,
    );
  }
}
