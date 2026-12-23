// This is a generated file - do not edit.
//
// Generated from telemetry.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use triggerGameActionStatusDescriptor instead')
const TriggerGameActionStatus$json = {
  '1': 'TriggerGameActionStatus',
  '2': [
    {'1': 'TRIGGER_GAME_ACTION_STATUS_UNSPECIFIED', '2': 0},
    {'1': 'TRIGGER_GAME_ACTION_STATUS_OK', '2': 1},
    {'1': 'TRIGGER_GAME_ACTION_STATUS_UNKNOWN_ACTION', '2': 2},
    {'1': 'TRIGGER_GAME_ACTION_STATUS_MAP_INACTIVE', '2': 3},
    {'1': 'TRIGGER_GAME_ACTION_STATUS_RATE_LIMITED', '2': 4},
    {'1': 'TRIGGER_GAME_ACTION_STATUS_FAILED', '2': 5},
    {'1': 'TRIGGER_GAME_ACTION_STATUS_HOLD_NOT_ALLOWED', '2': 6},
    {'1': 'TRIGGER_GAME_ACTION_STATUS_FILTERED', '2': 7},
  ],
};

/// Descriptor for `TriggerGameActionStatus`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List triggerGameActionStatusDescriptor = $convert.base64Decode(
    'ChdUcmlnZ2VyR2FtZUFjdGlvblN0YXR1cxIqCiZUUklHR0VSX0dBTUVfQUNUSU9OX1NUQVRVU1'
    '9VTlNQRUNJRklFRBAAEiEKHVRSSUdHRVJfR0FNRV9BQ1RJT05fU1RBVFVTX09LEAESLQopVFJJ'
    'R0dFUl9HQU1FX0FDVElPTl9TVEFUVVNfVU5LTk9XTl9BQ1RJT04QAhIrCidUUklHR0VSX0dBTU'
    'VfQUNUSU9OX1NUQVRVU19NQVBfSU5BQ1RJVkUQAxIrCidUUklHR0VSX0dBTUVfQUNUSU9OX1NU'
    'QVRVU19SQVRFX0xJTUlURUQQBBIlCiFUUklHR0VSX0dBTUVfQUNUSU9OX1NUQVRVU19GQUlMRU'
    'QQBRIvCitUUklHR0VSX0dBTUVfQUNUSU9OX1NUQVRVU19IT0xEX05PVF9BTExPV0VEEAYSJwoj'
    'VFJJR0dFUl9HQU1FX0FDVElPTl9TVEFUVVNfRklMVEVSRUQQBw==');

@$core.Deprecated('Use quantumTravelStateDescriptor instead')
const QuantumTravelState$json = {
  '1': 'QuantumTravelState',
  '2': [
    {'1': 'QUANTUM_TRAVEL_STATE_UNSPECIFIED', '2': 0},
    {'1': 'QUANTUM_TRAVEL_STATE_OFF', '2': 1},
    {'1': 'QUANTUM_TRAVEL_STATE_IDLE', '2': 2},
    {'1': 'QUANTUM_TRAVEL_STATE_ALIGNING', '2': 3},
    {'1': 'QUANTUM_TRAVEL_STATE_TRAVELING', '2': 4},
    {'1': 'QUANTUM_TRAVEL_STATE_COOLDOWN', '2': 5},
  ],
};

/// Descriptor for `QuantumTravelState`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List quantumTravelStateDescriptor = $convert.base64Decode(
    'ChJRdWFudHVtVHJhdmVsU3RhdGUSJAogUVVBTlRVTV9UUkFWRUxfU1RBVEVfVU5TUEVDSUZJRU'
    'QQABIcChhRVUFOVFVNX1RSQVZFTF9TVEFURV9PRkYQARIdChlRVUFOVFVNX1RSQVZFTF9TVEFU'
    'RV9JRExFEAISIQodUVVBTlRVTV9UUkFWRUxfU1RBVEVfQUxJR05JTkcQAxIiCh5RVUFOVFVNX1'
    'RSQVZFTF9TVEFURV9UUkFWRUxJTkcQBBIhCh1RVUFOVFVNX1RSQVZFTF9TVEFURV9DT09MRE9X'
    'ThAF');

@$core.Deprecated('Use triggerGameActionRequestDescriptor instead')
const TriggerGameActionRequest$json = {
  '1': 'TriggerGameActionRequest',
  '2': [
    {'1': 'action_name', '3': 1, '4': 1, '5': 9, '10': 'actionName'},
    {
      '1': 'hold_ms',
      '3': 2,
      '4': 1,
      '5': 13,
      '9': 0,
      '10': 'holdMs',
      '17': true
    },
  ],
  '8': [
    {'1': '_hold_ms'},
  ],
};

/// Descriptor for `TriggerGameActionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerGameActionRequestDescriptor =
    $convert.base64Decode(
        'ChhUcmlnZ2VyR2FtZUFjdGlvblJlcXVlc3QSHwoLYWN0aW9uX25hbWUYASABKAlSCmFjdGlvbk'
        '5hbWUSHAoHaG9sZF9tcxgCIAEoDUgAUgZob2xkTXOIAQFCCgoIX2hvbGRfbXM=');

@$core.Deprecated('Use triggerGameActionResponseDescriptor instead')
const TriggerGameActionResponse$json = {
  '1': 'TriggerGameActionResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.sc.game.telemetry.v1.TriggerGameActionStatus',
      '10': 'status'
    },
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `TriggerGameActionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerGameActionResponseDescriptor = $convert.base64Decode(
    'ChlUcmlnZ2VyR2FtZUFjdGlvblJlc3BvbnNlEkUKBnN0YXR1cxgBIAEoDjItLnNjLmdhbWUudG'
    'VsZW1ldHJ5LnYxLlRyaWdnZXJHYW1lQWN0aW9uU3RhdHVzUgZzdGF0dXMSGAoHbWVzc2FnZRgC'
    'IAEoCVIHbWVzc2FnZQ==');

@$core.Deprecated('Use listTriggerableActionsRequestDescriptor instead')
const ListTriggerableActionsRequest$json = {
  '1': 'ListTriggerableActionsRequest',
};

/// Descriptor for `ListTriggerableActionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTriggerableActionsRequestDescriptor =
    $convert.base64Decode('Ch1MaXN0VHJpZ2dlcmFibGVBY3Rpb25zUmVxdWVzdA==');

@$core.Deprecated('Use triggerableActionDescriptor instead')
const TriggerableAction$json = {
  '1': 'TriggerableAction',
  '2': [
    {'1': 'action_name', '3': 1, '4': 1, '5': 9, '10': 'actionName'},
    {'1': 'category', '3': 2, '4': 1, '5': 9, '10': 'category'},
    {'1': 'holdable', '3': 3, '4': 1, '5': 8, '10': 'holdable'},
  ],
};

/// Descriptor for `TriggerableAction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerableActionDescriptor = $convert.base64Decode(
    'ChFUcmlnZ2VyYWJsZUFjdGlvbhIfCgthY3Rpb25fbmFtZRgBIAEoCVIKYWN0aW9uTmFtZRIaCg'
    'hjYXRlZ29yeRgCIAEoCVIIY2F0ZWdvcnkSGgoIaG9sZGFibGUYAyABKAhSCGhvbGRhYmxl');

@$core.Deprecated('Use listTriggerableActionsResponseDescriptor instead')
const ListTriggerableActionsResponse$json = {
  '1': 'ListTriggerableActionsResponse',
  '2': [
    {
      '1': 'actions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.sc.game.telemetry.v1.TriggerableAction',
      '10': 'actions'
    },
  ],
};

/// Descriptor for `ListTriggerableActionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTriggerableActionsResponseDescriptor =
    $convert.base64Decode(
        'Ch5MaXN0VHJpZ2dlcmFibGVBY3Rpb25zUmVzcG9uc2USQQoHYWN0aW9ucxgBIAMoCzInLnNjLm'
        'dhbWUudGVsZW1ldHJ5LnYxLlRyaWdnZXJhYmxlQWN0aW9uUgdhY3Rpb25z');

@$core.Deprecated('Use frameHeaderDescriptor instead')
const FrameHeader$json = {
  '1': 'FrameHeader',
  '2': [
    {'1': 'sequence', '3': 1, '4': 1, '5': 4, '10': 'sequence'},
    {'1': 'game_time_unix_ms', '3': 2, '4': 1, '5': 3, '10': 'gameTimeUnixMs'},
  ],
};

/// Descriptor for `FrameHeader`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List frameHeaderDescriptor = $convert.base64Decode(
    'CgtGcmFtZUhlYWRlchIaCghzZXF1ZW5jZRgBIAEoBFIIc2VxdWVuY2USKQoRZ2FtZV90aW1lX3'
    'VuaXhfbXMYAiABKANSDmdhbWVUaW1lVW5peE1z');

@$core.Deprecated('Use telemetryStreamRequestDescriptor instead')
const TelemetryStreamRequest$json = {
  '1': 'TelemetryStreamRequest',
};

/// Descriptor for `TelemetryStreamRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List telemetryStreamRequestDescriptor =
    $convert.base64Decode('ChZUZWxlbWV0cnlTdHJlYW1SZXF1ZXN0');

