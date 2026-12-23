import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'config.dart';
import 'connection_theme.dart';
import 'game_connection.dart';
import 'dashboard_data.dart';
import 'dashboard_sync.dart';
import 'dashboard_view.dart';
import 'flight_page.dart';
import 'game_page.dart';
import 'lan_link.dart';
import 'lan_metrics.dart';

export 'config.dart' show lanTest, showGameConnection;

Route<void>? _management;

void openLanPage(BuildContext context) {
  if (_management != null) return;
  final route = MaterialPageRoute<void>(builder: (_) => const LanPage());
  _management = route;
  Navigator.of(context, rootNavigator: true)
      .push(route)
      .whenComplete(() => _management = null);
}

void openConnectionFromTray() {
  final context = gameNavigatorKey.currentContext;
  if (context == null) return;
  closeGameFromTray();
  if (_management == null) openLanPage(context);
}

class GameConnectionCard extends StatelessWidget {
  const GameConnectionCard({super.key, this.service});
  final GameConnectionService? service;

  @override
  Widget build(BuildContext context) {
    final game = service ?? GameConnectionService.instance;
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) => ConnectionGroup(
        items: [
          SwitchListTile(
            secondary: const Padding(
                padding: EdgeInsets.all(5),
                child: Icon(Icons.sports_esports_outlined, size: 25)),
            activeThumbColor: theme.colorScheme.primary,
            title: const Text('连接本机游戏',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(game.paused ? '随游戏启动' : game.status,
                style: theme.connectionHint),
            value: !game.paused,
            onChanged: game.setEnabled,
          ),
          if (game.phase == GamePhase.waitingService ||
              game.phase == GamePhase.stale)
            const TelemetryGuide(),
          if (!game.paused)
            connectionRow(context, Icons.monitor_heart_outlined,
                game.phase == GamePhase.live ? '打开仪表' : '查看连接状态',
                onTap: () => openGamePage(context)),
        ],
      ),
    );
  }
}

class _MobileService extends StatelessWidget {
  const _MobileService();
  @override
  Widget build(BuildContext context) {
    final host = DesktopLan.instance;
    final theme = Theme.of(context);
    return ConnectionGroup(
      items: [
        SwitchListTile(
          secondary: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(Icons.devices_rounded, size: 25)),
          activeThumbColor: theme.colorScheme.primary,
          title:
              const Text('手机互联', style: TextStyle(fontWeight: FontWeight.bold)),
          value: host.link != null,
          onChanged: (enabled) => enabled ? host.enable() : host.stop(),
        ),
      ],
    );
  }
}

class LanPage extends StatefulWidget {
  const LanPage({super.key, this.createPhoneLink});
  @visibleForTesting
  final LanLink Function()? createPhoneLink;
  @override
  State<LanPage> createState() => _LanPageState();
}

class _LanPageState extends State<LanPage> with WidgetsBindingObserver {
  static const _native = MethodChannel('refuge/lan');
  final host = DesktopLan.instance;
  final _phoneView = DashboardView();
  DashboardSync? phone;
  DashboardData? _frozen;
  Timer? _resumeTimeout;
  bool scanning = false, awake = false, managing = false, suspended = false;
  bool get pc => Platform.isWindows;
  DashboardSync? get sync => pc ? host.sync : phone;

