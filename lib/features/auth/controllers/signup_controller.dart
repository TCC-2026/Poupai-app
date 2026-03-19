import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';

class SignupController extends ChangeNotifier {
  final AuthService _authService = AuthService();

  // PageController to manage steps
  final PageController pageController = PageController();
  int currentStep = 1;
  final int totalSteps = 5;

  // Form Field Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // State flags
  bool isLoading = false;
  String? errorMessage;
  
  // Password validation state
  bool get hasMinLength => passwordController.text.length >= 8;
  bool get hasUppercase => passwordController.text.contains(RegExp(r'[A-Z]'));
  bool get hasNumber => passwordController.text.contains(RegExp(r'[0-9]'));
  bool get hasSymbol => passwordController.text.contains(RegExp(r'[!@#%^&*(),.?":{}|<>]'));
  
  bool get isPasswordValid => hasMinLength && hasUppercase && hasNumber && hasSymbol;

  // Checks if the current step can advance
  bool get canAdvance {
    if (currentStep == 1) return nameController.text.trim().isNotEmpty;
    if (currentStep == 2) {
      final email = emailController.text.trim();
      return email.isNotEmpty && RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(email);
    }
    if (currentStep == 3) return true; // Phone is optional, can always skip
    if (currentStep == 4) return isPasswordValid;
    return true;
  }

  void nextStep() {
    if (currentStep < totalSteps) {
      currentStep++;
      pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
      if (currentStep == totalSteps) {
        register();
      } else {
        notifyListeners();
      }
    }
  }

  void previousStep() {
    if (currentStep > 1) {
      currentStep--;
      pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
      notifyListeners();
    }
  }

  void skipPhone() {
    if (currentStep == 3) {
      phoneController.clear();
      nextStep();
    }
  }

  void onPasswordChanged(String _) {
    notifyListeners(); // Re-trigger UI to show password strength indicators
  }

  void onFieldChanged(String _) {
    notifyListeners(); // General updater for forms
  }

  Future<void> register() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _authService.registerWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
        name: nameController.text.trim(),
        phone: phoneController.text.trim().isNotEmpty ? phoneController.text.trim() : null,
      );
    } catch (e) {
      errorMessage = e.toString();
      previousStep(); // Volta para o passo anterior para o usuário corrigir o erro
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
  
  @override
  void dispose() {
    pageController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
