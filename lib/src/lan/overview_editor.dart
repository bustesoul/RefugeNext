part of 'flight_page.dart';

class _OverviewEditor extends StatefulWidget {
  const _OverviewEditor(this.view);
  final DashboardView view;

  @override
  State<_OverviewEditor> createState() => _OverviewEditorState();
}

class _OverviewEditorState extends State<_OverviewEditor> {
  late List<DashboardTile> _tiles = widget.view.layout.tiles;
  late int _nextId = _tiles.fold(0, (v, t) => math.max(v, t.id + 1));
  final _scroll = ScrollController();
  EdgeDraggingAutoScroller? _auto;
  bool _saving = false;
  final _sample = FlightSimulation();
  final _events = GameTimeline.preview();
  late final _OverviewReadings _preview = _OverviewReadings(
      frame: _sample.current,
      history: _sample.history,
      person: _sample.person,
      performance: _sample.performance,
      timeline: _events,
      controls: null,
      stale: true);

  @override
  void dispose() {
    _auto?.stopAutoScroll();
    _scroll.dispose();
    _events.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final saved = await widget.view.saveLayout(DashboardLayout(_tiles));
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('未能保存布局，请重试')));
    }
  }

  Future<void> _add() async {
    final spec = await showModalBottomSheet<ComponentSpec>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => const _ComponentLibrary());
    if (!mounted || spec == null) return;
    final tile = DashboardTile(_nextId++, spec);
    final configured = await _settings(tile, adding: true);
    if (!mounted || configured == null) return;
    setState(() => _tiles = [..._tiles, configured]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  Future<DashboardTile?> _settings(DashboardTile tile, {bool adding = false}) =>
      showModalBottomSheet<DashboardTile>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (_) => _TileSettings(tile, _preview, adding: adding));

  Future<void> _change(DashboardTile tile) async {
    final configured = await _settings(tile);
    if (!mounted || configured == null) return;
    setState(() => _tiles = [
          for (final entry in _tiles) entry == tile ? configured : entry
        ]);
  }

  void _move(int id, DashboardTile target) {
    final source = _tiles.indexWhere((e) => e.id == id);
    final to = _tiles.indexOf(target);
    if (source < 0 || to < 0 || source == to) return;
    final next = _tiles.toList();
    next.insert(to, next.removeAt(source));
    setState(() => _tiles = next);
  }

  Widget _editable(BuildContext context, DashboardTile tile) {
    final palette = _DashboardPalette.of(context);
    final name = tile.spec.label;
    final label = Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12), color: palette.handle),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.drag_indicator, color: Colors.white, size: 17),
          const SizedBox(width: 4),
          Flexible(
              child: Text(name,
                  style: palette.type(13, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis)),
        ]));
    final child = Stack(fit: StackFit.expand, children: [
      IgnorePointer(
          child: ExcludeSemantics(
              child: Opacity(
                  opacity: .55, child: _preview.buildTile(context, tile)))),
      Align(
          alignment: Alignment.center,
          child: Padding(
              padding: const EdgeInsets.only(left: 4, right: 4, top: 18),
              child: label)),
      Positioned(
          right: 0,
          top: 0,
          child: IconButton(
              tooltip: '移除$name',
              icon: Icon(Icons.remove_circle, color: palette.danger, size: 21),
              onPressed: () => setState(
                  () => _tiles = _tiles.where((e) => e != tile).toList()))),
    ]);
    return DragTarget<int>(
        onWillAcceptWithDetails: (d) => d.data != tile.id,
        onAcceptWithDetails: (d) => _move(d.data, tile),
        builder: (_, hover, __) => LongPressDraggable<int>(
              data: tile.id,
              maxSimultaneousDrags: 1,
              dragAnchorStrategy: pointerDragAnchorStrategy,
              onDragUpdate: (details) {
                final scrollable = Scrollable.of(context);
                _auto ??=
                    EdgeDraggingAutoScroller(scrollable, velocityScalar: 10);
                _auto!.startAutoScrollIfNecessary(Rect.fromCenter(
                    center: details.globalPosition, width: 24, height: 96));
              },
              onDragEnd: (_) {
                _auto?.stopAutoScroll();
                _auto = null;
              },
              feedback: Material(
                  color: Colors.transparent,
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: label)),
              childWhenDragging: Opacity(opacity: .22, child: child),
              child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  key: ValueKey('configure-${tile.id}'),
                  onTap: () => _change(tile),
                  child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color:
                                  hover.isEmpty ? palette.line : palette.accent,
                              width: hover.isEmpty ? 1 : 3)),
                      child: child)),
            ));
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    return _avoidHinge(
        context,
        PopScope(
            canPop: !_saving,
            child: Scaffold(
                backgroundColor: palette.background,
                appBar: AppBar(
                    centerTitle: true,
                    backgroundColor: palette.surface,
                    foregroundColor: palette.ink,
                    elevation: 0,
                    systemOverlayStyle: palette.overlay,
                    title: Text('编辑总览',
                        style: TextStyle(
                            fontSize: 18,
                            color: palette.ink,
                            fontWeight: FontWeight.bold)),
                    leadingWidth: 64,
                    leading: TextButton(
                        onPressed:
                            _saving ? null : () => Navigator.maybePop(context),
                        child:
                            Text('取消', style: TextStyle(color: palette.muted))),
                    actions: [
                      PopupMenuButton<bool>(
                          enabled: !_saving,
                          tooltip: '布局选项',
                          icon: Icon(Icons.more_horiz, color: palette.muted),
                          onSelected: (reset) => setState(() {
                                _tiles =
                                    reset ? DashboardLayout.defaults.tiles : [];
                                _nextId = math.max(_nextId, _tiles.length);
                              }),
                          itemBuilder: (_) => const [
                                PopupMenuItem(value: true, child: Text('恢复默认')),
                                PopupMenuItem(
                                    value: false, child: Text('清空布局')),
                              ]),
                      TextButton(
                          onPressed: _saving ? null : _save,
                          child: Text('保存',
                              style: TextStyle(
                                  color: palette.accent,
                                  fontWeight: FontWeight.bold)))
                    ]),
                body: SafeArea(
                    child: AbsorbPointer(
                        absorbing: _saving,
                        child: Column(children: [
                          Padding(
                              padding: const EdgeInsets.fromLTRB(12, 10, 12, 3),
                              child: Text('示例数据 · 长按拖动排序，点击调整组件',
                                  style:
                                      palette.type(13, color: palette.muted))),
                          Expanded(
                              child: _tiles.isEmpty
                                  ? Center(
                                      child: Text('从下方添加第一个组件',
                                          style: palette.type(15,
                                              color: palette.muted)))
                                  : _OverviewGrid(_tiles, _editable,
                                      controller: _scroll)),
                          Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                      minimumSize: const Size(240, 48)),
                                  icon: const Icon(Icons.add),
                                  label: const Text('添加组件'),
                                  onPressed: _add)),
                        ]))))));
  }
}

