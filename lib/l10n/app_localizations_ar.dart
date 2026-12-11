// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'استعارة الكتب';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get phoneNumber => 'رقم الموبايل';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get password => 'كلمة المرور';

  @override
  String get language => 'اللغة';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get joinLibrary => 'انضم إلى مكتبتنا';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get lastName => 'الكنية';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get registrationPasswordTooShort =>
      'كلمة المرور يجب أن تكون 8 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get haveAccount => 'لديك حساب؟';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get welcomeBack => 'أهلاً بعودتك';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidPhone => 'أدخل رقم موبايل صحيح (مثال: 0912345678)';

  @override
  String get passwordTooShort => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';

  @override
  String get invalidCredentials => 'رقم الموبايل أو كلمة المرور غير صحيحة';

  @override
  String get phoneTaken => 'رقم الموبايل مسجل مسبقاً';

  @override
  String get registrationSuccess => 'تم إنشاء الحساب. يمكنك تسجيل الدخول الآن.';

  @override
  String get invalidRegistration => 'راجع بيانات إنشاء الحساب وحاول مرة أخرى.';

  @override
  String get sessionRestoreFailed =>
      'تعذّر التحقق من الجلسة. حاول مرة أخرى أو سجّل الدخول.';

  @override
  String get retrySession => 'أعد التحقق من الجلسة';

  @override
  String get networkError => 'مشكلة في الاتصال، حاول مرة أخرى';
}
