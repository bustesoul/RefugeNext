import 'dart:convert';

import 'package:flutter/material.dart';

import 'system_controls.dart';
import 'tactical_telemetry.dart';

enum ComponentGroup {
  personal('个人', Icons.person_outline),
  flight('飞行', Icons.flight),
  ship('舰船', Icons.shield_outlined),
  quantum('量子航行', Icons.rocket_launch_outlined),
  tactical('战术', Icons.gps_fixed),
  systems('系统', Icons.tune),
  performance('性能', Icons.speed),
  chart('曲线', Icons.show_chart),
  control('控制', Icons.touch_app_outlined);

  const ComponentGroup(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum TileSize {
  small('小', 2),
  medium('中', 4),
  large('大', 8),
  full('通栏', 12);

  const TileSize(this.label, this.columns);
  final String label;
  final int columns;
}

enum OverviewChart {
  automatic('自动航速与高度'),
  speed('航速'),
  radar('离地高度'),
  altitude('海拔高度'),
  shield('护盾'),
  travel('跃迁速度'),
  fps('帧率 FPS'),
  frame('帧时间'),
  server('服务器 FPS'),
  ping('延迟');

  const OverviewChart(this.label);
  final String label;
}

enum Reading {
  heart,
  health,
  oxygen,
  food,
  water,
  speed,
  height,
  vertical,
  g,
  peak,
  density,
  shield,
  hull,
  hydrogen,
  quantum,
  destination,
  calibration,
  distance,
  arrival,
  travelSpeed,
  decoys,
  noise,
  recovery,
  fps,
  frame,
  server,
  ping,
  memory
}

enum OverviewCard {
  identity,
  vitals,
  environment,
  mission,
  events,
  boost,
  status,
  faces,
  resources,
  travel,
  signals,
  weapons,
  defense,
  settings,
  power,
  hull,
  assists,
  commands,
  network
}

/// The persisted key always resolves through this registry, never to a raw SDK action.
class ComponentSpec {
  const ComponentSpec(this.source, this.group, this.label, {this.rows = 1});
  final Enum source;
  final ComponentGroup group;
  final String label;
  final int rows;

  IconData get icon => switch (source) {
        Reading.hydrogen => Icons.water_drop_outlined,
        Reading.quantum => Icons.blur_circular,
        Reading.shield => Icons.verified_user_outlined,
        Reading.heart => Icons.favorite_border,
        Reading.oxygen => Icons.bubble_chart_outlined,
        Reading.food => Icons.restaurant,
        Reading.water => Icons.local_drink_outlined,
        Reading.ping => Icons.wifi_rounded,
        Reading.memory => Icons.memory,
        Reading.speed => Icons.speed,
        Reading.height => Icons.terrain_outlined,
        Reading.vertical => Icons.swap_vert,
        Reading.g || Reading.peak => Icons.gps_fixed,
        Reading.density => Icons.air,
        QuickAction.power => Icons.power_settings_new,
        _ => group.icon,
      };
  bool get chart => source is OverviewChart;
  bool get compact => source is Reading || group == ComponentGroup.control;
  List<TileSize> get sizes => compact
      ? TileSize.values
      : const [TileSize.medium, TileSize.large, TileSize.full];
  String get key => '${switch (source) {
        Reading() => 'value',
        OverviewChart() => 'chart',
        OverviewCard() => 'card',
        QuickAction() => 'quick',
        SystemControl() => 'system',
        WeaponSetting() => 'weapon',
        _ => throw StateError('Unsupported dashboard component')
      }}.${source.name}';
}

