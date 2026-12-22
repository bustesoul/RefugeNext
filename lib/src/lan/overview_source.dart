part of 'flight_page.dart';

/// Only source pages provide this gesture. The same cards in the grid keep
/// their normal interactions and the editor owns its own drag gesture.
class _SourceCard extends StatelessWidget {
  const _SourceCard(this.card, this.child);
  final OverviewCard card;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    void add() {
      final page = context.findAncestorStateOfType<_FlightPageState>();
      if (page != null) unawaited(page._addToOverview(card));
    }

    return GestureDetector(
      key: ValueKey('source.${card.name}'),
      behavior: HitTestBehavior.opaque,
      onLongPress: add,
      onSecondaryTap: add,
      child: child,
    );
  }
}

/// A single entry point for editing a draft and adding from an instrument.
Future<List<DashboardTile>?> _openLibrary(
        BuildContext context, _OverviewReadings preview, int nextId,
        {DashboardTile? existing, DashboardTile? source}) =>
    showModalBottomSheet<List<DashboardTile>>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        constraints: const BoxConstraints(maxWidth: 960),
        backgroundColor: _DashboardPalette.of(context).surface,
        builder: (_) => _ComponentLibrary(preview, nextId,
            existing: existing, source: source));

extension on _FlightPageState {
  Future<void> _addToOverview(OverviewCard card) async {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final readings = _OverviewReadings(
        frame: widget.preview ? _simulation.current : widget.live?.frame,
        history: widget.preview ? _simulation.history : widget.history,
        person: widget.preview ? _simulation.person : widget.person,
        performance:
            widget.preview ? _simulation.performance : widget.performance,
        timeline: widget.preview ? _demoTimeline : widget.timeline,
        controls: null,
        stale: true);
    final spec = DashboardWidgetRegistry.bySource[card]!;
    final source = DashboardTile(_view.layout.nextId, spec,
        seconds:
            card == OverviewCard.performance ? _performanceSeconds : _seconds,
        performanceMetric: _metric);
    final result =
        await _openLibrary(context, readings, source.id, source: source);
    if (!mounted || result == null) return;
    final ok = await _view.appendCard(result.single);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(ok ? '已添加到总览' : '布局保存失败')));
  }
}
