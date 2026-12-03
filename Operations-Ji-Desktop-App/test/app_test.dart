import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:operations_ji/core/app_state.dart';
import 'package:operations_ji/core/db.dart';
import 'package:operations_ji/core/report_data.dart';
import 'package:operations_ji/core/store.dart';
import 'package:operations_ji/core/util.dart';
import 'package:operations_ji/screens/dashboard.dart';
import 'package:operations_ji/screens/forms.dart';
import 'package:operations_ji/screens/notifications_screen.dart';
import 'package:operations_ji/screens/reports_screen.dart';
import 'package:operations_ji/ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final ids = <String, String>{};
final samples = <String, Map<String, dynamic>>{
    tJob: {"title": "Sample title", "location": "Sample location", "owner": "Sample owner", "priority": "Normal", "dueDate": "2026-12-05", "status": "New", "notes": "Sample note"},
    tResource: {"name": "Sample name", "kind": "Person", "shift": "General", "available": "Yes", "note": "Sample note"},
    tLog: {"logDate": "2026-11-25", "shift": "General", "output": "2", "target": "2", "downtimeMin": "2", "incidents": "Sample incidents", "handover": "Sample note", "efficiency": "2"},
    tInspection: {"checklist": "Sample checklist", "inspDate": "2026-11-25", "finding": "Sample note", "action": "Sample action", "status": "Open"},
    tIssue: {"issue": "Sample issue", "raised": "2026-11-25", "severity": "Medium", "owner": "Sample owner", "resolution": "Sample resolution", "status": "Open"},
};

Future<void> show(WidgetTester t, Widget w, {Size size = const Size(420, 900)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.runAsync(() async {
    await t.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), builder: (c, child) => SkyBackground(child: child!), home: KeyedSubtree(key: UniqueKey(), child: w)));
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 100));
    }
  });
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp('ji_test');
    await databaseFactory.setDatabasesPath(dir.path);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => dir.path);
    final a = AppState.instance;
    a.session = {'mobile': '9000000001', 'name': 'Admin One', 'role': 'admin', 'status': 'approved', 'orgId': 'org1', 'local': true};
    a.org = {'id': 'org1', 'name': 'Grace Org', 'code': 'ABCDEFGH'};
    final u = await Store.save(tUnit, data: {'name': 'Main branch'});
    ids[tUnit] = u.id;
    for (final e in samples.entries) {
      final d = {...e.value};
      if (specs[e.key]!.field('unitId') != null) d['unitId'] = u.id;
      ids[e.key] = (await Store.save(e.key, data: d)).id;
    }
  });

  testWidgets('dashboard on a phone and on a wide window', (t) async {
    await show(t, Scaffold(body: DashboardBody(open: (_) {})));
    expect(find.text('At a Glance'), findsOneWidget);
    await show(t, Scaffold(body: DashboardBody(open: (_) {}, showTools: false)), size: const Size(1280, 800));
    expect(find.text('At a Glance'), findsOneWidget);
  });

  testWidgets('every list, detail and form renders', (t) async {
    for (final spec in specs.values) {
      await show(t, EntityListScreen(spec: spec));
      expect(find.byType(RecordRow), findsWidgets, reason: spec.plural);
      await show(t, EntityDetailScreen(id: ids[spec.type]!, spec: spec));
      expect(find.text(spec.title), findsWidgets, reason: spec.title);
      await show(t, EntityEditScreen(spec: spec, id: ids[spec.type]));
      expect(find.byType(TextFormField), findsWidgets, reason: spec.title);
    }
  });

  testWidgets('alerts and reports', (t) async {
    await show(t, const NotificationsScreen());
    await show(t, const ReportsScreen());
    for (final n in reportNames) {
      final r = await t.runAsync(() => buildReport(n, DateRange(DateTime(2000), DateTime(2100))));
      expect(r!.headers, isNotEmpty, reason: n);
    }
  });
  test('log: before-save rules accept the saved sample record', () async {
    final rec = await Store.get(ids[tLog]!);
    final d = await logBefore({...rec!.data}, rec);
    expect(d, isNotNull);
  });
}
