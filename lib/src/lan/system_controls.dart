import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:grpc/grpc.dart';

import 'personal_telemetry.dart';
import 'sc/telemetry.pb.dart';
import 'system_telemetry.dart';
import 'tactical_telemetry.dart';

/// Keep the game action allowlist separate from what the game advertises.
/// Only controls with an explicit mapping can send a single tap.
enum SystemControl {
  engines('v_power_toggle_thrusters', power: PowerGroup.engines),
  weapons('v_power_toggle_weapons', power: PowerGroup.weapons),
  shields('v_power_toggle_shields', power: PowerGroup.shieldGenerators),
  doors('v_toggle_all_doors'),
  locks('v_toggle_all_doorlocks'),
  lights('v_lights'),
  transformation('v_transform_deploy', reverse: 'v_transform_retract'),
  gear('v_toggle_landing_system'),
  vtol('v_vtol_toggle'),
  // The UI shows coupled, so read ifcs_coupled directly even though the
  // game names the toggle after decoupling.
  coupled('v_ifcs_vector_decoupling_toggle', assist: Assist.coupled),
  cruise('v_ifcs_throttle_swap_mode', assist: Assist.cruise),
  speed('v_ifcs_speed_limiter_toggle', assist: Assist.speed),
  gravity('v_ifcs_gravity_compensation_toggle', assist: Assist.gravity),
  gSafe('v_ifcs_toggle_gforce_safety', assist: Assist.gSafe),
  wind('v_ifcs_wind_compensation_toggle', assist: Assist.wind),
  nightVision('v_light_amplification_toggle', assist: Assist.nightVision);

  const SystemControl(this.command, {this.reverse, this.power, this.assist});
  final String command;
  // Only transformation uses separate forward and reverse commands.
  final String? reverse;
  final PowerGroup? power;
  final Assist? assist;

  static final byPower = {
    for (final c in values)
      if (c.power != null) c.power!: c
  };
  static final byAssist = {
    for (final c in values)
      if (c.assist != null) c.assist!: c
  };

  String? action(bool desired, Set<String> allowed) {
    final id = desired ? command : reverse ?? command;
    return allowed.contains(id) ? id : null;
  }

  bool? value(SystemTelemetry data) {
    if (power != null) return data.power[power];
    if (assist != null) return data.assists[assist]?.enabled;
    return switch (this) {
      doors => data.doorsOpen,
      locks => data.locked,
      lights => data.lights,
      transformation => _deployed(data.transformation),
      gear => _deployed(data.gear),
      vtol => _deployed(data.vtol),
      _ => null,
    };
  }

  static bool? _deployed(Deployment? d) =>
      d == null || d.moving ? null : d == Deployment.deployed;
}

/// Keep each locally changed setting until the offline simulation closes.
SystemTelemetry applySimulationControls(
    SystemTelemetry data, Map<SystemControl, bool> changes) {
  if (changes.isEmpty) return data;
  final power = {...data.power}, assists = {...data.assists};
  for (final entry in changes.entries) {
    final c = entry.key;
    if (c.power != null) power[c.power!] = entry.value;
    if (c.assist != null) {
      assists[c.assist!] = entry.value ? SwitchState.on : SwitchState.off;
    }
  }
  Deployment? state(SystemControl c, Deployment? initial) =>
      switch (changes[c]) {
        true => Deployment.deployed,
        false => Deployment.retracted,
        null => initial,
      };
  return SystemTelemetry(
      Map.unmodifiable(power),
      Map.unmodifiable(assists),
      changes[SystemControl.lights] ?? data.lights,
      changes[SystemControl.doors] ?? data.doorsOpen,
      changes[SystemControl.locks] ?? data.locked,
      state(SystemControl.gear, data.gear),
      state(SystemControl.vtol, data.vtol),
      state(SystemControl.transformation, data.transformation));
}

/// Quick actions acknowledge receipt only. Power telemetry still guards
/// against stale remote commands.
enum QuickAction {
  power('电源', 'v_power_toggle'),
  ping('扫描 Ping', 'v_invoke_ping'),
  reset('重置峰值过载', 'v_ifcs_reset_gmeter_max'),
  nav('切至 NAV', 'v_master_mode_set_nav'),
  scm('切至 SCM', 'v_master_mode_set_scm'),
  flight('飞行模式', 'v_set_flight_mode'),
  guns('炮击模式', 'v_set_guns_mode'),
  scan('扫描模式', 'v_set_scan_mode'),
  mining('采矿模式', 'v_set_mining_mode'),
  salvage('打捞模式', 'v_set_salvage_mode'),
  refuel('加油模式', 'v_set_refuel_mode'),
  quantum('量子模式', 'v_set_quantum_mode'),
  drive('切换量子引擎', 'v_toggle_qdrive_engagement');

  const QuickAction(this.label, this.command);
  final String label, command;
}

typedef _Status = TriggerGameActionStatus;
typedef ActionSender = Future<TriggerGameActionStatus> Function(String action);
typedef _Seat = ({String player, String ship, String seat, Activity activity});

class _Pending {
  _Pending(this.desired);
  final bool? desired;
  final result = Completer<String?>();
  late final Timer timeout;
  bool accepted = false;
}

/// Lives on the verified local game connection, independent of dashboard routes.
class SystemControls extends ChangeNotifier {
  int _epoch = 0;
  int get epoch => _epoch;
  bool? get powerState => _latest?.allPowerOn;
  static const _timeout = '游戏状态未更新';
  Set<String> _actions = const {};
  ActionSender? _send;
  _Seat? _seat;
  SystemTelemetry? _latest;
  Map<WeaponSetting, bool> _weapons = const {};
  final _pending = <Enum, _Pending>{};

