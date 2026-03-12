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
    
    // TESTE: Adiciona um nome na coleção "usuarios"
    await FirebaseFirestore.instance.collection('usuarios').add({
      'nome': 'Teste Gemini CLI',
      'data_criacao': FieldValue.serverTimestamp(),
    });
    
    print('✅ Sucesso: Nome cadastrado no Firestore!');
  } catch (e) {
    print('❌ Erro no Firestore: $e');
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Poupaí - Teste Firestore')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_done, size: 80, color: Colors.green),
              SizedBox(height: 20),
              Text(
                'Teste enviado!\nVerifique o console do VS Code e o console do Firebase (Firestore Database).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
