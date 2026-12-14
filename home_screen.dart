import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../data/video_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Fil vidéo vertical (style TikTok).
class HomeScreen extends StatefulWidget {
  /// false quand l'onglet n'est pas affiché : les vidéos se mettent en pause.
  final bool active;
  const HomeScreen({super.key, required this.active});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pages = PageController();
  final List<VideoItem> _videos = [];
  final Set<String> _pending = {};
  Set<String> _liked = {};

  bool _loading = true;
  bool _error = false;
  String? _errorMsg;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 0;
  int _current = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      // Les likes sont secondaires : une erreur ici ne bloque pas le fil.
      final likedFuture = VideoService.fetchLikedIds().catchError((_) => <String>{});
      final vids = await VideoService.fetchFeed(0);
      final liked = await likedFuture;
      if (!mounted) return;
      setState(() {
        _videos
          ..clear()
          ..addAll(vids);
        _liked = liked;
        _page = 1;
        _hasMore = vids.length == VideoService.pageSize;
        _current = 0;
        _error = false;
        _loading = false;
      });
      if (_pages.hasClients) _pages.jumpToPage(0);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _videos.isEmpty;
        _errorMsg = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    _loadingMore = true;
    try {
      final more = await VideoService.fetchFeed(_page);
      if (!mounted) return;
      final known = _videos.map((v) => v.id).toSet();
      setState(() {
        _videos.addAll(more.where((v) => !known.contains(v.id)));
        _page++;
        _hasMore = more.length == VideoService.pageSize;
      });
    } catch (_) {
      // On réessaiera au prochain défilement.
    } finally {
      _loadingMore = false;
    }
  }

  void _applyLike(VideoItem v, bool like) {
    if (like) {
      _liked.add(v.id);
      v.likesCount++;
    } else {
      _liked.remove(v.id);
      v.likesCount = math.max(0, v.likesCount - 1);
    }
  }

  Future<void> _toggleLike(VideoItem v, {bool onlyLike = false}) async {
    if (_pending.contains(v.id)) return;
    final wasLiked = _liked.contains(v.id);
    if (onlyLike && wasLiked) return;

    _pending.add(v.id);
    setState(() => _applyLike(v, !wasLiked)); // mise à jour immédiate
    try {
      await VideoService.setLike(v.id, !wasLiked);
    } catch (_) {
      if (mounted) setState(() => _applyLike(v, wasLiked)); // on annule si le serveur refuse
    } finally {
      _pending.remove(v.id);
    }
  }

  Widget _stateView(IconData icon, String title, String button, {String? detail}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.white38),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15)),
            if (detail != null) ...[
              const SizedBox(height: 6),
              Text(detail, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              child: FilledButton(
                onPressed: () {
                  setState(() => _loading = true);
                  _refresh();
                },
                child: Text(button),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator(color: Colors.white));
    } else if (_error) {
      body = _stateView(Icons.cloud_off_rounded, 'Impossible de charger le fil', 'Réessayer', detail: _errorMsg);
    } else if (_videos.isEmpty) {
      body = _stateView(Icons.videocam_off_outlined, 'Aucune vidéo pour le moment', 'Actualiser');
    } else {
      body = Stack(
        children: [
          RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.accent,
            child: PageView.builder(
              controller: _pages,
              scrollDirection: Axis.vertical,
              itemCount: _videos.length,
              onPageChanged: (i) {
                setState(() => _current = i);
                if (i >= _videos.length - 3) _loadMore();
              },
              itemBuilder: (context, i) {
                final v = _videos[i];
                return VideoPage(
                  key: ValueKey(v.id),
                  item: v,
                  isActive: widget.active && i == _current,
                  liked: _liked.contains(v.id),
                  onToggleLike: () => _toggleLike(v),
                  onDoubleLike: () => _toggleLike(v, onlyLike: true),
                );
              },
            ),
          ),
          // Titre flottant
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(top: 12),
                child: IgnorePointer(
                  child: Column(
                    children: [
                      Text('Pour toi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                          )),
                      SizedBox(height: 5),
                      SizedBox(
                        width: 28,
                        height: 3,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(2))),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(color: Colors.black, child: body),
    );
  }
}

/* ------------------------------- Une vidéo ------------------------------- */

const _shadow = [Shadow(color: Colors.black87, blurRadius: 6)];

class VideoPage extends StatefulWidget {
  final VideoItem item;
  final bool isActive;
  final bool liked;
  final VoidCallback onToggleLike;
  final VoidCallback onDoubleLike;

  const VideoPage({
    super.key,
    required this.item,
    required this.isActive,
    required this.liked,
    required this.onToggleLike,
    required this.onDoubleLike,
  });

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> with TickerProviderStateMixin {
  late final VideoPlayerController _vc;
  late final AnimationController _disc = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  late final AnimationController _heart = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  bool _paused = false;
  bool _captionOpen = false;
  bool _failed = false;
  Offset _heartPos = Offset.zero;

  @override
  void initState() {
    super.initState();
    _vc = VideoPlayerController.networkUrl(Uri.parse(widget.item.videoUrl));
    _vc.setLooping(true);
    _vc.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _syncPlayback();
    }).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void didUpdateWidget(covariant VideoPage old) {
    super.didUpdateWidget(old);
    if (old.isActive != widget.isActive) {
      if (widget.isActive) _paused = false;
      _syncPlayback();
    }
  }

  @override
  void dispose() {
    _vc.dispose();
    _disc.dispose();
    _heart.dispose();
    super.dispose();
  }

  void _syncPlayback() {
    if (!_vc.value.isInitialized) return;
    if (widget.isActive && !_paused) {
      _vc.play();
      if (!_disc.isAnimating) _disc.repeat();
    } else {
      _vc.pause();
      _disc.stop();
      if (!widget.isActive) _vc.seekTo(Duration.zero);
    }
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    _syncPlayback();
  }

  void _onDoubleTap() {
    _heart.forward(from: 0);
    widget.onDoubleLike();
  }

  Widget _video() {
    if (_failed) {
      return const Center(child: Icon(Icons.error_outline_rounded, color: Colors.white38, size: 48));
    }
    if (!_vc.value.isInitialized) return const SizedBox.expand();
    final s = _vc.value.size;
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(width: s.width, height: s.height, child: VideoPlayer(_vc)),
      ),
    );
  }

  Widget _action({required Widget icon, required String label, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            icon,
            const SizedBox(height: 5),
            Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700, shadows: _shadow)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Vidéo + gestes
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _togglePause,
          onDoubleTapDown: (d) => _heartPos = d.localPosition,
          onDoubleTap: _onDoubleTap,
          child: _video(),
        ),

        // Dégradé du bas
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 340,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xE6000000)],
                ),
              ),
            ),
          ),
        ),

        // Chargement
        IgnorePointer(
          child: ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _vc,
            builder: (_, v, __) {
              final loading = widget.isActive && !_paused && !_failed && (!v.isInitialized || v.isBuffering);
              return loading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white70))
                  : const SizedBox.shrink();
            },
          ),
        ),

        // Icône lecture quand en pause
        if (widget.isActive && _paused)
          const IgnorePointer(
            child: Center(child: Icon(Icons.play_arrow_rounded, size: 88, color: Colors.white70)),
          ),

        // Cœur du double tap
        AnimatedBuilder(
          animation: _heart,
          builder: (_, __) {
            final t = _heart.value;
            if (t == 0 || t == 1) return const SizedBox.shrink();
            final scale = t < 0.3 ? 0.3 + (t / 0.3) * 0.7 : 1.0;
            final opacity = t < 0.6 ? 1.0 : (1 - (t - 0.6) / 0.4).clamp(0.0, 1.0);
            return Positioned(
              left: _heartPos.dx - 55,
              top: _heartPos.dy - 55,
              child: IgnorePointer(
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: const Icon(Icons.favorite_rounded, size: 110, color: AppColors.like),
                  ),
                ),
              ),
            );
          },
        ),

        // Actions (droite)
        Positioned(
          right: 12,
          bottom: 28,
          child: Column(
            children: [
              _action(
                label: formatCount(item.likesCount),
                onTap: widget.onToggleLike,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                  child: Icon(
                    widget.liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    key: ValueKey(widget.liked),
                    size: 40,
                    color: widget.liked ? AppColors.like : Colors.white,
                    shadows: _shadow,
                  ),
                ),
              ),
              _action(
                label: 'Commenter',
                icon: const Icon(Icons.chat_bubble_rounded, size: 34, color: Colors.white, shadows: _shadow),
                onTap: () => DelyDialog.alert(
                  context,
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Commentaires',
                  message: 'Les commentaires arrivent très bientôt.',
                ),
              ),
              _action(
                label: 'Partager',
                icon: const Icon(Icons.reply_rounded, size: 38, color: Colors.white, shadows: _shadow),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: 'Regarde la vidéo de @${item.username} sur Dely'));
                  if (context.mounted) showToast(context, 'Lien copié');
                },
              ),
              RotationTransition(
                turns: _disc,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF222222),
                    border: Border.all(color: const Color(0xFF111111), width: 7),
                  ),
                  child: ClipOval(
                    child: item.avatarUrl != null && item.avatarUrl!.isNotEmpty
                        ? Image.network(item.avatarUrl!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.music_note_rounded, size: 14, color: Colors.white54))
                        : const Icon(Icons.music_note_rounded, size: 14, color: Colors.white54),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Infos (bas gauche)
        Positioned(
          left: 16,
          right: 84,
          bottom: 28,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.displayName.isEmpty ? '@${item.username}' : item.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, shadows: _shadow)),
              if (item.displayName.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text('@${item.username}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600, shadows: _shadow)),
              ],
              if (item.caption.isNotEmpty) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => setState(() => _captionOpen = !_captionOpen),
                  child: Text(item.caption,
                      maxLines: _captionOpen ? null : 2,
                      overflow: _captionOpen ? TextOverflow.visible : TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4, shadows: _shadow)),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.music_note_rounded, size: 15, color: Colors.white),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(item.musicName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500, shadows: _shadow)),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Barre de progression
        if (_vc.value.isInitialized)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: VideoProgressIndicator(
                _vc,
                allowScrubbing: false,
                padding: EdgeInsets.zero,
                colors: const VideoProgressColors(
                  playedColor: Colors.white,
                  bufferedColor: Colors.white24,
                  backgroundColor: Colors.white12,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
