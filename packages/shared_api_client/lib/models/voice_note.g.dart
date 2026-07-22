// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VoiceNote _$VoiceNoteFromJson(Map<String, dynamic> json) => _VoiceNote(
      id: json['id'] as String,
      transcript: json['transcript'] as String,
      capturedAt: DateTime.parse(json['captured_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$VoiceNoteToJson(_VoiceNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'transcript': instance.transcript,
      'captured_at': instance.capturedAt.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
