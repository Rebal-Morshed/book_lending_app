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
  String get networkError => 'Connection problem, please try again';
}
