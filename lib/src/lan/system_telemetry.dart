import 'sc/telemetry.pb.dart';

enum Deployment {
  retracted('已收起'),
  deploying('展开中'),
  deployed('已展开'),
  retracting('收起中');

  const Deployment(this.label);
  final String label;
  bool get moving => this == deploying || this == retracting;

  static Deployment? decode(int code) => switch (code) {
        1 => retracted,
        2 => deploying,
        3 => deployed,
        4 => retracting,
        _ => null,
      };
}

enum PowerGroup {
  reactor('发电机'),
  engines('引擎'),
  weapons('武器'),
  coolers('冷却器'),
  lifeSupport('生命维持'),
  gravity('重力发生器'),
  sensors('传感器'),
  shieldGenerators('护盾发生器'),
  shieldEmitters('护盾发射器');

  const PowerGroup(this.label);
  final String label;
}

enum Assist {
  coupled('耦合'),
  cruise('巡航'),
  aim('瞄准辅助 ESP'),
  speed('速度限制'),
  gravity('重力补偿'),
  gSafe('过载保护'),
  proximity('防撞辅助'),
  landing('降落辅助'),
  stability('稳定辅助'),
  wind('风力补偿'),
  core('飞控核心'),
  attitude('姿态保持'),
  course('航迹预测'),
  nightVision('夜视增强'),
  brakeBoost('刹车联动加力'),
  boostOverride('加力时解除过载保护'),
  scmHud('SCM 高级显示'),
  navHud('NAV 高级显示'),
  labels('目标与航点标签');

  const Assist(this.label);
  final String label;
}

/// As in StarDeck, the system switch follows the pilot's setting (enabled).
/// The flight instruments separately reflect what is in effect (active).
enum SwitchState {
  on(true, true),
  off(false, false),
  standby(true, false),
  activeOnly(false, true);

  const SwitchState(this.enabled, this.active);
  final bool enabled, active;
  String get label => enabled ? '开启' : '关闭';

  static SwitchState _toggle(bool value) => value ? on : off;
  static SwitchState? _read(bool present, Availability setting) {
    if (!present) return null;
    if (setting.enabled == setting.active) return _toggle(setting.enabled);
    return setting.enabled ? standby : activeOnly;
  }
}

/// Vehicle-wide status only. A warning lamp or an individual weapon's power
/// state cannot be used to infer a system group's power switch.
class SystemTelemetry {
  const SystemTelemetry(this.power, this.assists, this.lights, this.doorsOpen,
      this.locked, this.gear, this.vtol, this.transformation);

  final Map<PowerGroup, bool> power;

  /// StarDeck's AllPowerOn is an AND across all nine groups. The enclosing
  /// power message can be absent even when the rest of the vehicle is present.
  bool? get allPowerOn => power.length == PowerGroup.values.length
      ? power.values.every((on) => on)
      : null;

  final Map<Assist, SwitchState?> assists;
  final bool lights;
  final bool? doorsOpen, locked;
  final Deployment? gear, vtol, transformation;

