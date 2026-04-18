import 'package:flutter/material.dart';

class TrackerGrid extends StatelessWidget {
  const TrackerGrid({super.key});
  // custom function for UI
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
        // withValues ka use yahan karein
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

  @override
  Widget build(BuildContext context) {
    return GridView(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      children: [
        buildTrackerCard(
          "Target",
          "4800 Question",
          Icons.track_changes,
          Colors.purple,
        ),
        buildTrackerCard(
          "Daily Task",
          "300/day",
          Icons.directions_walk,
          Colors.yellow,
        ),
        buildTrackerCard(
          "Questions attempt",
          "0",
          Icons.bedtime,
          Colors.orange,
        ),
        buildTrackerCard(
          "Left question Today",
          "0",
          Icons.local_fire_department,
          Colors.indigo,
        ),
      ],
    );
  }
}
