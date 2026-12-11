import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';
import 'package:book_lending_app/core/localization/locale_provider.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/features/auth/auth_error_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: l10n.language,
            onPressed: () => context.read<LocaleProvider>().toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
            onPressed: auth.isLoading
                ? null
                : () async {
                    final success = await auth.logout();
                    if (!context.mounted || success) return;

                    final l10n = AppLocalizations.of(context)!;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(authErrorText(l10n, auth.error))),
                    );
                  },
          ),
        ],
      ),
      body: Center(child: Text('${user?.name} (${user?.role.name})')),
    );
  }
}
