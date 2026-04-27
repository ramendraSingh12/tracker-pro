import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/model/tracker_model.dart';
import 'package:tracker_pro/providers/providers.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackerAsync = ref.watch(trackerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Your Performance(beta)")),
      body: trackerAsync.when(
        data: (tracker) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Highlight Cards
              _buildQuickStats(tracker),
              const SizedBox(height: 25),

              const Text(
                "Weekly Activity",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),

              // 2. Weekly Bar Chart
              _buildBarChart(),
              const SizedBox(height: 30),

              // 3. Category Breakdown (Pie Chart)
              const Text(
                "Topic Distribution",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              _buildPieChart(),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
      ),
    );
  }

  Widget _buildQuickStats(TrackerModel tracker) {
    return Row(
      children: [
        _statTile("Total", "${tracker.totalSolved}", Colors.blue),
        _statTile("Remaining", "${tracker.remaining}", Colors.orange),
      ],
    );
  }

  Widget _statTile(String label, String value, Color color) {
    return Expanded(
      child: Card(
        elevation: 0,
        color: color.withValues(alpha: 0.1),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Chart Building Logic ---
  Widget _buildBarChart() {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(
            show: true,
          ), // Customize names like Mon, Tue
          barGroups: [
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(toY: 15, color: Colors.orange, width: 15),
              ],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [
                BarChartRodData(toY: 25, color: Colors.orange, width: 15),
              ],
            ),
            BarChartGroupData(
              x: 3,
              barRods: [
                BarChartRodData(toY: 10, color: Colors.orange, width: 15),
              ],
            ),
            // ... Add more days
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: 40,
              title: "Maths",
              color: Colors.purple,
              radius: 50,
            ),
            PieChartSectionData(
              value: 30,
              title: "English",
              color: Colors.blue,
              radius: 50,
            ),
            PieChartSectionData(
              value: 30,
              title: "GS",
              color: Colors.green,
              radius: 50,
            ),
          ],
        ),
      ),
    );
  }
}
