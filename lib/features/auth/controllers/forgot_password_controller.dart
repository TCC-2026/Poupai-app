import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';

class ForgotPasswordController extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final PageController pageController = PageController();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  int _currentStep = 1;
  bool _isLoading = false;
  String? _errorMessage;
  bool _emailSent = false;

  int get currentStep => _currentStep;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get emailSent => _emailSent;

  set errorMessage(String? value) {
    _errorMessage = value;
    notifyListeners();
  }

  Future<void> sendResetEmail() async {
    if (emailController.text.isEmpty) {
      _errorMessage = "Por favor, insira seu e-mail.";
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.sendPasswordResetEmail(emailController.text.trim());
      _emailSent = true;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool get canAdvance {
    if (_isLoading) return false;
    return emailController.text.isNotEmpty && emailController.text.contains('@');
  }

  @override
  void dispose() {
    emailController.dispose();
    codeController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    pageController.dispose();
    super.dispose();
  }
}
