import 'package:fixnum/fixnum.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/personal_telemetry.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';

void main() {
  test('LIVE vital scales, localized place hierarchy, zero and absent groups',
      () {
    final frame = ActorFrame.fromBuffer(ActorFrame(
            state: ActorState(
                playerName: 'Pilot',
                locomotion: 1,
                uecBalance: Int64(4700000000),
                location: ActorLocation(hierarchy: [
                  LocationName(displayName: '斯坦顿'),
                  LocationName(id: 'hidden'),
                  LocationName(displayName: '微科技')
                ], jurisdiction: LocationName(displayName: '联合帝国'))),
            vitals: ActorVitals(
                health: Gauge(current: 100, max: 100),
                oxygen: Gauge(current: 1, max: 1),
                hunger: Gauge(current: 85.675, max: 100),
                thirst: Gauge(current: 58.13, max: 100),
                heartRate: 60,
                bodyTemperature: Gauge(current: 36.5, max: 100),
                gravity: 1,
                pressure: 1),
            environment: ActorEnvironment(
                externalTemperature: 21, breathableAtmosphere: true))
        .writeToBuffer());
    final a = PersonalReading.decode(frame);
    expect(a.activity, Activity.walking);
    expect(a.balance, 4700000000);
    expect(a.places, ['斯坦顿', '微科技']);
    expect(a.jurisdiction, '联合帝国');
    expect(a.armistice, false);
    expect(a.crime, 0);
    expect(a.food, closeTo(.85675, .0001));
    expect(a.water, closeTo(.5813, .0001));
    expect(a.oxygen, 1);
    expect(a.health, 1);
    expect(a.bodyTemp, 36.5);
    expect(a.pressure, 1013.25);
    expect(a.breathable, true);
    expect(a.radiation, 0);
    final missing = PersonalReading.decode(ActorFrame(
        vitals: ActorVitals(heartRate: double.nan, oxygen: Gauge(max: 0))));
    for (final value in [
      missing.heartRate,
      missing.oxygen,
      missing.armistice,
      missing.balance,
      missing.crime,
      missing.radiation,
      missing.breathable
    ]) {
      expect(value, isNull);
    }
  });
  test(
      'track sparse details by revision, server time, cancellation and reconnect',
      () {
    final tracker = PersonalTracker();
    PersonalReading read(int rev, int time, [ContractDetails? details]) =>
        tracker.observe(
            TelemetryStreamResponse(
                header: FrameHeader(gameTimeUnixMs: Int64(time)),
                actor: ActorFrame(
                    state: ActorState(
                        trackedContract: rev == 0
                            ? null
                            : ActorContract(revision: rev, details: details)))),
            time)!;
    final job = ContractDetails(
        title: '合约 A',
        giverName: '发布人 A',
        currentObjective: ContractObjective(text: '送达'),
        objectivesCompleted: 2,
        objectivesTotal: 3,
        endsAtUnixMs: Int64(60500));
    expect(read(1, 1000).updating, true);
    expect(read(1, 1200, job).mission!.secondsLeft, 60);
    final kept = read(1, 20500).mission!;
    expect(kept.title, '合约 A');
    expect(kept.objective, '送达');
    expect(kept.secondsLeft, 40);
    expect(read(1, 65500).mission!.secondsLeft, 0);
    expect(read(2, 65600).mission, isNull);
    expect(read(2, 65700, ContractDetails(title: 'B')).mission!.secondsLeft,
        isNull);
    expect(read(0, 65800).updating, false);
    expect(read(2, 65900).mission, isNull);
    read(2, 66000, job);
    tracker.clear();
    expect(read(2, 66100).updating, true);
  });

  test('death without actor, downed and respawn events are transient', () {
    final tracker = PersonalTracker();
    PersonalReading? event(int code, int ms) => tracker.observe(
        TelemetryStreamResponse(
            events: EventsFrame(events: [
          GameEvent(type: GameEvent_GameEventType.valueOf(code))
        ])),
        ms);
    expect(event(6, 0)?.notice, LifeNotice.downed);
    expect(event(2, 50)?.notice, LifeNotice.dead);
    expect(event(5, 100)?.notice, LifeNotice.respawn);
    expect(tracker.observe(TelemetryStreamResponse(), 5200), isNull);
  });

  testWidgets('live heart rate rounds to BPM and clears when missing',
      (tester) async {
    Future<void> render(double? rate) => tester.pumpWidget(MaterialApp(
        home: FlightPage(person: PersonalReading(heartRate: rate))));
    await render(59.99);
    expect(find.text('60 BPM'), findsOneWidget);
    await render(104.2);
    expect(find.text('104 BPM'), findsOneWidget);
    expect(find.text('60 BPM'), findsNothing);
    await render(null);
    expect(find.textContaining('BPM'), findsNothing);
    expect(find.text('心率'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('personal preview keeps the flight range without showing a chart',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [
      const Size(320, 568),
      const Size(393, 800),
      const Size(500, 900)
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MaterialApp(home: FlightPage()));
      await tester.tap(find.text('5分钟'));
      await tester.pump();
      await tester.tap(find.text('个人'));
      await tester.pump();
      expect(find.text('模拟中'), findsOneWidget);
      expect(find.text('1,286,400 aUEC'), findsOneWidget);
      expect(find.text('血氧'), findsOneWidget);
      expect(find.text('停火区'), findsOneWidget);
      expect(find.byType(LineChart), findsNothing);
      expect(find.text('76 BPM'), findsOneWidget);
      for (final range in ['30秒', '1分钟', '5分钟']) {
        expect(find.text(range), findsNothing);
      }
      await tester.drag(
          find.byType(SingleChildScrollView), const Offset(0, -550));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('2 / 3').hitTestable(), findsOneWidget);
      expect(find.text('00:29:59'), findsOneWidget);
      await tester.tap(find.text('飞行'));
      await tester.pump();
      expect(tester.widget<LineChart>(find.byType(LineChart)).data.maxX, 300);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets(
      'live actor alone uses no preview data, stale and long fields fit',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: FlightPage(
            person: PersonalReading(
                activity: Activity.eva,
                name: 'Pilot' * 20,
                places: ['Location' * 20],
                jurisdiction: 'Org' * 30,
                armistice: false,
                breathable: false,
                crime: 5,
                notice: LifeNotice.downed,
                mission: TrackedMission(
                    title: '合约' * 25,
                    giver: '组织' * 40,
                    objective: '任务目标' * 40,
                    completed: 0,
                    total: 1)),
            stale: true)));
    expect(find.text('数据已过期'), findsOneWidget);
    expect(find.text('已倒地'), findsOneWidget);
    expect(find.text('不可呼吸'), findsOneWidget);
    expect(find.textContaining('BPM'), findsNothing);
    expect(find.text('模拟中'), findsNothing);
    expect(find.text('Refuge'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
