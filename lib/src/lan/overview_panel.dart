part of 'flight_page.dart';

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel(
      {required this.view,
      required this.readings,
      required this.preview,
      required this.reconnecting});
  final DashboardView view;
  final _OverviewReadings readings;
  final bool preview, reconnecting;

  Future<void> _edit(BuildContext context) async {
    await view.restore();
    if (!context.mounted || ModalRoute.of(context)?.isCurrent == false) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _OverviewEditor(view)));
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final tiles = view.layout.tiles;
    final stale = readings.stale;
    final status = preview
        ? '模拟中'
        : reconnecting
            ? '重连中'
            : stale
                ? '数据已过期'
                : '实时';
    return Column(children: [
      SizedBox(
          height: 48,
          child: Row(children: [
            if (Navigator.canPop(context))
              BackButton(color: palette.accent)
            else
              const SizedBox(width: 14),
            Text('总览', style: palette.type(19, weight: FontWeight.w800)),
            const Spacer(),
            Icon(Icons.circle,
                size: 9, color: stale ? palette.muted : palette.ready),
            const SizedBox(width: 6),
            Text(status,
                style: palette.type(14,
                    color: stale ? palette.muted : palette.ready)),
            IconButton(
                tooltip: '编辑总览',
                icon: Icon(Icons.edit_outlined, color: palette.accent),
                onPressed: () => _edit(context)),
          ])),
      Expanded(
          child: tiles.isEmpty
              ? Center(
                  child: FilledButton.icon(
                      onPressed: () => _edit(context),
                      icon: const Icon(Icons.add),
                      label: const Text('添加组件')))
              : Opacity(
                  opacity: stale && !reconnecting ? .45 : 1,
                  child: _OverviewGrid(tiles, readings.buildTile))),
    ]);
  }
}

/// All components read the same session histories. A preview or stale snapshot
/// carries no control capability, including inside compound cards.
class _OverviewReadings {
  const _OverviewReadings(
      {required this.frame,
      required this.history,
      required this.person,
      required this.performance,
      required this.timeline,
      required this.controls,
      required this.stale});
  final FlightTelemetry? frame;
  final FlightHistory? history;
  final PersonalReading? person;
  final PerformanceHistory? performance;
  final GameTimeline? timeline;
  final SystemControls? controls;
  final bool stale;

  Widget buildTile(BuildContext context, DashboardTile tile) {
    final palette = _DashboardPalette.of(context);
    final spec = tile.spec;
    Widget build() => switch (spec.source) {
          Reading r => _numberTile(palette, spec, _reading(r)),
          OverviewChart chart => _chart(palette, chart, tile.seconds),
          OverviewCard card =>
            _card(palette, card) ?? _numberTile(palette, spec, '—'),
          _ => _OverviewButton(spec, frame, controls),
        };
    final c = controls;
    if (c != null &&
        (spec.group == ComponentGroup.systems ||
            spec.group == ComponentGroup.control)) {
      return ListenableBuilder(listenable: c, builder: (_, __) => build());
    }
    return build();
  }

  String _num(num? n, String suffix, [int digits = 0]) =>
      n == null || !n.isFinite ? '—' : '${n.toStringAsFixed(digits)}$suffix';
  String _percent(double? n) => _num(n == null ? null : n * 100, '%');
  String _performance(PerformanceMetric metric) => _num(
      metric.read(performance?.debug),
      ' ${metric.unit}',
      metric == PerformanceMetric.fps ? 0 : 1);

  String _reading(Reading r) {
    final f = frame, p = person, q = f?.travel, d = performance?.debug;
    final recovery = history?.shieldRecovery;
    return switch (r) {
      Reading.heart => _num(p?.heartRate, ' BPM'),
      Reading.health => _percent(p?.health),
      Reading.food => _percent(p?.food),
      Reading.oxygen => _percent(p?.oxygen),
      Reading.water => _percent(p?.water),
      Reading.speed => _num(f?.speed, ' m/s'),
      Reading.height => _num(f?.radarAltitude ?? f?.altitude, ' m'),
      Reading.vertical => _num(f?.verticalSpeed, ' m/s', 1),
      Reading.g => _num(f?.gForce, ' G', 1),
      Reading.peak => _num(f?.peakG, ' G', 1),
      Reading.density =>
        f?.density != null && f!.density! > 0 && f.density! < .0001
            ? '<0.0001 kg/m³'
            : _num(f?.density, ' kg/m³', 4),
      Reading.shield => _percent(f?.shieldLevel),
      Reading.hull => _percent(f?.hull),
      Reading.hydrogen => _percent(f?.hydrogen),
      Reading.quantum => _percent(f?.quantum),
      Reading.destination => q?.destination ?? '—',
      Reading.calibration => _percent(q?.calibration),
      Reading.distance => q?.meters == null ? '—' : q!.distance,
      Reading.arrival => q?.arrival == null ? '—' : q!.arrivalTime,
      Reading.travelSpeed => _num(q?.speeds?.current, ' Mm/s', 2),
      Reading.decoys => _num(f?.tactical.decoys, ''),
      Reading.noise => _num(f?.tactical.noise, ''),
      Reading.recovery => f?.shieldLevel == 1
          ? '已充满'
          : f?.shieldLevel == null || recovery == null
              ? '—'
              : _num(recovery.fractionPerSecond * 100, '%/秒', 2),
      Reading.fps => _performance(PerformanceMetric.fps),
      Reading.frame => _performance(PerformanceMetric.frame),
      Reading.server => _performance(PerformanceMetric.server),
      Reading.ping => _performance(PerformanceMetric.ping),
      Reading.memory => d != null && d.hasVram() ? '${d.vram.usedMb} MiB' : '—',
    };
  }

