part of 'flight_page.dart';

class _PerformancePanel extends StatelessWidget {
  const _PerformancePanel(
      this.history, this.metric, this.seconds, this.select, this.changeRange);
  final PerformanceHistory? history;
  final PerformanceMetric metric;
  final int seconds;
  final ValueChanged<PerformanceMetric> select;
  final ValueChanged<int> changeRange;

  static String _number(double? v, {int digits = 1, String suffix = ''}) =>
      v != null && v >= 0 && v < 1e9
          ? '${v.toStringAsFixed(digits)}$suffix'
          : '—';

  static String _rate(int bits) => bits >= 1000000
      ? '${(bits / 1000000).toStringAsFixed(2)} Mbps'
      : '${(bits / 1000).toStringAsFixed(1)} kbps';

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final d = history?.debug;
    const gap = SizedBox(height: 9);
    if (d == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Panel(
            child: Column(children: [
          const SizedBox(height: 14),
          Text('暂无性能数据', style: palette.type(18)),
          const SizedBox(height: 10),
          Text('请开启游戏遥测调试信息',
              textAlign: TextAlign.center,
              style: palette.type(14, color: palette.muted)),
          const SizedBox(height: 14)
        ]))
      ]);
    }
    return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _SourceCard(OverviewCard.performance, _chart(context)),
          gap,
          _SourceCard(OverviewCard.rendering, _rendering(palette, history!)),
          gap,
          _SourceCard(OverviewCard.server, _server(palette, history!)),
          gap,
          _SourceCard(OverviewCard.network, _network(palette, history)),
        ]));
  }

  static Widget _summary(
      _DashboardPalette palette, PerformanceHistory? history) {
    final debug = history?.debug;
    return _Panel(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(children: [
          for (final m in PerformanceMetric.values) ...[
            if (m != PerformanceMetric.values.first)
              VerticalDivider(
                  width: 1, indent: 10, endIndent: 10, color: palette.line),
            Expanded(
                child: Tooltip(
                    message: '${m.label} · ${m.unit}',
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(m.label,
                              style: palette.type(13, color: palette.muted)),
                          const SizedBox(height: 4),
                          Text(
                              _number(m.read(debug),
                                  digits: m == PerformanceMetric.fps ? 0 : 1),
                              style: palette.type(21, weight: FontWeight.bold)),
                        ])))),
          ],
        ]));
  }

  Widget _chart(BuildContext context, {double? plotHeight}) {
    final palette = _DashboardPalette.of(context);
    final d = history!.debug!;
    final value = metric.read(d);
    final spots = [
      for (final (x, y) in history!.window(metric, seconds))
        y == null ? FlSpot.nullSpot : FlSpot(x, y)
    ];
    return _Panel(
        child: Column(children: [
      Row(children: [
        for (final m in PerformanceMetric.values)
          Expanded(
              child: Semantics(
                  selected: m == metric,
                  button: true,
                  child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => select(m),
                      child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 3),
                          decoration: BoxDecoration(
                              color: m == metric
                                  ? palette.highlight
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10)),
                          child: Column(children: [
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(m.label,
                                    style: palette.type(13,
                                        color: m == metric
                                            ? palette.accent
                                            : palette.muted))),
                            const SizedBox(height: 4),
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                    _number(m.read(d),
                                        digits:
                                            m == PerformanceMetric.fps ? 0 : 1),
                                    style: palette.type(19,
                                        color: m == metric
                                            ? palette.accent
                                            : palette.ink,
                                        weight: FontWeight.bold))),
                          ])))))
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                    TextSpan(
                        text: _number(value,
                            digits: metric == PerformanceMetric.fps ? 0 : 1),
                        children: [
                          if (value != null)
                            TextSpan(
                                text: ' ${metric.unit}',
                                style: palette.type(16, color: palette.muted))
                        ]),
                    style: palette.type(36, weight: FontWeight.w800)))),
        Expanded(
            flex: 2,
            child: _RangeSwitch(seconds: seconds, onChanged: changeRange))
      ]),
      const SizedBox(height: 12),
      SizedBox(
          height: plotHeight ??
              (MediaQuery.sizeOf(context).height * .21)
                  .clamp(138, 224)
                  .toDouble(),
          child: spots.isEmpty
              ? Center(
                  child:
                      Text('—', style: palette.type(14, color: palette.muted)))
              : _HistoryPlot(spots, seconds))
    ]));
  }

  static Widget _rendering(
      _DashboardPalette palette, PerformanceHistory history) {
    final d = history.debug!;
    final gpu = d.hasGpuMs() ? d.gpuMs : null;
    final memory = d.hasVram() ? d.vram : null;
    final usage = memory != null && memory.budgetMb > 0
        ? memory.usedMb / memory.budgetMb
        : null;
    final clientFrame = _number(d.frameTimeMs, suffix: ' ms');
    return _Panel(
        child: Column(children: [
      _section(palette, Icons.memory, '渲染耗时', clientFrame),
      Divider(color: palette.line, height: 18),
      _stats(palette, [
        ('主线程', _number(d.mainThreadMs, suffix: ' ms')),
        ('渲染线程', _number(d.renderThreadMs, suffix: ' ms')),
        ('GPU', _number(gpu, suffix: ' ms'))
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Text('显存占用', style: palette.type(14, color: palette.muted)),
        const SizedBox(width: 12),
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                    memory == null
                        ? '—'
                        : '${memory.usedMb} / ${memory.budgetMb > 0 ? memory.budgetMb : '—'} MiB',
                    style: palette.type(15))))
      ]),
      if (usage != null) ...[
        const SizedBox(height: 7),
        LinearProgressIndicator(
            value: usage.clamp(0.0, 1.0),
            color: usage >= .95 ? palette.warning : palette.accent,
            backgroundColor: palette.line,
            minHeight: 7,
            borderRadius: BorderRadius.circular(6),
            stopIndicatorRadius: 0)
      ],
    ]));
  }

  static Widget _server(_DashboardPalette palette, PerformanceHistory history) {
    final d = history.debug!;
    final server = d.hasServer() ? d.server : null;
    return _Panel(
        child: Column(children: [
      _section(palette, Icons.dns_outlined, '服务器',
          _number(PerformanceMetric.server.read(d), suffix: ' FPS')),
      Divider(color: palette.line, height: 18),
      _stats(palette, [
        ('最短帧时间', _number(server?.minFrameTimeMs, suffix: ' ms')),
        ('最长帧时间', _number(server?.maxFrameTimeMs, suffix: ' ms')),
        ('卡顿次数', server?.hitchCount.toString() ?? '—')
      ])
    ]));
  }

  static Widget _network(
      _DashboardPalette palette, PerformanceHistory? history) {
    final d = history?.debug;
    final net = d != null && d.hasNetwork() ? d.network : null;
    return _Panel(
        child: Column(children: [
      _section(palette, Icons.wifi_rounded, '网络连接',
          _number(PerformanceMetric.ping.read(d), suffix: ' ms')),
      Divider(color: palette.line, height: 18),
      _stats(palette, [
        ('丢包率', _number(net?.packetLossPercent, digits: 2, suffix: '%')),
        ('接收', net == null ? '—' : _rate(net.bitsPerSecondIn)),
        ('发送', net == null ? '—' : _rate(net.bitsPerSecondOut))
      ])
    ]));
  }

  static Widget _section(_DashboardPalette palette, IconData icon, String label,
          String value) =>
      Row(children: [
        Icon(icon, color: palette.accent, size: 20),
        const SizedBox(width: 7),
        Text(label, style: palette.type(16)),
        const Spacer(),
        Text(value, style: palette.type(16, color: palette.accent))
      ]);
  static Widget _stats(
          _DashboardPalette palette, List<(String, String)> stats) =>
      Row(children: [
        for (final (i, entry) in stats.indexed) ...[
          if (i > 0)
            SizedBox(
                height: 30,
                width: 14,
                child: VerticalDivider(color: palette.line, width: 1)),
          Expanded(
              child: Column(children: [
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(entry.$1,
                    style: palette.type(13, color: palette.muted))),
            const SizedBox(height: 5),
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(entry.$2, style: palette.type(16)))
          ]))
        ]
      ]);
}

class _LifeBanner extends StatelessWidget {
  const _LifeBanner(this.notice);
  final LifeNotice notice;
  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    return Semantics(
        liveRegion: true,
        child: Container(
            width: double.infinity,
            alignment: Alignment.center,
            color:
                notice == LifeNotice.respawn ? palette.success : palette.alert,
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text('角色${notice.label}',
                style: palette.type(14, color: Colors.white))));
  }
}
