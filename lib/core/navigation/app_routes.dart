import 'package:flutter/material.dart';
import '../../features/auth/pages/initial_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/signup_page.dart';
import '../../features/auth/pages/forgot_password_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String forgotPassword = '/forgot-password';

  static Map<String, WidgetBuilder> get routes => {
    initial: (_) => const InitialPage(),
    login: (_) => const LoginPage(),
    signup: (_) => const SignupPage(),
    forgotPassword: (_) => const ForgotPasswordPage(),
    dashboard: (_) => const DashboardPage(),
    forgotPassword: (_) => const ForgotPasswordPage(),
  };
}
