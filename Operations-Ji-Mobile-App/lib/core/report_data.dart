import 'db.dart';
import 'store.dart';
import 'util.dart';

class ReportTable {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String> notes;
  ReportTable(this.title, this.headers, this.rows, {this.notes = const []});
}

class DateRange {
  final DateTime from, to; // inclusive
  const DateRange(this.from, this.to);
  bool has(String? s) {
    final d = parseDate(s);
    return d != null && !d.isBefore(from) && !d.isAfter(to);
  }

  String get label => '${fmtDate(dateStr(from))} to ${fmtDate(dateStr(to))}';
}

String _n(num v) => v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1);
String d(Rec x, String k) => x.s(k).isEmpty ? '' : fmtDate(x.s(k));

/// The reports of the requirements document. Every figure is calculated from the recorded data, not typed in.
const reportNames = ['Work orders and jobs', 'Work orders and jobs by status', 'Work orders and jobs by priority', 'Overdue work orders and jobs', 'Resources and shifts', 'Daily operations log', 'Overdue daily operations log', 'Quality and inspection', 'Quality and inspection by status', 'Issues and escalations', 'Issues and escalations by status', 'Overdue issues and escalations'];

Future<ReportTable> buildReport(String name, DateRange r) async {
  switch (name) {
    case 'Work orders and jobs':
      final rows = [for (final x in await Store.sorted(tJob)) if (r.has(x.s('dueDate'))) [x.s('no'), x.s('title'), x.s('location'), x.s('owner'), x.s('priority'), d(x, 'dueDate'), x.s('status')]];
      return ReportTable(name, ['No', 'Title', 'Location', 'Owner', 'Priority', 'Due date', 'Status'], rows, notes: []);
    case 'Work orders and jobs by status':
      final rs = [for (final x in await Store.list(tJob)) if (r.has(x.s('dueDate'))) x];
      final by = <String, int>{};
      for (final x in rs) {
        final k = x.s('status').isEmpty ? '(none)' : x.s('status');
        by[k] = (by[k] ?? 0) + 1;
      }
      final rows = [for (final e in by.entries) [e.key, '${e.value}']];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Status', 'Count'], rows, notes: [r.label]);
    case 'Work orders and jobs by priority':
      final rs = [for (final x in await Store.list(tJob)) if (r.has(x.s('dueDate'))) x];
      final by = <String, List<Rec>>{};
      for (final x in rs) {
        by.putIfAbsent(x.s('priority').isEmpty ? '(none)' : x.s('priority'), () => []).add(x);
      }
      final rows = [for (final e in by.entries) [e.key, '${e.value.length}']];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Priority', 'Count'], rows, notes: [r.label]);
    case 'Overdue work orders and jobs':
      final rows = [for (final x in await Store.sorted(tJob)) if (r.has(x.s('dueDate')) && (jobAlert(x) == 3)) [x.s('no'), x.s('title'), x.s('location'), x.s('owner'), x.s('priority'), d(x, 'dueDate'), x.s('status')]];
      return ReportTable(name, ['No', 'Title', 'Location', 'Owner', 'Priority', 'Due date', 'Status'], rows, notes: ['Records whose date has passed and which are not finished.']);
    case 'Resources and shifts':
      final rows = [for (final x in await Store.sorted(tResource)) if (true) [x.s('name'), x.s('kind'), x.s('shift'), x.s('available'), x.s('note')]];
      return ReportTable(name, ['Name', 'Kind', 'Shift', 'Available', 'Note'], rows, notes: []);
    case 'Daily operations log':
      final rows = [for (final x in await Store.sorted(tLog)) if (r.has(x.s('logDate'))) [d(x, 'logDate'), x.s('shift'), x.s('output'), x.s('target'), x.s('downtimeMin'), x.s('incidents')]];
      return ReportTable(name, ['Log date', 'Shift', 'Output', 'Target', 'Downtime (minutes)', 'Incidents'], rows, notes: []);
    case 'Overdue daily operations log':
      final rows = [for (final x in await Store.sorted(tLog)) if (r.has(x.s('logDate')) && (logAlert(x) == 3)) [d(x, 'logDate'), x.s('shift'), x.s('output'), x.s('target'), x.s('downtimeMin'), x.s('incidents')]];
      return ReportTable(name, ['Log date', 'Shift', 'Output', 'Target', 'Downtime (minutes)', 'Incidents'], rows, notes: ['Records whose date has passed and which are not finished.']);
    case 'Quality and inspection':
      final rows = [for (final x in await Store.sorted(tInspection)) if (r.has(x.s('inspDate'))) [x.s('checklist'), d(x, 'inspDate'), x.s('action'), x.s('status')]];
      return ReportTable(name, ['Checklist', 'Insp date', 'Action', 'Status'], rows, notes: []);
    case 'Quality and inspection by status':
      final rs = [for (final x in await Store.list(tInspection)) if (r.has(x.s('inspDate'))) x];
      final by = <String, int>{};
      for (final x in rs) {
        final k = x.s('status').isEmpty ? '(none)' : x.s('status');
        by[k] = (by[k] ?? 0) + 1;
      }
      final rows = [for (final e in by.entries) [e.key, '${e.value}']];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Status', 'Count'], rows, notes: [r.label]);
    case 'Issues and escalations':
      final rows = [for (final x in await Store.sorted(tIssue)) if (r.has(x.s('raised'))) [x.s('no'), x.s('issue'), d(x, 'raised'), x.s('severity'), x.s('owner'), x.s('resolution'), x.s('status')]];
      return ReportTable(name, ['No', 'Issue', 'Raised', 'Severity', 'Owner', 'Resolution', 'Status'], rows, notes: []);
    case 'Issues and escalations by status':
      final rs = [for (final x in await Store.list(tIssue)) if (r.has(x.s('raised'))) x];
      final by = <String, int>{};
      for (final x in rs) {
        final k = x.s('status').isEmpty ? '(none)' : x.s('status');
        by[k] = (by[k] ?? 0) + 1;
      }
      final rows = [for (final e in by.entries) [e.key, '${e.value}']];
      rows.sort((a, b) => a[0].compareTo(b[0]));
      return ReportTable(name, ['Status', 'Count'], rows, notes: [r.label]);
    case 'Overdue issues and escalations':
      final rows = [for (final x in await Store.sorted(tIssue)) if (r.has(x.s('raised')) && (issueAlert(x) == 3)) [x.s('no'), x.s('issue'), d(x, 'raised'), x.s('severity'), x.s('owner'), x.s('resolution'), x.s('status')]];
      return ReportTable(name, ['No', 'Issue', 'Raised', 'Severity', 'Owner', 'Resolution', 'Status'], rows, notes: ['Records whose date has passed and which are not finished.']);
  }
  return ReportTable(name, ['Report'], const [], notes: ['Unknown report']);
}
