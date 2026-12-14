import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../controllers/recordings_controller.dart';
import '../widgets/record_button.dart';
import '../widgets/recording_tile.dart';
import '../widgets/recordings_header.dart';
import '../widgets/upload_banner.dart';

class RecordingsView extends GetView<RecordingsController> {
  const RecordingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const RecordingsHeader(),
                const SizedBox(height: 8),
                UploadBanner(onTap: controller.onUploadTap),
                const SizedBox(height: 14),
                const Divider(
                  height: 1,
                  indent: 18,
                  endIndent: 18,
                  color: AppColors.divider,
                ),
                Expanded(
                  child: Obx(() {
                    final items = controller.filtered;
                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 160),
                      itemCount: items.length,
                      itemBuilder: (_, i) => RecordingTile(item: items[i]),
                    );
                  }),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Obx(
                () => controller.isSelecting.value
                    ? _DeleteSelectedBar(
                        count: controller.selectedIds.length,
                        onTap: controller.deleteSelected,
                      )
                    : RecordButton(onTap: controller.onRecordTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteSelectedBar extends StatelessWidget {
  const _DeleteSelectedBar({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      alignment: Alignment.center,
      child: ElevatedButton.icon(
        onPressed: count == 0 ? null : onTap,
        icon: const Icon(Icons.delete_outline),
        label: Text('Delete ($count)'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        ),
      ),
    );
  }
}