@$core.Deprecated('Use telemetryStreamResponseDescriptor instead')
const TelemetryStreamResponse$json = {
  '1': 'TelemetryStreamResponse',
  '2': [
    {
      '1': 'header',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.FrameHeader',
      '10': 'header'
    },
    {
      '1': 'vehicle',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleFrame',
      '10': 'vehicle'
    },
    {
      '1': 'weapons',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.WeaponsFrame',
      '10': 'weapons'
    },
    {
      '1': 'events',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.EventsFrame',
      '10': 'events'
    },
    {
      '1': 'actor',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ActorFrame',
      '10': 'actor'
    },
    {
      '1': 'turret',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.TurretFrame',
      '10': 'turret'
    },
    {
      '1': 'game',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.GameFrame',
      '10': 'game'
    },
  ],
};

/// Descriptor for `TelemetryStreamResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List telemetryStreamResponseDescriptor = $convert.base64Decode(
    'ChdUZWxlbWV0cnlTdHJlYW1SZXNwb25zZRI5CgZoZWFkZXIYASABKAsyIS5zYy5nYW1lLnRlbG'
    'VtZXRyeS52MS5GcmFtZUhlYWRlclIGaGVhZGVyEjwKB3ZlaGljbGUYAyABKAsyIi5zYy5nYW1l'
    'LnRlbGVtZXRyeS52MS5WZWhpY2xlRnJhbWVSB3ZlaGljbGUSPAoHd2VhcG9ucxgEIAEoCzIiLn'
    'NjLmdhbWUudGVsZW1ldHJ5LnYxLldlYXBvbnNGcmFtZVIHd2VhcG9ucxI5CgZldmVudHMYBSAB'
    'KAsyIS5zYy5nYW1lLnRlbGVtZXRyeS52MS5FdmVudHNGcmFtZVIGZXZlbnRzEjYKBWFjdG9yGA'
    'YgASgLMiAuc2MuZ2FtZS50ZWxlbWV0cnkudjEuQWN0b3JGcmFtZVIFYWN0b3ISOQoGdHVycmV0'
    'GAggASgLMiEuc2MuZ2FtZS50ZWxlbWV0cnkudjEuVHVycmV0RnJhbWVSBnR1cnJldBIzCgRnYW'
    '1lGAkgASgLMh8uc2MuZ2FtZS50ZWxlbWV0cnkudjEuR2FtZUZyYW1lUgRnYW1l');

@$core.Deprecated('Use vehicleFrameDescriptor instead')
const VehicleFrame$json = {
  '1': 'VehicleFrame',
  '2': [
    {
      '1': 'state',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleState',
      '10': 'state'
    },
  ],
};

/// Descriptor for `VehicleFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleFrameDescriptor = $convert.base64Decode(
    'CgxWZWhpY2xlRnJhbWUSOAoFc3RhdGUYAiABKAsyIi5zYy5nYW1lLnRlbGVtZXRyeS52MS5WZW'
    'hpY2xlU3RhdGVSBXN0YXRl');

@$core.Deprecated('Use vehicleStateDescriptor instead')
const VehicleState$json = {
  '1': 'VehicleState',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'class_name', '3': 2, '4': 1, '5': 9, '10': 'className'},
    {'1': 'lights_enabled', '3': 5, '4': 1, '5': 8, '10': 'lightsEnabled'},
    {
      '1': 'doors',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleDoorState',
      '9': 0,
      '10': 'doors',
      '17': true
    },
    {
      '1': 'annunciators',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleAnnunciator',
      '9': 1,
      '10': 'annunciators',
      '17': true
    },
    {
      '1': 'flight',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleFlight',
      '10': 'flight'
    },
    {
      '1': 'power',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehiclePowerState',
      '9': 2,
      '10': 'power',
      '17': true
    },
    {
      '1': 'shields',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleShields',
      '10': 'shields'
    },
    {
      '1': 'health',
      '3': 11,
      '4': 1,
      '5': 2,
      '9': 3,
      '10': 'health',
      '17': true
    },
    {
      '1': 'master_mode',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleMasterModeState',
      '10': 'masterMode'
    },
    {
      '1': 'quantum_travel',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleQuantumTravel',
      '9': 4,
      '10': 'quantumTravel',
      '17': true
    },
  ],
  '8': [
    {'1': '_doors'},
    {'1': '_annunciators'},
    {'1': '_power'},
    {'1': '_health'},
    {'1': '_quantum_travel'},
  ],
};

/// Descriptor for `VehicleState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleStateDescriptor = $convert.base64Decode(
    'CgxWZWhpY2xlU3RhdGUSEgoEbmFtZRgBIAEoCVIEbmFtZRIdCgpjbGFzc19uYW1lGAIgASgJUg'
    'ljbGFzc05hbWUSJQoObGlnaHRzX2VuYWJsZWQYBSABKAhSDWxpZ2h0c0VuYWJsZWQSQQoFZG9v'
    'cnMYBiABKAsyJi5zYy5nYW1lLnRlbGVtZXRyeS52MS5WZWhpY2xlRG9vclN0YXRlSABSBWRvb3'
    'JziAEBElEKDGFubnVuY2lhdG9ycxgHIAEoCzIoLnNjLmdhbWUudGVsZW1ldHJ5LnYxLlZlaGlj'
    'bGVBbm51bmNpYXRvckgBUgxhbm51bmNpYXRvcnOIAQESOwoGZmxpZ2h0GAggASgLMiMuc2MuZ2'
    'FtZS50ZWxlbWV0cnkudjEuVmVoaWNsZUZsaWdodFIGZmxpZ2h0EkIKBXBvd2VyGAkgASgLMicu'
    'c2MuZ2FtZS50ZWxlbWV0cnkudjEuVmVoaWNsZVBvd2VyU3RhdGVIAlIFcG93ZXKIAQESPgoHc2'
    'hpZWxkcxgKIAEoCzIkLnNjLmdhbWUudGVsZW1ldHJ5LnYxLlZlaGljbGVTaGllbGRzUgdzaGll'
    'bGRzEhsKBmhlYWx0aBgLIAEoAkgDUgZoZWFsdGiIAQESTQoLbWFzdGVyX21vZGUYDCABKAsyLC'
    '5zYy5nYW1lLnRlbGVtZXRyeS52MS5WZWhpY2xlTWFzdGVyTW9kZVN0YXRlUgptYXN0ZXJNb2Rl'
    'ElYKDnF1YW50dW1fdHJhdmVsGA0gASgLMiouc2MuZ2FtZS50ZWxlbWV0cnkudjEuVmVoaWNsZV'
    'F1YW50dW1UcmF2ZWxIBFINcXVhbnR1bVRyYXZlbIgBAUIICgZfZG9vcnNCDwoNX2FubnVuY2lh'
    'dG9yc0IICgZfcG93ZXJCCQoHX2hlYWx0aEIRCg9fcXVhbnR1bV90cmF2ZWw=');

@$core.Deprecated('Use vehicleDoorStateDescriptor instead')
const VehicleDoorState$json = {
  '1': 'VehicleDoorState',
  '2': [
    {
      '1': 'open_state',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.sc.game.telemetry.v1.VehicleDoorState.DoorOpenState',
      '10': 'openState'
    },
    {
      '1': 'lock_state',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.sc.game.telemetry.v1.VehicleDoorState.DoorLockState',
      '10': 'lockState'
    },
  ],
  '4': [
    VehicleDoorState_DoorOpenState$json,
    VehicleDoorState_DoorLockState$json
  ],
};

@$core.Deprecated('Use vehicleDoorStateDescriptor instead')
const VehicleDoorState_DoorOpenState$json = {
  '1': 'DoorOpenState',
  '2': [
    {'1': 'DOOR_OPEN_STATE_UNSPECIFIED', '2': 0},
    {'1': 'DOOR_OPEN_STATE_OPENED', '2': 1},
    {'1': 'DOOR_OPEN_STATE_CLOSED', '2': 2},
  ],
};

@$core.Deprecated('Use vehicleDoorStateDescriptor instead')
const VehicleDoorState_DoorLockState$json = {
  '1': 'DoorLockState',
  '2': [
    {'1': 'DOOR_LOCK_STATE_UNSPECIFIED', '2': 0},
    {'1': 'DOOR_LOCK_STATE_UNLOCKED', '2': 1},
    {'1': 'DOOR_LOCK_STATE_LOCKED', '2': 2},
  ],
};

/// Descriptor for `VehicleDoorState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleDoorStateDescriptor = $convert.base64Decode(
    'ChBWZWhpY2xlRG9vclN0YXRlElMKCm9wZW5fc3RhdGUYASABKA4yNC5zYy5nYW1lLnRlbGVtZX'
    'RyeS52MS5WZWhpY2xlRG9vclN0YXRlLkRvb3JPcGVuU3RhdGVSCW9wZW5TdGF0ZRJTCgpsb2Nr'
    'X3N0YXRlGAIgASgOMjQuc2MuZ2FtZS50ZWxlbWV0cnkudjEuVmVoaWNsZURvb3JTdGF0ZS5Eb2'
    '9yTG9ja1N0YXRlUglsb2NrU3RhdGUiaAoNRG9vck9wZW5TdGF0ZRIfChtET09SX09QRU5fU1RB'
    'VEVfVU5TUEVDSUZJRUQQABIaChZET09SX09QRU5fU1RBVEVfT1BFTkVEEAESGgoWRE9PUl9PUE'
    'VOX1NUQVRFX0NMT1NFRBACImoKDURvb3JMb2NrU3RhdGUSHwobRE9PUl9MT0NLX1NUQVRFX1VO'
    'U1BFQ0lGSUVEEAASHAoYRE9PUl9MT0NLX1NUQVRFX1VOTE9DS0VEEAESGgoWRE9PUl9MT0NLX1'
    'NUQVRFX0xPQ0tFRBAC');

