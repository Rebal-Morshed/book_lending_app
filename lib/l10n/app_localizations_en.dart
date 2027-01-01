// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Book Lending';

  @override
  String get login => 'Log in';

  @override
  String get register => 'Register';

  @override
  String get logout => 'Log out';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get fullName => 'Full name';

  @override
  String get password => 'Password';

  @override
  String get language => 'Language';

  @override
  String get createAccount => 'Create account';

  @override
  String get joinLibrary => 'Join our library';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get registrationPasswordTooShort =>
      'Password must be at least 8 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidPhone => 'Enter a valid phone number (e.g. 0912345678)';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get invalidCredentials => 'Incorrect phone number or password';

  @override
  String get phoneTaken => 'This phone number is already registered';

  @override
  String get registrationSuccess => 'Account created. You can now log in.';

  @override
  String get invalidRegistration =>
      'Check your registration details and try again.';

  @override
  String get sessionRestoreFailed =>
      'Could not verify your session. Try again or log in.';

  @override
  String get retrySession => 'Retry session check';

  @override
  String get networkError => 'Connection problem, please try again';

  @override
  String get optionalEmail => 'Email (optional)';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get emailTaken => 'This email address is already registered.';

  @override
  String get verifyEmail => 'Verify your email';

  @override
  String get otpEmailHint => 'Check your email for the verification code.';

  @override
  String get otpCode => 'Verification code';

  @override
  String get otpSixDigits => 'Enter all 6 digits.';

  @override
  String get verifyCode => 'Verify code';

  @override
  String get invalidOtp => 'The code was rejected. Check it and try again.';

  @override
  String get expiredOtp => 'This code has expired. Request a new one.';

  @override
  String get otpAttemptLimit =>
      'You have reached the attempt limit. Request a new code.';

  @override
  String get otpRateLimited => 'Please wait before requesting another code.';

  @override
  String otpExpiresIn(String time) {
    return 'Code expires in $time';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get recoveryPhoneHint =>
      'Enter the mobile number linked to your account.';

  @override
  String get sendCode => 'Send verification code';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get newPassword => 'New password';

  @override
  String get invalidPasswordReset => 'Check the details and try again.';

  @override
  String get passwordResetCodeHint =>
      'If the number is linked to an account with a verified email, the verification code will be sent there.';

  @override
  String get passwordResetSuccess =>
      'Password changed. Log in with your new password.';
}
