import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import 'app.dart';

bool get _isDesktop =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ErrorWidget.builder = (details) => Material(
        color: const Color(0xFF1a0000),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('ERR: ${details.exception}',
              style: const TextStyle(color: Color(0xFFffaaaa), fontSize: 13)),
        ),
      );

  if (_isDesktop) {
    await windowManager.ensureInitialized();
    const opts = WindowOptions(
      size: Size(1440, 900),
      minimumSize: Size(1024, 680),
      center: true,
      backgroundColor: Color(0xFF0A0607),
      title: 'Paris Paradis OS',
      titleBarStyle: TitleBarStyle.normal,
    );
    windowManager.waitUntilReadyToShow(opts, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  runApp(const ProviderScope(child: ParisParadisApp()));
}
