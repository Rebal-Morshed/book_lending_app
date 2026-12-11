import 'package:go_router/go_router.dart';
import 'package:book_lending_app/core/constants/app_routes.dart';
import 'package:book_lending_app/features/auth/providers/auth_provider.dart';
import 'package:book_lending_app/features/auth/screens/login_screen.dart';
import 'package:book_lending_app/features/books/screens/home_screen.dart';
import 'package:book_lending_app/shared/widgets/placeholder_screen.dart';
import 'package:book_lending_app/features/auth/screens/register_screen.dart';

GoRoute _placeholder(String path, String title) => GoRoute(
      path: path,
      builder: (context, state) => PlaceholderScreen(title: title),
    );

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: auth.isOwner ? AppRoutes.ownerHome : AppRoutes.home,
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final onAuthPage =
          location == AppRoutes.login || location == AppRoutes.register;

      if (!auth.isLoggedIn) return onAuthPage ? null : AppRoutes.login;
      if (onAuthPage) {
        return auth.isOwner ? AppRoutes.ownerHome : AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
),
      _placeholder(AppRoutes.search, 'Search'),
      GoRoute(
        path: AppRoutes.bookDetails,
        builder: (context, state) =>
            PlaceholderScreen(title: 'Book ${state.pathParameters['id']}'),
      ),
      _placeholder(AppRoutes.checkout, 'Checkout'),
      _placeholder(AppRoutes.myOrders, 'My Orders'),
      _placeholder(AppRoutes.favorites, 'Favorites'),
      _placeholder(AppRoutes.reports, 'Reports'),
      _placeholder(AppRoutes.settings, 'Settings'),
      // مؤقت: صفحة المالك بتستعمل HomeScreen لحتى نكتب شاشتها
      GoRoute(
        path: AppRoutes.ownerHome,
        builder: (context, state) => const HomeScreen(),
      ),
      _placeholder(AppRoutes.ownerAddBook, 'Add Book'),
      _placeholder(AppRoutes.ownerOrders, 'Owner Orders'),
    ],
  );
}