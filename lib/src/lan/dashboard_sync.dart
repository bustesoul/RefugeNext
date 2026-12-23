import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard_data.dart';
import 'game_connection.dart';
import 'game_timeline.dart';
import 'lan_link.dart';
import 'lan_metrics.dart';
import 'remote_controls.dart';

/// Stream telemetry and handle explicit control requests for one paired device.
class DashboardSync extends ChangeNotifier {
  DashboardSync(this.link, {this.game}) {
    assert(link.desktop == (game != null));
    link.onData = _receive;
    link.addListener(_connection);
    _connection();
  }
  final LanLink link;
  final GameConnectionService? game;
  DashboardData? _data;
  DashboardData get data => _data ??= DashboardData(RemoteControls(_command));

  /// Transfer the last readings to the page before disposing this phone session.
  /// The next connection gets independent controls, history and events.
  DashboardData detachReadings() {
    assert(game == null);
    final readings = data;
    readings.controls.cancel();
    _data = null;
    return readings;
  }

  Timer? _timer;
  final _clock = Stopwatch()..start();
  int get _now => _clock.elapsedMilliseconds;
  int _sent = 0,
      _lastCommand = 0,
      _lastActor = -1000,
      _lastStats = -1000,
      _sentAt = 0;
  int? _pending, _lastFrame, _generation;
  Object? _previous, _activity, _notice, _statsState;
  Map<Object?, Object?>? _signals;
  GamePhase? _phase;
  bool _online = false, _refresh = false;
  int frames = 0;
  Object? _speedHistory;
  int _leg = 0;
  // One monotonic clock covers SDK sample to Flutter post-frame ACK, including
  // the return trip. No wall clock synchronization between devices is needed.
  final _starts = <int, int>{};
  final _delays = ListQueue<int>();
  int? displayP95;
  int _reported = 0;
  void rendered(int id) {
    if (game != null || !_online || id <= _reported || id > frames) return;
    _reported = id;
    link.sendData({'kind': 'rendered', 'id': id});
  }

  void _rendered(int id) {
    final start = _starts.remove(id);
    if (start == null) return;
    if (_delays.length >= 600) _delays.removeFirst();
    _delays.add(_now - start);
    if (_delays.length == 1 || id % 10 == 0) {
      final sorted = _delays.toList()..sort();
      displayP95 = sorted[(sorted.length * .95).ceil() - 1];
    }
  }

  bool get stale =>
      data.phase != GamePhase.live ||
      _lastFrame == null ||
      _now - _lastFrame! > 2000;

  void _connection() {
    if (link.connected == _online) return;
    _online = link.connected;
    _timer?.cancel();
    _pending = _lastFrame = _generation = null;
    _previous = _statsState = _notice = null;
    _signals = null;
    _phase = null;
    _speedHistory = null;
    _starts.clear();
    _delays.clear();
    displayP95 = null;
    _sent = _lastCommand = _reported = frames = 0;
    final host = game;
    if (host == null) {
      data.reset();
    } else if (_online) {
      host.timeline.onEvent = _event;
      host.addListener(_change);
      host.flight.addListener(_change);
      host.person.addListener(_change);
      host.controls.addListener(_change);
      _activity = host.person.value?.activity;
      _tick();
    } else {
      _detach(host);
    }
    if (_online) {
      _timer =
          Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
    }
    notifyListeners();
  }

  void _detach(GameConnectionService host) {
    host.timeline.onEvent = null;
    host.removeListener(_change);
    host.flight.removeListener(_change);
    host.person.removeListener(_change);
    host.controls.removeListener(_change);
  }

  void _change() {
    if (_refresh) return;
    _refresh = true;
    scheduleMicrotask(() {
      _refresh = false;
      if (!_online) return;
      final g = game!;
      if (_phase != g.phase ||
          _notice != g.person.value?.notice ||
          _activity != g.person.value?.activity ||
          !mapEquals(_signals, g.flight.value?.frame.tactical.signals)) {
        _tick(force: true);
      }
    });
  }

  void _event(TimelineEntry entry) {
    link.sendData({
      'kind': 'event',
      'session': game!.generation,
      'event': entry.kind.name,
      'text': entry.text,
      'time': entry.time.millisecondsSinceEpoch
    });
  }