@$core.Deprecated('Use vehiclePowerStateDescriptor instead')
const VehiclePowerState$json = {
  '1': 'VehiclePowerState',
  '2': [
    {'1': 'powerplants', '3': 1, '4': 1, '5': 8, '10': 'powerplants'},
    {'1': 'engines', '3': 2, '4': 1, '5': 8, '10': 'engines'},
    {'1': 'weapons', '3': 3, '4': 1, '5': 8, '10': 'weapons'},
    {'1': 'coolers', '3': 4, '4': 1, '5': 8, '10': 'coolers'},
    {'1': 'life_support', '3': 5, '4': 1, '5': 8, '10': 'lifeSupport'},
    {
      '1': 'gravity_generators',
      '3': 6,
      '4': 1,
      '5': 8,
      '10': 'gravityGenerators'
    },
    {'1': 'sensors', '3': 7, '4': 1, '5': 8, '10': 'sensors'},
    {
      '1': 'shield_generators',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'shieldGenerators'
    },
    {'1': 'shield_emitters', '3': 9, '4': 1, '5': 8, '10': 'shieldEmitters'},
  ],
};

/// Descriptor for `VehiclePowerState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehiclePowerStateDescriptor = $convert.base64Decode(
    'ChFWZWhpY2xlUG93ZXJTdGF0ZRIgCgtwb3dlcnBsYW50cxgBIAEoCFILcG93ZXJwbGFudHMSGA'
    'oHZW5naW5lcxgCIAEoCFIHZW5naW5lcxIYCgd3ZWFwb25zGAMgASgIUgd3ZWFwb25zEhgKB2Nv'
    'b2xlcnMYBCABKAhSB2Nvb2xlcnMSIQoMbGlmZV9zdXBwb3J0GAUgASgIUgtsaWZlU3VwcG9ydB'
    'ItChJncmF2aXR5X2dlbmVyYXRvcnMYBiABKAhSEWdyYXZpdHlHZW5lcmF0b3JzEhgKB3NlbnNv'
    'cnMYByABKAhSB3NlbnNvcnMSKwoRc2hpZWxkX2dlbmVyYXRvcnMYCCABKAhSEHNoaWVsZEdlbm'
    'VyYXRvcnMSJwoPc2hpZWxkX2VtaXR0ZXJzGAkgASgIUg5zaGllbGRFbWl0dGVycw==');

@$core.Deprecated('Use vehicleMasterModeStateDescriptor instead')
const VehicleMasterModeState$json = {
  '1': 'VehicleMasterModeState',
  '2': [
    {'1': 'mode', '3': 1, '4': 1, '5': 5, '10': 'mode'},
    {'1': 'spooled', '3': 2, '4': 1, '5': 8, '10': 'spooled'},
  ],
};

/// Descriptor for `VehicleMasterModeState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleMasterModeStateDescriptor =
    $convert.base64Decode(
        'ChZWZWhpY2xlTWFzdGVyTW9kZVN0YXRlEhIKBG1vZGUYASABKAVSBG1vZGUSGAoHc3Bvb2xlZB'
        'gCIAEoCFIHc3Bvb2xlZA==');

@$core.Deprecated('Use vehicleFlightDescriptor instead')
const VehicleFlight$json = {
  '1': 'VehicleFlight',
  '2': [
    {
      '1': 'state',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleFlightState',
      '10': 'state'
    },
    {
      '1': 'settings',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleFlightSettings',
      '10': 'settings'
    },
    {
      '1': 'instruments',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleFlightInstruments',
      '10': 'instruments'
    },
  ],
};

/// Descriptor for `VehicleFlight`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleFlightDescriptor = $convert.base64Decode(
    'Cg1WZWhpY2xlRmxpZ2h0Ej4KBXN0YXRlGAEgASgLMiguc2MuZ2FtZS50ZWxlbWV0cnkudjEuVm'
    'VoaWNsZUZsaWdodFN0YXRlUgVzdGF0ZRJHCghzZXR0aW5ncxgCIAEoCzIrLnNjLmdhbWUudGVs'
    'ZW1ldHJ5LnYxLlZlaGljbGVGbGlnaHRTZXR0aW5nc1IIc2V0dGluZ3MSUAoLaW5zdHJ1bWVudH'
    'MYAyABKAsyLi5zYy5nYW1lLnRlbGVtZXRyeS52MS5WZWhpY2xlRmxpZ2h0SW5zdHJ1bWVudHNS'
    'C2luc3RydW1lbnRz');

@$core.Deprecated('Use vehicleFlightStateDescriptor instead')
const VehicleFlightState$json = {
  '1': 'VehicleFlightState',
  '2': [
    {'1': 'is_landed', '3': 1, '4': 1, '5': 8, '10': 'isLanded'},
    {'1': 'gear', '3': 2, '4': 1, '5': 5, '9': 0, '10': 'gear', '17': true},
    {'1': 'vtol', '3': 3, '4': 1, '5': 5, '9': 1, '10': 'vtol', '17': true},
    {
      '1': 'transformation',
      '3': 4,
      '4': 1,
      '5': 5,
      '9': 2,
      '10': 'transformation',
      '17': true
    },
  ],
  '8': [
    {'1': '_gear'},
    {'1': '_vtol'},
    {'1': '_transformation'},
  ],
};

/// Descriptor for `VehicleFlightState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleFlightStateDescriptor = $convert.base64Decode(
    'ChJWZWhpY2xlRmxpZ2h0U3RhdGUSGwoJaXNfbGFuZGVkGAEgASgIUghpc0xhbmRlZBIXCgRnZW'
    'FyGAIgASgFSABSBGdlYXKIAQESFwoEdnRvbBgDIAEoBUgBUgR2dG9siAEBEisKDnRyYW5zZm9y'
    'bWF0aW9uGAQgASgFSAJSDnRyYW5zZm9ybWF0aW9uiAEBQgcKBV9nZWFyQgcKBV92dG9sQhEKD1'
    '90cmFuc2Zvcm1hdGlvbg==');

@$core.Deprecated('Use vehicleFlightSettingsDescriptor instead')
const VehicleFlightSettings$json = {
  '1': 'VehicleFlightSettings',
  '2': [
    {
      '1': 'ifcs_coupled',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsCoupled'
    },
    {
      '1': 'ifcs_esp',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsEsp'
    },
    {
      '1': 'ifcs_gravity_compensation',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsGravityCompensation'
    },
    {
      '1': 'ifcs_g_safe',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsGSafe'
    },
    {
      '1': 'ifcs_cruise_mode',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsCruiseMode'
    },
    {
      '1': 'ifcs_spacebreak_enables_boost',
      '3': 6,
      '4': 1,
      '5': 8,
      '10': 'ifcsSpacebreakEnablesBoost'
    },
    {
      '1': 'ifcs_speed_limiter',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsSpeedLimiter'
    },
    {
      '1': 'ifcs_proximity_assist',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsProximityAssist'
    },
    {
      '1': 'ifcs_proximity_assist_landing',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsProximityAssistLanding'
    },
    {
      '1': 'ifcs_stability',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsStability'
    },
    {
      '1': 'ifcs_core',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsCore'
    },
    {
      '1': 'advanced_hud_enabled_scm',
      '3': 12,
      '4': 1,
      '5': 8,
      '10': 'advancedHudEnabledScm'
    },
    {
      '1': 'advanced_hud_enabled_nav',
      '3': 13,
      '4': 1,
      '5': 8,
      '10': 'advancedHudEnabledNav'
    },
    {
      '1': 'advanced_hud_labels',
      '3': 14,
      '4': 1,
      '5': 8,
      '10': 'advancedHudLabels'
    },
    {
      '1': 'course_prediction',
      '3': 15,
      '4': 1,
      '5': 8,
      '10': 'coursePrediction'
    },
    {
      '1': 'ifcs_wind_compensation',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsWindCompensation'
    },
    {
      '1': 'ifcs_g_safe_disabled_by_boost',
      '3': 17,
      '4': 1,
      '5': 8,
      '10': 'ifcsGSafeDisabledByBoost'
    },
    {
      '1': 'ifcs_command_behaviour',
      '3': 18,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Availability',
      '10': 'ifcsCommandBehaviour'
    },
    {
      '1': 'flight_light_amplification',
      '3': 19,
      '4': 1,
      '5': 8,
      '10': 'flightLightAmplification'
    },
  ],
};

