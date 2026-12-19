import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/admin/theme/admin_theme.dart';
import 'features/admin/layouts/admin_layout.dart';
import 'features/admin/screens/admin_login_screen.dart';
import 'features/admin/services/auth_service.dart';
import 'features/admin/data/admin_settings_data.dart';
import 'features/admin/models/admin_settings_model.dart';

// Local development mode
const bool developmentMode = true;

void main() {
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettingsData.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) {
        return MaterialApp(
          // Localized application title
          title: settings.translate(
            'Library Admin Dashboard',
            'لوحة إدارة المكتبة',
          ),

          debugShowCheckedModeBanner: false,

          theme: AdminTheme.lightTheme,

          // Current application language
          locale: settings.isArabic
              ? const Locale('ar')
              : const Locale('en'),

          // Supported application languages
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
          ],

          // Flutter built-in localization
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          home: const AdminAuthGate(),
        );
      },
    );
  }
}

class AdminAuthGate extends StatefulWidget {
  const AdminAuthGate({super.key});

  @override
  State<AdminAuthGate> createState() =>
      _AdminAuthGateState();
}

class _AdminAuthGateState extends State<AdminAuthGate> {
  // Skip initial login only during local development
  bool _isLoggedIn = developmentMode;

  // Shared application settings
  final _settingsData = AdminSettingsData.instance;

  // Translate authentication interface
  String _t(String english, String arabic) {
    return _settingsData.translate(english, arabic);
  }

  // Handle successful authentication
  void _handleLoginSuccess() {
    setState(() {
      _isLoggedIn = true;
    });
  }

  // Clear the current authentication session
  void _handleLogout() {
    AuthService.instance.logout();

    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settingsData,
      builder: (context, child) {
        return Directionality(
          textDirection: _settingsData.isArabic
              ? TextDirection.rtl
              : TextDirection.ltr,

          child: _buildCurrentScreen(),
        );
      },
    );
  }

  // Display the appropriate authentication screen
  Widget _buildCurrentScreen() {
    // Display authenticated admin dashboard
    if (_isLoggedIn) {
      return AdminLayout(
        onLogout: _handleLogout,
      );
    }

    // Display local development login
    if (developmentMode) {
      return _buildDevelopmentLogin();
    }

    // Display real backend login
    return AdminLoginScreen(
      onLoginSuccess: _handleLoginSuccess,
    );
  }

  // Local development login screen
  Widget _buildDevelopmentLogin() {
    return Scaffold(
      backgroundColor: AdminTheme.background,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 440,
              ),

              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),

                decoration: BoxDecoration(
                  color: AdminTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AdminTheme.border,
                  ),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    // Library logo
                    Container(
                      width: 80,
                      height: 80,

                      decoration: BoxDecoration(
                        color: AdminTheme.primary
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: const Icon(
                        Icons.local_library_outlined,
                        color: AdminTheme.primary,
                        size: 44,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Login title
                    Text(
                      _t(
                        'Library Admin',
                        'إدارة المكتبة',
                      ),
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _t(
                        'Manage your library dashboard.',
                        'إدارة مكتبتك من خلال لوحة التحكم.',
                      ),
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Language selector
                    _buildLanguageSelector(),

                    const SizedBox(height: 28),

                    // Development mode warning
                    Container(
                      padding: const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: AdminTheme.warning
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),

                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AdminTheme.warning,
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              _t(
                                'Development Mode is active. '
                                'The backend connection is '
                                'not required.',

                                'وضع التطوير مفعّل حالياً. '
                                'لا يتطلب هذا الوضع الاتصال '
                                'بالخادم.',
                              ),

                              style: const TextStyle(
                                fontSize: 12,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Start local development session
                    SizedBox(
                      width: double.infinity,

                      child: ElevatedButton.icon(
                        onPressed: _handleLoginSuccess,

                        icon: const Icon(
                          Icons.login_rounded,
                        ),

                        label: Text(
                          _t(
                            'Continue as Demo Admin',
                            'المتابعة كمسؤول تجريبي',
                          ),
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.primary,
                          foregroundColor: Colors.white,

                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                          ),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      _t(
                        'Local development session',
                        'جلسة تطوير محلية',
                      ),

                      style: const TextStyle(
                        fontSize: 12,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Language selector before authentication
  Widget _buildLanguageSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.center,

      children: [
        // English language
        ChoiceChip(
          label: const Text('English'),
          selected: !_settingsData.isArabic,

          onSelected: (_) {
            _settingsData.setLanguage(
              AdminLanguage.english,
            );
          },
        ),

        // Arabic language
        ChoiceChip(
          label: const Text('العربية'),
          selected: _settingsData.isArabic,

          onSelected: (_) {
            _settingsData.setLanguage(
              AdminLanguage.arabic,
            );
          },
        ),
      ],
    );
  }
}