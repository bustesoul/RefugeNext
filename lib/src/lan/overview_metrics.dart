part of 'flight_telemetry.dart';

enum _Feed { actor, flight, trip, stats }

/// Numeric samples are already in display units, including percentages.
enum Reading {
  heart(_Feed.actor, 'BPM'),
  health(_Feed.actor, '%'),
  oxygen(_Feed.actor, '%'),
  food(_Feed.actor, '%'),
  water(_Feed.actor, '%'),
  speed(_Feed.flight, 'm/s'),
  height(_Feed.flight, 'm'),
  radar(_Feed.flight, 'm'),
  altitude(_Feed.flight, 'm'),
  vertical(_Feed.flight, 'm/s', 1),
  g(_Feed.flight, 'G', 1),
  peak(_Feed.flight, 'G', 1),
  density(_Feed.flight, 'kg/m³', 4),
  shield(_Feed.flight, '%'),
  hull(_Feed.flight, '%'),
  hydrogen(_Feed.flight, '%'),
  quantum(_Feed.flight, '%'),
  destination(_Feed.trip, ''),
  calibration(_Feed.trip, '%'),
  distance(_Feed.trip, 'm'),
  arrival(_Feed.trip, ''),
  travelSpeed(_Feed.trip, 'Mm/s', 2),
  decoys(_Feed.flight, ''),
  noise(_Feed.flight, ''),
  recovery(_Feed.flight, '%/秒', 2),
  fps(_Feed.stats, 'FPS'),
  frame(_Feed.stats, 'ms', 1),
  server(_Feed.stats, 'FPS', 1),
  ping(_Feed.stats, 'ms', 1),
  memory(_Feed.stats, 'MiB');

  const Reading(this._feed, this.unit, [this.digits = 0]);
  final _Feed _feed;
  final String unit;
  final int digits;

  static final _negativeZero = RegExp(r'^-(?=0(?:\.0+)?$)');

  String format(double? value) {
    if (value == null || !value.isFinite) return '—';
    if (this == distance) {
      return QuantumReading(QuantumPhase.traveling, meters: value).distance;
    }
    final n = this == density && value > 0 && value < .0001
        ? '<0.0001'
        : value.toStringAsFixed(digits).replaceFirst(_negativeZero, '');
    return unit.isEmpty || unit.startsWith('%') ? '$n$unit' : '$n $unit';
  }
}

class OverviewValues {
  const OverviewValues(
      this.flight, this.person, this.performance, this.history);
  final FlightTelemetry? flight;
  final PersonalReading? person;
  final PerformanceHistory? performance;
  final FlightHistory? history;

  double? number(Reading r) {
    final f = flight, p = person, q = f?.travel, d = performance?.debug;
    final num? raw = switch (r) {
      Reading.heart => p?.heartRate,
      Reading.health => p?.health,
      Reading.oxygen => p?.oxygen,
      Reading.food => p?.food,
      Reading.water => p?.water,
      Reading.speed => f?.speed,
      Reading.height => f?.radarAltitude ?? f?.altitude,
      Reading.radar => f?.radarAltitude,
      Reading.altitude => f?.altitude,
      Reading.vertical => f?.verticalSpeed,
      Reading.g => f?.gForce,
      Reading.peak => f?.peakG,
      Reading.density => f?.density,
      Reading.shield => f?.shieldLevel,
      Reading.hull => f?.hull,
      Reading.hydrogen => f?.hydrogen,
      Reading.quantum => f?.quantum,
      Reading.calibration => q?.calibration,
      Reading.distance => q?.meters,
      Reading.travelSpeed => q?.speeds?.current,
      Reading.decoys => f?.tactical.decoys,
      Reading.noise => f?.tactical.noise,
      Reading.recovery => f?.shieldLevel == null || f?.shieldLevel == 1
          ? null
          : history?.shieldRecovery?.fractionPerSecond,
      Reading.fps => PerformanceMetric.fps.read(d),
      Reading.frame => PerformanceMetric.frame.read(d),
      Reading.server => PerformanceMetric.server.read(d),
      Reading.ping => PerformanceMetric.ping.read(d),
      Reading.memory => d != null && d.hasVram() ? d.vram.usedMb : null,
      Reading.destination || Reading.arrival => null,
    };
    if (raw == null || !raw.isFinite) return null;
    return raw.toDouble() * (r.unit.startsWith('%') ? 100 : 1);
  }

