import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'log_entry.dart';
import 'log_store.dart';
import 'voice_api.dart';

part 'recorder_controller.g.dart';

/// The recorder's lifecycle. The UI maps each phase to a distinct mic state.
enum RecorderPhase { idle, recording, processing, success, error }

/// Immutable snapshot the mic widget renders from.
class RecorderState {
  const RecorderState({
    this.phase = RecorderPhase.idle,
    this.amplitude = 0,
    this.elapsed = Duration.zero,
    this.errorMessage,
  });

  final RecorderPhase phase;

  /// Live input level, normalized 0..1 (drives the amplitude ring).
  final double amplitude;
  final Duration elapsed;
  final String? errorMessage;

  RecorderState copyWith({
    RecorderPhase? phase,
    double? amplitude,
    Duration? elapsed,
    String? errorMessage,
  }) =>
      RecorderState(
        phase: phase ?? this.phase,
        amplitude: amplitude ?? this.amplitude,
        elapsed: elapsed ?? this.elapsed,
        errorMessage: errorMessage,
      );
}

@riverpod
class RecorderController extends _$RecorderController {
  final _recorder = AudioRecorder();
  StreamSubscription<Amplitude>? _ampSub;
  Timer? _ticker;
  DateTime? _startedAt;
  String? _clipPath;

  @override
  RecorderState build() {
    ref.onDispose(() {
      _ampSub?.cancel();
      _ticker?.cancel();
      _recorder.dispose();
    });
    return const RecorderState();
  }

  /// Toggles recording: idle → recording, recording → stop & transcribe.
  Future<void> toggle() async {
    switch (state.phase) {
      case RecorderPhase.idle:
      case RecorderPhase.error:
      case RecorderPhase.success:
        await _start();
      case RecorderPhase.recording:
        await _stopAndSend();
      case RecorderPhase.processing:
        break; // ignore taps while a clip is in flight
    }
  }

  Future<void> _start() async {
    if (!await _recorder.hasPermission()) {
      state = const RecorderState(
        phase: RecorderPhase.error,
        errorMessage: 'Microphone permission denied',
      );
      return;
    }

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/worklog_${DateTime.now().millisecondsSinceEpoch}.wav';
    _clipPath = path;

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.wav, numChannels: 1),
      path: path,
    );

    _startedAt = DateTime.now();
    state = const RecorderState(phase: RecorderPhase.recording);

    _ampSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 120))
        .listen((amp) => state = state.copyWith(amplitude: _normalize(amp.current)));

    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (_startedAt != null) {
        state = state.copyWith(elapsed: DateTime.now().difference(_startedAt!));
      }
    });
  }

  Future<void> _stopAndSend() async {
    await _ampSub?.cancel();
    _ampSub = null;
    _ticker?.cancel();
    _ticker = null;

    final path = await _recorder.stop() ?? _clipPath;
    state = state.copyWith(phase: RecorderPhase.processing, amplitude: 0);

    if (path == null) {
      _fail('Recording was lost');
      return;
    }

    try {
      final transcript = await ref.read(voiceApiProvider).transcribe(path);
      if (transcript.trim().isEmpty) {
        _fail('Nothing was heard — try again');
        return;
      }
      ref.read(logStoreProvider.notifier).add(
            LogEntry(capturedAt: DateTime.now(), transcript: transcript.trim()),
          );
      state = const RecorderState(phase: RecorderPhase.success);
      // Brief success flash, then return to idle.
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (state.phase == RecorderPhase.success) {
          state = const RecorderState();
        }
      });
    } on TranscriptionException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong');
    } finally {
      _deleteClip(path);
    }
  }

  void _fail(String message) {
    state = RecorderState(phase: RecorderPhase.error, errorMessage: message);
  }

  Future<void> _deleteClip(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Best-effort cleanup of the temp clip.
    }
  }

  /// Maps dBFS (~ -45 quiet .. 0 loud) onto 0..1 for the ring.
  double _normalize(double dbfs) {
    const floor = -45.0;
    final clamped = dbfs.clamp(floor, 0.0);
    return (clamped - floor) / -floor;
  }
}
