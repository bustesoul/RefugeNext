import 'flight_telemetry.dart';
import 'game_connection.dart';
import 'game_telemetry.dart';
import 'game_timeline.dart';
import 'lan_metrics.dart';
import 'performance_telemetry.dart';
import 'personal_telemetry.dart';
import 'quantum_travel.dart';
import 'remote_controls.dart';
import 'sc/telemetry.pb.dart';

Packet? _travel(QuantumReading? q) => q == null
    ? null
    : {
        'phase': q.phase.name,
        'target': q.destination,
        'spool': q.spool,
        'calibration': q.calibration,
        'remaining': q.seconds,
        'eta': q.arrival?.millisecondsSinceEpoch,
        'meters': q.meters,
        'progress': q.progress,
        if (q.speeds != null) 'speed': q.speeds!.current,
      };

List<num>? _trend(ResourceTrend? r) =>
    r == null ? null : [r.fractionPerSecond, r.secondsLeft];

/// JSON maps of the reduced local proto schema exclude unknown wire fields.
/// Events and histories are deliberately absent from snapshots.
Packet snapshot(GameConnectionService game,
    {required bool actor, required bool stats}) {
  final m = game.currentFrame;
  final q = game.flight.value?.frame.travel;
  final h = game.history;
  final person = game.person.value;
  return {
    'kind': 'frame',
    'phase': game.phase.name,
    'session': game.generation,
    if (m != null) ...{
      'vehicle': TelemetryStreamResponse(
        // The current weapon/flight mode belongs to the actor in the SDK.
        // Keep it with every vehicle snapshot, even between actor refreshes.
        actor: m.actor.state.hasOperatorMode()
            ? ActorFrame(
                state: ActorState(operatorMode: m.actor.state.operatorMode))
            : null,
        vehicle: m.hasVehicle() ? m.vehicle : null,
        weapons: m.hasWeapons() ? m.weapons : null,
        turret: m.hasTurret() ? m.turret : null,
      ).writeToJsonMap(),
      if (actor) ...{
        'actor': person == null ? null : m.actor.writeToJsonMap(),
        'notice': person?.notice?.name,
        'mission': game.mission?.writeToJsonMap(),
        'updating': person?.updating,
        'time': m.header.gameTimeUnixMs.toInt(),
      },
      if (stats) 'stats': game.performance.game?.writeToJsonMap(),
      'travel': _travel(q),
      'rates': [
        _trend(h.hydrogenBurn),
        _trend(h.quantumBurn),
        _trend(h.shieldRecovery)
      ],
      'epoch': game.controls.epoch,
      'controls':
          game.phase == GamePhase.live ? capabilities(game.controls) : {},
    }
  };
}

class RemoteHistory extends FlightHistory {
  @override
  ResourceTrend? hydrogenBurn;
  @override
  ResourceTrend? quantumBurn;
  @override
  ResourceTrend? shieldRecovery;
  void rates(List<dynamic> data) {
    ResourceTrend? rate(List<dynamic>? r) =>
        r == null ? null : ResourceTrend(r[0], r[1]);
    hydrogenBurn = rate(data[0]);
    quantumBurn = rate(data[1]);
    shieldRecovery = rate(data[2]);
  }
}

class DashboardData {
  DashboardData(this.controls);
  final RemoteControls controls;
  final history = RemoteHistory();
  final performance = PerformanceHistory();
  final timeline = GameTimeline();
  GameFlight? flight;
  PersonalReading? person;
  QuantumSpeedHistory? _speeds;
  int? _leg;
  GamePhase phase = GamePhase.waitingGame;
  int? _session;
  bool get ready =>
      flight != null || person != null || performance.game != null;

  void reset() {
    controls.cancel();
    flight = null;
    person = null;
    _speeds = null;
    history.clear();
    performance.clear();
    timeline.clear();
    phase = GamePhase.waitingGame;
    _session = null;
  }

  void _begin(int id) {
    if (_session != id) {
      reset();
      _session = id;
    }
  }

  void event(Packet p) {
    _begin(p['session']);
    timeline.receive(TimelineEntry(
        DateTime.fromMillisecondsSinceEpoch(p['time']),
        TimelineKind.values.byName(p['event']),
        p['text']));
  }

  QuantumReading? _quantum(Packet? q, int ms) {
    if (q == null || !q.containsKey('speed')) _speeds = null;
    if (q == null) return null;
    if (q.containsKey('speed')) {
      (_speeds ??= QuantumSpeedHistory()).addRemote(ms, q['speed']);
    }
    return QuantumReading(QuantumPhase.values.byName(q['phase']),
        destination: q['target'],
        spool: q['spool'],
        calibration: q['calibration'],
        seconds: q['remaining'],
        arrival: q['eta'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(q['eta']),
        meters: q['meters'],
        progress: q['progress'],
        speeds: _speeds);
  }

  void accept(Packet p, int ms) {
    _begin(p['session']);
    phase = GamePhase.values.byName(p['phase']);
    if (p['vehicle'] == null) {
      controls.cancel();
      flight = null;
      person = null;
      performance.clear();
      history.clear();
      _speeds = null;
      return;
    }
    if (p.containsKey('actor')) {
      person = p['actor'] == null
          ? null
          : PersonalReading.decode(ActorFrame()..mergeFromJsonMap(p['actor']),
              notice: p['notice'] == null
                  ? null
                  : LifeNotice.values.byName(p['notice']),
              updating: p['updating'],
              mission: p['mission'] == null
                  ? null
                  : TrackedMission.fromDetails(
                      ContractDetails()..mergeFromJsonMap(p['mission']),
                      p['time']));
    }
    if (p.containsKey('stats')) {
      performance.observe(
          p['stats'] == null
              ? null
              : (GameFrame()..mergeFromJsonMap(p['stats'])),
          ms);
    }
    if (_leg != p['leg']) {
      _leg = p['leg'];
      _speeds = null;
    }
    final next = GameFlight.decode(
        TelemetryStreamResponse()..mergeFromJsonMap(p['vehicle']),
        remote: true,
        remoteTravel: _quantum(p['travel'], ms));
    if (next?.ship != flight?.ship) history.clear(shipOnly: true);
    flight = next;
    final f = flight?.frame;
    if (f != null && phase == GamePhase.live) {
      history.add(ms, f.speed,
          altitude: f.altitude,
          radarAltitude: f.radarAltitude,
          hydrogen: f.hydrogen,
          quantum: f.quantum,
          shield: f.shieldLevel);
    }
    history.rates(p['rates']);
    if (phase == GamePhase.live) {
      history.overview.observe(
          ms, OverviewValues(f, person, performance, history),
          actor: p.containsKey('actor'), stats: p.containsKey('stats'));
    }
    controls.refresh(p['epoch'], phase == GamePhase.live ? p['controls'] : {});
  }

  void dispose() {
    controls.dispose();
    timeline.dispose();
  }
}
