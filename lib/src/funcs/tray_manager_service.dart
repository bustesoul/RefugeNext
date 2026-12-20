import '../lan/dashboard_sync.dart';
import '../lan/config.dart';
import '../lan/lan_page.dart' show openConnectionFromTray;
import '../lan/game_connection.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class TrayManagerService extends TrayListener {
  static final TrayManagerService _instance = TrayManagerService._internal();

  factory TrayManagerService() {
    return _instance;
  }

  TrayManagerService._internal();

  GameConnectionService? _game;
  VoidCallback? _openGame;

  /// 初始化系统托盘
  Future<void> initialize(
      {GameConnectionService? game, VoidCallback? openGame}) async {
    // 只在桌面平台启用
    if (!_isDesktopPlatform()) {
      return;
    }

    // 注册托盘监听器
    trayManager.addListener(this);

    // 设置托盘图标
    await _setTrayIcon();

    // 设置托盘菜单
    _game = game;
    _openGame = openGame;
    if (gameDashboard && game != null) {
      await DesktopLan.instance.restore();
      DesktopLan.instance.addListener(_setTrayMenu);
    }
    game?.addListener(_setTrayMenu);
    await _setTrayMenu();

    // 设置提示文字
    await trayManager.setToolTip(appTitle);
  }

  /// 从 assets 中提取图标文件到临时目录
  /// 返回提取后的文件路径
  Future<String> _extractIconFromAssets(String assetPath) async {
    try {
      // 获取临时目录
      final tempDir = await getTemporaryDirectory();

      // 从 asset 路径中提取文件名
      final fileName = path.basename(assetPath);

      // 构建临时文件路径
      final filePath = path.join(tempDir.path, fileName);
      final file = File(filePath);

      // 如果文件已存在，直接返回路径
      if (await file.exists()) {
        return filePath;
      }

      // 从 assets 读取文件数据
      final byteData = await rootBundle.load(assetPath);

      // 写入临时目录
      await file.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
      );

      return filePath;
    } catch (e) {
      if (kDebugMode) {
        print('提取图标文件失败: $e');
      }
      rethrow;
    }
  }

  /// 设置托盘图标
  Future<void> _setTrayIcon() async {
    String assetPath;

    if (Platform.isWindows) {
      // Windows优先使用ICO
      assetPath = 'assets/icons/tray_icon.ico';
    } else if (Platform.isMacOS) {
      // macOS使用PNG
      assetPath = 'assets/icons/rocket.png';
    } else {
      // Linux使用PNG
      assetPath = 'assets/icons/rocket.png';
    }

    try {
      // 从 assets 提取图标到临时目录
      final iconPath = await _extractIconFromAssets(assetPath);
      await trayManager.setIcon(iconPath);
    } catch (e) {
      if (kDebugMode) {
        print('设置托盘图标失败: $e');
      }
      // 如果提取 ICO 失败且在 Windows 上，尝试使用 PNG 作为后备
      if (Platform.isWindows && assetPath.endsWith('.ico')) {
        try {
          final fallbackPath =
              await _extractIconFromAssets('assets/icons/rocket.png');
          await trayManager.setIcon(fallbackPath);
        } catch (fallbackError) {
          if (kDebugMode) {
            print('设置后备托盘图标也失败: $fallbackError');
          }
        }
      }
    }
  }

  /// 设置托盘菜单
  Future<void> _setTrayMenu() async {
    Menu menu = Menu(
      items: [
        MenuItem(
          key: 'show_window',
          label: '显示窗口',
        ),
        if (gameDashboard)
          if (_game case final game?) ...[
            MenuItem.separator(),
            if (gameCandidate) MenuItem(key: 'game_settings', label: '游戏连接'),
            if (lanTest || !game.paused)
              MenuItem(key: 'game_panel', label: '飞行仪表 · ${game.phase.label}'),
            if (lanTest)
              MenuItem(
                  key: 'lan_toggle',
                  label: DesktopLan.instance.link == null
                      ? '开启局域网互联'
                      : '关闭互联 · ${DesktopLan.instance.status}'),
            if (lanTest || game.hasChosen)
              MenuItem(
                  key: 'game_toggle', label: game.paused ? '恢复自动连接' : '暂停自动连接'),
          ],
        MenuItem.separator(),
        MenuItem(
          key: 'exit',
          label: '退出',
        ),
      ],
    );

    await trayManager.setContextMenu(menu);
  }

  /// 检查是否为桌面平台
  bool _isDesktopPlatform() {
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  @override
  void onTrayIconMouseDown() {
    // 单击托盘图标时显示窗口
    _showWindow();
  }

  @override
  void onTrayIconRightMouseDown() {
    // 右键点击显示菜单（Windows和Linux）
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show_window':
        _showWindow();
        break;
      case 'game_settings' when gameCandidate:
        _showWindow().then((_) => openConnectionFromTray());
        break;
      case 'game_panel' when gameDashboard:
        _showWindow().then((_) => _openGame?.call());
        break;
      case 'lan_toggle' when lanTest:
        final host = DesktopLan.instance;
        if (host.link == null) {
          host.enable();
        } else {
          host.stop();
        }
        break;
      case 'game_toggle' when gameDashboard:
        final game = _game;
        if (game != null) {
          game.setEnabled(game.paused);
        }
        break;
      case 'exit':
        _exitApp();
        break;
    }
  }

  /// 显示主窗口
  Future<void> _showWindow() async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setSkipTaskbar(false);
  }

  /// 退出应用
  Future<void> _exitApp() async {
    await windowManager.destroy();
  }

  /// 销毁托盘
  Future<void> dispose() async {
    if (!_isDesktopPlatform()) {
      return;
    }

    if (gameDashboard && _game != null) {
      DesktopLan.instance.removeListener(_setTrayMenu);
      DesktopLan.instance.stop(save: false);
    }
    _game?.removeListener(_setTrayMenu);
    trayManager.removeListener(this);
    await trayManager.destroy();
  }
}
