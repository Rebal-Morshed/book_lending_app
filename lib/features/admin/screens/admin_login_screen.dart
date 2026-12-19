import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../services/auth_service.dart';

import '../data/admin_settings_data.dart';
import '../models/admin_settings_model.dart';

import '../../../core/network/api_client.dart';

class AdminLoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const AdminLoginScreen({
    super.key,
    required this.onLoginSuccess,
  });

  @override
  State<AdminLoginScreen> createState() =>
      _AdminLoginScreenState();
}

class _AdminLoginScreenState
    extends State<AdminLoginScreen> {
  // Form validation key
  final _formKey = GlobalKey<FormState>();

  // Input controllers
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  // Authentication service
  final _authService = AuthService.instance;

  // Shared application settings
  final _settingsData = AdminSettingsData.instance;

  // Login state
  bool _isLoading = false;
  bool _obscurePassword = true;

  String? _errorMessage;

  // Translate login interface
  String _t(String english, String arabic) {
    return _settingsData.translate(
      english,
      arabic,
    );
  }

  // Release input controllers
  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Authenticate administrator
  Future<void> _login() async {
    if (_isLoading ||
        !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Send login request
      await _authService.login(
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      // Open admin dashboard
      widget.onLoginSuccess();

    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _translateApiError(error);
      });

    } on FormatException catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _t(
          error.message,
          'تم استلام استجابة غير صالحة من الخادم.',
        );
      });

    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _t(
          'Unable to connect to the server. '
          'Please check your connection.',

          'تعذر الاتصال بالخادم. '
          'يرجى التحقق من اتصالك.',
        );
      });

    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Translate common authentication errors
  String _translateApiError(ApiException error) {
    if (!_settingsData.isArabic) {
      return error.message;
    }

    switch (error.statusCode) {
      case 400:
        return 'طلب تسجيل الدخول غير صالح.';

      case 401:
        return 'رقم الهاتف أو كلمة المرور غير صحيحة.';

      case 403:
        return 'ليس لديك صلاحية الوصول إلى لوحة الإدارة.';

      case 404:
        return 'خدمة تسجيل الدخول غير متاحة.';

      case 422:
        return 'تعذر التحقق من البيانات المدخلة. '
            'يرجى مراجعة رقم الهاتف وكلمة المرور.';

      case 429:
        return 'تم تجاوز عدد محاولات تسجيل الدخول. '
            'يرجى المحاولة لاحقاً.';

      default:
        // ignore: unnecessary_null_comparison
        if (error.statusCode != null &&
            // ignore: unnecessary_non_null_assertion
            error.statusCode! >= 500) {
          return 'حدث خطأ في الخادم. '
              'يرجى المحاولة لاحقاً.';
        }

        return 'تعذر تسجيل الدخول. '
            'يرجى التحقق من البيانات والاتصال بالخادم.';
    }
  }

  // Change login interface language
  void _changeLanguage(AdminLanguage language) {
    if (_isLoading) return;

    setState(() {
      _errorMessage = null;
    });

    _settingsData.setLanguage(language);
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

          child: Scaffold(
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
                      padding: const EdgeInsets.all(32),

                      decoration: BoxDecoration(
                        color: AdminTheme.surface,

                        borderRadius:
                            BorderRadius.circular(16),

                        border: Border.all(
                          color: AdminTheme.border,
                        ),
                      ),

                      child: Form(
                        key: _formKey,

                        child: Column(
                          mainAxisSize: MainAxisSize.min,

                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,

                          children: [
                            // Library logo
                            Center(
                              child: Container(
                                width: 72,
                                height: 72,

                                decoration: BoxDecoration(
                                  color: AdminTheme.primary
                                      .withValues(alpha: 0.10),

                                  borderRadius:
                                      BorderRadius.circular(16),
                                ),

                                child: const Icon(
                                  Icons.local_library_outlined,
                                  size: 38,
                                  color: AdminTheme.primary,
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Login title
                            Text(
                              _t(
                                'Admin Portal',
                                'بوابة الإدارة',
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
                                'Sign in to manage your library.',
                                'سجل الدخول لإدارة مكتبتك.',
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

                            const SizedBox(height: 32),

                            // Phone number
                            Text(
                              _t(
                                'Phone Number',
                                'رقم الهاتف',
                              ),

                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AdminTheme.textPrimary,
                              ),
                            ),

                            const SizedBox(height: 8),

                            TextFormField(
                              controller: _phoneController,
                              enabled: !_isLoading,

                              keyboardType: TextInputType.phone,

                              textDirection: TextDirection.ltr,

                              decoration: _inputDecoration(
                                hint: _t(
                                  'Enter phone number',
                                  'أدخل رقم الهاتف',
                                ),

                                icon: Icons.phone_outlined,
                              ),

                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return _t(
                                    'Phone number is required',
                                    'رقم الهاتف مطلوب',
                                  );
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 20),

                            // Password
                            Text(
                              _t(
                                'Password',
                                'كلمة المرور',
                              ),

                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AdminTheme.textPrimary,
                              ),
                            ),

                            const SizedBox(height: 8),

                            TextFormField(
                              controller: _passwordController,

                              enabled: !_isLoading,

                              obscureText: _obscurePassword,

                              textDirection: TextDirection.ltr,

                              decoration: _inputDecoration(
                                hint: _t(
                                  'Enter password',
                                  'أدخل كلمة المرور',
                                ),

                                icon: Icons.lock_outline,

                              ).copyWith(
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? _t(
                                          'Show password',
                                          'إظهار كلمة المرور',
                                        )
                                      : _t(
                                          'Hide password',
                                          'إخفاء كلمة المرور',
                                        ),

                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword =
                                          !_obscurePassword;
                                    });
                                  },

                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),

                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty) {
                                  return _t(
                                    'Password is required',
                                    'كلمة المرور مطلوبة',
                                  );
                                }

                                return null;
                              },

                              onFieldSubmitted: (_) {
                                if (!_isLoading) {
                                  _login();
                                }
                              },
                            ),

                            const SizedBox(height: 20),

                            // Authentication error
                            if (_errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),

                                decoration: BoxDecoration(
                                  color: AdminTheme.error
                                      .withValues(alpha: 0.08),

                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),

                                child: Text(
                                  _errorMessage!,

                                  style: const TextStyle(
                                    color: AdminTheme.error,
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),
                            ],

                            // Login button
                            SizedBox(
                              height: 48,

                              child: ElevatedButton(
                                onPressed:
                                    _isLoading ? null : _login,

                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AdminTheme.primary,

                                  foregroundColor: Colors.white,

                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                ),

                                child: _isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,

                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AdminTheme.primary,
                                        ),
                                      )
                                    : Text(
                                        _t(
                                          'Sign In',
                                          'تسجيل الدخول',
                                        ),

                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            Text(
                              _t(
                                'Library Management System',
                                'نظام إدارة المكتبة',
                              ),

                              textAlign: TextAlign.center,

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
            ),
          ),
        );
      },
    );
  }

  // Language selector
  Widget _buildLanguageSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,

      alignment: WrapAlignment.center,

      children: [
        ChoiceChip(
          label: const Text('English'),

          selected: !_settingsData.isArabic,

          onSelected: _isLoading
              ? null
              : (_) {
                  _changeLanguage(
                    AdminLanguage.english,
                  );
                },
        ),

        ChoiceChip(
          label: const Text('العربية'),

          selected: _settingsData.isArabic,

          onSelected: _isLoading
              ? null
              : (_) {
                  _changeLanguage(
                    AdminLanguage.arabic,
                  );
                },
        ),
      ],
    );
  }

  // Shared input decoration
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,

      prefixIcon: Icon(
        icon,
        color: AdminTheme.primary,
      ),

      filled: true,
      fillColor: AdminTheme.background,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.border,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),

        borderSide: const BorderSide(
          color: AdminTheme.primary,
          width: 1.5,
        ),
      ),
    );
  }
}