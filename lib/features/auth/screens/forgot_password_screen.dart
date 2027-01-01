import 'package:book_lending_app/core/utils/validators.dart';
import 'package:book_lending_app/features/auth/auth_error_text.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/features/auth/screens/otp_screen.dart';
import 'package:book_lending_app/features/auth/widgets/auth_form_layout.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialPhone = ''});

  final String initialPhone;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final auth = context.read<AuthProvider>();
    if (auth.isLoading || !_formKey.currentState!.validate()) return;
    final phone = _phone.text.trim();
    final sent = await auth.forgotPassword(phone);
    if (!mounted) return;

    if (!sent) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(authErrorText(l10n, auth.error))));
      return;
    }

    final reset = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => OtpScreen(
          resettingPassword: true,
          onVerify: (otp, password, confirmation) => auth.resetPassword(
            phone: phone,
            otp: otp,
            password: password,
            passwordConfirmation: confirmation,
          ),
          onResend: () async => await auth.forgotPassword(phone)
              ? OtpResendOutcome.sent
              : OtpResendOutcome.failed,
        ),
      ),
    );
    if (mounted && reset == true) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoading = context.watch<AuthProvider>().isLoading;
    return AuthFormLayout(
      title: l10n.forgotPassword,
      subtitle: l10n.recoveryPhoneHint,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: InputDecoration(labelText: l10n.phoneNumber),
              validator: (value) => Validators.phone(l10n, value),
            ),
            const SizedBox(height: 20),
            AuthSubmitButton(
              label: l10n.sendCode,
              isLoading: isLoading,
              onPressed: _sendCode,
            ),
            TextButton(
              onPressed: isLoading ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.login),
            ),
          ],
        ),
      ),
    );
  }
}
