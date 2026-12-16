import 'audio_recording_service_android.dart' as platform;

abstract interface class AudioRecordingService {
  Stream<double> get amplitudeChanges;

  Future<void> start();
  Future<void> pause();
  Future<void> resume();
  Future<String?> stop();
  Future<void> cancel();
  Future<void> dispose();
}

class MicrophonePermissionDeniedException implements Exception {
  const MicrophonePermissionDeniedException();

  @override
  String toString() => 'Microphone permission was denied.';
}

AudioRecordingService createAudioRecordingService() =>
    platform.createAudioRecordingService();

void initializeAudioRecordingService() =>
    platform.initializeAudioRecordingService();
