import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:locked_in/config/constants.dart';
import 'package:locked_in/features/auth/auth.dart';
import 'package:locked_in/features/dashboard/dashboard.dart';
import 'package:locked_in/features/focus_mode/focus_mode.dart';
import 'package:locked_in/features/analytics/analytics.dart';
import 'package:locked_in/features/auth/screens/forgot_password_screen.dart';
import 'package:locked_in/features/auth/screens/login_screen.dart';
import 'package:locked_in/features/auth/screens/signup_screen.dart';
import 'package:locked_in/features/splash/screens/splash_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/focus',
      builder: (context, state) => const FocusScreen(),
    ),
    GoRoute(
      path: AppConstants.analyticsRoute,
      builder: (context, state) => const AnalyticsScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
  ],
); 