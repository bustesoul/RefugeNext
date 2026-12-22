import 'dart:collection';
import 'dart:math';

import 'quantum_travel.dart';
import 'personal_telemetry.dart';
import 'performance_telemetry.dart';
import 'tactical_telemetry.dart';
import 'system_telemetry.dart';
import 'system_controls.dart';
import 'sc/telemetry.pb.dart'
    show VehicleQuantumTravel, QuantumTravelState, LocationName;

export 'system_telemetry.dart';

part 'overview_metrics.dart';

/// A single flight instrument reading. Fuel, hull and shield use 0–1.
class FlightTelemetry {
  const FlightTelemetry({
    required this.speed,
    required this.altitude,
    required this.gForce,
    required this.hull,
    required this.shields,
    required this.hydrogen,
    required this.quantum,
    this.radarAltitude,
    this.verticalSpeed,
    this.density,
    this.peakG,
    this.boost,
    this.travel,
    this.modeReady,
    this.tactical = const TacticalTelemetry(),
    this.systems,
    this.shieldTotal,
    this.partialFaces = const [],
  });

  final double? speed;
  final QuantumReading? travel;
  final bool? modeReady;
  final TacticalTelemetry tactical;
  double? get shieldLevel => shieldTotal ?? shields?.total;
  final double? altitude, gForce, hull, hydrogen, quantum, shieldTotal;
  final double? radarAltitude, verticalSpeed, density, peakG;
  final BoostReading? boost;
  final SystemTelemetry? systems;
  bool? get coupled => systems?.assists[Assist.coupled]?.active;
  bool? get cruise => systems?.assists[Assist.cruise]?.active;
  Deployment? get gear => systems?.gear;
  Deployment? get vtol => systems?.vtol;
  final ShieldLevels? shields;
  final List<double> partialFaces;
}

enum BoostPhase { ready, spooling, active, locked, recovering }

class BoostReading {
  const BoostReading({
    required this.engaged,
    required this.output,
    required this.reserves,
    required this.critical,
  });

  final bool engaged, critical;
  final double output, reserves;

  BoostPhase get phase {
    // The game can disengage the thrusters while the lock is still active.
    if (critical) return BoostPhase.locked;
    // Output briefly ramps down after release. It only indicates startup
    // while the pilot is still engaging boost.
    if (!engaged) {
      return reserves >= .995 ? BoostPhase.ready : BoostPhase.recovering;
    }
    return output >= .98 ? BoostPhase.active : BoostPhase.spooling;
  }

  double get displayedRatio => phase == BoostPhase.spooling ? output : reserves;
}

enum ShieldSide {
  front('前'),
  right('右'),
  rear('后'),
  left('左');

  const ShieldSide(this.label);
  final String label;
}

enum ShieldCondition {
  normal,
  damaged,
  critical;

  static ShieldCondition fromPercent(int percent) => switch (percent) {
        < 30 => critical,
        < 60 => damaged,
        _ => normal,
      };
}

class ShieldLevels {
  const ShieldLevels(
      {required this.front,
      required this.right,
      required this.rear,
      required this.left});
  final double front, right, rear, left;

  double operator [](ShieldSide side) => switch (side) {
        ShieldSide.front => front,
        ShieldSide.right => right,
        ShieldSide.rear => rear,
        ShieldSide.left => left,
      };

  // The demo uses four shield faces of equal capacity.
  double get total => (front + right + rear + left) / 4;

  int percent(ShieldSide side) => (this[side] * 100).round();

  ShieldCondition condition(ShieldSide side) =>
      ShieldCondition.fromPercent(percent(side));
}

enum FlightMetric { speed, radarAltitude, altitude }

class ResourceTrend {
  const ResourceTrend(this.fractionPerSecond, this.secondsLeft);
  final double fractionPerSecond;
  final int secondsLeft;
}

typedef _Sample = ({
  int ms,
  double? speed,
  double? radar,
  double? altitude,
  double? shield,
  double? hydrogen,
  double? quantum
});

/// Keep all readings on one clock. Plot just one altitude reference at a time.
class FlightHistory {
  static const _heightLimit = 6000;
  final _samples = ListQueue<_Sample>();

  FlightMetric get metric {
    if (_samples.isEmpty) return FlightMetric.speed;
    final last = _samples.last;
    final height = last.radar ?? last.altitude;
    if (height == null || height > _heightLimit) return FlightMetric.speed;
    return last.radar == null
        ? FlightMetric.altitude
        : FlightMetric.radarAltitude;
  }

  final overview = OverviewHistory();
  void clear({bool shipOnly = false}) {
    _samples.clear();
    overview.clear(shipOnly: shipOnly);
  }

  void add(int ms, double? speed,
      {double? radarAltitude,
      double? altitude,
      double? shield,
      double? hydrogen,
      double? quantum}) {
    while (_samples.isNotEmpty && ms - _samples.first.ms > 300000) {
      _samples.removeFirst();
    }
    _samples.add((
      ms: ms,
      speed: speed,
      radar: radarAltitude,
      altitude: altitude,
      shield: shield,
      hydrogen: hydrogen,
      quantum: quantum
    ));
  }

