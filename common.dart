import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/* ------------------------------ Utilitaires ------------------------------ */

/// 1200 -> 1,2K · 1500000 -> 1,5M
String formatCount(int n) {
  String fmt(double v, String suffix) {
    final t = v.toStringAsFixed(1);
    return '${t.endsWith('.0') ? t.substring(0, t.length - 2) : t.replaceAll('.', ',')}$suffix';
  }

  if (n >= 1000000) return fmt(n / 1000000, 'M');
  if (n >= 1000) return fmt(n / 1000, 'K');
  return '$n';
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        margin: const EdgeInsets.fromLTRB(40, 0, 40, 80),
      ),
    );
}

/* -------------------------------- Widgets -------------------------------- */

/// Logo texte : carré arrondi + nom. Remplaçable plus tard par assets/logo.png.
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(size * 0.32),
          ),
          child: Text(
            'D',
            style: TextStyle(color: Colors.white, fontSize: size * 0.58, fontWeight: FontWeight.w900),
          ),
        ),
        SizedBox(width: size * 0.28),
        Text(
          'Dely',
          style: TextStyle(fontSize: size * 0.72, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
      ],
    );
  }
}

class Avatar extends StatelessWidget {
  final String? url;
  final double radius;
  const Avatar({super.key, this.url, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final has = url != null && url!.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: context.surfaceAlt,
      foregroundImage: has ? NetworkImage(url!) : null,
      child: Icon(Icons.person_rounded, size: radius, color: context.muted),
    );
  }
}

class ComingSoon extends StatelessWidget {
  final String title;
  final IconData icon;
  const ComingSoon({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(color: context.surfaceAlt, shape: BoxShape.circle),
            child: Icon(icon, size: 34, color: context.muted),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Bientôt disponible', style: TextStyle(color: context.muted)),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  const PrimaryButton({super.key, required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? () {} : onPressed,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
            )
          : Text(label),
    );
  }
}

/// Bandeau de message (erreur) affiché dans un formulaire.
class Notice extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;
  const Notice({super.key, required this.text, this.color = AppColors.danger, this.icon = Icons.error_rounded});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: color, fontSize: 13.5, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/* --------------------------- Popups personnalisées --------------------------- */

enum DialogKind { info, success, warning, error, danger }

enum DialogStyle { primary, cancel, destructive }

class DialogAction {
  final String text;
  final DialogStyle style;
  final Object? value;
  const DialogAction(this.text, {this.style = DialogStyle.primary, this.value});
}

class DelyDialog {
  static Color _color(DialogKind k) {
    switch (k) {
      case DialogKind.info:
        return AppColors.accent;
      case DialogKind.success:
        return AppColors.success;
      case DialogKind.warning:
        return AppColors.warning;
      case DialogKind.error:
      case DialogKind.danger:
        return AppColors.danger;
    }
  }

  static IconData _icon(DialogKind k) {
    switch (k) {
      case DialogKind.info:
        return Icons.info_rounded;
      case DialogKind.success:
        return Icons.check_circle_rounded;
      case DialogKind.warning:
        return Icons.warning_rounded;
      case DialogKind.error:
      case DialogKind.danger:
        return Icons.error_rounded;
    }
  }

  /// Affiche la popup. Retourne la `value` du bouton touché (ou null si fermée).
  static Future<Object?> show(
    BuildContext context, {
    DialogKind kind = DialogKind.info,
    IconData? icon,
    required String title,
    String? message,
    List<DialogAction>? actions,
    bool dismissible = true,
  }) {
    final list = actions ?? const [DialogAction('OK')];
    return showGeneralDialog<Object?>(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: 'Fermer',
      barrierColor: Colors.black.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6 * anim.value, sigmaY: 6 * anim.value),
          child: FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1).animate(curved),
              child: _DialogCard(
                color: _color(kind),
                icon: icon ?? _icon(kind),
                title: title,
                message: message,
                actions: list,
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> alert(
    BuildContext context, {
    DialogKind kind = DialogKind.info,
    IconData? icon,
    required String title,
    String? message,
  }) async {
    await show(context, kind: kind, icon: icon, title: title, message: message);
  }

  static Future<bool> confirm(
    BuildContext context, {
    IconData? icon,
    required String title,
    String? message,
    String confirmText = 'Confirmer',
    String cancelText = 'Annuler',
    bool destructive = false,
  }) async {
    final result = await show(
      context,
      kind: destructive ? DialogKind.danger : DialogKind.info,
      icon: icon,
      title: title,
      message: message,
      actions: [
        DialogAction(cancelText, style: DialogStyle.cancel, value: false),
        DialogAction(confirmText, style: destructive ? DialogStyle.destructive : DialogStyle.primary, value: true),
      ],
    );
    return result == true;
  }
}

class _DialogCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String? message;
  final List<DialogAction> actions;

  const _DialogCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
  });

  Widget _button(BuildContext context, DialogAction a) {
    void tap() => Navigator.of(context).pop(a.value);
    const shape = StadiumBorder();
    const textStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
    final label = Text(a.text, maxLines: 1, overflow: TextOverflow.ellipsis);

    switch (a.style) {
      case DialogStyle.cancel:
        return SizedBox(
          height: 52,
          child: OutlinedButton(
            onPressed: tap,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: shape,
              textStyle: textStyle,
              side: BorderSide(color: context.line),
              foregroundColor: context.cs.onSurface,
            ),
            child: label,
          ),
        );
      case DialogStyle.destructive:
        return SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: tap,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: shape,
              textStyle: textStyle,
              backgroundColor: AppColors.danger,
            ),
            child: label,
          ),
        );
      case DialogStyle.primary:
        return SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: tap,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: shape, textStyle: textStyle),
            child: label,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final inRow = actions.length == 2;
    final ordered = inRow
        ? ([...actions]..sort((a, b) => (b.style == DialogStyle.cancel ? 1 : 0) - (a.style == DialogStyle.cancel ? 1 : 0)))
        : actions;

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: context.isDark ? const Color(0xFF1A1A1F) : Colors.white,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: context.line),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 40, offset: const Offset(0, 16))],
              ),
              child: Stack(
                children: [
                  // Lueur colorée en haut de la carte
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 130,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color.withValues(alpha: 0.20), color.withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withValues(alpha: 0.14),
                            border: Border.all(color: color.withValues(alpha: 0.35)),
                          ),
                          child: Icon(icon, size: 36, color: color),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                        ),
                        if (message != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            message!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, height: 1.45, color: context.muted),
                          ),
                        ],
                        const SizedBox(height: 26),
                        if (inRow)
                          Row(
                            children: [
                              Expanded(child: _button(context, ordered[0])),
                              const SizedBox(width: 10),
                              Expanded(child: _button(context, ordered[1])),
                            ],
                          )
                        else
                          Column(
                            children: [
                              for (var i = 0; i < ordered.length; i++) ...[
                                if (i > 0) const SizedBox(height: 10),
                                SizedBox(width: double.infinity, child: _button(context, ordered[i])),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
