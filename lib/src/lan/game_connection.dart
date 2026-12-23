import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:grpc/grpc.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'dashboard_view.dart';
import 'flight_telemetry.dart';
import 'game_process.dart';
import 'game_telemetry.dart';
import 'game_timeline.dart';
import 'system_controls.dart';
import 'quantum_travel.dart';
import 'personal_telemetry.dart';
import 'performance_telemetry.dart';
import 'sc/telemetry.pbgrpc.dart';

enum GamePhase {
  paused('已暂停'),
  waitingGame('等待游戏'),
  waitingService('等待游戏遥测'),
  unverified('未确认游戏进程'),
  needDirectory('选择游戏目录'),
  needSecret('等待遥测口令'),
  rejected('认证失败'),
  authenticating('正在认证'),
  waitingPlayer('已连接，等待角色'),
  live('实时'),
  stale('数据已过期'),
  backoff('等待重连');

  const GamePhase(this.label);
  final String label;
}

/// One session per application process. Routes only observe it.
class GameConnectionService extends ChangeNotifier {
  static final instance = GameConnectionService();
  static bool get supported => gameDashboard && Platform.isWindows;

  GameConnectionService({
    GameProcessService? processes,
    GamePassphraseService? profiles,
    GameTelemetry Function(VerifySocket)? connect,
    int Function()? now,
  })  : _processes = processes ?? GameProcessService(),
        _profiles = profiles ?? const GamePassphraseService(),
        _connect = connect ?? ((verify) => GameTelemetry(verify: verify)),
        _now = now ?? _clock();

  static int Function() _clock() {
    final clock = Stopwatch()..start();
    return () => clock.elapsedMilliseconds;
  }

  final GameProcessService _processes;
  final GamePassphraseService _profiles;
  final GameTelemetry Function(VerifySocket) _connect;
  final int Function() _now;
  final dashboardView = DashboardView();
  final history = FlightHistory();
  final performance = PerformanceHistory();
  final timeline = GameTimeline();
  final controls = SystemControls();
  final _personal = PersonalTracker();
  ContractDetails? get mission => _personal.details;
  TelemetryStreamResponse? currentFrame;
  int get generation => _generation;
  int get sampleAgeMs => _now() - _lastSample;
  final person = ValueNotifier<PersonalReading?>(null);
  late final _travel = QuantumTracker(clock: _now);
  final flight = ValueNotifier<GameFlight?>(null);
  GamePhase _phase = GamePhase.paused;
  GamePhase get phase => _phase;
  bool get paused => phase == GamePhase.paused;
  String get status => flight.value == null
      ? person.value == null
          ? phase.label
          : '${phase.label} · ${person.value!.activity.label}'
      : '${phase.label} · ${flight.value!.ship}';
  String _detail = '';
  String get detail => _detail;

  GameProcess? _game;
  String? _selected;
  final _rejected = <String>{};
  Timer? _timer, _freshness;
  GameTelemetry? _client;
  StreamSubscription<TelemetryStreamResponse>? _subscription;
  int _generation = 0, _attempt = 0, _lastSample = 0;
  int? _sequence;
  bool _disposed = false;

  void _show(GamePhase phase, [String detail = '']) {
    if (_phase == phase && _detail == detail) return;
    _phase = phase;
    _detail = detail;
    notifyListeners();
  }

  static const _enabledKey = 'gameConnectionEnabledV1';
  bool _hasChosen = false;
  bool get hasChosen => _hasChosen;

  Future<void> restore() async {
    if (lanTest) return start();
    if (!gameCandidate) return;
    final prefs = await SharedPreferences.getInstance();
    if (_disposed || _hasChosen) return;
    final enabled = prefs.getBool(_enabledKey);
    _hasChosen = enabled != null;
    if (enabled == true) start();
  }

