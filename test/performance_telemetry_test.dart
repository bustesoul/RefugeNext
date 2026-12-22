import 'package:fixnum/fixnum.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/flight_telemetry.dart';
import 'package:refuge_next/src/lan/game_telemetry.dart';
import 'package:refuge_next/src/lan/performance_telemetry.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';
import 'package:refuge_next/src/lan/tactical_telemetry.dart';

GameFrame stats({String shard = 'alpha', double? ping, double fps = 60}) =>
    GameFrame(
        state: 3,
        gameMode: 'SC_Default',
        debug: GameDebugInfo(
            shardId: shard,
            fps: fps,
            frameTimeMs: 16.6,
            universeTimeUnixMs:
                Int64(DateTime.utc(2956, 12, 19).millisecondsSinceEpoch),
            network: ping == null ? null : NetworkStats(pingMs: ping),
            server: ServerPerformance(fps: 29.5)));

void main() {
  test('one sample per second, bounded time ranges and shard reset', () {
    final h = PerformanceHistory();
    for (var i = 0; i <= 3100; i++) {
      h.observe(stats(fps: i / 10), i * 100);
    }
    expect(h.window(PerformanceMetric.fps, 300), hasLength(301));
    expect(h.window(PerformanceMetric.fps, 30).first, (0.0, 280.0));
    expect(h.window(PerformanceMetric.fps, 30).last, (30.0, 310.0));
    expect(h.shard, 'alpha');
    expect(h.universeTime, DateTime.utc(2956, 12, 19));
    h.observe(stats(shard: 'beta')..debug.shardName = 'Beta 1', 310010);
    expect(h.shard, 'Beta 1');
    expect(h.window(PerformanceMetric.server, 60).single, (60.0, 29.5));
    h.observe(GameFrame(menuOpen: true), 311000);
    expect(h.state, '暂停菜单');
    expect(h.window(PerformanceMetric.fps, 300), isEmpty);
    expect(h.debug, isNull);
    h.clear();
    expect(h.game, isNull);
  });
  test('network gaps and invalid samples never produce invented points', () {
    final h = PerformanceHistory();
    h.observe(stats(ping: 0), 0);
    h.observe(stats(), 1000);
    h.observe(stats(ping: double.nan), 2000);
    expect(h.window(PerformanceMetric.ping, 30).single, (28.0, 0.0));
    h.observe(stats(ping: 36), 3000);
    h.observe(stats(ping: 46), 8000);
    expect(h.window(PerformanceMetric.ping, 30).map((p) => p.$2),
        [0, null, 36, null, 46]);
  });
  test(
      'fuel and shield estimates require continuous readings in the right direction',
      () {
    final h = FlightHistory();
    for (int i = 0; i <= 10; i++) {
      h.add(i * 1000, 0,
          shield: .3 + i * .02, hydrogen: .6 - i * .01, quantum: .5);
      if (i < 8) expect(h.hydrogenBurn, isNull);
    }
    expect(h.hydrogenBurn!.fractionPerSecond, closeTo(.01, 1e-6));
    expect(h.hydrogenBurn!.secondsLeft, closeTo(50, 1));
    expect(h.quantumBurn, isNull);
    expect(h.shieldRecovery!.secondsLeft, closeTo(25, 1));
    h.add(11000, 0, shield: .1, hydrogen: .65);
    expect(h.shieldRecovery, isNull);
    expect(h.hydrogenBurn, isNull);
    h.add(15000, 0, shield: .2, hydrogen: .6);
    expect(h.shieldRecovery, isNull);
    expect(h.hydrogenBurn, isNull);
  });
  test('weapon settings, turret light and master mode decode independently',
      () {
    final message = TelemetryStreamResponse(
        weapons: WeaponsFrame(
            settings: WeaponsSettings(
                staggeredFire: true, fallbackConvergenceDistance: true)),
        turret: TurretFrame(lightAmplification: false),
        vehicle: VehicleFrame(
            state: VehicleState(masterMode: VehicleMasterModeState(mode: 1))));
    final frame = GameFlight.decode(
            TelemetryStreamResponse.fromBuffer(message.writeToBuffer()))!
        .frame;
    expect(frame.modeReady, false);
    expect(frame.tactical.settings.length, 7);
    expect(frame.tactical.settings[WeaponSetting.locked], false);
    expect(frame.tactical.settings[WeaponSetting.staggered], true);
    expect(frame.tactical.fallbackConvergence, true);
    expect(frame.tactical.turretNightVision, false);
    final absent = TacticalTelemetry.decode(TelemetryStreamResponse());
    expect(absent.turretNightVision, isNull);
    expect(absent.settings, isEmpty);
  });
  testWidgets(
      'game-only session can select performance and chart ranges with no pilot',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    final h = PerformanceHistory()..observe(GameFrame(), 0);
    Future<void> render() =>
        tester.pumpWidget(MaterialApp(home: FlightPage(performance: h)));
    await render();
    expect(find.text('暂无性能数据'), findsOneWidget);
    expect(find.text('请开启游戏遥测调试信息'), findsOneWidget);
    expect(find.byType(SelectableText), findsNothing);
    expect(find.text('模拟中'), findsNothing);
    expect(find.byType(LineChart), findsNothing);
    h.observe(stats(ping: 32), 1000);
    await render();
    for (final (label, range, seconds, value) in [
      ('延迟', '30秒', 30, 32.0),
      ('帧时间', '5分钟', 300, 16.6),
      ('服务器', '1分钟', 60, 29.5)
    ]) {
      await tester.tap(find.text(label).first);
      await tester.tap(find.text(range));
      await tester.pumpAndSettle();
      final chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.maxX, seconds);
      expect(
          chart.data.lineBarsData.single.spots.single.y, closeTo(value, 1e-3));
    }
    await tester.ensureVisible(find.text('丢包率'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
