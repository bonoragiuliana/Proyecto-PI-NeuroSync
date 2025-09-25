import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart'; // Importamos Home

class ResultadosScreen extends StatelessWidget {
  const ResultadosScreen({super.key});

  Future<String> _generarResumen() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('journal')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .get();

    if (snapshot.docs.isEmpty) {
      return "Todavía no escribiste en tu diario. ¡Animate a empezar hoy! 🌱";
    }

    final textos = snapshot.docs.map((doc) => doc['text'] as String).toList();
    final ultimoTexto = textos.first.toLowerCase();

    if (ultimoTexto.contains("ansioso") || ultimoTexto.contains("estres")) {
      return "Notamos que estuviste con ansiedad o estrés. Respirá profundo, tomate un descanso y recordá que estás haciendo lo mejor posible. 🌸";
    } else if (ultimoTexto.contains("triste") || ultimoTexto.contains("mal")) {
      return "Vimos que te sentiste triste últimamente. No estás solo, hablá con alguien de confianza y cuidate mucho 💙";
    } else if (ultimoTexto.contains("bien") || ultimoTexto.contains("feliz")) {
      return "¡Qué bueno que hoy te sentiste bien! Seguí así, nos alegra mucho verte progresar 🌞";
    } else {
      return "Gracias por compartir tus pensamientos. Lo importante es que sigas expresándote, cada palabra cuenta 💫";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Resultados de tu diario"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // 🔹 Al tocar la flecha, vuelve al Home
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: FutureBuilder<String>(
        future: _generarResumen(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                snapshot.data ?? "No hay datos",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
      ),
    );
  }
}
