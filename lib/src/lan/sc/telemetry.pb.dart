// This is a generated file - do not edit.
//
// Generated from telemetry.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'telemetry.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'telemetry.pbenum.dart';

class TriggerGameActionRequest extends $pb.GeneratedMessage {
  factory TriggerGameActionRequest({
    $core.String? actionName,
    $core.int? holdMs,
  }) {
    final result = TriggerGameActionRequest._();
    if (actionName != null) result.actionName = actionName;
    if (holdMs != null) result.holdMs = holdMs;
    return result;
  }

  TriggerGameActionRequest._();

  factory TriggerGameActionRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TriggerGameActionRequest()..mergeFromBuffer(data, registry);
  factory TriggerGameActionRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TriggerGameActionRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TriggerGameActionRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: TriggerGameActionRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'actionName')
    ..aI(2, _omitFieldNames ? '' : 'holdMs', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TriggerGameActionRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TriggerGameActionRequest copyWith(
          void Function(TriggerGameActionRequest) updates) =>
      super.copyWith((message) => updates(message as TriggerGameActionRequest))
          as TriggerGameActionRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TriggerGameActionRequest() / TriggerGameActionRequest.new instead')
  static TriggerGameActionRequest create() => TriggerGameActionRequest._();
  static $pb.GeneratedMessage $_createMessage() => TriggerGameActionRequest._();
  @$core.override
  TriggerGameActionRequest createEmptyInstance() =>
      TriggerGameActionRequest._();
  @$core.pragma('dart2js:noInline')
  static TriggerGameActionRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TriggerGameActionRequest>(
          TriggerGameActionRequest.$_createMessage);
  static TriggerGameActionRequest? _defaultInstance;

  /// Stable engine action id
  @$pb.TagNumber(1)
  $core.String get actionName => $_getSZ(0);
  @$pb.TagNumber(1)
  set actionName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActionName() => $_has(0);
  @$pb.TagNumber(1)
  void clearActionName() => $_clearField(1);

  /// Press now and release after this many real-time milliseconds (clamped to 10s), e.g. a charged v_invoke_ping.
  /// Only valid for actions listed as holdable; omit or 0 for a normal tap.
  /// The hold is dropped without a release if the action becomes unavailable (e.g. the player leaves the seat).
  @$pb.TagNumber(2)
  $core.int get holdMs => $_getIZ(1);
  @$pb.TagNumber(2)
  set holdMs($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHoldMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearHoldMs() => $_clearField(2);
}

class TriggerGameActionResponse extends $pb.GeneratedMessage {
  factory TriggerGameActionResponse({
    TriggerGameActionStatus? status,
    $core.String? message,
  }) {
    final result = TriggerGameActionResponse._();
    if (status != null) result.status = status;
    if (message != null) result.message = message;
    return result;
  }

  TriggerGameActionResponse._();

  factory TriggerGameActionResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TriggerGameActionResponse()..mergeFromBuffer(data, registry);
  factory TriggerGameActionResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TriggerGameActionResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TriggerGameActionResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: TriggerGameActionResponse.$_createMessage)
    ..aE<TriggerGameActionStatus>(1, _omitFieldNames ? '' : 'status',
        enumValues: TriggerGameActionStatus.values)
    ..aOS(2, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TriggerGameActionResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TriggerGameActionResponse copyWith(
          void Function(TriggerGameActionResponse) updates) =>
      super.copyWith((message) => updates(message as TriggerGameActionResponse))
          as TriggerGameActionResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TriggerGameActionResponse() / TriggerGameActionResponse.new instead')
  static TriggerGameActionResponse create() => TriggerGameActionResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      TriggerGameActionResponse._();
  @$core.override
  TriggerGameActionResponse createEmptyInstance() =>
      TriggerGameActionResponse._();
  @$core.pragma('dart2js:noInline')
  static TriggerGameActionResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TriggerGameActionResponse>(
          TriggerGameActionResponse.$_createMessage);
  static TriggerGameActionResponse? _defaultInstance;

  @$pb.TagNumber(1)
  TriggerGameActionStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(TriggerGameActionStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get message => $_getSZ(1);
  @$pb.TagNumber(2)
  set message($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearMessage() => $_clearField(2);
}

class ListTriggerableActionsRequest extends $pb.GeneratedMessage {
  factory ListTriggerableActionsRequest() => ListTriggerableActionsRequest._();

  ListTriggerableActionsRequest._();

  factory ListTriggerableActionsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTriggerableActionsRequest()..mergeFromBuffer(data, registry);
  factory ListTriggerableActionsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTriggerableActionsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTriggerableActionsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ListTriggerableActionsRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTriggerableActionsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTriggerableActionsRequest copyWith(
          void Function(ListTriggerableActionsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListTriggerableActionsRequest))
          as ListTriggerableActionsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListTriggerableActionsRequest() / ListTriggerableActionsRequest.new instead')
  static ListTriggerableActionsRequest create() =>
      ListTriggerableActionsRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListTriggerableActionsRequest._();
  @$core.override
  ListTriggerableActionsRequest createEmptyInstance() =>
      ListTriggerableActionsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListTriggerableActionsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTriggerableActionsRequest>(
          ListTriggerableActionsRequest.$_createMessage);
  static ListTriggerableActionsRequest? _defaultInstance;
}

class TriggerableAction extends $pb.GeneratedMessage {
  factory TriggerableAction({
    $core.String? actionName,
    $core.String? category,
    $core.bool? holdable,
  }) {
    final result = TriggerableAction._();
    if (actionName != null) result.actionName = actionName;
    if (category != null) result.category = category;
    if (holdable != null) result.holdable = holdable;
    return result;
  }

  TriggerableAction._();

  factory TriggerableAction.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TriggerableAction()..mergeFromBuffer(data, registry);
  factory TriggerableAction.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TriggerableAction()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TriggerableAction',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: TriggerableAction.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'actionName')
    ..aOS(2, _omitFieldNames ? '' : 'category')
    ..aOB(3, _omitFieldNames ? '' : 'holdable')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TriggerableAction clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TriggerableAction copyWith(void Function(TriggerableAction) updates) =>
      super.copyWith((message) => updates(message as TriggerableAction))
          as TriggerableAction;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TriggerableAction() / TriggerableAction.new instead')
  static TriggerableAction create() => TriggerableAction._();
  static $pb.GeneratedMessage $_createMessage() => TriggerableAction._();
  @$core.override
  TriggerableAction createEmptyInstance() => TriggerableAction._();
  @$core.pragma('dart2js:noInline')
  static TriggerableAction getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TriggerableAction>(
          TriggerableAction.$_createMessage);
  static TriggerableAction? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get actionName => $_getSZ(0);
  @$pb.TagNumber(1)
  set actionName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActionName() => $_has(0);
  @$pb.TagNumber(1)
  void clearActionName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get category => $_getSZ(1);
  @$pb.TagNumber(2)
  set category($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCategory() => $_has(1);
  @$pb.TagNumber(2)
  void clearCategory() => $_clearField(2);

  /// Whether TriggerGameActionRequest.hold_ms may be used with this action
  @$pb.TagNumber(3)
  $core.bool get holdable => $_getBF(2);
  @$pb.TagNumber(3)
  set holdable($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHoldable() => $_has(2);
  @$pb.TagNumber(3)
  void clearHoldable() => $_clearField(3);
}

class ListTriggerableActionsResponse extends $pb.GeneratedMessage {
  factory ListTriggerableActionsResponse({
    $core.Iterable<TriggerableAction>? actions,
  }) {
    final result = ListTriggerableActionsResponse._();
    if (actions != null) result.actions.addAll(actions);
    return result;
  }

  ListTriggerableActionsResponse._();

  factory ListTriggerableActionsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTriggerableActionsResponse()..mergeFromBuffer(data, registry);
  factory ListTriggerableActionsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListTriggerableActionsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTriggerableActionsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ListTriggerableActionsResponse.$_createMessage)
    ..pPM<TriggerableAction>(1, _omitFieldNames ? '' : 'actions',
        subBuilder: TriggerableAction.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTriggerableActionsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTriggerableActionsResponse copyWith(
          void Function(ListTriggerableActionsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListTriggerableActionsResponse))
          as ListTriggerableActionsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListTriggerableActionsResponse() / ListTriggerableActionsResponse.new instead')
  static ListTriggerableActionsResponse create() =>
      ListTriggerableActionsResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListTriggerableActionsResponse._();
  @$core.override
  ListTriggerableActionsResponse createEmptyInstance() =>
      ListTriggerableActionsResponse._();
  @$core.pragma('dart2js:noInline')
  static ListTriggerableActionsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTriggerableActionsResponse>(
          ListTriggerableActionsResponse.$_createMessage);
  static ListTriggerableActionsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<TriggerableAction> get actions => $_getList(0);
}

class FrameHeader extends $pb.GeneratedMessage {
  factory FrameHeader({
    $fixnum.Int64? sequence,
    $fixnum.Int64? gameTimeUnixMs,
  }) {
    final result = FrameHeader._();
    if (sequence != null) result.sequence = sequence;
    if (gameTimeUnixMs != null) result.gameTimeUnixMs = gameTimeUnixMs;
    return result;
  }

  FrameHeader._();

  factory FrameHeader.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FrameHeader()..mergeFromBuffer(data, registry);
  factory FrameHeader.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FrameHeader()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FrameHeader',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: FrameHeader.$_createMessage)
    ..a<$fixnum.Int64>(
        1, _omitFieldNames ? '' : 'sequence', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aInt64(2, _omitFieldNames ? '' : 'gameTimeUnixMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FrameHeader clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FrameHeader copyWith(void Function(FrameHeader) updates) =>
      super.copyWith((message) => updates(message as FrameHeader))
          as FrameHeader;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FrameHeader() / FrameHeader.new instead')
  static FrameHeader create() => FrameHeader._();
  static $pb.GeneratedMessage $_createMessage() => FrameHeader._();
  @$core.override
  FrameHeader createEmptyInstance() => FrameHeader._();
  @$core.pragma('dart2js:noInline')
  static FrameHeader getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FrameHeader>(
          FrameHeader.$_createMessage);
  static FrameHeader? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get sequence => $_getI64(0);
  @$pb.TagNumber(1)
  set sequence($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSequence() => $_has(0);
  @$pb.TagNumber(1)
  void clearSequence() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get gameTimeUnixMs => $_getI64(1);
  @$pb.TagNumber(2)
  set gameTimeUnixMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasGameTimeUnixMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearGameTimeUnixMs() => $_clearField(2);
}

class TelemetryStreamRequest extends $pb.GeneratedMessage {
  factory TelemetryStreamRequest() => TelemetryStreamRequest._();

  TelemetryStreamRequest._();

  factory TelemetryStreamRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TelemetryStreamRequest()..mergeFromBuffer(data, registry);
  factory TelemetryStreamRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TelemetryStreamRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TelemetryStreamRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: TelemetryStreamRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TelemetryStreamRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TelemetryStreamRequest copyWith(
          void Function(TelemetryStreamRequest) updates) =>
      super.copyWith((message) => updates(message as TelemetryStreamRequest))
          as TelemetryStreamRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TelemetryStreamRequest() / TelemetryStreamRequest.new instead')
  static TelemetryStreamRequest create() => TelemetryStreamRequest._();
  static $pb.GeneratedMessage $_createMessage() => TelemetryStreamRequest._();
  @$core.override
  TelemetryStreamRequest createEmptyInstance() => TelemetryStreamRequest._();
  @$core.pragma('dart2js:noInline')
  static TelemetryStreamRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TelemetryStreamRequest>(
          TelemetryStreamRequest.$_createMessage);
  static TelemetryStreamRequest? _defaultInstance;
}

class TelemetryStreamResponse extends $pb.GeneratedMessage {
  factory TelemetryStreamResponse({
    FrameHeader? header,
    VehicleFrame? vehicle,
    WeaponsFrame? weapons,
    EventsFrame? events,
    ActorFrame? actor,
    TurretFrame? turret,
    GameFrame? game,
  }) {
    final result = TelemetryStreamResponse._();
    if (header != null) result.header = header;
    if (vehicle != null) result.vehicle = vehicle;
    if (weapons != null) result.weapons = weapons;
    if (events != null) result.events = events;
    if (actor != null) result.actor = actor;
    if (turret != null) result.turret = turret;
    if (game != null) result.game = game;
    return result;
  }

  TelemetryStreamResponse._();

  factory TelemetryStreamResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TelemetryStreamResponse()..mergeFromBuffer(data, registry);
  factory TelemetryStreamResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TelemetryStreamResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TelemetryStreamResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: TelemetryStreamResponse.$_createMessage)
    ..aOM<FrameHeader>(1, _omitFieldNames ? '' : 'header',
        subBuilder: FrameHeader.$_createMessage)
    ..aOM<VehicleFrame>(3, _omitFieldNames ? '' : 'vehicle',
        subBuilder: VehicleFrame.$_createMessage)
    ..aOM<WeaponsFrame>(4, _omitFieldNames ? '' : 'weapons',
        subBuilder: WeaponsFrame.$_createMessage)
    ..aOM<EventsFrame>(5, _omitFieldNames ? '' : 'events',
        subBuilder: EventsFrame.$_createMessage)
    ..aOM<ActorFrame>(6, _omitFieldNames ? '' : 'actor',
        subBuilder: ActorFrame.$_createMessage)
    ..aOM<TurretFrame>(8, _omitFieldNames ? '' : 'turret',
        subBuilder: TurretFrame.$_createMessage)
    ..aOM<GameFrame>(9, _omitFieldNames ? '' : 'game',
        subBuilder: GameFrame.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TelemetryStreamResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TelemetryStreamResponse copyWith(
          void Function(TelemetryStreamResponse) updates) =>
      super.copyWith((message) => updates(message as TelemetryStreamResponse))
          as TelemetryStreamResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use TelemetryStreamResponse() / TelemetryStreamResponse.new instead')
  static TelemetryStreamResponse create() => TelemetryStreamResponse._();
  static $pb.GeneratedMessage $_createMessage() => TelemetryStreamResponse._();
  @$core.override
  TelemetryStreamResponse createEmptyInstance() => TelemetryStreamResponse._();
  @$core.pragma('dart2js:noInline')
  static TelemetryStreamResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TelemetryStreamResponse>(
          TelemetryStreamResponse.$_createMessage);
  static TelemetryStreamResponse? _defaultInstance;

  @$pb.TagNumber(1)
  FrameHeader get header => $_getN(0);
  @$pb.TagNumber(1)
  set header(FrameHeader value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasHeader() => $_has(0);
  @$pb.TagNumber(1)
  void clearHeader() => $_clearField(1);
  @$pb.TagNumber(1)
  FrameHeader ensureHeader() => $_ensure(0);

  @$pb.TagNumber(3)
  VehicleFrame get vehicle => $_getN(1);
  @$pb.TagNumber(3)
  set vehicle(VehicleFrame value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasVehicle() => $_has(1);
  @$pb.TagNumber(3)
  void clearVehicle() => $_clearField(3);
  @$pb.TagNumber(3)
  VehicleFrame ensureVehicle() => $_ensure(1);

  @$pb.TagNumber(4)
  WeaponsFrame get weapons => $_getN(2);
  @$pb.TagNumber(4)
  set weapons(WeaponsFrame value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasWeapons() => $_has(2);
  @$pb.TagNumber(4)
  void clearWeapons() => $_clearField(4);
  @$pb.TagNumber(4)
  WeaponsFrame ensureWeapons() => $_ensure(2);

  @$pb.TagNumber(5)
  EventsFrame get events => $_getN(3);
  @$pb.TagNumber(5)
  set events(EventsFrame value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasEvents() => $_has(3);
  @$pb.TagNumber(5)
  void clearEvents() => $_clearField(5);
  @$pb.TagNumber(5)
  EventsFrame ensureEvents() => $_ensure(3);

  @$pb.TagNumber(6)
  ActorFrame get actor => $_getN(4);
  @$pb.TagNumber(6)
  set actor(ActorFrame value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasActor() => $_has(4);
  @$pb.TagNumber(6)
  void clearActor() => $_clearField(6);
  @$pb.TagNumber(6)
  ActorFrame ensureActor() => $_ensure(4);

  @$pb.TagNumber(8)
  TurretFrame get turret => $_getN(5);
  @$pb.TagNumber(8)
  set turret(TurretFrame value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasTurret() => $_has(5);
  @$pb.TagNumber(8)
  void clearTurret() => $_clearField(8);
  @$pb.TagNumber(8)
  TurretFrame ensureTurret() => $_ensure(5);

  @$pb.TagNumber(9)
  GameFrame get game => $_getN(6);
  @$pb.TagNumber(9)
  set game(GameFrame value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasGame() => $_has(6);
  @$pb.TagNumber(9)
  void clearGame() => $_clearField(9);
  @$pb.TagNumber(9)
  GameFrame ensureGame() => $_ensure(6);
}

class VehicleFrame extends $pb.GeneratedMessage {
  factory VehicleFrame({
    VehicleState? state,
  }) {
    final result = VehicleFrame._();
    if (state != null) result.state = state;
    return result;
  }

  VehicleFrame._();

  factory VehicleFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFrame()..mergeFromBuffer(data, registry);
  factory VehicleFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleFrame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleFrame.$_createMessage)
    ..aOM<VehicleState>(2, _omitFieldNames ? '' : 'state',
        subBuilder: VehicleState.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFrame copyWith(void Function(VehicleFrame) updates) =>
      super.copyWith((message) => updates(message as VehicleFrame))
          as VehicleFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehicleFrame() / VehicleFrame.new instead')
  static VehicleFrame create() => VehicleFrame._();
  static $pb.GeneratedMessage $_createMessage() => VehicleFrame._();
  @$core.override
  VehicleFrame createEmptyInstance() => VehicleFrame._();
  @$core.pragma('dart2js:noInline')
  static VehicleFrame getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VehicleFrame>(
          VehicleFrame.$_createMessage);
  static VehicleFrame? _defaultInstance;

  @$pb.TagNumber(2)
  VehicleState get state => $_getN(0);
  @$pb.TagNumber(2)
  set state(VehicleState value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);
  @$pb.TagNumber(2)
  VehicleState ensureState() => $_ensure(0);
}

class VehicleState extends $pb.GeneratedMessage {
  factory VehicleState({
    $core.String? name,
    $core.String? className,
    $core.bool? lightsEnabled,
    VehicleDoorState? doors,
    VehicleAnnunciator? annunciators,
    VehicleFlight? flight,
    VehiclePowerState? power,
    VehicleShields? shields,
    $core.double? health,
    VehicleMasterModeState? masterMode,
    VehicleQuantumTravel? quantumTravel,
  }) {
    final result = VehicleState._();
    if (name != null) result.name = name;
    if (className != null) result.className = className;
    if (lightsEnabled != null) result.lightsEnabled = lightsEnabled;
    if (doors != null) result.doors = doors;
    if (annunciators != null) result.annunciators = annunciators;
    if (flight != null) result.flight = flight;
    if (power != null) result.power = power;
    if (shields != null) result.shields = shields;
    if (health != null) result.health = health;
    if (masterMode != null) result.masterMode = masterMode;
    if (quantumTravel != null) result.quantumTravel = quantumTravel;
    return result;
  }

  VehicleState._();

  factory VehicleState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleState()..mergeFromBuffer(data, registry);
  factory VehicleState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleState.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'className')
    ..aOB(5, _omitFieldNames ? '' : 'lightsEnabled')
    ..aOM<VehicleDoorState>(6, _omitFieldNames ? '' : 'doors',
        subBuilder: VehicleDoorState.$_createMessage)
    ..aOM<VehicleAnnunciator>(7, _omitFieldNames ? '' : 'annunciators',
        subBuilder: VehicleAnnunciator.$_createMessage)
    ..aOM<VehicleFlight>(8, _omitFieldNames ? '' : 'flight',
        subBuilder: VehicleFlight.$_createMessage)
    ..aOM<VehiclePowerState>(9, _omitFieldNames ? '' : 'power',
        subBuilder: VehiclePowerState.$_createMessage)
    ..aOM<VehicleShields>(10, _omitFieldNames ? '' : 'shields',
        subBuilder: VehicleShields.$_createMessage)
    ..aD(11, _omitFieldNames ? '' : 'health', fieldType: $pb.PbFieldType.OF)
    ..aOM<VehicleMasterModeState>(12, _omitFieldNames ? '' : 'masterMode',
        subBuilder: VehicleMasterModeState.$_createMessage)
    ..aOM<VehicleQuantumTravel>(13, _omitFieldNames ? '' : 'quantumTravel',
        subBuilder: VehicleQuantumTravel.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleState copyWith(void Function(VehicleState) updates) =>
      super.copyWith((message) => updates(message as VehicleState))
          as VehicleState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehicleState() / VehicleState.new instead')
  static VehicleState create() => VehicleState._();
  static $pb.GeneratedMessage $_createMessage() => VehicleState._();
  @$core.override
  VehicleState createEmptyInstance() => VehicleState._();
  @$core.pragma('dart2js:noInline')
  static VehicleState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VehicleState>(
          VehicleState.$_createMessage);
  static VehicleState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get className => $_getSZ(1);
  @$pb.TagNumber(2)
  set className($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasClassName() => $_has(1);
  @$pb.TagNumber(2)
  void clearClassName() => $_clearField(2);

  @$pb.TagNumber(5)
  $core.bool get lightsEnabled => $_getBF(2);
  @$pb.TagNumber(5)
  set lightsEnabled($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(5)
  $core.bool hasLightsEnabled() => $_has(2);
  @$pb.TagNumber(5)
  void clearLightsEnabled() => $_clearField(5);

  @$pb.TagNumber(6)
  VehicleDoorState get doors => $_getN(3);
  @$pb.TagNumber(6)
  set doors(VehicleDoorState value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasDoors() => $_has(3);
  @$pb.TagNumber(6)
  void clearDoors() => $_clearField(6);
  @$pb.TagNumber(6)
  VehicleDoorState ensureDoors() => $_ensure(3);

  @$pb.TagNumber(7)
  VehicleAnnunciator get annunciators => $_getN(4);
  @$pb.TagNumber(7)
  set annunciators(VehicleAnnunciator value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasAnnunciators() => $_has(4);
  @$pb.TagNumber(7)
  void clearAnnunciators() => $_clearField(7);
  @$pb.TagNumber(7)
  VehicleAnnunciator ensureAnnunciators() => $_ensure(4);

  @$pb.TagNumber(8)
  VehicleFlight get flight => $_getN(5);
  @$pb.TagNumber(8)
  set flight(VehicleFlight value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasFlight() => $_has(5);
  @$pb.TagNumber(8)
  void clearFlight() => $_clearField(8);
  @$pb.TagNumber(8)
  VehicleFlight ensureFlight() => $_ensure(5);

  @$pb.TagNumber(9)
  VehiclePowerState get power => $_getN(6);
  @$pb.TagNumber(9)
  set power(VehiclePowerState value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasPower() => $_has(6);
  @$pb.TagNumber(9)
  void clearPower() => $_clearField(9);
  @$pb.TagNumber(9)
  VehiclePowerState ensurePower() => $_ensure(6);

  @$pb.TagNumber(10)
  VehicleShields get shields => $_getN(7);
  @$pb.TagNumber(10)
  set shields(VehicleShields value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasShields() => $_has(7);
  @$pb.TagNumber(10)
  void clearShields() => $_clearField(10);
  @$pb.TagNumber(10)
  VehicleShields ensureShields() => $_ensure(7);

  @$pb.TagNumber(11)
  $core.double get health => $_getN(8);
  @$pb.TagNumber(11)
  set health($core.double value) => $_setFloat(8, value);
  @$pb.TagNumber(11)
  $core.bool hasHealth() => $_has(8);
  @$pb.TagNumber(11)
  void clearHealth() => $_clearField(11);

  @$pb.TagNumber(12)
  VehicleMasterModeState get masterMode => $_getN(9);
  @$pb.TagNumber(12)
  set masterMode(VehicleMasterModeState value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasMasterMode() => $_has(9);
  @$pb.TagNumber(12)
  void clearMasterMode() => $_clearField(12);
  @$pb.TagNumber(12)
  VehicleMasterModeState ensureMasterMode() => $_ensure(9);

  @$pb.TagNumber(13)
  VehicleQuantumTravel get quantumTravel => $_getN(10);
  @$pb.TagNumber(13)
  set quantumTravel(VehicleQuantumTravel value) => $_setField(13, value);
  @$pb.TagNumber(13)
  $core.bool hasQuantumTravel() => $_has(10);
  @$pb.TagNumber(13)
  void clearQuantumTravel() => $_clearField(13);
  @$pb.TagNumber(13)
  VehicleQuantumTravel ensureQuantumTravel() => $_ensure(10);
}

class VehicleDoorState extends $pb.GeneratedMessage {
  factory VehicleDoorState({
    VehicleDoorState_DoorOpenState? openState,
    VehicleDoorState_DoorLockState? lockState,
  }) {
    final result = VehicleDoorState._();
    if (openState != null) result.openState = openState;
    if (lockState != null) result.lockState = lockState;
    return result;
  }

  VehicleDoorState._();

  factory VehicleDoorState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleDoorState()..mergeFromBuffer(data, registry);
  factory VehicleDoorState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleDoorState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleDoorState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleDoorState.$_createMessage)
    ..aE<VehicleDoorState_DoorOpenState>(1, _omitFieldNames ? '' : 'openState',
        enumValues: VehicleDoorState_DoorOpenState.values)
    ..aE<VehicleDoorState_DoorLockState>(2, _omitFieldNames ? '' : 'lockState',
        enumValues: VehicleDoorState_DoorLockState.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleDoorState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleDoorState copyWith(void Function(VehicleDoorState) updates) =>
      super.copyWith((message) => updates(message as VehicleDoorState))
          as VehicleDoorState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehicleDoorState() / VehicleDoorState.new instead')
  static VehicleDoorState create() => VehicleDoorState._();
  static $pb.GeneratedMessage $_createMessage() => VehicleDoorState._();
  @$core.override
  VehicleDoorState createEmptyInstance() => VehicleDoorState._();
  @$core.pragma('dart2js:noInline')
  static VehicleDoorState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VehicleDoorState>(
          VehicleDoorState.$_createMessage);
  static VehicleDoorState? _defaultInstance;

  @$pb.TagNumber(1)
  VehicleDoorState_DoorOpenState get openState => $_getN(0);
  @$pb.TagNumber(1)
  set openState(VehicleDoorState_DoorOpenState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasOpenState() => $_has(0);
  @$pb.TagNumber(1)
  void clearOpenState() => $_clearField(1);

  @$pb.TagNumber(2)
  VehicleDoorState_DoorLockState get lockState => $_getN(1);
  @$pb.TagNumber(2)
  set lockState(VehicleDoorState_DoorLockState value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasLockState() => $_has(1);
  @$pb.TagNumber(2)
  void clearLockState() => $_clearField(2);
}

class VehiclePowerState extends $pb.GeneratedMessage {
  factory VehiclePowerState({
    $core.bool? powerplants,
    $core.bool? engines,
    $core.bool? weapons,
    $core.bool? coolers,
    $core.bool? lifeSupport,
    $core.bool? gravityGenerators,
    $core.bool? sensors,
    $core.bool? shieldGenerators,
    $core.bool? shieldEmitters,
  }) {
    final result = VehiclePowerState._();
    if (powerplants != null) result.powerplants = powerplants;
    if (engines != null) result.engines = engines;
    if (weapons != null) result.weapons = weapons;
    if (coolers != null) result.coolers = coolers;
    if (lifeSupport != null) result.lifeSupport = lifeSupport;
    if (gravityGenerators != null) result.gravityGenerators = gravityGenerators;
    if (sensors != null) result.sensors = sensors;
    if (shieldGenerators != null) result.shieldGenerators = shieldGenerators;
    if (shieldEmitters != null) result.shieldEmitters = shieldEmitters;
    return result;
  }

  VehiclePowerState._();

  factory VehiclePowerState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehiclePowerState()..mergeFromBuffer(data, registry);
  factory VehiclePowerState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehiclePowerState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehiclePowerState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehiclePowerState.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'powerplants')
    ..aOB(2, _omitFieldNames ? '' : 'engines')
    ..aOB(3, _omitFieldNames ? '' : 'weapons')
    ..aOB(4, _omitFieldNames ? '' : 'coolers')
    ..aOB(5, _omitFieldNames ? '' : 'lifeSupport')
    ..aOB(6, _omitFieldNames ? '' : 'gravityGenerators')
    ..aOB(7, _omitFieldNames ? '' : 'sensors')
    ..aOB(8, _omitFieldNames ? '' : 'shieldGenerators')
    ..aOB(9, _omitFieldNames ? '' : 'shieldEmitters')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehiclePowerState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehiclePowerState copyWith(void Function(VehiclePowerState) updates) =>
      super.copyWith((message) => updates(message as VehiclePowerState))
          as VehiclePowerState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehiclePowerState() / VehiclePowerState.new instead')
  static VehiclePowerState create() => VehiclePowerState._();
  static $pb.GeneratedMessage $_createMessage() => VehiclePowerState._();
  @$core.override
  VehiclePowerState createEmptyInstance() => VehiclePowerState._();
  @$core.pragma('dart2js:noInline')
  static VehiclePowerState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VehiclePowerState>(
          VehiclePowerState.$_createMessage);
  static VehiclePowerState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get powerplants => $_getBF(0);
  @$pb.TagNumber(1)
  set powerplants($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPowerplants() => $_has(0);
  @$pb.TagNumber(1)
  void clearPowerplants() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get engines => $_getBF(1);
  @$pb.TagNumber(2)
  set engines($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEngines() => $_has(1);
  @$pb.TagNumber(2)
  void clearEngines() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get weapons => $_getBF(2);
  @$pb.TagNumber(3)
  set weapons($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWeapons() => $_has(2);
  @$pb.TagNumber(3)
  void clearWeapons() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get coolers => $_getBF(3);
  @$pb.TagNumber(4)
  set coolers($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCoolers() => $_has(3);
  @$pb.TagNumber(4)
  void clearCoolers() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get lifeSupport => $_getBF(4);
  @$pb.TagNumber(5)
  set lifeSupport($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLifeSupport() => $_has(4);
  @$pb.TagNumber(5)
  void clearLifeSupport() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get gravityGenerators => $_getBF(5);
  @$pb.TagNumber(6)
  set gravityGenerators($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasGravityGenerators() => $_has(5);
  @$pb.TagNumber(6)
  void clearGravityGenerators() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get sensors => $_getBF(6);
  @$pb.TagNumber(7)
  set sensors($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSensors() => $_has(6);
  @$pb.TagNumber(7)
  void clearSensors() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get shieldGenerators => $_getBF(7);
  @$pb.TagNumber(8)
  set shieldGenerators($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasShieldGenerators() => $_has(7);
  @$pb.TagNumber(8)
  void clearShieldGenerators() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get shieldEmitters => $_getBF(8);
  @$pb.TagNumber(9)
  set shieldEmitters($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasShieldEmitters() => $_has(8);
  @$pb.TagNumber(9)
  void clearShieldEmitters() => $_clearField(9);
}

class VehicleMasterModeState extends $pb.GeneratedMessage {
  factory VehicleMasterModeState({
    $core.int? mode,
    $core.bool? spooled,
  }) {
    final result = VehicleMasterModeState._();
    if (mode != null) result.mode = mode;
    if (spooled != null) result.spooled = spooled;
    return result;
  }

  VehicleMasterModeState._();

  factory VehicleMasterModeState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleMasterModeState()..mergeFromBuffer(data, registry);
  factory VehicleMasterModeState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleMasterModeState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleMasterModeState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleMasterModeState.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'mode')
    ..aOB(2, _omitFieldNames ? '' : 'spooled')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleMasterModeState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleMasterModeState copyWith(
          void Function(VehicleMasterModeState) updates) =>
      super.copyWith((message) => updates(message as VehicleMasterModeState))
          as VehicleMasterModeState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VehicleMasterModeState() / VehicleMasterModeState.new instead')
  static VehicleMasterModeState create() => VehicleMasterModeState._();
  static $pb.GeneratedMessage $_createMessage() => VehicleMasterModeState._();
  @$core.override
  VehicleMasterModeState createEmptyInstance() => VehicleMasterModeState._();
  @$core.pragma('dart2js:noInline')
  static VehicleMasterModeState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VehicleMasterModeState>(
          VehicleMasterModeState.$_createMessage);
  static VehicleMasterModeState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get mode => $_getIZ(0);
  @$pb.TagNumber(1)
  set mode($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get spooled => $_getBF(1);
  @$pb.TagNumber(2)
  set spooled($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSpooled() => $_has(1);
  @$pb.TagNumber(2)
  void clearSpooled() => $_clearField(2);
}

class VehicleFlight extends $pb.GeneratedMessage {
  factory VehicleFlight({
    VehicleFlightState? state,
    VehicleFlightSettings? settings,
    VehicleFlightInstruments? instruments,
  }) {
    final result = VehicleFlight._();
    if (state != null) result.state = state;
    if (settings != null) result.settings = settings;
    if (instruments != null) result.instruments = instruments;
    return result;
  }

  VehicleFlight._();

  factory VehicleFlight.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlight()..mergeFromBuffer(data, registry);
  factory VehicleFlight.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlight()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleFlight',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleFlight.$_createMessage)
    ..aOM<VehicleFlightState>(1, _omitFieldNames ? '' : 'state',
        subBuilder: VehicleFlightState.$_createMessage)
    ..aOM<VehicleFlightSettings>(2, _omitFieldNames ? '' : 'settings',
        subBuilder: VehicleFlightSettings.$_createMessage)
    ..aOM<VehicleFlightInstruments>(3, _omitFieldNames ? '' : 'instruments',
        subBuilder: VehicleFlightInstruments.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlight clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlight copyWith(void Function(VehicleFlight) updates) =>
      super.copyWith((message) => updates(message as VehicleFlight))
          as VehicleFlight;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehicleFlight() / VehicleFlight.new instead')
  static VehicleFlight create() => VehicleFlight._();
  static $pb.GeneratedMessage $_createMessage() => VehicleFlight._();
  @$core.override
  VehicleFlight createEmptyInstance() => VehicleFlight._();
  @$core.pragma('dart2js:noInline')
  static VehicleFlight getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VehicleFlight>(
          VehicleFlight.$_createMessage);
  static VehicleFlight? _defaultInstance;

  @$pb.TagNumber(1)
  VehicleFlightState get state => $_getN(0);
  @$pb.TagNumber(1)
  set state(VehicleFlightState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);
  @$pb.TagNumber(1)
  VehicleFlightState ensureState() => $_ensure(0);

  @$pb.TagNumber(2)
  VehicleFlightSettings get settings => $_getN(1);
  @$pb.TagNumber(2)
  set settings(VehicleFlightSettings value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSettings() => $_has(1);
  @$pb.TagNumber(2)
  void clearSettings() => $_clearField(2);
  @$pb.TagNumber(2)
  VehicleFlightSettings ensureSettings() => $_ensure(1);

  @$pb.TagNumber(3)
  VehicleFlightInstruments get instruments => $_getN(2);
  @$pb.TagNumber(3)
  set instruments(VehicleFlightInstruments value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasInstruments() => $_has(2);
  @$pb.TagNumber(3)
  void clearInstruments() => $_clearField(3);
  @$pb.TagNumber(3)
  VehicleFlightInstruments ensureInstruments() => $_ensure(2);
}

class VehicleFlightState extends $pb.GeneratedMessage {
  factory VehicleFlightState({
    $core.bool? isLanded,
    $core.int? gear,
    $core.int? vtol,
    $core.int? transformation,
  }) {
    final result = VehicleFlightState._();
    if (isLanded != null) result.isLanded = isLanded;
    if (gear != null) result.gear = gear;
    if (vtol != null) result.vtol = vtol;
    if (transformation != null) result.transformation = transformation;
    return result;
  }

  VehicleFlightState._();

  factory VehicleFlightState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlightState()..mergeFromBuffer(data, registry);
  factory VehicleFlightState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlightState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleFlightState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleFlightState.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'isLanded')
    ..aI(2, _omitFieldNames ? '' : 'gear')
    ..aI(3, _omitFieldNames ? '' : 'vtol')
    ..aI(4, _omitFieldNames ? '' : 'transformation')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlightState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlightState copyWith(void Function(VehicleFlightState) updates) =>
      super.copyWith((message) => updates(message as VehicleFlightState))
          as VehicleFlightState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehicleFlightState() / VehicleFlightState.new instead')
  static VehicleFlightState create() => VehicleFlightState._();
  static $pb.GeneratedMessage $_createMessage() => VehicleFlightState._();
  @$core.override
  VehicleFlightState createEmptyInstance() => VehicleFlightState._();
  @$core.pragma('dart2js:noInline')
  static VehicleFlightState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VehicleFlightState>(
          VehicleFlightState.$_createMessage);
  static VehicleFlightState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get isLanded => $_getBF(0);
  @$pb.TagNumber(1)
  set isLanded($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIsLanded() => $_has(0);
  @$pb.TagNumber(1)
  void clearIsLanded() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get gear => $_getIZ(1);
  @$pb.TagNumber(2)
  set gear($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasGear() => $_has(1);
  @$pb.TagNumber(2)
  void clearGear() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get vtol => $_getIZ(2);
  @$pb.TagNumber(3)
  set vtol($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVtol() => $_has(2);
  @$pb.TagNumber(3)
  void clearVtol() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get transformation => $_getIZ(3);
  @$pb.TagNumber(4)
  set transformation($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTransformation() => $_has(3);
  @$pb.TagNumber(4)
  void clearTransformation() => $_clearField(4);
}

class VehicleFlightSettings extends $pb.GeneratedMessage {
  factory VehicleFlightSettings({
    Availability? ifcsCoupled,
    Availability? ifcsEsp,
    Availability? ifcsGravityCompensation,
    Availability? ifcsGSafe,
    Availability? ifcsCruiseMode,
    $core.bool? ifcsSpacebreakEnablesBoost,
    Availability? ifcsSpeedLimiter,
    Availability? ifcsProximityAssist,
    Availability? ifcsProximityAssistLanding,
    Availability? ifcsStability,
    Availability? ifcsCore,
    $core.bool? advancedHudEnabledScm,
    $core.bool? advancedHudEnabledNav,
    $core.bool? advancedHudLabels,
    $core.bool? coursePrediction,
    Availability? ifcsWindCompensation,
    $core.bool? ifcsGSafeDisabledByBoost,
    Availability? ifcsCommandBehaviour,
    $core.bool? flightLightAmplification,
  }) {
    final result = VehicleFlightSettings._();
    if (ifcsCoupled != null) result.ifcsCoupled = ifcsCoupled;
    if (ifcsEsp != null) result.ifcsEsp = ifcsEsp;
    if (ifcsGravityCompensation != null)
      result.ifcsGravityCompensation = ifcsGravityCompensation;
    if (ifcsGSafe != null) result.ifcsGSafe = ifcsGSafe;
    if (ifcsCruiseMode != null) result.ifcsCruiseMode = ifcsCruiseMode;
    if (ifcsSpacebreakEnablesBoost != null)
      result.ifcsSpacebreakEnablesBoost = ifcsSpacebreakEnablesBoost;
    if (ifcsSpeedLimiter != null) result.ifcsSpeedLimiter = ifcsSpeedLimiter;
    if (ifcsProximityAssist != null)
      result.ifcsProximityAssist = ifcsProximityAssist;
    if (ifcsProximityAssistLanding != null)
      result.ifcsProximityAssistLanding = ifcsProximityAssistLanding;
    if (ifcsStability != null) result.ifcsStability = ifcsStability;
    if (ifcsCore != null) result.ifcsCore = ifcsCore;
    if (advancedHudEnabledScm != null)
      result.advancedHudEnabledScm = advancedHudEnabledScm;
    if (advancedHudEnabledNav != null)
      result.advancedHudEnabledNav = advancedHudEnabledNav;
    if (advancedHudLabels != null) result.advancedHudLabels = advancedHudLabels;
    if (coursePrediction != null) result.coursePrediction = coursePrediction;
    if (ifcsWindCompensation != null)
      result.ifcsWindCompensation = ifcsWindCompensation;
    if (ifcsGSafeDisabledByBoost != null)
      result.ifcsGSafeDisabledByBoost = ifcsGSafeDisabledByBoost;
    if (ifcsCommandBehaviour != null)
      result.ifcsCommandBehaviour = ifcsCommandBehaviour;
    if (flightLightAmplification != null)
      result.flightLightAmplification = flightLightAmplification;
    return result;
  }

  VehicleFlightSettings._();

  factory VehicleFlightSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlightSettings()..mergeFromBuffer(data, registry);
  factory VehicleFlightSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlightSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleFlightSettings',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleFlightSettings.$_createMessage)
    ..aOM<Availability>(1, _omitFieldNames ? '' : 'ifcsCoupled',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(2, _omitFieldNames ? '' : 'ifcsEsp',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(3, _omitFieldNames ? '' : 'ifcsGravityCompensation',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(4, _omitFieldNames ? '' : 'ifcsGSafe',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(5, _omitFieldNames ? '' : 'ifcsCruiseMode',
        subBuilder: Availability.$_createMessage)
    ..aOB(6, _omitFieldNames ? '' : 'ifcsSpacebreakEnablesBoost')
    ..aOM<Availability>(7, _omitFieldNames ? '' : 'ifcsSpeedLimiter',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(8, _omitFieldNames ? '' : 'ifcsProximityAssist',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(9, _omitFieldNames ? '' : 'ifcsProximityAssistLanding',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(10, _omitFieldNames ? '' : 'ifcsStability',
        subBuilder: Availability.$_createMessage)
    ..aOM<Availability>(11, _omitFieldNames ? '' : 'ifcsCore',
        subBuilder: Availability.$_createMessage)
    ..aOB(12, _omitFieldNames ? '' : 'advancedHudEnabledScm')
    ..aOB(13, _omitFieldNames ? '' : 'advancedHudEnabledNav')
    ..aOB(14, _omitFieldNames ? '' : 'advancedHudLabels')
    ..aOB(15, _omitFieldNames ? '' : 'coursePrediction')
    ..aOM<Availability>(16, _omitFieldNames ? '' : 'ifcsWindCompensation',
        subBuilder: Availability.$_createMessage)
    ..aOB(17, _omitFieldNames ? '' : 'ifcsGSafeDisabledByBoost')
    ..aOM<Availability>(18, _omitFieldNames ? '' : 'ifcsCommandBehaviour',
        subBuilder: Availability.$_createMessage)
    ..aOB(19, _omitFieldNames ? '' : 'flightLightAmplification')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlightSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlightSettings copyWith(
          void Function(VehicleFlightSettings) updates) =>
      super.copyWith((message) => updates(message as VehicleFlightSettings))
          as VehicleFlightSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VehicleFlightSettings() / VehicleFlightSettings.new instead')
  static VehicleFlightSettings create() => VehicleFlightSettings._();
  static $pb.GeneratedMessage $_createMessage() => VehicleFlightSettings._();
  @$core.override
  VehicleFlightSettings createEmptyInstance() => VehicleFlightSettings._();
  @$core.pragma('dart2js:noInline')
  static VehicleFlightSettings getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VehicleFlightSettings>(
          VehicleFlightSettings.$_createMessage);
  static VehicleFlightSettings? _defaultInstance;

  @$pb.TagNumber(1)
  Availability get ifcsCoupled => $_getN(0);
  @$pb.TagNumber(1)
  set ifcsCoupled(Availability value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasIfcsCoupled() => $_has(0);
  @$pb.TagNumber(1)
  void clearIfcsCoupled() => $_clearField(1);
  @$pb.TagNumber(1)
  Availability ensureIfcsCoupled() => $_ensure(0);

  @$pb.TagNumber(2)
  Availability get ifcsEsp => $_getN(1);
  @$pb.TagNumber(2)
  set ifcsEsp(Availability value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasIfcsEsp() => $_has(1);
  @$pb.TagNumber(2)
  void clearIfcsEsp() => $_clearField(2);
  @$pb.TagNumber(2)
  Availability ensureIfcsEsp() => $_ensure(1);

  @$pb.TagNumber(3)
  Availability get ifcsGravityCompensation => $_getN(2);
  @$pb.TagNumber(3)
  set ifcsGravityCompensation(Availability value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasIfcsGravityCompensation() => $_has(2);
  @$pb.TagNumber(3)
  void clearIfcsGravityCompensation() => $_clearField(3);
  @$pb.TagNumber(3)
  Availability ensureIfcsGravityCompensation() => $_ensure(2);

  @$pb.TagNumber(4)
  Availability get ifcsGSafe => $_getN(3);
  @$pb.TagNumber(4)
  set ifcsGSafe(Availability value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasIfcsGSafe() => $_has(3);
  @$pb.TagNumber(4)
  void clearIfcsGSafe() => $_clearField(4);
  @$pb.TagNumber(4)
  Availability ensureIfcsGSafe() => $_ensure(3);

  @$pb.TagNumber(5)
  Availability get ifcsCruiseMode => $_getN(4);
  @$pb.TagNumber(5)
  set ifcsCruiseMode(Availability value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasIfcsCruiseMode() => $_has(4);
  @$pb.TagNumber(5)
  void clearIfcsCruiseMode() => $_clearField(5);
  @$pb.TagNumber(5)
  Availability ensureIfcsCruiseMode() => $_ensure(4);

  @$pb.TagNumber(6)
  $core.bool get ifcsSpacebreakEnablesBoost => $_getBF(5);
  @$pb.TagNumber(6)
  set ifcsSpacebreakEnablesBoost($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIfcsSpacebreakEnablesBoost() => $_has(5);
  @$pb.TagNumber(6)
  void clearIfcsSpacebreakEnablesBoost() => $_clearField(6);

  @$pb.TagNumber(7)
  Availability get ifcsSpeedLimiter => $_getN(6);
  @$pb.TagNumber(7)
  set ifcsSpeedLimiter(Availability value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasIfcsSpeedLimiter() => $_has(6);
  @$pb.TagNumber(7)
  void clearIfcsSpeedLimiter() => $_clearField(7);
  @$pb.TagNumber(7)
  Availability ensureIfcsSpeedLimiter() => $_ensure(6);

  @$pb.TagNumber(8)
  Availability get ifcsProximityAssist => $_getN(7);
  @$pb.TagNumber(8)
  set ifcsProximityAssist(Availability value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasIfcsProximityAssist() => $_has(7);
  @$pb.TagNumber(8)
  void clearIfcsProximityAssist() => $_clearField(8);
  @$pb.TagNumber(8)
  Availability ensureIfcsProximityAssist() => $_ensure(7);

  @$pb.TagNumber(9)
  Availability get ifcsProximityAssistLanding => $_getN(8);
  @$pb.TagNumber(9)
  set ifcsProximityAssistLanding(Availability value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasIfcsProximityAssistLanding() => $_has(8);
  @$pb.TagNumber(9)
  void clearIfcsProximityAssistLanding() => $_clearField(9);
  @$pb.TagNumber(9)
  Availability ensureIfcsProximityAssistLanding() => $_ensure(8);

  @$pb.TagNumber(10)
  Availability get ifcsStability => $_getN(9);
  @$pb.TagNumber(10)
  set ifcsStability(Availability value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasIfcsStability() => $_has(9);
  @$pb.TagNumber(10)
  void clearIfcsStability() => $_clearField(10);
  @$pb.TagNumber(10)
  Availability ensureIfcsStability() => $_ensure(9);

  @$pb.TagNumber(11)
  Availability get ifcsCore => $_getN(10);
  @$pb.TagNumber(11)
  set ifcsCore(Availability value) => $_setField(11, value);
  @$pb.TagNumber(11)
  $core.bool hasIfcsCore() => $_has(10);
  @$pb.TagNumber(11)
  void clearIfcsCore() => $_clearField(11);
  @$pb.TagNumber(11)
  Availability ensureIfcsCore() => $_ensure(10);

  @$pb.TagNumber(12)
  $core.bool get advancedHudEnabledScm => $_getBF(11);
  @$pb.TagNumber(12)
  set advancedHudEnabledScm($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasAdvancedHudEnabledScm() => $_has(11);
  @$pb.TagNumber(12)
  void clearAdvancedHudEnabledScm() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get advancedHudEnabledNav => $_getBF(12);
  @$pb.TagNumber(13)
  set advancedHudEnabledNav($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasAdvancedHudEnabledNav() => $_has(12);
  @$pb.TagNumber(13)
  void clearAdvancedHudEnabledNav() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get advancedHudLabels => $_getBF(13);
  @$pb.TagNumber(14)
  set advancedHudLabels($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasAdvancedHudLabels() => $_has(13);
  @$pb.TagNumber(14)
  void clearAdvancedHudLabels() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.bool get coursePrediction => $_getBF(14);
  @$pb.TagNumber(15)
  set coursePrediction($core.bool value) => $_setBool(14, value);
  @$pb.TagNumber(15)
  $core.bool hasCoursePrediction() => $_has(14);
  @$pb.TagNumber(15)
  void clearCoursePrediction() => $_clearField(15);

  @$pb.TagNumber(16)
  Availability get ifcsWindCompensation => $_getN(15);
  @$pb.TagNumber(16)
  set ifcsWindCompensation(Availability value) => $_setField(16, value);
  @$pb.TagNumber(16)
  $core.bool hasIfcsWindCompensation() => $_has(15);
  @$pb.TagNumber(16)
  void clearIfcsWindCompensation() => $_clearField(16);
  @$pb.TagNumber(16)
  Availability ensureIfcsWindCompensation() => $_ensure(15);

  @$pb.TagNumber(17)
  $core.bool get ifcsGSafeDisabledByBoost => $_getBF(16);
  @$pb.TagNumber(17)
  set ifcsGSafeDisabledByBoost($core.bool value) => $_setBool(16, value);
  @$pb.TagNumber(17)
  $core.bool hasIfcsGSafeDisabledByBoost() => $_has(16);
  @$pb.TagNumber(17)
  void clearIfcsGSafeDisabledByBoost() => $_clearField(17);

  @$pb.TagNumber(18)
  Availability get ifcsCommandBehaviour => $_getN(17);
  @$pb.TagNumber(18)
  set ifcsCommandBehaviour(Availability value) => $_setField(18, value);
  @$pb.TagNumber(18)
  $core.bool hasIfcsCommandBehaviour() => $_has(17);
  @$pb.TagNumber(18)
  void clearIfcsCommandBehaviour() => $_clearField(18);
  @$pb.TagNumber(18)
  Availability ensureIfcsCommandBehaviour() => $_ensure(17);

  @$pb.TagNumber(19)
  $core.bool get flightLightAmplification => $_getBF(18);
  @$pb.TagNumber(19)
  set flightLightAmplification($core.bool value) => $_setBool(18, value);
  @$pb.TagNumber(19)
  $core.bool hasFlightLightAmplification() => $_has(18);
  @$pb.TagNumber(19)
  void clearFlightLightAmplification() => $_clearField(19);
}

class Availability extends $pb.GeneratedMessage {
  factory Availability({
    $core.bool? enabled,
    $core.bool? active,
  }) {
    final result = Availability._();
    if (enabled != null) result.enabled = enabled;
    if (active != null) result.active = active;
    return result;
  }

  Availability._();

  factory Availability.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Availability()..mergeFromBuffer(data, registry);
  factory Availability.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Availability()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Availability',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: Availability.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'enabled')
    ..aOB(2, _omitFieldNames ? '' : 'active')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Availability clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Availability copyWith(void Function(Availability) updates) =>
      super.copyWith((message) => updates(message as Availability))
          as Availability;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Availability() / Availability.new instead')
  static Availability create() => Availability._();
  static $pb.GeneratedMessage $_createMessage() => Availability._();
  @$core.override
  Availability createEmptyInstance() => Availability._();
  @$core.pragma('dart2js:noInline')
  static Availability getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Availability>(
          Availability.$_createMessage);
  static Availability? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get enabled => $_getBF(0);
  @$pb.TagNumber(1)
  set enabled($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEnabled() => $_has(0);
  @$pb.TagNumber(1)
  void clearEnabled() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get active => $_getBF(1);
  @$pb.TagNumber(2)
  set active($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasActive() => $_has(1);
  @$pb.TagNumber(2)
  void clearActive() => $_clearField(2);
}

class VehicleFlightInstruments extends $pb.GeneratedMessage {
  factory VehicleFlightInstruments({
    $core.double? speed,
    $core.double? hydrogenFuel,
    $core.double? quantumFuel,
    Gauge? gMeter,
    VehicleThrusterBoost? boost,
    $core.double? altitude,
    $core.double? radarAltitude,
    $core.double? verticalSpeedIndicator,
    $core.double? atmosphericDensity,
  }) {
    final result = VehicleFlightInstruments._();
    if (speed != null) result.speed = speed;
    if (hydrogenFuel != null) result.hydrogenFuel = hydrogenFuel;
    if (quantumFuel != null) result.quantumFuel = quantumFuel;
    if (gMeter != null) result.gMeter = gMeter;
    if (boost != null) result.boost = boost;
    if (altitude != null) result.altitude = altitude;
    if (radarAltitude != null) result.radarAltitude = radarAltitude;
    if (verticalSpeedIndicator != null)
      result.verticalSpeedIndicator = verticalSpeedIndicator;
    if (atmosphericDensity != null)
      result.atmosphericDensity = atmosphericDensity;
    return result;
  }

  VehicleFlightInstruments._();

  factory VehicleFlightInstruments.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlightInstruments()..mergeFromBuffer(data, registry);
  factory VehicleFlightInstruments.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleFlightInstruments()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleFlightInstruments',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleFlightInstruments.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'speed', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'hydrogenFuel',
        fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'quantumFuel', fieldType: $pb.PbFieldType.OF)
    ..aOM<Gauge>(4, _omitFieldNames ? '' : 'gMeter',
        subBuilder: Gauge.$_createMessage)
    ..aOM<VehicleThrusterBoost>(5, _omitFieldNames ? '' : 'boost',
        subBuilder: VehicleThrusterBoost.$_createMessage)
    ..aD(6, _omitFieldNames ? '' : 'altitude', fieldType: $pb.PbFieldType.OF)
    ..aD(7, _omitFieldNames ? '' : 'radarAltitude',
        fieldType: $pb.PbFieldType.OF)
    ..aD(8, _omitFieldNames ? '' : 'verticalSpeedIndicator',
        fieldType: $pb.PbFieldType.OF)
    ..aD(9, _omitFieldNames ? '' : 'atmosphericDensity',
        fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlightInstruments clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleFlightInstruments copyWith(
          void Function(VehicleFlightInstruments) updates) =>
      super.copyWith((message) => updates(message as VehicleFlightInstruments))
          as VehicleFlightInstruments;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VehicleFlightInstruments() / VehicleFlightInstruments.new instead')
  static VehicleFlightInstruments create() => VehicleFlightInstruments._();
  static $pb.GeneratedMessage $_createMessage() => VehicleFlightInstruments._();
  @$core.override
  VehicleFlightInstruments createEmptyInstance() =>
      VehicleFlightInstruments._();
  @$core.pragma('dart2js:noInline')
  static VehicleFlightInstruments getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VehicleFlightInstruments>(
          VehicleFlightInstruments.$_createMessage);
  static VehicleFlightInstruments? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get speed => $_getN(0);
  @$pb.TagNumber(1)
  set speed($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSpeed() => $_has(0);
  @$pb.TagNumber(1)
  void clearSpeed() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get hydrogenFuel => $_getN(1);
  @$pb.TagNumber(2)
  set hydrogenFuel($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasHydrogenFuel() => $_has(1);
  @$pb.TagNumber(2)
  void clearHydrogenFuel() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get quantumFuel => $_getN(2);
  @$pb.TagNumber(3)
  set quantumFuel($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQuantumFuel() => $_has(2);
  @$pb.TagNumber(3)
  void clearQuantumFuel() => $_clearField(3);

  @$pb.TagNumber(4)
  Gauge get gMeter => $_getN(3);
  @$pb.TagNumber(4)
  set gMeter(Gauge value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasGMeter() => $_has(3);
  @$pb.TagNumber(4)
  void clearGMeter() => $_clearField(4);
  @$pb.TagNumber(4)
  Gauge ensureGMeter() => $_ensure(3);

  @$pb.TagNumber(5)
  VehicleThrusterBoost get boost => $_getN(4);
  @$pb.TagNumber(5)
  set boost(VehicleThrusterBoost value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasBoost() => $_has(4);
  @$pb.TagNumber(5)
  void clearBoost() => $_clearField(5);
  @$pb.TagNumber(5)
  VehicleThrusterBoost ensureBoost() => $_ensure(4);

  @$pb.TagNumber(6)
  $core.double get altitude => $_getN(5);
  @$pb.TagNumber(6)
  set altitude($core.double value) => $_setFloat(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAltitude() => $_has(5);
  @$pb.TagNumber(6)
  void clearAltitude() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.double get radarAltitude => $_getN(6);
  @$pb.TagNumber(7)
  set radarAltitude($core.double value) => $_setFloat(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRadarAltitude() => $_has(6);
  @$pb.TagNumber(7)
  void clearRadarAltitude() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.double get verticalSpeedIndicator => $_getN(7);
  @$pb.TagNumber(8)
  set verticalSpeedIndicator($core.double value) => $_setFloat(7, value);
  @$pb.TagNumber(8)
  $core.bool hasVerticalSpeedIndicator() => $_has(7);
  @$pb.TagNumber(8)
  void clearVerticalSpeedIndicator() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.double get atmosphericDensity => $_getN(8);
  @$pb.TagNumber(9)
  set atmosphericDensity($core.double value) => $_setFloat(8, value);
  @$pb.TagNumber(9)
  $core.bool hasAtmosphericDensity() => $_has(8);
  @$pb.TagNumber(9)
  void clearAtmosphericDensity() => $_clearField(9);
}

class VehicleThrusterBoost extends $pb.GeneratedMessage {
  factory VehicleThrusterBoost({
    $core.bool? engaged,
    $core.double? output,
    $core.double? reserves,
    $core.bool? critical,
  }) {
    final result = VehicleThrusterBoost._();
    if (engaged != null) result.engaged = engaged;
    if (output != null) result.output = output;
    if (reserves != null) result.reserves = reserves;
    if (critical != null) result.critical = critical;
    return result;
  }

  VehicleThrusterBoost._();

  factory VehicleThrusterBoost.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleThrusterBoost()..mergeFromBuffer(data, registry);
  factory VehicleThrusterBoost.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleThrusterBoost()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleThrusterBoost',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleThrusterBoost.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'engaged')
    ..aD(2, _omitFieldNames ? '' : 'output', fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'reserves', fieldType: $pb.PbFieldType.OF)
    ..aOB(4, _omitFieldNames ? '' : 'critical')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleThrusterBoost clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleThrusterBoost copyWith(void Function(VehicleThrusterBoost) updates) =>
      super.copyWith((message) => updates(message as VehicleThrusterBoost))
          as VehicleThrusterBoost;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VehicleThrusterBoost() / VehicleThrusterBoost.new instead')
  static VehicleThrusterBoost create() => VehicleThrusterBoost._();
  static $pb.GeneratedMessage $_createMessage() => VehicleThrusterBoost._();
  @$core.override
  VehicleThrusterBoost createEmptyInstance() => VehicleThrusterBoost._();
  @$core.pragma('dart2js:noInline')
  static VehicleThrusterBoost getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VehicleThrusterBoost>(
          VehicleThrusterBoost.$_createMessage);
  static VehicleThrusterBoost? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get engaged => $_getBF(0);
  @$pb.TagNumber(1)
  set engaged($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEngaged() => $_has(0);
  @$pb.TagNumber(1)
  void clearEngaged() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get output => $_getN(1);
  @$pb.TagNumber(2)
  set output($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOutput() => $_has(1);
  @$pb.TagNumber(2)
  void clearOutput() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get reserves => $_getN(2);
  @$pb.TagNumber(3)
  set reserves($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReserves() => $_has(2);
  @$pb.TagNumber(3)
  void clearReserves() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get critical => $_getBF(3);
  @$pb.TagNumber(4)
  set critical($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCritical() => $_has(3);
  @$pb.TagNumber(4)
  void clearCritical() => $_clearField(4);
}

class Gauge extends $pb.GeneratedMessage {
  factory Gauge({
    $core.double? current,
    $core.double? max,
  }) {
    final result = Gauge._();
    if (current != null) result.current = current;
    if (max != null) result.max = max;
    return result;
  }

  Gauge._();

  factory Gauge.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Gauge()..mergeFromBuffer(data, registry);
  factory Gauge.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Gauge()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Gauge',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: Gauge.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'current', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'max', fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Gauge clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Gauge copyWith(void Function(Gauge) updates) =>
      super.copyWith((message) => updates(message as Gauge)) as Gauge;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Gauge() / Gauge.new instead')
  static Gauge create() => Gauge._();
  static $pb.GeneratedMessage $_createMessage() => Gauge._();
  @$core.override
  Gauge createEmptyInstance() => Gauge._();
  @$core.pragma('dart2js:noInline')
  static Gauge getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Gauge>(Gauge.$_createMessage);
  static Gauge? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get current => $_getN(0);
  @$pb.TagNumber(1)
  set current($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCurrent() => $_has(0);
  @$pb.TagNumber(1)
  void clearCurrent() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get max => $_getN(1);
  @$pb.TagNumber(2)
  set max($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMax() => $_has(1);
  @$pb.TagNumber(2)
  void clearMax() => $_clearField(2);
}

class VehicleShields extends $pb.GeneratedMessage {
  factory VehicleShields({
    $core.double? level,
    $core.Iterable<$core.double>? faces,
  }) {
    final result = VehicleShields._();
    if (level != null) result.level = level;
    if (faces != null) result.faces.addAll(faces);
    return result;
  }

  VehicleShields._();

  factory VehicleShields.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleShields()..mergeFromBuffer(data, registry);
  factory VehicleShields.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleShields()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleShields',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleShields.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'level', fieldType: $pb.PbFieldType.OF)
    ..p<$core.double>(2, _omitFieldNames ? '' : 'faces', $pb.PbFieldType.KF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleShields clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleShields copyWith(void Function(VehicleShields) updates) =>
      super.copyWith((message) => updates(message as VehicleShields))
          as VehicleShields;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehicleShields() / VehicleShields.new instead')
  static VehicleShields create() => VehicleShields._();
  static $pb.GeneratedMessage $_createMessage() => VehicleShields._();
  @$core.override
  VehicleShields createEmptyInstance() => VehicleShields._();
  @$core.pragma('dart2js:noInline')
  static VehicleShields getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VehicleShields>(
          VehicleShields.$_createMessage);
  static VehicleShields? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get level => $_getN(0);
  @$pb.TagNumber(1)
  set level($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLevel() => $_has(0);
  @$pb.TagNumber(1)
  void clearLevel() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.double> get faces => $_getList(1);
}

class LocationName extends $pb.GeneratedMessage {
  factory LocationName({
    $core.String? id,
    $core.String? displayName,
  }) {
    final result = LocationName._();
    if (id != null) result.id = id;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  LocationName._();

  factory LocationName.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LocationName()..mergeFromBuffer(data, registry);
  factory LocationName.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LocationName()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LocationName',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: LocationName.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LocationName clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LocationName copyWith(void Function(LocationName) updates) =>
      super.copyWith((message) => updates(message as LocationName))
          as LocationName;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LocationName() / LocationName.new instead')
  static LocationName create() => LocationName._();
  static $pb.GeneratedMessage $_createMessage() => LocationName._();
  @$core.override
  LocationName createEmptyInstance() => LocationName._();
  @$core.pragma('dart2js:noInline')
  static LocationName getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LocationName>(
          LocationName.$_createMessage);
  static LocationName? _defaultInstance;

  /// Stable, non-localized record name
  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  /// Localized UTF-8 name, as the player sees it
  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);
}

class VehicleQuantumTravel extends $pb.GeneratedMessage {
  factory VehicleQuantumTravel({
    QuantumTravelState? state,
    $core.double? spoolRatio,
    $core.double? calibrationRatio,
    LocationName? destination,
    $core.double? etaSeconds,
    $core.double? remainingDistanceM,
  }) {
    final result = VehicleQuantumTravel._();
    if (state != null) result.state = state;
    if (spoolRatio != null) result.spoolRatio = spoolRatio;
    if (calibrationRatio != null) result.calibrationRatio = calibrationRatio;
    if (destination != null) result.destination = destination;
    if (etaSeconds != null) result.etaSeconds = etaSeconds;
    if (remainingDistanceM != null)
      result.remainingDistanceM = remainingDistanceM;
    return result;
  }

  VehicleQuantumTravel._();

  factory VehicleQuantumTravel.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleQuantumTravel()..mergeFromBuffer(data, registry);
  factory VehicleQuantumTravel.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleQuantumTravel()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleQuantumTravel',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleQuantumTravel.$_createMessage)
    ..aE<QuantumTravelState>(1, _omitFieldNames ? '' : 'state',
        enumValues: QuantumTravelState.values)
    ..aD(2, _omitFieldNames ? '' : 'spoolRatio', fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'calibrationRatio',
        fieldType: $pb.PbFieldType.OF)
    ..aOM<LocationName>(4, _omitFieldNames ? '' : 'destination',
        subBuilder: LocationName.$_createMessage)
    ..aD(5, _omitFieldNames ? '' : 'etaSeconds', fieldType: $pb.PbFieldType.OF)
    ..aD(6, _omitFieldNames ? '' : 'remainingDistanceM')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleQuantumTravel clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleQuantumTravel copyWith(void Function(VehicleQuantumTravel) updates) =>
      super.copyWith((message) => updates(message as VehicleQuantumTravel))
          as VehicleQuantumTravel;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VehicleQuantumTravel() / VehicleQuantumTravel.new instead')
  static VehicleQuantumTravel create() => VehicleQuantumTravel._();
  static $pb.GeneratedMessage $_createMessage() => VehicleQuantumTravel._();
  @$core.override
  VehicleQuantumTravel createEmptyInstance() => VehicleQuantumTravel._();
  @$core.pragma('dart2js:noInline')
  static VehicleQuantumTravel getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VehicleQuantumTravel>(
          VehicleQuantumTravel.$_createMessage);
  static VehicleQuantumTravel? _defaultInstance;

  @$pb.TagNumber(1)
  QuantumTravelState get state => $_getN(0);
  @$pb.TagNumber(1)
  set state(QuantumTravelState value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  /// Spool progress (0.0-1.0)
  @$pb.TagNumber(2)
  $core.double get spoolRatio => $_getN(1);
  @$pb.TagNumber(2)
  set spoolRatio($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSpoolRatio() => $_has(1);
  @$pb.TagNumber(2)
  void clearSpoolRatio() => $_clearField(2);

  /// Calibration progress toward the target (0.0-1.0)
  @$pb.TagNumber(3)
  $core.double get calibrationRatio => $_getN(2);
  @$pb.TagNumber(3)
  set calibrationRatio($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCalibrationRatio() => $_has(2);
  @$pb.TagNumber(3)
  void clearCalibrationRatio() => $_clearField(3);

  /// Travel target, only set while aligning or traveling to a visible named location
  @$pb.TagNumber(4)
  LocationName get destination => $_getN(3);
  @$pb.TagNumber(4)
  set destination(LocationName value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasDestination() => $_has(3);
  @$pb.TagNumber(4)
  void clearDestination() => $_clearField(4);
  @$pb.TagNumber(4)
  LocationName ensureDestination() => $_ensure(3);

  /// Seconds until the planned arrival, only set while traveling. Clears early if the travel ends early.
  @$pb.TagNumber(5)
  $core.double get etaSeconds => $_getN(4);
  @$pb.TagNumber(5)
  set etaSeconds($core.double value) => $_setFloat(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEtaSeconds() => $_has(4);
  @$pb.TagNumber(5)
  void clearEtaSeconds() => $_clearField(5);

  /// Distance left along the travel path to the planned arrival, in meters. Same rules as eta_seconds.
  @$pb.TagNumber(6)
  $core.double get remainingDistanceM => $_getN(5);
  @$pb.TagNumber(6)
  set remainingDistanceM($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRemainingDistanceM() => $_has(5);
  @$pb.TagNumber(6)
  void clearRemainingDistanceM() => $_clearField(6);
}

class GameEvent extends $pb.GeneratedMessage {
  factory GameEvent({
    GameEvent_GameEventType? type,
  }) {
    final result = GameEvent._();
    if (type != null) result.type = type;
    return result;
  }

  GameEvent._();

  factory GameEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameEvent()..mergeFromBuffer(data, registry);
  factory GameEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GameEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: GameEvent.$_createMessage)
    ..aE<GameEvent_GameEventType>(1, _omitFieldNames ? '' : 'type',
        enumValues: GameEvent_GameEventType.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameEvent copyWith(void Function(GameEvent) updates) =>
      super.copyWith((message) => updates(message as GameEvent)) as GameEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GameEvent() / GameEvent.new instead')
  static GameEvent create() => GameEvent._();
  static $pb.GeneratedMessage $_createMessage() => GameEvent._();
  @$core.override
  GameEvent createEmptyInstance() => GameEvent._();
  @$core.pragma('dart2js:noInline')
  static GameEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GameEvent>(GameEvent.$_createMessage);
  static GameEvent? _defaultInstance;

  @$pb.TagNumber(1)
  GameEvent_GameEventType get type => $_getN(0);
  @$pb.TagNumber(1)
  set type(GameEvent_GameEventType value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);
}

class EventsFrame extends $pb.GeneratedMessage {
  factory EventsFrame({
    $core.Iterable<GameEvent>? events,
  }) {
    final result = EventsFrame._();
    if (events != null) result.events.addAll(events);
    return result;
  }

  EventsFrame._();

  factory EventsFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventsFrame()..mergeFromBuffer(data, registry);
  factory EventsFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EventsFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EventsFrame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: EventsFrame.$_createMessage)
    ..pPM<GameEvent>(1, _omitFieldNames ? '' : 'events',
        subBuilder: GameEvent.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventsFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EventsFrame copyWith(void Function(EventsFrame) updates) =>
      super.copyWith((message) => updates(message as EventsFrame))
          as EventsFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EventsFrame() / EventsFrame.new instead')
  static EventsFrame create() => EventsFrame._();
  static $pb.GeneratedMessage $_createMessage() => EventsFrame._();
  @$core.override
  EventsFrame createEmptyInstance() => EventsFrame._();
  @$core.pragma('dart2js:noInline')
  static EventsFrame getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EventsFrame>(
          EventsFrame.$_createMessage);
  static EventsFrame? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<GameEvent> get events => $_getList(0);
}

class ActorLocation extends $pb.GeneratedMessage {
  factory ActorLocation({
    $core.Iterable<LocationName>? hierarchy,
    LocationName? jurisdiction,
    $core.bool? armisticeZone,
  }) {
    final result = ActorLocation._();
    if (hierarchy != null) result.hierarchy.addAll(hierarchy);
    if (jurisdiction != null) result.jurisdiction = jurisdiction;
    if (armisticeZone != null) result.armisticeZone = armisticeZone;
    return result;
  }

  ActorLocation._();

  factory ActorLocation.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorLocation()..mergeFromBuffer(data, registry);
  factory ActorLocation.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorLocation()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActorLocation',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ActorLocation.$_createMessage)
    ..pPM<LocationName>(1, _omitFieldNames ? '' : 'hierarchy',
        subBuilder: LocationName.$_createMessage)
    ..aOM<LocationName>(2, _omitFieldNames ? '' : 'jurisdiction',
        subBuilder: LocationName.$_createMessage)
    ..aOB(3, _omitFieldNames ? '' : 'armisticeZone')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorLocation clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorLocation copyWith(void Function(ActorLocation) updates) =>
      super.copyWith((message) => updates(message as ActorLocation))
          as ActorLocation;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActorLocation() / ActorLocation.new instead')
  static ActorLocation create() => ActorLocation._();
  static $pb.GeneratedMessage $_createMessage() => ActorLocation._();
  @$core.override
  ActorLocation createEmptyInstance() => ActorLocation._();
  @$core.pragma('dart2js:noInline')
  static ActorLocation getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActorLocation>(
          ActorLocation.$_createMessage);
  static ActorLocation? _defaultInstance;

  /// Outermost first (system, planet, moon, then the local location). Empty while the location is unknown.
  @$pb.TagNumber(1)
  $pb.PbList<LocationName> get hierarchy => $_getList(0);

  /// Law jurisdiction the player is in, as the HUD names it. Not set outside any jurisdiction.
  @$pb.TagNumber(2)
  LocationName get jurisdiction => $_getN(1);
  @$pb.TagNumber(2)
  set jurisdiction(LocationName value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasJurisdiction() => $_has(1);
  @$pb.TagNumber(2)
  void clearJurisdiction() => $_clearField(2);
  @$pb.TagNumber(2)
  LocationName ensureJurisdiction() => $_ensure(1);

  /// True while the player is inside an armistice zone
  @$pb.TagNumber(3)
  $core.bool get armisticeZone => $_getBF(2);
  @$pb.TagNumber(3)
  set armisticeZone($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasArmisticeZone() => $_has(2);
  @$pb.TagNumber(3)
  void clearArmisticeZone() => $_clearField(3);
}

class ActorVitals extends $pb.GeneratedMessage {
  factory ActorVitals({
    Gauge? health,
    Gauge? oxygen,
    Gauge? hunger,
    Gauge? thirst,
    Gauge? bodyTemperature,
    $core.double? heartRate,
    $core.double? gravity,
    $core.double? pressure,
    $core.int? intoxicationLevel,
  }) {
    final result = ActorVitals._();
    if (health != null) result.health = health;
    if (oxygen != null) result.oxygen = oxygen;
    if (hunger != null) result.hunger = hunger;
    if (thirst != null) result.thirst = thirst;
    if (bodyTemperature != null) result.bodyTemperature = bodyTemperature;
    if (heartRate != null) result.heartRate = heartRate;
    if (gravity != null) result.gravity = gravity;
    if (pressure != null) result.pressure = pressure;
    if (intoxicationLevel != null) result.intoxicationLevel = intoxicationLevel;
    return result;
  }

  ActorVitals._();

  factory ActorVitals.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorVitals()..mergeFromBuffer(data, registry);
  factory ActorVitals.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorVitals()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActorVitals',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ActorVitals.$_createMessage)
    ..aOM<Gauge>(1, _omitFieldNames ? '' : 'health',
        subBuilder: Gauge.$_createMessage)
    ..aOM<Gauge>(2, _omitFieldNames ? '' : 'oxygen',
        subBuilder: Gauge.$_createMessage)
    ..aOM<Gauge>(3, _omitFieldNames ? '' : 'hunger',
        subBuilder: Gauge.$_createMessage)
    ..aOM<Gauge>(4, _omitFieldNames ? '' : 'thirst',
        subBuilder: Gauge.$_createMessage)
    ..aOM<Gauge>(5, _omitFieldNames ? '' : 'bodyTemperature',
        subBuilder: Gauge.$_createMessage)
    ..aD(7, _omitFieldNames ? '' : 'heartRate', fieldType: $pb.PbFieldType.OF)
    ..aD(8, _omitFieldNames ? '' : 'gravity', fieldType: $pb.PbFieldType.OF)
    ..aD(9, _omitFieldNames ? '' : 'pressure', fieldType: $pb.PbFieldType.OF)
    ..aI(10, _omitFieldNames ? '' : 'intoxicationLevel')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorVitals clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorVitals copyWith(void Function(ActorVitals) updates) =>
      super.copyWith((message) => updates(message as ActorVitals))
          as ActorVitals;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActorVitals() / ActorVitals.new instead')
  static ActorVitals create() => ActorVitals._();
  static $pb.GeneratedMessage $_createMessage() => ActorVitals._();
  @$core.override
  ActorVitals createEmptyInstance() => ActorVitals._();
  @$core.pragma('dart2js:noInline')
  static ActorVitals getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActorVitals>(
          ActorVitals.$_createMessage);
  static ActorVitals? _defaultInstance;

  /// Overall health pool
  @$pb.TagNumber(1)
  Gauge get health => $_getN(0);
  @$pb.TagNumber(1)
  set health(Gauge value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasHealth() => $_has(0);
  @$pb.TagNumber(1)
  void clearHealth() => $_clearField(1);
  @$pb.TagNumber(1)
  Gauge ensureHealth() => $_ensure(0);

  /// Blood oxygen saturation level
  @$pb.TagNumber(2)
  Gauge get oxygen => $_getN(1);
  @$pb.TagNumber(2)
  set oxygen(Gauge value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasOxygen() => $_has(1);
  @$pb.TagNumber(2)
  void clearOxygen() => $_clearField(2);
  @$pb.TagNumber(2)
  Gauge ensureOxygen() => $_ensure(1);

  /// Hunger level (decreases over time, replenished by eating)
  @$pb.TagNumber(3)
  Gauge get hunger => $_getN(2);
  @$pb.TagNumber(3)
  set hunger(Gauge value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasHunger() => $_has(2);
  @$pb.TagNumber(3)
  void clearHunger() => $_clearField(3);
  @$pb.TagNumber(3)
  Gauge ensureHunger() => $_ensure(2);

  /// Hydration level (decreases over time, replenished by drinking)
  @$pb.TagNumber(4)
  Gauge get thirst => $_getN(3);
  @$pb.TagNumber(4)
  set thirst(Gauge value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasThirst() => $_has(3);
  @$pb.TagNumber(4)
  void clearThirst() => $_clearField(4);
  @$pb.TagNumber(4)
  Gauge ensureThirst() => $_ensure(3);

  /// Core body temperature in degrees Celsius
  @$pb.TagNumber(5)
  Gauge get bodyTemperature => $_getN(4);
  @$pb.TagNumber(5)
  set bodyTemperature(Gauge value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasBodyTemperature() => $_has(4);
  @$pb.TagNumber(5)
  void clearBodyTemperature() => $_clearField(5);
  @$pb.TagNumber(5)
  Gauge ensureBodyTemperature() => $_ensure(4);

  /// Heart rate in beats per minute
  @$pb.TagNumber(7)
  $core.double get heartRate => $_getN(5);
  @$pb.TagNumber(7)
  set heartRate($core.double value) => $_setFloat(5, value);
  @$pb.TagNumber(7)
  $core.bool hasHeartRate() => $_has(5);
  @$pb.TagNumber(7)
  void clearHeartRate() => $_clearField(7);

  /// Local gravitational acceleration in G (1.0 = Earth standard gravity)
  @$pb.TagNumber(8)
  $core.double get gravity => $_getN(6);
  @$pb.TagNumber(8)
  set gravity($core.double value) => $_setFloat(6, value);
  @$pb.TagNumber(8)
  $core.bool hasGravity() => $_has(6);
  @$pb.TagNumber(8)
  void clearGravity() => $_clearField(8);

  /// Atmospheric pressure surrounding the player in atmospheres
  @$pb.TagNumber(9)
  $core.double get pressure => $_getN(7);
  @$pb.TagNumber(9)
  set pressure($core.double value) => $_setFloat(7, value);
  @$pb.TagNumber(9)
  $core.bool hasPressure() => $_has(7);
  @$pb.TagNumber(9)
  void clearPressure() => $_clearField(9);

  /// Drug intoxication level: 0 = sober, 1 = mildly intoxicated, 2 = intoxicated, 3 = overdosed
  @$pb.TagNumber(10)
  $core.int get intoxicationLevel => $_getIZ(8);
  @$pb.TagNumber(10)
  set intoxicationLevel($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(10)
  $core.bool hasIntoxicationLevel() => $_has(8);
  @$pb.TagNumber(10)
  void clearIntoxicationLevel() => $_clearField(10);
}

class ActorEnvironment extends $pb.GeneratedMessage {
  factory ActorEnvironment({
    $core.double? externalTemperature,
    $core.double? ambientRadiationRate,
    $core.bool? breathableAtmosphere,
  }) {
    final result = ActorEnvironment._();
    if (externalTemperature != null)
      result.externalTemperature = externalTemperature;
    if (ambientRadiationRate != null)
      result.ambientRadiationRate = ambientRadiationRate;
    if (breathableAtmosphere != null)
      result.breathableAtmosphere = breathableAtmosphere;
    return result;
  }

  ActorEnvironment._();

  factory ActorEnvironment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorEnvironment()..mergeFromBuffer(data, registry);
  factory ActorEnvironment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorEnvironment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActorEnvironment',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ActorEnvironment.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'externalTemperature',
        fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'ambientRadiationRate',
        fieldType: $pb.PbFieldType.OF)
    ..aOB(3, _omitFieldNames ? '' : 'breathableAtmosphere')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorEnvironment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorEnvironment copyWith(void Function(ActorEnvironment) updates) =>
      super.copyWith((message) => updates(message as ActorEnvironment))
          as ActorEnvironment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActorEnvironment() / ActorEnvironment.new instead')
  static ActorEnvironment create() => ActorEnvironment._();
  static $pb.GeneratedMessage $_createMessage() => ActorEnvironment._();
  @$core.override
  ActorEnvironment createEmptyInstance() => ActorEnvironment._();
  @$core.pragma('dart2js:noInline')
  static ActorEnvironment getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActorEnvironment>(
          ActorEnvironment.$_createMessage);
  static ActorEnvironment? _defaultInstance;

  /// Apparent temperature outside the player's suit in degrees Celsius
  @$pb.TagNumber(1)
  $core.double get externalTemperature => $_getN(0);
  @$pb.TagNumber(1)
  set externalTemperature($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasExternalTemperature() => $_has(0);
  @$pb.TagNumber(1)
  void clearExternalTemperature() => $_clearField(1);

  /// Environmental radiation exposure rate at the player's position
  @$pb.TagNumber(2)
  $core.double get ambientRadiationRate => $_getN(1);
  @$pb.TagNumber(2)
  set ambientRadiationRate($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAmbientRadiationRate() => $_has(1);
  @$pb.TagNumber(2)
  void clearAmbientRadiationRate() => $_clearField(2);

  /// Whether the surrounding atmosphere is safe to breathe without a helmet
  @$pb.TagNumber(3)
  $core.bool get breathableAtmosphere => $_getBF(2);
  @$pb.TagNumber(3)
  set breathableAtmosphere($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBreathableAtmosphere() => $_has(2);
  @$pb.TagNumber(3)
  void clearBreathableAtmosphere() => $_clearField(3);
}

class ContractObjective extends $pb.GeneratedMessage {
  factory ContractObjective({
    $core.String? text,
  }) {
    final result = ContractObjective._();
    if (text != null) result.text = text;
    return result;
  }

  ContractObjective._();

  factory ContractObjective.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContractObjective()..mergeFromBuffer(data, registry);
  factory ContractObjective.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContractObjective()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ContractObjective',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ContractObjective.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContractObjective clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContractObjective copyWith(void Function(ContractObjective) updates) =>
      super.copyWith((message) => updates(message as ContractObjective))
          as ContractObjective;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ContractObjective() / ContractObjective.new instead')
  static ContractObjective create() => ContractObjective._();
  static $pb.GeneratedMessage $_createMessage() => ContractObjective._();
  @$core.override
  ContractObjective createEmptyInstance() => ContractObjective._();
  @$core.pragma('dart2js:noInline')
  static ContractObjective getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ContractObjective>(
          ContractObjective.$_createMessage);
  static ContractObjective? _defaultInstance;

  /// Localized objective text with its parameters filled in, without HUD markup (e.g. "Deliver 3/5 boxes to Area18")
  @$pb.TagNumber(1)
  $core.String get text => $_getSZ(0);
  @$pb.TagNumber(1)
  set text($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasText() => $_has(0);
  @$pb.TagNumber(1)
  void clearText() => $_clearField(1);
}

class ContractDetails extends $pb.GeneratedMessage {
  factory ContractDetails({
    $core.String? contractId,
    $core.String? title,
    $core.String? giverName,
    ContractObjective? currentObjective,
    $core.int? objectivesCompleted,
    $core.int? objectivesTotal,
    $fixnum.Int64? endsAtUnixMs,
  }) {
    final result = ContractDetails._();
    if (contractId != null) result.contractId = contractId;
    if (title != null) result.title = title;
    if (giverName != null) result.giverName = giverName;
    if (currentObjective != null) result.currentObjective = currentObjective;
    if (objectivesCompleted != null)
      result.objectivesCompleted = objectivesCompleted;
    if (objectivesTotal != null) result.objectivesTotal = objectivesTotal;
    if (endsAtUnixMs != null) result.endsAtUnixMs = endsAtUnixMs;
    return result;
  }

  ContractDetails._();

  factory ContractDetails.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContractDetails()..mergeFromBuffer(data, registry);
  factory ContractDetails.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ContractDetails()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ContractDetails',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ContractDetails.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'contractId')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'giverName')
    ..aOM<ContractObjective>(4, _omitFieldNames ? '' : 'currentObjective',
        subBuilder: ContractObjective.$_createMessage)
    ..aI(5, _omitFieldNames ? '' : 'objectivesCompleted',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(6, _omitFieldNames ? '' : 'objectivesTotal',
        fieldType: $pb.PbFieldType.OU3)
    ..aInt64(7, _omitFieldNames ? '' : 'endsAtUnixMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContractDetails clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ContractDetails copyWith(void Function(ContractDetails) updates) =>
      super.copyWith((message) => updates(message as ContractDetails))
          as ContractDetails;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ContractDetails() / ContractDetails.new instead')
  static ContractDetails create() => ContractDetails._();
  static $pb.GeneratedMessage $_createMessage() => ContractDetails._();
  @$core.override
  ContractDetails createEmptyInstance() => ContractDetails._();
  @$core.pragma('dart2js:noInline')
  static ContractDetails getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ContractDetails>(
          ContractDetails.$_createMessage);
  static ContractDetails? _defaultInstance;

  /// Contract definition id, stable across accepts of the same contract. Empty when the contract has none.
  @$pb.TagNumber(1)
  $core.String get contractId => $_getSZ(0);
  @$pb.TagNumber(1)
  set contractId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasContractId() => $_has(0);
  @$pb.TagNumber(1)
  void clearContractId() => $_clearField(1);

  /// Localized contract title, as the HUD shows it, without HUD markup
  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  /// Localized name of the contract giver, without HUD markup. Empty when the contract has none.
  @$pb.TagNumber(3)
  $core.String get giverName => $_getSZ(2);
  @$pb.TagNumber(3)
  set giverName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasGiverName() => $_has(2);
  @$pb.TagNumber(3)
  void clearGiverName() => $_clearField(3);

  /// Top objective of the HUD list: a visible root, primary before optional, then lowest display priority. Not set while no active objective is visible.
  @$pb.TagNumber(4)
  ContractObjective get currentObjective => $_getN(3);
  @$pb.TagNumber(4)
  set currentObjective(ContractObjective value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasCurrentObjective() => $_has(3);
  @$pb.TagNumber(4)
  void clearCurrentObjective() => $_clearField(4);
  @$pb.TagNumber(4)
  ContractObjective ensureCurrentObjective() => $_ensure(3);

  /// Visible objectives that are completed
  @$pb.TagNumber(5)
  $core.int get objectivesCompleted => $_getIZ(4);
  @$pb.TagNumber(5)
  set objectivesCompleted($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasObjectivesCompleted() => $_has(4);
  @$pb.TagNumber(5)
  void clearObjectivesCompleted() => $_clearField(5);

  /// Visible objectives that are active or completed
  @$pb.TagNumber(6)
  $core.int get objectivesTotal => $_getIZ(5);
  @$pb.TagNumber(6)
  set objectivesTotal($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasObjectivesTotal() => $_has(5);
  @$pb.TagNumber(6)
  void clearObjectivesTotal() => $_clearField(6);

  /// When the contract times out, in UTC milliseconds since the Unix epoch. Not set when the contract has no time limit.
  @$pb.TagNumber(7)
  $fixnum.Int64 get endsAtUnixMs => $_getI64(6);
  @$pb.TagNumber(7)
  set endsAtUnixMs($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasEndsAtUnixMs() => $_has(6);
  @$pb.TagNumber(7)
  void clearEndsAtUnixMs() => $_clearField(7);
}

class ActorContract extends $pb.GeneratedMessage {
  factory ActorContract({
    $core.int? revision,
    ContractDetails? details,
  }) {
    final result = ActorContract._();
    if (revision != null) result.revision = revision;
    if (details != null) result.details = details;
    return result;
  }

  ActorContract._();

  factory ActorContract.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorContract()..mergeFromBuffer(data, registry);
  factory ActorContract.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorContract()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActorContract',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ActorContract.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'revision', fieldType: $pb.PbFieldType.OU3)
    ..aOM<ContractDetails>(2, _omitFieldNames ? '' : 'details',
        subBuilder: ContractDetails.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorContract clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorContract copyWith(void Function(ActorContract) updates) =>
      super.copyWith((message) => updates(message as ActorContract))
          as ActorContract;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActorContract() / ActorContract.new instead')
  static ActorContract create() => ActorContract._();
  static $pb.GeneratedMessage $_createMessage() => ActorContract._();
  @$core.override
  ActorContract createEmptyInstance() => ActorContract._();
  @$core.pragma('dart2js:noInline')
  static ActorContract getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ActorContract>(
          ActorContract.$_createMessage);
  static ActorContract? _defaultInstance;

  /// Changes whenever any value in details changes
  @$pb.TagNumber(1)
  $core.int get revision => $_getIZ(0);
  @$pb.TagNumber(1)
  set revision($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRevision() => $_has(0);
  @$pb.TagNumber(1)
  void clearRevision() => $_clearField(1);

  /// Sent once per revision to each client, in the first frame of that revision or shortly after. Otherwise unset: keep the last details received.
  @$pb.TagNumber(2)
  ContractDetails get details => $_getN(1);
  @$pb.TagNumber(2)
  set details(ContractDetails value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasDetails() => $_has(1);
  @$pb.TagNumber(2)
  void clearDetails() => $_clearField(2);
  @$pb.TagNumber(2)
  ContractDetails ensureDetails() => $_ensure(1);
}

class ActorState extends $pb.GeneratedMessage {
  factory ActorState({
    $core.int? locomotion,
    $core.int? crewRole,
    $core.String? seatName,
    $fixnum.Int64? uecBalance,
    $core.int? operatorMode,
    ActorLocation? location,
    ActorContract? trackedContract,
    $core.int? crimeStat,
    $core.String? playerName,
  }) {
    final result = ActorState._();
    if (locomotion != null) result.locomotion = locomotion;
    if (crewRole != null) result.crewRole = crewRole;
    if (seatName != null) result.seatName = seatName;
    if (uecBalance != null) result.uecBalance = uecBalance;
    if (operatorMode != null) result.operatorMode = operatorMode;
    if (location != null) result.location = location;
    if (trackedContract != null) result.trackedContract = trackedContract;
    if (crimeStat != null) result.crimeStat = crimeStat;
    if (playerName != null) result.playerName = playerName;
    return result;
  }

  ActorState._();

  factory ActorState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorState()..mergeFromBuffer(data, registry);
  factory ActorState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActorState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ActorState.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'locomotion')
    ..aI(2, _omitFieldNames ? '' : 'crewRole')
    ..aOS(3, _omitFieldNames ? '' : 'seatName')
    ..aInt64(4, _omitFieldNames ? '' : 'uecBalance')
    ..aI(5, _omitFieldNames ? '' : 'operatorMode')
    ..aOM<ActorLocation>(6, _omitFieldNames ? '' : 'location',
        subBuilder: ActorLocation.$_createMessage)
    ..aOM<ActorContract>(7, _omitFieldNames ? '' : 'trackedContract',
        subBuilder: ActorContract.$_createMessage)
    ..aI(8, _omitFieldNames ? '' : 'crimeStat', fieldType: $pb.PbFieldType.OU3)
    ..aOS(9, _omitFieldNames ? '' : 'playerName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorState copyWith(void Function(ActorState) updates) =>
      super.copyWith((message) => updates(message as ActorState)) as ActorState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActorState() / ActorState.new instead')
  static ActorState create() => ActorState._();
  static $pb.GeneratedMessage $_createMessage() => ActorState._();
  @$core.override
  ActorState createEmptyInstance() => ActorState._();
  @$core.pragma('dart2js:noInline')
  static ActorState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ActorState>(ActorState.$_createMessage);
  static ActorState? _defaultInstance;

  /// Current movement mode (on foot, EVA, or seated)
  @$pb.TagNumber(1)
  $core.int get locomotion => $_getIZ(0);
  @$pb.TagNumber(1)
  set locomotion($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLocomotion() => $_has(0);
  @$pb.TagNumber(1)
  void clearLocomotion() => $_clearField(1);

  /// Crew role within a vehicle (only set when seated)
  @$pb.TagNumber(2)
  $core.int get crewRole => $_getIZ(1);
  @$pb.TagNumber(2)
  set crewRole($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCrewRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearCrewRole() => $_clearField(2);

  /// Name of the seat the player occupies (only set when seated)
  @$pb.TagNumber(3)
  $core.String get seatName => $_getSZ(2);
  @$pb.TagNumber(3)
  set seatName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSeatName() => $_has(2);
  @$pb.TagNumber(3)
  void clearSeatName() => $_clearField(3);

  /// United Earth Credits balance
  @$pb.TagNumber(4)
  $fixnum.Int64 get uecBalance => $_getI64(3);
  @$pb.TagNumber(4)
  set uecBalance($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUecBalance() => $_has(3);
  @$pb.TagNumber(4)
  void clearUecBalance() => $_clearField(4);

  /// Operator mode of the current seat (only set when seated)
  @$pb.TagNumber(5)
  $core.int get operatorMode => $_getIZ(4);
  @$pb.TagNumber(5)
  set operatorMode($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasOperatorMode() => $_has(4);
  @$pb.TagNumber(5)
  void clearOperatorMode() => $_clearField(5);

  /// Named location, cut at the first location hidden from the star map, and the law that applies there
  @$pb.TagNumber(6)
  ActorLocation get location => $_getN(5);
  @$pb.TagNumber(6)
  set location(ActorLocation value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasLocation() => $_has(5);
  @$pb.TagNumber(6)
  void clearLocation() => $_clearField(6);
  @$pb.TagNumber(6)
  ActorLocation ensureLocation() => $_ensure(5);

  /// Tracked contract, only set while the player tracks one
  @$pb.TagNumber(7)
  ActorContract get trackedContract => $_getN(6);
  @$pb.TagNumber(7)
  set trackedContract(ActorContract value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasTrackedContract() => $_has(6);
  @$pb.TagNumber(7)
  void clearTrackedContract() => $_clearField(7);
  @$pb.TagNumber(7)
  ActorContract ensureTrackedContract() => $_ensure(6);

  /// CrimeStat rating in the jurisdiction the player is in, as the HUD shows it. 0 when none.
  @$pb.TagNumber(8)
  $core.int get crimeStat => $_getIZ(7);
  @$pb.TagNumber(8)
  set crimeStat($core.int value) => $_setUnsignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCrimeStat() => $_has(7);
  @$pb.TagNumber(8)
  void clearCrimeStat() => $_clearField(8);

  /// Player handle. Empty until the server sends it.
  @$pb.TagNumber(9)
  $core.String get playerName => $_getSZ(8);
  @$pb.TagNumber(9)
  set playerName($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPlayerName() => $_has(8);
  @$pb.TagNumber(9)
  void clearPlayerName() => $_clearField(9);
}

class ActorFrame extends $pb.GeneratedMessage {
  factory ActorFrame({
    ActorVitals? vitals,
    ActorState? state,
    ActorEnvironment? environment,
  }) {
    final result = ActorFrame._();
    if (vitals != null) result.vitals = vitals;
    if (state != null) result.state = state;
    if (environment != null) result.environment = environment;
    return result;
  }

  ActorFrame._();

  factory ActorFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorFrame()..mergeFromBuffer(data, registry);
  factory ActorFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ActorFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ActorFrame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ActorFrame.$_createMessage)
    ..aOM<ActorVitals>(1, _omitFieldNames ? '' : 'vitals',
        subBuilder: ActorVitals.$_createMessage)
    ..aOM<ActorState>(2, _omitFieldNames ? '' : 'state',
        subBuilder: ActorState.$_createMessage)
    ..aOM<ActorEnvironment>(3, _omitFieldNames ? '' : 'environment',
        subBuilder: ActorEnvironment.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ActorFrame copyWith(void Function(ActorFrame) updates) =>
      super.copyWith((message) => updates(message as ActorFrame)) as ActorFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ActorFrame() / ActorFrame.new instead')
  static ActorFrame create() => ActorFrame._();
  static $pb.GeneratedMessage $_createMessage() => ActorFrame._();
  @$core.override
  ActorFrame createEmptyInstance() => ActorFrame._();
  @$core.pragma('dart2js:noInline')
  static ActorFrame getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ActorFrame>(ActorFrame.$_createMessage);
  static ActorFrame? _defaultInstance;

  /// Vital signs
  @$pb.TagNumber(1)
  ActorVitals get vitals => $_getN(0);
  @$pb.TagNumber(1)
  set vitals(ActorVitals value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasVitals() => $_has(0);
  @$pb.TagNumber(1)
  void clearVitals() => $_clearField(1);
  @$pb.TagNumber(1)
  ActorVitals ensureVitals() => $_ensure(0);

  /// Situation and economy state
  @$pb.TagNumber(2)
  ActorState get state => $_getN(1);
  @$pb.TagNumber(2)
  set state(ActorState value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasState() => $_has(1);
  @$pb.TagNumber(2)
  void clearState() => $_clearField(2);
  @$pb.TagNumber(2)
  ActorState ensureState() => $_ensure(1);

  /// Environmental conditions at the player's position
  @$pb.TagNumber(3)
  ActorEnvironment get environment => $_getN(2);
  @$pb.TagNumber(3)
  set environment(ActorEnvironment value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasEnvironment() => $_has(2);
  @$pb.TagNumber(3)
  void clearEnvironment() => $_clearField(3);
  @$pb.TagNumber(3)
  ActorEnvironment ensureEnvironment() => $_ensure(2);
}

class WeaponsFrame extends $pb.GeneratedMessage {
  factory WeaponsFrame({
    WeaponsSettings? settings,
    $core.int? presetIndex,
    $core.String? presetName,
    $core.Iterable<WeaponState>? weapons,
    $core.Iterable<Countermeasures>? countermeasures,
  }) {
    final result = WeaponsFrame._();
    if (settings != null) result.settings = settings;
    if (presetIndex != null) result.presetIndex = presetIndex;
    if (presetName != null) result.presetName = presetName;
    if (weapons != null) result.weapons.addAll(weapons);
    if (countermeasures != null) result.countermeasures.addAll(countermeasures);
    return result;
  }

  WeaponsFrame._();

  factory WeaponsFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WeaponsFrame()..mergeFromBuffer(data, registry);
  factory WeaponsFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WeaponsFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WeaponsFrame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: WeaponsFrame.$_createMessage)
    ..aOM<WeaponsSettings>(1, _omitFieldNames ? '' : 'settings',
        subBuilder: WeaponsSettings.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'presetIndex',
        fieldType: $pb.PbFieldType.OU3)
    ..aOS(3, _omitFieldNames ? '' : 'presetName')
    ..pPM<WeaponState>(4, _omitFieldNames ? '' : 'weapons',
        subBuilder: WeaponState.$_createMessage)
    ..pPM<Countermeasures>(5, _omitFieldNames ? '' : 'countermeasures',
        subBuilder: Countermeasures.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeaponsFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeaponsFrame copyWith(void Function(WeaponsFrame) updates) =>
      super.copyWith((message) => updates(message as WeaponsFrame))
          as WeaponsFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WeaponsFrame() / WeaponsFrame.new instead')
  static WeaponsFrame create() => WeaponsFrame._();
  static $pb.GeneratedMessage $_createMessage() => WeaponsFrame._();
  @$core.override
  WeaponsFrame createEmptyInstance() => WeaponsFrame._();
  @$core.pragma('dart2js:noInline')
  static WeaponsFrame getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WeaponsFrame>(
          WeaponsFrame.$_createMessage);
  static WeaponsFrame? _defaultInstance;

  @$pb.TagNumber(1)
  WeaponsSettings get settings => $_getN(0);
  @$pb.TagNumber(1)
  set settings(WeaponsSettings value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSettings() => $_has(0);
  @$pb.TagNumber(1)
  void clearSettings() => $_clearField(1);
  @$pb.TagNumber(1)
  WeaponsSettings ensureSettings() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.int get presetIndex => $_getIZ(1);
  @$pb.TagNumber(2)
  set presetIndex($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPresetIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearPresetIndex() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get presetName => $_getSZ(2);
  @$pb.TagNumber(3)
  set presetName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPresetName() => $_has(2);
  @$pb.TagNumber(3)
  void clearPresetName() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<WeaponState> get weapons => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<Countermeasures> get countermeasures => $_getList(4);
}

class WeaponState extends $pb.GeneratedMessage {
  factory WeaponState({
    $core.String? name,
    $core.bool? isPowered,
    $core.bool? readyToFire,
    $core.bool? containedInPreset,
  }) {
    final result = WeaponState._();
    if (name != null) result.name = name;
    if (isPowered != null) result.isPowered = isPowered;
    if (readyToFire != null) result.readyToFire = readyToFire;
    if (containedInPreset != null) result.containedInPreset = containedInPreset;
    return result;
  }

  WeaponState._();

  factory WeaponState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WeaponState()..mergeFromBuffer(data, registry);
  factory WeaponState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WeaponState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WeaponState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: WeaponState.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOB(2, _omitFieldNames ? '' : 'isPowered')
    ..aOB(3, _omitFieldNames ? '' : 'readyToFire')
    ..aOB(4, _omitFieldNames ? '' : 'containedInPreset')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeaponState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeaponState copyWith(void Function(WeaponState) updates) =>
      super.copyWith((message) => updates(message as WeaponState))
          as WeaponState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WeaponState() / WeaponState.new instead')
  static WeaponState create() => WeaponState._();
  static $pb.GeneratedMessage $_createMessage() => WeaponState._();
  @$core.override
  WeaponState createEmptyInstance() => WeaponState._();
  @$core.pragma('dart2js:noInline')
  static WeaponState getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WeaponState>(
          WeaponState.$_createMessage);
  static WeaponState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get isPowered => $_getBF(1);
  @$pb.TagNumber(2)
  set isPowered($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIsPowered() => $_has(1);
  @$pb.TagNumber(2)
  void clearIsPowered() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get readyToFire => $_getBF(2);
  @$pb.TagNumber(3)
  set readyToFire($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasReadyToFire() => $_has(2);
  @$pb.TagNumber(3)
  void clearReadyToFire() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get containedInPreset => $_getBF(3);
  @$pb.TagNumber(4)
  set containedInPreset($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasContainedInPreset() => $_has(3);
  @$pb.TagNumber(4)
  void clearContainedInPreset() => $_clearField(4);
}

class Countermeasures extends $pb.GeneratedMessage {
  factory Countermeasures({
    $core.int? type,
    $core.int? amount,
  }) {
    final result = Countermeasures._();
    if (type != null) result.type = type;
    if (amount != null) result.amount = amount;
    return result;
  }

  Countermeasures._();

  factory Countermeasures.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Countermeasures()..mergeFromBuffer(data, registry);
  factory Countermeasures.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Countermeasures()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Countermeasures',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: Countermeasures.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'type')
    ..aI(2, _omitFieldNames ? '' : 'amount', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Countermeasures clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Countermeasures copyWith(void Function(Countermeasures) updates) =>
      super.copyWith((message) => updates(message as Countermeasures))
          as Countermeasures;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Countermeasures() / Countermeasures.new instead')
  static Countermeasures create() => Countermeasures._();
  static $pb.GeneratedMessage $_createMessage() => Countermeasures._();
  @$core.override
  Countermeasures createEmptyInstance() => Countermeasures._();
  @$core.pragma('dart2js:noInline')
  static Countermeasures getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Countermeasures>(
          Countermeasures.$_createMessage);
  static Countermeasures? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get type => $_getIZ(0);
  @$pb.TagNumber(1)
  set type($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasType() => $_has(0);
  @$pb.TagNumber(1)
  void clearType() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get amount => $_getIZ(1);
  @$pb.TagNumber(2)
  set amount($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAmount() => $_has(1);
  @$pb.TagNumber(2)
  void clearAmount() => $_clearField(2);
}

class VehicleAnnunciator extends $pb.GeneratedMessage {
  factory VehicleAnnunciator({
    $core.int? pwr,
    $core.int? wpn,
    $core.int? thr,
    $core.int? shld,
    $core.int? cool,
    $core.int? qdrv,
    $core.int? radr,
    $core.int? prox,
    $core.int? hit,
    $core.int? misl,
  }) {
    final result = VehicleAnnunciator._();
    if (pwr != null) result.pwr = pwr;
    if (wpn != null) result.wpn = wpn;
    if (thr != null) result.thr = thr;
    if (shld != null) result.shld = shld;
    if (cool != null) result.cool = cool;
    if (qdrv != null) result.qdrv = qdrv;
    if (radr != null) result.radr = radr;
    if (prox != null) result.prox = prox;
    if (hit != null) result.hit = hit;
    if (misl != null) result.misl = misl;
    return result;
  }

  VehicleAnnunciator._();

  factory VehicleAnnunciator.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleAnnunciator()..mergeFromBuffer(data, registry);
  factory VehicleAnnunciator.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VehicleAnnunciator()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VehicleAnnunciator',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VehicleAnnunciator.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'pwr')
    ..aI(2, _omitFieldNames ? '' : 'wpn')
    ..aI(3, _omitFieldNames ? '' : 'thr')
    ..aI(4, _omitFieldNames ? '' : 'shld')
    ..aI(5, _omitFieldNames ? '' : 'cool')
    ..aI(6, _omitFieldNames ? '' : 'qdrv')
    ..aI(7, _omitFieldNames ? '' : 'radr')
    ..aI(8, _omitFieldNames ? '' : 'prox')
    ..aI(9, _omitFieldNames ? '' : 'hit')
    ..aI(10, _omitFieldNames ? '' : 'misl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleAnnunciator clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VehicleAnnunciator copyWith(void Function(VehicleAnnunciator) updates) =>
      super.copyWith((message) => updates(message as VehicleAnnunciator))
          as VehicleAnnunciator;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VehicleAnnunciator() / VehicleAnnunciator.new instead')
  static VehicleAnnunciator create() => VehicleAnnunciator._();
  static $pb.GeneratedMessage $_createMessage() => VehicleAnnunciator._();
  @$core.override
  VehicleAnnunciator createEmptyInstance() => VehicleAnnunciator._();
  @$core.pragma('dart2js:noInline')
  static VehicleAnnunciator getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VehicleAnnunciator>(
          VehicleAnnunciator.$_createMessage);
  static VehicleAnnunciator? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get pwr => $_getIZ(0);
  @$pb.TagNumber(1)
  set pwr($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPwr() => $_has(0);
  @$pb.TagNumber(1)
  void clearPwr() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get wpn => $_getIZ(1);
  @$pb.TagNumber(2)
  set wpn($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasWpn() => $_has(1);
  @$pb.TagNumber(2)
  void clearWpn() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get thr => $_getIZ(2);
  @$pb.TagNumber(3)
  set thr($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasThr() => $_has(2);
  @$pb.TagNumber(3)
  void clearThr() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get shld => $_getIZ(3);
  @$pb.TagNumber(4)
  set shld($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasShld() => $_has(3);
  @$pb.TagNumber(4)
  void clearShld() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get cool => $_getIZ(4);
  @$pb.TagNumber(5)
  set cool($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCool() => $_has(4);
  @$pb.TagNumber(5)
  void clearCool() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get qdrv => $_getIZ(5);
  @$pb.TagNumber(6)
  set qdrv($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasQdrv() => $_has(5);
  @$pb.TagNumber(6)
  void clearQdrv() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get radr => $_getIZ(6);
  @$pb.TagNumber(7)
  set radr($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRadr() => $_has(6);
  @$pb.TagNumber(7)
  void clearRadr() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get prox => $_getIZ(7);
  @$pb.TagNumber(8)
  set prox($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasProx() => $_has(7);
  @$pb.TagNumber(8)
  void clearProx() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get hit => $_getIZ(8);
  @$pb.TagNumber(9)
  set hit($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasHit() => $_has(8);
  @$pb.TagNumber(9)
  void clearHit() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get misl => $_getIZ(9);
  @$pb.TagNumber(10)
  set misl($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasMisl() => $_has(9);
  @$pb.TagNumber(10)
  void clearMisl() => $_clearField(10);
}

class WeaponsSettings extends $pb.GeneratedMessage {
  factory WeaponsSettings({
    $core.bool? fallbackConvergenceDistance,
    $core.bool? magnifiedUi,
    $core.bool? precisionLines,
    $core.bool? staggeredFire,
    $core.bool? useLagPips,
    $core.bool? useSinglePips,
    $core.bool? useFadingPips,
    $core.bool? gimbalsLocked,
  }) {
    final result = WeaponsSettings._();
    if (fallbackConvergenceDistance != null)
      result.fallbackConvergenceDistance = fallbackConvergenceDistance;
    if (magnifiedUi != null) result.magnifiedUi = magnifiedUi;
    if (precisionLines != null) result.precisionLines = precisionLines;
    if (staggeredFire != null) result.staggeredFire = staggeredFire;
    if (useLagPips != null) result.useLagPips = useLagPips;
    if (useSinglePips != null) result.useSinglePips = useSinglePips;
    if (useFadingPips != null) result.useFadingPips = useFadingPips;
    if (gimbalsLocked != null) result.gimbalsLocked = gimbalsLocked;
    return result;
  }

  WeaponsSettings._();

  factory WeaponsSettings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WeaponsSettings()..mergeFromBuffer(data, registry);
  factory WeaponsSettings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WeaponsSettings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WeaponsSettings',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: WeaponsSettings.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'fallbackConvergenceDistance')
    ..aOB(2, _omitFieldNames ? '' : 'magnifiedUi')
    ..aOB(3, _omitFieldNames ? '' : 'precisionLines')
    ..aOB(4, _omitFieldNames ? '' : 'staggeredFire')
    ..aOB(5, _omitFieldNames ? '' : 'useLagPips')
    ..aOB(6, _omitFieldNames ? '' : 'useSinglePips')
    ..aOB(7, _omitFieldNames ? '' : 'useFadingPips')
    ..aOB(8, _omitFieldNames ? '' : 'gimbalsLocked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeaponsSettings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WeaponsSettings copyWith(void Function(WeaponsSettings) updates) =>
      super.copyWith((message) => updates(message as WeaponsSettings))
          as WeaponsSettings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WeaponsSettings() / WeaponsSettings.new instead')
  static WeaponsSettings create() => WeaponsSettings._();
  static $pb.GeneratedMessage $_createMessage() => WeaponsSettings._();
  @$core.override
  WeaponsSettings createEmptyInstance() => WeaponsSettings._();
  @$core.pragma('dart2js:noInline')
  static WeaponsSettings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WeaponsSettings>(
          WeaponsSettings.$_createMessage);
  static WeaponsSettings? _defaultInstance;

  /// Whether weapons use a fallback convergence distance when no target is locked
  @$pb.TagNumber(1)
  $core.bool get fallbackConvergenceDistance => $_getBF(0);
  @$pb.TagNumber(1)
  set fallbackConvergenceDistance($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFallbackConvergenceDistance() => $_has(0);
  @$pb.TagNumber(1)
  void clearFallbackConvergenceDistance() => $_clearField(1);

  /// Magnified weapon UI overlay
  @$pb.TagNumber(2)
  $core.bool get magnifiedUi => $_getBF(1);
  @$pb.TagNumber(2)
  set magnifiedUi($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMagnifiedUi() => $_has(1);
  @$pb.TagNumber(2)
  void clearMagnifiedUi() => $_clearField(2);

  /// Precision aiming indicator lines on the HUD
  @$pb.TagNumber(3)
  $core.bool get precisionLines => $_getBF(2);
  @$pb.TagNumber(3)
  set precisionLines($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPrecisionLines() => $_has(2);
  @$pb.TagNumber(3)
  void clearPrecisionLines() => $_clearField(3);

  /// Staggered fire — weapons in a group fire sequentially instead of simultaneously
  @$pb.TagNumber(4)
  $core.bool get staggeredFire => $_getBF(3);
  @$pb.TagNumber(4)
  set staggeredFire($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStaggeredFire() => $_has(3);
  @$pb.TagNumber(4)
  void clearStaggeredFire() => $_clearField(4);

  /// Lag compensation pips — lead indicators account for target velocity
  @$pb.TagNumber(5)
  $core.bool get useLagPips => $_getBF(4);
  @$pb.TagNumber(5)
  set useLagPips($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUseLagPips() => $_has(4);
  @$pb.TagNumber(5)
  void clearUseLagPips() => $_clearField(5);

  /// Single pip — all weapons share one combined lead indicator
  @$pb.TagNumber(6)
  $core.bool get useSinglePips => $_getBF(5);
  @$pb.TagNumber(6)
  set useSinglePips($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUseSinglePips() => $_has(5);
  @$pb.TagNumber(6)
  void clearUseSinglePips() => $_clearField(6);

  /// Fading pips — lead indicators fade based on hit probability
  @$pb.TagNumber(7)
  $core.bool get useFadingPips => $_getBF(6);
  @$pb.TagNumber(7)
  set useFadingPips($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasUseFadingPips() => $_has(6);
  @$pb.TagNumber(7)
  void clearUseFadingPips() => $_clearField(7);

  /// Gimbals locked — weapon gimbals fixed forward, aiming follows ship nose
  @$pb.TagNumber(8)
  $core.bool get gimbalsLocked => $_getBF(7);
  @$pb.TagNumber(8)
  set gimbalsLocked($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasGimbalsLocked() => $_has(7);
  @$pb.TagNumber(8)
  void clearGimbalsLocked() => $_clearField(8);
}

class TurretFrame extends $pb.GeneratedMessage {
  factory TurretFrame({
    $core.bool? lightAmplification,
  }) {
    final result = TurretFrame._();
    if (lightAmplification != null)
      result.lightAmplification = lightAmplification;
    return result;
  }

  TurretFrame._();

  factory TurretFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TurretFrame()..mergeFromBuffer(data, registry);
  factory TurretFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TurretFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TurretFrame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: TurretFrame.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'lightAmplification')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TurretFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TurretFrame copyWith(void Function(TurretFrame) updates) =>
      super.copyWith((message) => updates(message as TurretFrame))
          as TurretFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TurretFrame() / TurretFrame.new instead')
  static TurretFrame create() => TurretFrame._();
  static $pb.GeneratedMessage $_createMessage() => TurretFrame._();
  @$core.override
  TurretFrame createEmptyInstance() => TurretFrame._();
  @$core.pragma('dart2js:noInline')
  static TurretFrame getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TurretFrame>(
          TurretFrame.$_createMessage);
  static TurretFrame? _defaultInstance;

  /// Night vision / light amplification mode on the turret canopy
  @$pb.TagNumber(1)
  $core.bool get lightAmplification => $_getBF(0);
  @$pb.TagNumber(1)
  set lightAmplification($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLightAmplification() => $_has(0);
  @$pb.TagNumber(1)
  void clearLightAmplification() => $_clearField(1);
}

class VideoMemory extends $pb.GeneratedMessage {
  factory VideoMemory({
    $core.int? usedMb,
    $core.int? budgetMb,
  }) {
    final result = VideoMemory._();
    if (usedMb != null) result.usedMb = usedMb;
    if (budgetMb != null) result.budgetMb = budgetMb;
    return result;
  }

  VideoMemory._();

  factory VideoMemory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VideoMemory()..mergeFromBuffer(data, registry);
  factory VideoMemory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VideoMemory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VideoMemory',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: VideoMemory.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'usedMb', fieldType: $pb.PbFieldType.OU3)
    ..aI(2, _omitFieldNames ? '' : 'budgetMb', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VideoMemory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VideoMemory copyWith(void Function(VideoMemory) updates) =>
      super.copyWith((message) => updates(message as VideoMemory))
          as VideoMemory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use VideoMemory() / VideoMemory.new instead')
  static VideoMemory create() => VideoMemory._();
  static $pb.GeneratedMessage $_createMessage() => VideoMemory._();
  @$core.override
  VideoMemory createEmptyInstance() => VideoMemory._();
  @$core.pragma('dart2js:noInline')
  static VideoMemory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<VideoMemory>(
          VideoMemory.$_createMessage);
  static VideoMemory? _defaultInstance;

  /// Dedicated video memory in use, including memory demoted to system memory, in MiB
  @$pb.TagNumber(1)
  $core.int get usedMb => $_getIZ(0);
  @$pb.TagNumber(1)
  set usedMb($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsedMb() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsedMb() => $_clearField(1);

  /// Video memory budget reported by the driver, in MiB
  @$pb.TagNumber(2)
  $core.int get budgetMb => $_getIZ(1);
  @$pb.TagNumber(2)
  set budgetMb($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasBudgetMb() => $_has(1);
  @$pb.TagNumber(2)
  void clearBudgetMb() => $_clearField(2);
}

class NetworkStats extends $pb.GeneratedMessage {
  factory NetworkStats({
    $core.double? pingMs,
    $core.double? packetLossPercent,
    $core.int? bitsPerSecondIn,
    $core.int? bitsPerSecondOut,
  }) {
    final result = NetworkStats._();
    if (pingMs != null) result.pingMs = pingMs;
    if (packetLossPercent != null) result.packetLossPercent = packetLossPercent;
    if (bitsPerSecondIn != null) result.bitsPerSecondIn = bitsPerSecondIn;
    if (bitsPerSecondOut != null) result.bitsPerSecondOut = bitsPerSecondOut;
    return result;
  }

  NetworkStats._();

  factory NetworkStats.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NetworkStats()..mergeFromBuffer(data, registry);
  factory NetworkStats.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NetworkStats()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NetworkStats',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: NetworkStats.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'pingMs', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'packetLossPercent',
        fieldType: $pb.PbFieldType.OF)
    ..aI(3, _omitFieldNames ? '' : 'bitsPerSecondIn',
        fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'bitsPerSecondOut',
        fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkStats clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NetworkStats copyWith(void Function(NetworkStats) updates) =>
      super.copyWith((message) => updates(message as NetworkStats))
          as NetworkStats;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NetworkStats() / NetworkStats.new instead')
  static NetworkStats create() => NetworkStats._();
  static $pb.GeneratedMessage $_createMessage() => NetworkStats._();
  @$core.override
  NetworkStats createEmptyInstance() => NetworkStats._();
  @$core.pragma('dart2js:noInline')
  static NetworkStats getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<NetworkStats>(
          NetworkStats.$_createMessage);
  static NetworkStats? _defaultInstance;

  /// Round-trip time of the last ping, in milliseconds
  @$pb.TagNumber(1)
  $core.double get pingMs => $_getN(0);
  @$pb.TagNumber(1)
  set pingMs($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPingMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearPingMs() => $_clearField(1);

  /// Lost sent packets over the recent window, in percent
  @$pb.TagNumber(2)
  $core.double get packetLossPercent => $_getN(1);
  @$pb.TagNumber(2)
  set packetLossPercent($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPacketLossPercent() => $_has(1);
  @$pb.TagNumber(2)
  void clearPacketLossPercent() => $_clearField(2);

  /// Received data rate, in bits per second
  @$pb.TagNumber(3)
  $core.int get bitsPerSecondIn => $_getIZ(2);
  @$pb.TagNumber(3)
  set bitsPerSecondIn($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBitsPerSecondIn() => $_has(2);
  @$pb.TagNumber(3)
  void clearBitsPerSecondIn() => $_clearField(3);

  /// Sent data rate, in bits per second
  @$pb.TagNumber(4)
  $core.int get bitsPerSecondOut => $_getIZ(3);
  @$pb.TagNumber(4)
  set bitsPerSecondOut($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasBitsPerSecondOut() => $_has(3);
  @$pb.TagNumber(4)
  void clearBitsPerSecondOut() => $_clearField(4);
}

class ServerPerformance extends $pb.GeneratedMessage {
  factory ServerPerformance({
    $core.double? fps,
    $core.double? minFrameTimeMs,
    $core.double? maxFrameTimeMs,
    $core.int? hitchCount,
  }) {
    final result = ServerPerformance._();
    if (fps != null) result.fps = fps;
    if (minFrameTimeMs != null) result.minFrameTimeMs = minFrameTimeMs;
    if (maxFrameTimeMs != null) result.maxFrameTimeMs = maxFrameTimeMs;
    if (hitchCount != null) result.hitchCount = hitchCount;
    return result;
  }

  ServerPerformance._();

  factory ServerPerformance.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerPerformance()..mergeFromBuffer(data, registry);
  factory ServerPerformance.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerPerformance()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerPerformance',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: ServerPerformance.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'fps', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'minFrameTimeMs',
        fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'maxFrameTimeMs',
        fieldType: $pb.PbFieldType.OF)
    ..aI(4, _omitFieldNames ? '' : 'hitchCount', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerPerformance clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerPerformance copyWith(void Function(ServerPerformance) updates) =>
      super.copyWith((message) => updates(message as ServerPerformance))
          as ServerPerformance;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServerPerformance() / ServerPerformance.new instead')
  static ServerPerformance create() => ServerPerformance._();
  static $pb.GeneratedMessage $_createMessage() => ServerPerformance._();
  @$core.override
  ServerPerformance createEmptyInstance() => ServerPerformance._();
  @$core.pragma('dart2js:noInline')
  static ServerPerformance getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ServerPerformance>(
          ServerPerformance.$_createMessage);
  static ServerPerformance? _defaultInstance;

  /// Mean server frames per second
  @$pb.TagNumber(1)
  $core.double get fps => $_getN(0);
  @$pb.TagNumber(1)
  set fps($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFps() => $_has(0);
  @$pb.TagNumber(1)
  void clearFps() => $_clearField(1);

  /// Shortest server frame time, in milliseconds
  @$pb.TagNumber(2)
  $core.double get minFrameTimeMs => $_getN(1);
  @$pb.TagNumber(2)
  set minFrameTimeMs($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMinFrameTimeMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearMinFrameTimeMs() => $_clearField(2);

  /// Longest server frame time, in milliseconds
  @$pb.TagNumber(3)
  $core.double get maxFrameTimeMs => $_getN(2);
  @$pb.TagNumber(3)
  set maxFrameTimeMs($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMaxFrameTimeMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearMaxFrameTimeMs() => $_clearField(3);

  /// Server frames that took longer than the maximum time step
  @$pb.TagNumber(4)
  $core.int get hitchCount => $_getIZ(3);
  @$pb.TagNumber(4)
  set hitchCount($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHitchCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearHitchCount() => $_clearField(4);
}

class GameDebugInfo extends $pb.GeneratedMessage {
  factory GameDebugInfo({
    $core.double? fps,
    $core.double? frameTimeMs,
    $core.double? mainThreadMs,
    $core.double? renderThreadMs,
    $core.double? gpuMs,
    VideoMemory? vram,
    NetworkStats? network,
    ServerPerformance? server,
    $fixnum.Int64? universeTimeUnixMs,
    $core.String? shardId,
    $core.String? shardName,
  }) {
    final result = GameDebugInfo._();
    if (fps != null) result.fps = fps;
    if (frameTimeMs != null) result.frameTimeMs = frameTimeMs;
    if (mainThreadMs != null) result.mainThreadMs = mainThreadMs;
    if (renderThreadMs != null) result.renderThreadMs = renderThreadMs;
    if (gpuMs != null) result.gpuMs = gpuMs;
    if (vram != null) result.vram = vram;
    if (network != null) result.network = network;
    if (server != null) result.server = server;
    if (universeTimeUnixMs != null)
      result.universeTimeUnixMs = universeTimeUnixMs;
    if (shardId != null) result.shardId = shardId;
    if (shardName != null) result.shardName = shardName;
    return result;
  }

  GameDebugInfo._();

  factory GameDebugInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameDebugInfo()..mergeFromBuffer(data, registry);
  factory GameDebugInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameDebugInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GameDebugInfo',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: GameDebugInfo.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'fps', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'frameTimeMs', fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'mainThreadMs',
        fieldType: $pb.PbFieldType.OF)
    ..aD(4, _omitFieldNames ? '' : 'renderThreadMs',
        fieldType: $pb.PbFieldType.OF)
    ..aD(5, _omitFieldNames ? '' : 'gpuMs', fieldType: $pb.PbFieldType.OF)
    ..aOM<VideoMemory>(6, _omitFieldNames ? '' : 'vram',
        subBuilder: VideoMemory.$_createMessage)
    ..aOM<NetworkStats>(7, _omitFieldNames ? '' : 'network',
        subBuilder: NetworkStats.$_createMessage)
    ..aOM<ServerPerformance>(8, _omitFieldNames ? '' : 'server',
        subBuilder: ServerPerformance.$_createMessage)
    ..aInt64(9, _omitFieldNames ? '' : 'universeTimeUnixMs')
    ..aOS(10, _omitFieldNames ? '' : 'shardId')
    ..aOS(11, _omitFieldNames ? '' : 'shardName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameDebugInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameDebugInfo copyWith(void Function(GameDebugInfo) updates) =>
      super.copyWith((message) => updates(message as GameDebugInfo))
          as GameDebugInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GameDebugInfo() / GameDebugInfo.new instead')
  static GameDebugInfo create() => GameDebugInfo._();
  static $pb.GeneratedMessage $_createMessage() => GameDebugInfo._();
  @$core.override
  GameDebugInfo createEmptyInstance() => GameDebugInfo._();
  @$core.pragma('dart2js:noInline')
  static GameDebugInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GameDebugInfo>(
          GameDebugInfo.$_createMessage);
  static GameDebugInfo? _defaultInstance;

  /// Frames per second, from the averaged frame time
  @$pb.TagNumber(1)
  $core.double get fps => $_getN(0);
  @$pb.TagNumber(1)
  set fps($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFps() => $_has(0);
  @$pb.TagNumber(1)
  void clearFps() => $_clearField(1);

  /// Real frame time in milliseconds, averaged over recent frames
  @$pb.TagNumber(2)
  $core.double get frameTimeMs => $_getN(1);
  @$pb.TagNumber(2)
  set frameTimeMs($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFrameTimeMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearFrameTimeMs() => $_clearField(2);

  /// Main thread time without the wait for the GPU, in milliseconds, averaged since the last refresh
  @$pb.TagNumber(3)
  $core.double get mainThreadMs => $_getN(2);
  @$pb.TagNumber(3)
  set mainThreadMs($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMainThreadMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearMainThreadMs() => $_clearField(3);

  /// Render thread time in milliseconds, averaged since the last refresh
  @$pb.TagNumber(4)
  $core.double get renderThreadMs => $_getN(3);
  @$pb.TagNumber(4)
  set renderThreadMs($core.double value) => $_setFloat(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRenderThreadMs() => $_has(3);
  @$pb.TagNumber(4)
  void clearRenderThreadMs() => $_clearField(4);

  /// GPU frame time in milliseconds, averaged since the last refresh. Not set when the renderer reports none.
  @$pb.TagNumber(5)
  $core.double get gpuMs => $_getN(4);
  @$pb.TagNumber(5)
  set gpuMs($core.double value) => $_setFloat(4, value);
  @$pb.TagNumber(5)
  $core.bool hasGpuMs() => $_has(4);
  @$pb.TagNumber(5)
  void clearGpuMs() => $_clearField(5);

  /// Not set when the renderer reports no video memory statistics
  @$pb.TagNumber(6)
  VideoMemory get vram => $_getN(5);
  @$pb.TagNumber(6)
  set vram(VideoMemory value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasVram() => $_has(5);
  @$pb.TagNumber(6)
  void clearVram() => $_clearField(6);
  @$pb.TagNumber(6)
  VideoMemory ensureVram() => $_ensure(5);

  /// Not set while not connected to a game server
  @$pb.TagNumber(7)
  NetworkStats get network => $_getN(6);
  @$pb.TagNumber(7)
  set network(NetworkStats value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasNetwork() => $_has(6);
  @$pb.TagNumber(7)
  void clearNetwork() => $_clearField(7);
  @$pb.TagNumber(7)
  NetworkStats ensureNetwork() => $_ensure(6);

  /// Not set until the game server has reported its statistics
  @$pb.TagNumber(8)
  ServerPerformance get server => $_getN(7);
  @$pb.TagNumber(8)
  set server(ServerPerformance value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasServer() => $_has(7);
  @$pb.TagNumber(8)
  void clearServer() => $_clearField(8);
  @$pb.TagNumber(8)
  ServerPerformance ensureServer() => $_ensure(7);

  /// In-game universe clock, in milliseconds since the Unix epoch
  @$pb.TagNumber(9)
  $fixnum.Int64 get universeTimeUnixMs => $_getI64(8);
  @$pb.TagNumber(9)
  set universeTimeUnixMs($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUniverseTimeUnixMs() => $_has(8);
  @$pb.TagNumber(9)
  void clearUniverseTimeUnixMs() => $_clearField(9);

  /// Id of the shard the client is connected to. Not set while the client has no shard.
  @$pb.TagNumber(10)
  $core.String get shardId => $_getSZ(9);
  @$pb.TagNumber(10)
  set shardId($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasShardId() => $_has(9);
  @$pb.TagNumber(10)
  void clearShardId() => $_clearField(10);

  /// Display name of that shard. Not set while the client has no shard name.
  @$pb.TagNumber(11)
  $core.String get shardName => $_getSZ(10);
  @$pb.TagNumber(11)
  set shardName($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasShardName() => $_has(10);
  @$pb.TagNumber(11)
  void clearShardName() => $_clearField(11);
}

class GameFrame extends $pb.GeneratedMessage {
  factory GameFrame({
    $core.int? state,
    $core.bool? menuOpen,
    $core.String? gameMode,
    GameDebugInfo? debug,
  }) {
    final result = GameFrame._();
    if (state != null) result.state = state;
    if (menuOpen != null) result.menuOpen = menuOpen;
    if (gameMode != null) result.gameMode = gameMode;
    if (debug != null) result.debug = debug;
    return result;
  }

  GameFrame._();

  factory GameFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameFrame()..mergeFromBuffer(data, registry);
  factory GameFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GameFrame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'sc.game.telemetry.v1'),
      createEmptyInstance: GameFrame.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'state')
    ..aOB(2, _omitFieldNames ? '' : 'menuOpen')
    ..aOS(3, _omitFieldNames ? '' : 'gameMode')
    ..aOM<GameDebugInfo>(5, _omitFieldNames ? '' : 'debug',
        subBuilder: GameDebugInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameFrame copyWith(void Function(GameFrame) updates) =>
      super.copyWith((message) => updates(message as GameFrame)) as GameFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GameFrame() / GameFrame.new instead')
  static GameFrame create() => GameFrame._();
  static $pb.GeneratedMessage $_createMessage() => GameFrame._();
  @$core.override
  GameFrame createEmptyInstance() => GameFrame._();
  @$core.pragma('dart2js:noInline')
  static GameFrame getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GameFrame>(GameFrame.$_createMessage);
  static GameFrame? _defaultInstance;

  /// Coarse game session state
  @$pb.TagNumber(1)
  $core.int get state => $_getIZ(0);
  @$pb.TagNumber(1)
  set state($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  /// True while the pause menu is open
  @$pb.TagNumber(2)
  $core.bool get menuOpen => $_getBF(1);
  @$pb.TagNumber(2)
  set menuOpen($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMenuOpen() => $_has(1);
  @$pb.TagNumber(2)
  void clearMenuOpen() => $_clearField(2);

  /// Active game mode id name, for example "SC_Default" or "EA_Duel". Empty when unknown.
  @$pb.TagNumber(3)
  $core.String get gameMode => $_getSZ(2);
  @$pb.TagNumber(3)
  set gameMode($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasGameMode() => $_has(2);
  @$pb.TagNumber(3)
  void clearGameMode() => $_clearField(3);

  /// Present in every frame while server.game.telemetry.debug.displayinfo is on
  @$pb.TagNumber(5)
  GameDebugInfo get debug => $_getN(3);
  @$pb.TagNumber(5)
  set debug(GameDebugInfo value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasDebug() => $_has(3);
  @$pb.TagNumber(5)
  void clearDebug() => $_clearField(5);
  @$pb.TagNumber(5)
  GameDebugInfo ensureDebug() => $_ensure(3);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
