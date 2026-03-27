import 'package:go_router/go_router.dart';
import 'package:local_bus_finder/features/auth/screens/splash_screen.dart';
import 'package:local_bus_finder/features/auth/screens/login_screen.dart';
import 'package:local_bus_finder/features/auth/screens/register_screen.dart';
import 'package:local_bus_finder/features/search/screens/home_screen.dart';
import 'package:local_bus_finder/features/search/screens/search_results_screen.dart';
import 'package:local_bus_finder/features/route_detail/screens/route_detail_screen.dart';
import 'package:local_bus_finder/features/submit_route/screens/submit_route_screen.dart';
import 'package:local_bus_finder/features/profile/screens/profile_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen()),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(
        path: '/search-results',
        builder: (context, state) => const SearchResultsScreen()),
    GoRoute(
      path: '/route-detail/:id',
      builder: (context, state) =>
          RouteDetailScreen(routeId: state.pathParameters['id']!),
    ),
    GoRoute(
        path: '/submit-route',
        builder: (context, state) => const SubmitRouteScreen()),
    GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen()),
  ],
);
