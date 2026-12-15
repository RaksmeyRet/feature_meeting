import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../controllers/record_controller.dart';
import '../widgets/record_controls.dart';
import '../widgets/waveform.dart';

class RecordView extends GetView<RecordController> {
  const RecordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(controller: controller),
            const Spacer(flex: 3),
            const Text(
              'ការថតថ្មី',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Text(
                controller.timeLabel,
                style: const TextStyle(
                  fontSize: 84,
                  height: 1.1,
                  color: Color(0xFF14150F),
                ),
              ),
            ),
            const Spacer(flex: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Obx(
                () => Waveform(amplitudes: controller.amplitudes.toList()),
              ),
            ),
            const SizedBox(height: 18),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'ដាក់ទូរសព្ទរបស់អ្នកនៅជិត ដើម្បីទទួលបានសំឡេងច្បាស់បំផុត។',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF8A8A85)),
              ),
            ),
            const Spacer(flex: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Center(
                      child: Obx(
                        () => PausePillButton(
                          isPaused: controller.isPaused.value,
                          onTap: controller.togglePause,
                          enabled: controller.isReady.value,
                        ),
                      ),
                    ),
                  ),
                  Obx(
                    () => StopButton(
                      onTap: controller.stop,
                      enabled: controller.isReady.value,
                    ),
                  ),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller});

  final RecordController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Material(
            color: Colors.white,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: controller.cancel,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Text(
                  'បោះបង់',
                  style: TextStyle(fontSize: 18, color: AppColors.textPrimary),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const ShapeDecoration(
              color: Colors.white,
              shape: StadiumBorder(),
            ),
            child: Obx(() {
              final paused = controller.isPaused.value;
              final color = paused
                  ? AppColors.textSecondary
                  : AppColors.recordingDot;
              return Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    paused ? 'បានផ្អាក' : 'កំពុងថត',
                    style: TextStyle(fontSize: 14, color: color),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
