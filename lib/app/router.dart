import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_shell.dart';
import '../features/backup/presentation/restore_screen.dart';
import '../features/checkin/presentation/check_in_screen.dart';
import '../features/dashboard/presentation/today_screen.dart';
import '../features/knowledge/presentation/reflections_screen.dart';
import '../features/knowledge/presentation/card_screen.dart';
import '../features/knowledge/presentation/learn_screen.dart';
import '../features/knowledge/presentation/review_screen.dart';
import '../features/onboarding/application/profile_controller.dart';
import '../features/onboarding/presentation/profile_setup_screen.dart';
import '../features/onboarding/presentation/safety_check_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/settings/presentation/edit_profile_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/study/presentation/focus_screen.dart';
import '../features/flashcards/presentation/flashcard_review_screen.dart';
import '../features/flashcards/presentation/flashcards_screen.dart';
import '../features/study/presentation/subject_history_screen.dart';
import '../features/workout/presentation/workout_history_screen.dart';
import '../features/study/presentation/study_screen.dart';
import '../features/workout/presentation/train_screen.dart';
import '../features/workout/presentation/workout_screen.dart';

/// Every screen's address in one place, so no screen types a path by hand.
abstract final class AppRoutes {
  static const welcome = '/welcome';
  static const onboardingProfile = '/welcome/profile';
  static const onboardingSafety = '/welcome/safety';
  static const today = '/today';
  static const study = '/study';
  static const learn = '/learn';
  static const train = '/train';
  static const progress = '/progress';
  static const settings = '/settings';
  static const editProfile = '/edit-profile';
  static const checkIn = '/check-in';
  static const restore = '/restore';
  static String focus(int subjectId) => '/focus/$subjectId';
  static String subjectHistory(int subjectId) => '/subject/$subjectId';
  static String flashcards(int subjectId) => '/subject/$subjectId/cards';

  /// Reviews due flashcards of one subject, or of all when [subjectId] is
  /// `null`.
  static String flashcardReview({int? subjectId}) => subjectId == null
      ? '/flashcards/review'
      : '/flashcards/review?subject=$subjectId';
  static String card(String cardId) => '/card/$cardId';
  static String review(String cardId) => '/review/$cardId';
  static String workout(String templateId) => '/workout/$templateId';
  static const workoutHistory = '/workouts';
  static const reflections = '/reflections';
}

/// The app's router.
///
/// Its [GoRouter.redirect] acts like a guard at the door: without a saved
/// profile every address leads to onboarding, and with one, onboarding is
/// skipped. It runs again whenever the profile changes.
final routerProvider = Provider<GoRouter>((ref) {
  final profileChanged = ValueNotifier(0);
  // Only re-check the guard when the user gains or loses a profile.
  // Re-running it on every profile edit would rebuild the page history
  // while a screen is closing.
  ref.listen(profileControllerProvider, (previous, next) {
    final had = previous?.value != null;
    final has = next.value != null;
    if (had != has || previous?.isLoading != next.isLoading) {
      profileChanged.value++;
    }
  });

  final router = GoRouter(
    initialLocation: AppRoutes.today,
    refreshListenable: profileChanged,
    redirect: (context, state) {
      final hasProfile = ref.read(profileControllerProvider).value != null;
      final inOnboarding = state.matchedLocation.startsWith(AppRoutes.welcome);
      if (!hasProfile && !inOnboarding) return AppRoutes.welcome;
      if (hasProfile && inOnboarding) return AppRoutes.today;
      return null; // stay where you are
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
        routes: [
          GoRoute(
            path: 'profile',
            builder: (context, state) => const ProfileSetupScreen(),
          ),
          GoRoute(
            path: 'safety',
            builder: (context, state) => const SafetyCheckScreen(),
          ),
        ],
      ),
      // The five tabs. Each "branch" keeps its own history.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          _branch(AppRoutes.today, const TodayScreen()),
          _branch(AppRoutes.study, const StudyScreen()),
          _branch(AppRoutes.learn, const LearnScreen()),
          _branch(AppRoutes.train, const TrainScreen()),
          _branch(AppRoutes.progress, const ProgressScreen()),
        ],
      ),
      // A focus session covers the whole screen, without the tab bar.
      GoRoute(
        path: '/focus/:subjectId',
        builder: (context, state) => FocusScreen(
          subjectId: int.parse(state.pathParameters['subjectId']!),
        ),
      ),
      GoRoute(
        path: '/subject/:subjectId',
        builder: (context, state) => SubjectHistoryScreen(
          subjectId: int.parse(state.pathParameters['subjectId']!),
        ),
        routes: [
          GoRoute(
            path: 'cards',
            builder: (context, state) => FlashcardsScreen(
              subjectId: int.parse(state.pathParameters['subjectId']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/flashcards/review',
        builder: (context, state) => FlashcardReviewScreen(
          subjectId: int.tryParse(state.uri.queryParameters['subject'] ?? ''),
        ),
      ),
      // A Knowledge Card and its reviews also cover the whole screen.
      GoRoute(
        path: '/card/:cardId',
        builder: (context, state) =>
            CardScreen(cardId: state.pathParameters['cardId']!),
      ),
      GoRoute(
        path: '/review/:cardId',
        builder: (context, state) =>
            ReviewScreen(cardId: state.pathParameters['cardId']!),
      ),
      GoRoute(
        path: AppRoutes.reflections,
        builder: (context, state) => const ReflectionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.workoutHistory,
        builder: (context, state) => const WorkoutHistoryScreen(),
      ),
      GoRoute(
        path: '/workout/:templateId',
        builder: (context, state) =>
            WorkoutScreen(templateId: state.pathParameters['templateId']!),
      ),
      GoRoute(
        path: AppRoutes.checkIn,
        builder: (context, state) => const CheckInScreen(),
      ),
      GoRoute(
        path: AppRoutes.restore,
        builder: (context, state) => const RestoreScreen(),
      ),
      // Settings opens on top of the tabs, with a back button.
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      // A separate address (not inside /settings), so opening it from
      // Settings does not add a second Settings page to the history.
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    profileChanged.dispose();
  });
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );
}
