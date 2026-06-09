import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/pp_logo.dart';
import '../fx/grain.dart';
import '../fx/spotlight.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController(text: 'director@parisparadis.show');
  final _pass = TextEditingController(text: 'demo');
  bool _remember = true;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _signIn() {
    final email = _email.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    if (_pass.text.isEmpty) {
      setState(() => _error = 'Password required.');
      return;
    }
    context.go('/'); // demo: any password → role-picker
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 860;
    final form = _form(context);
    return CursorSpotlight(
      child: Scaffold(
        backgroundColor: PP.noir,
        body: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: ppBackground())),
          const Positioned.fill(child: GrainOverlay()),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: wide ? 920 : 460),
              child: wide
                  ? Row(children: [Expanded(child: _brand()), Expanded(child: form)])
                  : SingleChildScrollView(padding: const EdgeInsets.all(24), child: form),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _brand() => Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const PPMonogram(size: 64),
          const SizedBox(height: 26),
          Text('PARIS PARADIS', style: T.caps(18, c: PP.champagne, w: 700, spacing: 0.26)),
          const SizedBox(height: 8),
          Text('The operating system for a\nlive resident cabaret.', style: T.quote(26, c: PP.goldBright)),
          const SizedBox(height: 18),
          Text('Déjà Vu — one world, six memories.', style: T.bodyS),
        ]).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1, end: 0),
      );

  Widget _form(BuildContext context) => Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: PP.panelGradient,
          borderRadius: BorderRadius.circular(PP.rLg),
          border: Border.all(color: PP.hairline),
          boxShadow: [BoxShadow(color: PP.gold.withValues(alpha: .1), blurRadius: 30, spreadRadius: -6)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('WELCOME BACK', style: T.eyebrow),
          const SizedBox(height: 6),
          Text('Sign in', style: T.h1.copyWith(fontSize: 32)),
          const SizedBox(height: 22),
          _field(controller: _email, label: 'Email', icon: PhosphorIconsRegular.envelopeSimple, keyboard: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _field(controller: _pass, label: 'Password', icon: PhosphorIconsRegular.lockSimple, obscure: _obscure, trailing: IconButton(
            icon: Icon(_obscure ? PhosphorIconsRegular.eye : PhosphorIconsRegular.eyeSlash, size: 16, color: PP.muted),
            onPressed: () => setState(() => _obscure = !_obscure),
          )),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Row(children: [const Icon(PhosphorIconsRegular.warningCircle, size: 14, color: PP.rose), const SizedBox(width: 8), Text(_error!, style: T.body(12.5, c: PP.rose))]),
          ],
          const SizedBox(height: 14),
          Row(children: [
            GestureDetector(onTap: () => setState(() => _remember = !_remember), child: Row(children: [
              Icon(_remember ? PhosphorIconsFill.checkSquare : PhosphorIconsRegular.square, size: 18, color: _remember ? PP.goldBright : PP.muted),
              const SizedBox(width: 8), Text('Remember me', style: T.bodyS),
            ])),
            const Spacer(),
            Text('Forgot?', style: T.body(12.5, c: PP.gold)),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: GestureDetector(onTap: _signIn, child: Container(
              alignment: Alignment.center, padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [PP.gold, PP.goldBright]), borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: PP.gold.withValues(alpha: .3), blurRadius: 16, spreadRadius: -2)]),
              child: Text('SIGN IN', style: T.caps(12, c: PP.noir, w: 700, spacing: 0.18)),
            ))),
            const SizedBox(width: 12),
            GestureDetector(onTap: _signIn, child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(border: Border.all(color: PP.hairlineStrong), borderRadius: BorderRadius.circular(10)),
              child: const Icon(PhosphorIconsRegular.fingerprint, size: 22, color: PP.goldBright),
            )),
          ]),
          const SizedBox(height: 18),
          Row(children: [Expanded(child: Container(height: 1, color: PP.hairline)), Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('OR', style: T.label)), Expanded(child: Container(height: 1, color: PP.hairline))]),
          const SizedBox(height: 14),
          GestureDetector(onTap: () => context.go('/'), child: Container(
            alignment: Alignment.center, padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(color: PP.teal.withValues(alpha: .14), borderRadius: BorderRadius.circular(10), border: Border.all(color: PP.teal.withValues(alpha: .5))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(PhosphorIconsRegular.playCircle, size: 16, color: PP.teal), const SizedBox(width: 8), Text('CONTINUE TO DEMO', style: T.caps(11, c: PP.teal, w: 700, spacing: 0.14))]),
          )),
          const SizedBox(height: 14),
          Text('Demo · any password works. One account per role.', textAlign: TextAlign.center, style: T.bodyXs),
        ]),
      ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);

  Widget _field({required TextEditingController controller, required String label, required IconData icon, bool obscure = false, Widget? trailing, TextInputType? keyboard}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: T.label),
          const SizedBox(height: 6),
          TextField(
            controller: controller, obscureText: obscure, keyboardType: keyboard,
            style: T.body(15, c: PP.ink), cursorColor: PP.gold,
            onChanged: (_) { if (_error != null) setState(() => _error = null); },
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: Icon(icon, size: 17, color: PP.muted),
              suffixIcon: trailing,
              filled: true, fillColor: PP.noir2.withValues(alpha: .5),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: PP.hairline)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: PP.gold)),
            ),
          ),
        ],
      );
}
