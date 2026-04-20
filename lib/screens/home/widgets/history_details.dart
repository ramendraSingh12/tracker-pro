import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/providers/providers.dart';

class HistoryDetails extends ConsumerStatefulWidget {
  const HistoryDetails({super.key});

  @override
  ConsumerState<HistoryDetails> createState() => _HistoryDetailsState();
}

class _HistoryDetailsState extends ConsumerState<HistoryDetails> {
  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyStreamProvider);

    return historyAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (err, stack) => Center(child: Text("Error: $err")),
      data: (history) {
        if (history.isEmpty) return _buildEmptyState();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: history.length,
          itemBuilder: (context, index) {
            final item = history[index];
            // ID ko safe side nikal lein
            final docId = item['id'] as String;
            final score = item['score'] ?? "0";
            final rawDate = item['date']?.toString() ?? "";

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.filter_drama_rounded,
                  color: Colors.orange,
                ),
                title: Text(
                  "Score: $score",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Time: ${rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate}",
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.blueAccent,
                      ),
                      onPressed: () => _editItem(item),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => _showDeleteDialog(context, docId),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 50, color: Colors.grey),
            SizedBox(height: 10),
            Text(
              "No submission history yet.",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Record?"),
        content: const Text("Are you sure? This cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              try {
                // 1. Service ka use karke delete karein
                final service = ref.read(firebaseServiceProvider);
                await service.delete(docId);

                // 2. BuildContext check across async gap
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
              } catch (error) {
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  Helper.messenger(context, "Error: ${error.toString()}");
                }
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _editItem(Map<String, dynamic> item) {
    // 1. Controller mein score daalna
    ref.read(scoreControllerProvider).text = item['score'].toString();

    // 2. Date provider ko us item ki date par set karna
    final itemDate = DateTime.parse(item['date']);
    ref.read(dateProvider.notifier).state = itemDate;

    // 3. ID save karna taaki "Submit" button ko pata chale ki edit ho raha hai
    ref.read(editingDocIdProvider.notifier).state = item['id'];

    // 4. (Optional) Screen ko auto scroll karke upar le jana
    // Agar TextField bahut upar hai toh aap ScrollController use kar sakte hain
  }
}
