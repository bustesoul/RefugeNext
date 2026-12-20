part of 'flight_page.dart';

class _RecentEvents extends StatelessWidget {
  const _RecentEvents(this.timeline);
  final GameTimeline timeline;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: timeline,
      builder: (context, _) {
        final palette = _DashboardPalette.of(context);
        final count = math.min(3, timeline.length);
        return _Panel(
          padding: EdgeInsets.zero,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: count == 0 ? null : () => _open(context),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Column(children: [
                  Row(children: [
                    Icon(Icons.history, size: 20, color: palette.accent),
                    const SizedBox(width: 6),
                    Expanded(child: Text('最近事件', style: palette.type(16))),
                    if (count > 0) ...[
                      Text('全部 ${timeline.length} 条',
                          style: palette.type(13, color: palette.accent)),
                      Icon(Icons.chevron_right,
                          size: 18, color: palette.accent),
                    ],
                  ]),
                  const SizedBox(height: 5),
                  if (count == 0) const _NoEvents(),
                  for (var i = 0; i < count; i++)
                    _EventRow(timeline[i],
                        first: i == 0, last: i == count - 1, compact: true),
                ]),
              ),
            ),
          ),
        );
      });

  void _open(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => FractionallySizedBox(
        heightFactor: .76,
        child: ColoredBox(
          color: _DashboardPalette.of(context).surfaceEnd,
          child: SafeArea(
            top: false,
            child: _EventSheet(timeline),
          ),
        ),
      ),
    );
  }
}

class _EventSheet extends StatefulWidget {
  const _EventSheet(this.timeline);
  final GameTimeline timeline;

  @override
  State<_EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<_EventSheet> {
  final _selected = <EventCategory>{};
  final _scroll = ScrollController(keepScrollOffset: false);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toggle(EventCategory? category) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      if (category == null) {
        _selected.clear();
      } else if (!_selected.add(category)) {
        _selected.remove(category);
      }
    });
  }

  Widget _filter(EventCategory? category) {
    final palette = _DashboardPalette.of(context);
    final selected =
        category == null ? _selected.isEmpty : _selected.contains(category);
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: () => _toggle(category),
        style: TextButton.styleFrom(
          backgroundColor: selected ? palette.accent : palette.filter,
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(category?.label ?? '全部',
            maxLines: 1,
            style: palette.type(14,
                color: selected ? palette.onAccent : palette.muted)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    return Column(children: [
      const SizedBox(height: 10),
      Container(
          width: 35,
          height: 4,
          decoration: BoxDecoration(
              color: palette.line, borderRadius: BorderRadius.circular(3))),
      Expanded(
          child: ListenableBuilder(
        listenable: widget.timeline,
        builder: (context, _) {
          final timeline = widget.timeline;
          final filtered = _selected.isEmpty
              ? null
              : [
                  for (var i = 0; i < timeline.length; i++)
                    if (_selected.contains(timeline[i].kind.category))
                      timeline[i]
                ];
          final count = filtered?.length ?? timeline.length;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 6, 0),
              child: Row(children: [
                Text('游戏事件', style: palette.type(19)),
                const SizedBox(width: 10),
                Expanded(
                    child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                            filtered == null
                                ? '共 ${timeline.length} 条'
                                : '$count / ${timeline.length} 条',
                            style: palette.type(13, color: palette.muted)))),
                IconButton(
                    icon: Icon(Icons.close, color: palette.ink),
                    tooltip: '关闭',
                    onPressed: () => Navigator.pop(context)),
              ]),
            ),
            ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(dragDevices: {
                ...ScrollConfiguration.of(context).dragDevices,
                PointerDeviceKind.mouse
              }),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Row(children: [
                  _filter(null),
                  for (final category in EventCategory.values) ...[
                    const SizedBox(width: 6),
                    _filter(category),
                  ],
                ]),
              ),
            ),
            Divider(height: 1, color: palette.line),
            Expanded(
                child: count == 0
                    ? Center(
                        child: timeline.length == 0
                            ? const _NoEvents()
                            : Text('暂无符合条件的事件',
                                style: palette.type(14, color: palette.muted)))
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        itemCount: count,
                        itemBuilder: (_, i) => _EventRow(
                            filtered?[i] ?? timeline[i],
                            first: i == 0,
                            last: i == count - 1))),
          ]);
        },
      )),
    ]);
  }
}

class _NoEvents extends StatelessWidget {
  const _NoEvents();
  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text('暂无事件', style: palette.type(14, color: palette.muted)));
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.entry,
      {required this.first, required this.last, this.compact = false});
  final TimelineEntry entry;
  final bool first, last, compact;

  @override
  Widget build(BuildContext context) {
    final palette = _DashboardPalette.of(context);
    final color = switch (entry.kind) {
      TimelineKind.death ||
      TimelineKind.downed ||
      TimelineKind.hit ||
      TimelineKind.missile ||
      TimelineKind.shield =>
        palette.danger,
      TimelineKind.credit || TimelineKind.respawn => palette.ready,
      TimelineKind.debit ||
      TimelineKind.crime ||
      TimelineKind.vacuum =>
        palette.warning,
      _ => palette.accent,
    };
    final t = entry.time;
    String two(int n) => n.toString().padLeft(2, '0');
    final time = '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
    return Stack(children: [
      Positioned(
          left: 9,
          top: 0,
          bottom: 0,
          child: Column(children: [
            Expanded(
                child: Container(width: 1, color: first ? null : palette.line)),
            const SizedBox(height: 12),
            Expanded(
                child: Container(width: 1, color: last ? null : palette.line)),
          ])),
      Row(children: [
        SizedBox(
            width: 19,
            child: Center(
                child: Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(shape: BoxShape.circle, color: color)))),
        const SizedBox(width: 7),
        if (compact) ...[
          Text(time, style: palette.type(12, color: palette.muted)),
          const SizedBox(width: 9),
          Expanded(
              child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Text(entry.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: palette.type(13)))),
        ] else
          Expanded(
              child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${two(t.month)}/${two(t.day)}  $time',
                            style: palette.type(13, color: palette.muted)),
                        const SizedBox(height: 5),
                        Text(entry.text, style: palette.type(16)),
                      ]))),
      ]),
    ]);
  }
}
