import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'results_page.dart';
import 'home_screen.dart';

/// Llama al webhook de n8n y devuelve el campo "reply"
Future<String> getAgentReply({
  required String text,
  required Uri webhookUrl,
}) async {
  final res = await http.post(
    webhookUrl,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'texto': text}), // 👈 ojo, acá usamos "texto"
  );

  if (res.statusCode != 200) {
    throw Exception('Webhook error ${res.statusCode}: ${res.body}');
  }
  final data = jsonDecode(res.body) as Map<String, dynamic>;
  return (data['reply'] ?? '').toString();
}

class AgentReplyScreen extends StatefulWidget {
  final String originalText;
  final Uri webhookUrl;

  const AgentReplyScreen({
    super.key,
    required this.originalText,
    required this.webhookUrl,
  });

  @override
  State<AgentReplyScreen> createState() => _AgentReplyScreenState();
}

class _AgentReplyScreenState extends State<AgentReplyScreen> {
  late Future<String> _replyFuture;

  @override
  void initState() {
    super.initState();
    _replyFuture = getAgentReply(
      text: widget.originalText,
      webhookUrl: widget.webhookUrl,
    );
  }

  void _irAResultados() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ResultadosScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Respuesta del agente'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (Route<dynamic> route) => false,
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<String>(
          future: _replyFuture,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(
                child: Text(
                  'Error: ${snap.error}',
                  textAlign: TextAlign.center,
                ),
              );
            }
            final reply = snap.data ?? '';
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tu entrada:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(widget.originalText),
                  const SizedBox(height: 16),
                  const Divider(),
                  const Text(
                    'Mensaje motivador:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(reply.isEmpty ? 'Sin respuesta' : reply),
                  const SizedBox(height: 32),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _irAResultados,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text("Ver resumen en Resultados"),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
