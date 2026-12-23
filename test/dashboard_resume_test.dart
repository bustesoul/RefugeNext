import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refuge_next/src/lan/dashboard_view.dart';
import 'package:refuge_next/src/lan/flight_page.dart';
import 'package:refuge_next/src/lan/lan_link.dart';
import 'package:refuge_next/src/lan/lan_metrics.dart';
import 'package:refuge_next/src/lan/lan_page.dart';
import 'package:refuge_next/src/lan/sc/telemetry.pb.dart';
import 'package:refuge_next/src/lan/system_controls.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Phone extends LanLink {
  _Phone() : super(desktop: false);
  final sent = <Packet>[];
  bool closed = false;

  @override
  Future<void> start() async {
    active = true;
    notifyListeners();
  }

  void online() {
    connected = true;
    notifyListeners();
  }

  void sample(double speed, {String phase = 'live'}) {
    onData!({
      'kind': 'frame',
      'id': 1,
      'session': 1,
      'phase': phase,
      'rates': [null, null, null],
      'epoch': 1,
      'controls': {'quick.ping': null},
      'vehicle': TelemetryStreamResponse(
              vehicle: VehicleFrame(
                  state: VehicleState(
                      name: 'Corsair',
                      power: VehiclePowerState(),
                      flight: VehicleFlight(
                          instruments:
                              VehicleFlightInstruments(speed: speed)))))
          .writeToJsonMap(),
    });
  }

  @override
  void sendData(Packet data) => sent.add(data);

  @override
  void dispose() {
    closed = true;
    super.dispose();
  }
}

