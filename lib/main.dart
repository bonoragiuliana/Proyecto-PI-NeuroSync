import 'package:flutter/material.dart';
import 'diary_page.dart';

void main() {
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: DiarioScreen()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      //home: DiarioScreen(),
    );
  }
}