  Future<void> setEnabled(bool enabled) async {
    if (_disposed) return;
    _hasChosen = true;
    enabled ? start() : pause();
    if (gameCandidate) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, enabled);
    }
  }

  void start() {
    if (!paused || _disposed) return;
    _show(GamePhase.waitingGame);
    unawaited(_poll(_generation));
  }

  void pause() {
    _reset();
    _show(GamePhase.paused);
  }

  void selectDirectory(String path) {
    if (phase != GamePhase.needDirectory) return;
    _selected = path;
    _close();
    _show(GamePhase.authenticating);
    unawaited(_poll(_generation));
  }

  void _schedule(int seconds, {int jitter = 0}) {
    _timer?.cancel();
    final epoch = _generation;
    _timer = Timer(
        Duration(seconds: seconds, milliseconds: jitter), () => _poll(epoch));
  }

  Future<void> _poll(int epoch) async {
    if (epoch != _generation) return;
    GameDiscovery found;
    try {
      found = await _processes.inspect();
    } catch (_) {
      if (epoch != _generation) return;
      _reset();
      _show(GamePhase.unverified);
      _schedule(2);
      return;
    }
    if (epoch != _generation) return;
    final game = found.game;
    if (_game != game) {
      _reset();
      _game = game;
      epoch = _generation;
    }
    if (game == null || !found.listening) {
      if (_client != null) _close();
      _show(game != null
          ? GamePhase.waitingService
          : found.listening
              ? GamePhase.unverified
              : GamePhase.waitingGame);
      _schedule(game == null ? 3 : 2);
      return;
    }
    if (_client != null) {
      _schedule(3);
      return;
    }

    GameProfile profile;
    try {
      profile = await _profiles.read(game, _selected);
    } catch (_) {
      profile = (directory: null, secret: null);
    }
    if (epoch != _generation) return;
    final passphrase = profile.secret;
    if (passphrase == null || _rejected.contains(passphrase)) {
      _show(_rejected.isNotEmpty
          ? GamePhase.rejected
          : profile.directory == null
              ? GamePhase.needDirectory
              : GamePhase.needSecret);
      _schedule(2);
      return;
    }

    _show(GamePhase.authenticating);
    try {
      final client = _client = _connect((clientPort) async {
        final socket = await _processes.inspect(clientPort);
        return epoch == _generation && socket.listening && socket.game == game;
      });
      // Telemetry can be enabled without granting access to game actions.
      try {
        final actions = await client.authenticate(passphrase);
        if (epoch != _generation) return;
        controls.connect(
            actions, (action) => client.trigger(passphrase, action));
      } on GrpcError catch (error) {
        if (error.code != StatusCode.permissionDenied &&
            error.code != StatusCode.unimplemented) {
          rethrow;
        }
      }
      if (epoch != _generation) return;
      _show(GamePhase.waitingPlayer);
      _schedule(3);
      _subscription = client.watch(passphrase).listen(
        (message) {
          if (epoch == _generation) _accept(message);
        },
        onError: (Object error) => _failed(epoch, passphrase, error),
        onDone: () => _failed(epoch, passphrase, null),
        cancelOnError: true,
      );
    } catch (error) {
      _failed(epoch, passphrase, error);
    }
  }

  void _failed(int epoch, String secret, Object? error) {
    if (epoch != _generation) return;
    _close();
    if (error is GrpcError && error.code == StatusCode.unauthenticated) {
      _rejected.add(secret);
      _show(GamePhase.rejected);
      _schedule(2);
      return;
    }
    final seconds = min(30, 1 << min(5, _attempt++));
    _show(GamePhase.backoff,
        error == null ? '遥测已中断' : GameTelemetry.describe(error));
    _schedule(seconds, jitter: Random().nextInt(350));
  }

  void _accept(TelemetryStreamResponse message) {
    final seq =
        message.header.hasSequence() ? message.header.sequence.toInt() : null;
    if (seq != null && seq == _sequence) return;
    _sequence = seq;
    _attempt = 0;
    final next = GameFlight.decode(message, tracker: _travel);
    final now = _now();
    final performanceChanged =
        performance.observe(message.hasGame() ? message.game : null, now);
    final previous = flight.value;
    final last = person.value;
    final revision = _personal.revision;
    final reading = _personal.observe(message, now);
    if (phase == GamePhase.stale) timeline.resetBaseline();
    timeline.observe(message, reading);
    final blocked = message.game.menuOpen ||
        reading?.notice == LifeNotice.dead ||
        reading?.notice == LifeNotice.downed;
    final publishControl = controls.observe(
        blocked ? null : next?.frame.systems,
        weapons: blocked ? const {} : next?.frame.tactical.settings ?? const {},
        player: reading?.name ?? '',
        ship: next?.ship ?? '',
        seat: message.actor.state.seatName,
        activity: reading?.activity ?? Activity.unknown);
    if (next?.ship != previous?.ship) history.clear(shipOnly: true);
    if (reading?.activity != last?.activity) dashboardView.resetForSeat();
    _freshness?.cancel();
    if (next == null && reading == null && !message.hasGame()) {
      currentFrame = null;
      person.value = null;
      _personal.clear();
      flight.value = null;
      _show(GamePhase.waitingPlayer);
      return;
    }
    _freshness = Timer(const Duration(seconds: 5), () {
      controls.suspend();
      _show(GamePhase.stale);
    });
    final changed = performanceChanged ||
        previous?.ship != next?.ship ||
        reading?.activity != last?.activity;
    if (!changed &&
        !publishControl &&
        phase == GamePhase.live &&
        reading?.notice == last?.notice &&
        reading?.updating == last?.updating &&
        revision == _personal.revision &&
        previous?.frame.travel?.phase == next?.frame.travel?.phase &&
        now - _lastSample < 100 &&
        mapEquals(
            previous?.frame.tactical.signals, next?.frame.tactical.signals)) {
      return;
    }
    _lastSample = now;
    if (next != null) {
      history.add(now, next.frame.speed,
          shield: next.frame.shieldLevel,
          hydrogen: next.frame.hydrogen,
          quantum: next.frame.quantum,
          radarAltitude: next.frame.radarAltitude,
          altitude: next.frame.altitude);
    }
    history.overview.observe(
        now, OverviewValues(next?.frame, reading, performance, history));
    currentFrame = message;
    person.value = reading;
    flight.value = next;
    if (changed && phase == GamePhase.live) {
      notifyListeners();
    } else {
      _show(GamePhase.live);
    }
  }

  void _close() {
    ++_generation;
    _timer?.cancel();
    _freshness?.cancel();
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(_client?.close());
    _client = null;
    _sequence = null;
    currentFrame = null;
    dashboardView.resetForSeat();
    controls.disconnect();
    performance.clear();
    _travel.clear();
    timeline.clear();
    _personal.clear();
    person.value = null;
    history.clear();
    flight.value = null;
  }

  void _reset() {
    _close();
    _game = null;
    _selected = null;
    _rejected.clear();
    _attempt = 0;
  }

  @override
  void dispose() {
    _disposed = true;
    _reset();
    dashboardView.dispose();
    controls.dispose();
    timeline.dispose();
    flight.dispose();
    person.dispose();
    super.dispose();
  }
}
