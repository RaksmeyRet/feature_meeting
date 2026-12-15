import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:record/record.dart';

import 'audio_recording_service.dart';
import 'background_recording_task.dart';

AudioRecordingService createAudioRecordingService() {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return _AndroidAudioRecordingService();
  }
  return _UnsupportedAudioRecordingService();
}

void initializeAudioRecordingService() {
  if (defaultTargetPlatform != TargetPlatform.android) return;

  FlutterForegroundTask.initCommunicationPort();
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: 'meeting_recording',
      channelName: 'Recording',
      channelDescription: 'Shown while audio is being recorded.',
      onlyAlertOnce: true,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: false,
      playSound: false,
    ),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.repeat(500),
      allowWakeLock: true,
      allowWifiLock: false,
    ),
  );
}

class _AndroidAudioRecordingService implements AudioRecordingService {
  final _amplitudeController = StreamController<double>.broadcast();
  final Map<String, Completer<void>> _commandCompleters = {};
  Completer<void>? _startCompleter;
  Completer<String>? _stopCompleter;
  bool _isRunning = false;
  bool _hasTaskCallback = false;

  @override
  Stream<double> get amplitudeChanges => _amplitudeController.stream;

  @override
  Future<void> start() async {
    final permissionRecorder = AudioRecorder();
    try {
      if (!await permissionRecorder.hasPermission()) {
        throw StateError('Microphone permission was denied.');
      }
    } finally {
      await permissionRecorder.dispose();
    }

    var notificationPermission =
        await FlutterForegroundTask.checkNotificationPermission();
    if (notificationPermission != NotificationPermission.granted) {
      notificationPermission =
          await FlutterForegroundTask.requestNotificationPermission();
    }
    if (notificationPermission != NotificationPermission.granted) {
      throw StateError(
        'Notification permission is required for background recording.',
      );
    }

    _startCompleter = Completer<void>();
    FlutterForegroundTask.addTaskDataCallback(_onTaskData);
    _hasTaskCallback = true;

    final result = await FlutterForegroundTask.startService(
      serviceId: 481,
      serviceTypes: [ForegroundServiceTypes.microphone],
      notificationTitle: 'Recording in progress',
      notificationText: 'Return to the app to stop recording.',
      callback: startBackgroundRecordingTask,
    );
    if (result case ServiceRequestFailure(:final error)) {
      _removeTaskCallback();
      throw error;
    }

    try {
      await _startCompleter!.future.timeout(const Duration(seconds: 15));
      _isRunning = true;
    } catch (_) {
      await FlutterForegroundTask.stopService();
      _removeTaskCallback();
      rethrow;
    }
  }

  @override
  Future<void> pause() => _sendCommand('pause', 'paused');

  @override
  Future<void> resume() => _sendCommand('resume', 'resumed');

  Future<void> _sendCommand(String command, String responseType) async {
    final completer = Completer<void>();
    _commandCompleters[responseType] = completer;
    FlutterForegroundTask.sendDataToTask(command);
    try {
      await completer.future.timeout(const Duration(seconds: 5));
    } finally {
      _commandCompleters.remove(responseType);
    }
  }

  @override
  Future<String?> stop() async {
    if (!_isRunning) {
      throw StateError('No Android recording service is running.');
    }

    final completer = Completer<String>();
    _stopCompleter = completer;
    FlutterForegroundTask.sendDataToTask('stop');
    try {
      final audioPath = await completer.future.timeout(
        const Duration(seconds: 15),
      );

      final result = await FlutterForegroundTask.stopService();
      if (result case ServiceRequestFailure(:final error)) {
        throw error;
      }
      _isRunning = false;
      return audioPath;
    } catch (error) {
      _isRunning = false;
      if (await FlutterForegroundTask.isRunningService) {
        final result = await FlutterForegroundTask.stopService();
        if (result case ServiceRequestFailure(:final error)) {
          throw error;
        }
      }
      rethrow;
    }
  }

  @override
  Future<void> cancel() async {
    if (!_isRunning) return;
    final audioPath = await stop();
    if (audioPath == null) return;

    final audioFile = File(audioPath);
    if (await audioFile.exists()) await audioFile.delete();
  }

  void _onTaskData(Object data) {
    if (data is! Map) return;
    final type = data['type'];

    if (type == 'amplitude' && data['value'] is num) {
      _amplitudeController.add((data['value'] as num).toDouble());
    } else if (type == 'amplitudeError') {
      _amplitudeController.addError(
        StateError('${data['message'] ?? 'Microphone level unavailable'}'),
      );
    } else if (type == 'started') {
      if (!(_startCompleter?.isCompleted ?? true)) {
        _startCompleter!.complete();
      }
    } else if (type == 'stopped' && data['audioPath'] is String) {
      if (!(_stopCompleter?.isCompleted ?? true)) {
        _stopCompleter!.complete(data['audioPath'] as String);
      }
    } else if (type == 'paused' || type == 'resumed') {
      final completer = _commandCompleters.remove(type);
      if (completer != null && !completer.isCompleted) completer.complete();
    } else if (type == 'error') {
      final error = StateError(
        '${data['message'] ?? 'Unknown recording error'}',
      );
      final command = data['command'];
      if (command == 'start' && !(_startCompleter?.isCompleted ?? true)) {
        _startCompleter!.completeError(error);
      } else if (command == 'stop' && !(_stopCompleter?.isCompleted ?? true)) {
        _stopCompleter!.completeError(error);
      } else if (command == 'pause' || command == 'resume') {
        final responseType = command == 'pause' ? 'paused' : 'resumed';
        final completer = _commandCompleters.remove(responseType);
        if (completer != null && !completer.isCompleted) {
          completer.completeError(error);
        }
      }
    }
  }

  void _removeTaskCallback() {
    if (!_hasTaskCallback) return;
    FlutterForegroundTask.removeTaskDataCallback(_onTaskData);
    _hasTaskCallback = false;
  }

  @override
  Future<void> dispose() async {
    _removeTaskCallback();
    await _amplitudeController.close();
  }
}

class _UnsupportedAudioRecordingService implements AudioRecordingService {
  @override
  Stream<double> get amplitudeChanges => const Stream<double>.empty();

  @override
  Future<void> start() => Future.error(
    UnsupportedError('Audio recording is supported on Android and web.'),
  );

  @override
  Future<void> pause() => Future.error(
    UnsupportedError('Audio recording is supported on Android and web.'),
  );

  @override
  Future<void> resume() => Future.error(
    UnsupportedError('Audio recording is supported on Android and web.'),
  );

  @override
  Future<String?> stop() => Future.error(
    UnsupportedError('Audio recording is supported on Android and web.'),
  );

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}
}
