//بيحوّل نوع الخطأ لنص بلغة المستخدم.

import 'package:book_lending_app/l10n/app_localizations.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';

String authErrorText(AppLocalizations l10n, AuthError? error) {
  return switch (error) {
    AuthError.invalidCredentials => l10n.invalidCredentials,
    AuthError.phoneTaken => l10n.phoneTaken,
    AuthError.emailTaken => l10n.emailTaken,
    AuthError.invalidOtp => l10n.invalidOtp,
    AuthError.expiredOtp => l10n.expiredOtp,
    AuthError.otpAttemptLimit => l10n.otpAttemptLimit,
    AuthError.otpRateLimited => l10n.otpRateLimited,
    AuthError.invalidPasswordReset => l10n.invalidPasswordReset,
    AuthError.invalidRegistration => l10n.invalidRegistration,
    AuthError.network || null => l10n.networkError,
  };
}
