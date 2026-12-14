import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Coque principale : pages + barre de navigation du bas.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  void _onTab(int i) {
    if (i == 2) {
      DelyDialog.alert(
        context,
        icon: Icons.videocam_outlined,
        title: 'Créer une vidéo',
        message: 'La création de vidéos arrive très bientôt.',
      );
      return;
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(active: _index == 0),
          const ComingSoon(title: 'Découvrir', icon: Icons.search_rounded),
          const SizedBox.shrink(),
          const ComingSoon(title: 'Boîte de réception', icon: Icons.chat_bubble_outline_rounded),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _NavBar(index: _index, onVideo: _index == 0, onTap: _onTab),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final bool onVideo;
  final ValueChanged<int> onTap;
  const _NavBar({required this.index, required this.onVideo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Sur le fil vidéo, la barre est noire (comme TikTok) quel que soit le thème.
    final bg = onVideo ? Colors.black : Theme.of(context).scaffoldBackgroundColor;
    final active = onVideo ? Colors.white : context.cs.onSurface;
    final inactive = onVideo ? Colors.white54 : context.muted;

    Widget item(int i, IconData on, IconData off, String label) {
      final selected = index == i;
      return Expanded(
        child: Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(i),
            child: Center(child: Icon(selected ? on : off, size: 28, color: selected ? active : inactive)),
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: onVideo ? Colors.white12 : context.line, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              item(0, Icons.home_rounded, Icons.home_outlined, 'Accueil'),
              item(1, Icons.search_rounded, Icons.search_rounded, 'Découvrir'),
              Expanded(
                child: Semantics(
                  button: true,
                  label: 'Créer',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(2),
                    child: Center(
                      child: Container(
                        width: 50,
                        height: 34,
                        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                ),
              ),
              item(3, Icons.chat_bubble_rounded, Icons.chat_bubble_outline_rounded, 'Boîte'),
              item(4, Icons.person_rounded, Icons.person_outline_rounded, 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}
