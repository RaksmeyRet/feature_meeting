import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../controllers/recordings_controller.dart';
import '../widgets/recordings_header.dart';
import '../widgets/recording_tile.dart';
import '../widgets/upload_banner.dart';
import '../widgets/record_button.dart';

class RecordingsView extends GetView<RecordingsController> {
  const RecordingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(
          () => Column(
            children: [
              const RecordingsHeader(),
              UploadBanner(onTap: controller.onUploadTap),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(
                    bottom: controller.isSelecting.value ? 70 : 160,
                  ),
                  itemCount: controller.filtered.length,
                  itemBuilder: (context, index) {
                    final item = controller.filtered[index];
                    return RecordingTile(item: item);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: RecordButton(onTap: controller.onRecordTap),
    );
  }
}