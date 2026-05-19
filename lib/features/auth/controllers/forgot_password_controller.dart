import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';

class ForgotPasswordController extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  final TextEditingController emailController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  bool _emailSent = false;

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
      _errorMessage = e is String ? e : 'Ocorreu um erro. Verifique sua conexão e tente novamente.';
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
    super.dispose();
  }
}
