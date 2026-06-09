import 'package:flutter/widgets.dart';
import 'package:paris_paradis_os/theme/icons_shim.dart';
import '../../models/models.dart';

/// One sidebar entry = one fully-built screen.
class AppScreen {
  final String id;
  final String label;
  final IconData icon;
  final IconData iconActive;
  const AppScreen(this.id, this.label, this.icon, this.iconActive);
}


// Helper to pair a regular + fill icon.
AppScreen _s(String id, String label, IconData reg, IconData fill) =>
    AppScreen(id, label, reg, fill);

/// Every screen in the app, by id (single source of truth for labels/icons).
final Map<String, AppScreen> kScreens = {
  // CEO
  'ceo_cockpit': _s('ceo_cockpit', 'Cockpit', PhosphorIconsRegular.gauge, PhosphorIconsFill.gauge),
  'ceo_revenue': _s('ceo_revenue', 'Revenue', PhosphorIconsRegular.chartLineUp, PhosphorIconsFill.chartLineUp),
  'ceo_costs': _s('ceo_costs', 'Costs', PhosphorIconsRegular.receipt, PhosphorIconsFill.receipt),
  'ceo_quality': _s('ceo_quality', 'Show Quality', PhosphorIconsRegular.heartbeat, PhosphorIconsFill.heartbeat),
  'ceo_forecast': _s('ceo_forecast', 'Forecast', PhosphorIconsRegular.trendUp, PhosphorIconsFill.trendUp),
  // Investor
  'inv_portal': _s('inv_portal', 'Portal', PhosphorIconsRegular.bank, PhosphorIconsFill.bank),
  'inv_performance': _s('inv_performance', 'Performance', PhosphorIconsRegular.presentationChart, PhosphorIconsFill.presentationChart),
  'inv_reports': _s('inv_reports', 'Reports', PhosphorIconsRegular.clipboardText, PhosphorIconsFill.clipboardText),
  'inv_content': _s('inv_content', 'Content', PhosphorIconsRegular.filmSlate, PhosphorIconsFill.filmSlate),
  // Stage Manager
  'sm_console': _s('sm_console', 'Calling Console', PhosphorIconsRegular.microphoneStage, PhosphorIconsFill.microphoneStage),
  'sm_order': _s('sm_order', 'Running Order', PhosphorIconsRegular.listNumbers, PhosphorIconsFill.listNumbers),
  'sm_cues': _s('sm_cues', 'Cues', PhosphorIconsRegular.slidersHorizontal, PhosphorIconsFill.slidersHorizontal),
  'sm_incidents': _s('sm_incidents', 'Incidents', PhosphorIconsRegular.warning, PhosphorIconsFill.warning),
  'sm_reports': _s('sm_reports', 'Reports', PhosphorIconsRegular.clipboardText, PhosphorIconsFill.clipboardText),
  // Art Director
  'ad_overview': _s('ad_overview', 'Overview', PhosphorIconsRegular.squaresFour, PhosphorIconsFill.squaresFour),
  'ad_canon': _s('ad_canon', 'The Canon', PhosphorIconsRegular.scroll, PhosphorIconsFill.scroll),
  'ad_castbuilder': _s('ad_castbuilder', 'Cast Builder', PhosphorIconsRegular.usersFour, PhosphorIconsFill.usersFour),
  'ad_cast': _s('ad_cast', 'Cast & People', PhosphorIconsRegular.usersThree, PhosphorIconsFill.usersThree),
  'ad_notes': _s('ad_notes', 'Creative Notes', PhosphorIconsRegular.notePencil, PhosphorIconsFill.notePencil),
  'ad_content': _s('ad_content', 'Content', PhosphorIconsRegular.filmSlate, PhosphorIconsFill.filmSlate),
  'ad_showrun': _s('ad_showrun', 'Show Run', PhosphorIconsRegular.microphoneStage, PhosphorIconsFill.microphoneStage),
  'ad_cockpit': _s('ad_cockpit', 'CEO View', PhosphorIconsRegular.gauge, PhosphorIconsFill.gauge),
  // F&B
  'fnb_floor': _s('fnb_floor', 'Floor', PhosphorIconsRegular.chartBar, PhosphorIconsFill.chartBar),
  'fnb_map': _s('fnb_map', 'Table Map', PhosphorIconsRegular.mapTrifold, PhosphorIconsFill.mapTrifold),
  'fnb_reservations': _s('fnb_reservations', 'Reservations', PhosphorIconsRegular.calendarCheck, PhosphorIconsFill.calendarCheck),
  'fnb_timing': _s('fnb_timing', 'Service Timing', PhosphorIconsRegular.timer, PhosphorIconsFill.timer),
  'fnb_inventory': _s('fnb_inventory', 'Inventory', PhosphorIconsRegular.wine, PhosphorIconsFill.wine),
  // Artist
  'art_today': _s('art_today', 'Today', PhosphorIconsRegular.sun, PhosphorIconsFill.sun),
  'art_numbers': _s('art_numbers', 'My Numbers', PhosphorIconsRegular.musicNotes, PhosphorIconsFill.musicNotes),
  'art_schedule': _s('art_schedule', 'Schedule', PhosphorIconsRegular.calendarBlank, PhosphorIconsFill.calendarBlank),
  'art_wardrobe': _s('art_wardrobe', 'Wardrobe', PhosphorIconsRegular.tShirt, PhosphorIconsFill.tShirt),
  'art_profile': _s('art_profile', 'Profile', PhosphorIconsRegular.identificationCard, PhosphorIconsFill.identificationCard),
  'art_notes': _s('art_notes', 'Notes', PhosphorIconsRegular.note, PhosphorIconsFill.note),
  // Captain
  'cap_home': _s('cap_home', 'Home', PhosphorIconsRegular.house, PhosphorIconsFill.house),
  'cap_readiness': _s('cap_readiness', 'Readiness', PhosphorIconsRegular.target, PhosphorIconsFill.target),
  'cap_rehearsal': _s('cap_rehearsal', 'Rehearsal', PhosphorIconsRegular.calendarCheck, PhosphorIconsFill.calendarCheck),
  'cap_coverage': _s('cap_coverage', 'Coverage', PhosphorIconsRegular.intersect, PhosphorIconsFill.intersect),
  'cap_canon': _s('cap_canon', 'The Canon', PhosphorIconsRegular.scroll, PhosphorIconsFill.scroll),
  // Backstage
  'bs_home': _s('bs_home', 'Home', PhosphorIconsRegular.house, PhosphorIconsFill.house),
  'bs_quickchanges': _s('bs_quickchanges', 'Quick-Changes', PhosphorIconsRegular.timer, PhosphorIconsFill.timer),
  'bs_costumes': _s('bs_costumes', 'Costumes', PhosphorIconsRegular.tShirt, PhosphorIconsFill.tShirt),
  'bs_props': _s('bs_props', 'Props', PhosphorIconsRegular.package, PhosphorIconsFill.package),
  'bs_makeup': _s('bs_makeup', 'Make-up', PhosphorIconsRegular.paintBrush, PhosphorIconsFill.paintBrush),
  // HR
  'hr_people': _s('hr_people', 'People', PhosphorIconsRegular.usersThree, PhosphorIconsFill.usersThree),
  'hr_contracts': _s('hr_contracts', 'Contracts', PhosphorIconsRegular.clipboardText, PhosphorIconsFill.clipboardText),
  'hr_visas': _s('hr_visas', 'Visas', PhosphorIconsRegular.identificationCard, PhosphorIconsFill.identificationCard),
  'hr_payroll': _s('hr_payroll', 'Payroll', PhosphorIconsRegular.coins, PhosphorIconsFill.coins),
  'hr_logistics': _s('hr_logistics', 'Logistics', PhosphorIconsRegular.airplaneTilt, PhosphorIconsFill.airplaneTilt),
  // Global
  'brain': _s('brain', 'The Brain', PhosphorIconsRegular.brain, PhosphorIconsFill.brain),
};

