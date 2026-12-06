import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';
import 'package:book_lending_app/core/localization/locale_provider.dart';
import 'package:book_lending_app/core/router/app_router.dart';
import 'package:book_lending_app/core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localeProvider = LocaleProvider();
  await localeProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: localeProvider),
      ],
      child: const BookLendingApp(),
    ),
  );
}

class BookLendingApp extends StatelessWidget {
  const BookLendingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: appRouter,
    );
  }
}