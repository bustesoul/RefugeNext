import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/flight_telemetry.dart';

void main() {
  test('rolling speed windows include the current sample and expire old data',
      () {
    final source = FlightSimulation();
    final history = <double?>[source.current.speed];
    expect(source.current.shields!.total, closeTo(.82, .00001));
    for (var i = 0; i < 650 * FlightSimulation.hz; ++i) {
      source.advance();
      history.add(source.current.speed);
      final current = source.current;
      for (final ratio in [
        current.hull,
        current.shields!.total,
        for (final side in ShieldSide.values) current.shields![side],
        current.quantum,
        current.hydrogen
      ]) {
        expect(ratio, inInclusiveRange(0, 1));
      }
    }
    for (final seconds in [30, 60, 300]) {
      final window = source.history
          .window(seconds, series: FlightMetric.speed)
          .map((e) => e.$2);
      expect(window.first,
          history[history.length - 1 - seconds * FlightSimulation.hz]);
      expect(window.last, history.last);
      expect(window.length, 301);
    }
  });

  Future<void> showPanel(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: FlightPage()));
  }

  LineChartData plot(WidgetTester tester) =>
      tester.widget<LineChart>(find.byType(LineChart)).data;

  testWidgets('all instruments fit above the tabs on portrait phones',
      (tester) async {
    for (final size in const [Size(320, 640), Size(360, 730), Size(430, 932)]) {
      await showPanel(tester, size);
      final fuel = tester.getRect(find.byType(LinearProgressIndicator).last);
      final tabs = tester.getRect(find.text('飞行'));
      expect(fuel.bottom, lessThan(tabs.top - 30));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('speed, shields and status are populated immediately',
      (tester) async {
    await showPanel(tester, const Size(392, 850));
    for (final label in [
      '模拟中',
      '离地高度',
      '过载',
      '前 100%',
      '后 80%',
      '左\n92%',
      '右\n56%',
      '186 m/s',
      '1.2 G',
      '96%',
      '加力就绪',
      '耦合',
      '巡航',
      '起落架',
      'VTOL',
      '垂直速度',
      '峰值过载',
      '7.5 G',
      '大气密度',
      '74%',
      '61%',
      '飞行',
      '战术',
      '系统',
      '个人'
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('82%'), findsOneWidget);
    expect(find.byTooltip('推力输出 0% · 剩余储量 100%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(4));
    expect(plot(tester).maxX, 60);
    expect(plot(tester).lineBarsData.single.spots.last.y, 2200);
    for (final (label, seconds) in [('5分钟', 300), ('30秒', 30), ('1分钟', 60)]) {
      await tester.tap(find.text(label));
      await tester.pump();
      final data = plot(tester);
      expect(data.maxX, seconds);
      expect(data.lineBarsData.single.spots.last.x, seconds);
      expect(data.lineBarsData.single.spots.last.y, 2200);
    }
    await tester.pump(const Duration(seconds: 6));
    final last = plot(tester).lineBarsData.single.spots.last;
    expect(last.y, isNot(2200));
    expect(
        find.text('${last.y.round()} m', findRichText: true), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'demo descends and climbs without changing the selected time range',
      (tester) async {
    await showPanel(tester, const Size(360, 740));
    await tester.tap(find.text('30秒'));
    await tester.pump(const Duration(seconds: 45));
    expect(find.text('离地高度'), findsOneWidget);
    expect(find.text('200 m', findRichText: true), findsOneWidget);
    expect(find.text('航速'), findsOneWidget);
    expect(plot(tester).maxX, 30);
    final trace = plot(tester).lineBarsData.single.spots;
    expect(trace.first.y, closeTo(1700, .001));
    expect(trace.last, const FlSpot(30, 200));
    expect(find.byTooltip('起落架 · 已展开'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('离地高度'), findsOneWidget);
    expect(plot(tester).maxX, 30);
    expect(plot(tester).lineBarsData.single.spots.last.y, closeTo(1700, .001));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('face colors use displayed percentages and distinguish critical damage',
      () {
    const levels = ShieldLevels(front: .60, right: .30, rear: .29, left: 0);
    expect(levels.condition(ShieldSide.front), ShieldCondition.normal);
    expect(levels.condition(ShieldSide.right), ShieldCondition.damaged);
    expect(levels.condition(ShieldSide.rear), ShieldCondition.critical);
    expect(levels.total, closeTo(.2975, .00001));
  });

  testWidgets('shield values update without a heading or warning banner',
      (tester) async {
    await showPanel(tester, const Size(360, 780));
    expect(tester.getCenter(find.text('航速')).dy,
        lessThan(tester.getCenter(find.text('过载')).dy));
    for (final side in ['右', '前', '左', '后']) {
      for (final (percent, seconds) in [(56, 2), (18, 8), (66, 2)]) {
        expect(find.textContaining(RegExp('^$side\\s$percent%\$')),
            findsOneWidget);
        expect(
            find.textContaining(RegExp('护盾监控|护盾正常|护盾受损|护盾告急')), findsNothing);
        await tester.pump(Duration(seconds: seconds));
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('demo cycles every boost phase in one fixed row', (tester) async {
    await showPanel(tester, const Size(320, 640));
    final top = tester.getTopLeft(find.text('加力就绪'));
    for (final (seconds, label) in [
      (4, '加力启动'),
      (2, '加力中'),
      (6, '加力锁定'),
      (3, '恢复中'),
      (5, '加力就绪')
    ]) {
      await tester.pump(Duration(seconds: seconds));
      expect(tester.getTopLeft(find.text(label)), top);
      if (label == '加力启动') {
        expect(find.byTooltip('推力输出 50% · 剩余储量 100%'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('pauses in background and resumes without clearing history',
      (tester) async {
    await showPanel(tester, const Size(320, 640));
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 3));
    expect(plot(tester).lineBarsData.single.spots.last.y, 2200);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 1));
    expect(plot(tester).lineBarsData.single.spots.last.y, isNot(2200));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