/// Descriptor for `VehicleFlightSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleFlightSettingsDescriptor = $convert.base64Decode(
    'ChVWZWhpY2xlRmxpZ2h0U2V0dGluZ3MSRQoMaWZjc19jb3VwbGVkGAEgASgLMiIuc2MuZ2FtZS'
    '50ZWxlbWV0cnkudjEuQXZhaWxhYmlsaXR5UgtpZmNzQ291cGxlZBI9CghpZmNzX2VzcBgCIAEo'
    'CzIiLnNjLmdhbWUudGVsZW1ldHJ5LnYxLkF2YWlsYWJpbGl0eVIHaWZjc0VzcBJeChlpZmNzX2'
    'dyYXZpdHlfY29tcGVuc2F0aW9uGAMgASgLMiIuc2MuZ2FtZS50ZWxlbWV0cnkudjEuQXZhaWxh'
    'YmlsaXR5UhdpZmNzR3Jhdml0eUNvbXBlbnNhdGlvbhJCCgtpZmNzX2dfc2FmZRgEIAEoCzIiLn'
    'NjLmdhbWUudGVsZW1ldHJ5LnYxLkF2YWlsYWJpbGl0eVIJaWZjc0dTYWZlEkwKEGlmY3NfY3J1'
    'aXNlX21vZGUYBSABKAsyIi5zYy5nYW1lLnRlbGVtZXRyeS52MS5BdmFpbGFiaWxpdHlSDmlmY3'
    'NDcnVpc2VNb2RlEkEKHWlmY3Nfc3BhY2VicmVha19lbmFibGVzX2Jvb3N0GAYgASgIUhppZmNz'
    'U3BhY2VicmVha0VuYWJsZXNCb29zdBJQChJpZmNzX3NwZWVkX2xpbWl0ZXIYByABKAsyIi5zYy'
    '5nYW1lLnRlbGVtZXRyeS52MS5BdmFpbGFiaWxpdHlSEGlmY3NTcGVlZExpbWl0ZXISVgoVaWZj'
    'c19wcm94aW1pdHlfYXNzaXN0GAggASgLMiIuc2MuZ2FtZS50ZWxlbWV0cnkudjEuQXZhaWxhYm'
    'lsaXR5UhNpZmNzUHJveGltaXR5QXNzaXN0EmUKHWlmY3NfcHJveGltaXR5X2Fzc2lzdF9sYW5k'
    'aW5nGAkgASgLMiIuc2MuZ2FtZS50ZWxlbWV0cnkudjEuQXZhaWxhYmlsaXR5UhppZmNzUHJveG'
    'ltaXR5QXNzaXN0TGFuZGluZxJJCg5pZmNzX3N0YWJpbGl0eRgKIAEoCzIiLnNjLmdhbWUudGVs'
    'ZW1ldHJ5LnYxLkF2YWlsYWJpbGl0eVINaWZjc1N0YWJpbGl0eRI/CglpZmNzX2NvcmUYCyABKA'
    'syIi5zYy5nYW1lLnRlbGVtZXRyeS52MS5BdmFpbGFiaWxpdHlSCGlmY3NDb3JlEjcKGGFkdmFu'
    'Y2VkX2h1ZF9lbmFibGVkX3NjbRgMIAEoCFIVYWR2YW5jZWRIdWRFbmFibGVkU2NtEjcKGGFkdm'
    'FuY2VkX2h1ZF9lbmFibGVkX25hdhgNIAEoCFIVYWR2YW5jZWRIdWRFbmFibGVkTmF2Ei4KE2Fk'
    'dmFuY2VkX2h1ZF9sYWJlbHMYDiABKAhSEWFkdmFuY2VkSHVkTGFiZWxzEisKEWNvdXJzZV9wcm'
    'VkaWN0aW9uGA8gASgIUhBjb3Vyc2VQcmVkaWN0aW9uElgKFmlmY3Nfd2luZF9jb21wZW5zYXRp'
    'b24YECABKAsyIi5zYy5nYW1lLnRlbGVtZXRyeS52MS5BdmFpbGFiaWxpdHlSFGlmY3NXaW5kQ2'
    '9tcGVuc2F0aW9uEj8KHWlmY3NfZ19zYWZlX2Rpc2FibGVkX2J5X2Jvb3N0GBEgASgIUhhpZmNz'
    'R1NhZmVEaXNhYmxlZEJ5Qm9vc3QSWAoWaWZjc19jb21tYW5kX2JlaGF2aW91chgSIAEoCzIiLn'
    'NjLmdhbWUudGVsZW1ldHJ5LnYxLkF2YWlsYWJpbGl0eVIUaWZjc0NvbW1hbmRCZWhhdmlvdXIS'
    'PAoaZmxpZ2h0X2xpZ2h0X2FtcGxpZmljYXRpb24YEyABKAhSGGZsaWdodExpZ2h0QW1wbGlmaW'
    'NhdGlvbg==');

@$core.Deprecated('Use availabilityDescriptor instead')
const Availability$json = {
  '1': 'Availability',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {'1': 'active', '3': 2, '4': 1, '5': 8, '10': 'active'},
  ],
};

/// Descriptor for `Availability`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List availabilityDescriptor = $convert.base64Decode(
    'CgxBdmFpbGFiaWxpdHkSGAoHZW5hYmxlZBgBIAEoCFIHZW5hYmxlZBIWCgZhY3RpdmUYAiABKA'
    'hSBmFjdGl2ZQ==');

@$core.Deprecated('Use vehicleFlightInstrumentsDescriptor instead')
const VehicleFlightInstruments$json = {
  '1': 'VehicleFlightInstruments',
  '2': [
    {'1': 'speed', '3': 1, '4': 1, '5': 2, '10': 'speed'},
    {'1': 'hydrogen_fuel', '3': 2, '4': 1, '5': 2, '10': 'hydrogenFuel'},
    {
      '1': 'quantum_fuel',
      '3': 3,
      '4': 1,
      '5': 2,
      '9': 0,
      '10': 'quantumFuel',
      '17': true
    },
    {
      '1': 'g_meter',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Gauge',
      '10': 'gMeter'
    },
    {
      '1': 'boost',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VehicleThrusterBoost',
      '10': 'boost'
    },
    {
      '1': 'altitude',
      '3': 6,
      '4': 1,
      '5': 2,
      '9': 1,
      '10': 'altitude',
      '17': true
    },
    {'1': 'radar_altitude', '3': 7, '4': 1, '5': 2, '10': 'radarAltitude'},
    {
      '1': 'vertical_speed_indicator',
      '3': 8,
      '4': 1,
      '5': 2,
      '10': 'verticalSpeedIndicator'
    },
    {
      '1': 'atmospheric_density',
      '3': 9,
      '4': 1,
      '5': 2,
      '10': 'atmosphericDensity'
    },
  ],
  '8': [
    {'1': '_quantum_fuel'},
    {'1': '_altitude'},
  ],
};

/// Descriptor for `VehicleFlightInstruments`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleFlightInstrumentsDescriptor = $convert.base64Decode(
    'ChhWZWhpY2xlRmxpZ2h0SW5zdHJ1bWVudHMSFAoFc3BlZWQYASABKAJSBXNwZWVkEiMKDWh5ZH'
    'JvZ2VuX2Z1ZWwYAiABKAJSDGh5ZHJvZ2VuRnVlbBImCgxxdWFudHVtX2Z1ZWwYAyABKAJIAFIL'
    'cXVhbnR1bUZ1ZWyIAQESNAoHZ19tZXRlchgEIAEoCzIbLnNjLmdhbWUudGVsZW1ldHJ5LnYxLk'
    'dhdWdlUgZnTWV0ZXISQAoFYm9vc3QYBSABKAsyKi5zYy5nYW1lLnRlbGVtZXRyeS52MS5WZWhp'
    'Y2xlVGhydXN0ZXJCb29zdFIFYm9vc3QSHwoIYWx0aXR1ZGUYBiABKAJIAVIIYWx0aXR1ZGWIAQ'
    'ESJQoOcmFkYXJfYWx0aXR1ZGUYByABKAJSDXJhZGFyQWx0aXR1ZGUSOAoYdmVydGljYWxfc3Bl'
    'ZWRfaW5kaWNhdG9yGAggASgCUhZ2ZXJ0aWNhbFNwZWVkSW5kaWNhdG9yEi8KE2F0bW9zcGhlcm'
    'ljX2RlbnNpdHkYCSABKAJSEmF0bW9zcGhlcmljRGVuc2l0eUIPCg1fcXVhbnR1bV9mdWVsQgsK'
    'CV9hbHRpdHVkZQ==');

@$core.Deprecated('Use vehicleThrusterBoostDescriptor instead')
const VehicleThrusterBoost$json = {
  '1': 'VehicleThrusterBoost',
  '2': [
    {'1': 'engaged', '3': 1, '4': 1, '5': 8, '10': 'engaged'},
    {'1': 'output', '3': 2, '4': 1, '5': 2, '10': 'output'},
    {'1': 'reserves', '3': 3, '4': 1, '5': 2, '10': 'reserves'},
    {'1': 'critical', '3': 4, '4': 1, '5': 8, '10': 'critical'},
  ],
};

/// Descriptor for `VehicleThrusterBoost`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleThrusterBoostDescriptor = $convert.base64Decode(
    'ChRWZWhpY2xlVGhydXN0ZXJCb29zdBIYCgdlbmdhZ2VkGAEgASgIUgdlbmdhZ2VkEhYKBm91dH'
    'B1dBgCIAEoAlIGb3V0cHV0EhoKCHJlc2VydmVzGAMgASgCUghyZXNlcnZlcxIaCghjcml0aWNh'
    'bBgEIAEoCFIIY3JpdGljYWw=');

@$core.Deprecated('Use gaugeDescriptor instead')
const Gauge$json = {
  '1': 'Gauge',
  '2': [
    {'1': 'current', '3': 1, '4': 1, '5': 2, '10': 'current'},
    {'1': 'max', '3': 2, '4': 1, '5': 2, '10': 'max'},
  ],
};

