part of 'flight_page.dart';

enum _Template {
  value('实时数值', Reading.speed),
  chart('历史曲线', OverviewChart.shield),
  card('综合卡片', OverviewCard.vitals),
  control('控制按钮', QuickAction.power);

  const _Template(this.label, this.example);
  final String label;
  final Enum example;
}

class _ComponentLibrary extends StatefulWidget {
  const _ComponentLibrary(this.preview, this.nextId,
      {this.existing, this.source});
  final _OverviewReadings preview;
  final int nextId;
  final DashboardTile? existing, source;
  @override
  State<_ComponentLibrary> createState() => _ComponentLibraryState();
}

class _ComponentLibraryState extends State<_ComponentLibrary> {
  bool _byMetric = false;
  _Template? _template;
  late List<DashboardTile>? _draft = switch (widget.existing ?? widget.source) {
    final tile? => [tile],
    null => null,
  };
  bool _changing = false;
  bool get _root => _template == null && _draft == null;
  int get _id => widget.existing?.id ?? widget.nextId;
  bool get _editing => widget.existing != null;

  void _back() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_changing) {
      setState(() => _changing = false);
    } else if (_draft != null && !_editing) {
      setState(() => _draft = null);
    } else if (_template != null) {
      setState(() => _template = null);
    } else {
      Navigator.pop(context);
    }
  }

  void _configure(List<DashboardTile> tiles) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _draft = tiles;
      _changing = false;
    });
  }

  void _choose(List<Reading> items, bool chart) {
    final previous = _draft?.first;
    _configure([
      if (chart)
        DashboardTile.plot(_id, items,
            size: previous?.size, seconds: previous?.seconds ?? 60)
      else
        for (final (i, r) in items.indexed)
          DashboardTile(_id + i, DashboardWidgetRegistry.values[r]!,
              size: previous?.size, seconds: previous?.seconds ?? 60)
    ]);
  }

  Widget _selector(_Template? type, {bool change = false}) => _Selection(
      key: ValueKey((type, change)),
      type: type,
      both: _byMetric && !change,
      preview: widget.preview,
      initial:
          change ? [for (final tile in _draft!) ...tile.metrics] : const [],
      singleValue: _editing,
      onTemplate: (t) => setState(() => _template = t),
      onSpec: (spec) => _configure([
            DashboardTile(_id, spec,
                size: _draft?.first.size, seconds: _draft?.first.seconds ?? 60)
          ]),
      onMetrics: _choose);

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final draft = _draft;
    final back = _changing || !_root && !_editing && widget.source == null;
    final title = _changing
        ? '选择指标'
        : draft != null
            ? widget.source?.label ?? '配置组件'
            : _template?.label ?? '添加组件';
    return PopScope(
        canPop: !back,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _back();
        },
        child: SafeArea(
            top: false,
            child: Padding(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom),
                child: LayoutBuilder(builder: (_, bounds) {
                  final galleryHeight = bounds.maxWidth >= 720 ? 366.0 : 544.0;
                  final maxHeight = bounds.maxHeight * .94;
                  final direct = widget.source != null;
                  return ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: _root && !_byMetric
                              ? math.min(maxHeight, galleryHeight)
                              : maxHeight),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const SizedBox(height: 8),
                        Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                                color: palette.line,
                                borderRadius: BorderRadius.circular(10))),
                        Row(children: [
                          if (back)
                            BackButton(onPressed: _back, color: palette.ink)
                          else
                            const SizedBox(width: 48),
                          Expanded(
                              child: Center(
                                  child: Text(title,
                                      style: palette.type(18,
                                          weight: FontWeight.w700)))),
                          IconButton(
                              tooltip: '关闭',
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(Icons.close, color: palette.muted))
                        ]),
                        if (_root)
                          Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                              child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                      color: palette.background,
                                      borderRadius: BorderRadius.circular(14)),
                                  child: Row(children: [
                                    for (final metrics in [false, true])
                                      Expanded(
                                          child: InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                              onTap: () => setState(
                                                  () => _byMetric = metrics),
                                              child: Container(
                                                  height: 38,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              11),
                                                      color:
                                                          _byMetric == metrics
                                                              ? palette.surface
                                                              : null),
                                                  child: Text(
                                                      metrics ? '按指标' : '按卡片',
                                                      style: palette.type(15,
                                                          color: _byMetric ==
                                                                  metrics
                                                              ? palette.accent
                                                              : palette.muted))))),
                                  ]))),
                        Flexible(
                            child: Stack(
                                fit: direct ? StackFit.loose : StackFit.expand,
                                children: [
                              if (!_editing && widget.source == null)
                                Offstage(
                                    offstage: !_root,
                                    child: _selector(
                                        _byMetric ? _Template.value : null,
                                        change: false)),
                              if (_template != null)
                                Offstage(
                                    offstage: draft != null,
                                    child: _selector(_template)),
                              if (draft != null && !_changing)
                                _TileSettings(draft, widget.preview,
                                    editing: _editing,
                                    source: widget.source,
                                    onChange: _configure,
                                    onMetrics: _choose,
                                    onSelect: () =>
                                        setState(() => _changing = true)),
                              if (_changing)
                                _selector(
                                    draft!.first.spec.chart
                                        ? _Template.chart
                                        : _Template.value,
                                    change: true),
                            ]))
                      ]));
                }))));
  }
}

