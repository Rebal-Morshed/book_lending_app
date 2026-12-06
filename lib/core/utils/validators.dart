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

  static String? password(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) return l10n.fieldRequired;
    if (value.length < 6) return l10n.passwordTooShort;
    return null;
  }
}