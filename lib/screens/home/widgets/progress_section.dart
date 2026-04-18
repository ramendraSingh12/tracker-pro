import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressSection extends ConsumerStatefulWidget {
  final double value;
  const ProgressSection({super.key, this.value = 0.0});

  @override
  ConsumerState<ProgressSection> createState() => _ProgressSectionState();
}

class _ProgressSectionState extends ConsumerState<ProgressSection> {
  double? get value => widget.value;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        height: 220, // Size thoda set kiya
        width: 220,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05), // Background halka rakha
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment:
              Alignment.center, // Saare widgets ko beech mein lane ke liye
          children: [
            // 1. Background Circle (Jo khali dikhega)
            SizedBox(
              height: 200,
              width: 200,
              child: CircularProgressIndicator(
                value: 1.0, // Full circle
                strokeWidth: 12,
                color: Colors.grey.withValues(alpha: 0.2), // Light grey track
              ),
            ),
            // 2. Actual Progress Circle with Animation
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: value), // 0.2 matlab 20%
              duration: const Duration(milliseconds: 1500),
              builder: (context, value, child) {
                return SizedBox(
                  height: 200,
                  width: 200,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 12,
                    strokeCap: StrokeCap
                        .round, // Progress ke edges round dikhenge (Premium look)
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.orange,
                    ),
                  ),
                );
              },
            ),
            // 3. Middle Text
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Progress",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                Text(
                  "${(value! * 100).toInt()}%", // Progress value here
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
