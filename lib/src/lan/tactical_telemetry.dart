import 'sc/telemetry.pb.dart';

enum WeaponSetting {
  locked('万向节锁定', 'v_weapon_gimbals_state_toggle'),
  staggered('交替射击', 'v_weapon_staggered_fire_toggle'),
  precision('精准瞄准线', 'v_weapon_pip_prec_line_toggle'),
  single('合并瞄准点', 'v_weapon_pip_combination_type_toggle'),
  lag('滞后瞄准点', 'v_weapon_pip_toggle_lead_lag'),
  fade('瞄准点淡出', 'v_weapon_pip_fade_toggle'),
  magnified('放大武器界面', 'v_weapon_ui_scale_toggle');

  const WeaponSetting(this.label, this.command);
  final String label, command;

  static Map<WeaponSetting, bool> decode(WeaponsSettings s) =>
      Map.unmodifiable({
        locked: s.gimbalsLocked,
        staggered: s.staggeredFire,
        precision: s.precisionLines,
        single: s.useSinglePips,
        lag: s.useLagPips,
        fade: s.useFadingPips,
        magnified: s.magnifiedUi,
      });
}

enum Indicator {
  missile('导弹'),
  hit('受击'),
  proximity('接近'),
  radar('雷达'),
  shield('护盾'),
  weapon('武器'),
  power('电源'),
  thrust('推进'),
  cooling('冷却'),
  quantum('量子');

  const Indicator(this.label);
  final String label;
}

enum Signal {
  unknown('无读数'),
  nominal('正常'),
  off('关闭'),
  minor('注意'),
  major('警告');

  const Signal(this.label);
  final String label;

  static Signal decode(int value) => switch (value) {
        1 => nominal,
        2 => off,
        3 || 4 => minor,
        5 || 6 => major,
        _ => unknown,
      };
}

typedef WeaponReading = ({
  String name,
  bool powered,
  bool ready,
  bool selected
});

class TacticalTelemetry {
  const TacticalTelemetry(
      {this.mode,
      this.settings = const {},
      this.turretNightVision,
      this.fallbackConvergence,
      this.preset,
      this.weapons,
      this.decoys,
      this.noise,
      this.signals = const {}});

  final String? mode, preset;
  final Map<WeaponSetting, bool> settings;
  final bool? turretNightVision, fallbackConvergence;
  final List<WeaponReading>? weapons;
  final int? decoys, noise;
  final Map<Indicator, Signal> signals;

  factory TacticalTelemetry.decode(TelemetryStreamResponse message) {
    final frame = message.weapons;
    final lights = message.vehicle.state.annunciators;
    int? decoys, noise;
    // Several pods can report the same type. Missing pods have no reading.
    for (final pod in frame.countermeasures) {
      if (pod.type == 1) decoys = (decoys ?? 0) + pod.amount;
      if (pod.type == 2) noise = (noise ?? 0) + pod.amount;
    }
    final name = frame.presetName.trim();
    return TacticalTelemetry(
      settings:
          frame.hasSettings() ? WeaponSetting.decode(frame.settings) : const {},
      fallbackConvergence: frame.hasSettings()
          ? frame.settings.fallbackConvergenceDistance
          : null,
      turretNightVision:
          message.hasTurret() ? message.turret.lightAmplification : null,
      mode: switch (message.actor.state.operatorMode) {
        1 => '待机',
        2 => '飞行模式',
        3 => '炮击模式',
        4 => '炮塔模式',
        5 => '导弹模式',
        6 => '扫描模式',
        7 => '采矿模式',
        8 => '量子导航',
        9 => '加油模式',
        11 => '打捞模式',
        _ => null,
      },
      preset: name.isNotEmpty
          ? name
          : frame.hasPresetIndex()
              ? '编组 ${frame.presetIndex + 1}'
              : null,
      weapons: message.hasWeapons()
          ? List.unmodifiable([
              for (final gun in frame.weapons)
                (
                  name: gun.name.trim(),
                  powered: gun.isPowered,
                  ready: gun.readyToFire,
                  selected: gun.containedInPreset
                )
            ])
          : null,
      decoys: decoys,
      noise: noise,
      signals: message.vehicle.state.hasAnnunciators()
          ? Map.unmodifiable({
              Indicator.missile: Signal.decode(lights.misl),
              Indicator.hit: Signal.decode(lights.hit),
              Indicator.proximity: Signal.decode(lights.prox),
              Indicator.radar: Signal.decode(lights.radr),
              Indicator.shield: Signal.decode(lights.shld),
              Indicator.weapon: Signal.decode(lights.wpn),
              Indicator.power: Signal.decode(lights.pwr),
              Indicator.thrust: Signal.decode(lights.thr),
              Indicator.cooling: Signal.decode(lights.cool),
              Indicator.quantum: Signal.decode(lights.qdrv),
            })
          : const {},
    );
  }

  factory TacticalTelemetry.preview(double t, {required bool quantum}) {
    final phase = t % 24;
    return TacticalTelemetry(
      mode: quantum
          ? '量子导航'
          : phase >= 5 && phase < 12
              ? '导弹模式'
              : '炮击模式',
      preset: '主炮',
      fallbackConvergence: true,
      settings: {
        for (final s in WeaponSetting.values)
          s: s == WeaponSetting.locked || s == WeaponSetting.precision
      },
      weapons: [
        for (var i = 0; i < 2; i++)
          (
            name: 'CF-447 Rhino',
            powered: true,
            ready: !quantum && (i == 0 || phase > 3),
            selected: true
          ),
        (
          name: 'M6A Laser Cannon',
          powered: phase >= 4,
          ready: !quantum && phase >= 4,
          selected: false
        ),
      ],
      decoys: 50 - (phase ~/ 6),
      noise: 20 - (phase ~/ 10),
      signals: {
        for (final key in Indicator.values) key: Signal.nominal,
        if (phase % 12 < 2) Indicator.hit: Signal.major,
        if (phase >= 6 && phase < 9) Indicator.missile: Signal.major,
        if (phase < 4) Indicator.weapon: Signal.minor,
      },
    );
  }
}
