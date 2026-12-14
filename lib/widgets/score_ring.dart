import 'package:flutter/material.dart';

/// Animated circle showing the privacy score.
class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score});
  final int score;

  @override
  Widget build(BuildContext context) {
    final color = score >= 80
        ? const Color(0xFF5BD6A0)
        : score >= 50
            ? const Color(0xFFFFB454)
            : const Color(0xFFFF8080);
    final label = score >= 80
        ? 'Low risk'
        : score >= 50
            ? 'Moderate risk'
            : 'High risk';

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: score.toDouble()),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOut,
          builder: (context, value, _) => SizedBox.square(
            dimension: 180,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: value / 100,
                  strokeWidth: 14,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: const Color(0xFF262A38),
                ),
                Center(
                  child: Text('${value.round()}',
                      style: Theme.of(context).textTheme.displayMedium),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(label, style: TextStyle(color: color, fontSize: 18)),
      ],
    );
  }
}
