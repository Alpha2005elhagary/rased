import 'package:go_router/go_router.dart';
import '../../presentation/viewmodels/auth_viewmodel.dart';
import '../../presentation/views/splash/splash_screen.dart';
import '../../presentation/views/onboarding/onboarding_screen.dart';
import '../../presentation/views/auth/auth_screen.dart';
import '../../presentation/views/shell/main_shell.dart';
import '../../presentation/views/home/home_screen.dart';
import '../../presentation/views/monitor/monitor_screen.dart';
import '../../presentation/views/history/history_screen.dart';
import '../../presentation/views/settings/settings_screen.dart';
import '../../presentation/views/analytics/analytics_screen.dart';
import '../../presentation/views/multicam/multicam_screen.dart';
import '../../presentation/views/reports/reports_screen.dart';
import '../../presentation/views/logs/logs_screen.dart';
import '../../presentation/views/kiosk/kiosk_screen.dart';
import '../../presentation/views/session/session_screen.dart';

class AppRouter {
  static GoRouter create(AuthViewModel auth) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: auth,
      redirect: (context, state) {
        final loggedIn = auth.user != null;
        final onPublic = state.matchedLocation == '/auth' ||
            state.matchedLocation == '/onboarding' ||
            state.matchedLocation == '/splash';
        if (!loggedIn && !onPublic) {
          return '/auth';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
        GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
        GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            GoRoute(path: '/monitor', builder: (_, __) => const MonitorScreen()),
            GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
            GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
          ],
        ),
        GoRoute(path: '/analytics', builder: (_, __) => const AnalyticsScreen()),
        GoRoute(path: '/multicam', builder: (_, __) => const MultiCamScreen()),
        GoRoute(path: '/reports', builder: (_, __) => const ReportsScreen()),
        GoRoute(path: '/logs', builder: (_, __) => const LogsScreen()),
        GoRoute(path: '/kiosk', builder: (_, __) => const KioskScreen()),
        GoRoute(path: '/session', builder: (_, __) => const SessionScreen()),
      ],
    );
  }
}
