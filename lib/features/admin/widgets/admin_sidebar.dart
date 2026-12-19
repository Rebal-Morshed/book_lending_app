import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/admin_page.dart';
import '../data/admin_settings_data.dart';

class AdminSidebar extends StatelessWidget {
  final AdminPage selectedPage;
  final ValueChanged<AdminPage> onItemSelected;

  const AdminSidebar({
    super.key,
    required this.selectedPage,
    required this.onItemSelected,
  });

  // Translate sidebar interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: AdminTheme.sidebar,

      child: Column(
        children: [
          // Sidebar branding
          Padding(
            padding: const EdgeInsets.all(24),

            child: Row(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 32,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        _t(
                          'Library',
                          'المكتبة',
                        ),

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        _t(
                          'Admin Dashboard',
                          'لوحة التحكم',
                        ),

                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white12),

          // Navigation section
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),

              children: [
                Padding(
                  padding: const EdgeInsets.all(12),

                  child: Text(
                    _t(
                      'WORKSPACE',
                      'مساحة العمل',
                    ),

                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,

                      letterSpacing:
                          AdminSettingsData.instance.isArabic
                              ? 0
                              : 1.5,
                    ),
                  ),
                ),

                // Dashboard
                _buildNavItem(
                  icon: Icons.dashboard_outlined,
                  page: AdminPage.overview,
                ),

                // Books management
                _buildNavItem(
                  icon: Icons.library_books_outlined,
                  page: AdminPage.books,
                ),

                // Orders management
                _buildNavItem(
                  icon: Icons.receipt_long_outlined,
                  page: AdminPage.orders,
                ),

                // Payments management
                _buildNavItem(
                  icon: Icons.account_balance_wallet_outlined,
                  page: AdminPage.payments,
                ),

                // Reports and analytics
                _buildNavItem(
                  icon: Icons.bar_chart_rounded,
                  page: AdminPage.reports,
                ),

                // Notifications
                _buildNavItem(
                  icon: Icons.notifications_outlined,
                  page: AdminPage.notifications,
                ),

                // Settings
                _buildNavItem(
                  icon: Icons.settings_outlined,
                  page: AdminPage.settings,
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white12),

          // Owner profile
          Padding(
            padding: const EdgeInsets.all(20),

            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor:
                      AdminTheme.sidebarActive,

                  child: Icon(
                    Icons.person_outline,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        _t(
                          'Library Owner',
                          'مالك المكتبة',
                        ),

                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Text(
                        _t(
                          'Administrator',
                          'مسؤول النظام',
                        ),

                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Reusable navigation item
  Widget _buildNavItem({
    required IconData icon,
    required AdminPage page,
  }) {
    final bool isSelected = selectedPage == page;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),

      child: Material(
        color: isSelected
            ? AdminTheme.sidebarActive
            : Colors.transparent,

        borderRadius: BorderRadius.circular(8),

        child: InkWell(
          onTap: () => onItemSelected(page),

          borderRadius: BorderRadius.circular(8),

          hoverColor: Colors.white10,

          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),

            child: Row(
              children: [
                Icon(
                  icon,
                  size: 21,

                  color: isSelected
                      ? Colors.white
                      : Colors.white70,
                ),

                const SizedBox(width: 12),

                // Localized navigation label
                Expanded(
                  child: Text(
                    page.sidebarLabel,

                    overflow: TextOverflow.ellipsis,

                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.white70,

                      fontSize: 14,

                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}