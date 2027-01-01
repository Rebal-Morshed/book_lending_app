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

  @override
  String get optionalEmail => 'البريد الإلكتروني (اختياري)';

  @override
  String get invalidEmail => 'أدخل عنوان بريد إلكتروني صالحاً.';

  @override
  String get emailTaken => 'هذا البريد الإلكتروني مسجّل مسبقاً.';

  @override
  String get verifyEmail => 'تحقّق من بريدك الإلكتروني';

  @override
  String get otpEmailHint => 'تحقق من بريدك الإلكتروني للعثور على الرمز.';

  @override
  String get otpCode => 'رمز التحقق';

  @override
  String get otpSixDigits => 'أدخل الأرقام الستة.';

  @override
  String get verifyCode => 'تحقّق من الرمز';

  @override
  String get invalidOtp => 'الرمز مرفوض. تأكّد منه وحاول مرة أخرى.';

  @override
  String get expiredOtp => 'انتهت صلاحية الرمز. اطلب رمزاً جديداً.';

  @override
  String get otpAttemptLimit => 'وصلت إلى حدّ المحاولات. اطلب رمزاً جديداً.';

  @override
  String get otpRateLimited => 'انتظر قبل طلب رمز آخر.';

  @override
  String otpExpiresIn(String time) {
    return 'تنتهي صلاحية الرمز خلال $time';
  }

  @override
  String get resendCode => 'أعد إرسال الرمز';

  @override
  String resendIn(String time) {
    return 'إعادة الإرسال بعد $time';
  }

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get recoveryPhoneHint => 'أدخل رقم الموبايل المرتبط بحسابك.';

  @override
  String get sendCode => 'أرسل رمز التحقق';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get invalidPasswordReset => 'راجع البيانات وحاول مرة أخرى.';

  @override
  String get passwordResetCodeHint =>
      'إذا كان الرقم مرتبطًا بحساب فيه بريد إلكتروني موثّق، سيتم إرسال رمز التحقق إليه.';

  @override
  String get passwordResetSuccess =>
      'تم تغيير كلمة المرور. سجّل الدخول بكلمة المرور الجديدة.';
}
