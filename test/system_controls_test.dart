import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:refuge_next/src/lan/tactical_telemetry.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/flight_telemetry.dart';
import 'package:refuge_next/src/lan/game_telemetry.dart';
import 'package:refuge_next/src/lan/personal_telemetry.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';
import 'package:refuge_next/src/lan/system_controls.dart';

typedef C = SystemControl;
typedef Status = TriggerGameActionStatus;
const ok = Status.TRIGGER_GAME_ACTION_STATUS_OK;

void main() {
  late SystemControls controls;
  final base = SystemTelemetry.preview(landing: false, quantum: false);
  setUp(() => controls = SystemControls());
  tearDown(() => controls.dispose());

  void frame(SystemTelemetry data,
          {String seat = 'A', Activity activity = Activity.pilot}) =>
      controls.observe(data,
          player: 'A', ship: 'Corsair', seat: seat, activity: activity);

  test('StarDeck action list, both directions and independent readbacks', () {
    const toggles = {
      C.engines: 'v_power_toggle_thrusters',
      C.weapons: 'v_power_toggle_weapons',
      C.shields: 'v_power_toggle_shields',
      C.doors: 'v_toggle_all_doors',
      C.locks: 'v_toggle_all_doorlocks',
      C.lights: 'v_lights',
      C.gear: 'v_toggle_landing_system',
      C.vtol: 'v_vtol_toggle',
      C.coupled: 'v_ifcs_vector_decoupling_toggle',
      C.cruise: 'v_ifcs_throttle_swap_mode',
      C.gSafe: 'v_ifcs_toggle_gforce_safety',
      C.speed: 'v_ifcs_speed_limiter_toggle',
      C.gravity: 'v_ifcs_gravity_compensation_toggle',
      C.wind: 'v_ifcs_wind_compensation_toggle',
      C.nightVision: 'v_light_amplification_toggle',
    };
    expect([...toggles.keys, C.transformation], unorderedEquals(C.values));
    expect(C.byPower.length, 3);
    expect(
        C.byAssist.keys,
        unorderedEquals([
          Assist.coupled,
          Assist.cruise,
          Assist.speed,
          Assist.gravity,
          Assist.gSafe,
          Assist.wind,
          Assist.nightVision
        ]));
    const other = {
      'v_power_toggle',
      'v_ifcs_vector_decoupling_on',
      'v_ifcs_vector_decoupling_off',
      'v_lights_on',
      'v_transform_cycle'
    };
    for (final c in C.values) {
      for (final desired in [true, false]) {
        final id = toggles[c] ??
            (desired ? 'v_transform_deploy' : 'v_transform_retract');
        expect(c.action(desired, {...other, id}), id);
        expect(c.action(desired, other), isNull);
        final changed = applySimulationControls(base, {c: desired});
        expect(c.value(changed), desired, reason: c.name);
        for (final other in C.values.where((other) => other != c)) {
          expect(other.value(changed), other.value(base));
        }
      }
    }
  });

  testWidgets('unconfirmed assists stay read-only even when advertised',
      (tester) async {
    const readOnly = {
      Assist.aim: 'v_ifcs_toggle_esp',
      Assist.proximity: 'v_ifcs_proximity_assist_toggle',
      Assist.stability: 'v_ifcs_stability_toggle',
      Assist.core: 'v_ifcs_core_toggle',
      Assist.attitude: 'v_ifcs_command_toggle',
    };
    final calls = <String>[];
    controls.connect({...readOnly.values, 'v_ifcs_throttle_swap_mode'},
        (id) async {
      calls.add(id);
      return ok;
    });
    Availability on() => Availability(enabled: true, active: true);
    final settings = VehicleFlightSettings(
      ifcsEsp: on(),
      ifcsProximityAssist: Availability(),
      ifcsStability: on(),
      ifcsCore: on(),
      ifcsCommandBehaviour: on(),
      ifcsCruiseMode: Availability(),
    );
    final live = GameFlight.decode(TelemetryStreamResponse(
        vehicle: VehicleFrame(
            state: VehicleState(
                name: '350r', flight: VehicleFlight(settings: settings)))))!;
    frame(live.frame.systems!);
    await tester.pumpWidget(MaterialApp(
        home: FlightPage(
            controls: controls, live: live, history: FlightHistory())));
    for (final assist in readOnly.keys) {
      final label = find.text(assist.label);
      await tester.ensureVisible(label);
      await tester.pump();
      expect(find.ancestor(of: label, matching: find.byType(InkWell)),
          findsNothing);
      final row = find.ancestor(of: label, matching: find.byType(Row)).first;
      expect(
          find.descendant(
              of: row,
              matching: find.text(assist == Assist.proximity ? '关闭' : '开启')),
          findsOneWidget);
      await tester.tap(label, warnIfMissed: false);
    }
    expect(calls, isEmpty);
    expect(controls.available(C.cruise, false), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('confirm the pilot setting even when active never changes',
      (tester) async {
    final calls = <String>[];
    controls.connect({'v_ifcs_speed_limiter_toggle'}, (id) async {
      calls.add(id);
      return ok;
    });
    void report(bool enabled, bool active) {
      final settings = VehicleFlightSettings(
          ifcsSpeedLimiter: Availability(enabled: enabled, active: active));
      final vehicle = VehicleState(flight: VehicleFlight(settings: settings));
      frame(SystemTelemetry.decode(
          VehicleState.fromBuffer(vehicle.writeToBuffer()))!);
    }

    const c = C.speed;
    report(false, false);
    expect(controls.available(c, false), isTrue);
    final first = controls.request(c, false);
    await tester.pump();
    report(false, true);
    expect(controls.busy(c), isTrue);
    report(true, false);
    expect(await first, isNull);
    expect(controls.available(c, true), isTrue);
    expect(controls.available(c, false), isFalse);
    final second = controls.request(c, true);
    await tester.pump();
    report(false, false);
    expect(await second, isNull);
    expect(calls, List.filled(2, 'v_ifcs_speed_limiter_toggle'));
  });

  testWidgets('a disabled setting can be enabled while still inactive',
      (tester) async {
    final calls = <String>[];
    controls.connect(
        {'v_ifcs_vector_decoupling_toggle', 'v_ifcs_vector_decoupling_on'},
        (id) async {
      calls.add(id);
      return ok;
    });
    final history = FlightHistory();
    Future<void> render(bool enabled, bool active) async {
      final settings = VehicleFlightSettings(
          ifcsCoupled: Availability(enabled: enabled, active: active));
      final live = GameFlight.decode(TelemetryStreamResponse(
          vehicle: VehicleFrame(
              state: VehicleState(
                  name: '350r', flight: VehicleFlight(settings: settings)))))!;
      frame(live.frame.systems!);
      await tester.pumpWidget(MaterialApp(
          home: FlightPage(controls: controls, live: live, history: history)));
    }

    await render(false, false);
    final coupled = find.byKey(const ValueKey(C.coupled));
    await tester.ensureVisible(coupled);
    await tester.pump();
    await tester.tap(coupled);
    await tester.pump();
    expect(controls.busy(C.coupled), isTrue);
    await render(true, false);
    expect(controls.busy(C.coupled), isFalse);
    expect(find.byTooltip('待生效'), findsOneWidget);
    await render(true, true);
    expect(find.byTooltip('待生效'), findsNothing);
    await tester.tap(coupled);
    await tester.pump();
    await render(false, true);
    expect(find.byTooltip('仍在生效'), findsOneWidget);
    expect(calls, List.filled(2, 'v_ifcs_vector_decoupling_toggle'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an unchanged switch times out without trying a second action',
      (tester) async {
    final calls = <String>[];
    controls.connect({
      'v_ifcs_gravity_compensation_off',
      'v_ifcs_gravity_compensation_toggle'
    }, (id) async {
      calls.add(id);
      return ok;
    });
    frame(base);
    final result = controls.request(C.gravity, true);
    await tester.pump();
    frame(base);
    await tester.pump(const Duration(seconds: 5));
    expect(await result, '游戏状态未更新');
    expect(calls, ['v_ifcs_gravity_compensation_toggle']);
  });

  test(
      'requires RPC success and matching telemetry in either order, no duplicate taps',
      () async {
    final calls = <String>[];
    final reply = Completer<Status>();
    controls.connect({'v_lights', 'v_lights_on', 'v_ifcs_toggle_gforce_safety'},
        (id) {
      calls.add(id);
      return id == 'v_lights' ? reply.future : Future.value(ok);
    });
    frame(base);
    final lamp = controls.request(C.lights, false);
    await controls.request(C.lights, false);
    final gSafe = controls.request(C.gSafe, true);
    await Future<void>.delayed(Duration.zero);
    expect(calls, ['v_lights', 'v_ifcs_toggle_gforce_safety']);
    expect(controls.busy(C.gSafe), isTrue);
    frame(applySimulationControls(base, {C.gSafe: false, C.lights: true}));
    expect(await gSafe, isNull);
    expect(controls.busy(C.lights), isTrue);
    reply.complete(ok);
    expect(await lamp, isNull);
    expect(controls.busy(C.lights), isFalse);
    expect(await controls.request(C.lights, false), isNotNull);
    expect(calls.length, 2);
  });

  testWidgets(
      'timeout, changing seats and reconnecting discard pending or late responses',
      (tester) async {
    final old = Completer<Status>();
    int calls = 0;
    controls.connect({'v_lights'}, (id) {
      calls++;
      return old.future;
    });
    frame(base);
    final first = controls.request(C.lights, false);
    await tester.pump(const Duration(seconds: 5));
    expect(await first, '游戏状态未更新');
    expect(calls, 1);
    final second = controls.request(C.lights, false);
    frame(base, seat: 'B', activity: Activity.gunner);
    await second;
    expect(controls.available(C.lights, false), isFalse);
    controls.disconnect();
    frame(base);
    expect(controls.available(C.lights, false), isFalse);
    controls.connect({'v_lights'}, (id) async => ok);
    frame(base);
    final third = controls.request(C.lights, false);
    old.complete(Status.TRIGGER_GAME_ACTION_STATUS_FILTERED);
    await tester.pump();
    expect(controls.busy(C.lights), isTrue);
    await tester.pump(const Duration(seconds: 5));
    expect(await third, '游戏状态未更新');
    expect(calls, 2);
  });

  test(
      'missing and moving systems cannot issue commands, rpc failures stay local',
      () async {
    final state = VehicleState(
        flight: VehicleFlight(
            state: VehicleFlightState(gear: 2),
            settings:
                VehicleFlightSettings(ifcsCore: Availability(enabled: false))));
    controls.connect({for (final c in C.values) c.command},
        (id) async => throw GrpcError.permissionDenied('private'));
    frame(SystemTelemetry.decode(state)!);
    for (final c in [C.gear, C.gSafe, C.locks, C.shields]) {
      expect(controls.available(c, false), isFalse);
    }
    frame(base);
    expect(await controls.request(C.lights, false), '游戏未授权控制，请检查游戏设置');
    expect(controls.available(C.lights, false), isFalse);
  });

  testWidgets(
      'one click dispatch, in-flight disabled, rejection and stale are visible',
      (tester) async {
    final received = <String>[];
    final reply = Completer<Status>();
    controls.connect({'v_lights', 'v_power_toggle'}, (id) {
      received.add(id);
      return reply.future;
    });
    final live = GameFlight.decode(TelemetryStreamResponse(
        vehicle: VehicleFrame(
            state: VehicleState(
                name: 'A', power: VehiclePowerState(powerplants: true)))))!;
    frame(live.frame.systems!);
    Future<void> render(bool stale) => tester.pumpWidget(MaterialApp(
        home: FlightPage(
            controls: controls,
            live: live,
            history: FlightHistory(),
            stale: stale)));
    await render(false);
    await tester.tap(find.text('发电机'));
    expect(received, isEmpty);
    await tester.tap(find.text('外灯'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('外灯'));
    expect(received, ['v_lights']);
    reply.complete(Status.TRIGGER_GAME_ACTION_STATUS_FILTERED);
    await tester.pumpAndSettle();
    expect(find.text('游戏暂时禁止此操作'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await render(true);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('外灯'));
    expect(received, hasLength(1));
  });

  testWidgets('flight status sends one toggle and follows game confirmation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    const actions = {
      '耦合': C.coupled,
      '巡航': C.cruise,
      '起落架': C.gear,
      'VTOL': C.vtol,
    };
    controls.connect({for (final c in actions.values) c.command}, (id) async {
      calls.add(id);
      return ok;
    });
    final sim = FlightSimulation();
    Future<void> render({bool stale = false}) async {
      frame(sim.current.systems!);
      await tester.pumpWidget(MaterialApp(
          home: FlightPage(
              live: GameFlight('Corsair', 'SCM', sim.current),
              history: sim.history,
              controls: controls,
              stale: stale)));
    }

    await render();
    for (final entry in actions.entries) {
      final label = find.text(entry.key);
      final control = entry.value;
      final before = control.value(sim.current.systems!)!;
      await tester.tap(label);
      await tester.pump();
      expect(controls.busy(control), isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(label);
      sim.setControl(control, !before);
      await render();
      expect(controls.busy(control), isFalse);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    }
    expect(find.byTooltip('起落架 · 已展开'), findsOneWidget);
    await render(stale: true);
    await tester.tap(find.text('起落架'));
    expect(calls, actions.values.map((c) => c.command));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'preview toggles locally and keeps its state through tab switches',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FlightPage()));
    await tester.tap(find.text('系统'));
    await tester.pump();
    await tester.tap(find.text('引擎'));
    await tester.pump();
    expect(find.text('8 / 9 已供电'), findsOneWidget);
    await tester.tap(find.text('全船舱门'));
    await tester.pump();
    expect(find.text('已打开'), findsOneWidget);
    await tester.ensureVisible(find.text('耦合'));
    await tester.pump();
    await tester.tap(find.text('耦合'));
    await tester.pump();
    await tester.tap(find.text('飞行'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byTooltip('耦合 · 已关闭'), findsOneWidget);
    await tester.tap(find.text('起落架'));
    await tester.pump();
    expect(find.byTooltip('起落架 · 已展开'), findsOneWidget);
    await tester.tap(find.text('起落架'));
    await tester.pump();
    expect(find.byTooltip('起落架 · 已收起'), findsOneWidget);
    await tester.tap(find.text('系统'));
    await tester.pump();
    expect(find.text('8 / 9 已供电'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test(
      'one shot actions require pilot, send once and only acknowledge acceptance',
      () async {
    final calls = <String>[];
    controls
        .connect({'v_power_toggle', 'v_invoke_ping', 'v_ifcs_reset_gmeter_max'},
            (id) async {
      calls.add(id);
      return ok;
    });
    frame(base, activity: Activity.gunner);
    expect(controls.canRun(QuickAction.power), false);
    frame(base);
    expect(controls.canRun(QuickAction.nav), false);
    for (final action in [
      QuickAction.power,
      QuickAction.ping,
      QuickAction.reset
    ]) {
      final reply = controls.run(action);
      expect(controls.busy(action), true);
      await controls.run(action);
      expect(await reply, isNull);
      expect(controls.busy(action), false);
    }
    expect(
        calls, ['v_power_toggle', 'v_invoke_ping', 'v_ifcs_reset_gmeter_max']);
    controls.suspend();
    expect(controls.canRun(QuickAction.power), false);
  });

  test(
      'gunner settings require the advertised action, matching readback and seat',
      () async {
    final calls = <String>[];
    controls.connect({'v_weapon_staggered_fire_toggle'}, (id) async {
      calls.add(id);
      return ok;
    });
    const setting = WeaponSetting.staggered;
    void gunner(bool enabled, {String seat = 'turret'}) =>
        controls.observe(null,
            player: 'A',
            ship: 'A',
            seat: seat,
            activity: Activity.gunner,
            weapons: {setting: enabled, WeaponSetting.locked: false});
    gunner(false);
    expect(controls.canToggle(WeaponSetting.locked, false), false);
    expect(controls.canToggle(setting, true), false);
    final result = controls.toggleWeapon(setting, false);
    await Future<void>.delayed(Duration.zero);
    gunner(false);
    expect(controls.busy(setting), true);
    gunner(true);
    expect(await result, isNull);
    expect(controls.busy(setting), false);
    final second = controls.toggleWeapon(setting, true);
    gunner(true, seat: 'other');
    expect(await second, isNull);
    expect(controls.busy(setting), false);
    expect(calls,
        ['v_weapon_staggered_fire_toggle', 'v_weapon_staggered_fire_toggle']);
  });

  testWidgets('power shortcut keeps a plain label across power states',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    controls.connect({'v_power_toggle'}, (id) async {
      calls.add(id);
      return ok;
    });
    final state = VehicleState(name: 'A');
    final button = find.byKey(const ValueKey(QuickAction.power));
    Future<void> render() async {
      final live = GameFlight.decode(
          TelemetryStreamResponse(vehicle: VehicleFrame(state: state)))!;
      frame(live.frame.systems!);
      await tester.pumpWidget(MaterialApp(
          home: FlightPage(
              controls: controls, live: live, history: FlightHistory())));
      await tester.pumpAndSettle();
    }

    void expectPlainLabel() {
      final contents = find.descendant(of: button, matching: find.byType(Text));
      expect(
          tester.widgetList<Text>(contents).map((text) => text.data), ['电源']);
      final semantics =
          find.descendant(of: button, matching: find.byType(Semantics));
      expect(
          tester
              .widgetList<Semantics>(semantics)
              .map((s) => s.properties.toggled)
              .whereType<bool>(),
          isEmpty);
    }

    await render();
    expectPlainLabel();
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(controls.canRun(QuickAction.power), isFalse);
    state.power = VehiclePowerState(
        powerplants: true,
        engines: true,
        weapons: true,
        coolers: true,
        lifeSupport: true,
        gravityGenerators: true,
        sensors: true,
        shieldGenerators: true,
        shieldEmitters: true);
    await render();
    expectPlainLabel();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(calls, ['v_power_toggle']);
    expectPlainLabel();
    state.power.weapons = false;
    await render();
    expectPlainLabel();
    expect(find.text('8 / 9 已供电'), findsOneWidget);
    state.power.weapons = true;
    await render();
    expectPlainLabel();
    expect(calls, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('quick command editing persists choices without executing them',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 760);
    addTearDown(tester.view.reset);
    final calls = <String>[];
    controls.connect({'v_power_toggle', 'v_invoke_ping'}, (id) async {
      calls.add(id);
      return ok;
    });
    final live = GameFlight.decode(TelemetryStreamResponse(
        vehicle: VehicleFrame(
            state: VehicleState(name: 'A', power: VehiclePowerState()))))!;
    frame(live.frame.systems!);
    Future<void> open() async {
      await tester.pumpWidget(MaterialApp(
          home: FlightPage(
              controls: controls, live: live, history: FlightHistory())));
      await tester.pumpAndSettle();
    }

    await open();
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(find.textContaining('按选择顺序排列'), findsNothing);
    await tester.tap(find.widgetWithText(CheckboxListTile, '电源'));
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await open();
    expect(find.text('电源'), findsNothing);
    expect(calls, isEmpty);
    await tester.tap(find.text('扫描 Ping'));
    await tester.pumpAndSettle();
    expect(calls, ['v_invoke_ping']);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'flight and tactical actions send only their own tap on a small screen',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    final calls = <String>[];
    controls.connect({
      'v_power_toggle',
      'v_ifcs_reset_gmeter_max',
      'v_weapon_staggered_fire_toggle'
    }, (id) async {
      calls.add(id);
      return ok;
    });
    final live = GameFlight.decode(TelemetryStreamResponse(
        weapons: WeaponsFrame(settings: WeaponsSettings()),
        turret: TurretFrame(lightAmplification: true),
        vehicle: VehicleFrame(
            state: VehicleState(
                name: 'A',
                masterMode: VehicleMasterModeState(mode: 2),
                flight: VehicleFlight(
                    instruments: VehicleFlightInstruments(
                        speed: 30, gMeter: Gauge(max: 9)))))))!;
    controls.observe(live.frame.systems,
        player: 'A',
        ship: 'A',
        seat: 'pilot',
        activity: Activity.pilot,
        weapons: live.frame.tactical.settings);
    await tester.pumpWidget(MaterialApp(
        home: FlightPage(
            controls: controls, live: live, history: FlightHistory())));
    expect(find.text('SCM 切换中'), findsOneWidget);
    await tester.ensureVisible(find.text('峰值过载'));
    await tester.pump();
    await tester.tap(find.text('峰值过载'));
    await tester.pumpAndSettle();
    expect(calls, ['v_ifcs_reset_gmeter_max']);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('战术'));
    await tester.pump();
    expect(find.textContaining('炮塔夜视'), findsOneWidget);
    await tester.ensureVisible(find.text('交替射击'));
    await tester.pump();
    await tester.tap(find.text('交替射击'));
    await tester.pump();
    expect(
        calls, ['v_ifcs_reset_gmeter_max', 'v_weapon_staggered_fire_toggle']);
    expect(controls.busy(WeaponSetting.staggered), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    controls.suspend();
  });
}