/// Per-role sidebar — ordered sections. Only these show for the role.
final Map<Role, List<String>> kRoleScreens = {
  Role.ceo: ['ceo_cockpit', 'ceo_revenue', 'ceo_costs', 'ceo_quality', 'ceo_forecast', 'brain'],
  Role.investor: ['inv_portal', 'inv_performance', 'inv_reports', 'inv_content'],
  Role.stageManager: ['sm_console', 'sm_order', 'sm_cues', 'sm_incidents', 'sm_reports', 'brain'],
  Role.artDirector: ['ad_overview', 'ad_canon', 'ad_castbuilder', 'ad_cast', 'ad_notes', 'ad_content', 'ad_showrun', 'ad_cockpit', 'brain'],
  Role.fnb: ['fnb_floor', 'fnb_map', 'fnb_reservations', 'fnb_timing', 'fnb_inventory'],
  Role.artist: ['art_today', 'art_numbers', 'art_schedule', 'art_wardrobe', 'art_profile', 'art_notes'],
  Role.captain: ['cap_home', 'cap_readiness', 'cap_rehearsal', 'cap_coverage', 'cap_canon'],
  Role.backstage: ['bs_home', 'bs_quickchanges', 'bs_costumes', 'bs_props', 'bs_makeup'],
  Role.managementHr: ['hr_people', 'hr_contracts', 'hr_visas', 'hr_payroll', 'hr_logistics'],
};

List<AppScreen> screensForRole(Role role) =>
    (kRoleScreens[role] ?? const []).map((id) => kScreens[id]!).toList();

AppScreen screenById(String id) => kScreens[id] ?? kScreens['ceo_cockpit']!;

String homeScreenForRole(Role role) => (kRoleScreens[role] ?? const ['ceo_cockpit']).first;

/// First role whose sidebar contains [id] — used for deep-link auto-assign.
Role roleForScreen(String id) {
  for (final e in kRoleScreens.entries) {
    if (e.value.contains(id)) return e.key;
  }
  return Role.ceo;
}
