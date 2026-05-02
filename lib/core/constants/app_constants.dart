class AppConstants {
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double largePadding = 24.0;
  static const double smallPadding = 8.0;
  static const double borderRadius = 12.0;
  static const double largeBorderRadius = 24.0;

  // Button Constants
  static const double buttonHeight = 50.0;
  static const double buttonBorderRadius = 12.0;

  // Form Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int minNameLength = 2;
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;

  // Token Constants
  static const int tokenExpiryHours = 1;  // Token expires after 1 hour
  static const int refreshTokenExpiryDays = 7;  // Refresh token expires after 7 days

  // Routes
  static const String splashRoute = '/splash';
  static const String onboardingRoute = '/onboarding';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String forgotPasswordRoute = '/forgot-password';
  static const String homeRoute = '/home';

  // Storage Keys
  static const String keyAccessToken = 'accessToken';
  static const String keyRefreshToken = 'refreshToken';
  static const String keyTokenExpiry = 'tokenExpiry';
  static const String keyRefreshTokenExpiry = 'refreshTokenExpiry';
  static const String keyUserId = 'userId';
  static const String keyUserEmail = 'userEmail';
  static const String keyUserName = 'userName';
  static const String keyUserRole = 'userRole';
  static const String keyHasSeenOnboarding = 'hasSeenOnboarding';
  static const String keyLoginTimestamp = 'loginTimestamp';
}