  @override
  void initState() {
    super.initState();
    if (pc) {
      host.addListener(_redraw);
    } else {
      WidgetsBinding.instance.addObserver(this);
      _start();
    }
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  void _wake(bool value) {
    if (awake == value || !gameCompanion) return;
    awake = value;
    _native.invokeMethod<void>('awake', value).ignore();
  }

  void _start() {
    final link = widget.createPhoneLink?.call() ?? LanLink(desktop: false);
    phone = DashboardSync(link)..addListener(_readingsChanged);
    link.addListener(_connection);
    if (_frozen != null) {
      _resumeTimeout = Timer(const Duration(seconds: 5), _showManagement);
    }
    link.start();
  }

  void _clearFrozen() {
    _resumeTimeout?.cancel();
    _resumeTimeout = null;
    _frozen?.dispose();
    _frozen = null;
  }

  void _readingsChanged() {
    final current = phone;
    if (_frozen != null &&
        current != null &&
        current.link.connected &&
        current.data.ready &&
        !current.stale) {
      _clearFrozen();
    }
    _redraw();
  }

  void _showManagement() {
    _clearFrozen();
    managing = true;
    _connection();
  }

  void _connection() {
    final link = phone?.link;
    // A new pairing requires explicit approval, never cover it with old data.
    if (_frozen != null && link != null && link.code.isNotEmpty) {
      _clearFrozen();
    }
    final online = link?.connected == true;
    if (!online) managing = false;
    _wake(online && !managing && !suspended);
    _redraw();
  }

  void _stop({bool freeze = false}) {
    _wake(false);
    _resumeTimeout?.cancel();
    _resumeTimeout = null;
    final old = phone;
    phone = null;
    if (old == null) return;
    old.removeListener(_readingsChanged);
    old.link.removeListener(_connection);
    if (freeze &&
        !managing &&
        _frozen == null &&
        old.link.connected &&
        old.data.ready) {
      _frozen = old.detachReadings();
    }
    old.dispose();
    old.link.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      suspended = false;
      if (phone == null) _start();
      _connection();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      suspended = true;
      if (!scanning) _stop(freeze: state == AppLifecycleState.paused);
      if (state == AppLifecycleState.detached) _clearFrozen();
      _redraw();
    }
  }

  Future<void> _scan() async {
    if (scanning) return;
    scanning = true;
    String? error;
    try {
      final code = await _native.invokeMethod<String>('scan');
      if (!mounted) return;
      if (code != null) {
        error = phone?.link.scan(code);
      }
    } on PlatformException catch (e) {
      error = e.code == 'camera_denied' ? '请在系统设置中允许避难所使用相机' : '无法打开相机';
    } finally {
      scanning = false;
    }
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  void dispose() {
    host.removeListener(_redraw);
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    _clearFrozen();
    _phoneView.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = sync;
    final frozen = _frozen;
    if (!pc &&
        !managing &&
        (frozen != null || session?.link.connected == true)) {
      final d = frozen ?? session!.data;
      final reconnecting = frozen != null;
      if (!reconnecting && session != null && d.ready && !session.stale) {
        final frame = session.frames;
        final connection = session.link.metrics;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              identical(session, phone) &&
              identical(connection, session.link.metrics)) {
            session.rendered(frame);
          }
        });
      }
      if (!d.ready) {
        return ConnectionScaffold(
          title: '同步仪表',
          child: ListView(children: [
            ConnectionGroup(items: [
              connectionRow(context, Icons.desktop_windows_rounded, '电脑已连接',
                  subtitle: d.phase.label, onTap: _showManagement),
              if (d.phase == GamePhase.waitingService) const TelemetryGuide(),
              connectionRow(context, Icons.link_off_rounded, '断开连接',
                  onTap: session?.link.reject),
            ]),
          ]),
        );
      }
      return FlightPage(
        view: _phoneView,
        live: d.flight,
        performance: d.performance,
        person: d.person,
        history: d.history,
        timeline: d.timeline,
        controls: reconnecting ? null : d.controls,
        reconnecting: reconnecting,
        staleHint: d.phase == GamePhase.stale ? TelemetryGuide.reminder : null,
        stale: reconnecting || session!.stale,
        onManageConnection: _showManagement,
      );
    }
    return ConnectionScaffold(
      title: gameCandidate
          ? '游戏连接'
          : pc
              ? '局域网互联'
              : '连接电脑',
      child: session != null
          ? _Devices(
              key: ObjectKey(session),
              session: session,
              scan: _scan,
              resume: () {
                managing = false;
                _connection();
              })
          : !pc
              ? const SizedBox.shrink()
              : ListView(children: [
                  if (gameCandidate) ...[
                    const GameConnectionCard(),
                    const _MobileService(),
                  ] else
                    ConnectionGroup(
                      items: [
                        connectionRow(context, Icons.devices_rounded, '开启互联服务',
                            subtitle: '将游戏仪表同步到同一局域网的手机', onTap: host.enable),
                      ],
                    ),
                ]),
    );
  }
}

