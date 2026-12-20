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
  Future<void> open(WidgetTester tester) async {
    phones.clear();
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MaterialApp(home: LanPage(createPhoneLink: () {
      final phone = _Phone();
      phones.add(phone);
      return phone;
    })));
    phones.single
      ..online()
      ..sample(123);
    await tester.pump();
    expect(find.text('实时'), findsOneWidget);
  }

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
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('打开同步仪表'), findsOneWidget);
    expect(find.text('断开连接'), findsOneWidget);
    expect(find.text('双向跟随'), findsNothing);
    expect(find.textContaining('非官方工具'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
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
    await tester.pump();
    expect(find.text('附近的电脑'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  }, skip: Platform.isWindows);
}
