part of 'flight_page.dart';

class _PersonalPanel extends StatelessWidget {
  final _DashboardPalette palette;
  const _PersonalPanel(this.palette, this.data, this.timeline, this.monitor);
  final PerformanceHistory? monitor;
  final GameTimeline? timeline;
  final PersonalReading data;
  static final _money = NumberFormat.decimalPattern('en_US');

  Widget _vitals() {
    return _Panel(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      _heart(),
      Divider(height: 18, color: palette.line),
      _pair(_meter(Icons.favorite_border, '生命值', data.health),
          _meter(Icons.bubble_chart_outlined, '血氧', data.oxygen)),
      const SizedBox(height: 14),
      _pair(_meter(Icons.restaurant_outlined, '饱食度', data.food),
          _meter(Icons.water_drop_outlined, '水分', data.water)),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 9);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _SourceCard(OverviewCard.identity, _identity()),
        gap,
        _SourceCard(OverviewCard.vitals, _vitals()),
        gap,
        _SourceCard(OverviewCard.environment, _environment()),
        gap,
        _SourceCard(OverviewCard.mission, _mission()),
        if (timeline != null) ...[
          gap,
          _SourceCard(OverviewCard.events, _RecentEvents(timeline!))
        ],
        if (monitor?.game != null) ...[
          gap,
          _SourceCard(OverviewCard.session, _session(palette, monitor!))
        ],
      ]),
    );
  }

  static Widget _session(_DashboardPalette palette, PerformanceHistory info) {
    final game = info.game!;
    final date = info.universeTime;
    final time = date == null
        ? '—'
        : date.toIso8601String().replaceFirst('T', ' ').split('.').first;
    final server =
        info.debug?.hasServer() == true ? info.debug!.server.fps : null;
    return _Panel(
        child: Column(children: [
      Row(children: [
        Icon(Icons.public_rounded, color: palette.accent, size: 20),
        const SizedBox(width: 6),
        Expanded(child: Text('游戏会话', style: palette.type(16))),
        Text(info.state, style: palette.type(14, color: palette.accent))
      ]),
      Divider(height: 18, color: palette.line),
      for (final (key, value) in [
        ('游戏模式', game.gameMode.isEmpty ? '—' : game.gameMode),
        ('服务器分片', info.shard),
        (
          '服务器帧率',
          server != null && server.isFinite && server >= 0
              ? '${server.toStringAsFixed(1)} FPS'
              : '—'
        ),
        ('宇宙时间', time)
      ])
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Text(key, style: palette.type(14, color: palette.muted)),
              const SizedBox(width: 10),
              Expanded(
                  child: Tooltip(
                      message: value,
                      child: Text(value,
                          style: palette.type(14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right)))
            ]))
    ]));
  }

  Widget _tag(String label, Color color) => Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          color: color.withValues(alpha: .09)),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      child: Text(label, style: palette.type(13, color: color)));

  Widget _identity() {
    final full = data.places.join(' › ');
    final zone = data.jurisdiction;
    return _Panel(
        child: Column(children: [
      Row(children: [
        Icon(Icons.account_balance_wallet_outlined,
            size: 20, color: palette.accent),
        const SizedBox(width: 7),
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                    data.balance == null
                        ? '—'
                        : '${_money.format(data.balance)} aUEC',
                    style: palette.type(19, weight: FontWeight.w800)))),
        const SizedBox(width: 5),
        _tag('犯罪等级  ${data.crime ?? '—'}',
            (data.crime ?? 0) > 0 ? palette.danger : palette.muted),
      ]),
      Divider(height: 16, color: palette.line),
      Row(children: [
        Icon(Icons.location_on_outlined, color: palette.accent, size: 20),
        const SizedBox(width: 6),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tooltip(
              message: full,
              child: Text(full.isEmpty ? '—' : full,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: palette.type(15))),
          const SizedBox(height: 3),
          Text('管辖区  ${zone.isEmpty ? '—' : zone}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: palette.type(12, color: palette.muted)),
        ])),
        if (data.armistice != null) ...[
          const SizedBox(width: 6),
          _tag(data.armistice! ? '停火区' : '非停火区',
              data.armistice! ? palette.ready : palette.muted),
        ]
      ]),
    ]));
  }

  Widget _heart() {
    final event = data.notice;
    final bpm = data.heartRate?.round();
    return Row(children: [
      Icon(Icons.favorite_rounded, color: palette.pulse, size: 19),
      const SizedBox(width: 6),
      Text('心率', style: palette.type(16)),
      if (event != null) ...[
        const SizedBox(width: 8),
        _tag(event.label,
            event == LifeNotice.respawn ? palette.ready : palette.danger),
      ],
      const SizedBox(width: 6),
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text.rich(TextSpan(
            text: bpm?.toString() ?? '—',
            style: palette.type(22, weight: FontWeight.w800),
            children: [
              if (bpm != null)
                TextSpan(
                    text: ' BPM',
                    style: palette.type(13, color: palette.muted)),
            ],
          )),
        ),
      ),
    ]);
  }

  Widget _pair(Widget a, Widget b) => Row(children: [
        Expanded(child: a),
        const SizedBox(width: 16),
        Expanded(child: b)
      ]);

  Widget _meter(IconData icon, String label, double? value) {
    final color = value == null
        ? palette.muted
        : value <= .25
            ? palette.danger
            : value < .5
                ? palette.warning
                : palette.accent;
    return Column(children: [
      _value(icon, label, value == null ? '—' : '${(value * 100).round()}%',
          color: value != null && value < .5 ? color : palette.ink),
      const SizedBox(height: 6),
      ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
              minHeight: 7,
              backgroundColor: palette.vitalsTrack,
              color: color,
              value: value ?? 0)),
    ]);
  }

  Widget _value(IconData icon, String label, String value, {Color? color}) =>
      Row(children: [
        Icon(icon, size: 17, color: palette.muted),
        const SizedBox(width: 4),
        Text(label, style: palette.type(13, color: palette.muted)),
        const SizedBox(width: 4),
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(value,
                    style: palette.type(15,
                        color: color, weight: FontWeight.w700)))),
      ]);

  String _reading(double? n, int decimals, [String unit = '']) =>
      n == null ? '—' : '${n.toStringAsFixed(decimals)}$unit';

  Widget _environment() {
    final air = data.breathable;
    final drugs = data.intoxication;
    const levels = ['正常', '轻度', '中度', '过量'];
    const space = SizedBox(height: 12);
    return _Panel(
        child: Column(children: [
      Row(children: [
        Text('身体与环境', style: palette.type(16)),
        const Spacer(),
        _tag(
            air == null
                ? '—'
                : air
                    ? '可呼吸'
                    : '不可呼吸',
            air == null
                ? palette.muted
                : air
                    ? palette.ready
                    : palette.danger)
      ]),
      Divider(height: 17, color: palette.line),
      _pair(
          _value(Icons.thermostat, '体温', _reading(data.bodyTemp, 1, '°C')),
          _value(Icons.device_thermostat, '外温',
              _reading(data.outsideTemp, 1, '°C'))),
      space,
      _pair(_value(Icons.south, '重力', _reading(data.gravity, 2, ' G')),
          _value(Icons.speed, '气压', _reading(data.pressure, 0, ' hPa'))),
      space,
      _pair(
          _value(MaterialCommunityIcons.radioactive, '辐射',
              _reading(data.radiation, 3)),
          _value(Icons.medication_outlined, '药物中毒',
              drugs == null ? '—' : levels[drugs],
              color: (drugs ?? 0) > 1
                  ? palette.danger
                  : drugs == 1
                      ? palette.warning
                      : palette.ink)),
    ]));
  }

  String _time(int seconds) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(seconds ~/ 3600)}:${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}';
  }

  Widget _mission() {
    final job = data.mission;
    final remaining = job?.secondsLeft;
    return _Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.assignment_outlined, color: palette.accent, size: 19),
        const SizedBox(width: 6),
        Text('追踪任务', style: palette.type(16)),
        const SizedBox(width: 8),
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: remaining != null
                    ? Text(_time(remaining),
                        style: palette.type(15,
                            color: remaining <= 60
                                ? palette.danger
                                : palette.accent))
                    : job == null
                        ? Text(data.updating ? '更新中' : '暂无追踪任务',
                            style: palette.type(14, color: palette.muted))
                        : const SizedBox.shrink())),
      ]),
      if (job != null) ...[
        Divider(height: 16, color: palette.line),
        Text(job.displayTitle, style: palette.type(16)),
        if (job.giver.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('发布人  ${job.giver}',
                  style: palette.type(13, color: palette.muted))),
        if (job.objective.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Text(job.objective,
                  style: palette.type(14, weight: FontWeight.w500))),
        if (job.total > 0)
          Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Row(children: [
                Expanded(
                    child: LinearProgressIndicator(
                        value: (job.completed / job.total).clamp(0, 1),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(6),
                        color: palette.accent,
                        backgroundColor: palette.line)),
                const SizedBox(width: 10),
                Text('${job.completed} / ${job.total}',
                    style: palette.type(14, color: palette.accent))
              ])),
      ]
    ]));
  }
}
