part of 'flight_page.dart';

class _MetricLine {
  _MetricLine(this.metric, this.value, this.samples);
  final Reading metric;
  final String value;
  final List<MetricPoint> samples;
  late final points = [
    for (final (x, y) in samples) y == null ? FlSpot.nullSpot : FlSpot(x, y)
  ];

  String get name => DashboardWidgetRegistry.values[metric]!.label;
  String at(double? x) => x == null ? value : metric.format(samples.valueAt(x));
}

class _MetricChart extends StatefulWidget {
  const _MetricChart(this.lines, this.seconds);
  final List<_MetricLine> lines;
  final int seconds;

  @override
  State<_MetricChart> createState() => _MetricChartState();
}

class _MetricChartState extends State<_MetricChart> {
  List<_MetricLine>? _held;
  double? _cursor;

  void _inspect(double? x) {
    if (x == _cursor) return;
    setState(() {
      _cursor = x;
      _held = x == null ? null : _held ?? widget.lines;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final colors = [
      palette.accent,
      palette.warning,
      palette.ready,
      palette.pulse
    ];
    final lines = _held ?? widget.lines;
    final first = lines.first;
    final seconds = widget.seconds;
    final range = _cursor != null
        ? '-${(seconds - _cursor!).toStringAsFixed(1)}s'
        : seconds == 30
            ? '30秒'
            : '${seconds ~/ 60}分钟';
    Widget legend(int i) {
      final line = lines[i];
      return Expanded(
          child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Row(children: [
                Icon(Icons.circle, color: colors[i], size: 9),
                const SizedBox(width: 5),
                Expanded(
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text.rich(TextSpan(children: [
                          TextSpan(
                              text: '${line.name}  ',
                              style: palette.type(13, color: palette.muted)),
                          TextSpan(
                              text: line.at(_cursor),
                              style: palette.type(16, weight: FontWeight.w800)),
                        ]))))
              ])));
    }

    return _Panel(
        child: Column(children: [
      Row(children: [
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(lines.length == 1 ? first.name : '指标对比',
                    style: palette.type(16)))),
        Text(range, style: palette.type(13, color: palette.muted)),
      ]),
      if (lines.length == 1)
        SizedBox(
            height: 47,
            child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(first.at(_cursor),
                        style: palette.type(32, weight: FontWeight.w800)))))
      else
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(children: [
              for (var i = 0; i < lines.length; i += 2)
                SizedBox(
                    height: 26,
                    child: Row(children: [
                      legend(i),
                      if (i + 1 < lines.length)
                        legend(i + 1)
                      else
                        const Spacer()
                    ]))
            ])),
      Expanded(
          child: lines.any((l) => l.points.isNotEmpty)
              ? _HistoryPlot(first.points, seconds,
                  other: [
                    for (var i = 1; i < lines.length; i++)
                      (lines[i].points, colors[i])
                  ],
                  cursor: _cursor,
                  onInspect: _inspect,
                  percent: first.metric.unit == '%')
              : Center(
                  child:
                      Text('—', style: palette.type(18, color: palette.muted))))
    ]));
  }
}
