import 'dart:io';

import 'package:babstrap_settings_screen/babstrap_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/funcs/theme.dart';
import 'package:refuge_next/src/lan/game_connection.dart';
import 'package:refuge_next/src/lan/game_page.dart';
import 'package:refuge_next/src/lan/lan_link.dart';
import 'package:refuge_next/src/lan/lan_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Discovery extends LanLink {
  _Discovery() : super(desktop: false);
  int starts = 0;
  String? selected;

  @override
  void connectDevice(String ip) => selected = ip;

  @override
  Future<void> start() async {
    starts++;
    active = true;
    status = '正在搜索电脑';
    notifyListeners();
  }

  @override
  List<String> get devices => ['192.168.1.2'];
  @override
  List<String> routes(String ip) => [ip];

  void pair() {
    code = '123456';
    peer = devices.single;
    notifyListeners();
  }

  void waitForGame() {
    code = '';
    connected = true;
    notifyListeners();
  }
}

class _WaitingGame extends GameConnectionService {
  @override
  GamePhase get phase => GamePhase.needSecret;
}

Widget _app(Widget home) => ListenableBuilder(
    listenable: ThemeManager(),
    builder: (context, _) =>
        MaterialApp(theme: ThemeManager.getTheme(context), home: home));

Color _iconColor(WidgetTester tester, IconData icon) {
  final finder = find.byIcon(icon);
  return tester.widget<Icon>(finder).color ??
      IconTheme.of(tester.element(finder)).color!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues(
        {'theme': 'green', 'themeMode': 'system'});
    await ThemeManager().init();
  });

  testWidgets('手机发现列表跟随系统和主题色，保留配对会话', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final phone = _Discovery();
    await tester.pumpWidget(_app(LanPage(createPhoneLink: () => phone)));
    await tester.pumpAndSettle();

    ThemeData theme() => Theme.of(tester.element(find.byType(LanPage)));
    Color card() => tester
        .widget<SettingsGroup>(find.byType(SettingsGroup).first)
        .backgroundColor!;
    Color icon() => _iconColor(tester, Icons.desktop_windows_rounded);
    final lightCard = card();
    expect(_iconColor(tester, Icons.smartphone_rounded),
        theme().colorScheme.primary);
    expect(_iconColor(tester, Icons.navigate_next),
        isNot(theme().colorScheme.primary));
    expect(icon(), theme().colorScheme.primary);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(theme().brightness, Brightness.dark);
    expect(card(), isNot(lightCard));
    expect(card().computeLuminance(),
        greaterThan(theme().scaffoldBackgroundColor.computeLuminance()));
    expect(card().computeLuminance(), lessThan(.15));
    expect(find.byType(TextField), findsNothing);
    final ip =
        tester.widget<Text>(find.text(phone.devices.single)).style!.color!;
    expect(Color.alphaBlend(ip, card()).computeLuminance(), greaterThan(.35));
    final green = icon();
    await ThemeManager.setTheme(null, 'red');
    await tester.pumpAndSettle();
    expect(icon(), isNot(green));
    expect(icon(), theme().colorScheme.primary);
    phone.pair();
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text(phone.code)).style!.color,
        theme().colorScheme.primary);
    await ThemeManager.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(theme().brightness, Brightness.light);
    expect(tester.widget<Text>(find.text(phone.code)).style!.color,
        theme().colorScheme.primary);
    phone.waitForGame();
    await tester.pumpAndSettle();
    expect(find.text('同步仪表'), findsOneWidget);
    expect(icon(), theme().colorScheme.primary);
    expect(_iconColor(tester, Icons.link_off_rounded),
        theme().colorScheme.primary);
    expect(phone.starts, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  }, skip: Platform.isWindows);

  testWidgets('窄屏下只能选择附近电脑或扫码，无地址输入框', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final phone = _Discovery();
    await tester.pumpWidget(_app(LanPage(createPhoneLink: () => phone)));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsGroup), findsNWidgets(2));
    expect(find.text('手动连接'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('扫描电脑二维码'),
        Platform.isAndroid ? findsOneWidget : findsNothing);
    expect(find.textContaining('退出连接页'), findsNothing);
    await tester.tap(find.text('避难所 · Windows'));
    expect(phone.selected, phone.devices.single);
    phone.pair();
    await tester.pumpAndSettle();
    expect(find.text('核对配对码'), findsOneWidget);
    expect(find.textContaining('控制游戏'), findsOneWidget);
    expect(find.text('确认配对'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }, skip: Platform.isWindows);

  testWidgets('Windows 等待自动读取口令时跟随主题，不显示输入框', (tester) async {
    final game = _WaitingGame();
    addTearDown(game.dispose);
    await ThemeManager.setThemeMode(ThemeMode.dark);
    await tester.pumpWidget(_app(const Scaffold(body: GameConnectionCard())));
    final theme = Theme.of(tester.element(find.byType(GameConnectionCard)));
    expect(_iconColor(tester, Icons.sports_esports_outlined),
        theme.colorScheme.primary);
    expect(
        tester
            .widget<SwitchListTile>(find.byType(SwitchListTile))
            .activeThumbColor,
        theme.colorScheme.primary);
    expect(
        tester
            .widget<SettingsGroup>(find.byType(SettingsGroup))
            .backgroundColor!
            .computeLuminance(),
        greaterThan(theme.scaffoldBackgroundColor.computeLuminance()));
    await tester.pumpWidget(_app(GamePage(service: game)));
    await tester.pumpAndSettle();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await ThemeManager.setThemeMode(mode);
      await tester.pumpAndSettle();
      final colors =
          Theme.of(tester.element(find.byType(GamePage))).colorScheme;
      expect(_iconColor(tester, Icons.monitor_heart_outlined), colors.primary);
      expect(_iconColor(tester, Icons.pause_rounded), colors.primary);
      expect(find.text('等待遥测口令'), findsOneWidget);
      expect(find.text('手动连接'), findsNothing);
      expect(find.byType(TextField), findsNothing);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
