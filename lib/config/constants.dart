class AppConstants {
  static const String appName = 'Locked In';
  static const String appDescription = 'Stay focused, get more done';
  
  // Route names
  static const String loginRoute = '/login';
  static const String signupRoute = '/signup';
  static const String dashboardRoute = '/dashboard';
  static const String focusRoute = '/focus';
  static const String analyticsRoute = '/analytics';
  
  // Shared Preferences keys
  static const String themePreference = 'theme_preference';
  static const String userPreferences = 'user_preferences';
  
  // Focus session defaults
  static const int defaultFocusDuration = 25; // minutes
  static const int defaultBreakDuration = 5; // minutes
  
  // Prevent instantiation
  AppConstants._();
} 