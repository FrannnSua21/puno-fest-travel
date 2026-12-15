import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'theme/app_colors.dart';
import 'views/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PunoFestApp());
}

class PunoFestApp extends StatelessWidget {
  const PunoFestApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PUNO FEST',
      debugShowCheckedModeBanner: false,
      theme: punoTheme(),
      builder: (context, child) => ColoredBox(
        color: punoBackground,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: child,
          ),
        ),
      ),
      home: home ?? const AuthGate(),
    );
  }
}
