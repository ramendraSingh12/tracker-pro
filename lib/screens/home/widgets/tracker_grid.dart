import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/model/tracker_model.dart';
import 'package:tracker_pro/providers/providers.dart';
// Apne providers aur models ko yahan import karein
// import 'package:tracker_pro/providers/tracker_provider.dart';

class TrackerGrid extends ConsumerWidget {
  // 1. StatelessWidget ko ConsumerWidget kiya
  const TrackerGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // tracker yahan 'AsyncValue<TrackerModel>' hai
    final trackerAsync = ref.watch(trackerProvider);

    // .when use karke loading aur error handle karein
    return trackerAsync.when(
      data: (tracker) {
        // Yahan 'tracker' ab real 'TrackerModel' hai
        return GridView(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          children: [
            buildTrackerCard(
              "Target",
              "${TrackerModel.goal}",
              Icons.track_changes,
              Colors.purple,
            ),
            buildTrackerCard(
              "Progress",
              "${(tracker.progress * 100).toStringAsFixed(1)}%",
              Icons.trending_up,
              Colors.green,
            ),
            buildTrackerCard(
              "Attempted",
              "${tracker.totalSolved}",
              Icons.check_circle_outline,
              Colors.orange,
            ),
            buildTrackerCard(
              "Remaining",
              "${tracker.remaining}",
              Icons.local_fire_department,
              Colors.indigo,
            ),
          ],
        );
      },
      // Jab data load ho raha ho
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: CircularProgressIndicator(),
        ),
      ),
      // Agar koi error aaye
      error: (err, stack) => Center(
        child: Text("Error: $err", style: const TextStyle(color: Colors.red)),
      ),
    );
  }

  // Aapka custom card widget (same as before)
  Widget buildTrackerCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.05)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
