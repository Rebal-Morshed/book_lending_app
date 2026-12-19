import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/admin_page.dart';

import '../data/admin_settings_data.dart';
import '../data/notifications_mock_data.dart';

import '../screens/dashboard_screen.dart';
import '../screens/books_screen.dart';
import '../screens/users_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/payments_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/settings_screen.dart';

import '../widgets/admin_sidebar.dart';
import '../widgets/admin_header.dart';

class AdminLayout extends StatefulWidget {
  final VoidCallback onLogout;

  const AdminLayout({
    super.key,
    required this.onLogout,
  });

  @override
  State<AdminLayout> createState() =>
      _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  // Scaffold key for mobile navigation
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  // Shared settings and notifications
  final _settingsData = AdminSettingsData.instance;

  final _notificationData =
      NotificationsMockData.instance;

  // Currently selected admin page
  AdminPage _selectedPage = AdminPage.overview;

  @override
  void initState() {
    super.initState();

    // Initialize notifications
    _notificationData.synchronize();
  }

  // Handle sidebar navigation
  void _onItemSelected(AdminPage page) {
    _notificationData.synchronize();

    setState(() {
      _selectedPage = page;
    });
  }

  // Navigate back to dashboard
  void _backToOverview() {
    _onItemSelected(AdminPage.overview);
  }

  // Build current admin page
  Widget _buildScreen() {
    switch (_selectedPage) {
      case AdminPage.overview:
        return DashboardScreen(
          onNavigate: _onItemSelected,
        );

      case AdminPage.books:
        return BooksScreen(
          onBack: _backToOverview,
        );

      case AdminPage.users:
        return UsersScreen(
          onBack: _backToOverview,
        );

      case AdminPage.orders:
        return OrdersScreen(
          onBack: _backToOverview,
        );

      case AdminPage.payments:
        return PaymentsScreen(
          onBack: _backToOverview,
        );

      case AdminPage.reports:
        return ReportsScreen(
          onBack: _backToOverview,
        );

      case AdminPage.notifications:
        return NotificationsScreen(
          onBack: _backToOverview,
        );

      case AdminPage.settings:
        return SettingsScreen(
          onBack: _backToOverview,
          onLogout: widget.onLogout,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settingsData,

      builder: (context, child) {
        final isDesktop =
            MediaQuery.sizeOf(context).width >= 900;

        // Apply selected language direction
        return Directionality(
          textDirection: _settingsData.isArabic
              ? TextDirection.rtl
              : TextDirection.ltr,

          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: AdminTheme.background,

            // Mobile navigation drawer
            drawer: isDesktop
                ? null
                : Drawer(
                    backgroundColor: AdminTheme.sidebar,

                    child: AdminSidebar(
                      selectedPage: _selectedPage,

                      onItemSelected: (page) {
                        _scaffoldKey.currentState
                            ?.closeDrawer();

                        _onItemSelected(page);
                      },
                    ),
                  ),

            body: SafeArea(
              child: Row(
                children: [
                  // Desktop sidebar
                  if (isDesktop)
                    AdminSidebar(
                      selectedPage: _selectedPage,
                      onItemSelected: _onItemSelected,
                    ),

                  // Main content
                  Expanded(
                    child: Column(
                      children: [
                        // Admin header
                        AdminHeader(
                          pageTitle: _selectedPage.title,

                          onNotificationsPressed: () {
                            _onItemSelected(
                              AdminPage.notifications,
                            );
                          },

                          onMenuPressed: isDesktop
                              ? null
                              : () {
                                  _scaffoldKey.currentState
                                      ?.openDrawer();
                                },
                        ),

                        // Current page
                        Expanded(
                          child: _buildScreen(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}