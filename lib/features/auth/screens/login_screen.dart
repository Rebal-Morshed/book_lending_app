import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:book_lending_app/core/constants/app_routes.dart';
import 'package:book_lending_app/core/utils/validators.dart';
import 'package:book_lending_app/features/auth/auth_error_text.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/features/auth/screens/forgot_password_screen.dart';
import 'package:book_lending_app/features/auth/widgets/auth_form_layout.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (auth.isLoading || !_formKey.currentState!.validate()) return;

    final success = await auth.login(
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted || success) return;

    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(authErrorText(l10n, auth.error))));
  }

  Future<void> _openRecovery() async {
    final reset = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            ForgotPasswordScreen(initialPhone: _phoneController.text.trim()),
      ),
    );
    if (!mounted || reset != true) return;

    _passwordController.clear();
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.passwordResetSuccess)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final isLoading = auth.isLoading;

    return AuthFormLayout(
      title: l10n.login,
      subtitle: l10n.welcomeBack,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (auth.sessionCheckFailed) ...[
              Text(l10n.sessionRestoreFailed, textAlign: TextAlign.center),
              TextButton(
                onPressed: isLoading ? null : auth.init,
                child: Text(l10n.retrySession),
              ),
              const SizedBox(height: 12),
            ],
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
            AuthPasswordField(
              controller: _passwordController,
              label: l10n.password,
              validator: (value) =>
                  value == null || value.isEmpty ? l10n.fieldRequired : null,
            ),
            TextButton(
              onPressed: isLoading ? null : _openRecovery,
              child: Text(l10n.forgotPassword),
            ),
            const SizedBox(height: 12),
            AuthSubmitButton(
              label: l10n.login,
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.noAccount),
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => context.go(AppRoutes.register),
                  child: Text(l10n.register),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
