import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/profile_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  final Profile profile;
  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _LowerCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return newValue.copyWith(text: newValue.text.toLowerCase());
  }
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static final _usernameRegex = RegExp(r'^[a-z0-9_.]{3,24}$');

  late final TextEditingController _name = TextEditingController(text: widget.profile.displayName);
  late final TextEditingController _user = TextEditingController(text: widget.profile.username);
  late final TextEditingController _bio = TextEditingController(text: widget.profile.bio);

  bool _saving = false;
  String? _error;

  bool get _dirty =>
      _name.text.trim() != widget.profile.displayName ||
      _user.text != widget.profile.username ||
      _bio.text.trim() != widget.profile.bio;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _user, _bio]) {
      c.addListener(() {
        if (mounted) setState(() => _error = null);
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _user.dispose();
    _bio.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_name.text.trim().isEmpty) return 'Le nom ne peut pas être vide.';
    if (!_usernameRegex.hasMatch(_user.text)) {
      return "Le nom d'utilisateur doit faire 3 à 24 caractères : lettres, chiffres, _ et .";
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_dirty) return;
    FocusScope.of(context).unfocus();
    final problem = _validate();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ProfileService.save(displayName: _name.text.trim(), username: _user.text, bio: _bio.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on PostgrestException catch (e) {
      if (mounted) {
        setState(() => _error = e.code == '23505' ? "Ce nom d'utilisateur est déjà pris." : 'Impossible d\'enregistrer le profil.');
      }
    } catch (_) {
      if (mounted) setState(() => _error = "Impossible d'enregistrer le profil. Vérifie ta connexion.");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _onPopBlocked() async {
    final discard = await DelyDialog.confirm(
      context,
      icon: Icons.warning_amber_rounded,
      title: 'Abandonner les modifications ?',
      message: 'Tes changements ne seront pas enregistrés.',
      confirmText: 'Abandonner',
      cancelText: 'Continuer',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  Widget _field(String label, TextEditingController c,
      {String? hint, int? maxLength, int maxLines = 1, List<TextInputFormatter>? formatters, String? prefix}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(label, style: TextStyle(color: context.muted, fontWeight: FontWeight.w700, fontSize: 13)),
          ),
          TextField(
            controller: c,
            maxLength: maxLength,
            minLines: maxLines,
            maxLines: maxLines,
            inputFormatters: formatters,
            enabled: !_saving,
            decoration: InputDecoration(hintText: hint, prefixText: prefix),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _dirty && !_saving;

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onPopBlocked();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Modifier le profil'),
          leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.of(context).maybePop()),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _saving
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4)),
                      ),
                    )
                  : TextButton(
                      onPressed: canSave ? _save : null,
                      style: TextButton.styleFrom(disabledForegroundColor: context.muted.withValues(alpha: 0.5)),
                      child: const Text('Enregistrer'),
                    ),
            ),
          ],
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 40),
            children: [
              Center(child: Avatar(url: widget.profile.avatarUrl, radius: 52)),
              const SizedBox(height: 28),
              _field('Nom', _name, hint: 'Ton nom', maxLength: 30),
              _field(
                "Nom d'utilisateur",
                _user,
                hint: 'ton_pseudo',
                maxLength: 24,
                prefix: '@',
                formatters: [_LowerCaseFormatter(), FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9_.]'))],
              ),
              _field('Bio', _bio, hint: 'Parle un peu de toi', maxLength: 80, maxLines: 3),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                alignment: Alignment.topCenter,
                child: _error == null ? const SizedBox(width: double.infinity) : Notice(text: _error!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
