import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../models/models.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/nav_item.dart';
import '../components/pp_logo.dart';
import 'nav.dart';

class Sidebar extends StatelessWidget {
  final Role role;
  final String currentId;
  final bool rail;
  const Sidebar({super.key, required this.role, required this.currentId, this.rail = false});

  @override
  Widget build(BuildContext context) {
    final modules = modulesForRole(role);
    return Container(
      width: rail ? 72 : 248,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: PP.hairline)),
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [PP.noir2.withValues(alpha: .7), PP.noir.withValues(alpha: .3)],
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 16),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: rail ? 0 : 18),
          child: rail
              ? const Center(child: PPMonogram(size: 38))
              : const PPWordmark(),
        ),
        const SizedBox(height: 18),
        if (!rail)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: PP.gold.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: PP.hairline),
              ),
              child: Row(children: [
                const Icon(Icons.verified_outlined, size: 14, color: PP.gold),
                const SizedBox(width: 8),
                Expanded(child: Text(role.label.toUpperCase(), style: T.caps(9.5, c: PP.goldBright, w: 600, spacing: 0.1))),
              ]),
            ),
          ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: rail ? 10 : 14),
            children: [
              for (var i = 0; i < modules.length; i++)
                NavItem(
                  icon: modules[i].icon,
                  iconActive: modules[i].iconActive,
                  label: modules[i].label,
                  selected: modules[i].id == currentId,
                  railOnly: rail,
                  onTap: () => context.go('/home/${modules[i].id}'),
                ).animate().fadeIn(delay: (40 * i).ms, duration: 300.ms).slideX(begin: -0.1, end: 0),
            ],
          ),
        ),
        if (!rail)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(height: 1, color: PP.hairline),
              const SizedBox(height: 12),
              Text('Déjà Vu — one world, six memories.', style: T.quote(13.5, c: PP.muted)),
              const SizedBox(height: 4),
              Text('OFFLINE DEMO · SEEDED VENUE', style: T.caps(7.5, c: PP.dim, w: 600, spacing: 0.2)),
            ]),
          ),
      ]),
    );
  }
}
