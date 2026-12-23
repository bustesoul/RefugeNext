import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'personal_telemetry.dart';
import 'sc/telemetry.pb.dart';
import 'tactical_telemetry.dart';

enum EventCategory {
  character('角色'),
  balance('收支'),
  mission('任务'),
  environment('位置与环境'),
  flight('飞行'),
  combat('战斗');

  const EventCategory(this.label);
  final String label;
}

enum TimelineKind {
  spawn,
  death,
  enterSeat,
  leaveSeat,
  respawn,
  downed,
  credit,
  debit,
  location,
  zone,
  crime,
  mission,
  quantum,
  landing,
  hit,
  missile,
  shield,
  vacuum;

  EventCategory get category => switch (this) {
        spawn || death || respawn || downed || crime => EventCategory.character,
        credit || debit => EventCategory.balance,
        mission => EventCategory.mission,
        location || zone || vacuum => EventCategory.environment,
        enterSeat || leaveSeat || quantum || landing => EventCategory.flight,
        hit || missile || shield => EventCategory.combat,
      };

  bool get native => switch (this) {
        spawn || death || enterSeat || leaveSeat || respawn || downed => true,
        _ => false,
      };
}

class TimelineEntry {
  const TimelineEntry(this.time, this.kind, this.text);
  final DateTime time;
  final TimelineKind kind;
  final String text;
}

/// One in-memory log per connection. Observe every unique frame, including
/// one-shot events arriving between two dashboard repaints.
class GameTimeline extends ChangeNotifier {
  GameTimeline();
  ValueChanged<TimelineEntry>? onEvent;
  void receive(TimelineEntry entry) {
    _entries.add(entry);
    notifyListeners();
  }

  GameTimeline.preview() {
    final now = DateTime.now();
    void sample(int minutes, TimelineKind kind, String text) => _entries.add(
        TimelineEntry(now.subtract(Duration(minutes: minutes)), kind, text));
    sample(26, TimelineKind.spawn, '角色进入游戏');
    sample(22, TimelineKind.mission, '开始追踪 · 紧急医疗物资运输');
    sample(18, TimelineKind.enterSeat, '进入英仙座驾驶席');
    sample(10, TimelineKind.quantum, '开始跃迁');
    sample(6, TimelineKind.location, '抵达新巴贝奇');
    sample(2, TimelineKind.credit, '余额 +35,000 aUEC');
  }

  static final _amount = NumberFormat.decimalPattern('en_US');
  final _entries = <TimelineEntry>[];
  int get length => _entries.length;
  TimelineEntry operator [](int newestFirst) =>
      _entries[length - 1 - newestFirst];

  String _player = '';
  PersonalReading? _previous;
  TrackedMission? _mission;
  bool _missionKnown = false;
  _ShipSnapshot? _ship;

  void resetBaseline() {
    _previous = null;
    _mission = null;
    _missionKnown = false;
    _ship = null;
  }

  void clear() {
    _player = '';
    resetBaseline();
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }

  void observe(TelemetryStreamResponse frame, PersonalReading? reading) {
    final name = frame.actor.state.playerName.trim();
    if (name.isNotEmpty) {
      if (_player.isNotEmpty && _player != name) clear();
      _player = name;
    }
    final count = length;
    final ms = frame.header.gameTimeUnixMs.toInt();
    // The frame clock is UTC Unix time, not the accelerated universe clock.
    late final time = ms > 0 && ms <= 8640000000000000
        ? DateTime.fromMillisecondsSinceEpoch(ms)
        : DateTime.now();
    void add(TimelineKind kind, String text) {
      final entry = TimelineEntry(time, kind, text);
      _entries.add(entry);
      onEvent?.call(entry);
    }

    final ship =
        frame.vehicle.hasState() ? _ShipSnapshot(frame.vehicle.state) : null;
    for (final e in frame.events.events) {
      switch (e.type) {
        case GameEvent_GameEventType.GAME_EVENT_TYPE_UNSPECIFIED:
          continue;
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_SPAWN:
          add(TimelineKind.spawn, '角色进入游戏');
          resetBaseline();
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_DEAD:
          add(TimelineKind.death, '角色死亡');
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_RESPAWN:
          add(TimelineKind.respawn, '角色复活');
          resetBaseline();
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_DOWNED:
          add(TimelineKind.downed, '角色倒地');
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_ENTER_SEAT:
          add(TimelineKind.enterSeat, '进入${_seat(ship, reading)}');
        case GameEvent_GameEventType.GAME_EVENT_TYPE_ACTOR_LEAVE_SEAT:
          add(TimelineKind.leaveSeat, '离开${_seat(_ship, _previous)}');
      }
    }
    _observePerson(frame.actor.hasState() ? reading : null, add);
    final previous = _ship;
    if (ship != null &&
        previous != null &&
        previous.shipClass == ship.shipClass &&
        previous.name == ship.name) {
      ship.compare(previous, add);
    }
    _ship = ship;
    if (count != length) notifyListeners();
  }

