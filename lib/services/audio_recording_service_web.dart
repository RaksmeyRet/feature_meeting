import 'package:record/record.dart';

import 'audio_recording_service.dart';

AudioRecordingService createAudioRecordingService() =>
    _WebAudioRecordingService();

void initializeAudioRecordingService() {}

class _WebAudioRecordingService implements AudioRecordingService {
  final AudioRecorder _recorder = AudioRecorder();

  @override
  Stream<double> get amplitudeChanges => _recorder
      .onAmplitudeChanged(const Duration(milliseconds: 90))
      .map(
        (amplitude) =>
            ((amplitude.current + 60) / 60).clamp(0.1, 1.0).toDouble(),
      );

  @override
  Future<void> start() async {
    if (!await _recorder.hasPermission()) {
      throw StateError('Microphone permission was denied.');
    }
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.wav),
      path: 'meeting-recording.wav',
    );
  }

  @override
  Future<void> pause() => _recorder.pause();

  @override
  Future<void> resume() => _recorder.resume();

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  Future<void> cancel() => _recorder.cancel();

  @override
  Future<void> dispose() => _recorder.dispose();
}
