import 'dart:async';
import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:refuge_next/src/lan/config.dart';
import 'package:refuge_next/src/lan/dashboard_view.dart';
import 'package:refuge_next/src/lan/game_connection.dart';
import 'package:refuge_next/src/lan/system_controls.dart';
import 'package:refuge_next/src/lan/tactical_telemetry.dart';
import 'package:refuge_next/src/lan/game_page.dart';
import 'package:refuge_next/src/lan/lan_page.dart' show GameConnectionCard;
import 'package:refuge_next/src/lan/game_process.dart';
import 'package:refuge_next/src/lan/performance_telemetry.dart';
import 'package:refuge_next/src/lan/game_telemetry.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pbgrpc.dart';

GameProcess process({String? image, int birth = 100}) =>
    (pid: 5, birth: birth, image: image, name: 'StarCitizen.exe');

class Profiles extends GamePassphraseService {
  Profiles(this.root);
  final String root;
  @override
  Future<List<String>> locations() async => [root];
}

class Config extends GamePassphraseService {
  String? value = 'good';
  bool needsDirectory = false;
  int reads = 0;
  @override
  Future<GameProfile> read(GameProcess game, String? selected) async {
    reads++;
    if (needsDirectory && selected == null) {
      return (directory: null, secret: null);
    }
    return (directory: selected ?? 'LIVE', secret: value);
  }
}

class Processes extends GameProcessService {
  GameProcess? current = process();
  bool listening = true;
  bool verified = true;
  @override
  Future<GameDiscovery> inspect([int clientPort = 0]) async => (
        game: clientPort == 0 || verified ? current : null,
        listening: listening
      );
}

class Session implements GameTelemetry {
  Session(this.verify, {this.actionError});
  final VerifySocket verify;
  final GrpcError? actionError;
  final frames = StreamController<TelemetryStreamResponse>();
  bool closed = false;
  @override
  Future<Set<String>> authenticate(String passphrase) async {
    if (!await verify(12345)) throw GrpcError.unavailable();
    if (passphrase != 'good') throw GrpcError.unauthenticated(passphrase);
    if (actionError case final error?) throw error;
    return {'v_lights'};
  }

  final sent = <String>[];
  @override
  Future<TriggerGameActionStatus> trigger(
      String passphrase, String action) async {
    expect(passphrase, 'good');
    sent.add(action);
    return TriggerGameActionStatus.TRIGGER_GAME_ACTION_STATUS_OK;
  }

  @override
  Stream<TelemetryStreamResponse> watch(String passphrase) => frames.stream;
  @override
  Future<void> close() async {
    closed = true;
    unawaited(frames.close());
  }

  void emit(int sequence, {double? radar, double? altitude}) =>
      frames.add(TelemetryStreamResponse(
        header: FrameHeader(sequence: Int64(sequence)),
        vehicle: VehicleFrame(
            state: VehicleState(
                className: 'Corsair',
                flight: VehicleFlight(
                    instruments: VehicleFlightInstruments(
                        speed: 12, radarAltitude: radar, altitude: altitude)))),
      ));
}

