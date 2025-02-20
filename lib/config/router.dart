import 'package:go_router/go_router.dart';
import 'package:locked_in/config/constants.dart';
import 'package:locked_in/features/auth/auth.dart';
import 'package:locked_in/features/dashboard/dashboard.dart';
import 'package:locked_in/features/focus_mode/focus_mode.dart';
import 'package:locked_in/features/analytics/analytics.dart';

final router = GoRouter(
  initialLocation: AppConstants.loginRoute,
  routes: [
    GoRoute(
      path: AppConstants.loginRoute,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppConstants.signupRoute,
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: AppConstants.dashboardRoute,
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: AppConstants.focusRoute,
      builder: (context, state) => const FocusScreen(),
    ),
    GoRoute(
      path: AppConstants.analyticsRoute,
      builder: (context, state) => const AnalyticsScreen(),
    ),
  ],
); 