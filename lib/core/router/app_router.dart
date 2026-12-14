import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import 'app_routes.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const SignupPage(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const _RoutePlaceholder(),
    ),
    GoRoute(
      path: AppRoutes.subjects,
      builder: (context, state) => const _RoutePlaceholder(),
    ),
    GoRoute(
      path: '/subjects/:subjectId',
      builder: (context, state) => const _RoutePlaceholder(),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/new',
      builder: (context, state) => const _RoutePlaceholder(),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/:noteId',
      builder: (context, state) => const _RoutePlaceholder(),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/:noteId/study',
      builder: (context, state) => const _RoutePlaceholder(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const _RoutePlaceholder(),
    ),
  ],
);

class _RoutePlaceholder extends StatelessWidget {
  const _RoutePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('StudyBuddy is ready.')));
  }
}
