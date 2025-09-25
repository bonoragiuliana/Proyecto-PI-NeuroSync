import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class ChatScreen extends StatefulWidget {
  final Uri
  webhookUrl; // ej: Uri.parse('http://localhost:5678/webhook-test/chat_agent')
  final String? chatId; // opcional: para reabrir un chat

  const ChatScreen({super.key, required this.webhookUrl, this.chatId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _sending = false;

  String? _chatId;
  late final String _uid;

  @override
  void initState() {
    super.initState();
    _uid = FirebaseAuth.instance.currentUser!.uid;
    _ensureChatDoc();
  }

  Future<void> _ensureChatDoc() async {
    if (widget.chatId != null) {
      _chatId = widget.chatId;
      setState(() {});
      return;
    }
    final ref =
        FirebaseFirestore.instance
            .collection('users')
            .doc(_uid)
            .collection('chats')
            .doc(); // id auto

    await ref.set({
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'title': 'Chat',
      'lastMessage': '',
    });
    _chatId = ref.id;
    setState(() {});
  }

  CollectionReference<Map<String, dynamic>> _msgsCol() {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('chats')
        .doc(_chatId)
        .collection('messages');
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _chatId == null) return;

    setState(() => _sending = true);
    _controller.clear();

    final nowMsg = {
      'role': 'user',
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    };

    try {
      // 1) Guarda mensaje del usuario
      await _msgsCol().add(nowMsg);
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('chats')
          .doc(_chatId)
          .update({
            'updatedAt': FieldValue.serverTimestamp(),
            'lastMessage': text,
          });

      // 2) Llama al agente (n8n)
      final res = await http.post(
        widget.webhookUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'uid': _uid, 'chatId': _chatId, 'text': text}),
      );

      String reply = 'Lo siento, hubo un problema al responder.';
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        reply = (data['reply'] ?? reply).toString();
      }

      // 3) Guarda respuesta del agente
      await _msgsCol().add({
        'role': 'assistant',
        'text': reply,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // auto-scroll al final
      await Future.delayed(const Duration(milliseconds: 200));
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chatId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  _msgsCol()
                      .orderBy('createdAt', descending: false)
                      .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data!.docs;
                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final m = docs[i].data();
                    final role = (m['role'] ?? 'user') as String;
                    final isUser = role == 'user';
                    return Align(
                      alignment:
                          isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        constraints: const BoxConstraints(maxWidth: 320),
                        decoration: BoxDecoration(
                          color:
                              isUser ? Colors.blueGrey[900] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          (m['text'] ?? '') as String,
                          style: TextStyle(
                            color: isUser ? Colors.white : Colors.black87,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(height: 0),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Escribí tu mensaje…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _sending ? null : _send,
                    icon:
                        _sending
                            ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : const Icon(Icons.send),
                    label: Text(_sending ? 'Enviando…' : 'Enviar'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}