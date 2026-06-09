import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../state/providers.dart';
import '../ui/login/role_picker.dart';
import '../ui/modules/module_registry.dart';
import '../ui/shell/app_shell.dart';

/// Bridges a Riverpod StateProvider to a Listenable for go_router redirects.
class _RoleRefresh extends ChangeNotifier {
  _RoleRefresh(Ref ref) {
    ref.listen(currentRoleProvider, (_, __) => notifyListeners());
  }
}

CustomTransitionPage<void> _fadeThrough(Widget child, LocalKey key) =>
    CustomTransitionPage(
      key: key,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      child: child,
      transitionsBuilder: (context, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    );

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RoleRefresh(ref);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final role = ref.read(currentRoleProvider);
      final atPicker = state.matchedLocation == '/';
      if (role == null && !atPicker) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _fadeThrough(const RolePicker(), state.pageKey),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.toString(), child: child),
        routes: [
          GoRoute(
            path: '/home/:id',
            pageBuilder: (context, state) => _fadeThrough(
              ModuleHost(id: state.pathParameters['id'] ?? 'tonight'),
              ValueKey('m-${state.pathParameters['id']}'),
            ),
          ),
        ],
      ),
    ],
  );
});
