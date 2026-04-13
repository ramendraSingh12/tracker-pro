import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/providers/providers.dart';

class Homepage extends ConsumerStatefulWidget {
  const Homepage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() {
    return _HomepageState();
  }
}

class _HomepageState extends ConsumerState<Homepage> {
  final TextEditingController controller = TextEditingController();

  void calenderDaterPicker(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
    );

    if (picked != null) {
      print("Selected Date: $picked");
      ref.read(dateProvider.notifier).state = picked;
    }
  }

  void showEditDialog(
    BuildContext context,
    WidgetRef ref,
    int index,
    int oldValue,
  ) {
    final controller = TextEditingController(text: oldValue.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Value"),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: "Enter new value"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                // final newValue = int.tryParse(controller.text) ?? 0;

                // if (newValue > 0) {
                //   ref
                //       .read(trackerProvider.notifier)
                //       .updateHistory(, newValue);
                // }

                // Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(trackerProvider);
    final todayValue = data.history.isNotEmpty ? data.history.last.value : 0;
    final dailyLeft = (300 - todayValue) < 0 ? 0 : (300 - todayValue);
    final String pickedDate = ref
        .watch(dateProvider)
        .toIso8601String()
        .split("T")[0];
    final reversed = data.history.reversed.toList();

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Text(FirebaseAuth.instance.currentUser!.email!),
            ),
            ListTile(
              onTap: () async {
                try {
                  await FirebaseAuth.instance.signOut();
                } catch (error) {
                  Helper.messenger(context, error.toString());
                }
              },
              trailing: Icon(Icons.logout),
              title: Text("Log out?"),
            ),
          ],
        ),
      ),

      appBar: AppBar(title: const Text("Tracker Pro"), centerTitle: true),

      /// ✅ SINGLE LISTVIEW (NO BUG)
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// 🔥 4 BOXES
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              buildCard(
                "Total",
                "${data.totalSolved} / 4800",
                Icons.list,
                Colors.blue,
              ),

              buildCard(
                "Daily Left",
                "$dailyLeft",
                Icons.track_changes,
                Colors.orange,
              ),

              buildCard("Today", "$todayValue", Icons.today, Colors.green),

              buildCard(
                "Total Left",
                "${data.remaining}",
                Icons.pending,
                Colors.red,
              ),
            ],
          ),

          const SizedBox(height: 20),

          /// ✏️ INPUT
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Questions solved on $pickedDate?",
              labelText: "Question Solved",
              // label: Text(pickedDate),
              border: OutlineInputBorder(),
              suffixIcon: IconButton(
                onPressed: () {
                  calenderDaterPicker(context);
                },
                icon: Icon(Icons.calendar_month_rounded),
              ),
            ),
          ),

          const SizedBox(height: 15),

          /// 🚀 SAVE BUTTON
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text) ?? 0;

              if (value > 0) {
                ref.read(trackerProvider.notifier).addToday(value);
                controller.clear();

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text("Saved")));
              }
            },
            child: const Text("Save"),
          ),

          const SizedBox(height: 30),

          /// PROGRESS INDICATOR
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: data.progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              builder: (context, value, _) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    /// 🔘 Background Ring
                    SizedBox(
                      height: 150,
                      width: 150,
                      child: CircularProgressIndicator(
                        value: 1,
                        strokeWidth: 10,
                        color: Colors.grey.shade200,
                      ),
                    ),

                    /// 🌈 Gradient Progress (REAL KALAKARI)
                    SizedBox(
                      height: 150,
                      width: 150,
                      child: CircularProgressIndicator(
                        color: Colors.orange,
                        value: value,
                        strokeWidth: 10,
                        backgroundColor: Colors.transparent,
                        strokeCap: StrokeCap.round,
                      ),
                    ),

                    /// 🧠 Center Content
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${(value * 100).toStringAsFixed(0)}%",
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Completed",
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 30),

          /// 📜 HISTORY TITLE
          const Text(
            "History",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          /// 📜 HISTORY LIST
          ListView.builder(
            itemCount: data.history.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final item = reversed[index];

              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text("${index + 1}")),

                  title: Text("${item.value} questions"),

                  /// 📅 DATE SHOW
                  subtitle: Text(item.date),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      /// ✏️ EDIT
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          showEditDialog(context, ref, index, item.value);
                        },
                      ),

                      /// 🗑️ DELETE
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          ref
                              .read(trackerProvider.notifier)
                              .deleteHistory(item.date);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 🔥 CARD
  Widget buildCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(title),
            const SizedBox(height: 5),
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
