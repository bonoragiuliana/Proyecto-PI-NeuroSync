import 'package:flutter/material.dart';
//import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: DiarioScreen());
  }
}

class DiarioScreen extends StatefulWidget {
  @override
  _DiarioScreenState createState() => _DiarioScreenState();
}

class _DiarioScreenState extends State<DiarioScreen> {
  final TextEditingController _controller = TextEditingController();

  Future<void> _guardarEntrada() async {
    String texto = _controller.text;

    /*await FirebaseFirestore.instance.collection("diario").add({
      "texto": texto,
      "fecha": DateTime.now().toIso8601String(),
    });*/

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Entrada guardada en Firebase ✅")));

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Prueba Diario")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(labelText: "Escribe tu entrada"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _guardarEntrada,
              child: Text("Guardar en Firebase"),
            ),
          ],
        ),
      ),
    );
  }
}
