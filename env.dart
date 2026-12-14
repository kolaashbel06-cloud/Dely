/// Configuration de l'application.
/// Remplace les deux valeurs ci-dessous par celles de TON projet Supabase
/// (Supabase > Project Settings > API).
class Env {
  static const supabaseUrl = 'https://TON-PROJET.supabase.co';
  static const supabaseAnonKey = 'TA_CLE_ANON_PUBLIQUE';

  /// Doit être ajoutée dans Supabase > Authentication > URL Configuration > Redirect URLs.
  static const redirectUrl = 'dely://login-callback';
}