  Widget _numberTile(
      _DashboardPalette palette, ComponentSpec spec, String value) {
    final ratio = switch (spec.source) {
      Reading.shield => frame?.shieldLevel,
      Reading.hull => frame?.hull,
      Reading.hydrogen => frame?.hydrogen,
      Reading.quantum => frame?.quantum,
      Reading.health => person?.health,
      Reading.food => person?.food,
      Reading.oxygen => person?.oxygen,
      Reading.water => person?.water,
      Reading.calibration => frame?.travel?.calibration,
      _ => null
    };
    return _Panel(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(spec.icon, size: 16, color: palette.accent),
            const SizedBox(width: 5),
            Expanded(
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(spec.label,
                        style: palette.type(14, color: palette.muted))))
          ]),
          Expanded(
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(value,
                          style: palette.type(25, weight: FontWeight.w800))))),
          if (ratio != null)
            LinearProgressIndicator(
                value: ratio.clamp(0, 1),
                minHeight: 5,
                color: palette.accent,
                backgroundColor: palette.line,
                borderRadius: BorderRadius.circular(6),
                stopIndicatorRadius: 0)
        ]));
  }

  Widget? _card(_DashboardPalette palette, OverviewCard card) {
    final f = frame, h = history, t = f?.tactical, travel = f?.travel;
    final personal = person == null
        ? null
        : _PersonalPanel(palette, person!, timeline, performance);
    final system = f?.systems == null
        ? null
        : _SystemPanel(palette, f!.systems!, controls: controls);
    // Variable-length lists scroll inside their reserved space. Neighboring
    // controls keep their positions even as equipment or event counts change.
    Widget? scroll(Widget? child) => child == null
        ? null
        : LayoutBuilder(
            builder: (_, size) => SingleChildScrollView(
                primary: false,
                child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: size.maxHeight),
                    child: child)));
    return switch (card) {
      OverviewCard.identity => scroll(personal?._identity()),
      OverviewCard.vitals => scroll(personal?._vitals()),
      OverviewCard.environment => scroll(personal?._environment()),
      OverviewCard.mission => scroll(personal?._mission()),
      OverviewCard.events =>
        timeline == null ? null : scroll(_RecentEvents(timeline!)),
      OverviewCard.status =>
        f?.systems == null ? null : _FlightStatus(palette, f!),
      OverviewCard.boost => f?.boost == null
          ? null
          : _Panel(child: Center(child: _BoostBar(f?.boost, stale: stale))),
      OverviewCard.faces =>
        f == null ? null : _Panel(child: _shieldFaces(palette, f)),
      OverviewCard.resources => f == null || h == null
          ? null
          : _Panel(child: _Resources(palette, f, h)),
      OverviewCard.travel => travel == null
          ? null
          : _Panel(child: _QuantumPanel(palette, travel, f?.quantum)),
      OverviewCard.signals => f == null || h == null
          ? null
          : scroll(_TacticalPanel(palette, f, h, controls)._signals()),
      OverviewCard.weapons =>
        t?.weapons == null ? null : scroll(_Weapons(t!, false)),
      OverviewCard.defense =>
        f == null || h == null ? null : scroll(_Defense(f, h, false)),
      OverviewCard.settings =>
        t == null || t.settings.isEmpty && t.turretNightVision == null
            ? null
            : scroll(_WeaponSettings(t, controls)),
      OverviewCard.power => scroll(system?._powerCard()),
      OverviewCard.hull => scroll(system?._hullCard()),
      OverviewCard.assists => scroll(system?._assistCard()),
      OverviewCard.commands => scroll(_QuickCommands(controls)),
      OverviewCard.network => performance?.debug?.hasNetwork() != true
          ? null
          : scroll(_PerformancePanel._network(palette, performance)),
    };
  }

  Widget _chart(_DashboardPalette palette, OverviewChart chart, int seconds) {
    final f = frame, h = history, q = f?.travel;
    if (chart == OverviewChart.automatic &&
        q != null &&
        q.phase != QuantumPhase.cooldown) {
      return _Panel(child: _QuantumPanel(palette, q, f?.quantum));
    }
    final flight = switch (chart) {
      OverviewChart.automatic => h?.metric ?? FlightMetric.speed,
      OverviewChart.speed => FlightMetric.speed,
      OverviewChart.radar => FlightMetric.radarAltitude,
      OverviewChart.altitude => FlightMetric.altitude,
      _ => null,
    };
    final metric = switch (chart) {
      OverviewChart.fps => PerformanceMetric.fps,
      OverviewChart.frame => PerformanceMetric.frame,
      OverviewChart.server => PerformanceMetric.server,
      OverviewChart.ping => PerformanceMetric.ping,
      _ => null,
    };
    Iterable<(double, double?)>? points;
    String value, title = chart.label;
    if (flight != null) {
      if (f != null) points = h?.window(seconds, series: flight);
      (title, value) = switch (flight) {
        FlightMetric.speed => ('航速', _reading(Reading.speed)),
        FlightMetric.radarAltitude => ('离地高度', _num(f?.radarAltitude, ' m')),
        FlightMetric.altitude => ('海拔高度', _num(f?.altitude, ' m')),
      };
    } else if (metric != null) {
      points = performance?.window(metric, seconds);
      value = _performance(metric);
    } else if (chart == OverviewChart.shield) {
      if (f != null) {
        points = h
            ?.shieldWindow(seconds)
            .map((p) => (p.$1, p.$2 == null ? null : p.$2! * 100));
      }
      value = _reading(Reading.shield);
    } else {
      points = q?.speeds?.windowFor(seconds);
      value = _reading(Reading.travelSpeed);
    }
    final spots = <FlSpot>[
      if (points != null)
        for (final (t, y) in points) y == null ? FlSpot.nullSpot : FlSpot(t, y)
    ];
    return _Panel(
        child: Column(children: [
      Row(children: [
        Expanded(
            child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(title, style: palette.type(16)))),
        Text(seconds == 30 ? '30秒' : '${seconds ~/ 60}分钟',
            style: palette.type(13, color: palette.muted))
      ]),
      SizedBox(
          height: 47,
          child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value,
                      style: palette.type(32, weight: FontWeight.w800))))),
      Expanded(
          child: spots.any((s) => s != FlSpot.nullSpot)
              ? _HistoryPlot(spots, seconds)
              : Center(
                  child: Text('—',
                      style: palette.type(18, color: palette.muted)))),
    ]));
  }
}

