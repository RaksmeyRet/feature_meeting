import 'audio_recording_service_web.dart'
    if (dart.library.io) 'audio_recording_service_android.dart'
    as platform;

abstract interface class AudioRecordingService {
  Stream<double> get amplitudeChanges;

  Future<void> start();
  Future<void> pause();
  Future<void> resume();
  Future<String?> stop();
  Future<void> cancel();
  Future<void> dispose();
}

AudioRecordingService createAudioRecordingService() =>
    platform.createAudioRecordingService();

void initializeAudioRecordingService() =>
    platform.initializeAudioRecordingService();
