import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import 'app_shell.dart';
import 'auth_view.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  final Set<String> _profilesBeingCreated = {};
  Object? _profileError;
  bool _guest = false;
  late final _session = _authService.authStateChanges;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _session,
      builder: (context, authSnapshot) {
        if (authSnapshot.hasError) {
          return _StartupError(message: 'No se pudo consultar la sesión.');
        }
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        final firebaseUser = authSnapshot.data;
        if (firebaseUser == null) {
          if (_guest) {
            return AppShell(
              user: const AppUser(
                uid: '',
                name: 'viajero',
                email: '',
                role: AppRole.tourist,
              ),
              authService: _authService,
              onLogin: () => setState(() => _guest = false),
            );
          }
          return AuthView(
            authService: _authService,
            onGuest: () => setState(() => _guest = true),
          );
        }

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          key: ValueKey(firebaseUser.uid),
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(firebaseUser.uid)
              .snapshots(),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.hasError) {
              return _StartupError(
                message: 'No se pudo cargar tu perfil. Revisa las reglas de Firestore e inténtalo otra vez.',
                onRetry: () => setState(() => _profileError = null),
              );
            }
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }
            final profile = profileSnapshot.data;
            if (profile == null || !profile.exists) {
              if (_profileError == null &&
                  _profilesBeingCreated.add(firebaseUser.uid)) {
                _authService
                    .ensureTouristProfile(firebaseUser)
                    .then((_) {
                      _profilesBeingCreated.remove(firebaseUser.uid);
                    })
                    .catchError((Object error) {
                      _profilesBeingCreated.remove(firebaseUser.uid);
                      if (mounted) setState(() => _profileError = error);
                    });
              }
              if (_profileError != null) {
                return _StartupError(
                  message: 'No se pudo crear tu perfil. Verifica las reglas de `users/{uid}`.',
                  onRetry: () {
                    setState(() => _profileError = null);
                    _profilesBeingCreated.remove(firebaseUser.uid);
                  },
                );
              }
              return const _LoadingScreen();
            }

            final user = AppUser.fromMap(firebaseUser.uid, profile.data()!);
            return AppShell(
              key: ValueKey(user.uid),
              user: user,
              authService: _authService,
            );
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: CircularProgressIndicator(color: punoBlue)),
  );
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, color: punoBlue, size: 44),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
            ],
          ],
        ),
      ),
    ),
  );
}
