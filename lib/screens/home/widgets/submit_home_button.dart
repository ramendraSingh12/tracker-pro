import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/providers/providers.dart';

class SubmitHomeButton extends ConsumerWidget {
  const SubmitHomeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Edit mode check karne ke liye ID watch karein
    final editingId = ref.watch(editingDocIdProvider);
    final isEditing = editingId != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              // --- CANCEL BUTTON (Sirf Edit Mode mein dikhega) ---
              if (isEditing)
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        // Sab kuch reset kar do
                        ref.read(editingDocIdProvider.notifier).state = null;
                        ref.read(scoreControllerProvider).clear();
                        ref.read(dateProvider.notifier).state = DateTime.now();
                      },
                      child: const Text(
                        "CANCEL",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ),

              // --- SUBMIT / UPDATE BUTTON ---
              Expanded(
                flex: 2,
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(
                      colors: isEditing
                          ? [
                              Colors.blue,
                              Colors.blueAccent,
                            ] // Edit mode mein blue
                          : [
                              Colors.orange,
                              Colors.deepOrange,
                            ], // Normal mode mein orange
                    ),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () async {
                      try {
                        final date = ref.read(dateProvider);
                        await ref.read(submitScoreProvider)(date);
                      } catch (error) {
                        if (!context.mounted) return;
                        Helper.messenger(context, error.toString());
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isEditing ? "UPDATE TASK" : "SUBMIT TASK",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          isEditing
                              ? Icons.check_circle_outline
                              : Icons.rocket_launch_rounded,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Chota sa indicator dikhane ke liye
          if (isEditing)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text(
                "You are currently editing a record",
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
