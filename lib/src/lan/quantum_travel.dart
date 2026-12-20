import 'dart:collection';
import 'dart:math' as math;

import 'sc/telemetry.pb.dart';

enum QuantumPhase {
  warming('引擎预热'),
  aligning('目标校准'),
  ready('跃迁就绪'),
  accelerating('量子加速中'),
  traveling('航行中'),
  approaching('接近目的地'),
  arriving('即将抵达'),
  cooldown('量子引擎冷却');

  const QuantumPhase(this.label);
  final String label;
}

class QuantumReading {
  const QuantumReading(this.phase,
      {this.destination,
      this.speeds,
      this.spool,
      this.calibration,
      this.seconds,
      this.arrival,
      this.meters,
      this.progress});

  final QuantumPhase phase;
  final QuantumSpeedHistory? speeds;
  final String? destination;
  final double? spool, calibration, meters, progress;
  final int? seconds;
  final DateTime? arrival;

  bool get preparing => switch (phase) {
        QuantumPhase.warming ||
        QuantumPhase.aligning ||
        QuantumPhase.ready =>
          true,
        _ => false,
      };

  String get distance {
    final m = meters;
    if (m == null) return '--';
    final (scale, unit) = m >= 1e9
        ? (1e9, 'Gm')
        : m >= 1e6
            ? (1e6, 'Mm')
            : (1e3, 'km');
    return '${(m / scale).toStringAsFixed(2)} $unit';
  }

  static String _pad(int n) => n.toString().padLeft(2, '0');

  String get countdown {
    final s = seconds;
    if (s == null) return '--';
    final hours = s >= 3600 ? '${_pad(s ~/ 3600)}:' : '';
    return '$hours${_pad(s ~/ 60 % 60)}:${_pad(s % 60)}';
  }

  String get arrivalTime {
    final at = arrival;
    if (at == null) return '--';
    return '${_pad(at.hour)}:${_pad(at.minute)}:${_pad(at.second)}';
  }
}

/// Estimated speed along one quantum leg, in Mm/s. Ordinary flight speed
/// can be zero during the jump, and distance / ETA is a future average.
class QuantumSpeedHistory {
  static const lightSpeed = 299.792458;
  final _distances = ListQueue<({int ms, double meters})>();
  final _points = ListQueue<({int ms, double? speed})>();
  double? _previousRaw, _olderRaw;

  double? get current => _points.isEmpty ? null : _points.last.speed;
  int get seconds {
    if (_points.isEmpty) return 12;
    final span = _points.last.ms - _points.first.ms;
    return ((span / 4000).ceil() * 4).clamp(12, 300);
  }

  Iterable<(double, double?)> get window => windowFor(seconds);

  Iterable<(double, double?)> windowFor(int range) sync* {
    if (_points.isEmpty) return;
    final start = _points.last.ms - range * 1000;
    for (final p in _points) {
      if (p.ms < start) continue;
      yield ((p.ms - start) / 1000, p.speed);
    }
  }

  void addRemote(int ms, double? value) {
    while (_points.isNotEmpty && ms - _points.first.ms > 300000) {
      _points.removeFirst();
    }
    _points.add((ms: ms, speed: value));
  }

  void _breakLine(int ms) {
    _distances.clear();
    _previousRaw = _olderRaw = null;
    if (current != null) _points.add((ms: ms, speed: null));
  }

  void _sample(int ms, double? meters) {
    while (_points.isNotEmpty && ms - _points.first.ms > 300000) {
      _points.removeFirst();
    }
    if (meters == null) {
      _breakLine(ms);
      return;
    }
    if (_distances.isNotEmpty) {
      final last = _distances.last;
      final dt = ms - last.ms;
      if (dt > 2000 || meters > last.meters) {
        _breakLine(ms);
      } else if (dt < 250 || meters == last.meters) {
        // Repeated readings aren't proof of a stop.
        return;
      }
    }
    // Smooth packet jitter over about one second, using monotonic time.
    while (_distances.length > 1 && ms - _distances.elementAt(1).ms >= 1000) {
      _distances.removeFirst();
    }
    if (_distances.isNotEmpty) {
      final start = _distances.first;
      final raw = (start.meters - meters) / (ms - start.ms) / 1000;
      // A 1:2:1 filter damps single-sample spikes with one sample of lag.
      // Bypass it when telemetry is sparse so old speeds don't linger.
      if (ms - _distances.last.ms > 500) _previousRaw = _olderRaw = null;
      final previous = _previousRaw;
      final speed = previous == null
          ? raw
          : (raw + 2 * previous + (_olderRaw ?? raw)) / 4;
      _olderRaw = previous;
      _previousRaw = raw;
      _points.add((ms: ms, speed: speed));
    }
    _distances.add((ms: ms, meters: meters));
  }
}

