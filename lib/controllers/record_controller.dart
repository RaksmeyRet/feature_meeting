import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/audio_recording_service.dart';
import 'recordings_controller.dart';

class RecordController extends GetxController {
  static const barCount = 46;

  RecordController({required AudioRecordingService audioRecordingService})
    : _audioRecordingService = audioRecordingService;

  final elapsed = Duration.zero.obs;
  final isPaused = false.obs;
  final isReady = false.obs;
  final amplitudes = List<double>.filled(barCount, 0.1).obs;

  final RecordingsController _list = Get.find<RecordingsController>();
  final AudioRecordingService _audioRecordingService;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _clock;
  StreamSubscription<double>? _amplitudeSubscription;
  bool _hasFinished = false;

  String get timeLabel {
    final m = elapsed.value.inMinutes.toString().padLeft(2, '0');
    final s = (elapsed.value.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      await _audioRecordingService.start();
      if (_hasFinished) {
        await _audioRecordingService.cancel();
        return;
      }

      isReady.value = true;
      _stopwatch.start();
      _clock = Timer.periodic(const Duration(milliseconds: 100), (_) {
        final currentElapsed = _stopwatch.elapsed;
        if (currentElapsed.inSeconds != elapsed.value.inSeconds) {
          elapsed.value = currentElapsed;
        }
      });
      _amplitudeSubscription = _audioRecordingService.amplitudeChanges.listen(
        _updateAmplitudes,
        onError: (Object error, StackTrace stackTrace) {
          _showError('Microphone error', error);
        },
      );
    } catch (error) {
      _hasFinished = true;
      Get.back();
      if (error is MicrophonePermissionDeniedException) {
        _showMicrophonePermissionDialog();
      } else {
        _showError('Could not start recording', error);
      }
    }
  }

  void _showMicrophonePermissionDialog() {
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Microphone permission needed'),
        content: const Text(
          'Allow microphone access in your app settings to record audio.',
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Not now')),
          TextButton(
            onPressed: () async {
              Get.back();
              final opened = await openAppSettings();
              if (!opened) {
                _showError(
                  'Could not open settings',
                  'Allow microphone access in Android app settings.',
                );
              }
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _updateAmplitudes(double value) {
    if (isPaused.value) return;
    amplitudes.assignAll([...amplitudes.skip(1), value]);
  }

  Future<void> togglePause() async {
    if (!isReady.value || _hasFinished) return;
    try {
      if (isPaused.value) {
        await _audioRecordingService.resume();
        _stopwatch.start();
      } else {
        await _audioRecordingService.pause();
        _stopwatch.stop();
      }
      isPaused.toggle();
    } catch (error) {
      _showError('Could not update recording', error);
    }
  }

  Future<void> stop() async {
    if (_hasFinished || !isReady.value) return;
    _hasFinished = true;
    _stopwatch.stop();
    elapsed.value = _stopwatch.elapsed;
    _stopTimers();

    try {
      final audioPath = await _audioRecordingService.stop();
      if (audioPath == null || audioPath.isEmpty) {
        throw StateError('The audio recorder did not return a recording.');
      }
      final recording = _list.addRecording(elapsed.value, audioPath: audioPath);
      Get.offNamed('/processing', arguments: recording);
    } catch (error) {
      Get.back();
      _showError('Could not save recording', error);
    }
  }

  Future<void> cancel() async {
    if (_hasFinished) return;
    _hasFinished = true;
    _stopwatch.stop();
    _stopTimers();

    try {
      await _audioRecordingService.cancel();
    } catch (error) {
      _showError('Could not cancel recording', error);
    } finally {
      Get.back();
    }
  }

  void _stopTimers() {
    _clock?.cancel();
    _clock = null;
    unawaited(_amplitudeSubscription?.cancel());
    _amplitudeSubscription = null;
  }

  void _showError(String title, Object error) {
    Get.snackbar(title, '$error', snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    _stopTimers();
    unawaited(_disposeAudioService());
    super.onClose();
  }

  Future<void> _disposeAudioService() async {
    try {
      if (!_hasFinished && isReady.value) {
        await _audioRecordingService.cancel();
      }
      await _audioRecordingService.dispose();
    } catch (error) {
      debugPrint('Failed to close audio recording service: $error');
    }
  }
}
