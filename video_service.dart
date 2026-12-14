import 'package:supabase_flutter/supabase_flutter.dart';

class VideoItem {
  final String id;
  final String videoUrl;
  final String caption;
  final String musicName;
  int likesCount;
  final String displayName;
  final String username;
  final String? avatarUrl;

  VideoItem({
    required this.id,
    required this.videoUrl,
    required this.caption,
    required this.musicName,
    required this.likesCount,
    required this.displayName,
    required this.username,
    required this.avatarUrl,
  });

  factory VideoItem.fromMap(Map<String, dynamic> m) {
    final p = (m['profiles'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    return VideoItem(
      id: m['id'] as String,
      videoUrl: m['video_url'] as String,
      caption: (m['caption'] as String?) ?? '',
      musicName: (m['music_name'] as String?) ?? 'Son original',
      likesCount: (m['likes_count'] as num?)?.toInt() ?? 0,
      displayName: (p['display_name'] as String?) ?? '',
      username: (p['username'] as String?) ?? 'utilisateur',
      avatarUrl: p['avatar_url'] as String?,
    );
  }
}

class VideoService {
  static SupabaseClient get _c => Supabase.instance.client;
  static const pageSize = 8;

  static Future<List<VideoItem>> fetchFeed(int page) async {
    final from = page * pageSize;
    final data = await _c
        .from('videos')
        .select('id, video_url, caption, music_name, likes_count, profiles(display_name, username, avatar_url)')
        .order('created_at', ascending: false)
        .range(from, from + pageSize - 1);
    return (data as List).map((e) => VideoItem.fromMap(Map<String, dynamic>.from(e as Map))).toList();
  }

  static Future<Set<String>> fetchLikedIds() async {
    final uid = _c.auth.currentUser?.id;
    if (uid == null) return <String>{};
    final data = await _c.from('likes').select('video_id').eq('user_id', uid);
    return (data as List).map((e) => (e as Map)['video_id'] as String).toSet();
  }

  static Future<void> setLike(String videoId, bool like) async {
    final uid = _c.auth.currentUser?.id;
    if (uid == null) throw Exception('not-authenticated');
    if (like) {
      await _c.from('likes').insert({'user_id': uid, 'video_id': videoId});
    } else {
      await _c.from('likes').delete().match({'user_id': uid, 'video_id': videoId});
    }
  }
}