typedef _ChooseMetrics = void Function(List<Reading>, bool);

class _Selection extends StatefulWidget {
  const _Selection(
      {super.key,
      required this.type,
      required this.both,
      required this.preview,
      required this.initial,
      required this.singleValue,
      required this.onTemplate,
      required this.onSpec,
      required this.onMetrics});
  final _Template? type;
  final bool both, singleValue;
  final _OverviewReadings preview;
  final List<Reading> initial;
  final ValueChanged<_Template> onTemplate;
  final ValueChanged<ComponentSpec> onSpec;
  final _ChooseMetrics onMetrics;
  @override
  State<_Selection> createState() => _SelectionState();
}

class _SelectionState extends State<_Selection> {
  ComponentGroup? _group;
  String _query = '';
  late final _selected = widget.initial.toList();
  bool get _chart => widget.type == _Template.chart;
  bool get _metrics => _chart || widget.type == _Template.value;

  Widget _gallery(List<_Template> templates) {
    final palette = _DashboardPalette.of(context);
    return LayoutBuilder(builder: (_, box) {
      final cols = box.maxWidth >= 720
          ? 4
          : box.maxWidth >= 560
              ? 3
              : 2;
      return GridView.builder(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 166),
          itemCount: templates.length,
          itemBuilder: (_, i) {
            final t = templates[i];
            final spec = DashboardWidgetRegistry.bySource[t.example]!;
            final tile = t == _Template.chart
                ? DashboardTile.plot(0, [Reading.shield, Reading.hull])
                : DashboardTile(0, spec);
            return Material(
                color: palette.background,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                    key: ValueKey('template-${t.name}'),
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => widget.onTemplate(t),
                    child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(children: [
                          Expanded(
                              child: FittedBox(
                                  fit: BoxFit.contain,
                                  child: SizedBox(
                                      width: spec.compact ? 176 : 332,
                                      height: tile.rows * 92.0 - 8,
                                      child: _Preview(widget.preview, tile)))),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(
                                child: Text(t.label, style: palette.type(15))),
                            Icon(Icons.add_circle_outline,
                                size: 19, color: palette.accent),
                          ])
                        ]))));
          });
    });
  }

  static const _keywords = {
    OverviewCard.countermeasures: '诱饵弹 噪声弹',
    OverviewCard.flightMain: '航速 高度 加力 量子航行',
    OverviewCard.instruments: '垂直速度 过载 大气密度 跃迁速度 四向护盾',
    OverviewCard.performance: '帧率 FPS 帧时间 延迟',
    OverviewCard.performanceSummary: '帧率 FPS 帧时间 服务器 延迟',
    OverviewCard.assistGrid: '速度限制 重力补偿 过载保护 风力补偿 夜视增强',
    OverviewCard.session: '游戏模式 服务器分片 宇宙时间',
    OverviewCard.rendering: '主线程 渲染线程 GPU',
  };
  bool _matches(ComponentSpec s) =>
      ('${s.label} ${s.group.label} ${s.source.name} ${_keywords[s.source] ?? ''}')
          .toLowerCase()
          .contains(_query);
  bool _include(ComponentSpec s) => switch (widget.type) {
        null => _matches(s),
        _Template.control => s.group == ComponentGroup.control && _matches(s),
        _Template.card => s.source is OverviewCard && _matches(s),
        _Template.value || _Template.chart => s.source is Reading &&
            (!_chart || OverviewChart.byReading.containsKey(s.source)) &&
            (_matches(s) ||
                '${s.label}曲线'.contains(_query) ||
                (s.source as Reading).unit.toLowerCase() == _query),
      };

  Widget _row(ComponentSpec spec) {
    final palette = _DashboardPalette.of(context);
    final r =
        _metrics && spec.source is Reading ? spec.source as Reading : null;
    final chosen = r != null && _selected.contains(r);
    final disabled =
        (spec.source == OverviewChart.automatic && _selected.isNotEmpty) ||
            r != null &&
                _chart &&
                !chosen &&
                DashboardTile.chartError([..._selected, r]) != null;
    final subtitle = r == null
        ? spec.group.label
        : [spec.group.label, if (r.unit.isNotEmpty) r.unit].join(' · ');
    return ListTile(
        key: ValueKey(spec.key),
        selected: chosen,
        enabled: !disabled,
        leading: Icon(spec.icon,
            color: disabled ? palette.disabled : palette.accent),
        title: Text(spec.label,
            style: palette.type(15,
                color: disabled
                    ? palette.disabled
                    : chosen
                        ? palette.accent
                        : palette.ink)),
        subtitle: Text(subtitle, style: palette.type(12, color: palette.muted)),
        trailing: Icon(
            r == null
                ? Icons.chevron_right
                : chosen
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
            color: chosen ? palette.accent : palette.disabled),
        onTap: () {
          if (r == null) {
            widget.onSpec(spec);
            return;
          }
          FocusScope.of(context).unfocus();
          setState(() {
            if (chosen) {
              _selected.remove(r);
              return;
            }
            if (widget.singleValue && !_chart) _selected.clear();
            _selected.add(r);
          });
        });
  }

  Widget _actions() {
    final palette = _DashboardPalette.of(context);
    final error = DashboardTile.chartError(_selected);
    final explanation = widget.both
        ? error
        : _chart
            ? (_selected.length == 4 ? '已选满 4 个指标' : '最多 4 项，单位须一致')
            : null;
    return Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
        child: Column(children: [
          if (explanation != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(explanation,
                    style: palette.type(12, color: palette.muted))),
          Row(children: [
            if (!_chart)
              Expanded(
                  child: FilledButton(
                      onPressed: () => widget.onMetrics(_selected, false),
                      child: Text(
                          widget.both ? '数值卡 × ${_selected.length}' : '下一步'))),
            if (widget.both) const SizedBox(width: 10),
            if (_chart || widget.both)
              Expanded(
                  child: FilledButton(
                      onPressed: error == null
                          ? () => widget.onMetrics(_selected, true)
                          : null,
                      child: Text(widget.both
                          ? (_selected.length == 1 ? '曲线卡' : '合为曲线卡')
                          : '下一步'))),
          ])
        ]));
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final templates =
        _Template.values.where((t) => t.label.contains(_query)).toList();
    final specs = DashboardWidgetRegistry.entries.where(_include).toList();
    final groups = ComponentGroup.values
        .where((g) => specs.any((s) => s.group == g))
        .toList();
    final options =
        specs.where((s) => _group == null || s.group == _group).toList();
    final auto = DashboardWidgetRegistry.bySource[OverviewChart.automatic]!;
    if (_chart &&
        (_group == null || _group == ComponentGroup.flight) &&
        _matches(auto)) {
      options.insert(0, auto);
    }
    final gallery = widget.type == null && templates.isNotEmpty;
    return LayoutBuilder(builder: (_, box) {
      final compact = box.maxHeight < 320;
      return Column(children: [
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: TextField(
                onChanged: (q) => setState(() {
                      _query = q.trim().toLowerCase();
                      _group = null;
                    }),
                decoration: InputDecoration(
                    hintText: _metrics ? '搜索指标或单位' : '搜索组件',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor: palette.background,
                    border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(14))))),
        if (!compact && !gallery && groups.length > 1)
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(children: [
                for (final g in <ComponentGroup?>[null, ...groups])
                  Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                          label: Text(g?.label ?? '全部'),
                          showCheckmark: false,
                          selected: g == _group,
                          onSelected: (_) => setState(() => _group = g)))
              ])),
        if (!compact && _selected.isNotEmpty)
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(children: [
                for (final r in _selected)
                  Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InputChip(
                          label: Text(DashboardWidgetRegistry.values[r]!.label),
                          onDeleted: () =>
                              setState(() => _selected.remove(r)))),
              ])),
        Expanded(
            child: gallery
                ? _gallery(templates)
                : options.isEmpty
                    ? const Center(child: Text('没有匹配的组件'))
                    : widget.type == _Template.card
                        ? _CardGallery(
                            key: ValueKey((_query, _group)),
                            options: options,
                            preview: widget.preview,
                            onSelect: widget.onSpec)
                        : ListView.builder(
                            key: ValueKey((_query, _group)),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: options.length,
                            itemBuilder: (_, i) => _row(options[i]))),
        if (_selected.isNotEmpty && box.maxHeight >= 170) _actions(),
      ]);
    });
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.preview, this.tile);
  final _OverviewReadings preview;
  final DashboardTile tile;
  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: ExcludeSemantics(child: preview.buildTile(context, tile)));
}