  ResourceTrend? get hydrogenBurn => _rate((s) => s.hydrogen);
  ResourceTrend? get quantumBurn => _rate((s) => s.quantum);
  ResourceTrend? get shieldRecovery => _rate((s) => s.shield, recovering: true);

  // Only use a continuous run. Damage, refuelling and missing samples
  // invalidate the previous slope, even if the window average is positive.
  ResourceTrend? _rate(double? Function(_Sample) read,
      {bool recovering = false}) {
    if (_samples.isEmpty) return null;
    final end = _samples.last;
    final current = read(end);
    if (current == null ||
        !current.isFinite ||
        current < 0 ||
        current > 1 ||
        (recovering ? current >= 1 : current <= 0)) {
      return null;
    }
    int start = end.ms, lastChange = 0;
    double first = current;
    for (var i = _samples.length - 2; i >= 0; i--) {
      final sample = _samples.elementAt(i);
      final v = read(sample);
      if (v == null ||
          !v.isFinite ||
          v < 0 ||
          v > 1 ||
          start - sample.ms > 1500 ||
          end.ms - sample.ms > (recovering ? 4000 : 30000)) {
        break;
      }
      final delta = recovering ? first - v : v - first;
      if (delta < -0.000001) break;
      if (delta > 0 && lastChange == 0) lastChange = end.ms - sample.ms;
      first = v;
      start = sample.ms;
    }
    final span = end.ms - start;
    if (span < (recovering ? 1000 : 8000) ||
        lastChange == 0 ||
        lastChange > (recovering ? 1200 : 8000)) {
      return null;
    }
    final rate = (recovering ? current - first : first - current) * 1000 / span;
    if (rate < 0.000001) return null;
    return ResourceTrend(
        rate, ((recovering ? 1 - current : current) / rate).ceil());
  }

  /// A null sample breaks the line across a period without that reading.
  List<(double, double?)> window(int seconds, {FlightMetric? series}) {
    final selected = series ?? metric;
    return _window(
        seconds,
        (sample) => switch (selected) {
              FlightMetric.speed => sample.speed,
              FlightMetric.radarAltitude => sample.radar,
              FlightMetric.altitude => sample.altitude,
            });
  }

  List<(double, double?)> shieldWindow(int seconds) =>
      _window(seconds, (sample) => sample.shield);

  List<(double, double?)> _window(int seconds, double? Function(_Sample) read) {
    if (_samples.isEmpty) return const [];
    final end = _samples.last.ms;
    final start = end - seconds * 1000;
    final result = <(double, double?)>[];
    var next = start;
    for (final sample in _samples) {
      final ms = sample.ms;
      if (ms < start) continue;
      final value = read(sample);
      if (value == null) {
        if (result.isNotEmpty && result.last.$2 != null) {
          result.add(((ms - start) / 1000, null));
        }
        next = ms;
      } else if (ms >= next || ms == end) {
        result.add(((ms - start) / 1000, value));
        next = ms + seconds * 1000 ~/ 300;
      }
    }
    return result;
  }
}

/// Fixed-rate local preview. Time only advances while the page is active.
class FlightSimulation {
  static const hz = 20;
  final history = FlightHistory();
  final performance = PerformanceHistory();
  PersonalReading get person => previewPerson(_tick / hz);
  late final _travel = QuantumTracker(clock: () => _tick * 1000 ~/ hz);
  int _tick = 0;
  late FlightTelemetry current;
  final _overrides = <SystemControl, bool>{};

  void setControl(SystemControl control, bool enabled) {
    _overrides[control] = enabled;
    current = _sample(_tick / hz);
  }

  FlightSimulation() {
    for (var i = -300 * hz; i < 0; i++) {
      final radar = _radarAltitude(i / hz);
      history.add(i * 1000 ~/ hz, _speed(i / hz),
          shield: _shields(i / hz).total,
          hydrogen: .74 - i / hz / 1000,
          quantum: .61 - i / hz / 1500,
          radarAltitude: radar,
          altitude: 1220 + radar);
      if (i % hz == 0) performance.simulate(i ~/ hz);
      if (i % 4 == 0) {
        final t = i / hz;
        final f = FlightTelemetry(
            speed: _speed(t),
            altitude: 1220 + radar,
            radarAltitude: radar,
            verticalSpeed: -1000 * _rate * sin(t * _rate),
            gForce: _g(t),
            peakG: 7.5,
            density: _density(radar),
            hull: .96,
            shields: _shields(t),
            hydrogen: .74 - t / 1000,
            quantum: .61 - t / 1500,
            tactical: TacticalTelemetry.preview(t, quantum: false));
        history.overview.observe(i * 1000 ~/ hz,
            OverviewValues(f, previewPerson(t), performance, history));
      }
    }
    _record();
  }

  void advance() {
    _tick++;
    _record();
  }

