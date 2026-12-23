import 'dart:collection';
import 'dart:math' as math;

import 'package:fixnum/fixnum.dart';

import 'sc/telemetry.pb.dart';

enum PerformanceMetric {
  fps('帧率', 'FPS'),
  frame('帧时间', 'ms'),
  server('服务器', 'FPS'),
  ping('延迟', 'ms');

  const PerformanceMetric(this.label, this.unit);
  final String label, unit;

  double? read(GameDebugInfo? d) {
    if (d == null) return null;
    final value = switch (this) {
      fps => d.fps,
      frame => d.frameTimeMs,
      server => d.hasServer() ? d.server.fps : null,
      ping => d.hasNetwork() ? d.network.pingMs : null
    };
    return value != null && value >= 0 && value < 1e9 ? value : null;
  }
}

typedef _Point = ({int time, GameDebugInfo stats});

/// Debug readings are refreshed about once per second, independently of the
/// actor/vehicle. Keep a bounded session window across seat changes.
class PerformanceHistory {
  final _points = ListQueue<_Point>();
  GameFrame? _game;
  GameFrame? get game => _game;
  GameDebugInfo? get debug => _game?.hasDebug() == true ? _game!.debug : null;
  String get state => _game?.menuOpen == true
      ? '暂停菜单'
      : switch (_game?.state) { 1 => '主菜单', 2 => '加载中', 3 => '游戏中', _ => '—' };
  String get shard {
    final d = debug;
    if (d == null) return '—';
    if (d.shardName.trim().isNotEmpty) return d.shardName.trim();
    return d.shardId.trim().isEmpty ? '—' : d.shardId.trim();
  }

  DateTime? get universeTime {
    final ms = debug?.universeTimeUnixMs.toInt() ?? 0;
    return ms > 0 && ms <= 8640000000000000
        ? DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true)
        : null;
  }

  void clear() {
    _game = null;
    _points.clear();
  }

  bool observe(GameFrame? game, int ms) {
    final previous = _game;
    _game = game;
    final d = debug;
    final changed = previous?.state != game?.state ||
        previous?.menuOpen != game?.menuOpen ||
        previous?.hasDebug() != game?.hasDebug() ||
        previous?.debug.shardId != d?.shardId && d != null;
    if (d == null) {
      _points.clear();
      return changed;
    }
    if (previous?.debug.shardId != d.shardId ||
        (_points.isNotEmpty && ms < _points.last.time)) {
      _points.clear();
    }
    if (_points.isNotEmpty && ms - _points.last.time < 1000) return changed;
    while (_points.isNotEmpty && ms - _points.first.time > 300000) {
      _points.removeFirst();
    }
    _points.add((time: ms, stats: d));
    return true;
  }

  Iterable<(double, double?)> window(
      PerformanceMetric metric, int seconds) sync* {
    if (_points.isEmpty) return;
    final start = _points.last.time - seconds * 1000;
    int? last;
    bool gap = false;
    for (final p in _points) {
      if (p.time < start) continue;
      final x = (p.time - start) / 1000;
      final value = metric.read(p.stats);
      if (value == null) {
        gap = true;
        continue;
      }
      if (last != null && (gap || p.time - last > 2500)) {
        yield (x, null);
      }
      yield (x, value);
      last = p.time;
      gap = false;
    }
  }

  void simulate(int second) {
    final fps = 82 + 9 * math.sin(second / 5) + 4 * math.cos(second * .84);
    observe(
        GameFrame(
            state: 3,
            gameMode: 'SC_Default',
            debug: GameDebugInfo(
                fps: fps,
                frameTimeMs: 1000 / fps,
                mainThreadMs: 6 + math.sin(second * .2),
                renderThreadMs: 4 + math.cos(second * .3),
                gpuMs: 900 / fps,
                vram: VideoMemory(
                    usedMb: 10520 + (120 * math.sin(second * .05)).round(),
                    budgetMb: 15200),
                network: NetworkStats(
                    pingMs: 34 + 5 * math.sin(second / 4),
                    packetLossPercent: 0,
                    bitsPerSecondIn: 128000,
                    bitsPerSecondOut: 72000),
                server: ServerPerformance(
                    fps: 29 + math.sin(second / 10),
                    minFrameTimeMs: 31,
                    maxFrameTimeMs: 38,
                    hitchCount: 2),
                universeTimeUnixMs: Int64(
                    DateTime.utc(2956, 12, 19, 14, 30).millisecondsSinceEpoch +
                        second * 1000),
                shardName: '模拟分片 01')),
        second * 1000);
  }
}
