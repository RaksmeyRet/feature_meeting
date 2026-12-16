import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bindings/record_binding.dart';
import 'bindings/recordings_binding.dart';
import 'models/recording_model.dart';
import 'services/audio_recording_service.dart';
import 'views/processing_view.dart';
import 'views/recording_detail_view.dart';
import 'views/record_view.dart';
import 'views/recordings_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeAudioRecordingService();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.notoSansKhmerTextTheme();

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recordings',
      theme: ThemeData(
        useMaterial3: true,
        textTheme: textTheme,
        primaryTextTheme: textTheme,
      ),
      initialRoute: '/recordings',
      getPages: [
        GetPage(
          name: '/recordings',
          page: () => const RecordingsView(),
          binding: RecordingsBinding(),
        ),
        GetPage(
          name: '/record',
          page: () => const RecordView(),
          binding: RecordBinding(),
        ),
        GetPage(
          name: '/processing',
          page: () =>
              ProcessingView(recording: Get.arguments as RecordingModel),
        ),
        GetPage(
          name: '/recording-detail',
          page: () =>
              RecordingDetailView(recording: Get.arguments as RecordingModel),
        ),
      ],
    );
  }
}
