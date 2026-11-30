import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_options.dart';
import 'core/constants/app_colors.dart';
import 'core/services/home_widget_service.dart';
import 'core/services/theme_controller.dart';
import 'core/services/push_notification_service.dart';
import 'core/navigation/app_routes.dart';
import 'core/constants/app_config.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa a formatação de datas para o Português (Brasil)
  await initializeDateFormatting('pt_BR', null);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await PushNotificationService.instance.initialize();
    
    // Inicializa o GoogleSignIn para a versão 7.2.0+
    await GoogleSignIn.instance.initialize(
      serverClientId: '241209826107-l46jbss9n3kdv2s742hs6sq3a4bto8bp.apps.googleusercontent.com',
    );
  } catch (e) {
    debugPrint('Erro na inicialização: $e');
  }

  // Configura o número do WhatsApp no widget Android (sandbox Twilio — trocar em AppConfig)
  await HomeWidgetService.setWhatsappPhone(AppConfig.whatsappAgentPhone);

  final isLoggedIn = FirebaseAuth.instance.currentUser != null;
  runApp(MainApp(initialRoute: isLoggedIn ? AppRoutes.dashboard : AppRoutes.initial));
}

class MainApp extends StatelessWidget {
  final String initialRoute;

  const MainApp({super.key, required this.initialRoute});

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
          initialRoute: initialRoute,
          routes: AppRoutes.routes,
        );
      },
    );
  }
}