/// Descriptor for `Gauge`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gaugeDescriptor = $convert.base64Decode(
    'CgVHYXVnZRIYCgdjdXJyZW50GAEgASgCUgdjdXJyZW50EhAKA21heBgCIAEoAlIDbWF4');

@$core.Deprecated('Use vehicleShieldsDescriptor instead')
const VehicleShields$json = {
  '1': 'VehicleShields',
  '2': [
    {'1': 'level', '3': 1, '4': 1, '5': 2, '10': 'level'},
    {'1': 'faces', '3': 2, '4': 3, '5': 2, '10': 'faces'},
  ],
};

/// Descriptor for `VehicleShields`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleShieldsDescriptor = $convert.base64Decode(
    'Cg5WZWhpY2xlU2hpZWxkcxIUCgVsZXZlbBgBIAEoAlIFbGV2ZWwSFAoFZmFjZXMYAiADKAJSBW'
    'ZhY2Vz');

@$core.Deprecated('Use locationNameDescriptor instead')
const LocationName$json = {
  '1': 'LocationName',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'display_name', '3': 2, '4': 1, '5': 9, '10': 'displayName'},
  ],
};

/// Descriptor for `LocationName`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List locationNameDescriptor = $convert.base64Decode(
    'CgxMb2NhdGlvbk5hbWUSDgoCaWQYASABKAlSAmlkEiEKDGRpc3BsYXlfbmFtZRgCIAEoCVILZG'
    'lzcGxheU5hbWU=');

@$core.Deprecated('Use vehicleQuantumTravelDescriptor instead')
const VehicleQuantumTravel$json = {
  '1': 'VehicleQuantumTravel',
  '2': [
    {
      '1': 'state',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.sc.game.telemetry.v1.QuantumTravelState',
      '10': 'state'
    },
    {'1': 'spool_ratio', '3': 2, '4': 1, '5': 2, '10': 'spoolRatio'},
    {
      '1': 'calibration_ratio',
      '3': 3,
      '4': 1,
      '5': 2,
      '10': 'calibrationRatio'
    },
    {
      '1': 'destination',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.LocationName',
      '9': 0,
      '10': 'destination',
      '17': true
    },
    {
      '1': 'eta_seconds',
      '3': 5,
      '4': 1,
      '5': 2,
      '9': 1,
      '10': 'etaSeconds',
      '17': true
    },
    {
      '1': 'remaining_distance_m',
      '3': 6,
      '4': 1,
      '5': 1,
      '9': 2,
      '10': 'remainingDistanceM',
      '17': true
    },
  ],
  '8': [
    {'1': '_destination'},
    {'1': '_eta_seconds'},
    {'1': '_remaining_distance_m'},
  ],
};

/// Descriptor for `VehicleQuantumTravel`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleQuantumTravelDescriptor = $convert.base64Decode(
    'ChRWZWhpY2xlUXVhbnR1bVRyYXZlbBI+CgVzdGF0ZRgBIAEoDjIoLnNjLmdhbWUudGVsZW1ldH'
    'J5LnYxLlF1YW50dW1UcmF2ZWxTdGF0ZVIFc3RhdGUSHwoLc3Bvb2xfcmF0aW8YAiABKAJSCnNw'
    'b29sUmF0aW8SKwoRY2FsaWJyYXRpb25fcmF0aW8YAyABKAJSEGNhbGlicmF0aW9uUmF0aW8SSQ'
    'oLZGVzdGluYXRpb24YBCABKAsyIi5zYy5nYW1lLnRlbGVtZXRyeS52MS5Mb2NhdGlvbk5hbWVI'
    'AFILZGVzdGluYXRpb26IAQESJAoLZXRhX3NlY29uZHMYBSABKAJIAVIKZXRhU2Vjb25kc4gBAR'
    'I1ChRyZW1haW5pbmdfZGlzdGFuY2VfbRgGIAEoAUgCUhJyZW1haW5pbmdEaXN0YW5jZU2IAQFC'
    'DgoMX2Rlc3RpbmF0aW9uQg4KDF9ldGFfc2Vjb25kc0IXChVfcmVtYWluaW5nX2Rpc3RhbmNlX2'
    '0=');

@$core.Deprecated('Use gameEventDescriptor instead')
const GameEvent$json = {
  '1': 'GameEvent',
  '2': [
    {
      '1': 'type',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.sc.game.telemetry.v1.GameEvent.GameEventType',
      '10': 'type'
    },
  ],
  '4': [GameEvent_GameEventType$json],
};

@$core.Deprecated('Use gameEventDescriptor instead')
const GameEvent_GameEventType$json = {
  '1': 'GameEventType',
  '2': [
    {'1': 'GAME_EVENT_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'GAME_EVENT_TYPE_ACTOR_SPAWN', '2': 1},
    {'1': 'GAME_EVENT_TYPE_ACTOR_DEAD', '2': 2},
    {'1': 'GAME_EVENT_TYPE_ACTOR_ENTER_SEAT', '2': 3},
    {'1': 'GAME_EVENT_TYPE_ACTOR_LEAVE_SEAT', '2': 4},
    {'1': 'GAME_EVENT_TYPE_ACTOR_RESPAWN', '2': 5},
    {'1': 'GAME_EVENT_TYPE_ACTOR_DOWNED', '2': 6},
  ],
};

/// Descriptor for `GameEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gameEventDescriptor = $convert.base64Decode(
    'CglHYW1lRXZlbnQSQQoEdHlwZRgBIAEoDjItLnNjLmdhbWUudGVsZW1ldHJ5LnYxLkdhbWVFdm'
    'VudC5HYW1lRXZlbnRUeXBlUgR0eXBlIoICCg1HYW1lRXZlbnRUeXBlEh8KG0dBTUVfRVZFTlRf'
    'VFlQRV9VTlNQRUNJRklFRBAAEh8KG0dBTUVfRVZFTlRfVFlQRV9BQ1RPUl9TUEFXThABEh4KGk'
    'dBTUVfRVZFTlRfVFlQRV9BQ1RPUl9ERUFEEAISJAogR0FNRV9FVkVOVF9UWVBFX0FDVE9SX0VO'
    'VEVSX1NFQVQQAxIkCiBHQU1FX0VWRU5UX1RZUEVfQUNUT1JfTEVBVkVfU0VBVBAEEiEKHUdBTU'
    'VfRVZFTlRfVFlQRV9BQ1RPUl9SRVNQQVdOEAUSIAocR0FNRV9FVkVOVF9UWVBFX0FDVE9SX0RP'
    'V05FRBAG');

@$core.Deprecated('Use eventsFrameDescriptor instead')
const EventsFrame$json = {
  '1': 'EventsFrame',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.sc.game.telemetry.v1.GameEvent',
      '10': 'events'
    },
  ],
};

/// Descriptor for `EventsFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List eventsFrameDescriptor = $convert.base64Decode(
    'CgtFdmVudHNGcmFtZRI3CgZldmVudHMYASADKAsyHy5zYy5nYW1lLnRlbGVtZXRyeS52MS5HYW'
    '1lRXZlbnRSBmV2ZW50cw==');

@$core.Deprecated('Use actorLocationDescriptor instead')
const ActorLocation$json = {
  '1': 'ActorLocation',
  '2': [
    {
      '1': 'hierarchy',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.sc.game.telemetry.v1.LocationName',
      '10': 'hierarchy'
    },
    {
      '1': 'jurisdiction',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.LocationName',
      '9': 0,
      '10': 'jurisdiction',
      '17': true
    },
    {'1': 'armistice_zone', '3': 3, '4': 1, '5': 8, '10': 'armisticeZone'},
  ],
  '8': [
    {'1': '_jurisdiction'},
  ],
};

/// Descriptor for `ActorLocation`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List actorLocationDescriptor = $convert.base64Decode(
    'Cg1BY3RvckxvY2F0aW9uEkAKCWhpZXJhcmNoeRgBIAMoCzIiLnNjLmdhbWUudGVsZW1ldHJ5Ln'
    'YxLkxvY2F0aW9uTmFtZVIJaGllcmFyY2h5EksKDGp1cmlzZGljdGlvbhgCIAEoCzIiLnNjLmdh'
    'bWUudGVsZW1ldHJ5LnYxLkxvY2F0aW9uTmFtZUgAUgxqdXJpc2RpY3Rpb26IAQESJQoOYXJtaX'
    'N0aWNlX3pvbmUYAyABKAhSDWFybWlzdGljZVpvbmVCDwoNX2p1cmlzZGljdGlvbg==');

@$core.Deprecated('Use actorVitalsDescriptor instead')
const ActorVitals$json = {
  '1': 'ActorVitals',
  '2': [
    {
      '1': 'health',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Gauge',
      '10': 'health'
    },
    {
      '1': 'oxygen',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Gauge',
      '10': 'oxygen'
    },
    {
      '1': 'hunger',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Gauge',
      '10': 'hunger'
    },
    {
      '1': 'thirst',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Gauge',
      '10': 'thirst'
    },
    {
      '1': 'body_temperature',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Gauge',
      '10': 'bodyTemperature'
    },
    {'1': 'heart_rate', '3': 7, '4': 1, '5': 2, '10': 'heartRate'},
    {'1': 'gravity', '3': 8, '4': 1, '5': 2, '10': 'gravity'},
    {'1': 'pressure', '3': 9, '4': 1, '5': 2, '10': 'pressure'},
    {
      '1': 'intoxication_level',
      '3': 10,
      '4': 1,
      '5': 5,
      '10': 'intoxicationLevel'
    },
  ],
  '9': [
    {'1': 6, '2': 7},
  ],
};

