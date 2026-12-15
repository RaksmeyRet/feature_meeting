import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/recording_model.dart';
import '../theme/app_colors.dart';

class ProcessingView extends StatefulWidget {
  const ProcessingView({super.key, required this.recording});

  final RecordingModel recording;

  @override
  State<ProcessingView> createState() => _ProcessingViewState();
}

class _ProcessingViewState extends State<ProcessingView> {
  Timer? _returnTimer;

  @override
  void initState() {
    super.initState();
    _returnTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Get.offNamed('/recording-detail', arguments: widget.recording);
      }
    });
  }

  @override
  void dispose() {
    _returnTimer?.cancel();
    super.dispose();
  }

  void _cancel() {
    _returnTimer?.cancel();
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          child: Column(
            children: [
              const Spacer(flex: 4),
              SizedBox(
                width: 148,
                height: 148,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: 0.72,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Color(0xFFE7ECFA),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.navy,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.mic_none_rounded,
                      size: 38,
                      color: AppColors.navy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'កំពុងដំណើរការ...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'សូមរង់ចាំបន្តិច',
                style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
              ),
              const Spacer(flex: 2),
              const _ProcessingSteps(),
              const Spacer(flex: 3),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: _cancel,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('បោះបង់', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProcessingSteps extends StatelessWidget {
  const _ProcessingSteps();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: const Column(
        children: [
          _StepRow(
            label: 'បានបញ្ចប់',
            color: AppColors.success,
            icon: Icons.check_circle,
          ),
          Divider(height: 1, color: AppColors.divider),
          _StepRow(
            label: 'កំពុងដំណើរការ',
            color: AppColors.navy,
            icon: Icons.radio_button_checked,
          ),
          Divider(height: 1, color: AppColors.divider),
          _StepRow(
            label: 'រង់ចាំ',
            color: Color(0xFFD0D0D0),
            icon: Icons.radio_button_unchecked,
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(fontSize: 15, color: color)),
        ],
      ),
    );
  }
}
