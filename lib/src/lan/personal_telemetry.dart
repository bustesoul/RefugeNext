import 'dart:math';

import 'sc/telemetry.pb.dart';

enum Activity {
  walking('步行'),
  eva('EVA'),
  pilot('驾驶'),
  gunner('炮手'),
  crew('乘员'),
  seated('就座'),
  unknown('—');

  const Activity(this.label);
  final String label;

  static Activity fromState(ActorState state) => switch (state.locomotion) {
        1 => walking,
        2 => eva,
        _ => switch (state.crewRole) {
            1 => pilot,
            2 => gunner,
            3 => crew,
            _ => state.locomotion == 3 ? seated : unknown,
          }
      };
}

enum LifeNotice {
  downed('已倒地'),
  dead('已死亡'),
  respawn('已复活');

  const LifeNotice(this.label);
  final String label;
}

class TrackedMission {
  const TrackedMission(
      {this.id = '',
      required this.title,
      required this.giver,
      required this.objective,
      required this.completed,
      required this.total,
      this.secondsLeft});
  final String id, title, giver, objective;
  String get key => id.isEmpty ? title : id;
  String get displayTitle => title.isEmpty ? '未命名任务' : title;
  final int completed, total;
  final int? secondsLeft;

  factory TrackedMission.fromDetails(ContractDetails details, int gameTime) {
    final end = details.endsAtUnixMs.toInt();
    return TrackedMission(
        id: details.contractId.trim(),
        title: details.title.trim(),
        giver: details.giverName.trim(),
        objective: details.currentObjective.text.trim(),
        completed: details.objectivesCompleted,
        total: details.objectivesTotal,
        secondsLeft: end > 0 && gameTime > 0
            ? (max(0, end - gameTime) + 999) ~/ 1000
            : null);
  }
}

class PersonalReading {
  const PersonalReading(
      {this.name = '',
      this.activity = Activity.unknown,
      this.notice,
      this.balance,
      this.crime,
      this.places = const [],
      this.jurisdiction = '',
      this.armistice,
      this.health,
      this.oxygen,
      this.food,
      this.water,
      this.heartRate,
      this.bodyTemp,
      this.intoxication,
      this.gravity,
      this.pressure,
      this.outsideTemp,
      this.radiation,
      this.breathable,
      this.mission,
      this.updating = false});

  final String name, jurisdiction;
  final Activity activity;
  final LifeNotice? notice;
  final int? balance, crime, intoxication;
  final List<String> places;
  final bool? armistice, breathable;
  final double? health,
      oxygen,
      food,
      water,
      heartRate,
      bodyTemp,
      gravity,
      pressure,
      outsideTemp,
      radiation;
  final TrackedMission? mission;
  final bool updating;

  static double? _ratio(Gauge g) =>
      g.max.isFinite && g.max > 0 && g.current.isFinite && g.current >= 0
          ? (g.current / g.max).clamp(0.0, 1.0)
          : null;
  static double? _value(double n) => n.abs() < 1e30 ? n : null;

