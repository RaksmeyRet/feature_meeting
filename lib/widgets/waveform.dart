import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class Waveform extends StatelessWidget {
  const Waveform({super.key, required this.amplitudes, this.height = 180});

  final List<double> amplitudes;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _WavePainter(List.of(amplitudes))),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.amplitudes);

  final List<double> amplitudes;

  @override
  void paint(Canvas canvas, Size size) {
    if (amplitudes.isEmpty) return;

    final paint = Paint()
      ..color = AppColors.wave
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final n = amplitudes.length;
    final gap = n == 1 ? 0.0 : size.width / (n - 1);
    final midY = size.height / 2;

    for (var i = 0; i < n; i++) {
      final half = (size.height / 2) * amplitudes[i];
      final x = i * gap;
      canvas.drawLine(Offset(x, midY - half), Offset(x, midY + half), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => true;
}