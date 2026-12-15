import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/lake_scene.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key, this.onGuest, required this.authService});

  final AuthService authService;
  final VoidCallback? onGuest;

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _isRegistering = false;
  bool _isBusy = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      if (_isRegistering) {
        await widget.authService.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          phone: _phone.text,
        );
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Revisa tu correo'),
            content: Text(
              'Enviamos un enlace de verificación a ${_email.text.trim()}. '
              'La cuenta empieza como turista. Puedes continuar y verificar el correo después.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
      } else {
        await widget.authService.signIn(
          email: _email.text,
          password: _password.text,
        );
      }
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    if (message.contains('email-already-in-use')) {
      return 'Ese correo ya tiene una cuenta. Inicia sesión.';
    }
    if (message.contains('invalid-credential') ||
        message.contains('wrong-password') ||
        message.contains('user-not-found')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (message.contains('weak-password')) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    if (message.contains('invalid-email')) return 'El correo no es válido.';
    return 'No se pudo completar la operación. Verifica tu conexión e inténtalo de nuevo.';
  }

  @override
  Widget build(BuildContext context) {
    final form = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Wordmark(),
          const SizedBox(height: 22),
          Text(
            _isRegistering ? 'Crea tu cuenta' : 'Bienvenido a Puno',
            style: editorial,
          ),
          const SizedBox(height: 7),
          Text(
            _isRegistering
                ? 'Después de registrarte, puedes solicitar el rol de organizador desde tu perfil.'
                : 'Inicia sesión para guardar tus fiestas favoritas.',
            style: const TextStyle(color: punoMuted, fontSize: 14),
          ),
          const SizedBox(height: 22),
          if (_isRegistering) ...[
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Escribe tu nombre.'
                  : null,
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) {
              final email = value?.trim() ?? '';
              return email.contains('@') && email.contains('.')
                  ? null
                  : 'Escribe un correo válido.';
            },
          ),
          if (_isRegistering) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono (opcional)',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            obscureText: _obscurePassword,
            autofillHints: [
              _isRegistering
                  ? AutofillHints.newPassword
                  : AutofillHints.password,
            ],
            decoration: InputDecoration(
              labelText: 'Contraseña',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '').length < 6) {
                return 'Usa al menos 6 caracteres.';
              }
              return null;
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: const TextStyle(color: Colors.redAccent)),
          ],
          if (!_isRegistering)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isBusy ? null : _resetPassword,
                child: const Text('Olvidé mi contraseña'),
              ),
            ),
          SizedBox(height: _isRegistering ? 20 : 4),
          FilledButton(
            onPressed: _isBusy ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: punoBlue,
            ),
            child: _isBusy
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(_isRegistering ? 'Crear cuenta' : 'Iniciar sesión'),
          ),
          const SizedBox(height: 10),
          if (widget.onGuest != null && !_isRegistering)
            OutlinedButton.icon(
              icon: const Icon(Icons.explore_outlined, size: 19),
              onPressed: _isBusy ? null : widget.onGuest,
              label: const Text('Explorar sin cuenta'),
            ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isBusy
                ? null
                : () => setState(() {
                    _isRegistering = !_isRegistering;
                    _error = null;
                  }),
            child: Text(
              _isRegistering
                  ? 'Ya tengo cuenta · Iniciar sesión'
                  : '¿Primera visita? Crea tu cuenta',
            ),
          ),
        ],
      ),
    );
    final wide = MediaQuery.sizeOf(context).width >= 790;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(wide ? 24 : 14),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: wide ? 970 : 480),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: punoEdge),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x09092A2A),
                      blurRadius: 32,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: wide
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Expanded(
                                flex: 10,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    LakeScene(),
                                    Positioned(
                                      bottom: 26,
                                      left: 24,
                                      child: Text(
                                        'LAGO TITICACA    /    PERÚ',
                                        style: TextStyle(
                                          color: Colors.white,
                                          letterSpacing: 2,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 11,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                    vertical: 34,
                                  ),
                                  child: form,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: _isRegistering ? 88 : 145,
                              child: const LakeScene(),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                20,
                                22,
                                12,
                              ),
                              child: form,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(
        () => _error = 'Escribe tu correo para restablecer la contraseña.',
      );
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await widget.authService.sendPasswordResetEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Si la cuenta existe, recibirás un correo.'),
        ),
      );
    } on Exception catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo enviar el correo. Inténtalo más tarde.',
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
