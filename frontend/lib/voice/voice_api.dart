import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'voice_api.g.dart';

/// Backend base URL. Override at run time:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);

/// Thrown when transcription fails so the UI can surface a readable message.
class TranscriptionException implements Exception {
  TranscriptionException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Talks to the backend voice endpoints. Kept separate from the auth-aware
/// RestClient: this utility is single-user and LAN-only.
class VoiceApi {
  VoiceApi(this._dio);
  final Dio _dio;

  /// Uploads [audioPath] to POST /v1/voice/transcribe and returns the transcript.
  Future<String> transcribe(String audioPath) async {
    final form = FormData.fromMap({
      'audio': await MultipartFile.fromFile(audioPath, filename: 'note.wav'),
    });
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/voice/transcribe',
        data: form,
      );
      final transcript = res.data?['transcript'] as String?;
      if (transcript == null) {
        throw TranscriptionException('No transcript in response');
      }
      return transcript;
    } on DioException catch (e) {
      final serverMsg = (e.response?.data is Map)
          ? (e.response!.data as Map)['error'] as String?
          : null;
      throw TranscriptionException(serverMsg ?? 'Transcription server unreachable');
    }
  }
}

@Riverpod(keepAlive: true)
VoiceApi voiceApi(Ref ref) {
  final dio = Dio(BaseOptions(
    baseUrl: apiBaseUrl,
    // STT can take a while; be patient before declaring the server down.
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 120),
  ));
  return VoiceApi(dio);
}
