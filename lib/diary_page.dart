import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'agentReply_page.dart';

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

    // 1) Guardar la entrada en Firestore (igual que antes)
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('journal')
          .add({
            'text': texto,
            'createdAt': FieldValue.serverTimestamp(),
            // Podés ir dejando estos campos para el paso 2 (cuando guardemos la respuesta)
            'aiReply': null,
            'replyCreatedAt': null,
          });

      // 2) Navegar a la pantalla que pide y muestra la respuesta (sin guardar aún la reply)
      final webhook = Uri.parse(
        'http://localhost:5678/webhook-test/analisis-diario',
      ); // <-- CAMBIAR
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => AgentReplyScreen(originalText: texto, webhookUrl: webhook),
        ),
      );

      // Limpio el campo al volver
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