class _TileSettings extends StatelessWidget {
  const _TileSettings(this.tiles, this.preview,
      {this.source,
      required this.editing,
      required this.onChange,
      required this.onMetrics,
      required this.onSelect});
  final List<DashboardTile> tiles;
  final _OverviewReadings preview;
  final bool editing;
  final DashboardTile? source;
  final ValueChanged<List<DashboardTile>> onChange;
  final _ChooseMetrics onMetrics;
  final VoidCallback onSelect;

  Widget _group(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Wrap(spacing: 7, runSpacing: 2, children: children)
      ]));

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final tile = tiles.first;
    final metrics = [for (final t in tiles) ...t.metrics];
    final chart = tile.spec.chart;
    final error = DashboardTile.chartError(metrics);
    final canSplit = !editing || metrics.length == 1;
    final trip = preview.frame?.travel;
    final fixed = switch (source?.spec.source) {
      OverviewCard.flightMain
          when trip != null && trip.phase != QuantumPhase.cooldown =>
        OverviewCard.travel,
      OverviewCard.instruments when trip?.speeds != null =>
        OverviewCard.jumpSpeed,
      _ => null,
    };
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Flexible(
          child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('组件预览', style: palette.type(13, color: palette.muted)),
                    const SizedBox(height: 8),
                    DecoratedBox(
                        decoration: BoxDecoration(
                            color: palette.background,
                            borderRadius: BorderRadius.circular(18)),
                        child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: LayoutBuilder(builder: (_, box) {
                              final width = tile.size == TileSize.small
                                  ? math.min(200.0, (box.maxWidth - 8) / 2)
                                  : math.min(
                                      tile.size == TileSize.medium
                                          ? 400.0
                                          : 720.0,
                                      box.maxWidth);
                              return Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final t in tiles)
                                      SizedBox(
                                          width: width,
                                          height: t.rows * 92.0 - 8,
                                          child: _Preview(preview, t))
                                  ]);
                            }))),
                    if (fixed != null)
                      _group('显示内容', [
                        for (final type in [source!.spec.source, fixed])
                          ChoiceChip(
                              label: Text(type == fixed
                                  ? '固定${DashboardWidgetRegistry.bySource[fixed]!.label}'
                                  : '随飞行状态切换'),
                              selected: tile.spec.source == type,
                              onSelected: (_) => onChange([
                                    DashboardTile(tile.id,
                                        DashboardWidgetRegistry.bySource[type]!,
                                        size: tile.size, seconds: tile.seconds)
                                  ]))
                      ]),
                    if (tile.spec.source == OverviewCard.performance)
                      _group('性能指标', [
                        for (final m in PerformanceMetric.values)
                          ChoiceChip(
                              label: Text(m.label),
                              selected: tile.performanceMetric == m,
                              onSelected: (_) => onChange(
                                  [tile.configure(performanceMetric: m)]))
                      ]),
                    if (metrics.isNotEmpty) ...[
                      _group('显示方式', [
                        ChoiceChip(
                            label: const Text('实时数值'),
                            selected: !chart,
                            onSelected: canSplit
                                ? (_) => onMetrics(metrics, false)
                                : null),
                        ChoiceChip(
                            label: const Text('历史曲线'),
                            selected: chart,
                            onSelected: error == null
                                ? (_) => onMetrics(metrics, true)
                                : null),
                      ]),
                      if (error != null || !canSplit)
                        Text(error ?? '数值卡仅支持单个指标',
                            style: palette.type(12, color: palette.muted)),
                      ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('指标'),
                          subtitle: Text(metrics
                              .map((r) =>
                                  DashboardWidgetRegistry.values[r]!.label)
                              .join(' · ')),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: onSelect),
                    ],
                    if (tile.spec.source == OverviewChart.automatic)
                      ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('指标'),
                          subtitle: const Text('自动航速与高度'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: onSelect),
                    _group('组件大小', [
                      for (final size in tile.spec.sizes)
                        ChoiceChip(
                            label: Text(size.label),
                            selected: tile.size == size,
                            onSelected: (_) => onChange([
                                  for (final t in tiles) t.configure(size: size)
                                ])),
                    ]),
                    if (tile.spec.hasRange)
                      _group('时间范围', [
                        for (final seconds in DashboardTile.ranges)
                          ChoiceChip(
                              label: Text(
                                  seconds == 30 ? '30秒' : '${seconds ~/ 60}分钟'),
                              selected: tile.seconds == seconds,
                              onSelected: (_) =>
                                  onChange([tile.configure(seconds: seconds)]))
                      ]),
                  ]))),
      Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46)),
              onPressed: () => Navigator.pop(context, tiles),
              child: Text(editing ? '完成' : '添加到总览'))),
    ]);
  }
}

