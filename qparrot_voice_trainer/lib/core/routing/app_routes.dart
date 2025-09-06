class AppRoutes {
  AppRoutes._();

  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String guestSetup = '/guest-setup';

  // Main App Routes
  static const String home = '/home';
  static const String record = '/record';
  static const String recordSave = '/record/save';
  static const String library = '/library';
  static const String phraseDetail = '/library/phrase/:id';
  static const String training = '/training';
  static const String trainingSession = '/training/session';
  static const String statistics = '/statistics';
  static const String settings = '/settings';

  // Utility methods
  static String phraseDetailRoute(String phraseId) =>
      '/library/phrase/$phraseId';
}