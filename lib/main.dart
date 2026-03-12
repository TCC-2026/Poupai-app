import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Teste de conexão simples: tenta ler uma coleção (mesmo que vazia)
    await FirebaseFirestore.instance.collection('connection_test').get();
    print('✅ Sucesso: Banco de dados conectado!');
  } catch (e) {
    print('❌ Erro de conexão: $e');
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Poupaí - Verifique o console para o status do banco'),
        ),
      ),
    );
  }
}
