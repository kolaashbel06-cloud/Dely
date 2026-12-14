import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env.dart';

class AuthService {
  static SupabaseClient get _c => Supabase.instance.client;

  static Session? get session => _c.auth.currentSession;
  static Stream<AuthState> get changes => _c.auth.onAuthStateChange;

  static Future<void> signIn(String email, String password) async {
    await _c.auth.signInWithPassword(email: email, password: password);
  }

  /// Retourne true si l'utilisateur est directement connecté,
  /// false si une confirmation par email est nécessaire.
  static Future<bool> signUp(String email, String password) async {
    final res = await _c.auth.signUp(email: email, password: password, emailRedirectTo: Env.redirectUrl);
    return res.session != null;
  }

  static Future<void> resetPassword(String email) async {
    await _c.auth.resetPasswordForEmail(email, redirectTo: Env.redirectUrl);
  }

  static Future<void> signInWithGoogle() async {
    await _c.auth.signInWithOAuth(OAuthProvider.google, redirectTo: Env.redirectUrl);
  }

  static Future<void> signOut() async {
    await _c.auth.signOut();
  }

  /// Messages d'erreur en français, compréhensibles.
  static String friendlyError(Object e) {
    final m = (e is AuthException ? e.message : e.toString()).toLowerCase();
    if (m.contains('invalid login credentials')) return 'Email ou mot de passe incorrect.';
    if (m.contains('already registered') || m.contains('already been registered')) {
      return 'Un compte existe déjà avec cet email.';
    }
    if (m.contains('email not confirmed')) return 'Confirme ton email avant de te connecter.';
    if (m.contains('rate limit') || m.contains('too many')) return 'Trop de tentatives. Réessaie dans quelques minutes.';
    if (m.contains('password should be')) return 'Le mot de passe doit contenir au moins 6 caractères.';
    if (m.contains('socketexception') || m.contains('failed host lookup') || m.contains('clientexception')) {
      return 'Problème de connexion. Vérifie ton réseau.';
    }
    return 'Une erreur est survenue. Réessaie.';
  }
}
