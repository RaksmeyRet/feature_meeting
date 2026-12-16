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
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.divider,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(
                    bottom: controller.isSelecting.value
                        ? 70
                        : controller.isSearching.value
                        ? 16
                        : 160,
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
      bottomNavigationBar: Obx(
        () => controller.isSelecting.value
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: controller.selectedIds.isEmpty
                          ? null
                          : controller.deleteSelected,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(
                        controller.selectedIds.isEmpty
                            ? 'Delete selected'
                            : 'Delete selected (${controller.selectedIds.length})',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.divider,
                        disabledForegroundColor: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Obx(
        () => controller.isSelecting.value || controller.isSearching.value
            ? const SizedBox.shrink()
            : RecordButton(onTap: controller.onRecordTap),
      ),
    );
  }
}
