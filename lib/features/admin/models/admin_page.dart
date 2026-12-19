import '../data/admin_settings_data.dart';

enum AdminPage {
  overview,
  books,
  orders,
  payments,
  reports,
  notifications,
  settings,
}

extension AdminPageExtension on AdminPage {
  // Localized page title
  String get title {
    final settings = AdminSettingsData.instance;

    switch (this) {
      case AdminPage.overview:
        return settings.translate(
          'Dashboard Overview',
          'نظرة عامة',
        );

      case AdminPage.books:
        return settings.translate(
          'Books Management',
          'إدارة الكتب',
        );

      case AdminPage.orders:
        return settings.translate(
          'Orders Management',
          'إدارة الطلبات',
        );

      case AdminPage.payments:
        return settings.translate(
          'Payments',
          'إدارة الدفعات',
        );

      case AdminPage.reports:
        return settings.translate(
          'Reports & Analytics',
          'التقارير والإحصائيات',
        );

      case AdminPage.notifications:
        return settings.translate(
          'Notifications',
          'الإشعارات',
        );

      case AdminPage.settings:
        return settings.translate(
          'Settings',
          'الإعدادات',
        );
    }
  }

  // Localized sidebar navigation label
  String get sidebarLabel {
    final settings = AdminSettingsData.instance;

    switch (this) {
      case AdminPage.overview:
        return settings.translate(
          'Overview',
          'نظرة عامة',
        );

      case AdminPage.books:
        return settings.translate(
          'Books',
          'الكتب',
        );

      case AdminPage.orders:
        return settings.translate(
          'Orders',
          'الطلبات',
        );

      case AdminPage.payments:
        return settings.translate(
          'Payments',
          'الدفعات',
        );

      case AdminPage.reports:
        return settings.translate(
          'Reports',
          'التقارير',
        );

      case AdminPage.notifications:
        return settings.translate(
          'Notifications',
          'الإشعارات',
        );

      case AdminPage.settings:
        return settings.translate(
          'Settings',
          'الإعدادات',
        );
    }
  }
}