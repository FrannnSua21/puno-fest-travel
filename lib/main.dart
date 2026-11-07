
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// Clase principal de la aplicación
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi aplicación',
      home: const MyHomePage(),
    );
  }
}

// Pantalla principal
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

// Contenido de la pantalla
class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi primera aplicación'),
        backgroundColor: Colors.blue,
      ),

      body: const Center(
        child: Text(
          '¡Hola, mundo!',
          style: TextStyle(
            fontSize: 30,
          ),
        ),
      ),
    );
  }
}
