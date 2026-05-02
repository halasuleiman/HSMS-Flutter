import 'package:flutter/material.dart';
import 'package:gradproject/core/auth/token_manager.dart';
import 'package:gradproject/core/constants/app_constants.dart';
import 'package:gradproject/screens/dashboard/dashboard_screen.dart';
import 'package:gradproject/screens/registration/login_screen.dart';
import 'package:gradproject/screens/registration/register_screen.dart';
import 'package:gradproject/screens/registration/forgot_password_screen.dart';
import 'package:gradproject/screens/splash/splash_screen.dart';
import 'package:gradproject/screens/splash/onboarding_screen.dart';
import 'package:gradproject/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize TokenManager before app starts
  await TokenManager().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Health Communication System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppConstants.splashRoute,
      routes: {
        AppConstants.splashRoute: (context) => const SplashScreen(),
        AppConstants.onboardingRoute: (context) => const OnboardingScreen(),
        AppConstants.loginRoute: (context) => const LoginScreen(),
        AppConstants.registerRoute: (context) => const RegisterScreen(),
        AppConstants.forgotPasswordRoute: (context) => const ForgotPasswordScreen(),
        AppConstants.homeRoute: (context) => const DashboardScreen(),
      },
    );
  }
}