  void _record() {
    if (_tick % hz == 0) performance.simulate(_tick ~/ hz);
    current = _sample(_tick / hz);
    history.add(_tick * 1000 ~/ hz, current.speed,
        shield: current.shieldLevel,
        hydrogen: current.hydrogen,
        quantum: current.quantum,
        radarAltitude: current.radarAltitude,
        altitude: current.altitude);
    history.overview.observe(_tick * 1000 ~/ hz,
        OverviewValues(current, person, performance, history));
  }

  static double _g(double t) => 1.2 + .45 * sin(t / 2) + .25 * sin(t / 4);
  static double _density(double radar) => 1.225 * exp(-(1220 + radar) / 8500);
  static const _rate = 2 * pi / 90;
  static double _radarAltitude(double t) => 1200 + 1000 * cos(t * _rate);

  // Smooth transitions between thrust, coast and deceleration.
  static const _profile = <(int, double)>[
    (0, 186),
    (9, 212),
    (18, 212),
    (30, 85),
    (43, 165),
    (60, 40),
    (72, 140),
    (76, 140),
    (85, 94),
    (99, 234),
    (111, 148),
    (120, 186),
  ];

  static double _speed(double seconds) {
    final t = seconds % _profile.last.$1;
    final i = _profile.indexWhere((point) => point.$1 > t);
    final (start, a) = _profile[i - 1];
    final (end, b) = _profile[i];
    final x = (t - start) / (end - start);
    return a +
        (b - a) * x * x * (3 - 2 * x) +
        sin(t * pi) +
        .6 * sin(t * 5 * pi);
  }

  // One hit every 12 seconds, followed by a fast recharge and a slow top-up.
  static double _face(double seconds) {
    final phase = (seconds + 2) % 48;
    if (phase < 2) return 1 - .44 * phase / 2;
    if (phase < 4) return .56 - .38 * (phase - 2) / 2;
    if (phase < 5) return .18;
    if (phase < 14) return .18 + .62 * (phase - 5) / 9;
    if (phase < 26) return .80 + .12 * (phase - 14) / 12;
    if (phase < 38) return .92 + .08 * (phase - 26) / 12;
    return 1;
  }

  // The preview supplies the same four inputs as the game. Only the game
  // decides when the live lock starts and ends.
  static BoostReading _boost(double t) {
    final time = t % 20;
    final burning = time >= 5 && time < 12;
    return BoostReading(
      engaged: time >= 3 && time < 12,
      output: burning
          ? 1
          : time >= 3 && time < 5
              ? (time - 3) / 2
              : 0,
      reserves: time < 5
          ? 1
          : burning
              ? 1 - .93 * (time - 5) / 7
              : .07 + .93 * (time - 12) / 8,
      critical: time >= 11.5 && time < 14,
    );
  }

  // The same protocol readings feed the demo and the live trip tracker.
  QuantumReading? _jump(double t) {
    final elapsed = t % 120 - 80;
    if (elapsed < 0) return _travel.observe('英仙座', null);
    final eta = 36 - elapsed;
    // Smoothly accelerate and decelerate across the 25-second demo leg.
    final remaining = (eta / 25).clamp(0.0, 1.0);
    final target = LocationName(id: 'microtech', displayName: '微科技');
    final reading = elapsed < 10
        ? VehicleQuantumTravel(
            state: QuantumTravelState.QUANTUM_TRAVEL_STATE_ALIGNING,
            destination: target,
            spoolRatio: (elapsed / 5).clamp(0, 1),
            calibrationRatio: ((elapsed - 3) / 5).clamp(0, 1))
        : eta > 0
            ? VehicleQuantumTravel(
                state: QuantumTravelState.QUANTUM_TRAVEL_STATE_TRAVELING,
                destination: target,
                etaSeconds: elapsed < 11 ? null : eta,
                remainingDistanceM: elapsed < 11
                    ? null
                    : 4.5e9 * remaining * remaining * (3 - 2 * remaining))
            : VehicleQuantumTravel(
                state: QuantumTravelState.QUANTUM_TRAVEL_STATE_COOLDOWN);
    return _travel.observe('英仙座', reading);
  }

  static ShieldLevels _shields(double t) => ShieldLevels(
        front: _face(t + 36),
        right: _face(t),
        rear: _face(t + 12),
        left: _face(t + 24),
      );

  FlightTelemetry _sample(double t) {
    final travel = _jump(t);
    final radar = _radarAltitude(t);
    final landing = travel == null && radar < 500;
    return FlightTelemetry(
      speed: _speed(t),
      modeReady: t % 120 < 80 || t % 120 > 82,
      travel: travel,
      altitude: travel == null ? 1220 + radar : null,
      radarAltitude: travel == null ? radar : null,
      verticalSpeed: travel == null ? -1000 * _rate * sin(t * _rate) : null,
      density: travel != null ? 0 : _density(radar),
      boost: _boost(t),
      systems: applySimulationControls(
          SystemTelemetry.preview(landing: landing, quantum: travel != null),
          _overrides),
      peakG: 7.5,
      gForce: _g(t),
      hull: .96,
      shields: _shields(t),
      tactical: TacticalTelemetry.preview(t, quantum: travel != null),
      hydrogen: .74 - (t % 600) / 1000,
      quantum: .61 - (t % 600) / 1500,
    );
  }
}
