import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/notes_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';
import '../../features/study_tools/presentation/pages/study_hub_page.dart';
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
      builder: (context, state) => const SubjectsPage(),
    ),
    GoRoute(
      path: '/subjects/:subjectId',
      builder: (context, state) {
        final subjectId = state.pathParameters['subjectId']!;
        final subjectName = state.extra is String
            ? state.extra! as String
            : 'Subject';
        return NotesPage(subjectId: subjectId, subjectName: subjectName);
      },
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/new',
      builder: (context, state) =>
          NoteEditorPage(subjectId: state.pathParameters['subjectId']!),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/:noteId',
      builder: (context, state) => NoteEditorPage(
        subjectId: state.pathParameters['subjectId']!,
        noteId: state.pathParameters['noteId']!,
      ),
    ),
    GoRoute(
      path: '/subjects/:subjectId/notes/:noteId/study',
      builder: (context, state) => StudyHubPage(
        subjectId: state.pathParameters['subjectId']!,
        noteId: state.pathParameters['noteId']!,
      ),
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