  static SystemTelemetry? decode(VehicleState state) {
    if (!state.hasPower() &&
        !state.hasDoors() &&
        !state.hasLightsEnabled() &&
        !state.hasFlight() &&
        !state.hasQuantumTravel() &&
        state.name.isEmpty &&
        state.className.isEmpty) {
      return null;
    }
    final p = state.power, f = state.flight, s = f.settings, d = state.doors;
    // Proto3 false values are omitted inside a present group. An absent
    // power/settings group leaves all of its readings unknown.
    final read = SwitchState._read, toggle = SwitchState._toggle;
    return SystemTelemetry(
      state.hasPower()
          ? Map.unmodifiable(<PowerGroup, bool>{
              PowerGroup.reactor: p.powerplants,
              PowerGroup.engines: p.engines,
              PowerGroup.weapons: p.weapons,
              PowerGroup.coolers: p.coolers,
              PowerGroup.lifeSupport: p.lifeSupport,
              PowerGroup.gravity: p.gravityGenerators,
              PowerGroup.sensors: p.sensors,
              PowerGroup.shieldGenerators: p.shieldGenerators,
              PowerGroup.shieldEmitters: p.shieldEmitters,
            })
          : const {},
      f.hasSettings()
          ? Map.unmodifiable(<Assist, SwitchState?>{
              Assist.coupled: read(s.hasIfcsCoupled(), s.ifcsCoupled),
              Assist.cruise: read(s.hasIfcsCruiseMode(), s.ifcsCruiseMode),
              Assist.aim: read(s.hasIfcsEsp(), s.ifcsEsp),
              Assist.speed: read(s.hasIfcsSpeedLimiter(), s.ifcsSpeedLimiter),
              Assist.gravity: read(
                  s.hasIfcsGravityCompensation(), s.ifcsGravityCompensation),
              Assist.gSafe: read(s.hasIfcsGSafe(), s.ifcsGSafe),
              Assist.proximity:
                  read(s.hasIfcsProximityAssist(), s.ifcsProximityAssist),
              Assist.landing: read(s.hasIfcsProximityAssistLanding(),
                  s.ifcsProximityAssistLanding),
              Assist.stability: read(s.hasIfcsStability(), s.ifcsStability),
              Assist.wind:
                  read(s.hasIfcsWindCompensation(), s.ifcsWindCompensation),
              Assist.core: read(s.hasIfcsCore(), s.ifcsCore),
              Assist.attitude:
                  read(s.hasIfcsCommandBehaviour(), s.ifcsCommandBehaviour),
              Assist.course: toggle(s.coursePrediction),
              Assist.nightVision: toggle(s.flightLightAmplification),
              Assist.brakeBoost: toggle(s.ifcsSpacebreakEnablesBoost),
              Assist.boostOverride: toggle(s.ifcsGSafeDisabledByBoost),
              Assist.scmHud: toggle(s.advancedHudEnabledScm),
              Assist.navHud: toggle(s.advancedHudEnabledNav),
              Assist.labels: toggle(s.advancedHudLabels),
            })
          : const {},
      state.lightsEnabled,
      switch (d.openState) {
        VehicleDoorState_DoorOpenState.DOOR_OPEN_STATE_OPENED => true,
        VehicleDoorState_DoorOpenState.DOOR_OPEN_STATE_CLOSED => false,
        _ => null,
      },
      switch (d.lockState) {
        VehicleDoorState_DoorLockState.DOOR_LOCK_STATE_LOCKED => true,
        VehicleDoorState_DoorLockState.DOOR_LOCK_STATE_UNLOCKED => false,
        _ => null,
      },
      Deployment.decode(f.state.gear),
      Deployment.decode(f.state.vtol),
      Deployment.decode(f.state.transformation),
    );
  }

  static SystemTelemetry preview(
      {required bool landing, required bool quantum}) {
    final position = landing ? Deployment.deployed : Deployment.retracted;
    return SystemTelemetry(
      Map.unmodifiable({
        for (final group in PowerGroup.values)
          group: switch (group) {
            PowerGroup.weapons => !landing && !quantum,
            PowerGroup.shieldGenerators ||
            PowerGroup.shieldEmitters =>
              !quantum,
            _ => true,
          }
      }),
      Map.unmodifiable({
        for (final assist in Assist.values)
          assist: switch (assist) {
            Assist.cruise => SwitchState._toggle(!landing),
            Assist.landing ||
            Assist.nightVision =>
              SwitchState._toggle(landing),
            Assist.aim => SwitchState._toggle(!quantum),
            Assist.wind ||
            Assist.brakeBoost ||
            Assist.boostOverride =>
              SwitchState.off,
            Assist.attitude => SwitchState.off,
            _ => SwitchState.on,
          }
      }),
      landing,
      false,
      true,
      position,
      position,
      Deployment.retracted,
    );
  }
}
