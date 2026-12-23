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

import 'package:protobuf/protobuf.dart' as $pb;

class TriggerGameActionStatus extends $pb.ProtobufEnum {
  static const TriggerGameActionStatus TRIGGER_GAME_ACTION_STATUS_UNSPECIFIED =
      TriggerGameActionStatus._(
          0, _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_UNSPECIFIED');
  static const TriggerGameActionStatus TRIGGER_GAME_ACTION_STATUS_OK =
      TriggerGameActionStatus._(
          1, _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_OK');
  static const TriggerGameActionStatus
      TRIGGER_GAME_ACTION_STATUS_UNKNOWN_ACTION = TriggerGameActionStatus._(
          2, _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_UNKNOWN_ACTION');
  static const TriggerGameActionStatus TRIGGER_GAME_ACTION_STATUS_MAP_INACTIVE =
      TriggerGameActionStatus._(
          3, _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_MAP_INACTIVE');

  /// Triggered too recently, or a hold of this action is still pending
  static const TriggerGameActionStatus TRIGGER_GAME_ACTION_STATUS_RATE_LIMITED =
      TriggerGameActionStatus._(
          4, _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_RATE_LIMITED');
  static const TriggerGameActionStatus TRIGGER_GAME_ACTION_STATUS_FAILED =
      TriggerGameActionStatus._(
          5, _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_FAILED');

  /// hold_ms was set for an action that is not holdable
  static const TriggerGameActionStatus
      TRIGGER_GAME_ACTION_STATUS_HOLD_NOT_ALLOWED = TriggerGameActionStatus._(6,
          _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_HOLD_NOT_ALLOWED');

  /// The game is currently blocking this action (e.g. cutscene, menu, pilot incapacitated)
  static const TriggerGameActionStatus TRIGGER_GAME_ACTION_STATUS_FILTERED =
      TriggerGameActionStatus._(
          7, _omitEnumNames ? '' : 'TRIGGER_GAME_ACTION_STATUS_FILTERED');

  static const $core.List<TriggerGameActionStatus> values =
      <TriggerGameActionStatus>[
    TRIGGER_GAME_ACTION_STATUS_UNSPECIFIED,
    TRIGGER_GAME_ACTION_STATUS_OK,
    TRIGGER_GAME_ACTION_STATUS_UNKNOWN_ACTION,
    TRIGGER_GAME_ACTION_STATUS_MAP_INACTIVE,
    TRIGGER_GAME_ACTION_STATUS_RATE_LIMITED,
    TRIGGER_GAME_ACTION_STATUS_FAILED,
    TRIGGER_GAME_ACTION_STATUS_HOLD_NOT_ALLOWED,
    TRIGGER_GAME_ACTION_STATUS_FILTERED,
  ];

  static final $core.List<TriggerGameActionStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 7);
  static TriggerGameActionStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const TriggerGameActionStatus._(super.value, super.name);
}

class QuantumTravelState extends $pb.ProtobufEnum {
  static const QuantumTravelState QUANTUM_TRAVEL_STATE_UNSPECIFIED =
      QuantumTravelState._(
          0, _omitEnumNames ? '' : 'QUANTUM_TRAVEL_STATE_UNSPECIFIED');

  /// Drive is powered off
  static const QuantumTravelState QUANTUM_TRAVEL_STATE_OFF =
      QuantumTravelState._(1, _omitEnumNames ? '' : 'QUANTUM_TRAVEL_STATE_OFF');

  /// Drive is ready, no travel in progress
  static const QuantumTravelState QUANTUM_TRAVEL_STATE_IDLE =
      QuantumTravelState._(
          2, _omitEnumNames ? '' : 'QUANTUM_TRAVEL_STATE_IDLE');

  /// Spooling and calibrating toward a target
  static const QuantumTravelState QUANTUM_TRAVEL_STATE_ALIGNING =
      QuantumTravelState._(
          3, _omitEnumNames ? '' : 'QUANTUM_TRAVEL_STATE_ALIGNING');

  /// Travel in progress, from ramp-up to arrival
  static const QuantumTravelState QUANTUM_TRAVEL_STATE_TRAVELING =
      QuantumTravelState._(
          4, _omitEnumNames ? '' : 'QUANTUM_TRAVEL_STATE_TRAVELING');

  /// Drive is cooling down after a travel
  static const QuantumTravelState QUANTUM_TRAVEL_STATE_COOLDOWN =
      QuantumTravelState._(
          5, _omitEnumNames ? '' : 'QUANTUM_TRAVEL_STATE_COOLDOWN');

  static const $core.List<QuantumTravelState> values = <QuantumTravelState>[
    QUANTUM_TRAVEL_STATE_UNSPECIFIED,
    QUANTUM_TRAVEL_STATE_OFF,
    QUANTUM_TRAVEL_STATE_IDLE,
    QUANTUM_TRAVEL_STATE_ALIGNING,
    QUANTUM_TRAVEL_STATE_TRAVELING,
    QUANTUM_TRAVEL_STATE_COOLDOWN,
  ];

  static final $core.List<QuantumTravelState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 5);
  static QuantumTravelState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const QuantumTravelState._(super.value, super.name);
}

class VehicleDoorState_DoorOpenState extends $pb.ProtobufEnum {
  static const VehicleDoorState_DoorOpenState DOOR_OPEN_STATE_UNSPECIFIED =
      VehicleDoorState_DoorOpenState._(
          0, _omitEnumNames ? '' : 'DOOR_OPEN_STATE_UNSPECIFIED');
  static const VehicleDoorState_DoorOpenState DOOR_OPEN_STATE_OPENED =
      VehicleDoorState_DoorOpenState._(
          1, _omitEnumNames ? '' : 'DOOR_OPEN_STATE_OPENED');
  static const VehicleDoorState_DoorOpenState DOOR_OPEN_STATE_CLOSED =
      VehicleDoorState_DoorOpenState._(
          2, _omitEnumNames ? '' : 'DOOR_OPEN_STATE_CLOSED');

  static const $core.List<VehicleDoorState_DoorOpenState> values =
      <VehicleDoorState_DoorOpenState>[
    DOOR_OPEN_STATE_UNSPECIFIED,
    DOOR_OPEN_STATE_OPENED,
    DOOR_OPEN_STATE_CLOSED,
  ];

  static final $core.List<VehicleDoorState_DoorOpenState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static VehicleDoorState_DoorOpenState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const VehicleDoorState_DoorOpenState._(super.value, super.name);
}

class VehicleDoorState_DoorLockState extends $pb.ProtobufEnum {
  static const VehicleDoorState_DoorLockState DOOR_LOCK_STATE_UNSPECIFIED =
      VehicleDoorState_DoorLockState._(
          0, _omitEnumNames ? '' : 'DOOR_LOCK_STATE_UNSPECIFIED');
  static const VehicleDoorState_DoorLockState DOOR_LOCK_STATE_UNLOCKED =
      VehicleDoorState_DoorLockState._(
          1, _omitEnumNames ? '' : 'DOOR_LOCK_STATE_UNLOCKED');
  static const VehicleDoorState_DoorLockState DOOR_LOCK_STATE_LOCKED =
      VehicleDoorState_DoorLockState._(
          2, _omitEnumNames ? '' : 'DOOR_LOCK_STATE_LOCKED');

  static const $core.List<VehicleDoorState_DoorLockState> values =
      <VehicleDoorState_DoorLockState>[
    DOOR_LOCK_STATE_UNSPECIFIED,
    DOOR_LOCK_STATE_UNLOCKED,
    DOOR_LOCK_STATE_LOCKED,
  ];

  static final $core.List<VehicleDoorState_DoorLockState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static VehicleDoorState_DoorLockState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const VehicleDoorState_DoorLockState._(super.value, super.name);
}

class GameEvent_GameEventType extends $pb.ProtobufEnum {
  static const GameEvent_GameEventType GAME_EVENT_TYPE_UNSPECIFIED =
      GameEvent_GameEventType._(
          0, _omitEnumNames ? '' : 'GAME_EVENT_TYPE_UNSPECIFIED');

  /// Player character spawned into the world
  static const GameEvent_GameEventType GAME_EVENT_TYPE_ACTOR_SPAWN =
      GameEvent_GameEventType._(
          1, _omitEnumNames ? '' : 'GAME_EVENT_TYPE_ACTOR_SPAWN');

  /// Player character died
  static const GameEvent_GameEventType GAME_EVENT_TYPE_ACTOR_DEAD =
      GameEvent_GameEventType._(
          2, _omitEnumNames ? '' : 'GAME_EVENT_TYPE_ACTOR_DEAD');

  /// Player entered a seat (vehicle, turret, or other)
  static const GameEvent_GameEventType GAME_EVENT_TYPE_ACTOR_ENTER_SEAT =
      GameEvent_GameEventType._(
          3, _omitEnumNames ? '' : 'GAME_EVENT_TYPE_ACTOR_ENTER_SEAT');

  /// Player left a seat
  static const GameEvent_GameEventType GAME_EVENT_TYPE_ACTOR_LEAVE_SEAT =
      GameEvent_GameEventType._(
          4, _omitEnumNames ? '' : 'GAME_EVENT_TYPE_ACTOR_LEAVE_SEAT');

  /// Player respawned after death
  static const GameEvent_GameEventType GAME_EVENT_TYPE_ACTOR_RESPAWN =
      GameEvent_GameEventType._(
          5, _omitEnumNames ? '' : 'GAME_EVENT_TYPE_ACTOR_RESPAWN');

  /// Player was incapacitated (downed but not yet dead)
  static const GameEvent_GameEventType GAME_EVENT_TYPE_ACTOR_DOWNED =
      GameEvent_GameEventType._(
          6, _omitEnumNames ? '' : 'GAME_EVENT_TYPE_ACTOR_DOWNED');

  static const $core.List<GameEvent_GameEventType> values =
      <GameEvent_GameEventType>[
    GAME_EVENT_TYPE_UNSPECIFIED,
    GAME_EVENT_TYPE_ACTOR_SPAWN,
    GAME_EVENT_TYPE_ACTOR_DEAD,
    GAME_EVENT_TYPE_ACTOR_ENTER_SEAT,
    GAME_EVENT_TYPE_ACTOR_LEAVE_SEAT,
    GAME_EVENT_TYPE_ACTOR_RESPAWN,
    GAME_EVENT_TYPE_ACTOR_DOWNED,
  ];

  static final $core.List<GameEvent_GameEventType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 6);
  static GameEvent_GameEventType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const GameEvent_GameEventType._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
