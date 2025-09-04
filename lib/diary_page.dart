import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DiarioScreen extends StatefulWidget {
  const DiarioScreen({super.key});
  @override
  State<DiarioScreen> createState() => _DiarioScreenState();
}

class _DiarioScreenState extends State<DiarioScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _saving = false;

  Future<void> _guardarEntrada() async {
    final texto = _controller.text.trim();
    if (texto.isEmpty) return;

    setState(() => _saving = true);

    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('journal')
        .add({
          'text': texto,
          'createdAt': FieldValue.serverTimestamp(),
          'processed': false,
        });

    setState(() => _saving = false);
    _controller.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrada guardada en Firestore ✅')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prueba Diario')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Escribe tu entrada',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _guardarEntrada,
              child: Text(_saving ? 'Guardando…' : 'Guardar en Firebase'),
            ),
          ],
        ),
      ),
    );
  }
}
