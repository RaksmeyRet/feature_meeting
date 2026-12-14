import 'package:get/get.dart';

import '../controllers/recordings_controller.dart';

class RecordingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RecordingsController>(() => RecordingsController());
  }
}