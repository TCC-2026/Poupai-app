import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/password_rules.dart';

class SignupController extends ChangeNotifier {
  final AuthService _authService = AuthService();

  // PageController to manage steps
  final PageController pageController = PageController();
  int currentStep = 1;
  final int totalSteps = 7;

  // Form Field Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController balanceController = TextEditingController(text: '0,00');

  // Country dial code
  String selectedDialCode = '+55';
  String selectedCountryFlag = '🇧🇷';

  String get fullPhone {
    final digits = phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    return '$selectedDialCode$digits';
  }

  // State flags
  bool isLoading = false;
  bool isSocialLogin = false;
  bool shouldNavigateToDashboard = false;
  String? errorMessage;
  
  // Password validation state
  bool get hasMinLength => PasswordRules.hasMinLength(passwordController.text);
  bool get hasUppercase => PasswordRules.hasUppercase(passwordController.text);
  bool get hasNumber => PasswordRules.hasNumber(passwordController.text);
  bool get hasSymbol => PasswordRules.hasSymbol(passwordController.text);
  
  bool get isPasswordValid => hasMinLength && hasUppercase && hasNumber && hasSymbol;
  bool get passwordsMatch => passwordController.text == confirmPasswordController.text;

  // Progresso visual adaptado: usuários Google têm apenas 3 passos reais (telefone, saldo, sucesso)
  int get displayTotalSteps => isSocialLogin ? 3 : totalSteps;
  int get displayStep {
    if (!isSocialLogin) return currentStep;
    switch (currentStep) {
      case 3: return 1;
      case 6: return 2;
      case 7: return 3;
      default: return currentStep;
    }
  }

  // Checks if the current step can advance
  bool get canAdvance {
    if (currentStep == 1) return nameController.text.trim().isNotEmpty;
    if (currentStep == 2) {
      final email = emailController.text.trim();
      return email.isNotEmpty && RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(email);
    }
    if (currentStep == 3) {
      final digits = phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
      return digits.length >= 8;
    }
    if (currentStep == 4) return isPasswordValid || isSocialLogin;
    if (currentStep == 5) return (passwordsMatch && confirmPasswordController.text.isNotEmpty) || isSocialLogin;
    if (currentStep == 6) {
      final balance = balanceController.text.replaceAll(',', '.');
      final value = double.tryParse(balance);
      return value != null && value >= 0;
    }
    return true;
  }

  void nextStep() {
    if (currentStep < totalSteps) {
      if (currentStep == 3 && isSocialLogin) {
        // Skip password steps (4 and 5) if using Google
        currentStep = 6;
        pageController.animateToPage(5, duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
      } else {
        currentStep++;
        pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
      }
      
      if (currentStep == totalSteps) {
        register();
      } else {
        notifyListeners();
      }
    }
  }

  void previousStep() {
    if (currentStep > 1) {
      if (currentStep == 6 && isSocialLogin) {
        currentStep = 3;
        pageController.animateToPage(2, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      } else {
        currentStep--;
        pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      }
      notifyListeners();
    }
  }

  Future<void> signUpWithGoogle() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signInWithGoogle();
      final user = userCredential.user;

      if (user != null) {
        final isNewUser = userCredential.additionalUserInfo?.isNewUser ?? true;
        if (!isNewUser) {
          shouldNavigateToDashboard = true;
          return;
        }

        nameController.text = user.displayName ?? '';
        emailController.text = user.email ?? '';
        isSocialLogin = true;

        // Jump to Phone step (Step 3, which is index 2 in PageView)
        currentStep = 3;
        pageController.animateToPage(2, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final balance = balanceController.text.replaceAll(',', '.');
      final initialBalance = double.tryParse(balance) ?? 0.0;

      if (isSocialLogin) {
        // For Google users, we only need to update the Firestore document since the Auth user already exists
        await _authService.finalizeSocialSignup(
          name: nameController.text.trim(),
          phone: fullPhone,
          initialBalance: initialBalance,
        );
      } else {
        await _authService.registerWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
          name: nameController.text.trim(),
          phone: phoneController.text.trim().isNotEmpty ? fullPhone : null,
          initialBalance: initialBalance,
        );
      }
    } catch (e) {
      errorMessage = e.toString();
      previousStep(); // Volta para o passo anterior para o usuário corrigir o erro
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void onFieldChanged(String value) {
    notifyListeners();
  }

  void onPasswordChanged(String value) {
    notifyListeners();
  }
  
  @override
  void dispose() {
    pageController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    balanceController.dispose();
    super.dispose();
  }
}