class _ComponentLibrary extends StatefulWidget {
  const _ComponentLibrary();
  @override
  State<_ComponentLibrary> createState() => _ComponentLibraryState();
}

class _ComponentLibraryState extends State<_ComponentLibrary> {
  ComponentGroup? group;
  String query = '';
  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final options = DashboardWidgetRegistry.entries
        .where((spec) =>
            (group == null || spec.group == group) &&
            ('${spec.label} ${spec.group.label} ${spec.source.name}'
                .toLowerCase()
                .contains(query)))
        .toList()
      ..sort((a, b) => a.group.index.compareTo(b.group.index));
    return Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: FractionallySizedBox(
            heightFactor: .9,
            child: Column(children: [
              const Text('组件库',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: TextField(
                      onChanged: (s) =>
                          setState(() => query = s.trim().toLowerCase()),
                      decoration: InputDecoration(
                          hintText: '搜索组件',
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          filled: true,
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(16))))),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(children: [
                    for (final g in <ComponentGroup?>[
                      null,
                      ...ComponentGroup.values
                    ])
                      Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: ChoiceChip(
                              selected: g == group,
                              showCheckmark: false,
                              label: Text(g?.label ?? '全部'),
                              onSelected: (_) => setState(() => group = g)))
                  ])),
              Expanded(
                  child: options.isEmpty
                      ? const Center(child: Text('没有匹配的组件'))
                      : ListView.builder(
                          key: ValueKey((query, group)),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: options.length,
                          itemBuilder: (_, index) {
                            final spec = options[index];
                            return ListTile(
                                key: ValueKey(spec.key),
                                leading: Icon(spec.icon, color: palette.accent),
                                title: Text(spec.label),
                                subtitle: Text(spec.group.label),
                                trailing: Icon(Icons.add_circle_outline,
                                    color: palette.accent),
                                onTap: () => Navigator.pop(context, spec));
                          })),
            ])));
  }
}

class _TileSettings extends StatefulWidget {
  const _TileSettings(this.tile, this.preview, {required this.adding});
  final DashboardTile tile;
  final _OverviewReadings preview;
  final bool adding;
  @override
  State<_TileSettings> createState() => _TileSettingsState();
}

class _TileSettingsState extends State<_TileSettings> {
  late DashboardTile tile = widget.tile;

  Widget _group(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Wrap(spacing: 7, runSpacing: 2, children: children)
      ]));

  @override
  Widget build(BuildContext context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(tile.spec.label,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('组件预览 · 示例数据', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Center(
                child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: tile.size == TileSize.small ? 200 : 520),
                    child: SizedBox(
                        height: tile.rows * 92.0 - 8,
                        child: IgnorePointer(
                            child: ExcludeSemantics(
                                child: widget.preview
                                    .buildTile(context, tile)))))),
            _group('组件大小', [
              for (final size in tile.spec.sizes)
                ChoiceChip(
                    label: Text(size.label),
                    selected: tile.size == size,
                    onSelected: (_) =>
                        setState(() => tile = tile.configure(size: size)))
            ]),
            Text('小组件占 2 列，中号占 4 列，大号占 8 列。屏幕较窄时自动适配。',
                style: Theme.of(context).textTheme.bodySmall),
            if (tile.spec.chart) ...[
              _group('图表指标', [
                for (final chart in OverviewChart.values)
                  ChoiceChip(
                      label: Text(chart.label),
                      selected: tile.spec.source == chart,
                      onSelected: (_) =>
                          setState(() => tile = tile.configure(chart: chart)))
              ]),
              _group('时间范围', [
                for (final seconds in DashboardTile.ranges)
                  ChoiceChip(
                      label: Text(seconds == 30 ? '30秒' : '${seconds ~/ 60}分钟'),
                      selected: tile.seconds == seconds,
                      onSelected: (_) => setState(
                          () => tile = tile.configure(seconds: seconds)))
              ]),
            ],
            const SizedBox(height: 14),
            FilledButton(
                onPressed: () => Navigator.pop(context, tile),
                child: Text(widget.adding ? '添加到总览' : '完成'))
          ])));
}
