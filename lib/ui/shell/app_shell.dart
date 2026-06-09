import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/providers.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../components/command_palette.dart';
import '../fx/grain.dart';
import '../fx/spotlight.dart';
import 'nav.dart';
import 'sidebar.dart';
import 'top_bar.dart';

class AppShell extends ConsumerStatefulWidget {
  final String location;
  final Widget child;
  const AppShell({super.key, required this.location, required this.child});
  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  String get _currentId {
    final seg = widget.location.split('/');
    final i = seg.indexOf('home');
    return (i >= 0 && i + 1 < seg.length) ? seg[i + 1] : 'tonight';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final role = ref.watch(currentRoleProvider) ?? Role.ceo;
    final id = _currentId;
    final desktop = width >= 1100;
    final tablet = width >= 720 && !desktop;
    final phone = width < 720;

    final content = Column(children: [
      TopBar(dense: phone, onMenu: () => _scaffoldKey.currentState?.openDrawer()),
      Expanded(child: widget.child),
      if (phone) _PhoneNav(role: role, currentId: id, onMore: () => _scaffoldKey.currentState?.openDrawer()),
    ]);

    final shell = Row(children: [
      if (desktop) Sidebar(role: role, currentId: id),
      if (tablet) Sidebar(role: role, currentId: id, rail: true),
      Expanded(child: content),
    ]);

    return CursorSpotlight(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: PP.noir,
        drawer: phone ? Drawer(backgroundColor: PP.noir, width: 248, child: Sidebar(role: role, currentId: id)) : null,
        body: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: ppBackground())),
          const Positioned.fill(child: GrainOverlay()),
          Positioned.fill(child: shell),
          const CommandPaletteHost(),
        ]),
      ),
    );
  }
}

class _PhoneNav extends StatelessWidget {
  final Role role;
  final String currentId;
  final VoidCallback onMore;
  const _PhoneNav({required this.role, required this.currentId, required this.onMore});
  @override
  Widget build(BuildContext context) {
    final mods = screensForRole(role).take(4).toList();
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: PP.hairline)),
        color: PP.noir2.withValues(alpha: .92),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        for (final m in mods)
          _PhoneTab(icon: m.icon, iconActive: m.iconActive, label: m.label, selected: m.id == currentId, onTap: () => context.go('/home/${m.id}')),
        _PhoneTab(icon: Icons.more_horiz_rounded, iconActive: Icons.more_horiz_rounded, label: 'More', selected: false, onTap: onMore),
      ]),
    );
  }
}

class _PhoneTab extends StatelessWidget {
  final IconData icon, iconActive;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PhoneTab({required this.icon, required this.iconActive, required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = selected ? PP.goldBright : PP.muted;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(selected ? iconActive : icon, size: 20, color: c),
        const SizedBox(height: 3),
        Text(label.toUpperCase(), style: T.caps(7.5, c: c, w: 600, spacing: 0.08)),
      ]),
    );
  }
}
