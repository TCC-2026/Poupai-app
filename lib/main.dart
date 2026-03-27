import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_options.dart';
import 'features/auth/pages/login_page.dart';
import 'features/auth/pages/signup_page.dart';
import 'features/auth/pages/pagina_inicial.dart';
import 'features/dashboard/pages/dashboard_page.dart';
import 'core/constants/app_colors.dart';
import 'core/services/theme_controller.dart';

// Criamos o controlador global para ser acessado por toda a árvore
final themeController = ThemeController();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Inicialização obrigatória para google_sign_in v7.0.0+
    await GoogleSignIn.instance.initialize(
      serverClientId: '241209826107-l46jbss9n3kdv2s742hs6sq3a4bto8bp.apps.googleusercontent.com',
    );
  } catch (e) {
    print('❌ Erro Geral: $e');
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Poupaí',
          theme: AppColors.getTheme(false),
          darkTheme: AppColors.getTheme(true),
          themeMode: themeController.themeMode,
          initialRoute: '/',
          routes: {
            '/': (context) => const PaginaInicial(),
            '/login': (context) => const LoginPage(),
            '/signup': (context) => const SignupPage(),
            '/dashboard': (context) => const DashboardPage(),
          },
        );
      },
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Poupaí - Teste Firebase')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_done, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              'Testes enviados!\nVerifique o console.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Ir para Login',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