void main() {
  testWidgets('startup reads profiles only after opt-in and remembers pause',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final profiles = Config();
    GameConnectionService service() => GameConnectionService(
        processes: Processes(), profiles: profiles, connect: Session.new);
    final first = service();
    await first.restore();
    await tester.pump();
    expect(first.paused, !lanTest);
    expect(profiles.reads, lanTest ? 1 : 0);
    if (!gameCandidate) {
      first.dispose();
      return;
    }
    expect(first.hasChosen, isFalse);
    await first.setEnabled(true);
    await tester.pump();
    expect(profiles.reads, 1);
    first.dispose();
    final second = service();
    await second.restore();
    await tester.pump();
    expect(second.paused, isFalse);
    expect(profiles.reads, 2);
    await second.setEnabled(false);
    second.dispose();
    final third = service();
    await third.restore();
    await tester.pump();
    expect(third.hasChosen, isTrue);
    expect(third.paused, isTrue);
    expect(profiles.reads, 2);
    third.dispose();
  });

  test(
      'prefer active image and newest valid profile, decode XML and refuse ambiguous fallback',
      () async {
    final dir = await Directory.systemTemp.createTemp('refuge-profile-');
    addTearDown(() => dir.delete(recursive: true));
    final profiles = Profiles(dir.path);
    Future<String> create(
        String channel, String client, String value, int order) async {
      final exe = File('${dir.path}/$channel/Bin64/StarCitizen.exe');
      await exe.create(recursive: true);
      final xml = File(
          '${dir.path}/$channel/USER/Client/$client/Profiles/default/attributes.xml');
      await xml.create(recursive: true);
      await xml.writeAsString(value);
      await xml.setLastModified(DateTime(2026, 1, order));
      return exe.path;
    }

    String attr(String value) =>
        '<root><Attr name="Other" value="x"/><Attr name="GameTelemetryPassphrase" value="$value"/></root>';
    await create('LIVE', 'one', attr('live'), 10);
    expect((await profiles.read(process(), null)).secret, 'live');
    final image = await create('PTU', 'old', attr('old'), 1);
    await create('PTU', 'new', attr('a&amp;b'), 2);
    await create('PTU', 'invalid', attr('中文'), 3);
    await create('PTU', 'broken', '<invalid', 4);
    expect((await profiles.read(process(), null)).directory, isNull);
    expect((await profiles.read(process(), '${dir.path}/LIVE')).secret, 'live');
    expect((await profiles.read(process(image: image), null)).secret, 'a&b');
    final custom = await create('Custom', 'empty', attr(''), 5);
    expect((await profiles.read(process(image: custom), null)).secret, isNull);
  });

  late Processes processes;
  late Config config;
  late GameConnectionService game;
  late List<Session> sessions;
  GrpcError? actionError;
  int now = 0;
  setUp(() {
    now = 0;
    processes = Processes();
    config = Config();
    actionError = null;
    sessions = [];
    game = GameConnectionService(
        processes: processes,
        profiles: config,
        now: () => now,
        connect: (verify) {
          final session = Session(verify, actionError: actionError);
          sessions.add(session);
          return session;
        });
  });
  tearDown(() => game.dispose());

  testWidgets(
      'performance works before spawning, survives seats, clears on pause',
      (tester) async {
    game.start();
    await tester.pump();
    Future<void> emit(int n, {bool pilot = false, bool menu = false}) async {
      now = 1000 * n;
      sessions.single.frames.add(TelemetryStreamResponse(
          header: FrameHeader(sequence: Int64(n)),
          game: GameFrame(
              state: 3,
              menuOpen: menu,
              debug: GameDebugInfo(fps: n.toDouble())),
          actor: pilot
              ? ActorFrame(state: ActorState(crewRole: 1, locomotion: 3))
              : null,
          vehicle: pilot
              ? VehicleFrame(
                  state: VehicleState(name: 'A', lightsEnabled: false))
              : null));
      await tester.pump();
    }

    await emit(1);
    expect(game.phase, GamePhase.live);
    expect(game.person.value, isNull);
    expect(game.flight.value, isNull);
    await emit(2, pilot: true);
    expect(game.controls.available(SystemControl.lights, false), isTrue);
    await emit(3, pilot: true, menu: true);
    expect(game.controls.available(SystemControl.lights, false), isFalse);
    await emit(4);
    expect(game.performance.window(PerformanceMetric.fps, 60).map((p) => p.$2),
        [1, 2, 3, 4]);
    game.pause();
    expect(game.performance.game, isNull);
    expect(game.performance.window(PerformanceMetric.fps, 60), isEmpty);
  });

  testWidgets('controls consume unthrottled frames and stop on stale and pause',
      (tester) async {
    game.start();
    await tester.pump();
    Future<void> emit(int seq, bool lights) async {
      now = seq * 10;
      sessions.single.frames.add(TelemetryStreamResponse(
          header: FrameHeader(sequence: Int64(seq)),
          actor: ActorFrame(state: ActorState(crewRole: 1, locomotion: 3)),
          vehicle: VehicleFrame(
              state: VehicleState(name: 'A', lightsEnabled: lights))));
      await tester.pump();
    }

    await emit(1, false);
    const lamp = SystemControl.lights;
    expect(game.controls.available(lamp, false), isTrue);
    final request = game.controls.request(lamp, false);
    await emit(1, true);
    expect(game.controls.busy(lamp), isTrue);
    await emit(2, true);
    expect(await request, isNull);
    expect(game.flight.value!.frame.systems!.lights, isTrue);
    expect(game.controls.busy(lamp), isFalse);
    await emit(3, false);
    await tester.pump(const Duration(seconds: 5));
    expect(game.controls.available(lamp, false), isFalse);
    await emit(4, false);
    expect(game.controls.available(lamp, false), isTrue);
    final second = game.controls.request(lamp, false);
    game.pause();
    expect(await second, isNull);
    expect(game.controls.available(lamp, false), isFalse);
    expect(sessions.single.sent, ['v_lights', 'v_lights']);
  });

  testWidgets('timeline processes unique frames before display throttling',
      (tester) async {
    game.start();
    await tester.pump();
    Future<void> emit(int seq, int amount) async {
      sessions.single.frames.add(TelemetryStreamResponse(
          header: FrameHeader(sequence: Int64(seq)),
          actor: ActorFrame(
              state: ActorState(playerName: 'A', uecBalance: Int64(amount)))));
      await tester.pump();
    }

    await emit(1, 0);
    now = 10;
    await emit(2, 50);
    await emit(2, 900);
    expect(game.person.value!.balance, 0);
    expect(game.timeline.length, 1);
    expect(game.timeline[0].text, '余额 +50 aUEC');
    await tester.pump(const Duration(seconds: 6));
    expect(game.phase, GamePhase.stale);
    await emit(3, 200);
    expect(game.timeline.length, 1);
    game.pause();
    expect(game.timeline.length, 0);
  });

  testWidgets('a frame with only a timestamp has no deduplication key',
      (tester) async {
    game.start();
    await tester.pump();
    for (final amount in [0, 10, 15]) {
      sessions.single.frames.add(TelemetryStreamResponse(
          header: FrameHeader(gameTimeUnixMs: Int64(1000 + amount)),
          actor: ActorFrame(state: ActorState(uecBalance: Int64(amount)))));
      await tester.pump();
    }
    expect(game.timeline.length, 2);
    expect(game.timeline[0].text, '余额 +5 aUEC');
    game.pause();
  });

  testWidgets(
      'short alerts bypass chart throttling and a new ship clears shield history',
      (tester) async {
    game.start();
    await tester.pump();
    Future<void> emit(int seq, int missile, {String ship = 'A'}) async {
      now = seq * 20;
      sessions.single.frames.add(TelemetryStreamResponse(
        header: FrameHeader(sequence: Int64(seq)),
        vehicle: VehicleFrame(
            state: VehicleState(
          name: ship,
          annunciators: VehicleAnnunciator(misl: missile),
          shields: VehicleShields(level: .5),
          flight:
              VehicleFlight(instruments: VehicleFlightInstruments(speed: 10)),
        )),
      ));
      await tester.pump();
    }

    await emit(1, 1);
    await emit(2, 1);
    expect(game.history.shieldWindow(30), hasLength(1));
    await emit(3, 6);
    expect(game.flight.value!.frame.tactical.signals[Indicator.missile],
        Signal.major);
    await emit(4, 1);
    expect(game.flight.value!.frame.tactical.signals[Indicator.missile],
        Signal.nominal);
    await emit(5, 1, ship: 'B');
    expect(game.history.shieldWindow(30), [(30.0, .5)]);
    game.pause();
    expect(game.history.shieldWindow(30), isEmpty);
  });

  testWidgets(
      'live session tracks radar, sea level and speed even with the page closed',
      (tester) async {
    game.start();
    await tester.pump();
    final session = sessions.single;
    session.emit(1, radar: 6001, altitude: 7100);
    await tester.pump();
    expect(game.history.window(300).last.$2, 12);
    now = 1000;
    session.emit(2, radar: 6000, altitude: 7000);
    await tester.pump();
    expect(game.history.window(300), [(299.0, 6001.0), (300.0, 6000.0)]);
    now = 2000;
    session.emit(3, altitude: 5600);
    await tester.pump();
    expect(game.history.window(300),
        [(298.0, 7100.0), (299.0, 7000.0), (300.0, 5600.0)]);
    now = 302000;
    session.emit(4, altitude: 6100);
    await tester.pump();
    expect(game.history.window(300), [(0.0, 12.0), (300.0, 12.0)]);
    game.pause();
  });

  testWidgets(
      'quantum frames survive missing instruments, freeze and reset on reconnect',
      (tester) async {
    Future<void> emit(int seq, double distance) async {
      sessions.last.frames.add(TelemetryStreamResponse(
          header: FrameHeader(sequence: Int64(seq)),
          vehicle: VehicleFrame(
              state: VehicleState(
                  className: 'Corsair',
                  quantumTravel: VehicleQuantumTravel(
                      state: QuantumTravelState.QUANTUM_TRAVEL_STATE_TRAVELING,
                      etaSeconds: distance,
                      remainingDistanceM: distance * 1e6)))));
      await tester.pump();
    }

    game.start();
    await tester.pump();
    sessions.single.emit(1);
    await tester.pump();
    now = 10;
    await emit(2, 100);
    expect(game.phase, GamePhase.live);
    expect(game.flight.value!.frame.travel!.progress, 0);
    now = 110;
    await emit(3, 60);
    final last = game.flight.value!.frame.travel!;
    expect(last.progress, closeTo(.4, .001));
    await emit(3, 40);
    await tester.pump(const Duration(seconds: 5));
    expect(game.phase, GamePhase.stale);
    expect(game.flight.value!.frame.travel, same(last));
    game.pause();
    game.start();
    await tester.pump();
    expect(sessions, hasLength(2));
    await emit(1, 40);
    expect(game.flight.value!.frame.travel!.progress, 0);
    now = 150;
    sessions.last.emit(2);
    await tester.pump();
    expect(game.flight.value!.frame.travel, isNull);
    game.pause();
  });

  testWidgets(
      'personal dashboard follows seats, respects manual choice and retains sparse jobs',
      (tester) async {
    game.start();
    await tester.pump();
    await tester.pumpWidget(MaterialApp(home: GamePage(service: game)));
    int seq = 0;
    Future<void> emit(int motion, int role,
        {bool details = false, int ms = 150}) async {
      now += ms;
      sessions.last.frames.add(TelemetryStreamResponse(
          header: FrameHeader(
              sequence: Int64(++seq), gameTimeUnixMs: Int64(10000 + now)),
          vehicle: role == 1 || role == 2
              ? VehicleFrame(
                  state: VehicleState(
                      name: 'Ship',
                      flight: VehicleFlight(
                          instruments: VehicleFlightInstruments(speed: 35))))
              : null,
          weapons: role == 1 || role == 2
              ? WeaponsFrame(weapons: [WeaponState(name: 'Gun')])
              : null,
          actor: ActorFrame(
              vitals: ActorVitals(heartRate: 70 + seq.toDouble()),
              state: ActorState(
                  locomotion: motion,
                  crewRole: role,
                  playerName: 'Tester',
                  trackedContract: ActorContract(
                      revision: 1,
                      details:
                          details ? ContractDetails(title: '合约详情') : null)))));
      await tester.idle();
      await tester.pump();
    }

    await emit(1, 0);
    expect(game.phase, GamePhase.live);
    expect(game.flight.value, isNull);
    expect(find.text('步行'), findsOneWidget);
    expect(find.text('更新中'), findsOneWidget);
    await emit(1, 0, details: true, ms: 10);
    expect(find.text('合约详情'), findsOneWidget);
    await emit(2, 0);
    expect(find.text('EVA'), findsOneWidget);
    await tester.tap(find.text('飞行'));
    await tester.pump();
    expect(find.text('心率'), findsOneWidget);
    await emit(3, 1);
    expect(find.text('航速'), findsOneWidget);
    await tester.tap(find.text('个人'));
    await tester.pump();
    await emit(3, 1);
    expect(find.text('合约详情'), findsOneWidget);
    await emit(3, 2);
    expect(find.text('战术监测'), findsOneWidget);
    await emit(3, 3);
    expect(find.text('乘员'), findsOneWidget);
    await emit(3, 1);
    await emit(1, 0);
    expect(find.text('步行'), findsOneWidget);
    expect(game.history.window(60), isEmpty);
    expect(find.text('${70 + seq} BPM'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('数据已过期'), findsOneWidget);
    await emit(1, 0, ms: 5500);
    expect(find.text('实时'), findsOneWidget);
    sessions.last.frames.addError(GrpcError.unavailable());
    await tester.pump();
    expect(game.person.value, isNull);
    await tester.pump(const Duration(seconds: 3));
    await emit(1, 0);
    expect(find.text('更新中'), findsOneWidget);
    expect(find.text('合约详情'), findsNothing);
    game.pause();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Windows overview survives seat changes and a new game session',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    game.start();
    await tester.pump();
    game.dashboardView.update(page: DashboardTab.overview);
    for (final role in [1, 2, 0]) {
      sessions.last.frames.add(TelemetryStreamResponse(
          header: FrameHeader(sequence: Int64(role + 1)),
          actor: ActorFrame(
              state: ActorState(
                  playerName: 'Tester',
                  crewRole: role,
                  locomotion: role == 0 ? 1 : 3))));
      await tester.pump();
      expect(game.phase, GamePhase.live);
      expect(game.dashboardView.tab, DashboardTab.overview);
    }
    game.pause();
    game.start();
    await tester.pump();
    sessions.last.emit(5);
    await tester.pump();
    expect(game.dashboardView.tab, DashboardTab.overview);
    game.dashboardView.update(page: DashboardTab.performance);
    game.pause();
    expect(game.dashboardView.tab, isNull);
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Windows shows the telemetry guide only while waiting for the service',
      (tester) async {
    processes
      ..current = null
      ..listening = false;
    game.start();
    final menu = MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(body: GameConnectionCard(service: game)));
    await tester.pumpWidget(menu);
    expect(find.byType(TelemetryGuide), findsNothing);
    processes.current = process();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('开启游戏遥测'), findsOneWidget);
    expect(find.textContaining('通讯、面部捕捉、VR & 头部追踪'), findsOneWidget);
    expect(find.textContaining('最底部'), findsOneWidget);
    expect(find.text('是'), findsNWidgets(3));
    expect(find.text('查看连接状态'), findsOneWidget);
    await tester.pumpWidget(MaterialApp(home: GamePage(service: game)));
    await tester.pumpAndSettle();
    expect(find.byType(TelemetryGuide), findsOneWidget);
    expect(find.textContaining('Comms, FOIP'), findsNothing);
    processes.listening = true;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(game.phase, GamePhase.waitingPlayer);
    expect(find.byType(TelemetryGuide), findsNothing);
    await tester.pumpWidget(menu);
    expect(find.byType(TelemetryGuide), findsNothing);
    game.pause();
  });

  testWidgets('waits for game and verified listener before reading profile',
      (tester) async {
    processes
      ..current = null
      ..listening = false;
    game
      ..start()
      ..start();
    await tester.pump();
    expect(game.phase, GamePhase.waitingGame);
    processes.listening = true;
    await tester.pump(const Duration(seconds: 3));
    expect(game.phase, GamePhase.unverified);
    expect(sessions, isEmpty);
    processes
      ..current = process()
      ..listening = false;
    await tester.pump(const Duration(seconds: 3));
    expect(game.phase, GamePhase.waitingService);
    expect(config.reads, 0);
    processes.listening = true;
    await tester.pump(const Duration(seconds: 2));
    expect(game.phase, GamePhase.waitingPlayer);
    await tester.pump(const Duration(seconds: 15));
    expect(game.phase, GamePhase.waitingPlayer);
    expect(sessions, hasLength(1));
    game.pause();
  });

  testWidgets('tray monitors successive games without opening a dashboard',
      (tester) async {
    processes
      ..current = null
      ..listening = false;
    game.start();
    await tester.pump();
    expect(config.reads, 0);
    processes
      ..current = process()
      ..listening = true;
    await tester.pump(const Duration(seconds: 3));
    sessions.single.emit(1);
    await tester.pump();
    expect(game.phase, GamePhase.live);

    processes
      ..current = null
      ..listening = false;
    await tester.pump(const Duration(seconds: 3));
    expect(game.phase, GamePhase.waitingGame);
    expect(sessions.single.closed, isTrue);
    expect(game.currentFrame, isNull);
    expect(game.history.window(30), isEmpty);
    expect(config.reads, 1);

    processes
      ..current = process(birth: 200)
      ..listening = true;
    await tester.pump(const Duration(seconds: 3));
    expect(sessions, hasLength(2));
    expect(config.reads, 2);
    sessions.last.emit(1);
    await tester.pump();
    expect(game.phase, GamePhase.live);
    game.pause();
  });

  testWidgets('read-only game can stream and recover without changing secrets',
      (tester) async {
    actionError = GrpcError.permissionDenied();
    game.start();
    await tester.pump();
    sessions.single.frames.add(TelemetryStreamResponse(
        actor: ActorFrame(state: ActorState(crewRole: 1, locomotion: 3)),
        vehicle: VehicleFrame(
            state: VehicleState(name: 'A', lightsEnabled: false))));
    await tester.pump();
    expect(game.phase, GamePhase.live);
    expect(game.controls.available(SystemControl.lights, false), isFalse);
    expect(sessions.single.sent, isEmpty);

    sessions.single.frames.addError(GrpcError.permissionDenied());
    await tester.pump();
    expect(game.phase, GamePhase.backoff);
    expect(game.detail, '游戏未允许读取遥测数据');
    actionError = GrpcError.unimplemented();
    await tester.pump(const Duration(seconds: 2));
    expect(sessions, hasLength(2));
    sessions.last.emit(1);
    await tester.pump();
    expect(game.phase, GamePhase.live);
    game.pause();
  });

  testWidgets('selecting a missing directory resumes automatic authentication',
      (tester) async {
    config.needsDirectory = true;
    game.start();
    await tester.pump();
    expect(game.phase, GamePhase.needDirectory);
    await tester.pumpWidget(MaterialApp(home: GamePage(service: game)));
    expect(find.byIcon(Icons.folder_open), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    game.selectDirectory('PTU');
    await tester.pump();
    expect(game.phase, GamePhase.waitingPlayer);
    expect(sessions, hasLength(1));
    expect(find.byIcon(Icons.folder_open), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    game.pause();
  });

  testWidgets(
      'authentication failure blocks repeats until rotation, including stream rejection',
      (tester) async {
    config.value = 'dummy';
    game.start();
    await tester.pump();
    expect(game.phase, GamePhase.rejected);
    await tester.pumpWidget(MaterialApp(home: GamePage(service: game)));
    expect(find.text('等待游戏更新遥测口令'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
    expect(sessions, hasLength(1));
    config.value = 'good';
    await tester.pump(const Duration(seconds: 2));
    expect(game.phase, GamePhase.waitingPlayer);
    sessions.last.frames.addError(GrpcError.unauthenticated());
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(sessions, hasLength(2));
    expect(game.phase, GamePhase.rejected);
    game.pause();
  });

  testWidgets(
      'waits for a profile secret and reads it again on reconnect and restart',
      (tester) async {
    config.value = null;
    game.start();
    await tester.pump();
    expect(game.phase, GamePhase.needSecret);
    expect(sessions, isEmpty);
    config.value = 'good';
    await tester.pump(const Duration(seconds: 2));
    expect(game.phase, GamePhase.waitingPlayer);
    sessions.last.frames.addError(GrpcError.unavailable());
    await tester.pump();
    expect(game.phase, GamePhase.backoff);
    await tester.pump(const Duration(seconds: 2));
    expect(game.phase, GamePhase.waitingPlayer);
    expect(config.reads, 3);
    config.value = null;
    processes.current = process(birth: 200);
    await tester.pump(const Duration(seconds: 3));
    expect(sessions.last.closed, isTrue);
    expect(game.phase, GamePhase.needSecret);
    game.pause();
    await tester.pump(const Duration(seconds: 60));
    expect(game.phase, GamePhase.paused);
  });

  testWidgets(
      'close and reopen observes the same stream, duplicate sequences freeze and recover',
      (tester) async {
    game.start();
    await tester.pump();
    final session = sessions.single;
    session.emit(1);
    await tester.pump();
    await tester.pumpWidget(MaterialApp(home: GamePage(service: game)));
    expect(find.text('实时'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    now = 200;
    session.emit(2);
    await tester.pump(const Duration(milliseconds: 200));
    expect(game.history.window(30), hasLength(2));
    now = 4200;
    session.emit(2);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(MaterialApp(home: GamePage(service: game)));
    expect(find.text('数据已过期'), findsOneWidget);
    expect(find.textContaining('口令框上方'), findsOneWidget);
    expect(game.history.window(30), hasLength(2));
    now = 5300;
    session.emit(3);
    await tester.pump();
    await tester.pump();
    expect(find.text('实时'), findsOneWidget);
    expect(find.textContaining('口令框上方'), findsNothing);
    expect(sessions, hasLength(1));
    expect(find.text('断开'), findsNothing);
    game.pause();
    await tester.pump();
    expect(game.phase, GamePhase.paused);
    expect(game.history.window(30), isEmpty);
    expect(session.closed, isTrue);
  });

  testWidgets('pause invalidates an in-flight discovery and cancels retries',
      (tester) async {
    game
      ..start()
      ..pause();
    await tester.pump();
    expect(sessions, isEmpty);
    processes.verified = false;
    game.start();
    await tester.pump();
    expect(game.phase, GamePhase.backoff);
    game.pause();
    await tester.pump(const Duration(seconds: 60));
    expect(sessions, hasLength(1));
  });
}
