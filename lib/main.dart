import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // TESTE 1: Firestore
    await FirebaseFirestore.instance.collection('usuarios').add({
      'nome': 'Teste Gemini CLI',
      'data_criacao': FieldValue.serverTimestamp(),
    });
    print('✅ Sucesso: Nome cadastrado no Firestore!');

    // TESTE 2: Firebase Authentication (Cadastro)
    try {
      final email = "teste_${DateTime.now().millisecondsSinceEpoch}@poupai.com";
      final password = "senha_segura_123";
      
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      print('✅ Sucesso: Usuário cadastrado no Auth! ID: ${userCredential.user?.uid}');
      print('📧 E-mail utilizado: $email');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        print('❌ Auth: A senha é muito fraca.');
      } else if (e.code == 'email-already-in-use') {
        print('❌ Auth: O e-mail já está em uso.');
      } else {
        print('❌ Erro no Auth: ${e.message}');
      }
    }

  } catch (e) {
    print('❌ Erro Geral: $e');
  }

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Poupaí - Teste Firebase')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_done, size: 80, color: Colors.green),
              SizedBox(height: 20),
              Text(
                'Testes enviados!\nVerifique o console do VS Code e as abas "Authentication" e "Firestore" no Firebase.',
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
