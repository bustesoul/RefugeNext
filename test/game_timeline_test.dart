import 'dart:ui' show PointerDeviceKind;

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/game_timeline.dart';
import 'package:refuge_next/src/lan/personal_telemetry.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';

typedef Event = GameEvent_GameEventType;

void main() {
  late GameTimeline log;
  late PersonalTracker tracker;
  setUp(() {
    log = GameTimeline();
    tracker = PersonalTracker();
  });
  tearDown(() => log.dispose());

  void send(
      {ActorState? actor, VehicleState? ship, List<Event> events = const []}) {
    final frame = TelemetryStreamResponse(
        header: FrameHeader(gameTimeUnixMs: Int64(1820000000123)),
        actor: actor == null ? null : ActorFrame(state: actor),
        vehicle: ship == null ? null : VehicleFrame(state: ship),
        events: EventsFrame(events: events.map((e) => GameEvent(type: e))));
    log.observe(frame, tracker.observe(frame, 0));
  }

  List<TimelineKind> kinds() => List.generate(log.length, (i) => log[i].kind);

  test(
      'batch preserves native events in order with prior seat and frame timestamp',
      () {
    var changes = 0;
    log.addListener(() => changes++);
    send(
        actor: ActorState(crewRole: 1),
        ship: VehicleState(name: '海盗船'),
        events: [
          Event.GAME_EVENT_TYPE_ACTOR_SPAWN,
          Event.GAME_EVENT_TYPE_ACTOR_ENTER_SEAT,
        ]);
    send(events: [
      Event.GAME_EVENT_TYPE_ACTOR_LEAVE_SEAT,
      Event.GAME_EVENT_TYPE_ACTOR_DOWNED,
      Event.GAME_EVENT_TYPE_ACTOR_DEAD,
      Event.GAME_EVENT_TYPE_ACTOR_RESPAWN,
      Event.GAME_EVENT_TYPE_UNSPECIFIED,
    ]);
    expect(kinds(), [
      TimelineKind.respawn,
      TimelineKind.death,
      TimelineKind.downed,
      TimelineKind.leaveSeat,
      TimelineKind.enterSeat,
      TimelineKind.spawn
    ]);
    expect(kinds().every((k) => k.native), isTrue);
    expect(log[3].text, '离开海盗船驾驶席');
    expect(log[4].text, '进入海盗船驾驶席');
    expect(log[0].time.millisecondsSinceEpoch, 1820000000123);
    expect(changes, 2);
  });

  test(
      'record deltas once and suppress changes across gaps or character changes',
      () {
    final frame = TelemetryStreamResponse(
        actor: ActorFrame(state: ActorState(playerName: 'A')));
    const base = PersonalReading(
        balance: 0, crime: 0, places: ['甲'], armistice: false, pressure: 980);
    const next = PersonalReading(
        balance: 35000,
        crime: 1,
        places: ['乙'],
        armistice: true,
        pressure: 0,
        breathable: false);
    log.observe(frame, base);
    expect(log.length, 0);
    log.observe(frame, next);
    log.observe(frame, next);
    expect(kinds(), [
      TimelineKind.vacuum,
      TimelineKind.crime,
      TimelineKind.zone,
      TimelineKind.location,
      TimelineKind.credit
    ]);
    expect(log[4].text, '余额 +35,000 aUEC');
    log.observe(frame, const PersonalReading(balance: 0));
    expect(log[0].text, '余额 -35,000 aUEC');
    log.resetBaseline();
    log.observe(frame, next);
    send();
    log.observe(frame, base);
    expect(log.length, 6);
    send(actor: ActorState(playerName: 'B', uecBalance: Int64(100)));
    expect(log.length, 0);
  });

  test('pending revisions do not generate false tracking or completion events',
      () {
    void job(int revision, [String? id, int done = 0]) => send(
        actor: ActorState(
            trackedContract: ActorContract(
                revision: revision,
                details: id == null
                    ? null
                    : ContractDetails(
                        contractId: id,
                        title: '运输',
                        objectivesCompleted: done,
                        objectivesTotal: 3))));
    job(1);
    job(1, 'A');
    job(1);
    job(2);
    expect(log.length, 0);
    job(2, 'A', 1);
    expect(log[0].text, '运输 · 1/3');
    job(3, 'B');
    expect(log[0].text, '开始追踪 · 运输');
    job(0);
    job(0);
    expect(log[0].text, '停止追踪 · 运输');
    job(4);
    job(4, 'C');
    expect(log[0].text, '开始追踪 · 运输');
    expect(log.length, 4);
  });

  test(
      'vehicle changes and persistent alarms do not produce duplicate transitions',
      () {
    void fly(String name, bool active) => send(
            ship: VehicleState(
          name: name,
          flight: VehicleFlight(state: VehicleFlightState(isLanded: !active)),
          quantumTravel: VehicleQuantumTravel(
              destination: LocationName(displayName: '微科技'),
              state: active
                  ? QuantumTravelState.QUANTUM_TRAVEL_STATE_TRAVELING
                  : QuantumTravelState.QUANTUM_TRAVEL_STATE_IDLE),
          shields: VehicleShields(level: active ? 0 : 1),
          annunciators:
              VehicleAnnunciator(hit: active ? 5 : 1, misl: active ? 3 : 1),
        ));
    fly('A', false);
    fly('A', true);
    fly('A', true);
    expect(kinds(), [
      TimelineKind.shield,
      TimelineKind.missile,
      TimelineKind.hit,
      TimelineKind.quantum,
      TimelineKind.landing
    ]);
    expect(log[3].text, '开始跃迁 · 微科技');
    fly('A', false);
    expect(log[0].text, '跃迁结束');
    expect(log[1].text, '舰船降落');
    fly('B', true);
    send(ship: VehicleState(name: 'B'));
    fly('B', false);
    expect(log.length, 7);
  });

  test('all 18 kinds belong to the six event filters', () {
    const expected = {
      EventCategory.character: ['spawn', 'death', 'respawn', 'downed', 'crime'],
      EventCategory.balance: ['credit', 'debit'],
      EventCategory.mission: ['mission'],
      EventCategory.environment: ['location', 'zone', 'vacuum'],
      EventCategory.flight: ['enterSeat', 'leaveSeat', 'quantum', 'landing'],
      EventCategory.combat: ['hit', 'missile', 'shield'],
    };
    for (final category in EventCategory.values) {
      expect(
          TimelineKind.values
              .where((k) => k.category == category)
              .map((k) => k.name),
          unorderedEquals(expected[category]!));
    }
  });
  testWidgets(
      'recent three open the full scrollable simulation on a small screen',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: FlightPage()));
    await tester.tap(find.text('个人'));
    await tester.pump();
    await tester.ensureVisible(find.text('全部 6 条'));
    await tester.pump();
    expect(find.text('状态变化'), findsNothing);
    expect(find.text('余额 +35,000 aUEC'), findsOneWidget);
    expect(find.text('抵达新巴贝奇'), findsOneWidget);
    expect(find.text('开始跃迁'), findsOneWidget);
    expect(find.text('进入英仙座驾驶席'), findsNothing);
    expect(find.text('游戏推送'), findsNothing);
    await tester.tap(find.text('全部 6 条'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('游戏事件'), findsOneWidget);
    expect(find.text('游戏推送'), findsNothing);
    expect(find.text('状态变化'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('角色进入游戏').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('live sheet updates while open and clears on disconnect',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: FlightPage(
            person:
                const PersonalReading(name: 'A', activity: Activity.walking),
            timeline: log)));
    expect(find.text('暂无事件'), findsOneWidget);
    send(actor: ActorState(), events: [Event.GAME_EVENT_TYPE_ACTOR_SPAWN]);
    await tester.pump();
    await tester.tap(find.text('最近事件'));
    await tester.pumpAndSettle();
    final title = '很长的任务名称' * 15;
    send(
        actor: ActorState(
            trackedContract: ActorContract(
                revision: 1, details: ContractDetails(title: title))));
    await tester.pump();
    expect(find.text('共 2 条'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(ListView), matching: find.text('开始追踪 · $title')),
        findsOneWidget);
    log.clear();
    await tester.pump();
    expect(find.text('共 0 条'), findsOneWidget);
    expect(find.text('角色进入游戏'), findsNothing);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.text('游戏事件'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'multi-select updates live without changing the card, then resets on reopen',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        home: FlightPage(
            person:
                const PersonalReading(name: 'A', activity: Activity.walking),
            timeline: log)));
    void emit(Event event) => send(events: [event]);
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    emit(Event.GAME_EVENT_TYPE_ACTOR_SPAWN);
    await tester.pump();
    final card = find
        .ancestor(of: find.text('最近事件'), matching: find.byType(InkWell))
        .first;
    final one = tester.getSize(card).height;
    emit(Event.GAME_EVENT_TYPE_ACTOR_ENTER_SEAT);
    await tester.pump();
    expect(tester.getSize(card).height, greaterThan(one));
    await tap('最近事件');
    await tap('收支');
    expect(find.text('暂无符合条件的事件'), findsOneWidget);
    expect(find.text('0 / 2 条'), findsOneWidget);
    await tap('角色');
    expect(find.text('1 / 2 条'), findsOneWidget);
    emit(Event.GAME_EVENT_TYPE_ACTOR_LEAVE_SEAT);
    await tester.pump();
    expect(find.text('1 / 3 条'), findsOneWidget);
    emit(Event.GAME_EVENT_TYPE_ACTOR_DOWNED);
    await tester.pump();
    expect(find.text('2 / 4 条'), findsOneWidget);
    final list = find.byType(ListView);
    Finder row(String name) =>
        find.descendant(of: list, matching: find.text(name));
    expect(row('离开座位'), findsNothing);
    expect(tester.getTopLeft(row('角色倒地')).dy,
        lessThan(tester.getTopLeft(row('角色进入游戏')).dy));
    await tap('收支');
    await tap('角色');
    expect(find.text('共 4 条'), findsOneWidget);
    await tap('任务');
    await tap('全部');
    expect(find.text('共 4 条'), findsOneWidget);
    await tap('收支');
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.text('角色进入游戏'), findsNothing);
    expect(find.text('离开座位'), findsOneWidget);
    await tap('最近事件');
    expect(find.text('共 4 条'), findsOneWidget);
    expect(row('离开座位'), findsOneWidget);
    expect(find.text('游戏推送'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('mouse and touch reach the last filter on a narrow screen',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: FlightPage()));
    await tester.tap(find.text('个人'));
    await tester.pump();
    await tester.ensureVisible(find.text('全部 6 条'));
    await tester.pump();
    await tester.tap(find.text('全部 6 条'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.dragFrom(
        tester.getCenter(find.text('任务')), const Offset(-300, 0),
        kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('战斗'));
    await tester.pump();
    expect(find.text('0 / 6 条'), findsOneWidget);
    await tester.dragFrom(
        tester.getCenter(find.text('战斗')), const Offset(300, 0));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('全部'));
    await tester.pump();
    expect(find.text('共 6 条'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
