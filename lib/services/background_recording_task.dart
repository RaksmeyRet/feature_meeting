import 'dart:async';
import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

@pragma('vm:entry-point')
void startBackgroundRecordingTask() {
  FlutterForegroundTask.setTaskHandler(BackgroundRecordingTaskHandler());
}

class BackgroundRecordingTaskHandler extends TaskHandler {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isStopped = false;
  bool _reportedAmplitudeError = false;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    try {
      if (!await _recorder.hasPermission()) {
        throw StateError('Microphone permission was denied.');
      }

      final directory = await getApplicationSupportDirectory();
      final recordingsDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}recordings',
      );
      await recordingsDirectory.create(recursive: true);

      final fileName = 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final audioPath =
          '${recordingsDirectory.path}${Platform.pathSeparator}$fileName';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: audioPath,
      );

      FlutterForegroundTask.sendDataToMain({'type': 'started'});
    } catch (error) {
      FlutterForegroundTask.sendDataToMain({
        'type': 'error',
        'command': 'start',
        'message': '$error',
      });
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    unawaited(_sendAmplitude());
  }

  Future<void> _sendAmplitude() async {
    try {
      final amplitude = await _recorder.getAmplitude();
      final value = ((amplitude.current + 60) / 60).clamp(0.1, 1.0).toDouble();
      FlutterForegroundTask.sendDataToMain({
        'type': 'amplitude',
        'value': value,
      });
    } catch (error) {
      if (_reportedAmplitudeError) return;
      _reportedAmplitudeError = true;
      FlutterForegroundTask.sendDataToMain({
        'type': 'amplitudeError',
        'message': '$error',
      });
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    try {
      if (!_isStopped) {
        final audioPath = await _recorder.stop();
        if (audioPath != null) {
          FlutterForegroundTask.sendDataToMain({
            'type': 'interrupted',
            'audioPath': audioPath,
          });
        }
      }
    } catch (error) {
      FlutterForegroundTask.sendDataToMain({
        'type': 'error',
        'command': 'stop',
        'message': '$error',
      });
    } finally {
      await _recorder.dispose();
    }
  }

  @override
  void onReceiveData(Object data) {
    if (data is! String) return;
    unawaited(_handleCommand(data));
  }

  Future<void> _handleCommand(String command) async {
    try {
      switch (command) {
        case 'pause':
          await _recorder.pause();
          FlutterForegroundTask.sendDataToMain({'type': 'paused'});
          break;
        case 'resume':
          await _recorder.resume();
          FlutterForegroundTask.sendDataToMain({'type': 'resumed'});
          break;
        case 'stop':
          final audioPath = await _recorder.stop();
          _isStopped = true;
          if (audioPath == null || audioPath.isEmpty) {
            throw StateError('The recorder did not return an audio file.');
          }
          FlutterForegroundTask.sendDataToMain({
            'type': 'stopped',
            'audioPath': audioPath,
          });
          break;
      }
    } catch (error) {
      FlutterForegroundTask.sendDataToMain({
        'type': 'error',
        'command': command,
        'message': '$error',
      });
    }
  }
}
