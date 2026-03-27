import 'package:flutter/material.dart';
import '../../main.dart'; // Importamos o themeController global

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final isDark = themeController.isDarkMode;
        
        return IconButton(
          onPressed: () => themeController.toggleTheme(),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return RotationTransition(
                turns: animation,
                child: ScaleTransition(scale: animation, child: child),
              );
            },
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(isDark),
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          tooltip: isDark ? 'Ativar Modo Claro' : 'Ativar Modo Escuro',
        );
      },
    );
  }
}
