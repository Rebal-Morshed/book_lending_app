import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:book_lending_app/core/constants/app_routes.dart';
import 'package:book_lending_app/core/utils/validators.dart';
import 'package:book_lending_app/features/auth/auth_error_text.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/features/auth/models/registration_details.dart';
import 'package:book_lending_app/features/auth/screens/otp_screen.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';
import 'package:book_lending_app/features/auth/widgets/auth_form_layout.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (auth.isLoading || !_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final details = RegistrationDetails(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmationController.text,
      email: email.isEmpty ? null : email,
    );

    final outcome = await auth.register(details);
    if (!mounted) return;
    if (outcome == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(authErrorText(l10n, auth.error))));
      return;
    }
    if (outcome == RegistrationOutcome.otpRequired) {
      final verified = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => OtpScreen(
            onVerify: (otp, _, _) async =>
                await auth.register(details, otp: otp) ==
                RegistrationOutcome.created,
            onResend: () async {
              final resent = await auth.register(details);
              return switch (resent) {
                RegistrationOutcome.created => OtpResendOutcome.completed,
                RegistrationOutcome.otpRequired => OtpResendOutcome.sent,
                null => OtpResendOutcome.failed,
              };
            },
          ),
        ),
      );
      if (!mounted || verified != true) return;
    }

    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.registrationSuccess)));
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoading = context.watch<AuthProvider>().isLoading;

    String? validateName(String? value) {
      return (value ?? '').trim().isEmpty ? l10n.fieldRequired : null;
    }

    return AuthFormLayout(
      title: l10n.createAccount,
      subtitle: l10n.joinLibrary,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _firstNameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: l10n.firstName,
                prefixIcon: const Icon(Icons.person_outline),
                counterText: '',
              ),
              validator: validateName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastNameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: l10n.lastName,
                prefixIcon: const Icon(Icons.person_outline),
                counterText: '',
              ),
              validator: validateName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              decoration: InputDecoration(
                labelText: l10n.phoneNumber,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              validator: (value) => Validators.phone(l10n, value),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                labelText: l10n.optionalEmail,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              validator: (value) => Validators.optionalEmail(l10n, value),
            ),
            const SizedBox(height: 12),
            AuthPasswordField(
              controller: _passwordController,
              label: l10n.password,
              textInputAction: TextInputAction.next,
              validator: (value) => Validators.newPassword(l10n, value),
            ),
            const SizedBox(height: 12),
            AuthPasswordField(
              controller: _confirmationController,
              label: l10n.confirmPassword,
              validator: (value) => Validators.confirmPassword(
                l10n,
                value,
                _passwordController.text,
              ),
            ),
            const SizedBox(height: 24),
            AuthSubmitButton(
              label: l10n.register,
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.haveAccount),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => context.go(AppRoutes.login),
                  child: Text(l10n.login),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
