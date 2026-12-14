import 'dart:async';
import 'dart:math';

import 'package:get/get.dart';

import 'recordings_controller.dart';

class RecordController extends GetxController {
  static const barCount = 46;

  final elapsed = Duration.zero.obs;
  final isPaused = false.obs;
  final amplitudes = List<double>.filled(barCount, 0.1).obs; // 0.0 - 1.0

  final RecordingsController _list = Get.find<RecordingsController>();
  final _rand = Random();

  Timer? _clock;
  Timer? _wave;

  String get timeLabel {
    final m = elapsed.value.inMinutes.toString().padLeft(2, '0');
    final s = (elapsed.value.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void onInit() {
    super.onInit();
    _start();
  }

  void _start() {
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isPaused.value) elapsed.value += const Duration(seconds: 1);
    });

    // MOCK waveform. Replace with real mic amplitude
    // (e.g. `record` package -> onAmplitudeChanged).
    _wave = Timer.periodic(const Duration(milliseconds: 90), (_) {
      if (isPaused.value) return;
      final next = 0.15 + _rand.nextDouble() * 0.85;
      amplitudes.assignAll([...amplitudes.skip(1), next]);
    });
  }

  void togglePause() => isPaused.toggle();

  void stop() {
    _stopTimers();
    _list.addRecording(elapsed.value);
    Get.back();
  }

  void cancel() {
    _stopTimers();
    Get.back();
  }

  void _stopTimers() {
    _clock?.cancel();
    _wave?.cancel();
  }

  @override
  void onClose() {
    _stopTimers();
    super.onClose();
  }
}