  String _seat(_ShipSnapshot? ship, PersonalReading? person) {
    final seat = switch (person?.activity) {
      Activity.pilot => '驾驶席',
      Activity.gunner => '炮塔席',
      Activity.crew => '乘员席',
      _ => '座位',
    };
    return '${ship?.name ?? ''}$seat';
  }

  void _observePerson(PersonalReading? current, _Record add) {
    final old = _previous;
    _previous = current;
    if (current == null || old == null) {
      _missionKnown = current != null && !current.updating;
      _mission = current?.mission;
      return;
    }
    if (current.balance != null && old.balance != null) {
      final delta = current.balance! - old.balance!;
      if (delta != 0) {
        add(delta > 0 ? TimelineKind.credit : TimelineKind.debit,
            '余额 ${delta > 0 ? "+" : ""}${_amount.format(delta)} aUEC');
      }
    }
    final place = current.places.lastOrNull;
    if (place != null && old.places.isNotEmpty && old.places.last != place) {
      add(TimelineKind.location, '抵达$place');
    }
    if (old.armistice != null &&
        current.armistice != null &&
        old.armistice != current.armistice) {
      add(TimelineKind.zone, current.armistice! ? '进入停火区' : '离开停火区');
    }
    if (old.crime != null &&
        current.crime != null &&
        old.crime != current.crime) {
      add(TimelineKind.crime, '犯罪等级 ${old.crime} → ${current.crime}');
    }
    if ((old.pressure ?? 0) > 0 &&
        current.pressure == 0 &&
        current.breathable == false) {
      add(TimelineKind.vacuum, '进入真空环境');
    }

    // Details can arrive after the new revision. Never treat pending details
    // as a cancellation, or loss of tracking as proof of success/failure.
    if (current.updating) return;
    final job = current.mission;
    final prior = _mission;
    _mission = job;
    if (!_missionKnown) {
      _missionKnown = true;
      return;
    }
    if (job == null) {
      if (prior != null) {
        add(TimelineKind.mission, '停止追踪 · ${prior.displayTitle}');
      }
    } else if (prior == null || prior.key != job.key) {
      add(TimelineKind.mission, '开始追踪 · ${job.displayTitle}');
    } else if (job.completed > prior.completed && job.total > 0) {
      add(TimelineKind.mission,
          '${job.displayTitle} · ${job.completed}/${job.total}');
    }
  }
}

typedef _Record = void Function(TimelineKind kind, String text);

class _ShipSnapshot {
  _ShipSnapshot(VehicleState state)
      : name = state.name.trim(),
        shipClass = state.className.trim(),
        landed = state.flight.hasState() ? state.flight.state.isLanded : null,
        jumping = state.quantumTravel.state ==
                QuantumTravelState.QUANTUM_TRAVEL_STATE_UNSPECIFIED
            ? null
            : state.quantumTravel.state ==
                QuantumTravelState.QUANTUM_TRAVEL_STATE_TRAVELING,
        target = state.quantumTravel.destination.displayName.trim(),
        shield = state.hasShields() ? state.shields.level : null,
        hit = Signal.decode(state.annunciators.hit),
        missile = Signal.decode(state.annunciators.misl);
  final String name, shipClass, target;
  final bool? landed, jumping;
  final double? shield;
  final Signal hit, missile;

  static bool _alarm(Signal old, Signal next) =>
      (old == Signal.nominal || old == Signal.off) &&
      (next == Signal.minor || next == Signal.major);

  void compare(_ShipSnapshot old, _Record add) {
    if (landed != null && old.landed != null && landed != old.landed) {
      add(TimelineKind.landing, landed! ? '舰船降落' : '舰船起飞');
    }
    if (jumping != null && old.jumping != null && jumping != old.jumping) {
      final dest = target.isEmpty ? old.target : target;
      add(TimelineKind.quantum,
          jumping! ? (dest.isEmpty ? '开始跃迁' : '开始跃迁 · $dest') : '跃迁结束');
    }
    if (_alarm(old.hit, hit)) add(TimelineKind.hit, '舰船受击');
    if (_alarm(old.missile, missile)) add(TimelineKind.missile, '导弹警报');
    if ((old.shield ?? 0) > 0 && shield == 0) {
      add(TimelineKind.shield, '护盾降至 0%');
    }
  }
}
