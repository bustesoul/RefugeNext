import 'dart:io' show Platform;
import '../../lan/game_page.dart';
import '../../lan/flight_page.dart';
import '../../lan/lan_page.dart';
import 'package:flutter/material.dart';
import 'package:refuge_next/src/widgets/user_info/user_login_page.dart';

class EmptyPage extends StatelessWidget {
  const EmptyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(20), // 调整这个值来改变圆角大小
              child: const Image(
                image: AssetImage('assets/images/cirno_avatar.jpeg'),
                width: 100,
                height: 100,
              )),
          const SizedBox(height: 30),
          ElevatedButton(
              onPressed: () {
                openLoginPage(context);
              },
              child: const Text('点此登录')),
          if (showGameConnection) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => openLanPage(context),
              icon: const Icon(Icons.sports_esports_outlined),
              label: const Text('游戏连接'),
            ),
          ],
          if (lanTest && Platform.isWindows) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => openGamePage(context),
              icon: const Icon(Icons.link),
              label: const GameConnectionLabel(),
            ),
          ],
          if (lanTest) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => openFlightPage(context),
              icon: const Icon(Icons.monitor_heart_outlined),
              label: const Text('飞行仪表'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => openLanPage(context),
              icon: const Icon(Icons.devices_rounded),
              label: Text(Platform.isAndroid?'连接电脑':'局域网互联'),
            ),
          ],
        ],
      ),
    );
  }
}
