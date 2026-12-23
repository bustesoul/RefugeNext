part of 'flight_page.dart';

class _OverviewEditor extends StatefulWidget {
  const _OverviewEditor(this.view);
  final DashboardView view;

  @override
  State<_OverviewEditor> createState() => _OverviewEditorState();
}

class _OverviewEditorState extends State<_OverviewEditor> {
  late List<DashboardTile> _tiles = widget.view.layout.tiles;
  late int _nextId = widget.view.layout.nextId;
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
      exampleTrip: _exampleTrip(),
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
          .showSnackBar(const SnackBar(content: Text('布局保存失败')));
    }
  }

  Future<void> _add() async {
    final configured = await _library();
    if (!mounted || configured == null || configured.isEmpty) return;
    _nextId += configured.length;
    setState(() => _tiles = [..._tiles, ...configured]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  Future<List<DashboardTile>?> _library([DashboardTile? tile]) =>
      _openLibrary(context, _preview, _nextId, existing: tile);

  Future<void> _change(DashboardTile tile) async {
    final configured = await _library(tile);
    if (!mounted || configured == null) return;
    setState(() => _tiles = [
          for (final entry in _tiles) entry == tile ? configured.single : entry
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
    final name = tile.label;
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
                          if (_tiles.isEmpty)
                            const Spacer()
                          else
                            Expanded(
                                child: _OverviewGrid(_tiles, _editable,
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
                          if (_tiles.isEmpty) const Spacer(),
                        ]))))));
  }
}

// The regular preview starts in atmospheric flight. Fixed jump cards need
// a separate in-progress leg without changing either automatic flight card.
QuantumReading _exampleTrip() {
  final speeds = QuantumSpeedHistory();
  for (var ms = 0; ms <= 20000; ms += 250) {
    speeds.addRemote(ms, 210 * math.sin(ms / 30000 * math.pi));
  }
  return QuantumReading(QuantumPhase.traveling,
      destination: '微科技',
      speeds: speeds,
      meters: 1.2e9,
      seconds: 12,
      progress: .68,
      arrival: DateTime(2956, 1, 1, 18, 42, 30));
}
