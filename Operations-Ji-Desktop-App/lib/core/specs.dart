import 'package:flutter/material.dart';

import 'app_state.dart';
import 'db.dart';
import 'perms.dart';
import 'store.dart';
import 'util.dart';
import '../widgets.dart';

// ====================================================================== record types
const tUnit = 'unit'; // branch / department: the scope a person is assigned to
const tJob = 'job';
const tResource = 'resource';
const tLog = 'log';
const tInspection = 'inspection';
const tIssue = 'issue';
const tAudit = 'audit';
const tSettings = 'settings';
const entityTypes = {tUnit, tJob, tResource, tLog, tInspection, tIssue, tAudit, tSettings};
/// Types where the newest write simply wins (no conflict dialog).
const lastWriterWinsTypes = {tAudit, tSettings};
/// Types that must reach a new device before the records that refer to them.
const syncFirstTypes = {tUnit, tJob, tResource, tLog, tInspection, tIssue};

// ====================================================================== field model
enum FT { text, multiline, number, money, date, time, choice, ref, multiref, flag, phone, email }

class Fld {
  final String key, label;
  final FT t;
  final List<String> opts;
  final String? ref; // record type this field points to
  final bool req;
  final String? hint;
  final String? def;
  const Fld(this.key, this.label, this.t, {this.opts = const [], this.ref, this.req = false, this.hint, this.def});
}

/// A one-tap workflow button on a record (Approve, Resolve, Check out ...): sets fields and saves.
class RecAction {
  final String label;
  final IconData icon;
  final Set<String>? roles; // null = anyone who may edit the record
  final bool Function(Rec) visible;
  final Map<String, dynamic> Function(Rec) apply;
  final String? confirm;
  const RecAction(this.label, this.icon, this.visible, this.apply, {this.roles, this.confirm});
}

/// Records of another type that point to this one (replies of a ticket, movements of an item ...), shown on the detail screen.
class ChildDef {
  final String type, refKey, label;
  const ChildDef(this.type, this.refKey, this.label);
}

typedef SpecBefore = Future<Map<String, dynamic>?> Function(Map<String, dynamic> data, Rec? existing);
typedef SpecAfter = Future<void> Function(Rec rec);

/// 0 = none, 1 = fine (green), 2 = soon (orange), 3 = overdue / expired (light red).
Color? alertTint(int level) => switch (level) { 3 => const Color(0xFFFFDADA), 2 => const Color(0xFFFFE8CC), 1 => const Color(0xFFDDF3E1), _ => null };
Color alertColor(int level) => switch (level) { 3 => const Color(0xFFE5484D), 2 => const Color(0xFFF08A24), _ => const Color(0xFF2EA66B) };

class Spec {
  final String type, title, plural;
  final IconData icon;
  final Color color;
  final List<Fld> fields;
  final String Function(Rec) titleOf;
  final String Function(Rec) subtitleOf;
  final String? statusKey; // field shown as a coloured chip
  final String? numberPrefix; // e.g. 'TKT' -> TKT-2026-001 in field `no`
  final String? dateKey; // used to sort
  final bool descending;
  final int Function(Rec)? alert; // colour coding of a row (see alertTint)
  final List<RecAction> actions;
  final List<ChildDef> children;
  final SpecBefore? beforeSave;
  final SpecAfter? afterSave;
  final int? alertRecent; // the Alerts screen only lists records of the last N days (history types)
  final String? privType; // (not used by the generated apps)
  final List<Fld> privFields;
  const Spec({
    required this.type, required this.title, required this.plural, required this.icon, required this.color, required this.fields,
    required this.titleOf, required this.subtitleOf, this.statusKey, this.numberPrefix, this.dateKey, this.descending = false,
    this.alert, this.actions = const [], this.children = const [], this.beforeSave, this.afterSave, this.alertRecent, this.privType, this.privFields = const [],
  });

  Fld? field(String k) {
    for (final f in [...fields, ...privFields]) {
      if (f.key == k) return f;
    }
    return null;
  }
}

String _s(Rec r, String k) => r.s(k);

/// 1234567.5 -> "12,34,567.50" (Indian digit grouping).
String money(num v) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(2).split('.');
  var i = parts[0];
  if (i.length > 3) {
    final last3 = i.substring(i.length - 3);
    var rest = i.substring(0, i.length - 3);
    final g = <String>[];
    while (rest.length > 2) {
      g.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) g.insert(0, rest);
    i = '${g.join(',')},$last3';
  }
  return '${neg ? '-' : ''}$i.${parts[1]}';
}

