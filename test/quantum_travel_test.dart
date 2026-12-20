import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/flight_telemetry.dart';
import 'package:refuge_next/src/lan/game_telemetry.dart';
import 'package:refuge_next/src/lan/quantum_travel.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';

VehicleQuantumTravel leg({double? eta, double? distance, String? name}) =>
    VehicleQuantumTravel(
        state: QuantumTravelState.QUANTUM_TRAVEL_STATE_TRAVELING,
        destination:
            name == null ? null : LocationName(id: name, displayName: name),
        etaSeconds: eta,
        remainingDistanceM: distance);

void main() {
  late QuantumTracker tracker;
  setUp(() => tracker = QuantumTracker());

  test('NAV by itself and SCM standby never hide the chart', () {
    final idle = VehicleQuantumTravel(
        state: QuantumTravelState.QUANTUM_TRAVEL_STATE_IDLE);
    expect(tracker.observe('A', idle, mode: 1), isNull);
    idle.spoolRatio = .3;
    expect(tracker.observe('A', idle, mode: 2), isNull);
    expect(tracker.observe('A', idle, mode: 1)?.phase, QuantumPhase.warming);
    idle.spoolRatio = 1;
    expect(tracker.observe('A', idle, mode: 1), isNull);
    idle.calibrationRatio = .5;
    expect(tracker.observe('A', idle, mode: 1)?.phase, QuantumPhase.aligning);
    idle.calibrationRatio = .9999;
    expect(tracker.observe('A', idle, mode: 1)?.phase, QuantumPhase.ready);
  });

  test('field 13 decodes independently of flight instruments', () {
    final state = VehicleState(quantumTravel: leg(eta: 20, name: '微科技'));
    expect(state.writeToBuffer().first, (13 << 3) | 2);
    final bytes = TelemetryStreamResponse(vehicle: VehicleFrame(state: state))
        .writeToBuffer();
    final f =
        GameFlight.decode(TelemetryStreamResponse.fromBuffer(bytes))!.frame;
    expect(f.travel?.destination, '微科技');
    expect(f.travel?.countdown, '00:20');
    expect(f.speed, isNull);
    expect(f.hydrogen, isNull);
    expect(f.quantum, isNull);
  });

  test(
      'time and distance use independent baselines and preserve localized names',
      () {
    QuantumReading read(VehicleQuantumTravel t) =>
        tracker.observe('A', t, now: DateTime(2026, 12, 19, 23, 59, 59))!;
    expect(read(leg(name: '微科技')).phase, QuantumPhase.accelerating);
    final start = read(leg(distance: 2e9, eta: 3600.25));
    expect(start.countdown, '01:00:01');
    expect(start.arrivalTime, '00:59:59');
    expect(start.distance, '2.00 Gm');
    expect(start.progress, 0);
    expect(start.destination, '微科技');
    expect(read(leg(eta: 4000)).progress, isNull);
    final near = read(leg(eta: 1000, distance: 500e6));
    expect(near.progress, .75);
    expect(near.distance, '500.00 Mm');
    expect(near.phase, QuantumPhase.approaching);
    final end = read(leg(eta: 400, distance: 2000));
    expect(end.phase, QuantumPhase.arriving);
    expect(end.distance, '2.00 km');
    final missing = read(leg(eta: double.nan, distance: -1));
    expect(missing.phase, QuantumPhase.traveling);
    expect(missing.countdown, '--');
    expect(missing.arrivalTime, '--');
    expect(missing.distance, '--');
    expect(read(leg(eta: 0, distance: 0)).countdown, '00:00');
    expect(
        read(VehicleQuantumTravel(
                state: QuantumTravelState.QUANTUM_TRAVEL_STATE_COOLDOWN))
            .phase,
        QuantumPhase.cooldown);
    expect(read(leg(eta: 20, distance: 15)).progress, 0);
  });

  test('a new target, ship, cancelled jump or absent drive clears the leg', () {
    tracker.observe('A', leg(name: 'a', distance: 100, eta: 100));
    for (final (ship, name) in [('A', 'b'), ('B', 'b')]) {
      final start =
          tracker.observe(ship, leg(name: name, distance: 10, eta: 2))!;
      expect(start.progress, 0);
      expect(start.phase, QuantumPhase.traveling);
      expect(tracker.observe(ship, leg(distance: 5))!.progress, .5);
    }
    for (final exit in [
      null,
      VehicleQuantumTravel(state: QuantumTravelState.QUANTUM_TRAVEL_STATE_IDLE),
      VehicleQuantumTravel(state: QuantumTravelState.QUANTUM_TRAVEL_STATE_OFF)
    ]) {
      expect(tracker.observe('B', exit), isNull);
      final next = tracker.observe('B', leg(distance: 2))!;
      expect(next.destination, isNull);
      expect(next.progress, 0);
      tracker.observe('B', leg(name: 'b', distance: 1));
    }
  });

  test('distance deltas follow deceleration and ignore ETA changes', () {
    var ms = 0;
    tracker = QuantumTracker(clock: () => ms);
    QuantumSpeedHistory sample(int at, double meters) {
      ms = at;
      return tracker.observe('A', leg(distance: meters, eta: 10))!.speeds!;
    }

    // Interpolate between the final three display readings on the Perseus.
    expect(sample(0, 339.19e6).current, isNull);
    for (int i = 1; i <= 32; i++) {
      sample(i * 250, 339.19e6 - (339.19e6 - 42.92e6) * i / 32);
    }
    final first = sample(8000, 42.92e6);
    expect(first.current, closeTo(37.03375, 1e-6));
    for (int i = 1; i <= 12; i++) {
      sample(8000 + i * 250, 42.92e6 - (42.92e6 - 4.95e6) * i / 12);
    }
    expect(first.current, closeTo(12.656667, 1e-5));
    expect(first.window.last.$1, first.seconds);
    expect(first.window.first.$2, greaterThan(first.window.last.$2!));
  });

  test('one noisy distance sample is damped in both the readout and plot', () {
    var ms = 0;
    tracker = QuantumTracker(clock: () => ms);
    final speeds = <double>[];
    for (; ms <= 4000; ms += 250) {
      // 200 Mm/s, with one reading off by 8 Mm at the two-second mark.
      final distance = 1e9 - ms * 200000 + (ms == 2000 ? 8e6 : 0);
      final history = tracker.observe('A', leg(distance: distance))!.speeds!;
      if (history.current != null) {
        expect(history.window.last.$2, history.current);
        speeds.add(history.current!);
      }
    }
    // The unsmoothed one-second differences would reach 192 and 208.
    expect(speeds, everyElement(inInclusiveRange(196, 204)));
    expect(speeds, containsAll([196.0, 204.0]));
    expect(speeds.last, 200);
  });

  test('sparse samples bypass smoothing and resume without older speeds', () {
    var ms = 0;
    tracker = QuantumTracker(clock: () => ms);
    double? sample(int at, double meters) {
      ms = at;
      return tracker.observe('A', leg(distance: meters))!.speeds!.current;
    }

    expect(sample(0, 1e9), isNull);
    expect(sample(250, 950e6), 200);
    expect(sample(500, 900e6), 200);
    expect(sample(1500, 800e6), 100);
    expect(sample(1750, 775e6), 100);
  });

  test('duplicates, gaps and reroutes do not create fictitious speed', () {
    var ms = 0;
    tracker = QuantumTracker(clock: () => ms);
    QuantumSpeedHistory read(int at, double? distance, {String name = 'a'}) {
      ms = at;
      return tracker.observe('A', leg(distance: distance, name: name))!.speeds!;
    }

    expect(read(0, 1e9).current, isNull);
    expect(read(500, 900e6).current, 200);
    expect(read(600, 900e6).current, 200);
    expect(read(1000, null).current, isNull);
    expect(read(1100, 800e6).current, isNull);
    final h = read(1600, 750e6);
    expect(h.current, 100);
    expect(h.window.map((p) => p.$2), [200.0, null, 100.0]);
    expect(read(2100, 850e6).current, isNull);
    expect(read(2600, 800e6).current, 100);
    expect(read(5600, 500e6).current, isNull);
    expect(read(6100, 450e6).current, 100);
    expect(read(6600, 420e6, name: 'b').window, isEmpty);
    expect(read(7100, 360e6, name: 'b').current, 120);
    tracker.clear();
    expect(read(7600, 80e6, name: 'b').current, isNull);
  });

  test('a long jump retains only the most recent five minutes', () {
    var ms = 0;
    tracker = QuantumTracker(clock: () => ms);
    late QuantumSpeedHistory h;
    for (; ms <= 600000; ms += 250) {
      h = tracker.observe('A', leg(distance: 100e9 - ms * 100000))!.speeds!;
    }
    expect(h.current, 100);
    expect(h.seconds, 300);
    expect(h.window.length, 1201);
    expect(h.window.first.$1, 0);
    expect(h.window.last.$1, 300);
  });

  testWidgets('compact demo travels, cools down and restores range and boost',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: FlightPage()));
    await tester.tap(find.text('30秒'));
    await tester.pump();
    for (final (seconds, label) in [
      (82, '引擎预热'),
      (4, '目标校准'),
      (3, '跃迁就绪'),
      (1, '量子加速中'),
      (6, '航行中'),
      (14, '接近目的地'),
      (4, '即将抵达')
    ]) {
      await tester.pump(Duration(seconds: seconds));
      expect(find.text('微科技'), findsOneWidget);
      expect(find.text(label), findsWidgets);
      final flying = ['量子加速中', '航行中', '接近目的地', '即将抵达'].contains(label);
      expect(find.text('跃迁速度'), flying ? findsOneWidget : findsNothing);
      expect(find.text('峰值过载'), flying ? findsNothing : findsOneWidget);
      expect(find.text('护盾'), findsOneWidget);
      if (flying && label != '量子加速中') {
        final curve = tester.widget<LineChart>(find.byType(LineChart)).data;
        final points = curve.lineBarsData.single.spots;
        expect(points.length, greaterThan(2));
        expect(points.last.x, curve.maxX);
        expect(find.text('估算'), findsNothing);
        expect(find.text(points.last.y.toStringAsFixed(2)), findsOneWidget);
        final fraction = points.last.y / QuantumSpeedHistory.lightSpeed;
        expect(find.textContaining('${fraction.toStringAsFixed(3)} c'),
            findsOneWidget);
        if (label == '即将抵达') {
          expect(points.last.y, lessThan(120));
          expect(points.any((p) => p.y > 260), isTrue);
        }
      } else {
        expect(find.byType(LineChart), findsNothing);
      }
      expect(find.text('量子燃料'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    }
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('量子引擎冷却'), findsOneWidget);
    expect(tester.widget<LineChart>(find.byType(LineChart)).data.maxX, 30);
    expect(find.text('恢复中'), findsOneWidget);
    expect(find.text('跃迁速度'), findsNothing);
    expect(find.text('峰值过载'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('离地高度'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a positive distance never rounds up to 100 percent',
      (tester) async {
    tracker.observe('A', leg(distance: 12.5e9, eta: 500));
    final history = FlightHistory();
    for (final m in [350000.0, 0.0]) {
      final live = GameFlight.decode(
          TelemetryStreamResponse(
              vehicle: VehicleFrame(
                  state: VehicleState(
                      className: 'A',
                      quantumTravel: leg(distance: m, eta: m == 0 ? 0 : 23)))),
          tracker: tracker)!;
      await tester.pumpWidget(
          MaterialApp(home: FlightPage(live: live, history: history)));
      expect(find.text(m == 0 ? '100%' : '99%'), findsOneWidget);
    }
  });

  testWidgets('long target and missing instruments fit a small live window',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 550));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final live = GameFlight.decode(TelemetryStreamResponse(
        vehicle: VehicleFrame(
            state: VehicleState(
                quantumTravel: leg(
                    name: '微科技 · 新巴贝奇星际太空港 ' * 4,
                    eta: 5411,
                    distance: 80e9)))))!;
    await tester.pumpWidget(MaterialApp(
        home: FlightPage(live: live, history: FlightHistory(), stale: true)));
    expect(find.text('01:30:11'), findsOneWidget);
    expect(find.text('80.00 Gm'), findsOneWidget);
    expect(find.text('--'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
