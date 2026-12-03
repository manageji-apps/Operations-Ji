import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/perms.dart';
import '../core/store.dart';
import '../core/util.dart';
import '../ui.dart';
import 'forms.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'users_screen.dart';
import 'backup_screen.dart';


/// One module of the app (a tile on the phone dashboard, an entry in the Windows sidebar).
class Module {
  final IconData icon;
  final String label;
  final Color color;
  final bool Function() visible;
  final Widget Function() build;
  final bool badge; // pending-approval badge
  const Module(this.icon, this.label, this.color, this.visible, this.build, {this.badge = false});
}

List<Module> allModules() => [
      Module(Icons.people_alt_rounded, 'Work orders and jobs', const Color(0xFF2F6AE0), () => Perms.canRead(tJob), () => EntityListScreen(spec: specJob, prefill: {'dueDate': dateStr(today())})),
      Module(Icons.receipt_long_rounded, 'Resources and shifts', const Color(0xFF2EA66B), () => Perms.canRead(tResource), () => EntityListScreen(spec: specResource)),
      Module(Icons.inventory_2_rounded, 'Daily operations log', const Color(0xFFF08A24), () => Perms.canRead(tLog), () => EntityListScreen(spec: specLog, prefill: {'logDate': dateStr(today())})),
      Module(Icons.event_note_rounded, 'Quality and inspection', const Color(0xFF8B6CF0), () => Perms.canRead(tInspection), () => EntityListScreen(spec: specInspection, prefill: {'inspDate': dateStr(today())})),
      Module(Icons.assignment_rounded, 'Issues and escalations', const Color(0xFFE5484D), () => Perms.canRead(tIssue), () => EntityListScreen(spec: specIssue)),

      Module(Icons.apartment_rounded, 'Branches', const Color(0xFF8B6CF0), () => Perms.canRead(tUnit), () => EntityListScreen(spec: specUnit)),
      Module(Icons.notifications_active_rounded, 'Alerts', accentViolet, () => true, () => const NotificationsScreen()),
      Module(Icons.insights_rounded, 'Reports', accentSky, () => Perms.reports, () => const ReportsScreen()),
      Module(Icons.manage_accounts_rounded, 'Users', accentViolet, () => AppState.instance.isAdmin, () => const UsersScreen()),
      Module(Icons.how_to_reg_rounded, 'Approvals', accentPink, () => AppState.instance.isAdmin, () => const UsersScreen(), badge: true),
      Module(Icons.backup_rounded, 'Backup', accentGreen, () => true, () => const BackupScreen()),
    ];

List<Module> visibleModules() => [for (final m in allModules()) if (m.visible()) m];

/// "+" shortcuts. Only what this person's roles may add.
List<(IconData, String, Color, Widget Function())> quickAddItems() => [
      if (Perms.canWrite(tJob)) (Icons.people_alt_rounded, 'Add job', const Color(0xFF2F6AE0), () => EntityEditScreen(spec: specJob, prefill: {'dueDate': dateStr(today())})),
      if (Perms.canWrite(tResource)) (Icons.receipt_long_rounded, 'Add resource', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specResource)),
      if (Perms.canWrite(tLog)) (Icons.inventory_2_rounded, 'Add daily log', const Color(0xFFF08A24), () => EntityEditScreen(spec: specLog, prefill: {'logDate': dateStr(today())})),
      if (Perms.canWrite(tInspection)) (Icons.event_note_rounded, 'Add inspection', const Color(0xFF8B6CF0), () => EntityEditScreen(spec: specInspection, prefill: {'inspDate': dateStr(today())})),
      if (Perms.canWrite(tIssue)) (Icons.assignment_rounded, 'Add issue', const Color(0xFFE5484D), () => EntityEditScreen(spec: specIssue)),

    ];
