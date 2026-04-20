import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/model/tracker_model.dart';
import 'package:tracker_pro/providers/providers.dart';

class ProgressSection extends ConsumerWidget {
  // StatefulWidget ki zaroorat nahi hai yahan
  const ProgressSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the async provider
    final trackerAsync = ref.watch(trackerProvider);

    return trackerAsync.when(
      data: (tracker) {
        // Real progress value from model
        final progressValue = tracker.progress;

        return Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            height: 220,
            width: 220,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background Track
                const SizedBox(
                  height: 200,
                  width: 200,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 12,
                    color: Color(0x339E9E9E), // Light grey track
                  ),
                ),

                // Animated Progress
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progressValue),
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.easeInOutCubic, // Thoda smooth animation
                  builder: (context, animValue, child) {
                    return SizedBox(
                      height: 200,
                      width: 200,
                      child: CircularProgressIndicator(
                        value: animValue,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.orange,
                        ),
                      ),
                    );
                  },
                ),

                // Center Text
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Progress",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    Text(
                      "${(progressValue * 100).toInt()}%",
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
      },
      // Shimmer ya light loader dikha sakte ho
      loading: () =>
          const Center(child: CircularProgressIndicator(color: Colors.orange)),
      error: (err, stack) =>
          const Center(child: Icon(Icons.error, color: Colors.red)),
    );
  }
}