abstract final class DashboardWidgetRegistry {
  static final List<ComponentSpec> entries = [
    for (final (source, group, title, rows) in const [
      (OverviewCard.identity, ComponentGroup.personal, '角色信息', 2),
      (OverviewCard.vitals, ComponentGroup.personal, '个人状态', 2),
      (OverviewCard.environment, ComponentGroup.personal, '身体与环境', 3),
      (OverviewCard.mission, ComponentGroup.personal, '追踪任务', 2),
      (OverviewCard.events, ComponentGroup.personal, '最近事件', 2),
      (OverviewCard.status, ComponentGroup.flight, '飞行状态', 1),
      (OverviewCard.boost, ComponentGroup.flight, '加力条', 1),
      (OverviewCard.faces, ComponentGroup.ship, '四向护盾', 2),
      (OverviewCard.resources, ComponentGroup.ship, '资源总览', 2),
      (OverviewCard.travel, ComponentGroup.quantum, '量子航行', 3),
      (OverviewCard.signals, ComponentGroup.tactical, '战术监测', 2),
      (OverviewCard.weapons, ComponentGroup.tactical, '舰载武器', 3),
      (OverviewCard.defense, ComponentGroup.tactical, '护盾变化与恢复', 3),
      (OverviewCard.settings, ComponentGroup.systems, '武器设置', 3),
      (OverviewCard.power, ComponentGroup.systems, '系统供电', 3),
      (OverviewCard.hull, ComponentGroup.systems, '舰体状态', 3),
      (OverviewCard.assists, ComponentGroup.systems, '飞行辅助', 5),
      (OverviewCard.commands, ComponentGroup.systems, '快捷操作', 2),
      (OverviewCard.network, ComponentGroup.performance, '网络连接', 2),
    ])
      ComponentSpec(source, group, title, rows: rows),
    for (final (source, group, title) in const [
      (Reading.heart, ComponentGroup.personal, '心率'),
      (Reading.health, ComponentGroup.personal, '生命值'),
      (Reading.oxygen, ComponentGroup.personal, '血氧'),
      (Reading.food, ComponentGroup.personal, '饱食度'),
      (Reading.water, ComponentGroup.personal, '水分'),
      (Reading.speed, ComponentGroup.flight, '航速'),
      (Reading.height, ComponentGroup.flight, '高度'),
      (Reading.vertical, ComponentGroup.flight, '垂直速度'),
      (Reading.g, ComponentGroup.flight, '过载'),
      (Reading.peak, ComponentGroup.flight, '峰值过载'),
      (Reading.density, ComponentGroup.flight, '大气密度'),
      (Reading.shield, ComponentGroup.ship, '总护盾'),
      (Reading.hull, ComponentGroup.ship, '船体'),
      (Reading.hydrogen, ComponentGroup.ship, '氢燃料'),
      (Reading.quantum, ComponentGroup.ship, '量子燃料'),
      (Reading.destination, ComponentGroup.quantum, '跃迁目标'),
      (Reading.calibration, ComponentGroup.quantum, '校准进度'),
      (Reading.distance, ComponentGroup.quantum, '剩余距离'),
      (Reading.arrival, ComponentGroup.quantum, '预计抵达'),
      (Reading.travelSpeed, ComponentGroup.quantum, '跃迁速度'),
      (Reading.decoys, ComponentGroup.tactical, '诱饵弹'),
      (Reading.noise, ComponentGroup.tactical, '噪声弹'),
      (Reading.recovery, ComponentGroup.tactical, '护盾恢复'),
      (Reading.fps, ComponentGroup.performance, '帧率 FPS'),
      (Reading.frame, ComponentGroup.performance, '帧时间'),
      (Reading.server, ComponentGroup.performance, '服务器 FPS'),
      (Reading.ping, ComponentGroup.performance, '延迟'),
      (Reading.memory, ComponentGroup.performance, '显存占用'),
    ])
      ComponentSpec(source, group, title),
    for (final chart in OverviewChart.values)
      ComponentSpec(chart, ComponentGroup.chart, '${chart.label}曲线', rows: 3),
    for (final item in QuickAction.values)
      ComponentSpec(item, ComponentGroup.control, item.label),
    for (final item in SystemControl.values)
      ComponentSpec(
          item,
          ComponentGroup.control,
          item.assist?.label ??
              item.power?.label ??
              const {
                SystemControl.doors: '全船舱门',
                SystemControl.locks: '全船门锁',
                SystemControl.lights: '外灯',
                SystemControl.gear: '起落架',
                SystemControl.vtol: 'VTOL',
                SystemControl.transformation: '变形'
              }[item]!),
    for (final item in WeaponSetting.values)
      ComponentSpec(item, ComponentGroup.control, item.label),
  ];
  static final byKey = {for (final spec in entries) spec.key: spec};
  static final bySource = {for (final spec in entries) spec.source: spec};
}

class DashboardTile {
  DashboardTile(this.id, this.spec, {TileSize? size, this.seconds = 60})
      : size = size ?? spec.sizes.first;
  final int id;
  final ComponentSpec spec;
  final TileSize size;
  final int seconds;
  int get rows => spec.rows + (spec.chart && size == TileSize.large ? 1 : 0);
  static const ranges = [30, 60, 300];

  DashboardTile configure(
          {TileSize? size, OverviewChart? chart, int? seconds}) =>
      DashboardTile(
          id, chart == null ? spec : DashboardWidgetRegistry.bySource[chart]!,
          size: size ?? this.size, seconds: seconds ?? this.seconds);

  Map<String, Object> toJson() => {
        'id': id,
        'type': spec.key,
        'size': size.name,
        if (spec.chart) 'seconds': seconds
      };
}

class DashboardLayout {
  DashboardLayout(Iterable<DashboardTile> tiles)
      : tiles = List.unmodifiable(tiles);
  final List<DashboardTile> tiles;
  static const storageKey = 'refuge.dashboard.layout.v1';
  static final defaults = DashboardLayout([
    for (final (i, item) in <Enum>[
      OverviewChart.automatic,
      Reading.shield,
      Reading.hull,
      Reading.hydrogen,
      Reading.quantum,
      Reading.fps,
      Reading.ping,
      OverviewCard.vitals,
      OverviewCard.faces,
    ].indexed)
      DashboardTile(i, DashboardWidgetRegistry.bySource[item]!)
  ]);

  String encode() => jsonEncode({'version': 1, 'items': tiles});
  static DashboardLayout decode(String? saved) {
    if (saved == null) return defaults;
    try {
      final doc = jsonDecode(saved) as Map<String, dynamic>;
      if (doc['version'] != 1) return defaults;
      final items = doc['items'] as List;
      final ids = <int>{};
      final tiles = <DashboardTile>[];
      for (final item in items) {
        final spec = DashboardWidgetRegistry.byKey[item['type']];
        if (spec == null) continue;
        final id = item['id'] as int;
        if (id < 0 || !ids.add(id)) return defaults;
        final size =
            spec.sizes.where((s) => s.name == item['size']).firstOrNull;
        final range = item['seconds'];
        tiles.add(DashboardTile(id, spec,
            size: size,
            seconds: range is int && DashboardTile.ranges.contains(range)
                ? range
                : 60));
      }
      return items.isNotEmpty && tiles.isEmpty
          ? defaults
          : DashboardLayout(tiles);
    } on Object {
      return defaults;
    }
  }
}
