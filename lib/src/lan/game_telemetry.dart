import 'dart:async';
import 'dart:io';

import 'package:http2/transport.dart';

import 'package:grpc/grpc.dart';

import 'flight_telemetry.dart';
import 'quantum_travel.dart';
import 'sc/telemetry.pbgrpc.dart';
import 'tactical_telemetry.dart';

typedef VerifySocket = Future<bool> Function(int clientPort);

/// Authenticate only over the exact loopback socket verified by the runner.
/// gRPC may reconnect under the hood, so verify each new transport.
class _GameConnector implements ClientTransportConnector {
  _GameConnector(this.port, this.verify);
  final int port;
  final VerifySocket verify;
  Socket? _socket;

  @override
  String get authority => '127.0.0.1:$port';
  @override
  Future<void> get done =>
      _socket!.done.then<void>((_) {}, onError: (Object _) {});
  @override
  void shutdown() => _socket?.destroy();

  @override
  Future<ClientTransportConnection> connect() async {
    final socket = await Socket.connect(InternetAddress.loopbackIPv4, port,
        timeout: const Duration(seconds: 4));
    try {
      if (!await verify(socket.port)) {
        throw const SocketException('Unverified game');
      }
      _socket = socket;
      return ClientTransportConnection.viaStreams(socket, socket);
    } catch (_) {
      socket.destroy();
      rethrow;
    }
  }
}

class GameTelemetry {
  GameTelemetry({required VerifySocket verify, int port = 2942})
      : _channel = ClientTransportConnectorChannel(_GameConnector(port, verify),
            options: const ChannelOptions(
                credentials: ChannelCredentials.insecure()));

  final ClientTransportConnectorChannel _channel;

  static bool validSecret(String value) =>
      value.trim() == value && RegExp(r'^[ -~]{1,128}$').hasMatch(value);

  CallOptions _options(String passphrase, {Duration? timeout}) {
    if (!validSecret(passphrase)) throw const FormatException();
    return CallOptions(
        timeout: timeout, metadata: {'authorization': 'Bearer $passphrase'});
  }

  Future<Set<String>> authenticate(String passphrase) async {
    final list = await GameTelemetryServiceClient(_channel)
        .listTriggerableActions(ListTriggerableActionsRequest(),
            options: _options(passphrase, timeout: const Duration(seconds: 4)));
    return {for (final action in list.actions) action.actionName};
  }

  Future<TriggerGameActionStatus> trigger(
      String passphrase, String action) async {
    final response = await GameTelemetryServiceClient(_channel)
        .triggerGameAction(TriggerGameActionRequest(actionName: action),
            options: _options(passphrase, timeout: const Duration(seconds: 5)));
    return response.status;
  }

  Stream<TelemetryStreamResponse> watch(String passphrase) =>
      GameTelemetryServiceClient(_channel).telemetryStream(
          TelemetryStreamRequest(),
          options: _options(passphrase));

  Future<void> close() => _channel.terminate();

  // Never render server messages, request headers or exception details.
  static String describe(Object error) => switch (error) {
        GrpcError(code: StatusCode.unauthenticated) => '认证失败，等待游戏更新遥测口令',
        GrpcError(code: StatusCode.permissionDenied) => '游戏未允许读取遥测数据',
        GrpcError(code: StatusCode.resourceExhausted) => '连接过于频繁，请稍后再试',
        GrpcError(code: StatusCode.unimplemented) => '当前游戏版本不支持此遥测接口',
        TimeoutException() => '未收到遥测数据，请检查游戏状态后重连',
        _ => '连接中断，请确认游戏已开启遥测并使用默认端口 2942',
      };
}

class GameFlight {
  const GameFlight(this.ship, this.mode, this.frame);
  final String ship, mode;
  final FlightTelemetry frame;

  static double? _ratio(double n) => n.isFinite ? n.clamp(0.0, 1.0) : null;

  static BoostReading? _boost(VehicleFlightInstruments data) {
    if (!data.hasBoost()) return null;
    final boost = data.boost;
    bool valid(double n) => n >= 0 && n <= 1;
    if (!valid(boost.output) || !valid(boost.reserves)) return null;
    return BoostReading(
      engaged: boost.engaged,
      output: boost.output,
      reserves: boost.reserves,
      critical: boost.critical,
    );
  }

  // FLT_MAX is used for an invalid altitude on some game builds.
  static double? _reading(double n) => n.abs() < 1e30 ? n : null;

  static GameFlight? decode(TelemetryStreamResponse message,
      {QuantumTracker? tracker,
      QuantumReading? remoteTravel,
      bool remote = false}) {
    final state = message.vehicle.state;
    final name = state.name.trim().isEmpty ? state.className : state.name;
    final travel = remote
        ? remoteTravel
        : (tracker ?? QuantumTracker()).observe(
            name, state.hasQuantumTravel() ? state.quantumTravel : null,
            mode: state.masterMode.mode);
    final instruments = state.flight.hasInstruments();
    final data = state.flight.instruments;
    final speed = instruments && data.speed.isFinite && data.speed >= 0
        ? data.speed
        : null;
    final systems = SystemTelemetry.decode(state);
    if (speed == null &&
        travel == null &&
        !message.hasWeapons() &&
        !message.hasTurret() &&
        systems == null) {
      return null;
    }
    final components = state.flight.state;
    // An omitted proto3 float defaults to zero. It is not a ground contact
    // unless the game actually reports a landing.
    final radar = data.hasRadarAltitude() || components.isLanded
        ? _reading(data.radarAltitude)
        : null;
    final altitude = data.hasAltitude() ? _reading(data.altitude) : null;
    final faces = state.shields.faces;
    final validFaces = faces.every((n) => n.isFinite && n >= 0 && n <= 1);
    return GameFlight(
        name.isEmpty ? '当前舰船' : name,
        switch (state.masterMode.mode) {
          1 => 'NAV',
          2 => 'SCM',
          3 => '隐身',
          _ => ''
        },
        FlightTelemetry(
          tactical: TacticalTelemetry.decode(message),
          modeReady: state.hasMasterMode() && state.masterMode.mode != 0
              ? state.masterMode.spooled
              : null,
          travel: travel,
          speed: speed,
          altitude: altitude,
          radarAltitude: radar != null && radar >= 0 ? radar : null,
          verticalSpeed: data.hasVerticalSpeedIndicator() ||
                  radar != null ||
                  altitude != null
              ? _reading(data.verticalSpeedIndicator)
              : null,
          density: data.hasAtmosphericDensity() && data.atmosphericDensity >= 0
              ? _reading(data.atmosphericDensity)
              : null,
          boost: _boost(data),
          gForce: data.hasGMeter() ? _reading(data.gMeter.current) : null,
          peakG: data.hasGMeter() ? _reading(data.gMeter.max) : null,
          systems: systems,
          hull: state.hasHealth() ? _ratio(state.health) : null,
          hydrogen: instruments ? _ratio(data.hydrogenFuel) : null,
          quantum: data.hasQuantumFuel() ? _ratio(data.quantumFuel) : null,
          shieldTotal: state.hasShields() ? _ratio(state.shields.level) : null,
          shields: validFaces && faces.length == 4
              ? ShieldLevels(
                  front: faces[0],
                  rear: faces[1],
                  left: faces[2],
                  right: faces[3])
              : null,
          partialFaces: validFaces && (faces.length == 1 || faces.length == 2)
              ? List.unmodifiable(faces)
              : const [],
        ));
  }
}