void main() {
  final phones = <_Phone>[];
  Future<void> open(WidgetTester tester, {bool waiting = false}) async {
    phones.clear();
    SharedPreferences.setMockInitialValues({});
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: Text('主界面'))));
    Navigator.of(tester.element(find.text('主界面'))).push(MaterialPageRoute<void>(
        builder: (_) => LanPage(createPhoneLink: () {
              final phone = _Phone();
              phones.add(phone);
              return phone;
            })));
    await tester.pump();
    phones.single.online();
    if (!waiting) phones.single.sample(123);
    await tester.pumpAndSettle();
    if (waiting) return;
    expect(find.text('实时'), findsOneWidget);
  }

  Future<void> expectHome(WidgetTester tester) async {
    await tester.pumpAndSettle();
    expect(find.text('主界面'), findsOneWidget);
    expect(find.byType(LanPage), findsNothing);
    expect(phones.last.closed, isTrue);
  }

  testWidgets('dashboard back button returns straight to the main screen',
      (tester) async {
    await open(tester);
    await tester.tap(find.byType(BackButton));
    await expectHome(tester);
  }, skip: Platform.isWindows);

  testWidgets('system back leaves the waiting screen in one step',
      (tester) async {
    await open(tester, waiting: true);
    expect(find.text('电脑已连接'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await expectHome(tester);
  }, skip: Platform.isWindows);

  testWidgets(
      'phone shows telemetry settings until the PC connects to the game',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await open(tester, waiting: true);
    expect(find.text('开启游戏遥测'), findsNothing);
    phones.single.onData!({
      'kind': 'frame',
      'id': 0,
      'session': 1,
      'phase': 'waitingService',
    });
    await tester.pumpAndSettle();
    expect(find.text('等待游戏遥测'), findsOneWidget);
    expect(find.text('开启游戏遥测'), findsOneWidget);
    expect(find.text('GameTelemetryEnabled'), findsOneWidget);
    expect(find.text('GameTelemetryTriggerActions'), findsOneWidget);
    expect(find.text('GameTelemetryDebugInfo'), findsOneWidget);
    expect(find.text('是'), findsNWidgets(3));
    expect(tester.takeException(), isNull);
    phones.single.sample(123);
    await tester.pumpAndSettle();
    expect(find.text('开启游戏遥测'), findsNothing);
    expect(find.byType(FlightPage), findsOneWidget);
    await tester.binding.handlePopRoute();
    await expectHome(tester);
  }, skip: Platform.isWindows);

  testWidgets('phone shows telemetry help for stale game data only',
      (tester) async {
    await open(tester);
    expect(find.text('实时'), findsOneWidget);
    expect(find.textContaining('口令框上方'), findsNothing);
    phones.single.sample(123, phase: 'stale');
    await tester.pump();
    expect(find.text('数据已过期'), findsOneWidget);
    expect(find.textContaining('口令框上方'), findsOneWidget);
    phones.single.sample(125);
    await tester.pump();
    expect(find.textContaining('口令框上方'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  }, skip: Platform.isWindows);

  testWidgets('overview status opens management and back returns home',
      (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const ValueKey(DashboardTab.overview)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('实时'));
    await tester.pumpAndSettle();
    expect(find.text('打开同步仪表'), findsOneWidget);
    expect(phones.single.closed, isFalse);
    await tester.tap(find.byType(BackButton));
    await expectHome(tester);
  }, skip: Platform.isWindows);

  Future<void> resume(WidgetTester tester) async {
    final last = phones.last;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(last.closed, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('重连中'), findsOneWidget);
    expect(find.text('同步仪表'), findsNothing);
    expect(find.byType(FlightPage), findsOneWidget);
  }

  testWidgets('phone ignores old view messages and keeps navigation local',
      (tester) async {
    await open(tester);
    final phone = phones.single;
    phone.sent.clear();
    await tester.tap(find.byKey(const ValueKey(DashboardTab.systems)));
    await tester.pumpAndSettle();
    final view = tester.widget<FlightPage>(find.byType(FlightPage)).view!;
    view.update(range: 300, performanceRange: 30);
    phone.onData!({
      'kind': 'view',
      'enabled': true,
      'state': {
        'tab': 'flight',
        'range': 60,
        'performance': 60,
        'chart': 'ping'
      }
    });
    await tester.pumpAndSettle();
    expect(view.tab, DashboardTab.systems);
    expect(view.seconds, 300);
    expect(view.performanceSeconds, 30);
    expect(
        phone.sent.where((p) => p['kind'] == 'view' || p['kind'] == 'follow'),
        isEmpty);
    await tester.tap(find.text('实时'));
    await tester.pumpAndSettle();
    expect(find.text('打开同步仪表'), findsOneWidget);
    expect(find.text('断开连接'), findsOneWidget);
    expect(find.text('双向跟随'), findsNothing);
    expect(find.textContaining('非官方工具'), findsNothing);
    await tester.tap(find.text('打开同步仪表'));
    await tester.pumpAndSettle();
    expect(tester.widget<FlightPage>(find.byType(FlightPage)).view, same(view));
    await tester.binding.handlePopRoute();
    await expectHome(tester);
  }, skip: Platform.isWindows);

  testWidgets(
      'keep the instrument and view until a fresh frame, disable old commands',
      (tester) async {
    await open(tester);
    FlightPage page() => tester.widget<FlightPage>(find.byType(FlightPage));
    final state = tester.state(find.byType(FlightPage));
    final old = page();
    old.view!
        .update(page: DashboardTab.systems, range: 300, performanceRange: 30);
    await tester.pumpAndSettle();
    final ping = find.byKey(const ValueKey(QuickAction.ping));
    expect(tester.widget<FilledButton>(ping).onPressed, isNotNull);
    await resume(tester);
    expect(old.controls!.canRun(QuickAction.ping), isFalse);
    expect(page().live, same(old.live));
    expect(page().controls, isNull);
    expect(tester.widget<FilledButton>(ping).onPressed, isNull);
    phones.last.online();
    await tester.pump();
    expect(find.text('重连中'), findsOneWidget);
    expect(phones.last.sent, isEmpty);
    phones.last.sample(321, phase: 'stale');
    await tester.pump();
    expect(find.textContaining('口令框上方'), findsNothing);
    expect(page().live, same(old.live));
    expect(page().controls, isNull);
    phones.last.sample(222);
    await tester.pump();
    expect(find.text('实时'), findsOneWidget);
    expect(tester.state(find.byType(FlightPage)), same(state));
    expect(page().live!.frame.speed, 222);
    expect(page().view!.tab, DashboardTab.systems);
    expect(page().view!.seconds, 300);
    expect(page().view!.performanceSeconds, 30);
    expect(page().history!.window(300), hasLength(1));
    expect(tester.widget<FilledButton>(ping).onPressed, isNotNull);
    await tester.pump(const Duration(seconds: 6));
    expect(find.byType(FlightPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  }, skip: Platform.isWindows);

  testWidgets('timeout applies only to the latest foreground attempt',
      (tester) async {
    await open(tester);
    await resume(tester);
    await tester.pump(const Duration(seconds: 4));
    await resume(tester);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('重连中'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(FlightPage), findsNothing);
    expect(find.text('附近的电脑'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(phones, hasLength(3));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(phones.last.closed, isTrue);
  }, skip: Platform.isWindows);

  testWidgets('back dismisses the frozen dashboard and cancels timeout',
      (tester) async {
    await open(tester);
    await resume(tester);
    await tester.binding.handlePopRoute();
    await expectHome(tester);
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  }, skip: Platform.isWindows);
}
