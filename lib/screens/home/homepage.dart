import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/screens/home/widgets/custom_home_appbar.dart';
import 'package:tracker_pro/screens/home/widgets/custom_home_drawer.dart';
import 'package:tracker_pro/screens/home/widgets/custom_home_textfield.dart';
import 'package:tracker_pro/screens/home/widgets/history_details.dart';
import 'package:tracker_pro/screens/home/widgets/progress_section.dart';
import 'package:tracker_pro/screens/home/widgets/submit_home_button.dart';
import 'package:tracker_pro/screens/home/widgets/tracker_grid.dart';

class Homepage extends ConsumerStatefulWidget {
  const Homepage({super.key});

  @override
  ConsumerState<Homepage> createState() => _HomepageState(); // Proper generic type
}

class _HomepageState extends ConsumerState<Homepage> {
  // State ke andar ye list declare karein
  List<Map<String, dynamic>> submissionHistory = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomHomeAppbar(),
      drawer: const CustomHomeDrawer(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              /// grid for four element to keep in check
              const TrackerGrid(),

              /// total question attempt values
              const CustomHomeTextfield(),

              /// submit button
              const SubmitHomeButton(),

              /// circle progress bar
              const ProgressSection(), // value should be start with '0.' e.g. 0.14

              const Divider(height: 40, thickness: 2), // Ek separator line
              /// history bar
              const Text(
                "History",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              // History List
              HistoryDetails(submissionHistory: submissionHistory),
            ],
          ),
        ),
      ),
    );
  }
}
