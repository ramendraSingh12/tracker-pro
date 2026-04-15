class HistoryItem {
  final String date; // "2026-04-13"
  final int value;

  HistoryItem({required this.date, required this.value});

  Map<String, dynamic> toMap() {
    return {"date": date, "value": value};
  }

  factory HistoryItem.fromMap(Map<String, dynamic> map) {
    return HistoryItem(date: map["date"], value: map["value"]);
  }
}