  factory PersonalReading.decode(ActorFrame actor,
      {LifeNotice? notice, TrackedMission? mission, bool updating = false}) {
    final state = actor.state,
        loc = state.location,
        v = actor.vitals,
        env = actor.environment;
    // Zero is a valid default for proto3 scalars such as CrimeStat, pressure
    // and radiation, but an absent parent message has no readings.
    return PersonalReading(
        name: state.playerName.trim(),
        activity: Activity.fromState(state),
        notice: notice,
        balance: actor.hasState() ? state.uecBalance.toInt() : null,
        crime: actor.hasState() ? state.crimeStat : null,
        places: [
          for (final p in loc.hierarchy)
            if (p.displayName.trim().isNotEmpty) p.displayName.trim()
        ],
        jurisdiction: loc.jurisdiction.displayName.trim(),
        armistice: state.hasLocation() ? loc.armisticeZone : null,
        health: _ratio(v.health),
        oxygen: _ratio(v.oxygen),
        food: _ratio(v.hunger),
        water: _ratio(v.thirst),
        heartRate:
            v.hasHeartRate() && v.heartRate >= 0 ? _value(v.heartRate) : null,
        bodyTemp:
            v.hasBodyTemperature() ? _value(v.bodyTemperature.current) : null,
        intoxication: actor.hasVitals() &&
                v.intoxicationLevel >= 0 &&
                v.intoxicationLevel <= 3
            ? v.intoxicationLevel
            : null,
        gravity: actor.hasVitals() ? _value(v.gravity) : null,
        pressure: actor.hasVitals() && v.pressure >= 0
            ? _value(v.pressure * 1013.25)
            : null,
        outsideTemp:
            actor.hasEnvironment() ? _value(env.externalTemperature) : null,
        radiation: actor.hasEnvironment() && env.ambientRadiationRate >= 0
            ? _value(env.ambientRadiationRate)
            : null,
        breathable: actor.hasEnvironment() ? env.breathableAtmosphere : null,
        mission: mission,
        updating: updating);
  }
}

/// Consume all unique frames before display throttling. Contract details and
/// life events can be sent only once, even while the dashboard is closed.
class PersonalTracker {
  int _revision = 0, _noticeUntil = 0;
  ContractDetails? _details;
  ContractDetails? get details => _details;
  LifeNotice? _notice;
  String _player = '';
  void clear() {
    _revision = 0;
    _details = null;
    _notice = null;
    _player = '';
  }

  int get revision => _revision;

  PersonalReading? observe(TelemetryStreamResponse frame, int now) {
    final actor = frame.actor;
    final state = actor.state;
    if (state.playerName.isNotEmpty) {
      if (_player.isNotEmpty && _player != state.playerName) clear();
      _player = state.playerName;
    }
    if (now >= _noticeUntil) _notice = null;
    for (final event in frame.events.events) {
      switch (event.type) {
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_SPAWN:
          _notice = null;
          continue;
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_RESPAWN:
          _notice = LifeNotice.respawn;
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_DOWNED:
          _notice = LifeNotice.downed;
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_DEAD:
          _notice = LifeNotice.dead;
        default:
          continue;
      }
      _noticeUntil = now + 5000;
    }
    final contract = state.trackedContract;
    if (_revision != contract.revision) {
      _revision = contract.revision;
      _details = null;
    }
    if (_revision != 0 && contract.hasDetails()) _details = contract.details;
    if (!frame.hasActor() && _notice == null) return null;
    return PersonalReading.decode(actor,
        notice: _notice,
        updating: _revision != 0 && _details == null,
        mission: _details == null
            ? null
            : TrackedMission.fromDetails(
                _details!, frame.header.gameTimeUnixMs.toInt()));
  }
}

double _previewPulse(double t) =>
    76 + 9 * sin(t / 4) + 3 * sin(t * 1.7) + 16 * pow(sin(t / 13), 8);
PersonalReading previewPerson(double t) => PersonalReading(
    name: 'Refuge',
    activity: Activity.pilot,
    balance: 1286400,
    crime: 0,
    places: const ['斯坦顿', '微科技', '新巴贝奇'],
    jurisdiction: '微科技',
    armistice: true,
    health: .98,
    oxygen: .99,
    food: .86 - t % 600 / 3000,
    water: .72 - t % 600 / 2400,
    heartRate: _previewPulse(t),
    bodyTemp: 36.5,
    intoxication: 0,
    gravity: 1,
    pressure: 1013.25,
    outsideTemp: 21,
    radiation: 0,
    breathable: true,
    mission: TrackedMission(
        title: '紧急医疗物资运输',
        giver: '微科技',
        objective: '将医疗物资送至新巴贝奇太空港',
        completed: 2,
        total: 3,
        secondsLeft: 1800 - t.floor() % 1800));
