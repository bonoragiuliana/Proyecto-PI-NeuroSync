import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'login.dart';          // Pantalla de login
import 'registro_usuarios.dart'; // Pantalla de registro
import 'home_screen.dart'; //Pantalla Home
import 'chat_screen.dart';   // Pantalla de Chat
import 'diary_page.dart';    // Pantalla de Diario 
import 'results_page.dart'; //Pantalla de resultados

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Verificar si hay usuario logueado (email/password) O iniciar anónimo
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null || currentUser.isAnonymous) {
    // Si no hay usuario o es anónimo, podemos mantenerlo o forzar login
    // Por ahora mantenemos el comportamiento de login normal
  }
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      initialRoute: '/login', // Comienza Login
      routes: {
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/home': (_) => const HomeScreen(), // Home screen 
        '/chat': (_) => ChatScreen(
              webhookUrl: Uri.parse('http://localhost:5678/webhook/chat_agent'),
            ),
        '/diary': (_) => const DiarioScreen(),
        '/results': (_) => const ResultadosScreen(),
      },
    );
  }
}