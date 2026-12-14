import 'package:flutter/material.dart';
import '../data/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _passFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _isLogin = true;
  bool _obscure = true;
  bool _loading = false;
  bool _googleLoading = false;
  String? _error;

  bool get _busy => _loading || _googleLoading;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    _passFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  String? _validate(String email, String pass) {
    if (!_emailRegex.hasMatch(email)) return 'Entre une adresse email valide.';
    if (pass.length < 6) return 'Le mot de passe doit contenir au moins 6 caractères.';
    if (!_isLogin && pass != _confirm.text) return 'Les mots de passe ne correspondent pas.';
    return null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final email = _email.text.trim().toLowerCase();
    final pass = _pass.text;

    final problem = _validate(email, pass);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isLogin) {
        await AuthService.signIn(email, pass);
      } else {
        final connected = await AuthService.signUp(email, pass);
        if (!connected && mounted) {
          await DelyDialog.alert(
            context,
            kind: DialogKind.success,
            icon: Icons.mark_email_unread_outlined,
            title: 'Compte créé !',
            message: 'Un email de confirmation vient de t\'être envoyé. Vérifie ta boîte mail pour activer ton compte.',
          );
          if (mounted) setState(() => _isLogin = true);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _google() async {
    if (_busy) return;
    setState(() {
      _googleLoading = true;
      _error = null;
    });
    try {
      await AuthService.signInWithGoogle();
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.friendlyError(e));
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  Future<void> _forgot() async {
    if (_busy) return;
    final email = _email.text.trim().toLowerCase();
    if (!_emailRegex.hasMatch(email)) {
      setState(() => _error = 'Entre ton email ci-dessus pour recevoir le lien de réinitialisation.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService.resetPassword(email);
      if (!mounted) return;
      await DelyDialog.alert(
        context,
        kind: DialogKind.success,
        icon: Icons.mark_email_read_outlined,
        title: 'Email envoyé',
        message: 'Consulte ta boîte mail pour réinitialiser ton mot de passe.',
      );
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _error = null;
      _confirm.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogo(size: 52)),
                  const SizedBox(height: 36),
                  Text(
                    _isLogin ? 'Content de te revoir' : 'Crée ton compte',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isLogin ? 'Connecte-toi pour continuer.' : 'Rejoins la communauté en quelques secondes.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 30),

                  // Google
                  OutlinedButton(
                    onPressed: _busy ? null : _google,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _googleLoading
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                            : Image.asset('assets/google_logo.png', width: 22, height: 22),
                        const SizedBox(width: 12),
                        const Text('Continuer avec Google'),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    child: Row(
                      children: [
                        Expanded(child: Divider(color: context.line)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text('ou', style: TextStyle(color: context.muted, fontWeight: FontWeight.w600)),
                        ),
                        Expanded(child: Divider(color: context.line)),
                      ],
                    ),
                  ),

                  // Email
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    enabled: !_busy,
                    onChanged: (_) => _error == null ? null : setState(() => _error = null),
                    onSubmitted: (_) => _passFocus.requestFocus(),
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Mot de passe
                  TextField(
                    controller: _pass,
                    focusNode: _passFocus,
                    obscureText: _obscure,
                    textInputAction: _isLogin ? TextInputAction.done : TextInputAction.next,
                    autofillHints: [_isLogin ? AutofillHints.password : AutofillHints.newPassword],
                    enabled: !_busy,
                    onChanged: (_) => _error == null ? null : setState(() => _error = null),
                    onSubmitted: (_) => _isLogin ? _submit() : _confirmFocus.requestFocus(),
                    decoration: InputDecoration(
                      hintText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        tooltip: _obscure ? 'Afficher le mot de passe' : 'Masquer le mot de passe',
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),

                  // Confirmation (inscription uniquement)
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _isLogin
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: TextField(
                              controller: _confirm,
                              focusNode: _confirmFocus,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              enabled: !_busy,
                              onChanged: (_) => _error == null ? null : setState(() => _error = null),
                              onSubmitted: (_) => _submit(),
                              decoration: const InputDecoration(
                                hintText: 'Confirmer le mot de passe',
                                prefixIcon: Icon(Icons.verified_user_outlined),
                              ),
                            ),
                          ),
                  ),

                  // Erreur
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    alignment: Alignment.topCenter,
                    child: _error == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(padding: const EdgeInsets.only(top: 14), child: Notice(text: _error!)),
                  ),

                  if (_isLogin)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _busy ? null : _forgot,
                        style: TextButton.styleFrom(foregroundColor: context.muted),
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    )
                  else
                    const SizedBox(height: 14),

                  PrimaryButton(
                    label: _isLogin ? 'Se connecter' : "S'inscrire",
                    loading: _loading,
                    onPressed: _busy ? null : _submit,
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: _busy ? null : _toggleMode,
                    child: Text(_isLogin ? "Pas de compte ? S'inscrire" : 'Déjà membre ? Se connecter'),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "En continuant, tu acceptes nos Conditions d'utilisation et notre Politique de confidentialité.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.muted, fontSize: 12, height: 1.5),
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