/// Descriptor for `ActorVitals`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List actorVitalsDescriptor = $convert.base64Decode(
    'CgtBY3RvclZpdGFscxIzCgZoZWFsdGgYASABKAsyGy5zYy5nYW1lLnRlbGVtZXRyeS52MS5HYX'
    'VnZVIGaGVhbHRoEjMKBm94eWdlbhgCIAEoCzIbLnNjLmdhbWUudGVsZW1ldHJ5LnYxLkdhdWdl'
    'UgZveHlnZW4SMwoGaHVuZ2VyGAMgASgLMhsuc2MuZ2FtZS50ZWxlbWV0cnkudjEuR2F1Z2VSBm'
    'h1bmdlchIzCgZ0aGlyc3QYBCABKAsyGy5zYy5nYW1lLnRlbGVtZXRyeS52MS5HYXVnZVIGdGhp'
    'cnN0EkYKEGJvZHlfdGVtcGVyYXR1cmUYBSABKAsyGy5zYy5nYW1lLnRlbGVtZXRyeS52MS5HYX'
    'VnZVIPYm9keVRlbXBlcmF0dXJlEh0KCmhlYXJ0X3JhdGUYByABKAJSCWhlYXJ0UmF0ZRIYCgdn'
    'cmF2aXR5GAggASgCUgdncmF2aXR5EhoKCHByZXNzdXJlGAkgASgCUghwcmVzc3VyZRItChJpbn'
    'RveGljYXRpb25fbGV2ZWwYCiABKAVSEWludG94aWNhdGlvbkxldmVsSgQIBhAH');

@$core.Deprecated('Use actorEnvironmentDescriptor instead')
const ActorEnvironment$json = {
  '1': 'ActorEnvironment',
  '2': [
    {
      '1': 'external_temperature',
      '3': 1,
      '4': 1,
      '5': 2,
      '10': 'externalTemperature'
    },
    {
      '1': 'ambient_radiation_rate',
      '3': 2,
      '4': 1,
      '5': 2,
      '10': 'ambientRadiationRate'
    },
    {
      '1': 'breathable_atmosphere',
      '3': 3,
      '4': 1,
      '5': 8,
      '10': 'breathableAtmosphere'
    },
  ],
};

/// Descriptor for `ActorEnvironment`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List actorEnvironmentDescriptor = $convert.base64Decode(
    'ChBBY3RvckVudmlyb25tZW50EjEKFGV4dGVybmFsX3RlbXBlcmF0dXJlGAEgASgCUhNleHRlcm'
    '5hbFRlbXBlcmF0dXJlEjQKFmFtYmllbnRfcmFkaWF0aW9uX3JhdGUYAiABKAJSFGFtYmllbnRS'
    'YWRpYXRpb25SYXRlEjMKFWJyZWF0aGFibGVfYXRtb3NwaGVyZRgDIAEoCFIUYnJlYXRoYWJsZU'
    'F0bW9zcGhlcmU=');

@$core.Deprecated('Use contractObjectiveDescriptor instead')
const ContractObjective$json = {
  '1': 'ContractObjective',
  '2': [
    {'1': 'text', '3': 1, '4': 1, '5': 9, '10': 'text'},
  ],
};

/// Descriptor for `ContractObjective`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contractObjectiveDescriptor = $convert
    .base64Decode('ChFDb250cmFjdE9iamVjdGl2ZRISCgR0ZXh0GAEgASgJUgR0ZXh0');

@$core.Deprecated('Use contractDetailsDescriptor instead')
const ContractDetails$json = {
  '1': 'ContractDetails',
  '2': [
    {'1': 'contract_id', '3': 1, '4': 1, '5': 9, '10': 'contractId'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'giver_name', '3': 3, '4': 1, '5': 9, '10': 'giverName'},
    {
      '1': 'current_objective',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ContractObjective',
      '9': 0,
      '10': 'currentObjective',
      '17': true
    },
    {
      '1': 'objectives_completed',
      '3': 5,
      '4': 1,
      '5': 13,
      '10': 'objectivesCompleted'
    },
    {'1': 'objectives_total', '3': 6, '4': 1, '5': 13, '10': 'objectivesTotal'},
    {
      '1': 'ends_at_unix_ms',
      '3': 7,
      '4': 1,
      '5': 3,
      '9': 1,
      '10': 'endsAtUnixMs',
      '17': true
    },
  ],
  '8': [
    {'1': '_current_objective'},
    {'1': '_ends_at_unix_ms'},
  ],
};

/// Descriptor for `ContractDetails`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List contractDetailsDescriptor = $convert.base64Decode(
    'Cg9Db250cmFjdERldGFpbHMSHwoLY29udHJhY3RfaWQYASABKAlSCmNvbnRyYWN0SWQSFAoFdG'
    'l0bGUYAiABKAlSBXRpdGxlEh0KCmdpdmVyX25hbWUYAyABKAlSCWdpdmVyTmFtZRJZChFjdXJy'
    'ZW50X29iamVjdGl2ZRgEIAEoCzInLnNjLmdhbWUudGVsZW1ldHJ5LnYxLkNvbnRyYWN0T2JqZW'
    'N0aXZlSABSEGN1cnJlbnRPYmplY3RpdmWIAQESMQoUb2JqZWN0aXZlc19jb21wbGV0ZWQYBSAB'
    'KA1SE29iamVjdGl2ZXNDb21wbGV0ZWQSKQoQb2JqZWN0aXZlc190b3RhbBgGIAEoDVIPb2JqZW'
    'N0aXZlc1RvdGFsEioKD2VuZHNfYXRfdW5peF9tcxgHIAEoA0gBUgxlbmRzQXRVbml4TXOIAQFC'
    'FAoSX2N1cnJlbnRfb2JqZWN0aXZlQhIKEF9lbmRzX2F0X3VuaXhfbXM=');

@$core.Deprecated('Use actorContractDescriptor instead')
const ActorContract$json = {
  '1': 'ActorContract',
  '2': [
    {'1': 'revision', '3': 1, '4': 1, '5': 13, '10': 'revision'},
    {
      '1': 'details',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ContractDetails',
      '9': 0,
      '10': 'details',
      '17': true
    },
  ],
  '8': [
    {'1': '_details'},
  ],
};

/// Descriptor for `ActorContract`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List actorContractDescriptor = $convert.base64Decode(
    'Cg1BY3RvckNvbnRyYWN0EhoKCHJldmlzaW9uGAEgASgNUghyZXZpc2lvbhJECgdkZXRhaWxzGA'
    'IgASgLMiUuc2MuZ2FtZS50ZWxlbWV0cnkudjEuQ29udHJhY3REZXRhaWxzSABSB2RldGFpbHOI'
    'AQFCCgoIX2RldGFpbHM=');

@$core.Deprecated('Use actorStateDescriptor instead')
const ActorState$json = {
  '1': 'ActorState',
  '2': [
    {'1': 'locomotion', '3': 1, '4': 1, '5': 5, '10': 'locomotion'},
    {'1': 'crew_role', '3': 2, '4': 1, '5': 5, '10': 'crewRole'},
    {'1': 'seat_name', '3': 3, '4': 1, '5': 9, '10': 'seatName'},
    {'1': 'uec_balance', '3': 4, '4': 1, '5': 3, '10': 'uecBalance'},
    {
      '1': 'operator_mode',
      '3': 5,
      '4': 1,
      '5': 5,
      '9': 0,
      '10': 'operatorMode',
      '17': true
    },
    {
      '1': 'location',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ActorLocation',
      '9': 1,
      '10': 'location',
      '17': true
    },
    {
      '1': 'tracked_contract',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ActorContract',
      '9': 2,
      '10': 'trackedContract',
      '17': true
    },
    {'1': 'crime_stat', '3': 8, '4': 1, '5': 13, '10': 'crimeStat'},
    {'1': 'player_name', '3': 9, '4': 1, '5': 9, '10': 'playerName'},
  ],
  '8': [
    {'1': '_operator_mode'},
    {'1': '_location'},
    {'1': '_tracked_contract'},
  ],
};

/// Descriptor for `ActorState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List actorStateDescriptor = $convert.base64Decode(
    'CgpBY3RvclN0YXRlEh4KCmxvY29tb3Rpb24YASABKAVSCmxvY29tb3Rpb24SGwoJY3Jld19yb2'
    'xlGAIgASgFUghjcmV3Um9sZRIbCglzZWF0X25hbWUYAyABKAlSCHNlYXROYW1lEh8KC3VlY19i'
    'YWxhbmNlGAQgASgDUgp1ZWNCYWxhbmNlEigKDW9wZXJhdG9yX21vZGUYBSABKAVIAFIMb3Blcm'
    'F0b3JNb2RliAEBEkQKCGxvY2F0aW9uGAYgASgLMiMuc2MuZ2FtZS50ZWxlbWV0cnkudjEuQWN0'
    'b3JMb2NhdGlvbkgBUghsb2NhdGlvbogBARJTChB0cmFja2VkX2NvbnRyYWN0GAcgASgLMiMuc2'
    'MuZ2FtZS50ZWxlbWV0cnkudjEuQWN0b3JDb250cmFjdEgCUg90cmFja2VkQ29udHJhY3SIAQES'
    'HQoKY3JpbWVfc3RhdBgIIAEoDVIJY3JpbWVTdGF0Eh8KC3BsYXllcl9uYW1lGAkgASgJUgpwbG'
    'F5ZXJOYW1lQhAKDl9vcGVyYXRvcl9tb2RlQgsKCV9sb2NhdGlvbkITChFfdHJhY2tlZF9jb250'
    'cmFjdA==');