/// Colour of a status chip.
Color statusColor(String s) {
  const green = {'Active', 'Approved', 'Completed', 'Resolved', 'Closed', 'Done', 'Present', 'Received', 'Valid', 'Delivered', 'Paid', 'Available', 'Verified', 'Passed', 'Fixed'};
  const orange = {'Pending', 'Planned', 'Requested', 'Submitted', 'New', 'Open', 'In progress', 'In Progress', 'On hold', 'On Hold', 'Assigned', 'Waiting', 'Late', 'Half day', 'Draft', 'Scheduled', 'Due soon', 'Low stock'};
  const red = {'Rejected', 'Cancelled', 'Inactive', 'Absent', 'Overdue', 'Expired', 'Breached', 'Urgent', 'Failed', 'Out of stock', 'Suspended'};
  if (green.contains(s)) return const Color(0xFF2E9E5B);
  if (orange.contains(s)) return const Color(0xFFE08A00);
  if (red.contains(s)) return const Color(0xFFD64545);
  return const Color(0xFF3F7FEA);
}

double num_(Rec r, String k) => double.tryParse(r.s(k)) ?? 0;
String _joinNonEmpty(Iterable<String> a, [String sep = ' · ']) => a.where((x) => x.trim().isNotEmpty).join(sep);
int daysTo(String? date) {
  final d = parseDate(date);
  return d == null ? 99999 : d.difference(today()).inDays;
}
/// Light red when the date has passed, orange when it is within [soon] days, green otherwise (0 when there is no date).
int dateAlert(String? date, [int soon = 10]) {
  if (date == null || date.isEmpty) return 0;
  final n = daysTo(date);
  return n < 0 ? 3 : (n <= soon ? 2 : 1);
}

// ====================================================================== choices
const jobPriority = ['Low', 'Normal', 'High', 'Critical'];
const jobStatus = ['New', 'In progress', 'On hold', 'Done', 'Cancelled'];
const resourceKind = ['Person', 'Machine', 'Vehicle', 'Tool'];
const resourceShift = ['Morning', 'Evening', 'Night', 'General'];
const resourceAvailable = ['Yes', 'No'];
const logShift = ['Morning', 'Evening', 'Night', 'General'];
const inspectionStatus = ['Open', 'Closed'];
const issueSeverity = ['Low', 'Medium', 'High', 'Critical'];
const issueStatus = ['Open', 'Escalated', 'Resolved'];

final specUnit = Spec(
  type: tUnit, title: 'Branch', plural: 'Branches', icon: Icons.apartment_rounded, color: const Color(0xFF8B6CF0),
  fields: const [
    Fld('name', 'Name', FT.text, req: true),
    Fld('code', 'Code', FT.text),
    Fld('address', 'Address / location', FT.multiline),
    Fld('head', 'Head / in-charge', FT.text),
  ],
  titleOf: (r) => _s(r, 'name'), subtitleOf: (r) => _joinNonEmpty([_s(r, 'code'), _s(r, 'head')]),
);

final specJob = Spec(
  type: tJob, title: 'Job', plural: 'Work orders and jobs', icon: Icons.people_alt_rounded, color: const Color(0xFF2F6AE0),
  fields: [
    Fld('title', 'Title', FT.text, req: true),
    Fld('location', 'Location', FT.text),
    Fld('owner', 'Owner', FT.text),
    Fld('priority', 'Priority', FT.choice, opts: jobPriority, def: 'Normal'),
    Fld('dueDate', 'Due date', FT.date, req: true),
    Fld('status', 'Status', FT.choice, opts: jobStatus, def: 'New'),
    Fld('notes', 'Notes', FT.multiline),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('no'), r.s('title')]),
  subtitleOf: (r) => _joinNonEmpty([r.s('owner'), r.s('priority'), fmtDate(r.s('dueDate')), r.s('status')]),
  statusKey: 'status',
  numberPrefix: 'JOB',
  dateKey: 'dueDate',
  alert: (r) => jobAlert(r),
  actions: [
      RecAction('Start', Icons.play_arrow_rounded, (r) => r.s('status') == 'New' || r.s('status') == 'On hold', (r) => {'status': 'In progress'}, ),
      RecAction('Done', Icons.task_alt, (r) => r.s('status') == 'New' || r.s('status') == 'In progress', (r) => {'status': 'Done'}, ),
      RecAction('Hold', Icons.pause_circle_outline, (r) => r.s('status') == 'In progress', (r) => {'status': 'On hold'}, roles: {'org_admin', 'head', 'supervisor'}, ),
    ],
);

final specResource = Spec(
  type: tResource, title: 'Resource', plural: 'Resources and shifts', icon: Icons.receipt_long_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('name', 'Name', FT.text, req: true),
    Fld('kind', 'Kind', FT.choice, opts: resourceKind, def: 'Person'),
    Fld('shift', 'Shift', FT.choice, opts: resourceShift, def: 'General'),
    Fld('available', 'Available', FT.choice, opts: resourceAvailable, def: 'Yes'),
    Fld('note', 'Note', FT.text),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('name')]),
  subtitleOf: (r) => _joinNonEmpty([r.s('kind'), r.s('shift'), r.s('available')]),
  
);

