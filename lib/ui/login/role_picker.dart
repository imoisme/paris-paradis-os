import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/pp_logo.dart';
import '../fx/grain.dart';
import '../fx/spotlight.dart';
import '../shell/nav.dart';

IconData roleIcon(Role r) => switch (r) {
      Role.artist => Icons.directions_run_rounded,
      Role.captain => Icons.military_tech_outlined,
      Role.stageManager => Icons.headset_mic_outlined,
      Role.backstage => Icons.checkroom_rounded,
      Role.artDirector => Icons.auto_awesome_rounded,
      Role.managementHr => Icons.badge_outlined,
      Role.fnb => Icons.wine_bar_rounded,
      Role.ceo => Icons.insights_rounded,
      Role.investor => Icons.account_balance_rounded,
    };

Color roleAccent(Role r) => switch (r) {
      Role.ceo || Role.artDirector => PP.goldBright,
      Role.investor || Role.fnb => PP.rose,
      _ => PP.teal,
    };

class RolePicker extends ConsumerWidget {
  const RolePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1100 ? 3 : (width >= 680 ? 2 : 1);
    return CursorSpotlight(
      child: Scaffold(
        backgroundColor: PP.noir,
        body: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: ppBackground())),
          const Positioned.fill(child: GrainOverlay()),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 44),
                child: Column(children: [
                  const PPWordmark()
                      .animate().fadeIn(duration: 600.ms).slideY(begin: -0.3, end: 0),
                  const SizedBox(height: 30),
                  Text('THE OPERATING SYSTEM FOR A LIVE RESIDENT CABARET',
                      textAlign: TextAlign.center,
                      style: T.caps(11, c: PP.gold, w: 600, spacing: 0.3))
                      .animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 14),
                  Text('Enter as…', style: T.quote(34, c: PP.champagne))
                      .animate().fadeIn(delay: 350.ms).slideY(begin: 0.3, end: 0),
                  const SizedBox(height: 6),
                  Text('Choose your seat in the house. The whole system reshapes around you.',
                      textAlign: TextAlign.center, style: T.bodyS)
                      .animate().fadeIn(delay: 500.ms),
                  const SizedBox(height: 34),
                  GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 2.5,
                    children: [
                      for (var i = 0; i < Role.values.length; i++)
                        _RoleCard(role: Role.values[i], index: i, onPick: () {
                          ref.read(currentRoleProvider.notifier).state = Role.values[i];
                          context.go('/home/${homeModuleForRole(Role.values[i])}');
                        }),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('OFFLINE DEMO · SEEDED VENUE · 270 SEATS · DÉJÀ VU SEASON',
                      style: T.caps(8, c: PP.dim, w: 600, spacing: 0.24))
                      .animate().fadeIn(delay: 900.ms),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _RoleCard extends StatefulWidget {
  final Role role;
  final int index;
  final VoidCallback onPick;
  const _RoleCard({required this.role, required this.index, required this.onPick});
  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) {
    final accent = roleAccent(widget.role);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPick,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: PP.panelGradient,
            borderRadius: BorderRadius.circular(PP.r),
            border: Border.all(color: _hover ? accent.withValues(alpha: .6) : PP.hairline),
            boxShadow: _hover ? [BoxShadow(color: accent.withValues(alpha: .18), blurRadius: 24, spreadRadius: -4)] : null,
          ),
          child: Row(children: [
            AnimatedScale(
              scale: _hover ? 1.12 : 1,
              duration: const Duration(milliseconds: 220),
              child: Container(
                width: 46, height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [accent.withValues(alpha: .22), Colors.transparent]),
                  border: Border.all(color: accent.withValues(alpha: .5)),
                ),
                child: Icon(roleIcon(widget.role), size: 22, color: accent),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(widget.role.label.toUpperCase(), style: T.caps(12, c: PP.champagne, w: 600, spacing: 0.12)),
                const SizedBox(height: 4),
                Text(widget.role.blurb, maxLines: 2, overflow: TextOverflow.ellipsis, style: T.bodyXs),
              ]),
            ),
            AnimatedOpacity(
              opacity: _hover ? 1 : 0.25,
              duration: const Duration(milliseconds: 200),
              child: Icon(Icons.arrow_forward_rounded, size: 16, color: accent),
            ),
          ]),
        ),
      ),
    ).animate().fadeIn(delay: (120 + widget.index * 70).ms, duration: 400.ms).slideY(begin: 0.2, end: 0);
  }
}
