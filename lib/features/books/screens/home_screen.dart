//شاشة مؤقتة لتجربة اللغتين.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';
import 'package:book_lending_app/core/localization/locale_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = context.read<LocaleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: l10n.language,
            onPressed: () => localeProvider.toggle(),
          ),
        ],
      ),
      body: Center(child: Text(l10n.login)),
    );
  }
}