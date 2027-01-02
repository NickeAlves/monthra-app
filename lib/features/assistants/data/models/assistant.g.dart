// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assistant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Assistant _$AssistantFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Assistant', json, ($checkedConvert) {
      final val = _Assistant(
        id: $checkedConvert('id', (v) => v as String),
        clientName: $checkedConvert('clientName', (v) => v as String),
        clientHost: $checkedConvert('clientHost', (v) => v as String),
        scopes: $checkedConvert(
          'scopes',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        paused: $checkedConvert('paused', (v) => v as bool),
        connectedAt: $checkedConvert(
          'connectedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        lastUsedAt: $checkedConvert(
          'lastUsedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AssistantToJson(_Assistant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clientName': instance.clientName,
      'clientHost': instance.clientHost,
      'scopes': instance.scopes,
      'paused': instance.paused,
      'connectedAt': instance.connectedAt?.toIso8601String(),
      'lastUsedAt': instance.lastUsedAt?.toIso8601String(),
    };

_AssistantList _$AssistantListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AssistantList', json, ($checkedConvert) {
      final val = _AssistantList(
        mcpUrl: $checkedConvert('mcpUrl', (v) => v as String),
        assistants: $checkedConvert(
          'assistants',
          (v) => (v as List<dynamic>)
              .map((e) => Assistant.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AssistantListToJson(_AssistantList instance) =>
    <String, dynamic>{
      'mcpUrl': instance.mcpUrl,
      'assistants': instance.assistants.map((e) => e.toJson()).toList(),
    };

_AssistantRequest _$AssistantRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AssistantRequest', json, ($checkedConvert) {
      final val = _AssistantRequest(
        clientName: $checkedConvert('clientName', (v) => v as String),
        clientHost: $checkedConvert('clientHost', (v) => v as String),
        scopes: $checkedConvert(
          'scopes',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AssistantRequestToJson(_AssistantRequest instance) =>
    <String, dynamic>{
      'clientName': instance.clientName,
      'clientHost': instance.clientHost,
      'scopes': instance.scopes,
    };
