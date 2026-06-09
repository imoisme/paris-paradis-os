import 'package:flutter/material.dart';
import 'brain_module.dart';
import 'business_module.dart';
import 'canon_module.dart';
import 'cast_module.dart';
import 'content_module.dart';
import 'fnb_module.dart';
import 'hr_module.dart';
import 'investor_module.dart';
import 'rehearsal_module.dart';
import 'tonight_module.dart';
import 'wardrobe_module.dart';

/// Routed host — maps a module id to its screen. Keyed so module switches
/// animate via the router's page transition.
class ModuleHost extends StatelessWidget {
  final String id;
  const ModuleHost({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final child = switch (id) {
      'tonight' => const TonightModule(),
      'canon' => const CanonModule(),
      'cast' => const CastModule(),
      'rehearsal' => const RehearsalModule(),
      'wardrobe' => const WardrobeModule(),
      'fnb' => const FnbModule(),
      'business' => const BusinessModule(),
      'hr' => const HrModule(),
      'investor' => const InvestorModule(),
      'content' => const ContentModule(),
      'brain' => const BrainModule(),
      _ => const TonightModule(),
    };
    return KeyedSubtree(key: ValueKey(id), child: child);
  }
}
