class HistoryItem {
  final String? id;
  final String date;
  final int score;

  HistoryItem({this.id, required this.date, required this.score});

  Map<String, dynamic> toMap() {
    return {"date": date, "score": score};
  }

  // Yahan hum Firestore data aur ID dono ko accept kar rahe hain
  factory HistoryItem.fromMap(Map<String, dynamic> map, String docId) {
    return HistoryItem(
      id: docId,
      date: map["date"] ?? "",
      score: map["score"] ?? 0,
    );
  }
}

class TrackerModel {
  final int totalSolved;
  final List<HistoryItem> history;
  static const int goal = 4800; // Hardcode karne se accha hai constant bana lo

  TrackerModel({required this.totalSolved, required this.history});

  // Getters for UI logic
  int get remaining => goal - totalSolved;
  double get progress {
    if (totalSolved <= 0) return 0.0;
    return (totalSolved / goal).clamp(0.0, 1.0); // 1.0 se upar na jaye
  }

  /// Ye factory sabse kaam ki cheez hai!
  /// Isme aap Firestore ki raw list pass karo, ye total calculate karke model de dega.
  factory TrackerModel.fromFirestore(List<HistoryItem> historyList) {
    // Score calculate karne ka simple tarika
    int sum = historyList.fold(0, (previous, item) => previous + item.score);

    return TrackerModel(totalSolved: sum, history: historyList);
  }

  TrackerModel copyWith({int? totalSolved, List<HistoryItem>? history}) {
    return TrackerModel(
      totalSolved: totalSolved ?? this.totalSolved,
      history: history ?? this.history,
    );
  }
}
