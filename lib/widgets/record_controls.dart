import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PausePillButton extends StatelessWidget {
  const PausePillButton({
    super.key,
    required this.isPaused,
    required this.onTap,
    this.enabled = true,
  });

  final bool isPaused;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: enabled ? onTap : null,
          child: Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFEFEEEA),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              size: 30,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isPaused ? 'បន្ត' : 'ផ្អាក',
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class StopButton extends StatelessWidget {
  const StopButton({super.key, required this.onTap, this.enabled = true});

  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 126,
        height: 126,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F3FC),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE3E6F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.danger,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
