import 'package:flutter/material.dart';
import '../../models/models.dart';

class ModuleDef {
  final String id;
  final String label; // Cinzel caps nav label
  final String title; // full screen title
  final IconData icon;
  final IconData iconActive;
  final Set<Role> roles;
  const ModuleDef({
    required this.id,
    required this.label,
    required this.title,
    required this.icon,
    required this.iconActive,
    required this.roles,
  });
}

const allRoles = {
  Role.artist, Role.captain, Role.stageManager, Role.backstage,
  Role.artDirector, Role.managementHr, Role.fnb, Role.ceo, Role.investor,
};

const kModules = <ModuleDef>[
  ModuleDef(
    id: 'tonight', label: 'Tonight', title: 'Tonight · Show Run',
    icon: Icons.theaters_outlined, iconActive: Icons.theaters_rounded,
    roles: {Role.artist, Role.captain, Role.stageManager, Role.backstage, Role.artDirector, Role.fnb, Role.ceo},
  ),
  ModuleDef(
    id: 'canon', label: 'The Canon', title: 'The Canon · Show Bible',
    icon: Icons.auto_stories_outlined, iconActive: Icons.auto_stories_rounded,
    roles: {Role.artist, Role.captain, Role.stageManager, Role.artDirector, Role.ceo},
  ),
  ModuleDef(
    id: 'cast', label: 'Cast & People', title: 'Cast & People',
    icon: Icons.groups_outlined, iconActive: Icons.groups_rounded,
    roles: {Role.captain, Role.stageManager, Role.artDirector, Role.managementHr, Role.ceo},
  ),
  ModuleDef(
    id: 'rehearsal', label: 'Rehearsal', title: 'Rehearsal & Schedule',
    icon: Icons.event_note_outlined, iconActive: Icons.event_note_rounded,
    roles: {Role.artist, Role.captain, Role.stageManager, Role.artDirector},
  ),
  ModuleDef(
    id: 'wardrobe', label: 'Wardrobe', title: 'Wardrobe & Props',
    icon: Icons.checkroom_outlined, iconActive: Icons.checkroom_rounded,
    roles: {Role.backstage, Role.stageManager, Role.artDirector},
  ),
  ModuleDef(
    id: 'fnb', label: 'F&B & Floor', title: 'F&B & Floor',
    icon: Icons.wine_bar_outlined, iconActive: Icons.wine_bar_rounded,
    roles: {Role.fnb, Role.stageManager, Role.ceo},
  ),
  ModuleDef(
    id: 'business', label: 'Business', title: 'Business · CEO Cockpit',
    icon: Icons.insights_outlined, iconActive: Icons.insights_rounded,
    roles: {Role.ceo, Role.artDirector},
  ),
  ModuleDef(
    id: 'hr', label: 'HR & Mgmt', title: 'HR & Management',
    icon: Icons.badge_outlined, iconActive: Icons.badge_rounded,
    roles: {Role.managementHr, Role.ceo, Role.artDirector},
  ),
  ModuleDef(
    id: 'investor', label: 'Investor', title: 'Investor Portal',
    icon: Icons.account_balance_outlined, iconActive: Icons.account_balance_rounded,
    roles: {Role.investor, Role.ceo},
  ),
  ModuleDef(
    id: 'content', label: 'Content & Film', title: 'Content & Film',
    icon: Icons.movie_outlined, iconActive: Icons.movie_rounded,
    roles: {Role.artDirector, Role.ceo},
  ),
  ModuleDef(
    id: 'brain', label: 'The Brain', title: 'The Brain · AI',
    icon: Icons.blur_on_outlined, iconActive: Icons.blur_on_rounded,
    roles: allRoles,
  ),
];

List<ModuleDef> modulesForRole(Role role) =>
    kModules.where((m) => m.roles.contains(role)).toList();

ModuleDef moduleById(String id) =>
    kModules.firstWhere((m) => m.id == id, orElse: () => kModules.first);

/// The landing module per role.
String homeModuleForRole(Role role) => switch (role) {
      Role.ceo => 'business',
      Role.investor => 'investor',
      Role.fnb => 'fnb',
      Role.backstage => 'wardrobe',
      Role.managementHr => 'hr',
      Role.artDirector => 'tonight',
      Role.stageManager => 'tonight',
      Role.captain => 'cast',
      Role.artist => 'tonight',
    };
