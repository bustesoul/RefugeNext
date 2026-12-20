import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/lan_metrics.dart';
import 'package:refuge_next/src/lan/personal_telemetry.dart';
import 'package:refuge_next/src/lan/remote_controls.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';
import 'package:refuge_next/src/lan/system_controls.dart';
import 'package:refuge_next/src/lan/system_telemetry.dart';
import 'package:refuge_next/src/lan/tactical_telemetry.dart';

void main() {
  const ok = TriggerGameActionStatus.TRIGGER_GAME_ACTION_STATUS_OK;
  late SystemControls game;
  late RemoteControls phone;
  late List<String> calls;
  late List<Packet> requests;
  final base = SystemTelemetry.preview(landing: false, quantum: false);
  void update(
      {Activity role = Activity.pilot,
      bool engines = true,
      bool weapons = false}) {
    game.observe(
        applySimulationControls(base, {SystemControl.engines: engines}),
        player: 'pilot',
        ship: 'ship',
        seat: 'seat',
        activity: role,
        weapons: {for (final w in WeaponSetting.values) w: weapons});
    phone.refresh(game.epoch, capabilities(game));
  }

  setUp(() {
    calls = [];
    requests = [];
    game = SystemControls()
      ..connect({
        for (final a in QuickAction.values) a.command,
        for (final a in WeaponSetting.values) a.command,
        for (final a in SystemControl.values) a.command,
      }, (action) async {
        calls.add(action);
        return ok;
      });
    phone = RemoteControls(requests.add);
    update();
  });
  tearDown(() {
    phone.dispose();
    game.dispose();
  });

  test('all quick actions go through the game controller once', () async {
    for (final a in QuickAction.values) {
      expect(phone.canRun(a), true);
      final reply = phone.run(a);
      final p = requests.last;
      expect(p.values, isNot(contains(a.command)));
      phone.result({...p, 'error': await executeRemote(game, p)});
      expect(await reply, contains('游戏已接收'));
    }
    expect(calls, QuickAction.values.map((a) => a.command));
  });

  test('reject raw SDK calls, stale toggles and power changed since preview',
      () async {
    for (final p in [
      {'action': 'v_lights', 'epoch': game.epoch},
      {'action': 'quick.power', 'epoch': game.epoch, 'current': false},
      {'action': 'system.engines', 'epoch': game.epoch, 'current': false},
      {'action': 'quick.ping', 'epoch': game.epoch - 1},
    ]) {
      expect(await executeRemote(game, p), isNotNull);
    }
    final reply = phone.run(QuickAction.power);
    update(engines: false);
    final p = requests.single;
    phone.result({...p, 'error': await executeRemote(game, p)});
    expect(await reply, isNotNull);
    expect(calls, isEmpty);
  });

  test('gunner may change seven weapon settings with telemetry confirmation',
      () async {
    update(role: Activity.gunner);
    expect(phone.canRun(QuickAction.power), false);
    expect(phone.available(SystemControl.engines, true), false);
    for (final a in WeaponSetting.values) {
      update(role: Activity.gunner);
      final reply = phone.toggleWeapon(a, false);
      final p = requests.last;
      final result = executeRemote(game, p);
      await Future<void>.delayed(Duration.zero);
      expect(phone.busy(a), true);
      update(role: Activity.gunner, weapons: true);
      phone.result({...p, 'error': await result});
      expect(await reply, isNull);
      expect(phone.busy(a), false);
    }
    expect(calls, WeaponSetting.values.map((a) => a.command));
  });

  test('cancel drops pending results, never retries on restore', () async {
    final first = phone.run(QuickAction.ping);
    final p = requests.single;
    phone.cancel();
    expect(await first, isNotNull);
    update();
    final second = phone.run(QuickAction.ping);
    phone.result({...p, 'error': 'old'});
    expect(phone.busy(QuickAction.ping), true);
    phone.result({...requests.last, 'error': 'latest'});
    expect(await second, 'latest');
    expect(requests, hasLength(2));
  });
}
