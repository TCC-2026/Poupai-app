import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  // Inicializamos com Dark Mode por padrão, mantendo a consistência atual do app
  bool _isDarkMode = true;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
}
