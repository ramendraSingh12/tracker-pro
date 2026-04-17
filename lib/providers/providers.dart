import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:tracker_pro/model/history_item_model.dart';
import 'package:tracker_pro/model/tracker_model.dart';
import 'package:tracker_pro/services/firebase_services.dart';

final passwordVisibilityProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);
final confirmPasswordVisibilityProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);
final loginPasswordVisibilityProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);

final trackerProvider = StateNotifierProvider<TrackerNotifier, TrackerModel>(
  (ref) => TrackerNotifier(),
);

final loadingProvider = StateProvider.autoDispose((ref) => false);

// providers.dart mein add karo
final themeProvider = StateProvider.autoDispose<ThemeMode>(
  (ref) => ThemeMode.dark,
);

final dateProvider = StateProvider.autoDispose<DateTime>(
  (ref) => DateTime.now(),
);

class TrackerNotifier extends StateNotifier<TrackerModel> {
  final service = FirestoreService();
  TrackerNotifier() : super(TrackerModel(totalSolved: 0, history: [])) {
    load();
  }

  Future<void> load() async {
    final data = await service.getAll();

    final history = data
        .map((e) => HistoryItem(date: e["date"], value: e["value"]))
        .toList();

    final total = history.fold(0, (sum, e) => sum + e.value);

    state = TrackerModel(totalSolved: total, history: history);
  }

  Future<void> deleteHistory(String date) async {
    final snapshot = await service.historyRef
        .where("date", isEqualTo: date)
        .get();

    if (snapshot.docs.isNotEmpty) {
      await snapshot.docs.first.reference.delete();
    }

    await load();
  }

  Future<void> updateHistory(String date, int newValue) async {
    final snapshot = await service.historyRef
        .where("date", isEqualTo: date)
        .get();

    if (snapshot.docs.isNotEmpty) {
      await snapshot.docs.first.reference.update({"value": newValue});
    }

    await load();
  }

  Future<void> addToday(int value) async {
    final today = DateTime.now().toIso8601String().split("T")[0];

    final item = HistoryItem(date: today, value: value);

    await service.addOrUpdate(item);

    await load(); // 🔥 refresh from cloud
  }
}