  void connect(Set<String> actions, ActionSender sender) {
    disconnect();
    _actions = Set.unmodifiable(actions);
    _send = sender;
  }

  void disconnect() {
    _actions = const {};
    _send = null;
    suspend();
  }

  void suspend() {
    _epoch++;
    _seat = null;
    _latest = null;
    _weapons = const {};
    for (final item in _pending.values) {
      item.timeout.cancel();
      item.result.complete(null);
    }
    _pending.clear();
  }

  /// Returns true when a frame must be published even inside the chart throttle.
  bool observe(SystemTelemetry? data,
      {required String player,
      required String ship,
      required String seat,
      required Activity activity,
      Map<WeaponSetting, bool> weapons = const {}}) {
    final next = data == null && weapons.isEmpty
        ? null
        : (player: player, ship: ship, seat: seat, activity: activity);
    final changed = next != _seat;
    if (changed) suspend();
    _seat = next;
    _latest = data;
    _weapons = weapons;
    if (_pending.isEmpty) return changed;
    for (final c in _pending.keys.toList()) {
      final item = _pending[c]!;
      if (item.accepted && _confirmed(c, item)) {
        _finish(c, item, null);
      }
    }
    return true;
  }

  bool _confirmed(Enum c, _Pending item) {
    if (c is WeaponSetting) return _weapons[c] == item.desired;
    return c is SystemControl &&
        _latest != null &&
        c.value(_latest!) == item.desired;
  }

  bool busy(Enum c) => _pending.containsKey(c);

  bool canRun(QuickAction action) =>
      _seat?.activity == Activity.pilot &&
      _latest != null &&
      (action != QuickAction.power || _latest!.allPowerOn != null) &&
      _send != null &&
      _actions.contains(action.command);

  Future<String?> run(QuickAction action) {
    if (!canRun(action)) return Future.value('当前状态不支持此操作');
    return _dispatch(action, action.command, null);
  }

  bool canToggle(WeaponSetting setting, bool current) =>
      (_seat?.activity == Activity.pilot ||
          _seat?.activity == Activity.gunner) &&
      _weapons[setting] == current &&
      _send != null &&
      _actions.contains(setting.command);

  Future<String?> toggleWeapon(WeaponSetting setting, bool current) {
    if (!canToggle(setting, current)) return Future.value('当前状态不支持此操作');
    return _dispatch(setting, setting.command, !current);
  }

  String? _resolve(SystemControl c, bool current) {
    final data = _latest;
    final activity = _seat?.activity;
    if (data == null || c.value(data) != current || _send == null) return null;
    if (activity != Activity.pilot) {
      // Only ship-wide seat actions have an unambiguous target outside the cockpit.
      if (activity != Activity.crew &&
          activity != Activity.gunner &&
          activity != Activity.seated) {
        return null;
      }
      if (c != SystemControl.doors && c != SystemControl.locks) return null;
    }
    return c.action(!current, _actions);
  }

  bool available(SystemControl c, bool current) => _resolve(c, current) != null;

  Future<String?> request(SystemControl c, bool current) {
    if (busy(c)) return Future.value();
    final action = _resolve(c, current);
    if (action == null) return Future.value('当前状态不支持此操作');
    return _dispatch(c, action, !current);
  }

  Future<String?> _dispatch(Enum c, String action, bool? desired) {
    if (busy(c)) return Future.value();
    final item = _pending[c] = _Pending(desired);
    item.timeout =
        Timer(const Duration(seconds: 5), () => _finish(c, item, _timeout));
    unawaited(_run(c, item, action));
    notifyListeners();
    return item.result.future;
  }

  Future<void> _run(Enum c, _Pending item, String action) async {
    try {
      final status = await _send!(action);
      if (_pending[c] != item) return;
      if (status == _Status.TRIGGER_GAME_ACTION_STATUS_OK) {
        if (c is QuickAction) {
          _finish(c, item, '游戏已接收「${c.label}」指令');
          return;
        }
        item.accepted = true;
        if (_confirmed(c, item)) {
          _finish(c, item, null);
        }
        return;
      }
      _finish(
          c,
          item,
          switch (status) {
            _Status.TRIGGER_GAME_ACTION_STATUS_MAP_INACTIVE => '当前席位或模式不支持此操作',
            _Status.TRIGGER_GAME_ACTION_STATUS_UNKNOWN_ACTION => '游戏不支持此操作',
            _Status.TRIGGER_GAME_ACTION_STATUS_RATE_LIMITED => '操作过于频繁，请稍后再试',
            _Status.TRIGGER_GAME_ACTION_STATUS_FILTERED => '游戏暂时禁止此操作',
            _Status.TRIGGER_GAME_ACTION_STATUS_HOLD_NOT_ALLOWED => '游戏不支持此按键方式',
            _ => '游戏未能执行操作',
          });
    } catch (e) {
      if (_pending[c] != item) return;
      final reason = switch (e) {
        GrpcError(code: StatusCode.unauthenticated) => '游戏口令已失效，请重新连接',
        GrpcError(code: StatusCode.permissionDenied) => '游戏未授权控制，请检查游戏设置',
        GrpcError(code: StatusCode.resourceExhausted) => '操作过于频繁，请稍后再试',
        TimeoutException() ||
        GrpcError(code: StatusCode.deadlineExceeded) =>
          _timeout,
        _ => '无法执行操作，请检查游戏连接',
      };
      if (e is GrpcError &&
          (e.code == StatusCode.unauthenticated ||
              e.code == StatusCode.permissionDenied)) {
        _actions = const {};
      }
      _finish(c, item, reason);
    }
  }

  void _finish(Enum c, _Pending item, String? error) {
    if (_pending[c] != item) return;
    _pending.remove(c);
    item.timeout.cancel();
    item.result.complete(error);
    notifyListeners();
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
