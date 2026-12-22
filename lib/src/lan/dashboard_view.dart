import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard_layout.dart';
import 'performance_telemetry.dart';

enum DashboardTab { personal, flight, overview, tactical, systems, performance }

/// Local tab and chart choices, independent of the network session.
class DashboardView extends ChangeNotifier {
  DashboardTab? _tab;
  DashboardTab? get tab => _tab;

  // Seat and connection transitions already trigger a rebuild. A player who
  // pinned the overview leaves it only by explicitly selecting a different tab.
  void resetForSeat() {
    if (_tab != DashboardTab.overview) _tab = null;
  }

  int seconds = 60, performanceSeconds = 60;
  PerformanceMetric metric = PerformanceMetric.fps;
  DashboardLayout layout = DashboardLayout.defaults;
  static const _pinnedKey = 'refuge.dashboard.overview.pinned';
  Future<void>? _loading;
  bool _closed = false, _picked = false;

  Future<void> restore() => _loading ??= _restore();

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_closed) return;
      layout =
          DashboardLayout.decode(prefs.getString(DashboardLayout.storageKey));
      if (!_picked && tab == null && prefs.getBool(_pinnedKey) == true) {
        _tab = DashboardTab.overview;
      }
      if (tab == DashboardTab.overview) notifyListeners();
    } catch (_) {
      // The dashboard is usable with defaults when local storage is unavailable.
    }
  }

  // Range and metric taps on different cards can arrive before the previous
  // preference write completes. Apply each change to the latest saved layout.
  late Future<bool> _writes = Future.value(true);
  Future<bool> saveLayout(DashboardLayout next) => _write((_) => next);

  Future<bool> updateCard(int id, {int? seconds, PerformanceMetric? metric}) =>
      _write((current) => DashboardLayout([
            for (final tile in current.tiles)
              if (tile.id == id)
                tile.configure(seconds: seconds, performanceMetric: metric)
              else
                tile
          ]));

  Future<bool> appendCard(DashboardTile card) =>
      _write((current) => DashboardLayout([
            ...current.tiles,
            DashboardTile(current.nextId, card.spec,
                size: card.size,
                seconds: card.seconds,
                performanceMetric: card.performanceMetric)
          ]));

  Future<bool> _write(DashboardLayout Function(DashboardLayout) change) =>
      _writes = _writes.then((_) async {
        await restore();
        if (_closed) return false;
        final next = change(layout);
        try {
          final prefs = await SharedPreferences.getInstance();
          if (!await prefs.setString(
              DashboardLayout.storageKey, next.encode())) {
            return false;
          }
          if (!_closed) {
            layout = next;
            notifyListeners();
          }
          return true;
        } catch (_) {
          return false;
        }
      });

  Future<void> _pin(bool value) async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_pinnedKey, value);
    } catch (_) {
      // Keep the selection for this session.
    }
  }

  void update(
      {DashboardTab? page,
      int? range,
      int? performanceRange,
      PerformanceMetric? chart}) {
    if (page != null) {
      if (!_picked ||
          (tab == DashboardTab.overview) != (page == DashboardTab.overview)) {
        unawaited(_pin(page == DashboardTab.overview));
      }
      _picked = true;
      _tab = page;
    }
    seconds = range ?? seconds;
    performanceSeconds = performanceRange ?? performanceSeconds;
    metric = chart ?? metric;
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
