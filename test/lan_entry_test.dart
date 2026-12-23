import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/config.dart';
import 'package:refuge_next/src/lan/lan_page.dart' show GameConnectionCard;
import 'package:refuge_next/src/widgets/empty_page/empty_page.dart';
import 'package:refuge_next/src/widgets/utility/utility_page.dart';

void main() {
  const enabled = bool.fromEnvironment('REFUGE_LAN_TEST');
  test('candidate keeps main application identity', () {
    expect(desktopDataFolder, enabled ? 'refuge_next_lan' : 'refuge_next');
    expect(appTitle, enabled ? '避难所 · 局域网测试' : '星河避难所');
  });
  if (gameCandidate) {
    testWidgets(
        'Windows connection card starts off and explains automatic monitoring',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(body: GameConnectionCard())));
      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isFalse);
      expect(find.text('随游戏启动'), findsOneWidget);
      expect(find.text('打开仪表'), findsNothing);
    });
  }
  if (enabled) {
    testWidgets('flight preview opens offline from either entry point',
        (tester) async {
      final feature = FeatureSelectionPage()
          .features
          .singleWhere((item) => item.title == '飞行仪表');
      for (final entry in [const EmptyPage(), FeatureTile(feature: feature)]) {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: entry)));
        await tester.tap(find.text('飞行仪表'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('模拟中'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('飞行仪表'), findsOneWidget);
      }
    });
  }
  testWidgets('both LAN entry points follow the build flag ($enabled)',
      (tester) async {
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: EmptyPage())));
    expect(find.text('点此登录'), findsOneWidget);
    expect(find.text('局域网互联'), enabled ? findsOneWidget : findsNothing);
    expect(find.text('飞行仪表'), enabled ? findsOneWidget : findsNothing);

    final features = FeatureSelectionPage().features;
    final visible = !enabled &&
        const bool.fromEnvironment('REFUGE_GAME_DASHBOARD') &&
        (Platform.isWindows || Platform.isAndroid || Platform.isIOS);
    expect(find.text('游戏连接'), visible ? findsOneWidget : findsNothing);
    expect(features.where((item) => item.title == '游戏连接'),
        hasLength(visible ? 1 : 0));
    final gameEnabled = enabled && Platform.isWindows;
    expect(features.where((item) => item.title == '连接游戏'),
        hasLength(gameEnabled ? 1 : 0));
    expect(find.textContaining('连接游戏'),
        gameEnabled ? findsOneWidget : findsNothing);
    expect(features.where((item) => item.title == '局域网互联'),
        hasLength(enabled ? 1 : 0));
    expect(features.where((item) => item.title == '飞行仪表'),
        hasLength(enabled ? 1 : 0));
  });
}