/// Group the full-size cards by their original page. Only build visible rows
/// so opening the gallery doesn't paint every history plot at once.
class _CardGallery extends StatelessWidget {
  const _CardGallery(
      {super.key,
      required this.options,
      required this.preview,
      required this.onSelect});
  final List<ComponentSpec> options;
  final _OverviewReadings preview;
  final ValueChanged<ComponentSpec> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final sections = <ComponentGroup, List<ComponentSpec>>{};
    for (final spec in options) {
      (sections[spec.group] ??= []).add(spec);
    }
    return CustomScrollView(
        key: const ValueKey('card-gallery'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          for (final section in sections.entries) ...[
            if (sections.length > 1)
              SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Text(section.key.label,
                          style: palette.type(17, weight: FontWeight.bold)))),
            SliverPadding(
                padding: EdgeInsets.fromLTRB(
                    12, sections.length == 1 ? 6 : 0, 12, 8),
                sliver: SliverGrid.builder(
                    gridDelegate: _GalleryDelegate(section.value),
                    itemCount: section.value.length,
                    itemBuilder: (_, index) =>
                        _option(palette, section.value[index]))),
          ],
        ]);
  }

  Widget _option(_DashboardPalette palette, ComponentSpec spec) {
    final tile = DashboardTile(0, spec);
    return Material(
        color: palette.background,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
            key: ValueKey(spec.key),
            borderRadius: BorderRadius.circular(18),
            onTap: () => onSelect(spec),
            child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(children: [
                  SizedBox(
                      height: 24,
                      child: Row(children: [
                        const SizedBox(width: 4),
                        Expanded(
                            child: Text(spec.label,
                                style: palette.type(15),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis)),
                        Icon(Icons.add_circle_outline,
                            color: palette.accent, size: 21),
                      ])),
                  const SizedBox(height: 6),
                  Expanded(
                      child: SizedBox.expand(child: _Preview(preview, tile)))
                ]))));
  }
}
