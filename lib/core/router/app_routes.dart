abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String subjects = '/subjects';

  static String subject(String subjectId) => '/subjects/$subjectId';

  static String newNote(String subjectId) => '/subjects/$subjectId/notes/new';

  static String note(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId';

  static String study(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId/study';
}
