//فحص الحقول. صيغة الرقم هون 09 وبعدها 8 أرقام

import 'package:book_lending_app/l10n/app_localizations.dart';

class Validators {
  static final _phone = RegExp(r'^09\d{8}$');

  static String? phone(AppLocalizations l10n, String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return l10n.fieldRequired;
    if (!_phone.hasMatch(v)) return l10n.invalidPhone;
    return null;
  }

  static String? optionalEmail(AppLocalizations l10n, String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    if (email.length > 255 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return l10n.invalidEmail;
    }
    return null;
  }

  static String? newPassword(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) return l10n.fieldRequired;
    if (value.runes.length < 8) return l10n.registrationPasswordTooShort;
    return null;
  }

  static String? confirmPassword(
    AppLocalizations l10n,
    String? value,
    String password,
  ) {
    if (value == null || value.isEmpty) return l10n.fieldRequired;
    return value == password ? null : l10n.passwordsDoNotMatch;
  }

  static String? password(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) return l10n.fieldRequired;
    if (value.length < 6) return l10n.passwordTooShort;
    return null;
  }
}
