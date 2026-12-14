import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bindings/record_binding.dart';
import 'bindings/recordings_binding.dart';
import 'views/record_view.dart';
import 'views/recordings_view.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recordings',
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.robotoSerifTextTheme(),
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
      ],
    );
  }
}