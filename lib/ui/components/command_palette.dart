import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../state/providers.dart';
import '../../models/models.dart';
import '../../theme/tokens.dart';
import '../../theme/typography.dart';
import '../shell/nav.dart';
import 'glass.dart';

class _Cmd {
  final String label;
  final String hint;
  final IconData icon;
  final VoidCallback run;
  _Cmd(this.label, this.hint, this.icon, this.run);
}

/// Overlay host — shows the palette when [paletteOpenProvider] is true.
class CommandPaletteHost extends ConsumerWidget {
  const CommandPaletteHost({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(paletteOpenProvider);
    if (!open) return const SizedBox.shrink();
    return Positioned.fill(
      child: Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () => ref.read(paletteOpenProvider.notifier).state = false,
            child: Container(color: Colors.black.withValues(alpha: .55)),
          ),
        ),
        const Align(alignment: Alignment(0, -0.35), child: _Palette()),
      ]).animate().fadeIn(duration: 140.ms),
    );
  }
}

class _Palette extends ConsumerStatefulWidget {
  const _Palette();
  @override
  ConsumerState<_Palette> createState() => _PaletteState();
}

class _PaletteState extends ConsumerState<_Palette> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  int _sel = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _close() => ref.read(paletteOpenProvider.notifier).state = false;

  List<_Cmd> _commands() {
    final role = ref.read(currentRoleProvider) ?? Role.ceo;
    final cmds = <_Cmd>[];
    for (final m in modulesForRole(role)) {
      cmds.add(_Cmd(m.title, 'Module', m.icon, () {
        _close();
        context.go('/home/${m.id}');
      }));
    }
    final clock = ref.read(showClockProvider);
    cmds.add(_Cmd('Toggle Showtime', 'Live', Icons.play_circle_outline, () {
      _close();
      clock.toggleShowtime();
    }));
    for (final s in [1, 8, 60]) {
      cmds.add(_Cmd('Demo speed → ${s}×', 'Speed', Icons.speed_rounded, () {
        _close();
        clock.setSpeed(s);
      }));
    }
    for (final r in Role.values) {
      cmds.add(_Cmd('Enter as ${r.label}', 'Switch role', Icons.switch_account_outlined, () {
        _close();
        ref.read(currentRoleProvider.notifier).state = r;
        context.go('/home/${homeModuleForRole(r)}');
      }));
    }
    final q = _ctrl.text.toLowerCase();
    if (q.isEmpty) return cmds;
    return cmds.where((c) => c.label.toLowerCase().contains(q) || c.hint.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cmds = _commands();
    if (_sel >= cmds.length) _sel = cmds.isEmpty ? 0 : cmds.length - 1;
    return Focus(
      onKeyEvent: (_, e) {
        if (e is! KeyDownEvent) return KeyEventResult.ignored;
        if (e.logicalKey == LogicalKeyboardKey.escape) {
          _close();
          return KeyEventResult.handled;
        }
        if (e.logicalKey == LogicalKeyboardKey.arrowDown) {
          setState(() => _sel = (_sel + 1) % cmds.length);
          return KeyEventResult.handled;
        }
        if (e.logicalKey == LogicalKeyboardKey.arrowUp) {
          setState(() => _sel = (_sel - 1 + cmds.length) % cmds.length);
          return KeyEventResult.handled;
        }
        if (e.logicalKey == LogicalKeyboardKey.enter && cmds.isNotEmpty) {
          cmds[_sel].run();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: SizedBox(
        width: 560,
        child: GlassPanel(
          corners: true,
          glow: true,
          padding: const EdgeInsets.all(14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Icon(Icons.search_rounded, size: 18, color: PP.gold),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focus,
                  onChanged: (_) => setState(() => _sel = 0),
                  style: T.body(15, c: PP.ink),
                  cursorColor: PP.gold,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Jump to module · switch role · showtime · speed…',
                    hintStyle: T.bodyS,
                  ),
                ),
              ),
              Text('ESC', style: T.label),
            ]),
            const SizedBox(height: 8),
            const Hairline(),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: cmds.length,
                itemBuilder: (_, i) {
                  final c = cmds[i];
                  final sel = i == _sel;
                  return GestureDetector(
                    onTap: c.run,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      onEnter: (_) => setState(() => _sel = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                        margin: const EdgeInsets.symmetric(vertical: 1),
                        decoration: BoxDecoration(
                          color: sel ? PP.gold.withValues(alpha: .12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(children: [
                          Icon(c.icon, size: 16, color: sel ? PP.goldBright : PP.muted),
                          const SizedBox(width: 11),
                          Expanded(child: Text(c.label, style: T.body(13.5, c: sel ? PP.ink : PP.muted))),
                          Text(c.hint.toUpperCase(), style: T.label),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
