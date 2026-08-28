import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/activity/presentation/activity_detail_screen.dart';
import '../../features/assistant/presentation/assistant_screen.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/growth/presentation/growth_screen.dart';
import '../../features/home/presentation/home_providers.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/milestones/presentation/milestones_screen.dart';
import '../../features/nutrition/presentation/nutrition_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/subscription/presentation/paywall_screen.dart';
import '../../features/vaccination/presentation/vaccination_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/sign-in',
    refreshListenable: _AuthRefresh(ref),
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/sign-in';
      final user = auth.valueOrNull;
      final loading = auth.isLoading;
      if (loading) return null;
      if (user == null && !loggingIn) return '/sign-in';
      if (user != null && loggingIn) {
        // Let sign-in screen decide onboarding vs home after session.
        return null;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(
        path: '/activity/:id',
        builder: (context, state) => ActivityDetailScreen(
          activityId: state.pathParameters['id']!,
          childId: state.uri.queryParameters['childId'],
          taskId: state.uri.queryParameters['taskId'],
        ),
      ),
      GoRoute(path: '/nutrition', builder: (_, __) => const NutritionScreen()),
      GoRoute(path: '/vaccines', builder: (_, __) => const VaccinationScreen()),
      GoRoute(path: '/milestones', builder: (_, __) => const MilestonesScreen()),
      GoRoute(path: '/paywall', builder: (_, __) => const PaywallScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, __) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/growth', builder: (_, __) => const GrowthScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/explore', builder: (_, __) => const ExploreScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/assistant', builder: (_, __) => const AssistantScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this.ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
    ref.listen(childrenProvider, (_, __) {});
  }
  final Ref ref;
}
