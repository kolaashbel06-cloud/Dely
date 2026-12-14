import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/auth_service.dart';
import '../data/profile_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Profile? _profile;
  bool _loading = true;
  String? _error;
  int _tab = 0;

  // À brancher plus tard sur les vraies données.
  final int _videos = 0;
  final int _followers = 0;
  final int _following = 0;

  static const _tabs = [
    (Icons.grid_on_rounded, Icons.videocam_outlined, 'Aucune vidéo', 'Les vidéos que tu publies apparaîtront ici.'),
    (Icons.favorite_border_rounded, Icons.favorite_border_rounded, "Aucun j'aime", 'Les vidéos que tu aimes apparaîtront ici.'),
    (Icons.bookmark_border_rounded, Icons.bookmark_border_rounded, 'Rien de sauvegardé', 'Les vidéos que tu enregistres apparaîtront ici.'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await ProfileService.fetchMine();
      if (!mounted) return;
      setState(() {
        _profile = p;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    final ok = await DelyDialog.confirm(
      context,
      icon: Icons.logout_rounded,
      title: 'Se déconnecter',
      message: 'Veux-tu vraiment te déconnecter de Dely ?',
      confirmText: 'Se déconnecter',
      cancelText: 'Rester',
      destructive: true,
    );
    if (ok) await AuthService.signOut();
  }

  Future<void> _edit() async {
    final p = _profile;
    if (p == null) return;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: p)),
    );
    if (changed == true) _load();
  }

  Future<void> _share() async {
    final p = _profile;
    if (p == null) return;
    await Clipboard.setData(ClipboardData(text: 'Retrouve @${p.username} sur Dely'));
    if (mounted) showToast(context, 'Lien copié');
  }

  Widget _stat(int value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(formatCount(value), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 12.5, color: context.muted)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final p = _profile;
    if (p == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_rounded, size: 48, color: context.muted),
                const SizedBox(height: 14),
                const Text('Impossible de charger le profil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Text(_error!, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: context.muted)),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: 200,
                  child: FilledButton(
                    onPressed: () {
                      setState(() => _loading = true);
                      _load();
                    },
                    child: const Text('Réessayer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final tab = _tabs[_tab];

    return Scaffold(
      appBar: AppBar(
        title: Text('@${p.username}'),
        actions: [
          IconButton(tooltip: 'Se déconnecter', icon: const Icon(Icons.logout_rounded), onPressed: _logout),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.accent, width: 2)),
                child: Avatar(url: p.avatarUrl, radius: 50),
              ),
            ),
            const SizedBox(height: 14),
            Text(p.displayName,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('@${p.username}', textAlign: TextAlign.center, style: TextStyle(color: context.muted, fontSize: 14)),
            const SizedBox(height: 22),

            // Stats
            Row(
              children: [
                _stat(_following, 'Abonnements'),
                Container(width: 1, height: 24, color: context.line),
                _stat(_followers, 'Abonnés'),
                Container(width: 1, height: 24, color: context.line),
                _stat(_videos, 'Vidéos'),
              ],
            ),
            const SizedBox(height: 22),

            // Boutons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _edit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: context.surfaceAlt,
                        foregroundColor: context.cs.onSurface,
                      ),
                      child: const Text('Modifier le profil'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: IconButton.filled(
                      onPressed: _share,
                      tooltip: 'Partager le profil',
                      style: IconButton.styleFrom(backgroundColor: context.surfaceAlt, foregroundColor: context.cs.onSurface),
                      icon: const Icon(Icons.ios_share_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // Bio
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 18, 32, 0),
              child: p.bio.isNotEmpty
                  ? Text(p.bio, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, height: 1.45))
                  : GestureDetector(
                      onTap: _edit,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_rounded, size: 18, color: context.muted),
                          Text('Ajouter une bio', style: TextStyle(color: context.muted)),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 24),

            // Onglets
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: context.line, width: 0.5),
                  bottom: BorderSide(color: context.line, width: 0.5),
                ),
              ),
              child: Stack(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < _tabs.length; i++)
                        Expanded(
                          child: InkResponse(
                            onTap: () => setState(() => _tab = i),
                            child: SizedBox(
                              height: 48,
                              child: Icon(_tabs[i].$1, size: 24, color: _tab == i ? context.cs.onSurface : context.muted),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Positioned.fill(
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment(_tab - 1.0, 1),
                      child: FractionallySizedBox(
                        widthFactor: 1 / 3,
                        child: Container(height: 2, color: context.cs.onSurface),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // État vide
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 56, 40, 0),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: context.surfaceAlt, shape: BoxShape.circle),
                    child: Icon(tab.$2, size: 32, color: context.muted),
                  ),
                  const SizedBox(height: 16),
                  Text(tab.$3, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(tab.$4,
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.4, color: context.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
