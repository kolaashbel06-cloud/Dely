import 'package:supabase_flutter/supabase_flutter.dart';

class Profile {
  final String id;
  final String displayName;
  final String username;
  final String? avatarUrl;
  final String bio;

  const Profile({
    required this.id,
    required this.displayName,
    required this.username,
    this.avatarUrl,
    this.bio = '',
  });
}

class ProfileService {
  static SupabaseClient get _c => Supabase.instance.client;

  /// Charge mon profil. S'il n'existe pas encore, retourne un profil par défaut
  /// (il sera créé à la première modification).
  static Future<Profile> fetchMine() async {
    final user = _c.auth.currentUser;
    if (user == null) throw Exception('Non connecté');

    final data = await _c.from('profiles').select().eq('id', user.id).maybeSingle();
    final fallback = (user.email ?? 'utilisateur').split('@').first;

    if (data == null) {
      return Profile(id: user.id, displayName: fallback, username: fallback.toLowerCase());
    }
    return Profile(
      id: user.id,
      displayName: (data['display_name'] as String?) ?? fallback,
      username: (data['username'] as String?) ?? fallback.toLowerCase(),
      avatarUrl: data['avatar_url'] as String?,
      bio: (data['bio'] as String?) ?? '',
    );
  }

  static Future<void> save({required String displayName, required String username, required String bio}) async {
    final uid = _c.auth.currentUser?.id;
    if (uid == null) throw Exception('Non connecté');
    await _c.from('profiles').upsert({
      'id': uid,
      'display_name': displayName,
      'username': username,
      'bio': bio,
    });
  }
}
