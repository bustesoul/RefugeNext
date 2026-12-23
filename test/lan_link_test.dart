import 'dart:convert';
import 'package:fixnum/fixnum.dart';
import 'package:refuge_next/src/lan/dashboard_sync.dart';
import 'package:refuge_next/src/lan/config.dart';
import 'package:refuge_next/src/lan/dashboard_view.dart';
import 'package:refuge_next/src/lan/flight_telemetry.dart' show Reading;
import 'package:refuge_next/src/lan/game_connection.dart';
import 'package:refuge_next/src/lan/performance_telemetry.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';
import 'package:refuge_next/src/lan/system_controls.dart';
import 'game_connection_test.dart' show Processes, Config, Session;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/lan_link.dart';
import 'package:refuge_next/src/lan/lan_metrics.dart';

Future<void> until(bool Function() ok, LanLink pc, LanLink phone) async {
  for (var i = 0; i < 150; i++) {
    if (ok()) return;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  fail('${pc.status} / ${phone.status}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('manual pairing is limited to private IPv4 destinations', () {
    for (final ip in [
      '192.168.71.125',
      '172.16.0.1',
      '172.31.1.2',
      '10.0.0.5'
    ]) {
      expect(privateV4(ip), isTrue, reason: ip);
    }
    for (final ip in [
      '127.0.0.1',
      '::1',
      'example.org',
      '8.8.8.8',
      '172.32.0.1'
    ]) {
      expect(privateV4(ip), isFalse, reason: ip);
    }
  });

  test('duplicate and out-of-order messages never count as delivered', () {
    final acks = <int>[];
    final m = LanMetrics(false, (type, fields) {
      expect(type, 'ack');
      acks.add(fields['id']);
    });
    for (final id in [1, 1, 3, 2]) {
      m.receive({'type': 'text', 'id': id, 'body': '日蚀 / Eclipse 🚀'});
    }
    expect(acks, [1, 2]);
    expect(m.rx, 2);
    expect(m.errors, 2);
    expect(m.messages.first, contains('日蚀 / Eclipse 🚀'));
  });

  test('a full simulated flight is counted at the receiver', () {
    late final LanMetrics pc, phone;
    pc = LanMetrics(true, (type, p) => phone.receive({'type': type, ...p}));
    phone = LanMetrics(false, (type, p) => pc.receive({'type': type, ...p}));
    pc.startFlight();
    for (var i = 0; i < 6001; i++) {
      pc.tick();
    }
    expect(pc.received, 6000);
    expect(phone.received, 6000);
    expect(pc.frameErrors, 0);
    expect(pc.flying || phone.flying, isFalse);
  });

  test(
      'LAN TLS pairing requires two confirmations, rejects, delivers both directions and reconnects',
      () async {
    FlutterSecureStorage.setMockInitialValues({});
    final pc = LanLink(desktop: true, loopback: true);
    final phone = LanLink(desktop: false, loopback: true);
    addTearDown(pc.dispose);
    addTearDown(phone.dispose);
    await phone.start();
    await pc.start();
    await until(() => phone.devices.isNotEmpty, pc, phone);
    phone.select(phone.devices.first);
    await until(() => phone.code.isNotEmpty, pc, phone);
    expect(pc.code, phone.code);
    phone.confirm();
    expect(pc.connected, false);
    pc.reject();
    await until(() => phone.code.isEmpty, pc, phone);
    expect(phone.paired, false);
    phone.select('127.0.0.1');
    await until(() => phone.code.isNotEmpty, pc, phone);
    expect(pc.code, phone.code);
    pc.confirm();
    phone.confirm();
    await until(() => phone.connected && pc.connected, pc, phone);
    pc.metrics.burst();
    await until(
        () =>
            phone.metrics.acknowledged == 100 && pc.metrics.acknowledged == 100,
        pc,
        phone);
    expect(phone.metrics.errors + pc.metrics.errors, 0);
    pc.simulate();
    await until(() => pc.metrics.received >= 20, pc, phone);
    expect(phone.metrics.frameErrors, 0);
    pc.interrupt();
    await until(() => phone.connected && pc.connected, pc, phone);
    expect(pc.reconnectMs, lessThan(5000));
    phone.reject();
    await until(() => !pc.connected, pc, phone);
    phone.select('127.0.0.1');
    await until(() => phone.connected && pc.connected, pc, phone);
    expect(pc.reconnectMs, isNull);
    expect(phone.reconnectMs, isNull);
    await phone.forget();
    expect(phone.status, '已解除本机配对');
    await until(() => !pc.connected, pc, phone);
    expect(pc.paired, isTrue);
    expect(pc.invitation, isNotEmpty);
    phone.select('127.0.0.1');
    await until(() => phone.code.isNotEmpty, pc, phone);
    expect(phone.code, pc.code);
    expect(phone.connected || pc.connected, isFalse);
    phone.confirm();
    pc.confirm();
    await until(() => phone.connected && pc.connected, pc, phone);
    expect(pc.invitation, isEmpty);
  });

  for (final newPhone in [false, true]) {
    test(
        newPhone
            ? 'another phone can scan a paired desktop and replace the pairing'
            : 'returning from a different desktop requests a fresh code',
        () async {
      const store = FlutterSecureStorage();
      const pcKey = '${LanLink.storagePrefix}_pc';
      const phoneKey = '${LanLink.storagePrefix}_phone';
      FlutterSecureStorage.setMockInitialValues({});
      final pc = LanLink(desktop: true, loopback: true);
      final first = LanLink(desktop: false, loopback: true);
      addTearDown(pc.dispose);
      await pc.start();
      await first.start();
      first.select('127.0.0.1');
      await until(() => first.code.isNotEmpty, pc, first);
      first.confirm();
      pc.confirm();
      await until(() => first.connected && pc.connected, pc, first);
      final oldPc = (await store.read(key: pcKey))!;
      final oldPhone = jsonDecode((await store.read(key: phoneKey))!) as Packet;
      first.dispose();
      await until(() => !pc.connected, pc, first);
      if (newPhone) {
        await store.delete(key: phoneKey);
        await store.delete(key: '${phoneKey}_identity');
      } else {
        await store.write(
            key: phoneKey,
            value: jsonEncode({
              ...oldPhone,
              'pc': 'another-desktop',
              'token': 'another pairing',
            }));
      }
      final previous = await store.read(key: phoneKey);
      final phone = LanLink(desktop: false, loopback: true);
      addTearDown(phone.dispose);
      await phone.start();
      if (newPhone) expect(phone.scan(pc.invitation), isNull);
      await until(() => phone.code.isNotEmpty, pc, phone);
      expect(pc.code, matches(RegExp(r'^\d{6}$')));
      expect(phone.code, pc.code);
      expect(pc.invitation, isEmpty);
      pc.confirm();
      expect(pc.connected || phone.connected, isFalse);
      phone.reject();
      await until(() => pc.code.isEmpty, pc, phone);
      expect(await store.read(key: pcKey), oldPc);
      expect(await store.read(key: phoneKey), previous);
      expect(pc.invitation, isNotEmpty);

      phone.select('127.0.0.1');
      await until(() => phone.code.isNotEmpty, pc, phone);
      expect(phone.code, pc.code);
      phone.confirm();
      expect(pc.connected || phone.connected, isFalse);
      pc.confirm();
      await until(() => phone.connected && pc.connected, pc, phone);
      final saved = jsonDecode((await store.read(key: pcKey))!) as Packet;
      expect(saved['token'], isNot(oldPhone['token']));
      expect(saved['pin'] != oldPhone['pin'], newPhone);
      expect(jsonDecode((await store.read(key: phoneKey))!)['token'],
          saved['token']);
      pc.interrupt();
      await until(() => phone.connected && pc.connected, pc, phone);
      expect(phone.code, isEmpty);
      expect(pc.code, isEmpty);
    });
  }

  test('a saved phone can pair with a fresh desktop at the remembered IP',
      () async {
    const store = FlutterSecureStorage();
    const key = '${LanLink.storagePrefix}_phone';
    final oldPair = jsonEncode({
      'ip': '127.0.0.1',
      'pc': 'previousComputer',
      'token': 'previous token',
    });
    FlutterSecureStorage.setMockInitialValues({key: oldPair});
    final pc = LanLink(desktop: true, loopback: true);
    final phone = LanLink(desktop: false, loopback: true);
    addTearDown(pc.dispose);
    addTearDown(phone.dispose);
    await phone.start();
    await pc.start();
    await until(() => phone.code.isNotEmpty, pc, phone);
    expect(phone.code, pc.code);
    expect(phone.connected, isFalse);
    phone.reject();
    await until(() => pc.code.isEmpty, pc, phone);
    expect(await store.read(key: key), oldPair);

    final qr = pc.invitation;
    expect(phone.scan(qr), isNull);
    await until(() => phone.code.isNotEmpty, pc, phone);
    expect(phone.code, pc.code);
    phone.confirm();
    expect(await store.read(key: key), oldPair);
    pc.confirm();
    await until(() => phone.connected && pc.connected, pc, phone);
    final saved = jsonDecode((await store.read(key: key))!) as Packet;
    expect(saved['pc'], jsonDecode(qr)['pc']);
    expect(saved['token'], isNot('previous token'));
    phone.interrupt();
    await until(() => phone.connected && pc.connected, pc, phone);
    expect(phone.code, isEmpty);
  });

  test('changing only the desktop ID does not prevent automatic reconnect',
      () async {
    const store = FlutterSecureStorage();
    const key = '${LanLink.storagePrefix}_phone';
    FlutterSecureStorage.setMockInitialValues({});
    final pc = LanLink(desktop: true, loopback: true);
    final phone = LanLink(desktop: false, loopback: true);
    addTearDown(pc.dispose);

    await phone.start();
    await pc.start();
    phone.select('127.0.0.1');
    await until(() => phone.code.isNotEmpty, pc, phone);
    phone.confirm();
    pc.confirm();
    await until(() => phone.connected && pc.connected, pc, phone);
    final saved = jsonDecode((await store.read(key: key))!) as Packet;
    phone.dispose();
    await until(() => !pc.connected, pc, phone);
    await store.write(
        key: key, value: jsonEncode({...saved, 'pc': 'previousComputer'}));
    // Simulate the phone returning to the foreground with a stale ID.
    final resumed = LanLink(desktop: false, loopback: true);
    addTearDown(resumed.dispose);
    await resumed.start();
    await until(() => resumed.connected && pc.connected, pc, resumed);
    expect(resumed.code, isEmpty);
    expect(jsonDecode((await store.read(key: key))!), saved);
  });

  test(
      'dashboard QR, telemetry, events and controls ignore legacy view packets',
      () async {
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
    Future<void> emit(int n,
        {bool lights = false, bool pilot = true, bool event = false}) async {
      now = n * 200;
      session.frames.add(TelemetryStreamResponse(
          header: FrameHeader(sequence: Int64(n)),
          actor: ActorFrame(
              state: ActorState(
                  crewRole: pilot ? 1 : 0,
                  locomotion: pilot ? 3 : 1,
                  playerName: '测试',
                  operatorMode: n == 2 ? 5 : 3,
                  trackedContract: ActorContract(
                      revision: 1,
                      details: n == 1
                          ? ContractDetails(
                              title: '送货',
                              currentObjective: ContractObjective(text: '送达'))
                          : null),
                  uecBalance: Int64(100000000000))),
          game: GameFrame(state: 3, debug: GameDebugInfo(fps: 87.5)),
          weapons: WeaponsFrame(
              settings: WeaponsSettings(staggeredFire: true),
              weapons: [WeaponState(name: '主炮', readyToFire: true)],
              countermeasures: [Countermeasures(type: 1, amount: 22)]),
          events: event
              ? EventsFrame(
                  events: [GameEvent(type: GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_ENTER_SEAT)])
              : null,
          vehicle: VehicleFrame(
              state: VehicleState(
                  name: 'Corsair',
                  quantumTravel: VehicleQuantumTravel(
                      state: QuantumTravelState.QUANTUM_TRAVEL_STATE_TRAVELING,
                      destination: LocationName(
                          id: n < 5 ? 'a' : 'b',
                          displayName: n < 5 ? 'A' : 'B'),
                      etaSeconds: 40,
                      remainingDistanceM: 1e9 - n * 1e6),
                  lightsEnabled: lights,
                  flight: VehicleFlight(
                      instruments:
                          VehicleFlightInstruments(speed: n.toDouble(), radarAltitude: 515.5))))));
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    await emit(1, event: true);
    await emit(2);
    expect(game.timeline.length, greaterThan(0));
    await phone.start();
    await pc.start();
    final qr = pc.invitation;
    expect(qr, isNot(contains('good')));
    expect(
        phone.scan(jsonEncode(
            {...jsonDecode(qr) as Packet, 'refuge': gameCandidate ? 2 : 3})),
        contains('相同版本'));
    expect(phone.scan('https://example.invalid'), isNotNull);
    expect(
        phone.scan(jsonEncode({
          ...jsonDecode(qr) as Packet,
          'ips': ['8.8.8.8']
        })),
        isNotNull);
    expect(phone.scan(jsonEncode({...jsonDecode(qr) as Packet, 'until': 0})),
        isNotNull);
    expect(phone.scan(qr), isNull);
    await until(() => phone.code.isNotEmpty, pc, phone);
    expect(pc.code, phone.code);
    pc.confirm();
    expect(client.frames, 0);
    phone.confirm();
    await until(() => client.data.ready, pc, phone);
    expect(client.data.history.window(60), hasLength(1));
    expect(client.data.timeline.length, 0);
    expect(client.data.person?.balance, 100000000000);
    expect(client.data.person?.mission?.objective, '送达');
    client.rendered(client.frames);
    await until(() => host.displayP95 != null, pc, phone);
    expect(client.data.performance.debug?.fps, 87.5);
    expect(client.data.flight?.frame.speed, 2);
    final charts = client.data.history.overview;
    expect(charts.window(Reading.speed, 60), [(60.0, 2.0)]);
    expect(charts.window(Reading.fps, 60), [(60.0, 87.5)]);
    expect(charts.window(Reading.decoys, 60), [(60.0, 22.0)]);
    expect(game.history.overview.window(Reading.speed, 60).last.$2, 2);
    final f = client.data.flight!.frame;
    expect(f.tactical.mode, '导弹模式');
    expect(f.tactical.decoys, 22);
    expect(f.tactical.weapons?.single.ready, isTrue);
    expect(f.travel?.destination, 'A');
    expect(f.travel?.progress, game.flight.value!.frame.travel!.progress);
    expect(f.travel?.speeds?.window, hasLength(1));
    expect(client.data.flight?.frame.radarAltitude, 515.5);
    game.dashboardView.update(
        page: DashboardTab.performance,
        chart: PerformanceMetric.ping,
        performanceRange: 300);
    // Older paired clients may still have following enabled.
    phone.sendData({'kind': 'follow', 'enabled': true});
    phone.sendData({
      'kind': 'view',
      'enabled': true,
      'state': {'tab': 'flight', 'range': 30, 'performance': 60, 'chart': 'fps'}
    });
    await emit(3, event: true);
    await until(() => client.data.timeline.length == 1, pc, phone);
    expect(game.dashboardView.tab, DashboardTab.performance);
    expect(game.dashboardView.metric, PerformanceMetric.ping);
    expect(game.dashboardView.performanceSeconds, 300);
    expect(game.dashboardView.seconds, 60);
    final controls = client.data.controls;
    expect(controls.available(SystemControl.lights, false), isTrue);
    final pending = controls.request(SystemControl.lights, false);
    expect(await controls.request(SystemControl.lights, false), isNotNull);
    await until(() => session.sent.isNotEmpty, pc, phone);
    await emit(4, lights: true);
    expect(await pending, isNull);
    await until(
        () => controls.available(SystemControl.lights, true), pc, phone);
    final epoch = game.controls.epoch;
    await emit(5, pilot: false, lights: true);
    for (final action in ['system.lights', 'v_lights', 'system.engines']) {
      phone.sendData({
        'kind': 'command',
        'action': action,
        'current': true,
        'epoch': epoch,
        'id': client.frames,
        'seq': action.length + 100
      });
    }
    await until(
        () => !controls.available(SystemControl.lights, true), pc, phone);
    expect(session.sent, ['v_lights']);
    expect(client.data.flight!.frame.tactical.mode, '炮击模式');
    expect(client.data.flight!.frame.travel?.destination, 'B');
    expect(client.data.flight!.frame.travel?.speeds?.window, hasLength(1));
    expect(client.data.history.window(60).length, greaterThan(1));
    pc.interrupt();
    await until(() => !phone.connected, pc, phone);
    expect(client.data.ready, isFalse);
    await until(() => client.data.ready, pc, phone);
    expect(client.data.history.window(60), hasLength(1));
    expect(client.data.timeline.length, 0);
    expect(charts.window(Reading.speed, 60), hasLength(1));
    expect(game.dashboardView.tab, isNull); // Left the pilot seat.
    expect(game.dashboardView.performanceSeconds, 300);
    game.pause();
    await until(() => client.data.phase == GamePhase.paused, pc, phone);
    expect(charts.window(Reading.speed, 60), isEmpty);
    expect(client.data.ready, isFalse);
    expect(session.sent, ['v_lights']);
  });
}