/// One observed leg, including when the first frame is already mid-flight.
/// ETA and distance may appear independently or disappear before travel ends.
class QuantumTracker {
  QuantumTracker({int Function()? clock}) : _clock = clock ?? _elapsed;
  static final _timer = Stopwatch()..start();
  static int _elapsed() => _timer.elapsedMilliseconds;
  final int Function() _clock;
  QuantumSpeedHistory? _speeds;
  String? _ship, _id, _name;
  double? _start;
  double _longest = 0;
  bool _traveling = false;

  void clear() {
    _ship = _id = _name = null;
    _speeds = null;
    _start = null;
    _longest = 0;
    _traveling = false;
  }

  static double? _ratio(double value) =>
      value.isFinite ? value.clamp(0.0, 1.0) : null;

  QuantumReading? observe(String ship, VehicleQuantumTravel? qt,
      {int mode = 0, DateTime? now}) {
    if (qt == null) {
      clear();
      return null;
    }
    final state = qt.state;
    final traveling =
        state == QuantumTravelState.QUANTUM_TRAVEL_STATE_TRAVELING;
    final spool = _ratio(qt.spoolRatio);
    final calibration = _ratio(qt.calibrationRatio);
    // NAV alone, including an already warmed drive with no target, is not a trip.
    final preparing =
        state == QuantumTravelState.QUANTUM_TRAVEL_STATE_ALIGNING ||
            (state == QuantumTravelState.QUANTUM_TRAVEL_STATE_IDLE &&
                (mode == 0 || mode == 1) &&
                ((spool != null && spool > 0 && spool < .999) ||
                    (calibration ?? 0) > 0));
    if (!traveling && !preparing) {
      clear();
      return state == QuantumTravelState.QUANTUM_TRAVEL_STATE_COOLDOWN
          ? const QuantumReading(QuantumPhase.cooldown)
          : null;
    }

    final id = qt.destination.id.trim();
    final name = qt.destination.displayName.trim();
    final changed = id.isNotEmpty && _id != null
        ? _id != id
        : name.isNotEmpty && _name != null && name != _name;
    if (ship != _ship || changed || (_traveling && !traveling)) clear();
    _ship = ship;
    _traveling = traveling;
    if (id.isNotEmpty) _id = id;
    if (name.isNotEmpty) _name = name;
    if (preparing) {
      // Do not carry a previous alignment's name across target deselection.
      if (!qt.hasDestination()) _id = _name = null;
      final full = (spool ?? 0) >= .999;
      final ready = full && (calibration ?? 0) >= .999;
      return QuantumReading(
          ready
              ? QuantumPhase.ready
              : full
                  ? QuantumPhase.aligning
                  : QuantumPhase.warming,
          destination: _name,
          spool: spool,
          calibration: calibration);
    }

    final m = qt.remainingDistanceM;
    final meters = qt.hasRemainingDistanceM() && m >= 0 && m < 1e30 ? m : null;
    final speeds = _speeds ??= QuantumSpeedHistory();
    speeds._sample(_clock(), meters);
    final s = qt.etaSeconds;
    final eta = qt.hasEtaSeconds() && s >= 0 && s < 1e9 ? s : null;
    if (meters != null && meters > 0) _start ??= meters;
    if (eta != null) _longest = math.max(_longest, eta);
    final left = eta != null && _longest > 0 ? eta / _longest : 1.0;
    // No ETA after a valid reading can also indicate an early exit.
    final phase = switch (left) {
      <= .10 => QuantumPhase.arriving,
      <= .25 => QuantumPhase.approaching,
      _ when eta == null && meters == null && _start == null && _longest == 0 =>
        QuantumPhase.accelerating,
      _ => QuantumPhase.traveling,
    };
    return QuantumReading(phase,
        speeds: speeds,
        destination: _name,
        meters: meters,
        progress: meters != null && _start != null
            ? (1 - meters / _start!).clamp(0.0, 1.0)
            : null,
        seconds: eta?.ceil(),
        arrival: eta == null
            ? null
            : (now ?? DateTime.now())
                .add(Duration(milliseconds: (eta * 1000).round())));
  }
}
