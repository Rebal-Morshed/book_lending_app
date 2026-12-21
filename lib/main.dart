import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:book_lending_app/l10n/app_localizations.dart';
import 'package:book_lending_app/core/localization/locale_provider.dart';
import 'package:book_lending_app/core/router/app_router.dart';
import 'package:book_lending_app/core/storage/session_storage.dart';
import 'package:book_lending_app/core/theme/app_theme.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/features/auth/services/mock_auth_service.dart';
import 'package:dio/dio.dart';
import 'package:book_lending_app/features/auth/services/api_auth_service.dart';
import 'package:book_lending_app/core/storage/secure_session_storage.dart';
import 'package:book_lending_app/features/cart/providers/cart_provider.dart';
import 'package:book_lending_app/features/favorites/providers/favorites_provider.dart';
import 'package:book_lending_app/features/orders/providers/orders_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localeProvider = LocaleProvider();
  await localeProvider.load();

  const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  final mockAuth = MockAuthService();

  final authService = apiBaseUrl.isEmpty
      ? mockAuth
      : ApiAuthService(
          Dio(
            BaseOptions(
              baseUrl: apiBaseUrl,
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 10),
              contentType: Headers.jsonContentType,
              headers: {'Accept': Headers.jsonContentType},
            ),
          ),
        );

  final authProvider = AuthProvider(
    authService,
    apiBaseUrl.isEmpty ? SessionStorage() : SecureSessionStorage(apiBaseUrl),
  );

  await authProvider.init();

  final router = createRouter(authProvider);

  runApp(
    MultiProvider(
      providers: [
      ChangeNotifierProvider.value(value: localeProvider),
      ChangeNotifierProvider.value(value: authProvider),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => FavoritesProvider(),),
      ChangeNotifierProvider(create: (_) => OrdersProvider(),),
      ],
      child: BookLendingApp(router: router),
    ),
  );
}

class BookLendingApp extends StatelessWidget {
  final GoRouter router;
  const BookLendingApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