class _OverviewButton extends StatelessWidget {
  const _OverviewButton(this.spec, this.frame, this.controls);
  final ComponentSpec spec;
  final FlightTelemetry? frame;
  final SystemControls? controls;
  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final c = controls;
    final action = spec.source;
    final busy = c?.busy(action) ?? false;
    bool? state;
    Future<String?> Function()? send;
    switch (action) {
      case QuickAction a:
        if (frame?.systems != null && c != null && c.canRun(a)) {
          send = () => c.run(a);
        }
      case SystemControl a:
        final data = frame?.systems;
        final current = data == null ? null : a.value(data);
        state = current;
        if (current != null && c != null && c.available(a, current)) {
          send = () => c.request(a, current);
        }
      case WeaponSetting a:
        final current = frame?.tactical.settings[a];
        state = current;
        if (current != null && c != null && c.canToggle(a, current)) {
          send = () => c.toggleWeapon(a, current);
        }
    }
    final accent = send == null
        ? palette.muted
        : action == QuickAction.power
            ? palette.danger
            : palette.accent;
    return _Panel(
        padding: EdgeInsets.zero,
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
                key: ValueKey(action),
                borderRadius: BorderRadius.circular(16),
                onTap: busy || send == null
                    ? null
                    : () => _showCommandResult(context, send!()),
                child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (busy)
                            const _Working()
                          else if (action is QuickAction)
                            Icon(
                                action == QuickAction.power
                                    ? Icons.power_settings_new
                                    : Icons.touch_app_outlined,
                                color: accent)
                          else if (state != null)
                            _ControlSwitch(state)
                          else
                            Text('—',
                                style: palette.type(17, color: palette.muted)),
                          const SizedBox(height: 5),
                          Flexible(
                              child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(spec.label,
                                      style: palette.type(15, color: accent)))),
                        ])))));
  }
}
