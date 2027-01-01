import 'dart:async';

import 'package:book_lending_app/core/utils/validators.dart';
import 'package:book_lending_app/features/auth/auth_error_text.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';
import 'package:book_lending_app/features/auth/widgets/auth_form_layout.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

enum OtpResendOutcome { sent, completed, failed }

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.onVerify,
    required this.onResend,
    this.resettingPassword = false,
  });

  final Future<bool> Function(String otp, String password, String confirmation)
  onVerify;
  final Future<OtpResendOutcome> Function() onResend;
  final bool resettingPassword;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _validity = Duration(minutes: 5);
  static const _resendDelay = Duration(seconds: 60);
  static const _maxAttempts = 5;

  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  late DateTime _expiresAt;
  late DateTime _canResendAt;
  late final Timer _ticker;
  int _failedAttempts = 0;

  @override
  void initState() {
    super.initState();
    _startChallenge();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    _otp.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _startChallenge() {
    final now = DateTime.now();
    _expiresAt = now.add(_validity);
    _canResendAt = now.add(_resendDelay);
    _failedAttempts = 0;
  }

  int _secondsUntil(DateTime time) {
    final remaining = time.difference(DateTime.now()).inMilliseconds;
    return remaining <= 0 ? 0 : (remaining + 999) ~/ 1000;
  }

  String _clock(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _delayResend(Duration? retryAfter) {
    final deadline = DateTime.now().add(retryAfter ?? _resendDelay);
    if (deadline.isAfter(_canResendAt)) _canResendAt = deadline;
  }

  Future<void> _verify() async {
    final auth = context.read<AuthProvider>();
    if (auth.isLoading ||
        _failedAttempts >= _maxAttempts ||
        _secondsUntil(_expiresAt) == 0 ||
        !_formKey.currentState!.validate()) {
      return;
    }

    final success = await widget.onVerify(
      _otp.text,
      _password.text,
      _confirmation.text,
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    switch (auth.error) {
      case AuthError.invalidOtp:
        setState(() => _failedAttempts++);
      case AuthError.otpAttemptLimit:
        setState(() {
          _failedAttempts = _maxAttempts;
          final retryAfter = auth.retryAfter;
          if (retryAfter != null) _delayResend(retryAfter);
        });
      case AuthError.expiredOtp:
        setState(() => _expiresAt = DateTime.now());
      default:
        break;
    }

    final l10n = AppLocalizations.of(context)!;
    _showMessage(
      _failedAttempts >= _maxAttempts
          ? l10n.otpAttemptLimit
          : authErrorText(l10n, auth.error),
    );
  }

  Future<void> _resend() async {
    final auth = context.read<AuthProvider>();
    if (auth.isLoading || _secondsUntil(_canResendAt) != 0) return;

    final result = await widget.onResend();
    if (!mounted) return;
    if (result == OtpResendOutcome.completed) {
      Navigator.of(context).pop(true);
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    if (result == OtpResendOutcome.sent) {
      _otp.clear();
      setState(_startChallenge);
      _showMessage(
        widget.resettingPassword
            ? l10n.passwordResetCodeHint
            : l10n.otpEmailHint,
      );
      return;
    }

    if (auth.error == AuthError.otpRateLimited) {
      setState(() => _delayResend(auth.retryAfter));
    }
    _showMessage(authErrorText(l10n, auth.error));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context)!;
    final secondsLeft = _secondsUntil(_expiresAt);
    final resendSeconds = _secondsUntil(_canResendAt);
    final locked = _failedAttempts >= _maxAttempts;
    final status = locked
        ? l10n.otpAttemptLimit
        : secondsLeft == 0
        ? l10n.expiredOtp
        : l10n.otpExpiresIn(_clock(secondsLeft));

    return AuthFormLayout(
      title: widget.resettingPassword ? l10n.resetPassword : l10n.verifyEmail,
      subtitle: widget.resettingPassword
          ? l10n.passwordResetCodeHint
          : l10n.otpEmailHint,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _otp,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(letterSpacing: 8),
              inputFormatters: [
                TextInputFormatter.withFunction((_, value) {
                  final digits = value.text.runes.map((rune) {
                    if (rune >= 0x660 && rune <= 0x669)
                      return rune - 0x660 + 0x30;
                    if (rune >= 0x6F0 && rune <= 0x6F9)
                      return rune - 0x6F0 + 0x30;
                    return rune;
                  });
                  final text = String.fromCharCodes(digits);
                  return value.copyWith(text: text);
                }),
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              decoration: InputDecoration(labelText: l10n.otpCode),
              validator: (value) =>
                  value?.length == 6 ? null : l10n.otpSixDigits,
            ),
            if (widget.resettingPassword) ...[
              const SizedBox(height: 12),
              AuthPasswordField(
                controller: _password,
                label: l10n.newPassword,
                textInputAction: TextInputAction.next,
                validator: (value) => Validators.newPassword(l10n, value),
              ),
              const SizedBox(height: 12),
              AuthPasswordField(
                controller: _confirmation,
                label: l10n.confirmPassword,
                validator: (value) =>
                    Validators.confirmPassword(l10n, value, _password.text),
              ),
            ],
            const SizedBox(height: 12),
            Text(status, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: auth.isLoading || locked || secondsLeft == 0
                  ? null
                  : _verify,
              child: Text(
                widget.resettingPassword ? l10n.resetPassword : l10n.verifyCode,
              ),
            ),
            TextButton(
              onPressed: auth.isLoading || resendSeconds != 0 ? null : _resend,
              child: Text(
                resendSeconds == 0
                    ? l10n.resendCode
                    : l10n.resendIn(_clock(resendSeconds)),
              ),
            ),
            TextButton(
              onPressed: auth.isLoading
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(MaterialLocalizations.of(context).backButtonTooltip),
            ),
          ],
        ),
      ),
    );
  }
}
