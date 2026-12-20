part of 'flight_page.dart';

Rect? _verticalHinge(BuildContext context) {
  final hinge = MediaQuery.displayFeaturesOf(context)
      .where((f) =>
          f.type == DisplayFeatureType.hinge &&
          f.bounds.width > 0 &&
          f.bounds.height > f.bounds.width)
      .firstOrNull;
  return hinge?.bounds
      .shift(Offset(-MediaQuery.viewPaddingOf(context).left, 0));
}

/// On a horizontal hinge, keep the scrolling region on the larger display.
/// A flat continuous fold has no occluded area and uses the whole window.
Widget _avoidHinge(BuildContext context, Widget child) {
  final size = MediaQuery.sizeOf(context);
  for (final f in MediaQuery.displayFeaturesOf(context)) {
    final b = f.bounds;
    if (f.type != DisplayFeatureType.hinge || b.isEmpty) continue;
    final vertical = b.height > b.width;
    if (vertical && b.left >= 280 && size.width - b.right >= 280) continue;
    final first = vertical
        ? b.left >= size.width - b.right
        : b.top >= size.height - b.bottom;
    return DisplayFeatureSubScreen(
        anchorPoint: first ? Offset.zero : size.bottomRight(Offset.zero),
        child: child);
  }
  return child;
}

/// Resolve a single ordered layout for the current window. Geometry never
/// depends on telemetry, so a missing reading cannot move another control.
class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid(this.tiles, this.item, {this.controller});
  final List<DashboardTile> tiles;
  final Widget Function(BuildContext, DashboardTile) item;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final hinge = _verticalHinge(context);
    final positions = {
      for (final (i, tile) in tiles.indexed) ValueKey(tile.id): i
    };
    return GridView.builder(
        controller: controller,
        primary: false,
        padding: const EdgeInsets.only(bottom: 16),
        gridDelegate: _TileDelegate(tiles, hinge),
        itemCount: tiles.length,
        findChildIndexCallback: (key) => positions[key],
        itemBuilder: (context, index) {
          final tile = tiles[index];
          return KeyedSubtree(
              key: ValueKey(tile.id), child: item(context, tile));
        });
  }
}

class _TileDelegate extends SliverGridDelegate {
  const _TileDelegate(this.tiles, this.hinge);
  final List<DashboardTile> tiles;
  final Rect? hinge;

  @override
  bool shouldRelayout(_TileDelegate oldDelegate) =>
      oldDelegate.tiles != tiles || oldDelegate.hinge != hinge;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    const gap = 8.0;
    final width = constraints.crossAxisExtent;
    final split =
        hinge != null && hinge!.left >= 280 && width - hinge!.right >= 280;
    final columns = split
        ? 8
        : width >= 1000
            ? 12
            : width >= 600
                ? 8
                : 4;
    final heights = List.filled(columns, 0);
    final cells = <SliverGridGeometry>[];
    var row = 0;
    var start = 0;
    for (final tile in tiles) {
      final span = math.min(tile.size.columns, split ? 4 : columns);
      // Start each search at the previous tile, preserving reading order.
      while (true) {
        if (start + span > columns) {
          start = 0;
          row++;
          continue;
        }
        if (split && start < 4 && start + span > 4) {
          start = 4;
          continue;
        }
        if (heights.getRange(start, start + span).any((h) => h > row)) {
          start++;
          continue;
        }
        break;
      }
      final second = split && start >= 4;
      final origin = second ? hinge!.right : 0.0;
      final extent = split ? (second ? width - origin : hinge!.left) : width;
      final unit = (extent - gap) / (split ? 4 : columns);
      final rows = tile.rows;
      cells.add(SliverGridGeometry(
          scrollOffset: row * 92.0 + gap,
          crossAxisOffset: origin + gap + (second ? start - 4 : start) * unit,
          mainAxisExtent: rows * 92.0 - gap,
          crossAxisExtent: math.max(1, unit * span - gap)));
      heights.fillRange(start, start + span, row + rows);
      start += span;
    }
    return _TileGeometry(cells, heights.reduce(math.max) * 92.0);
  }
}

class _TileGeometry extends SliverGridLayout {
  const _TileGeometry(this.cells, this.height);
  final List<SliverGridGeometry> cells;
  final double height;
  @override
  double computeMaxScrollOffset(int childCount) => height;
  @override
  SliverGridGeometry getGeometryForChildIndex(int index) => cells[index];
  @override
  int getMinChildIndexForScrollOffset(double scrollOffset) {
    final i = cells.indexWhere((c) => c.trailingScrollOffset > scrollOffset);
    return i < 0 ? math.max(0, cells.length - 1) : i;
  }

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset) =>
      math.max(0, cells.lastIndexWhere((c) => c.scrollOffset <= scrollOffset));
}
