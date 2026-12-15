import 'package:get/get.dart';

import '../controllers/record_controller.dart';
import '../services/audio_recording_service.dart';

class RecordBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AudioRecordingService>()) {
      Get.lazyPut<AudioRecordingService>(createAudioRecordingService);
    }
    Get.lazyPut<RecordController>(
      () => RecordController(audioRecordingService: Get.find()),
    );
  }
}
