import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../features/authentication/presentation/screens/login_screen.dart';
import '../../../features/authentication/presentation/screens/guest_setup_screen.dart';
import '../../../features/authentication/presentation/screens/splash_screen.dart';
import '../../../features/home/presentation/screens/home_screen.dart';
import '../../../features/recording/presentation/screens/recording_screen.dart';
import '../../../features/library/presentation/screens/library_screen.dart';
import '../../../features/training/presentation/screens/training_screen.dart';
import '../../../features/training/presentation/screens/training_session_screen.dart';
import '../../../features/statistics/presentation/screens/statistics_screen.dart';
import '../../../features/settings/presentation/screens/settings_screen.dart';
import '../../../shared/widgets/shells/authentication_shell.dart';
import '../../../shared/widgets/shells/main_app_shell.dart';
import 'app_routes.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      // Splash Screen (no shell)
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Authentication Shell Routes
      ShellRoute(
        builder: (context, state, child) => AuthenticationShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.login,
            builder: (context, state) => const LoginScreen(),
          ),
          GoRoute(
            path: AppRoutes.guestSetup,
            builder: (context, state) => const GuestSetupScreen(),
          ),
        ],
      ),

      // Main App Shell Routes
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainAppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.record,
            builder: (context, state) => const RecordingScreen(),
            routes: [
              GoRoute(
                path: 'save',
                builder: (context, state) {
                  final audioPath = state.extra as String?;
                  return RecordingScreen(preRecordedPath: audioPath);
                },
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.library,
            builder: (context, state) => const LibraryScreen(),
            routes: [
              GoRoute(
                path: 'phrase/:id',
                builder: (context, state) {
                  final phraseId = state.pathParameters['id']!;
                  return LibraryScreen(selectedPhraseId: phraseId);
                },
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.training,
            builder: (context, state) => const TrainingScreen(),
            routes: [
              GoRoute(
                path: 'session',
                builder: (context, state) {
                  final sessionConfig = state.extra as Map<String, dynamic>?;
                  return TrainingSessionScreen(config: sessionConfig);
                },
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.statistics,
            builder: (context, state) => const StatisticsScreen(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'The page "${state.uri}" could not be found.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
    redirect: (context, state) {
      // Add authentication logic here later
      // For now, allow all routes
      return null;
    },
  );

  // Navigation helper methods
  static void goToLogin() {
    _router.go(AppRoutes.login);
  }

  static void goToGuestSetup() {
    _router.go(AppRoutes.guestSetup);
  }

  static void goToHome() {
    _router.go(AppRoutes.home);
  }

  static void goToRecord() {
    _router.go(AppRoutes.record);
  }

  static void goToLibrary() {
    _router.go(AppRoutes.library);
  }

  static void goToPhraseDetail(String phraseId) {
    _router.go(AppRoutes.phraseDetailRoute(phraseId));
  }

  static void goToTraining() {
    _router.go(AppRoutes.training);
  }

  static void goToTrainingSession({Map<String, dynamic>? config}) {
    _router.go(AppRoutes.trainingSession, extra: config);
  }

  static void goToStatistics() {
    _router.go(AppRoutes.statistics);
  }

  static void goToSettings() {
    _router.go(AppRoutes.settings);
  }

  static void pop() {
    _router.pop();
  }

  static bool canPop() {
    return _router.canPop();
  }
}