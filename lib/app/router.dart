import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_shell.dart';
import '../features/dashboard/presentation/today_screen.dart';
import '../features/knowledge/presentation/learn_screen.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/study/presentation/study_screen.dart';
import '../features/workout/presentation/train_screen.dart';

/// Every screen's address in one place, so no screen types a path by hand.
abstract final class AppRoutes {
  static const today = '/today';
  static const study = '/study';
  static const learn = '/learn';
  static const train = '/train';
  static const progress = '/progress';
  static const settings = '/settings';
}

/// The app's router.
///
/// It is a Riverpod provider so that each test gets a fresh router, and so
/// later milestones can redirect (for example to onboarding) based on app
/// state.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.today,
    routes: [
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
      // Settings opens on top of the tabs, with a back button.
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );
}
