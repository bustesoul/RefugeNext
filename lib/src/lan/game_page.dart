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
        GamePhase.waitingService => '在游戏设置中开启 Game Telemetry',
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
                stale: _service.phase == GamePhase.stale);
          }
          return ConnectionScaffold(
            title: '连接游戏',
            child: ListView(children: [
              ConnectionGroup(items: [
                connectionRow(
                    context, Icons.monitor_heart_outlined, _service.status,
                    subtitle: _hint),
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
