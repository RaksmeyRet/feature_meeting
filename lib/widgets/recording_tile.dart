import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../controllers/recordings_controller.dart';
import '../models/recording_model.dart';

class RecordingTile extends GetView<RecordingsController> {
  const RecordingTile({super.key, required this.item});

  final RecordingModel item;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(item.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.24,
        children: [
          CustomSlidableAction(
            onPressed: (_) => controller.deleteRecording(item.id),
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline, size: 26),
                SizedBox(height: 4),
                Text('Delete',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => controller.onItemTap(item),
        child: Container(
          color: AppColors.background,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                Obx(() => controller.isSelecting.value
                    ? Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(
                          controller.selectedIds.contains(item.id)
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: AppColors.navy,
                        ),
                      )
                    : const SizedBox.shrink()),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (item.isUploaded) ...[
                            const SizedBox(width: 10),
                            const _UploadedBadge(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  item.durationLabel,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadedBadge extends StatelessWidget {
  const _UploadedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.badgeBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'UPLOADED',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.navy,
        ),
      ),
    );
  }
}