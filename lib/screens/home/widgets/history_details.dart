import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HistoryDetails extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> submissionHistory;

  const HistoryDetails({super.key, required this.submissionHistory});

  @override
  ConsumerState<HistoryDetails> createState() => _HistoryDetailsState();
}

class _HistoryDetailsState extends ConsumerState<HistoryDetails> {
  List<Map<String, dynamic>> get submissionHistory => widget.submissionHistory;
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: submissionHistory.length,
      itemBuilder: (context, index) {
        final item = submissionHistory[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: ListTile(
            leading: CircleAvatar(child: Text("${index + 1}")),
            title: Text("Score: ${item['score']}"),
            subtitle: Text(
              "Time: ${item['date'].toString().substring(11, 16)}",
            ), // Only time
            // Edit aur Delete Buttons
            trailing: Row(
              mainAxisSize:
                  MainAxisSize.min, // Zaroori hai Row ko limit karne ke liye
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => {},
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => {},
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
