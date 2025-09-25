import 'package:flutter/material.dart';
import 'chat_screen.dart';
import 'diary_page.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Cambia por tu IP local o URL si es necesario
    final Uri chatWebhookUrl = Uri.parse(
      'http://localhost:5678/webhook/chat_agent',
    );
    final Uri diarioWebhookUrl = Uri.parse(
      'http://localhost:5678/webhook-test/analisis-diario',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('NeuroSync 🧠'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              '¿Cómo te sentís hoy?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(webhookUrl: chatWebhookUrl),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Hablar con el chatbot'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DiarioScreen()),
                );
              },
              icon: const Icon(Icons.edit_note),
              label: const Text('Escribir en el diario'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}