@$core.Deprecated('Use actorFrameDescriptor instead')
const ActorFrame$json = {
  '1': 'ActorFrame',
  '2': [
    {
      '1': 'vitals',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ActorVitals',
      '10': 'vitals'
    },
    {
      '1': 'state',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ActorState',
      '10': 'state'
    },
    {
      '1': 'environment',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ActorEnvironment',
      '10': 'environment'
    },
  ],
};

/// Descriptor for `ActorFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List actorFrameDescriptor = $convert.base64Decode(
    'CgpBY3RvckZyYW1lEjkKBnZpdGFscxgBIAEoCzIhLnNjLmdhbWUudGVsZW1ldHJ5LnYxLkFjdG'
    '9yVml0YWxzUgZ2aXRhbHMSNgoFc3RhdGUYAiABKAsyIC5zYy5nYW1lLnRlbGVtZXRyeS52MS5B'
    'Y3RvclN0YXRlUgVzdGF0ZRJICgtlbnZpcm9ubWVudBgDIAEoCzImLnNjLmdhbWUudGVsZW1ldH'
    'J5LnYxLkFjdG9yRW52aXJvbm1lbnRSC2Vudmlyb25tZW50');

@$core.Deprecated('Use weaponsFrameDescriptor instead')
const WeaponsFrame$json = {
  '1': 'WeaponsFrame',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.WeaponsSettings',
      '10': 'settings'
    },
    {'1': 'preset_index', '3': 2, '4': 1, '5': 13, '10': 'presetIndex'},
    {'1': 'preset_name', '3': 3, '4': 1, '5': 9, '10': 'presetName'},
    {
      '1': 'weapons',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.sc.game.telemetry.v1.WeaponState',
      '10': 'weapons'
    },
    {
      '1': 'countermeasures',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.sc.game.telemetry.v1.Countermeasures',
      '10': 'countermeasures'
    },
  ],
};

/// Descriptor for `WeaponsFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List weaponsFrameDescriptor = $convert.base64Decode(
    'CgxXZWFwb25zRnJhbWUSQQoIc2V0dGluZ3MYASABKAsyJS5zYy5nYW1lLnRlbGVtZXRyeS52MS'
    '5XZWFwb25zU2V0dGluZ3NSCHNldHRpbmdzEiEKDHByZXNldF9pbmRleBgCIAEoDVILcHJlc2V0'
    'SW5kZXgSHwoLcHJlc2V0X25hbWUYAyABKAlSCnByZXNldE5hbWUSOwoHd2VhcG9ucxgEIAMoCz'
    'IhLnNjLmdhbWUudGVsZW1ldHJ5LnYxLldlYXBvblN0YXRlUgd3ZWFwb25zEk8KD2NvdW50ZXJt'
    'ZWFzdXJlcxgFIAMoCzIlLnNjLmdhbWUudGVsZW1ldHJ5LnYxLkNvdW50ZXJtZWFzdXJlc1IPY2'
    '91bnRlcm1lYXN1cmVz');

@$core.Deprecated('Use weaponStateDescriptor instead')
const WeaponState$json = {
  '1': 'WeaponState',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'is_powered', '3': 2, '4': 1, '5': 8, '10': 'isPowered'},
    {'1': 'ready_to_fire', '3': 3, '4': 1, '5': 8, '10': 'readyToFire'},
    {
      '1': 'contained_in_preset',
      '3': 4,
      '4': 1,
      '5': 8,
      '10': 'containedInPreset'
    },
  ],
};

/// Descriptor for `WeaponState`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List weaponStateDescriptor = $convert.base64Decode(
    'CgtXZWFwb25TdGF0ZRISCgRuYW1lGAEgASgJUgRuYW1lEh0KCmlzX3Bvd2VyZWQYAiABKAhSCW'
    'lzUG93ZXJlZBIiCg1yZWFkeV90b19maXJlGAMgASgIUgtyZWFkeVRvRmlyZRIuChNjb250YWlu'
    'ZWRfaW5fcHJlc2V0GAQgASgIUhFjb250YWluZWRJblByZXNldA==');

@$core.Deprecated('Use countermeasuresDescriptor instead')
const Countermeasures$json = {
  '1': 'Countermeasures',
  '2': [
    {'1': 'type', '3': 1, '4': 1, '5': 5, '10': 'type'},
    {'1': 'amount', '3': 2, '4': 1, '5': 13, '10': 'amount'},
  ],
};

/// Descriptor for `Countermeasures`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List countermeasuresDescriptor = $convert.base64Decode(
    'Cg9Db3VudGVybWVhc3VyZXMSEgoEdHlwZRgBIAEoBVIEdHlwZRIWCgZhbW91bnQYAiABKA1SBm'
    'Ftb3VudA==');

@$core.Deprecated('Use vehicleAnnunciatorDescriptor instead')
const VehicleAnnunciator$json = {
  '1': 'VehicleAnnunciator',
  '2': [
    {'1': 'pwr', '3': 1, '4': 1, '5': 5, '10': 'pwr'},
    {'1': 'wpn', '3': 2, '4': 1, '5': 5, '10': 'wpn'},
    {'1': 'thr', '3': 3, '4': 1, '5': 5, '10': 'thr'},
    {'1': 'shld', '3': 4, '4': 1, '5': 5, '10': 'shld'},
    {'1': 'cool', '3': 5, '4': 1, '5': 5, '10': 'cool'},
    {'1': 'qdrv', '3': 6, '4': 1, '5': 5, '10': 'qdrv'},
    {'1': 'radr', '3': 7, '4': 1, '5': 5, '10': 'radr'},
    {'1': 'prox', '3': 8, '4': 1, '5': 5, '10': 'prox'},
    {'1': 'hit', '3': 9, '4': 1, '5': 5, '10': 'hit'},
    {'1': 'misl', '3': 10, '4': 1, '5': 5, '10': 'misl'},
  ],
};

/// Descriptor for `VehicleAnnunciator`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List vehicleAnnunciatorDescriptor = $convert.base64Decode(
    'ChJWZWhpY2xlQW5udW5jaWF0b3ISEAoDcHdyGAEgASgFUgNwd3ISEAoDd3BuGAIgASgFUgN3cG'
    '4SEAoDdGhyGAMgASgFUgN0aHISEgoEc2hsZBgEIAEoBVIEc2hsZBISCgRjb29sGAUgASgFUgRj'
    'b29sEhIKBHFkcnYYBiABKAVSBHFkcnYSEgoEcmFkchgHIAEoBVIEcmFkchISCgRwcm94GAggAS'
    'gFUgRwcm94EhAKA2hpdBgJIAEoBVIDaGl0EhIKBG1pc2wYCiABKAVSBG1pc2w=');

@$core.Deprecated('Use weaponsSettingsDescriptor instead')
const WeaponsSettings$json = {
  '1': 'WeaponsSettings',
  '2': [
    {
      '1': 'fallback_convergence_distance',
      '3': 1,
      '4': 1,
      '5': 8,
      '10': 'fallbackConvergenceDistance'
    },
    {'1': 'magnified_ui', '3': 2, '4': 1, '5': 8, '10': 'magnifiedUi'},
    {'1': 'precision_lines', '3': 3, '4': 1, '5': 8, '10': 'precisionLines'},
    {'1': 'staggered_fire', '3': 4, '4': 1, '5': 8, '10': 'staggeredFire'},
    {'1': 'use_lag_pips', '3': 5, '4': 1, '5': 8, '10': 'useLagPips'},
    {'1': 'use_single_pips', '3': 6, '4': 1, '5': 8, '10': 'useSinglePips'},
    {'1': 'use_fading_pips', '3': 7, '4': 1, '5': 8, '10': 'useFadingPips'},
    {'1': 'gimbals_locked', '3': 8, '4': 1, '5': 8, '10': 'gimbalsLocked'},
  ],
};

/// Descriptor for `WeaponsSettings`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List weaponsSettingsDescriptor = $convert.base64Decode(
    'Cg9XZWFwb25zU2V0dGluZ3MSQgodZmFsbGJhY2tfY29udmVyZ2VuY2VfZGlzdGFuY2UYASABKA'
    'hSG2ZhbGxiYWNrQ29udmVyZ2VuY2VEaXN0YW5jZRIhCgxtYWduaWZpZWRfdWkYAiABKAhSC21h'
    'Z25pZmllZFVpEicKD3ByZWNpc2lvbl9saW5lcxgDIAEoCFIOcHJlY2lzaW9uTGluZXMSJQoOc3'
    'RhZ2dlcmVkX2ZpcmUYBCABKAhSDXN0YWdnZXJlZEZpcmUSIAoMdXNlX2xhZ19waXBzGAUgASgI'
    'Ugp1c2VMYWdQaXBzEiYKD3VzZV9zaW5nbGVfcGlwcxgGIAEoCFINdXNlU2luZ2xlUGlwcxImCg'
    '91c2VfZmFkaW5nX3BpcHMYByABKAhSDXVzZUZhZGluZ1BpcHMSJQoOZ2ltYmFsc19sb2NrZWQY'
    'CCABKAhSDWdpbWJhbHNMb2NrZWQ=');

