import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/auth_service.dart';
import 'auth_screen.dart';
import 'shell.dart';

/// Choisit l'écran à afficher : connexion ou application.
class LoginGateScreen extends StatelessWidget {
  const LoginGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: AuthService.changes,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? AuthService.session;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: session == null ? const AuthScreen(key: ValueKey('auth')) : const Shell(key: ValueKey('shell')),
        );
      },
    );
  }
}
