import 'package:flutter/material.dart';
import 'brain_module.dart';
import 'business_module.dart';
import 'canon_module.dart';
import 'cast_module.dart';
import 'content_module.dart';
import 'investor_module.dart';
import 'rehearsal_module.dart';
import 'tonight_module.dart';
// New role apps (built progressively):
import 'ceo_screens.dart';
import 'investor_screens.dart';
import 'sm_screens.dart';
import 'ad_screens.dart';
import 'fnb_screens.dart';
import 'artist_screens.dart';
import 'captain_screens.dart';
import 'backstage_screens.dart';
import 'hr_screens.dart';

/// Routed host — maps a screen id to its fully-built screen. Keyed so screen
/// switches animate via the router's page transition.
class ModuleHost extends StatelessWidget {
  final String id;
  const ModuleHost({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final child = screenFor(id);
    return KeyedSubtree(key: ValueKey(id), child: child);
  }
}

Widget screenFor(String id) => switch (id) {
      // ── CEO ──────────────────────────────────────────────
      'ceo_cockpit' || 'ad_cockpit' => const BusinessModule(),
      'ceo_revenue' => const CeoRevenueScreen(),
      'ceo_costs' => const CeoCostsScreen(),
      'ceo_quality' => const CeoQualityScreen(),
      'ceo_forecast' => const CeoForecastScreen(),
      // ── Investor ─────────────────────────────────────────
      'inv_portal' => const InvestorModule(),
      'inv_performance' => const InvestorPerformanceScreen(),
      'inv_reports' => const InvestorReportsScreen(),
      'inv_content' || 'ad_content' => const ContentModule(),
      // ── Stage Manager ────────────────────────────────────
      'sm_console' || 'ad_showrun' => const TonightModule(),
      'sm_order' => const SmRunningOrderScreen(),
      'sm_cues' => const SmCuesScreen(),
      'sm_incidents' => const SmIncidentsScreen(),
      'sm_reports' => const SmReportsScreen(),
      // ── Art Director ─────────────────────────────────────
      'ad_overview' => const AdOverviewScreen(),
      'ad_canon' || 'cap_canon' => const CanonModule(),
      'ad_castbuilder' => const CastBuilderScreen(),
      'ad_cast' => const CastModule(),
      'ad_notes' || 'art_notes' => const CreativeNotesScreen(),
      // ── F&B ──────────────────────────────────────────────
      'fnb_floor' => const FnbFloorScreen(),
      'fnb_map' => const FnbMapScreen(),
      'fnb_reservations' => const FnbReservationsScreen(),
      'fnb_timing' => const FnbTimingScreen(),
      'fnb_inventory' => const FnbInventoryScreen(),
      // ── Artist ───────────────────────────────────────────
      'art_today' => const ArtistTodayScreen(),
      'art_numbers' => const ArtistNumbersScreen(),
      'art_schedule' => const ArtistScheduleScreen(),
      'art_wardrobe' => const ArtistWardrobeScreen(),
      'art_profile' => const ArtistProfileScreen(),
      // ── Captain ──────────────────────────────────────────
      'cap_home' => const CaptainHomeScreen(),
      'cap_readiness' => const CaptainReadinessScreen(),
      'cap_rehearsal' => const RehearsalModule(),
      'cap_coverage' => const CaptainCoverageScreen(),
      // ── Backstage ────────────────────────────────────────
      'bs_home' => const BackstageHomeScreen(),
      'bs_quickchanges' => const BackstageQuickChangesScreen(),
      'bs_costumes' => const BackstageCostumesScreen(),
      'bs_props' => const BackstagePropsScreen(),
      'bs_makeup' => const BackstageMakeupScreen(),
      // ── HR ───────────────────────────────────────────────
      'hr_people' => const HrPeopleScreen(),
      'hr_contracts' => const HrContractsScreen(),
      'hr_visas' => const HrVisasScreen(),
      'hr_payroll' => const HrPayrollScreen(),
      'hr_logistics' => const HrLogisticsScreen(),
      // ── Global ───────────────────────────────────────────
      'brain' => const BrainModule(),
      _ => const BrainModule(),
    };