  String display(Reading r) => switch (r) {
        Reading.destination => flight?.travel?.destination ?? '—',
        Reading.arrival =>
          flight?.travel?.arrival == null ? '—' : flight!.travel!.arrivalTime,
        Reading.recovery when flight?.shieldLevel == 1 => '已充满',
        _ => r.format(number(r)),
      };
}

typedef MetricPoint = (double, double?);

extension MetricWindow on List<MetricPoint> {
  /// Hold the last observed sample up to the cursor, never across a gap.
  double? valueAt(double x) {
    for (final (time, value) in reversed) {
      if (time <= x) return x - time <= 1.5 ? value : null;
    }
    return null;
  }
}

/// Session-local history. All curves use the same end time, even when actor
/// and performance packets arrive at lower rates than the vehicle stream.
class OverviewHistory {
  final _samples = <Reading, ListQueue<(int, double?)>>{};
  final _last = <_Feed, int>{};
  int? _end;
  String? _actor, _shard, _destination;
  QuantumSpeedHistory? _leg;

  void _reset(_Feed feed) {
    _last.remove(feed);
    _samples.removeWhere((r, _) => r._feed == feed);
  }

  void clear({bool shipOnly = false}) {
    _leg = null;
    _destination = null;
    if (shipOnly) {
      _reset(_Feed.flight);
      _reset(_Feed.trip);
    } else {
      _actor = _shard = null;
      _end = null;
      _last.clear();
      _samples.clear();
    }
  }

  void observe(int ms, OverviewValues values,
      {bool actor = true, bool stats = true}) {
    if (_end != null && ms < _end!) clear();
    _end = ms;
    final q = values.flight?.travel;
    if (actor && _actor != values.person?.name) {
      _actor = values.person?.name;
      _reset(_Feed.actor);
    }
    if (stats && _shard != values.performance?.debug?.shardId) {
      _shard = values.performance?.debug?.shardId;
      _reset(_Feed.stats);
    }
    if (_leg != q?.speeds || _destination != q?.destination) {
      _reset(_Feed.trip);
      _leg = q?.speeds;
      _destination = q?.destination;
    }
    for (final feed in _Feed.values) {
      if (feed == _Feed.actor && !actor || feed == _Feed.stats && !stats) {
        continue;
      }
      final last = _last[feed];
      if (last != null && ms - last < (feed == _Feed.stats ? 900 : 90)) {
        continue;
      }
      _last[feed] = ms;
      for (final r in Reading.values) {
        if (r._feed != feed ||
            r == Reading.height ||
            r == Reading.arrival ||
            r == Reading.destination) {
          continue;
        }
        final n = values.number(r);
        final samples = _samples.putIfAbsent(r, ListQueue.new);
        while (samples.isNotEmpty && ms - samples.first.$1 > 300000) {
          samples.removeFirst();
        }
        if (n == null && (samples.isEmpty || samples.last.$2 == null)) continue;
        samples.add((ms, n));
      }
    }
  }

  List<MetricPoint> window(Reading r, int seconds) {
    final samples = _samples[r];
    if (samples == null || samples.isEmpty) return const [];
    final start = _end! - seconds * 1000;
    final gap = r._feed == _Feed.stats ? 2500 : 1500;
    final points = <MetricPoint>[];
    var next = start;
    int? last;
    for (final (ms, y) in samples) {
      if (ms < start) continue;
      final x = (ms - start) / 1000;
      if (y == null || last != null && ms - last > gap) {
        if (points.isNotEmpty && points.last.$2 != null) points.add((x, null));
        next = ms;
      }
      last = ms;
      if (y != null && (ms >= next || ms == samples.last.$1)) {
        points.add((x, y));
        next = ms + seconds * 1000 ~/ 300;
      }
    }
    return points;
  }
}
