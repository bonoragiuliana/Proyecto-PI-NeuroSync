import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'agentReply_page.dart';
import 'results_page.dart'; // 👈 Importamos la nueva página de resultados

class DiarioScreen extends StatefulWidget {
  const DiarioScreen({super.key});
  @override
  State<DiarioScreen> createState() => _DiarioScreenState();
}

class _DiarioScreenState extends State<DiarioScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _saving = false;

  Future<void> _guardarYVerRespuesta() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribí algo en tu diario 🙂')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      // Guardar entrada en Firestore
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('journal')
          .add({
            'text': texto,
            'createdAt': FieldValue.serverTimestamp(),
            'aiReply': null,
            'replyCreatedAt': null,
          });

      // Mostrar la respuesta del agente
      final webhook = Uri.parse(
        'http://localhost:5678/webhook/analisis_diario',
      );

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => AgentReplyScreen(originalText: texto, webhookUrl: webhook),
        ),
      );

      // ✅ Al volver de la respuesta del agente, abrimos directamente la página de resultados
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ResultadosScreen()),
      );

      // Limpio el campo
      _controller.clear();

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Entrada guardada ✅')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diario')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Escribí tu entrada',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _guardarYVerRespuesta,
                icon:
                    _saving
                        ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.send),
                label: Text(_saving ? 'Guardando…' : 'Guardar y ver respuesta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
