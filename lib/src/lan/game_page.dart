import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'connection_theme.dart';
import 'flight_page.dart';
import 'game_connection.dart';

final gameNavigatorKey = GlobalKey<NavigatorState>();
Route<void>? _gameRoute;

void closeGameFromTray() {
  final route = _gameRoute;
  if (route != null && route.isCurrent) route.navigator?.pop();
}

void openGamePage(BuildContext context) {
  if (_gameRoute != null) return;
  final route = MaterialPageRoute<void>(builder: (_) => const GamePage());
  _gameRoute = route;
  Navigator.of(context, rootNavigator: true)
      .push(route)
      .whenComplete(() => _gameRoute = null);
}

void openGameFromTray() {
  final context = gameNavigatorKey.currentContext;
  if (context != null) openGamePage(context);
}

class GameConnectionLabel extends StatelessWidget {
  const GameConnectionLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final service = GameConnectionService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => FittedBox(
        alignment: Alignment.centerLeft,
        fit: BoxFit.scaleDown,
        child: Text('连接游戏 · ${service.phase.label}'),
      ),
    );
  }
}

class TelemetryGuide extends StatelessWidget {
  const TelemetryGuide({super.key});

  static const menu = '通讯、面部捕捉、VR & 头部追踪';
  static const steps = '滑到最底部，把口令框上方的三个开关都设为「是」。';
  static const reminder = '选项菜单 → $menu\n$steps';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('开启游戏遥测',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('在游戏的「选项菜单」中，打开最右侧的「$menu」。'),
        const SizedBox(height: 4),
        const Text(steps),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.onSurface.withValues(alpha: .05),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(children: [
              // The current Chinese client shows untranslated keys. Match
              // their distinctive suffixes without the shared @pause_Options.
              for (final label in const [
                'GameTelemetryEnabled',
                'GameTelemetryTriggerActions',
                'GameTelemetryDebugInfo',
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Expanded(child: Text(label, style: theme.connectionHint)),
                    const SizedBox(width: 10),
                    Text('是',
                        style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.primary)),
                  ]),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key, this.standalone = false, this.service});
  final bool standalone;
  final GameConnectionService? service;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final _service = widget.service ?? GameConnectionService.instance;

  @override
  void initState() {
    super.initState();
    if (widget.standalone) {
      _service.addListener(_updateTitle);
      _updateTitle();
    }
  }

  void _updateTitle() {
    unawaited(windowManager.setTitle('避难所 · 飞行仪表 · ${_service.status}'));
  }

  @override
  void dispose() {
    if (widget.standalone) _service.removeListener(_updateTitle);
    super.dispose();
  }

  String? get _hint => switch (_service.phase) {
        GamePhase.waitingGame => '启动 Star Citizen 后自动连接',
        GamePhase.unverified => '无法确认端口 2942 对应的游戏进程',
        GamePhase.needDirectory => '选择当前运行的游戏目录，如 LIVE 或 PTU',
        GamePhase.rejected => '等待游戏更新遥测口令',
        GamePhase.backoff => _service.detail,
        _ => null,
      };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable:
            Listenable.merge([_service, _service.flight, _service.person]),
        builder: (context, _) {
          final flight = _service.flight.value;
          final person = _service.person.value;
          if (flight != null ||
              person != null ||
              _service.performance.game != null) {
            return FlightPage(
                view: _service.dashboardView,
                live: flight,
                performance: _service.performance,
                person: person,
                timeline: _service.timeline,
                controls: _service.controls,
                history: _service.history,
                staleHint: TelemetryGuide.reminder,
                stale: _service.phase == GamePhase.stale);
          }
          return ConnectionScaffold(
            title: '连接游戏',
            child: ListView(children: [
              ConnectionGroup(items: [
                connectionRow(
                    context, Icons.monitor_heart_outlined, _service.status,
                    subtitle: _hint),
                if (_service.phase == GamePhase.waitingService)
                  const TelemetryGuide(),
                if (_service.phase == GamePhase.needDirectory)
                  connectionRow(context, Icons.folder_open, '选择游戏目录',
                      onTap: () async {
                    final path = await FilePicker.getDirectoryPath();
                    if (mounted && path != null) {
                      _service.selectDirectory(path);
                    }
                  }),
              ]),
              ConnectionGroup(items: [
                connectionRow(
                    context,
                    _service.paused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    _service.paused ? '恢复自动连接' : '暂停自动连接',
                    onTap: () => _service.setEnabled(_service.paused)),
              ]),
            ]),
          );
        },
      );
}
