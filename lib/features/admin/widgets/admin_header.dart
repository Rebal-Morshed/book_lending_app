import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../data/notifications_mock_data.dart';
import '../data/admin_settings_data.dart';

class AdminHeader extends StatelessWidget {
  final String pageTitle;
  final VoidCallback onNotificationsPressed;
  final VoidCallback? onMenuPressed;

  const AdminHeader({
    super.key,
    required this.pageTitle,
    required this.onNotificationsPressed,
    this.onMenuPressed,
  });

  // Translate header interface
  String _t(String english, String arabic) {
    return AdminSettingsData.instance.translate(
      english,
      arabic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,

      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ),

      decoration: const BoxDecoration(
        color: AdminTheme.surface,

        border: Border(
          bottom: BorderSide(
            color: AdminTheme.border,
          ),
        ),
      ),

      child: Row(
        children: [
          // Mobile navigation button
          if (onMenuPressed != null)
            IconButton(
              onPressed: onMenuPressed,

              tooltip: _t(
                'Open navigation menu',
                'فتح القائمة الجانبية',
              ),

              icon: const Icon(Icons.menu),
            ),

          // Localized current page title
          Expanded(
            child: Text(
              pageTitle,

              overflow: TextOverflow.ellipsis,

              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AdminTheme.textPrimary,
              ),
            ),
          ),

          // Notifications button with unread count
          _buildNotificationsButton(),

          const SizedBox(width: 16),

          // Owner profile
          Tooltip(
            message: _t(
              'Administrator',
              'مسؤول النظام',
            ),

            child: const CircleAvatar(
              backgroundColor: AdminTheme.primary,

              child: Icon(
                Icons.person_outline,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Dynamic notifications button
  Widget _buildNotificationsButton() {
    final notificationData =
        NotificationsMockData.instance;

    return ListenableBuilder(
      listenable: notificationData,

      builder: (context, child) {
        final unreadCount =
            notificationData.unreadCount;

        return IconButton(
          onPressed: onNotificationsPressed,

          // Localized notification tooltip
          tooltip: unreadCount == 0
              ? _t(
                  'Notifications',
                  'الإشعارات',
                )
              : _t(
                  '$unreadCount unread notifications',
                  'عدد الإشعارات غير المقروءة: $unreadCount',
                ),

          icon: Badge(
            isLabelVisible: unreadCount > 0,

            backgroundColor: AdminTheme.error,
            textColor: Colors.white,

            label: Text(
              unreadCount > 99
                  ? '99+'
                  : unreadCount.toString(),

              textDirection: TextDirection.ltr,

              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),

            child: const Icon(
              Icons.notifications_none_rounded,
              color: AdminTheme.primary,
              size: 25,
            ),
          ),
        );
      },
    );
  }
}