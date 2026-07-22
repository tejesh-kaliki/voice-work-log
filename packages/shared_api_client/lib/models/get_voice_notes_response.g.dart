// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_voice_notes_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetVoiceNotesResponse _$GetVoiceNotesResponseFromJson(
        Map<String, dynamic> json) =>
    _GetVoiceNotesResponse(
      notes: (json['notes'] as List<dynamic>)
          .map((e) => VoiceNote.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GetVoiceNotesResponseToJson(
        _GetVoiceNotesResponse instance) =>
    <String, dynamic>{
      'notes': instance.notes,
    };
