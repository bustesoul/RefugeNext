import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/dashboard_layout.dart';
import 'package:refuge_next/src/lan/dashboard_view.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/flight_telemetry.dart';
import 'package:refuge_next/src/lan/game_telemetry.dart';
import 'package:refuge_next/src/lan/game_timeline.dart';
import 'package:refuge_next/src/lan/personal_telemetry.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart'
    show TriggerGameActionStatus;
import 'package:refuge_next/src/lan/system_controls.dart';
import 'package:shared_preferences/shared_preferences.dart';

DashboardTile tile(int id, Enum source) =>
    DashboardTile(id, DashboardWidgetRegistry.bySource[source]!);
void main() {
  late DashboardView view;
  late FlightSimulation sim;
  late GameTimeline timeline;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    view = DashboardView();
    sim = FlightSimulation();
    timeline = GameTimeline.preview();
  });
  tearDown(() {
    timeline.dispose();
    view.dispose();
  });
  Future<void> show(WidgetTester tester,
      {double width = 360,
      double height = 840,
      Activity seat = Activity.pilot,
      SystemControls? controls,
      bool stale = false,
      bool hinge = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(displayFeatures: [
                  if (hinge)
                    DisplayFeature(
                        bounds: Rect.fromLTWH(width / 2 - 8, 0, 16, height),
                        type: DisplayFeatureType.hinge,
                        state: DisplayFeatureState.unknown)
                ]),
                child: FlightPage(
                    view: view,
                    live: seat == Activity.walking
                        ? null
                        : GameFlight('350r', 'SCM', sim.current),
                    history: sim.history,
                    person: seat == Activity.pilot
                        ? sim.person
                        : PersonalReading(activity: seat),
                    timeline: timeline,
                    performance: sim.performance,
                    controls: controls,
                    stale: stale)))));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder tab(DashboardTab t) => find.byKey(ValueKey(t));
  Finder cell(int i) => find.byKey(ValueKey(i));
  Finder edit(int i) => find.byKey(ValueKey('configure-$i'));

  test('registry keys, duplicates, empty layout and invalid local data', () {
    final specs = DashboardWidgetRegistry.entries;
    expect(DashboardWidgetRegistry.byKey.length, specs.length);
    final original = DashboardLayout([
      for (final (i, s) in specs.indexed) DashboardTile(i, s),
      tile(999, OverviewChart.speed)
          .configure(size: TileSize.full, seconds: 300)
    ]);
    expect(
        DashboardLayout.decode(original.encode()).encode(), original.encode());
    expect(DashboardLayout.decode(DashboardLayout([]).encode()).tiles, isEmpty);
    for (final raw in [
      'bad',
      '{"version":1,"items":[null]}',
      '{"version":2,"items":[]}'
    ]) {
      expect(DashboardLayout.decode(raw), same(DashboardLayout.defaults));
    }
    final repeated =
        DashboardLayout([tile(0, Reading.speed), tile(0, Reading.g)]);
    expect(DashboardLayout.decode(repeated.encode()),
        same(DashboardLayout.defaults));
  });

  testWidgets(
      'pin overview across seat changes and relaunch, unpin to resume seat navigation',
      (tester) async {
    await show(tester);
    expect(find.byIcon(Icons.flight_rounded), findsOneWidget);
    await tap(tester, tab(DashboardTab.overview));
    final shieldPosition = tester.getRect(cell(1));
    expect(find.text('82%'), findsOneWidget);
    await show(tester, seat: Activity.walking);
    expect(tester.getRect(cell(1)), shieldPosition);
    expect(
        find.descendant(of: cell(1), matching: find.text('—')), findsOneWidget);
    await show(tester, seat: Activity.gunner);
    expect(view.tab, DashboardTab.overview);
    final restored = DashboardView();
    await restored.restore();
    expect(restored.tab, DashboardTab.overview);
    restored.dispose();
    await tap(tester, tab(DashboardTab.performance));
    await show(tester, seat: Activity.walking);
    expect(view.tab, isNull);
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    final next = DashboardView();
    await next.restore();
    expect(next.tab, isNull);
    next.dispose();
  });

  testWidgets(
      'folding and window resize reflow a single ordered layout without resetting charts',
      (tester) async {
    await show(tester, width: 320);
    await tap(tester, tab(DashboardTab.overview));
    final initial = view.layout;
    expect(tester.getTopLeft(cell(1)).dy,
        greaterThan(tester.getBottomLeft(cell(0)).dy));
    expect(find.text('离地高度'), findsOneWidget);
    for (final width in [600.0, 760.0, 1280.0]) {
      await show(tester, width: width);
      expect(tester.getTopLeft(cell(1)).dy, tester.getTopLeft(cell(0)).dy);
      expect(tester.getTopLeft(cell(1)).dx,
          greaterThan(tester.getTopRight(cell(0)).dx));
      expect(tester.getSize(cell(0)).width,
          closeTo((width - 8) / (width >= 1000 ? 3 : 2) - 8, .1));
      expect(view.layout, same(initial));
      expect(tester.takeException(), isNull);
    }
    await show(tester, width: 760, hinge: true);
    expect(tester.getTopRight(cell(0)).dx, lessThan(372));
    expect(tester.getTopRight(tab(DashboardTab.overview)).dx,
        lessThanOrEqualTo(372));
    expect(tester.getTopLeft(cell(1)).dx, greaterThan(388));
    await show(tester, width: 320);
    expect(view.tab, DashboardTab.overview);
    expect(tester.widget<LineChart>(find.byType(LineChart)).data.maxX, 60);
  });

  testWidgets(
      'all registered components render, scroll, and tolerate missing vehicle data',
      (tester) async {
    final all = DashboardLayout([
      for (final (i, s) in DashboardWidgetRegistry.entries.indexed)
        DashboardTile(i, s)
    ]);
    await view.saveLayout(all);
    view.update(page: DashboardTab.overview);
    for (final seat in [Activity.pilot, Activity.walking]) {
      await show(tester, width: 320, height: 640, seat: seat);
      final scroll = tester
          .state<ScrollableState>(find
              .descendant(
                  of: find.byType(GridView), matching: find.byType(Scrollable))
              .first)
          .position;
      for (double offset = 0;
          offset < scroll.maxScrollExtent + 400;
          offset += 400) {
        scroll.jumpTo(offset.clamp(0, scroll.maxScrollExtent));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$seat offset $offset');
      }
      expect(cell(all.tiles.last.id), findsOneWidget);
    }
  });

  testWidgets(
      'save and cancel drag order, duplicate size and per-instance chart choices',
      (tester) async {
    await view.saveLayout(
        DashboardLayout([tile(1, Reading.speed), tile(2, Reading.g)]));
    view.update(page: DashboardTab.overview);
    await show(tester);
    await tap(tester, find.byTooltip('编辑总览'));
    final gesture = await tester.startGesture(tester.getCenter(edit(1)));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(tester.getCenter(edit(2)));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
        tester.getCenter(edit(2)).dx, lessThan(tester.getCenter(edit(1)).dx));
    await tap(tester, find.text('保存'));
    expect(view.layout.tiles.first.id, 2);
    await tap(tester, find.byTooltip('编辑总览'));
    await tap(tester, find.byTooltip('移除航速'));
    await tap(tester, find.text('取消'));
    expect(view.layout.tiles.length, 2);
    await tap(tester, find.byTooltip('编辑总览'));
    await tap(tester, find.byTooltip('布局选项'));
    await tap(tester, find.text('清空布局'));
    for (final range in ['30秒', '5分钟']) {
      await tap(tester, find.text('添加组件'));
      await tester.enterText(find.byType(TextField), '航速曲线');
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const ValueKey('chart.speed')));
      final chip = find.widgetWithText(ChoiceChip, range);
      await tester.ensureVisible(chip);
      await tap(tester, chip);
      await tester.ensureVisible(find.text('添加到总览'));
      await tap(tester, find.text('添加到总览'));
    }
    await tap(tester, find.text('保存'));
    final charts = tester
        .widgetList<LineChart>(find.byType(LineChart))
        .map((c) => c.data.maxX);
    expect(charts, orderedEquals([30, 300]));
    final reloaded = DashboardView();
    await reloaded.restore();
    expect(reloaded.layout.encode(), view.layout.encode());
    expect(
        reloaded.layout.tiles.first.id, isNot(reloaded.layout.tiles.last.id));
    reloaded.dispose();
    await tap(tester, find.byTooltip('编辑总览'));
    await tap(tester, find.byTooltip('布局选项'));
    await tap(tester, find.text('恢复默认'));
    await tap(tester, find.text('保存'));
    expect(view.layout.encode(), DashboardLayout.defaults.encode());
  });

  testWidgets(
      'editor and stale frame cannot send commands, live tap sends once',
      (tester) async {
    final calls = <String>[];
    final controls = SystemControls()
      ..connect({QuickAction.ping.command}, (cmd) async {
        calls.add(cmd);
        return TriggerGameActionStatus.TRIGGER_GAME_ACTION_STATUS_OK;
      })
      ..observe(sim.current.systems,
          player: 'pilot',
          ship: '350r',
          seat: 'seat',
          activity: Activity.pilot);
    addTearDown(controls.dispose);
    await view.saveLayout(DashboardLayout([tile(4, QuickAction.ping)]));
    view.update(page: DashboardTab.overview);
    await show(tester, controls: controls, stale: true);
    await tap(tester, cell(4));
    expect(calls, isEmpty);
    await show(tester, controls: controls);
    await tap(tester, find.byTooltip('编辑总览'));
    await tap(tester, edit(4));
    await tap(tester, find.widgetWithText(ChoiceChip, '中'));
    await tap(tester, find.text('完成'));
    await tap(tester, find.text('保存'));
    expect(view.layout.tiles.single.size, TileSize.medium);
    expect(calls, isEmpty);
    await tap(tester, cell(4));
    expect(calls, [QuickAction.ping.command]);
  });
}
