import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/dashboard_sync.dart';
import 'package:refuge_next/src/lan/game_connection.dart';
import 'package:refuge_next/src/lan/lan_link.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';

import 'game_connection_test.dart' show Processes, Config, Session;
import 'lan_link_test.dart' show until;

/// Run alone with --dart-define=LAN_SOAK_MINUTES=30.
void main() {
  const minutes = int.fromEnvironment('LAN_SOAK_MINUTES');
  TestWidgetsFlutterBinding.ensureInitialized();
  test('sustained 10 Hz LAN dashboard session', () async {
    FlutterSecureStorage.setMockInitialValues({});
    late Session session;
    var now = 0;
    final game = GameConnectionService(
        profiles: Config(),
        processes: Processes(),
        now: () => now,
        connect: (verify) => session = Session(verify));
    final pc = LanLink(desktop: true, loopback: true);
    final phone = LanLink(desktop: false, loopback: true);
    final host = DashboardSync(pc, game: game);
    final client = DashboardSync(phone);
    addTearDown(() {
      client.dispose();
      host.dispose();
      phone.dispose();
      pc.dispose();
      game.dispose();
    });
    game.start();
    await until(() => game.phase == GamePhase.waitingPlayer, pc, phone);
    await phone.start();
    await pc.start();
    await until(() => phone.devices.isNotEmpty, pc, phone);
    phone.select(phone.devices.first);
    await until(() => phone.code.isNotEmpty, pc, phone);
    expect(pc.code, phone.code);
    pc.confirm();
    phone.confirm();
    await until(() => phone.connected && pc.connected, pc, phone);
    final clock = Stopwatch()..start();
    final delays = <int>[];
    client.addListener(() {
      final frame = client.data.flight?.frame;
      if (frame != null) {
        delays.add(clock.elapsedMilliseconds - frame.speed!.round());
      }
    });
    final timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      now = timer.tick * 100;
      session.frames.add(TelemetryStreamResponse(
          header: FrameHeader(sequence: Int64(timer.tick)),
          actor: ActorFrame(
              state: ActorState(crewRole: 1, locomotion: 3, playerName: 'LAN')),
          game: GameFrame(state: 3, debug: GameDebugInfo(fps: 87.5)),
          vehicle: VehicleFrame(
              state: VehicleState(
                  name: 'Corsair',
                  lightsEnabled: true,
                  flight: VehicleFlight(
                      instruments: VehicleFlightInstruments(
                          speed: clock.elapsedMilliseconds.toDouble(),
                          radarAltitude: 515.5))))));
    });
    addTearDown(timer.cancel);
    for (int n = 1; n <= minutes; n++) {
      await Future<void>.delayed(const Duration(minutes: 1));
      expect(client.frames, greaterThan(500 * n));
      expect(pc.reconnectMs, isNull);
      final sorted = [...delays]..sort();
      final p95 = sorted[sorted.length * 95 ~/ 100];
      // ignore: avoid_print
      print(
          '$n min · ${client.frames} frames · p95 delivery $p95 ms · p95 RTT ${pc.metrics.p95} ms');
      expect(p95, lessThan(200));
      expect(pc.metrics.p95, lessThan(50));
    }
  },
      skip: minutes <= 0,
      timeout: const Timeout(Duration(minutes: minutes + 1)));
}
