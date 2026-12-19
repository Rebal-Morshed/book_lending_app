
import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';
import '../models/admin_settings_model.dart';
import '../data/admin_settings_data.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onLogout;

  const SettingsScreen({
    super.key,
    required this.onBack,
    required this.onLogout,
  });

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Shared application settings
  final _settingsData = AdminSettingsData.instance;

  final _inventoryFormKey = GlobalKey<FormState>();

  late final TextEditingController _thresholdController;

  // Translate settings interface
  String _t(String english, String arabic) {
    return _settingsData.translate(
      english,
      arabic,
    );
  }

  @override
  void initState() {
    super.initState();

    _thresholdController = TextEditingController(
      text: _settingsData.settings.lowStockThreshold
          .toString(),
    );
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    super.dispose();
  }

  // Save inventory preferences
  void _saveInventorySettings() {
    if (!_inventoryFormKey.currentState!.validate()) {
      return;
    }

    final value = int.tryParse(
      _thresholdController.text.trim(),
    );

    if (value == null) {
      return;
    }

    final saved =
        _settingsData.setLowStockThreshold(value);

    if (!saved) {
      _showMessage(
        _t(
          'Invalid stock threshold.',
          'حد المخزون غير صالح.',
        ),
        isError: true,
      );

      return;
    }

    _showMessage(
      _t(
        'Inventory settings saved successfully.',
        'تم حفظ إعدادات المخزون بنجاح.',
      ),
    );
  }

  // Restore default preferences
  Future<void> _resetSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AdminTheme.surface,

          title: Text(
            _t(
              'Restore Default Settings',
              'استعادة الإعدادات الافتراضية',
            ),
          ),

          content: Text(
            _t(
              'Restore the original application preferences?',
              'هل تريد استعادة إعدادات التطبيق الأصلية؟',
            ),
          ),

          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },

              child: Text(
                _t('Cancel', 'إلغاء'),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },

              child: Text(
                _t('Restore Defaults', 'استعادة'),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    _settingsData.resetSettings();

    _thresholdController.text =
        _settingsData.settings.lowStockThreshold
            .toString();

    _inventoryFormKey.currentState?.validate();

    _showMessage(
      _t(
        'Default settings restored.',
        'تمت استعادة الإعدادات الافتراضية.',
      ),
    );
  }

  // Confirm logout operation
  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AdminTheme.surface,

          title: Text(
            _t('Sign Out', 'تسجيل الخروج'),
          ),

          content: Text(
            _t(
              'Are you sure you want to sign out?',
              'هل أنت متأكد من تسجيل الخروج؟',
            ),
          ),

          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },

              child: Text(
                _t('Cancel', 'إلغاء'),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.error,
                foregroundColor: Colors.white,
              ),

              child: Text(
                _t('Sign Out', 'تسجيل الخروج'),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    widget.onLogout();
  }

  // Display operation feedback
  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),

        backgroundColor: isError
            ? AdminTheme.error
            : AdminTheme.primary,

        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settingsData,

      builder: (context, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              // Back to overview
              TextButton.icon(
                onPressed: widget.onBack,

                icon: const Icon(
                  Icons.arrow_back_rounded,
                ),

                label: Text(
                  _t(
                    'Back to Overview',
                    'العودة إلى النظرة العامة',
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Page header
              _buildHeader(),

              const SizedBox(height: 32),

              // Account information
              _buildAccountSection(),

              const SizedBox(height: 24),

              // Notification preferences
              _buildNotificationSection(),

              const SizedBox(height: 24),

              // Inventory preferences
              _buildInventorySection(),

              const SizedBox(height: 24),

              // Language preferences
              _buildLanguageSection(),

              const SizedBox(height: 24),

              // Restore default settings
              _buildResetSection(),

              const SizedBox(height: 24),

              // Session management
              _buildSessionSection(),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // Settings page header
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          _t('Settings', 'الإعدادات'),

          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AdminTheme.textPrimary,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          _t(
            'Manage your library preferences.',
            'إدارة إعدادات المكتبة وتفضيلاتها.',
          ),

          style: const TextStyle(
            fontSize: 14,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Account information panel
  Widget _buildAccountSection() {
    return _buildSection(
      title: _t(
        'Account Information',
        'معلومات الحساب',
      ),

      description: _t(
        'Administrator account information.',
        'معلومات حساب مسؤول المكتبة.',
      ),

      icon: Icons.person_outline,

      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundColor: AdminTheme.primary,

              child: Icon(
                Icons.person_outline,
                color: Colors.white,
                size: 30,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    _t(
                      'Library Owner',
                      'صاحب المكتبة',
                    ),

                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AdminTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    _t(
                      'Administrator',
                      'مسؤول النظام',
                    ),

                    style: const TextStyle(
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        const Divider(color: AdminTheme.border),

        const SizedBox(height: 16),

        _buildInformationRow(
          label: _t(
            'Account Role',
            'صلاحية الحساب',
          ),

          value: _t(
            'Library Administrator (Demo)',
            'مسؤول المكتبة (تجريبي)',
          ),
        ),

        const SizedBox(height: 16),

        _buildInformationRow(
          label: _t(
            'Account Source',
            'مصدر بيانات الحساب',
          ),

          value: _t(
            'Local development',
            'بيانات التطوير المحلية',
          ),
        ),
      ],
    );
  }

  // Notification preferences panel
  Widget _buildNotificationSection() {
    final settings = _settingsData.settings;

    return _buildSection(
      title: _t(
        'Notification Preferences',
        'إعدادات الإشعارات',
      ),

      description: _t(
        'Choose which notifications appear in your dashboard.',
        'حدد أنواع الإشعارات التي تظهر في لوحة التحكم.',
      ),

      icon: Icons.notifications_outlined,

      children: [
        _buildSwitch(
          title: _t(
            'New Borrowing Requests',
            'طلبات الاستعارة الجديدة',
          ),

          description: _t(
            'Show notifications for new borrowing orders.',
            'عرض إشعارات عند وصول طلبات استعارة جديدة.',
          ),

          icon: Icons.receipt_long_outlined,

          value: settings.newOrderNotifications,

          onChanged:
              _settingsData.setNewOrderNotifications,
        ),

        const Divider(color: AdminTheme.border),

        _buildSwitch(
          title: _t(
            'Low Stock Warnings',
            'تنبيهات انخفاض المخزون',
          ),

          description: _t(
            'Show warnings when stock reaches the threshold.',
            'عرض تنبيه عند انخفاض المخزون إلى الحد المحدد.',
          ),

          icon: Icons.warning_amber_rounded,

          value: settings.lowStockNotifications,

          onChanged:
              _settingsData.setLowStockNotifications,
        ),

        const Divider(color: AdminTheme.border),

        _buildSwitch(
          title: _t(
            'Out of Stock Alerts',
            'تنبيهات نفاد المخزون',
          ),

          description: _t(
            'Show alerts when books have no available copies.',
            'عرض تنبيه عند نفاد جميع نسخ الكتاب.',
          ),

          icon: Icons.inventory_2_outlined,

          value: settings.outOfStockNotifications,

          onChanged:
              _settingsData.setOutOfStockNotifications,
        ),

        const SizedBox(height: 12),

        Text(
          _t(
            'Notification preferences are applied immediately.',
            'يتم تطبيق إعدادات الإشعارات فوراً.',
          ),

          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Inventory preferences panel
  Widget _buildInventorySection() {
    return _buildSection(
      title: _t(
        'Inventory Preferences',
        'إعدادات المخزون',
      ),

      description: _t(
        'Configure inventory monitoring and alerts.',
        'إعداد مراقبة المخزون والتنبيهات.',
      ),

      icon: Icons.inventory_2_outlined,

      children: [
        Form(
          key: _inventoryFormKey,

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Text(
                _t(
                  'Low Stock Threshold',
                  'حد المخزون المنخفض',
                ),

                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _t(
                  'A warning appears when stock is between 1 and this value.',
                  'يظهر تنبيه عندما يكون المخزون بين نسخة واحدة وهذه القيمة.',
                ),

                style: const TextStyle(
                  fontSize: 12,
                  color: AdminTheme.textSecondary,
                ),
              ),

              const SizedBox(height: 16),

              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 300,
                ),

                child: TextFormField(
                  controller: _thresholdController,

                  keyboardType: TextInputType.number,

                  decoration: InputDecoration(
                    labelText: _t(
                      'Minimum Stock Level',
                      'الحد الأدنى للمخزون',
                    ),

                    suffixText: _t(
                      'copies',
                      'نسخ',
                    ),

                    prefixIcon: const Icon(
                      Icons.inventory_2_outlined,
                    ),

                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(8),
                    ),
                  ),

                  validator: (value) {
                    final threshold = int.tryParse(
                      value?.trim() ?? '',
                    );

                    if (threshold == null) {
                      return _t(
                        'Enter a valid whole number',
                        'أدخل عدداً صحيحاً',
                      );
                    }

                    if (threshold < 1 ||
                        threshold > 999) {
                      return _t(
                        'Enter a value between 1 and 999',
                        'أدخل قيمة بين 1 و999',
                      );
                    }

                    return null;
                  },
                ),
              ),

              const SizedBox(height: 20),

              Text(
                _t(
                  'Current threshold: '
                  '${_settingsData.settings.lowStockThreshold} copies',

                  'الحد الحالي: '
                  '${_settingsData.settings.lowStockThreshold} نسخ',
                ),

                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AdminTheme.primary,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _saveInventorySettings,

                icon: const Icon(
                  Icons.save_outlined,
                  size: 18,
                ),

                label: Text(
                  _t(
                    'Save Inventory Settings',
                    'حفظ إعدادات المخزون',
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Language preferences panel
  Widget _buildLanguageSection() {
    final language = _settingsData.settings.language;

    return _buildSection(
      title: _t(
        'Language Preferences',
        'إعدادات اللغة',
      ),

      description: _t(
        'Choose your preferred interface language.',
        'اختر اللغة المفضلة لواجهة التطبيق.',
      ),

      icon: Icons.language_rounded,

      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,

          children: [
            _buildLanguageOption(
              AdminLanguage.english,
              language,
            ),

            _buildLanguageOption(
              AdminLanguage.arabic,
              language,
            ),
          ],
        ),

        const SizedBox(height: 16),

        Text(
          _t(
            'Language and text direction are applied immediately. '
            'Translation of internal pages is still pending.',

            'يتم تطبيق اللغة واتجاه النص فوراً. '
            'ترجمة الصفحات الداخلية لم تكتمل بعد.',
          ),

          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  // Reusable language option
  Widget _buildLanguageOption(
    AdminLanguage language,
    AdminLanguage currentLanguage,
  ) {
    final isSelected =
        language == currentLanguage;

    return ChoiceChip(
      label: Text(language.label),

      selected: isSelected,

      selectedColor:
          AdminTheme.primary.withValues(alpha: 0.12),

      onSelected: (_) {
        _settingsData.setLanguage(language);
      },

      labelStyle: TextStyle(
        color: isSelected
            ? AdminTheme.primary
            : AdminTheme.textSecondary,

        fontWeight: FontWeight.w600,
      ),
    );
  }

  // Restore default settings panel
  Widget _buildResetSection() {
    return _buildSection(
      title: _t(
        'Restore Defaults',
        'استعادة الإعدادات',
      ),

      description: _t(
        'Restore the original application preferences.',
        'استعادة إعدادات التطبيق الأصلية.',
      ),

      icon: Icons.settings_backup_restore_rounded,

      children: [
        Text(
          _t(
            'This resets notification, inventory and language '
            'preferences. Books and orders will not be deleted.',

            'تتم إعادة ضبط إعدادات الإشعارات والمخزون واللغة '
            'دون حذف الكتب أو الطلبات.',
          ),

          style: const TextStyle(
            fontSize: 13,
            color: AdminTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: _resetSettings,

          icon: const Icon(
            Icons.restart_alt_rounded,
          ),

          label: Text(
            _t(
              'Restore Default Settings',
              'استعادة الإعدادات الافتراضية',
            ),
          ),
        ),
      ],
    );
  }

  // Session management panel
  Widget _buildSessionSection() {
    return _buildSection(
      title: _t(
        'Session Management',
        'إدارة الجلسة',
      ),

      description: _t(
        'Manage your current authentication session.',
        'إدارة جلسة تسجيل الدخول الحالية.',
      ),

      icon: Icons.security_outlined,

      children: [
        Text(
          _t(
            'Sign out of your current administrator session.',
            'تسجيل الخروج من جلسة مسؤول النظام الحالية.',
          ),

          style: const TextStyle(
            fontSize: 13,
            color: AdminTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 20),

        ElevatedButton.icon(
          onPressed: _confirmLogout,

          icon: const Icon(
            Icons.logout_rounded,
          ),

          label: Text(
            _t('Sign Out', 'تسجيل الخروج'),
          ),

          style: ElevatedButton.styleFrom(
            backgroundColor: AdminTheme.error,
            foregroundColor: Colors.white,

            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  // Reusable settings switch
  Widget _buildSwitch({
    required String title,
    required String description,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,

      value: value,

      onChanged: onChanged,

      secondary: Container(
        width: 42,
        height: 42,

        decoration: BoxDecoration(
          color: AdminTheme.primary
              .withValues(alpha: 0.08),

          borderRadius:
              BorderRadius.circular(8),
        ),

        child: Icon(
          icon,
          size: 22,
          color: AdminTheme.primary,
        ),
      ),

      title: Text(
        title,

        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AdminTheme.textPrimary,
        ),
      ),

      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),

        child: Text(
          description,

          style: const TextStyle(
            fontSize: 12,
            color: AdminTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  // Reusable information row
  Widget _buildInformationRow({
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Text(
            label,

            style: const TextStyle(
              fontSize: 13,
              color: AdminTheme.textSecondary,
            ),
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: Text(
            value,

            textAlign: TextAlign.end,

            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  // Reusable settings section
  Widget _buildSection({
    required String title,
    required String description,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: AdminTheme.surface,

        borderRadius:
            BorderRadius.circular(12),

        border: Border.all(
          color: AdminTheme.border,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          // Section heading
          Row(
            children: [
              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: AdminTheme.primary
                      .withValues(alpha: 0.10),

                  borderRadius:
                      BorderRadius.circular(10),
                ),

                child: Icon(
                  icon,
                  color: AdminTheme.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AdminTheme.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      description,

                      style: const TextStyle(
                        fontSize: 12,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Divider(
            color: AdminTheme.border,
          ),

          const SizedBox(height: 20),

          ...children,
        ],
      ),
    );
  }
}
