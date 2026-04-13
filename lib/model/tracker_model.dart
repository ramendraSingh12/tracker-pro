import 'package:tracker_pro/model/history_item_model.dart';

class TrackerModel {
  final int totalSolved;
  final List<HistoryItem> history;

  TrackerModel({required this.totalSolved, required this.history});

  int get remaining => 4800 - totalSolved;

  double get progress => totalSolved / 4800;

  TrackerModel copyWith({int? totalSolved, List<HistoryItem>? history}) {
    return TrackerModel(
      totalSolved: totalSolved ?? this.totalSolved,
      history: history ?? this.history,
    );
  }
}