@$core.Deprecated('Use turretFrameDescriptor instead')
const TurretFrame$json = {
  '1': 'TurretFrame',
  '2': [
    {
      '1': 'light_amplification',
      '3': 1,
      '4': 1,
      '5': 8,
      '10': 'lightAmplification'
    },
  ],
};

/// Descriptor for `TurretFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List turretFrameDescriptor = $convert.base64Decode(
    'CgtUdXJyZXRGcmFtZRIvChNsaWdodF9hbXBsaWZpY2F0aW9uGAEgASgIUhJsaWdodEFtcGxpZm'
    'ljYXRpb24=');

@$core.Deprecated('Use videoMemoryDescriptor instead')
const VideoMemory$json = {
  '1': 'VideoMemory',
  '2': [
    {'1': 'used_mb', '3': 1, '4': 1, '5': 13, '10': 'usedMb'},
    {'1': 'budget_mb', '3': 2, '4': 1, '5': 13, '10': 'budgetMb'},
  ],
};

/// Descriptor for `VideoMemory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List videoMemoryDescriptor = $convert.base64Decode(
    'CgtWaWRlb01lbW9yeRIXCgd1c2VkX21iGAEgASgNUgZ1c2VkTWISGwoJYnVkZ2V0X21iGAIgAS'
    'gNUghidWRnZXRNYg==');

@$core.Deprecated('Use networkStatsDescriptor instead')
const NetworkStats$json = {
  '1': 'NetworkStats',
  '2': [
    {'1': 'ping_ms', '3': 1, '4': 1, '5': 2, '10': 'pingMs'},
    {
      '1': 'packet_loss_percent',
      '3': 2,
      '4': 1,
      '5': 2,
      '10': 'packetLossPercent'
    },
    {
      '1': 'bits_per_second_in',
      '3': 3,
      '4': 1,
      '5': 13,
      '10': 'bitsPerSecondIn'
    },
    {
      '1': 'bits_per_second_out',
      '3': 4,
      '4': 1,
      '5': 13,
      '10': 'bitsPerSecondOut'
    },
  ],
};

/// Descriptor for `NetworkStats`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List networkStatsDescriptor = $convert.base64Decode(
    'CgxOZXR3b3JrU3RhdHMSFwoHcGluZ19tcxgBIAEoAlIGcGluZ01zEi4KE3BhY2tldF9sb3NzX3'
    'BlcmNlbnQYAiABKAJSEXBhY2tldExvc3NQZXJjZW50EisKEmJpdHNfcGVyX3NlY29uZF9pbhgD'
    'IAEoDVIPYml0c1BlclNlY29uZEluEi0KE2JpdHNfcGVyX3NlY29uZF9vdXQYBCABKA1SEGJpdH'
    'NQZXJTZWNvbmRPdXQ=');

@$core.Deprecated('Use serverPerformanceDescriptor instead')
const ServerPerformance$json = {
  '1': 'ServerPerformance',
  '2': [
    {'1': 'fps', '3': 1, '4': 1, '5': 2, '10': 'fps'},
    {'1': 'min_frame_time_ms', '3': 2, '4': 1, '5': 2, '10': 'minFrameTimeMs'},
    {'1': 'max_frame_time_ms', '3': 3, '4': 1, '5': 2, '10': 'maxFrameTimeMs'},
    {'1': 'hitch_count', '3': 4, '4': 1, '5': 13, '10': 'hitchCount'},
  ],
};

/// Descriptor for `ServerPerformance`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverPerformanceDescriptor = $convert.base64Decode(
    'ChFTZXJ2ZXJQZXJmb3JtYW5jZRIQCgNmcHMYASABKAJSA2ZwcxIpChFtaW5fZnJhbWVfdGltZV'
    '9tcxgCIAEoAlIObWluRnJhbWVUaW1lTXMSKQoRbWF4X2ZyYW1lX3RpbWVfbXMYAyABKAJSDm1h'
    'eEZyYW1lVGltZU1zEh8KC2hpdGNoX2NvdW50GAQgASgNUgpoaXRjaENvdW50');

@$core.Deprecated('Use gameDebugInfoDescriptor instead')
const GameDebugInfo$json = {
  '1': 'GameDebugInfo',
  '2': [
    {'1': 'fps', '3': 1, '4': 1, '5': 2, '10': 'fps'},
    {'1': 'frame_time_ms', '3': 2, '4': 1, '5': 2, '10': 'frameTimeMs'},
    {'1': 'main_thread_ms', '3': 3, '4': 1, '5': 2, '10': 'mainThreadMs'},
    {'1': 'render_thread_ms', '3': 4, '4': 1, '5': 2, '10': 'renderThreadMs'},
    {'1': 'gpu_ms', '3': 5, '4': 1, '5': 2, '9': 0, '10': 'gpuMs', '17': true},
    {
      '1': 'vram',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.VideoMemory',
      '9': 1,
      '10': 'vram',
      '17': true
    },
    {
      '1': 'network',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.NetworkStats',
      '9': 2,
      '10': 'network',
      '17': true
    },
    {
      '1': 'server',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.ServerPerformance',
      '9': 3,
      '10': 'server',
      '17': true
    },
    {
      '1': 'universe_time_unix_ms',
      '3': 9,
      '4': 1,
      '5': 3,
      '10': 'universeTimeUnixMs'
    },
    {
      '1': 'shard_id',
      '3': 10,
      '4': 1,
      '5': 9,
      '9': 4,
      '10': 'shardId',
      '17': true
    },
    {
      '1': 'shard_name',
      '3': 11,
      '4': 1,
      '5': 9,
      '9': 5,
      '10': 'shardName',
      '17': true
    },
  ],
  '8': [
    {'1': '_gpu_ms'},
    {'1': '_vram'},
    {'1': '_network'},
    {'1': '_server'},
    {'1': '_shard_id'},
    {'1': '_shard_name'},
  ],
};

/// Descriptor for `GameDebugInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gameDebugInfoDescriptor = $convert.base64Decode(
    'Cg1HYW1lRGVidWdJbmZvEhAKA2ZwcxgBIAEoAlIDZnBzEiIKDWZyYW1lX3RpbWVfbXMYAiABKA'
    'JSC2ZyYW1lVGltZU1zEiQKDm1haW5fdGhyZWFkX21zGAMgASgCUgxtYWluVGhyZWFkTXMSKAoQ'
    'cmVuZGVyX3RocmVhZF9tcxgEIAEoAlIOcmVuZGVyVGhyZWFkTXMSGgoGZ3B1X21zGAUgASgCSA'
    'BSBWdwdU1ziAEBEjoKBHZyYW0YBiABKAsyIS5zYy5nYW1lLnRlbGVtZXRyeS52MS5WaWRlb01l'
    'bW9yeUgBUgR2cmFtiAEBEkEKB25ldHdvcmsYByABKAsyIi5zYy5nYW1lLnRlbGVtZXRyeS52MS'
    '5OZXR3b3JrU3RhdHNIAlIHbmV0d29ya4gBARJECgZzZXJ2ZXIYCCABKAsyJy5zYy5nYW1lLnRl'
    'bGVtZXRyeS52MS5TZXJ2ZXJQZXJmb3JtYW5jZUgDUgZzZXJ2ZXKIAQESMQoVdW5pdmVyc2VfdG'
    'ltZV91bml4X21zGAkgASgDUhJ1bml2ZXJzZVRpbWVVbml4TXMSHgoIc2hhcmRfaWQYCiABKAlI'
    'BFIHc2hhcmRJZIgBARIiCgpzaGFyZF9uYW1lGAsgASgJSAVSCXNoYXJkTmFtZYgBAUIJCgdfZ3'
    'B1X21zQgcKBV92cmFtQgoKCF9uZXR3b3JrQgkKB19zZXJ2ZXJCCwoJX3NoYXJkX2lkQg0KC19z'
    'aGFyZF9uYW1l');

@$core.Deprecated('Use gameFrameDescriptor instead')
const GameFrame$json = {
  '1': 'GameFrame',
  '2': [
    {'1': 'state', '3': 1, '4': 1, '5': 5, '10': 'state'},
    {'1': 'menu_open', '3': 2, '4': 1, '5': 8, '10': 'menuOpen'},
    {'1': 'game_mode', '3': 3, '4': 1, '5': 9, '10': 'gameMode'},
    {
      '1': 'debug',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.sc.game.telemetry.v1.GameDebugInfo',
      '9': 0,
      '10': 'debug',
      '17': true
    },
  ],
  '8': [
    {'1': '_debug'},
  ],
  '9': [
    {'1': 4, '2': 5},
  ],
};

/// Descriptor for `GameFrame`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List gameFrameDescriptor = $convert.base64Decode(
    'CglHYW1lRnJhbWUSFAoFc3RhdGUYASABKAVSBXN0YXRlEhsKCW1lbnVfb3BlbhgCIAEoCFIIbW'
    'VudU9wZW4SGwoJZ2FtZV9tb2RlGAMgASgJUghnYW1lTW9kZRI+CgVkZWJ1ZxgFIAEoCzIjLnNj'
    'LmdhbWUudGVsZW1ldHJ5LnYxLkdhbWVEZWJ1Z0luZm9IAFIFZGVidWeIAQFCCAoGX2RlYnVnSg'
    'QIBBAF');
