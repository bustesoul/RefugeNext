// This is a generated file - do not edit.
//
// Generated from telemetry.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'telemetry.pb.dart' as $0;

export 'telemetry.pb.dart';

@$pb.GrpcServiceName('sc.game.telemetry.v1.GameTelemetryService')
class GameTelemetryServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  GameTelemetryServiceClient(super.channel,
      {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.TriggerGameActionResponse> triggerGameAction(
    $0.TriggerGameActionRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$triggerGameAction, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListTriggerableActionsResponse>
      listTriggerableActions(
    $0.ListTriggerableActionsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listTriggerableActions, request,
        options: options);
  }

  $grpc.ResponseStream<$0.TelemetryStreamResponse> telemetryStream(
    $0.TelemetryStreamRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$telemetryStream, $async.Stream.fromIterable([request]),
        options: options);
  }

  // method descriptors

  static final _$triggerGameAction = $grpc.ClientMethod<
          $0.TriggerGameActionRequest, $0.TriggerGameActionResponse>(
      '/sc.game.telemetry.v1.GameTelemetryService/TriggerGameAction',
      ($0.TriggerGameActionRequest value) => value.writeToBuffer(),
      $0.TriggerGameActionResponse.fromBuffer);
  static final _$listTriggerableActions = $grpc.ClientMethod<
          $0.ListTriggerableActionsRequest, $0.ListTriggerableActionsResponse>(
      '/sc.game.telemetry.v1.GameTelemetryService/ListTriggerableActions',
      ($0.ListTriggerableActionsRequest value) => value.writeToBuffer(),
      $0.ListTriggerableActionsResponse.fromBuffer);
  static final _$telemetryStream =
      $grpc.ClientMethod<$0.TelemetryStreamRequest, $0.TelemetryStreamResponse>(
          '/sc.game.telemetry.v1.GameTelemetryService/TelemetryStream',
          ($0.TelemetryStreamRequest value) => value.writeToBuffer(),
          $0.TelemetryStreamResponse.fromBuffer);
}

@$pb.GrpcServiceName('sc.game.telemetry.v1.GameTelemetryService')
abstract class GameTelemetryServiceBase extends $grpc.Service {
  $core.String get $name => 'sc.game.telemetry.v1.GameTelemetryService';

  GameTelemetryServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.TriggerGameActionRequest,
            $0.TriggerGameActionResponse>(
        'TriggerGameAction',
        triggerGameAction_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.TriggerGameActionRequest.fromBuffer(value),
        ($0.TriggerGameActionResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListTriggerableActionsRequest,
            $0.ListTriggerableActionsResponse>(
        'ListTriggerableActions',
        listTriggerableActions_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListTriggerableActionsRequest.fromBuffer(value),
        ($0.ListTriggerableActionsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.TelemetryStreamRequest,
            $0.TelemetryStreamResponse>(
        'TelemetryStream',
        telemetryStream_Pre,
        false,
        true,
        ($core.List<$core.int> value) =>
            $0.TelemetryStreamRequest.fromBuffer(value),
        ($0.TelemetryStreamResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.TriggerGameActionResponse> triggerGameAction_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.TriggerGameActionRequest> $request) async {
    return triggerGameAction($call, await $request);
  }

  $async.Future<$0.TriggerGameActionResponse> triggerGameAction(
      $grpc.ServiceCall call, $0.TriggerGameActionRequest request);

  $async.Future<$0.ListTriggerableActionsResponse> listTriggerableActions_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListTriggerableActionsRequest> $request) async {
    return listTriggerableActions($call, await $request);
  }

  $async.Future<$0.ListTriggerableActionsResponse> listTriggerableActions(
      $grpc.ServiceCall call, $0.ListTriggerableActionsRequest request);

  $async.Stream<$0.TelemetryStreamResponse> telemetryStream_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.TelemetryStreamRequest> $request) async* {
    yield* telemetryStream($call, await $request);
  }

  $async.Stream<$0.TelemetryStreamResponse> telemetryStream(
      $grpc.ServiceCall call, $0.TelemetryStreamRequest request);
}