final specLog = Spec(
  type: tLog, title: 'Daily log', plural: 'Daily operations log', icon: Icons.inventory_2_rounded, color: const Color(0xFFF08A24),
  fields: [
    Fld('logDate', 'Log date', FT.date, req: true),
    Fld('shift', 'Shift', FT.choice, opts: logShift, def: 'General'),
    Fld('output', 'Output', FT.number),
    Fld('target', 'Target', FT.number),
    Fld('downtimeMin', 'Downtime (minutes)', FT.number),
    Fld('incidents', 'Incidents', FT.text),
    Fld('handover', 'Handover', FT.multiline),
    Fld('efficiency', 'Efficiency %', FT.number),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([fmtDate(r.s('logDate')), r.s('shift')]),
  subtitleOf: (r) => _joinNonEmpty([r.s('output'), r.s('target'), r.s('efficiency')]),
  dateKey: 'logDate',
  descending: true,
  alert: (r) => logAlert(r),
  beforeSave: logBefore,
);

final specInspection = Spec(
  type: tInspection, title: 'Inspection', plural: 'Quality and inspection', icon: Icons.event_note_rounded, color: const Color(0xFF8B6CF0),
  fields: [
    Fld('checklist', 'Checklist', FT.text, req: true),
    Fld('inspDate', 'Insp date', FT.date, req: true),
    Fld('finding', 'Finding', FT.multiline),
    Fld('action', 'Action', FT.text),
    Fld('status', 'Status', FT.choice, opts: inspectionStatus, def: 'Open'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('checklist')]),
  subtitleOf: (r) => _joinNonEmpty([fmtDate(r.s('inspDate')), r.s('action'), r.s('status')]),
  statusKey: 'status',
  dateKey: 'inspDate',
  descending: true,
  actions: [
      RecAction('Close', Icons.task_alt, (r) => r.s('status') == 'Open', (r) => {'status': 'Closed'}, roles: {'org_admin', 'head', 'quality'}, ),
    ],
);

final specIssue = Spec(
  type: tIssue, title: 'Issue', plural: 'Issues and escalations', icon: Icons.assignment_rounded, color: const Color(0xFFE5484D),
  fields: [
    Fld('issue', 'Issue', FT.text, req: true),
    Fld('raised', 'Raised', FT.date),
    Fld('severity', 'Severity', FT.choice, opts: issueSeverity, def: 'Medium'),
    Fld('owner', 'Owner', FT.text),
    Fld('resolution', 'Resolution', FT.text),
    Fld('status', 'Status', FT.choice, opts: issueStatus, def: 'Open'),
    Fld('unitId', 'Branch', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('no'), r.s('issue')]),
  subtitleOf: (r) => _joinNonEmpty([r.s('severity'), r.s('owner'), r.s('status')]),
  statusKey: 'status',
  numberPrefix: 'ISS',
  dateKey: 'raised',
  descending: true,
  alert: (r) => issueAlert(r),
  actions: [
      RecAction('Escalate', Icons.priority_high_rounded, (r) => r.s('status') == 'Open', (r) => {'status': 'Escalated'}, ),
      RecAction('Resolve', Icons.task_alt, (r) => r.s('status') == 'Open' || r.s('status') == 'Escalated', (r) => {'status': 'Resolved'}, roles: {'org_admin', 'head', 'supervisor', 'quality'}, ),
    ],
);

final Map<String, Spec> specs = {
  tUnit: specUnit,
  tJob: specJob,
  tResource: specResource,
  tLog: specLog,
  tInspection: specInspection,
  tIssue: specIssue,
};

/// Choices a person may pick (approvals can only be given by the right roles; the spreadsheet script refuses them from anyone else).
List<String> domainOptions(Spec spec, Fld f, Map<String, dynamic> v) {
  return f.opts;
}

/// Called when a field changes in a form (dependent choices).
void domainOnChange(Spec spec, String key, Map<String, dynamic> v) {
}

void _say(String m) {
  final c = navKey.currentContext;
  if (c != null) toast(c, m);
}

double _r2(double v) => double.parse(v.toStringAsFixed(2));

double _nv(dynamic v) => double.tryParse('${v ?? ''}') ?? 0;


int jobAlert(Rec r) {
  if ({'Done', 'Cancelled'}.contains(r.s('status'))) return 1;
  return dateAlert(r.s('dueDate'), 2);
}

int logAlert(Rec r) => num_(r, 'target') > 0 && num_(r, 'output') < num_(r, 'target') * 0.8 ? 3 : (num_(r, 'target') > 0 && num_(r, 'output') < num_(r, 'target') ? 2 : 1);

Map<String, dynamic> _calcLog(Map<String, dynamic> d) {
  d['efficiency'] = double.parse((_nv(d['target'])>0?_nv(d['output'])/_nv(d['target'])*100:0).toStringAsFixed(2));
  return d;
}

Future<Map<String, dynamic>?> logBefore(Map<String, dynamic> data, Rec? existing) async {
  final d = data;
  _calcLog(d);
  return d;
}

int issueAlert(Rec r) => r.s('status') == 'Resolved' ? 1 : (r.s('severity') == 'Critical' ? 3 : (r.s('severity') == 'High' ? 2 : 1));