// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:meeting_feature/main.dart';
import 'package:meeting_feature/services/audio_recording_service.dart';
import 'package:meeting_feature/widgets/record_button.dart';
import 'package:meeting_feature/widgets/record_controls.dart';

void main() {
  setUp(() async {
    Get.reset();
  });

  testWidgets('Recordings screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('All Recordings'), findsOneWidget);
    expect(find.text('UPLOADED'), findsOneWidget);
  });

  testWidgets('Recording button is hidden while searching', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(RecordButton), findsNothing);
  });

  testWidgets('Selected recordings can be deleted in bulk', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voice 006'));
    await tester.pumpAndSettle();

    expect(find.text('Delete selected (1)'), findsOneWidget);
    await tester.tap(find.text('Delete selected (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Voice 006'), findsNothing);
    expect(find.text('Street 1986').first, findsOneWidget);
    expect(find.text('Select'), findsOneWidget);
  });

  testWidgets('Stopping recording shows its summary after processing', (
    WidgetTester tester,
  ) async {
    Get.put<AudioRecordingService>(_FakeAudioRecordingService());
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(RecordButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(StopButton));
    await tester.pumpAndSettle();

    expect(find.text('កំពុងដំណើរការ...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('ការសង្ខេបសំឡេង'), findsOneWidget);
    expect(find.text('New Recording'), findsOneWidget);
    expect(find.text('ចំណុចសំខាន់ៗនៃការថត'), findsOneWidget);

    await tester.tap(find.text('អត្ថបទសន្ទនា'));
    await tester.pumpAndSettle();

    expect(find.text('0:25'), findsOneWidget);
    expect(find.text('អ្នកចូលរួមទី១'), findsOneWidget);
    expect(find.text('អ្នកចូលរួមទី២'), findsOneWidget);
    expect(find.text('អ្នកចូលរួមទី៣'), findsOneWidget);

    await tester.tap(find.text('ភារកិច្ច'));
    await tester.pumpAndSettle();
    expect(find.text('កិច្ចការ'), findsOneWidget);

    final addTask = find.widgetWithText(FilledButton, 'បន្ថែម');
    await tester.ensureVisible(addTask);
    await tester.tap(addTask);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'កិច្ចការសម្រាប់អ្នកចូលរួមថ្មី',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'រក្សាទុក'));
    await tester.pumpAndSettle();
    expect(find.text('អ្នកចូលរួមទី 4'), findsOneWidget);
    expect(find.text('កិច្ចការសម្រាប់អ្នកចូលរួមថ្មី'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -180));
    await tester.pumpAndSettle();
    final newTask = find.text('កិច្ចការសម្រាប់អ្នកចូលរួមថ្មី');
    await tester.tap(newTask);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'កិច្ចការសម្រាប់អ្នកចូលរួមថ្មី',
    );
    expect(find.byType(DropdownButtonFormField<int>), findsNothing);
    expect(find.text('បន្ថែមអ្នកចូលរួម'), findsNothing);
    await tester.tap(find.text('បោះបង់'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();

    const originalTask = 'រៀបចំរបាយការណ៍សម្រាប់កិច្ចប្រជុំ';
    final taskLabel = find.text(originalTask);
    await tester.ensureVisible(taskLabel);
    await tester.tap(taskLabel);
    await tester.pumpAndSettle();
    expect(find.text('រក្សាទុក'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ពិនិត្យរបាយការណ៍');
    await tester.tap(find.widgetWithText(FilledButton, 'រក្សាទុក'));
    await tester.pumpAndSettle();
    expect(find.text('ពិនិត្យរបាយការណ៍'), findsOneWidget);
    expect(find.text(originalTask), findsNothing);

    final firstParticipant = find.text('អ្នកចូលរួមទី 1');
    await tester.ensureVisible(firstParticipant);
    await tester.tap(firstParticipant);
    await tester.pumpAndSettle();
    expect(find.text('ពិនិត្យរបាយការណ៍'), findsNWidgets(2));
    await tester.enterText(
      find.byType(TextField),
      'កិច្ចការកែប្រែតាមអ្នកចូលរួម',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'រក្សាទុក'));
    await tester.pumpAndSettle();
    expect(find.text('កិច្ចការកែប្រែតាមអ្នកចូលរួម'), findsOneWidget);

    await tester.longPress(firstParticipant);
    await tester.pumpAndSettle();
    expect(find.text('ឈ្មោះអ្នកចូលរួម'), findsOneWidget);
    expect(find.text('រក្សាទុក'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'អ្នកចូលរួមថ្មី');
    await tester.tap(find.widgetWithText(FilledButton, 'រក្សាទុក'));
    await tester.pumpAndSettle();
    expect(find.text('អ្នកចូលរួមថ្មី'), findsOneWidget);

    final editedTask = find.text('កិច្ចការកែប្រែតាមអ្នកចូលរួម');
    await tester.ensureVisible(editedTask);
    await tester.tap(editedTask);
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButtonFormField<int>), findsNothing);
    expect(find.text('បន្ថែមអ្នកចូលរួម'), findsNothing);
    await tester.enterText(
      find.byType(TextField),
      'កិច្ចការកែប្រែអត្ថបទប៉ុណ្ណោះ',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'រក្សាទុក'));
    await tester.pumpAndSettle();
    expect(find.text('កិច្ចការកែប្រែអត្ថបទប៉ុណ្ណោះ'), findsOneWidget);
  });

  testWidgets('Denied microphone permission offers app settings', (
    WidgetTester tester,
  ) async {
    Get.put<AudioRecordingService>(
      _FakeAudioRecordingService(
        startError: const MicrophonePermissionDeniedException(),
      ),
    );
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(RecordButton));
    await tester.pumpAndSettle();

    expect(find.text('Microphone permission needed'), findsOneWidget);
    expect(find.text('Open Settings'), findsOneWidget);
  });

  testWidgets('Editing a recording title updates the list', (
    WidgetTester tester,
  ) async {
    Get.put<AudioRecordingService>(_FakeAudioRecordingService());
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(RecordButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(StopButton));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('រក្សាទុក'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Team meeting');
    await tester.tap(find.text('រក្សាទុក'));
    await tester.pumpAndSettle();

    expect(find.text('Team meeting'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();

    expect(find.text('Team meeting'), findsOneWidget);
  });
}

class _FakeAudioRecordingService implements AudioRecordingService {
  _FakeAudioRecordingService({this.startError});

  final _amplitudes = StreamController<double>.broadcast();
  final Object? startError;

  @override
  Stream<double> get amplitudeChanges => _amplitudes.stream;

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() => _amplitudes.close();

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> start() async {
    if (startError != null) throw startError!;
  }

  @override
  Future<String?> stop() async => 'blob:http://localhost/test-recording.wav';
}
