// كل المسارات معرّفة من هلق، وكل الصفحات اللي لسا ما انكتبت بتفتح شاشة مؤقتة.



import 'package:go_router/go_router.dart';
import 'package:book_lending_app/core/constants/app_routes.dart';
import 'package:book_lending_app/features/books/screens/home_screen.dart';
import 'package:book_lending_app/shared/widgets/placeholder_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const PlaceholderScreen(title: 'Login'),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const PlaceholderScreen(title: 'Register'),
    ),
    GoRoute(
      path: AppRoutes.search,
      builder: (context, state) => const PlaceholderScreen(title: 'Search'),
    ),
    GoRoute(
      path: AppRoutes.bookDetails,
      builder: (context, state) =>
          PlaceholderScreen(title: 'Book ${state.pathParameters['id']}'),
    ),
    GoRoute(
      path: AppRoutes.checkout,
      builder: (context, state) => const PlaceholderScreen(title: 'Checkout'),
    ),
    GoRoute(
      path: AppRoutes.myOrders,
      builder: (context, state) => const PlaceholderScreen(title: 'My Orders'),
    ),
    GoRoute(
      path: AppRoutes.favorites,
      builder: (context, state) => const PlaceholderScreen(title: 'Favorites'),
    ),
    GoRoute(
      path: AppRoutes.reports,
      builder: (context, state) => const PlaceholderScreen(title: 'Reports'),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const PlaceholderScreen(title: 'Settings'),
    ),
    GoRoute(
      path: AppRoutes.ownerHome,
      builder: (context, state) => const PlaceholderScreen(title: 'Owner'),
    ),
    GoRoute(
      path: AppRoutes.ownerAddBook,
      builder: (context, state) => const PlaceholderScreen(title: 'Add Book'),
    ),
    GoRoute(
      path: AppRoutes.ownerOrders,
      builder: (context, state) =>
          const PlaceholderScreen(title: 'Owner Orders'),
    ),
  ],
);