class _Devices extends StatefulWidget {
  const _Devices(
      {super.key,
      required this.session,
      required this.scan,
      required this.resume});
  final DashboardSync session;
  final VoidCallback scan, resume;
  @override
  State<_Devices> createState() => _DevicesState();
}

class _DevicesState extends State<_Devices> {
  LanLink get link => widget.session.link;
  final text = TextEditingController();

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void _send() {
    final body = text.text.trim();
    if (body.isEmpty || !link.connected) return;
    link.metrics.text(body);
    text.clear();
  }

  Widget _panel(List<Widget> children, {String? title}) =>
      ConnectionGroup(title: title, items: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children),
        ),
      ]);

  Widget _status(BuildContext context) {
    final pc = link.desktop;
    final online = link.connected;
    final address = link.addresses.join('  ·  ');
    return ConnectionGroup(
      items: [
        connectionRow(
            context,
            pc ? Icons.computer_rounded : Icons.smartphone_rounded,
            pc && link.status == '准备中' ? '电脑端 · 尚未开启' : link.status,
            subtitle: online
                ? link.peer
                : address.isEmpty
                    ? null
                    : '本机  $address',
            trailing: link.paired
                ? TextButton(onPressed: link.forget, child: const Text('解除配对'))
                : null),
        if (!link.active)
          connectionRow(context, Icons.wifi_tethering, pc ? '开启互联服务' : '重新搜索',
              onTap: pc ? DesktopLan.instance.enable : link.start),
      ],
    );
  }

  Widget _pairing(BuildContext context) {
    final theme = Theme.of(context);
    return _panel([
      connectionRow(
          context,
          link.desktop ? Icons.smartphone_rounded : Icons.computer_rounded,
          link.desktop ? '配对手机' : '配对电脑',
          subtitle: link.peer),
      const SizedBox(height: 8),
      FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(link.code,
              style: theme.textTheme.displaySmall?.copyWith(
                  letterSpacing: 8,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary))),
      const SizedBox(height: 12),
      Text('允许手机查看仪表并控制游戏',
          textAlign: TextAlign.center, style: theme.connectionHint),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(
            child: OutlinedButton(
                onPressed: link.reject, child: const Text('取消'))),
        const SizedBox(width: 12),
        Expanded(
            child: FilledButton(
                onPressed: link.accepted ? null : link.confirm,
                child: Text(link.accepted ? '等待对方确认' : '确认配对'))),
      ]),
    ], title: '核对配对码');
  }

  Widget _nearby(BuildContext context) {
    final devices = link.devices;
    return ConnectionGroup(title: Platform.isIOS ? '连接电脑' : '附近的电脑', items: [
      if (link.paired)
        connectionRow(context, Icons.sync_rounded, '重新连接',
            subtitle: link.remembered,
            onTap: () => link.select(link.remembered)),
      if (devices.isEmpty && !Platform.isIOS)
        connectionRow(context, Icons.wifi_find_rounded, '搜索中',
            trailing: const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2))),
      for (final host in devices)
        connectionRow(context, Icons.desktop_windows_rounded, '避难所 · Windows',
            subtitle: link.routes(host).join('  ·  '),
            onTap: () => link.connectDevice(host)),
      if (gameCompanion)
        connectionRow(context, Icons.qr_code_scanner, '扫描电脑二维码',
            subtitle: Platform.isIOS ? '在同一局域网的电脑上打开「游戏连接 → 手机互联」' : null,
            onTap: widget.scan),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme;
    final pc = link.desktop;
    return ListenableBuilder(
        listenable: link,
        builder: (_, __) {
          final m = link.metrics;
          final sample = m.sample;
          return ListView(children: [
            if (pc && gameCandidate) ...[
              const GameConnectionCard(),
              const _MobileService(),
            ],
            if (link.code.isEmpty) _status(context),
            if (link.code.isNotEmpty)
              _pairing(context)
            else if (link.connected) ...[
              ConnectionGroup(
                title: '同步仪表',
                note: gameCandidate
                    ? '网络延迟 ${m.p95?.toStringAsFixed(0) ?? "—"} ms'
                    : '已同步 ${widget.session.frames} 帧',
                items: [
                  if (!pc || lanTest)
                    connectionRow(
                        context, Icons.monitor_heart_outlined, '打开同步仪表',
                        onTap:
                            pc ? () => openGamePage(context) : widget.resume),
                  connectionRow(context, Icons.link_off_rounded, '断开连接',
                      onTap: link.reject),
                ],
              ),
              if (lanTest)
                ExpansionTile(title: const Text('连接诊断'), children: [
                  _panel([
                    Text(
                        '往返 P95  ${m.p95?.toStringAsFixed(1) ?? "—"} ms   ·   ${m.samples} 次',
                        style: style.titleMedium),
                    if (widget.session.displayP95 case final latency?)
                      Text('仪表刷新 P95  $latency ms（含回执）'),
                    const SizedBox(height: 4),
                    Text(
                        '发送 ${m.tx}   收到 ${m.rx}   回执 ${m.acknowledged}   异常 ${m.errors}'),
                    if (link.discoveryMs != null || link.reconnectMs != null)
                      Text([
                        if (link.discoveryMs != null)
                          '发现 ${link.discoveryMs} ms',
                        if (link.reconnectMs != null)
                          '重连 ${link.reconnectMs} ms'
                      ].join('   ·   ')),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      FilledButton.tonal(
                          onPressed: () => m.burst(),
                          child: const Text('双向各发 100 条')),
                      if (pc)
                        FilledButton(
                            onPressed: m.flying ? null : link.simulate,
                            child: const Text('模拟飞行 5 分钟')),
                      OutlinedButton(
                          onPressed: link.interrupt, child: const Text('测试重连')),
                    ]),
                  ]),
                  _panel([
                    Text('模拟遥测  ·  20 Hz', style: style.titleMedium),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                        value: m.received / LanMetrics.total,
                        borderRadius: BorderRadius.circular(8)),
                    const SizedBox(height: 8),
                    Text(
                        '收到 ${m.received} / ${LanMetrics.total}   异常 ${m.frameErrors}   用时 ${(m.elapsedMs / 1000).toStringAsFixed(1)} 秒'),
                    if (sample != null) ...[
                      const SizedBox(height: 6),
                      Text(
                          '速度 ${sample["speed"]} m/s   护盾 ${sample["shield"]}%   量子燃料 ${sample["quantum"]}%   氢燃料 ${sample["hydrogen"]}%'),
                    ],
                  ]),
                  _panel([
                    Row(children: [
                      Expanded(
                          child: TextField(
                              controller: text,
                              maxLength: 512,
                              onSubmitted: (_) => _send(),
                              decoration: theme
                                  .connectionField(hint: '发送消息给对方')
                                  .copyWith(counterText: ''))),
                      IconButton.filled(
                          onPressed: _send,
                          icon: const Icon(Icons.send_rounded)),
                    ]),
                    for (final line in m.messages)
                      Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(line,
                              maxLines: 2, overflow: TextOverflow.ellipsis)),
                  ]),
                ]),
            ] else if (link.active) ...[
              if (pc && link.invitation.isNotEmpty)
                _panel([
                  // Keep the QR quiet zone light in both themes.
                  Center(
                      child: QrImageView(
                          data: link.invitation,
                          size: 204,
                          backgroundColor: Colors.white)),
                ], title: '手机扫码配对'),
              if (!pc) _nearby(context),
            ],
            if (pc && lanTest)
              OutlinedButton(
                  onPressed: () => DesktopLan.instance.stop(),
                  child: const Text('关闭互联服务')),
          ]);
        });
  }
}