  void _tick({bool force = false}) {
    final g = game;
    if (g == null) {
      if (_lastFrame != null && _now - _lastFrame! > 2000) {
        _lastFrame = null;
        data.controls.cancel();
        notifyListeners();
      }
      return;
    }
    if (_pending != null) {
      if (_now - _sentAt > 5000) link.interrupt();
      return;
    }
    final fresh = _generation != g.generation || _phase != g.phase;
    if (!fresh && !force && identical(_previous, g.currentFrame)) return;
    _generation = g.generation;
    _phase = g.phase;
    _previous = g.currentFrame;
    final person = g.person.value;
    _activity = person?.activity;
    _notice = person?.notice;
    _signals = g.flight.value?.frame.tactical.signals;
    final stats = g.performance.game;
    final state = (
      stats?.state,
      stats?.menuOpen,
      stats?.hasDebug(),
      stats?.debug.shardId
    );
    final actor = fresh || force || _now - _lastActor >= 200;
    final performance =
        fresh || _statsState != state || _now - _lastStats >= 1000;
    if (actor) _lastActor = _now;
    if (performance) _lastStats = _now;
    _statsState = state;
    final speeds = g.flight.value?.frame.travel?.speeds;
    if (!identical(_speedHistory, speeds)) {
      _speedHistory = speeds;
      _leg++;
    }
    _pending = ++_sent;
    _sentAt = _now;
    if (g.currentFrame != null && g.phase == GamePhase.live) {
      _starts.removeWhere((key, _) => key <= _sent - 30);
      _starts[_sent] = _sentAt - g.sampleAgeMs;
    }
    link.sendData({
      ...snapshot(g, actor: actor, stats: performance),
      'id': _sent,
      'leg': _leg,
      'display': displayP95
    });
  }

  void _command(Packet p) {
    if (!_online || stale) {
      data.controls.result({...p, 'error': '数据已过期'});
      return;
    }
    link.sendData({...p, 'id': frames});
  }

  Future<void> _execute(Packet p) async {
    final g = game!;
    final seq = p['seq'] as int;
    if (seq <= _lastCommand) return;
    _lastCommand = seq;
    final id = p['id'] as int;
    final valid = g.phase == GamePhase.live &&
        g.generation == _generation &&
        id >= 1 &&
        id <= _sent &&
        _sent - id <= 2 &&
        _now - _sentAt < 1500;
    final socket = link.metrics;
    final error = valid ? await executeRemote(g.controls, p) : '数据已过期';
    if (!_online || !identical(socket, link.metrics)) return;
    link.sendData(
        {'kind': 'result', 'action': p['action'], 'seq': seq, 'error': error});
    _tick(force: true);
  }

  void _receive(Packet p) {
    if (!_online) return;
    if (game != null) {
      switch (p['kind']) {
        case 'rendered':
          if (p['id'] is int) _rendered(p['id']);
        case 'ack':
          if (p['id'] == _pending) {
            _pending = null;
            frames = _sent;
            _change();
          }
        case 'command':
          if (p['seq'] is int && p['id'] is int && p['action'] is String) {
            unawaited(_execute(p));
          }
      }
    } else {
      switch (p['kind']) {
        case 'frame':
          frames = p['id'];
          displayP95 = p['display'];
          _lastFrame = _now;
          data.accept(p, _now);
          link.sendData({'kind': 'ack', 'id': frames});
          notifyListeners();
        case 'event':
          data.event(p);
        case 'result':
          data.controls.result(p);
      }
    }
  }

  @override
  void dispose() {
    _online = false;
    link.onData = null;
    link.removeListener(_connection);
    _timer?.cancel();
    if (game != null) {
      _detach(game!);
    } else {
      _data?.dispose();
    }
    super.dispose();
  }
}

/// Owned by the Windows tray, independent of the device management route.
class DesktopLan extends ChangeNotifier {
  static final instance = DesktopLan();
  static const _key = 'dashboardLanEnabledV2';
  DashboardSync? sync;
  String status = '未开启';
  LanLink? get link => sync?.link;
  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_key) == true) await enable();
  }

  Future<void> enable() async {
    if (link?.active == true) return;
    stop(save: false);
    final server = LanLink(desktop: true);
    sync = DashboardSync(server, game: GameConnectionService.instance);
    server.addListener(_status);
    await server.start();
    if (server.active) {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    }
  }

  void _status() {
    final next = link?.status ?? '未开启';
    if (next == status) return;
    status = next;
    notifyListeners();
  }

  void stop({bool save = true}) {
    final old = sync;
    sync = null;
    if (old != null) {
      old.link.removeListener(_status);
      old.dispose();
      old.link.dispose();
    }
    _status();
    if (save) {
      unawaited(
          SharedPreferences.getInstance().then((p) => p.setBool(_key, false)));
    }
  }
}
