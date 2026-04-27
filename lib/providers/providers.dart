import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:tracker_pro/model/tracker_model.dart';
import 'package:tracker_pro/services/firebase_services.dart';

// --- Global UI States ---
// Tip: Inhe ek hi file ya class mein group kar sakte ho
final visibilityProvider = StateProvider.family<bool, String>(
  (ref, id) => false,
);
final loadingProvider = StateProvider.autoDispose((ref) => false);
final themeProvider = StateProvider((ref) => ThemeMode.dark);
final dateProvider = StateProvider((ref) => DateTime.now());

// --- Data Layer ---
final firestoreProvider = Provider((ref) => FirebaseFirestore.instance);
final authProvider = Provider((ref) => FirebaseAuth.instance);

// Service ka instance dene ke liye provider
final firebaseServiceProvider = Provider<FirebaseServices>((ref) {
  // FirebaseAuth ka state watch karein
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    // Agar user login nahi hai toh error throw karein ya handle karein
    throw Exception("User not logged in!");
  }

  // User ki UID lekar service create karein
  return FirebaseServices(uid: user.uid);
});

// Agar ye null hai toh "Add" mode, agar ID hai toh "Edit" mode
final editingDocIdProvider = StateProvider<String?>((ref) => null);

// Stream simplified
final historyStreamProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
      final user = ref.watch(authProvider).currentUser;
      if (user == null) return Stream.value([]);

      return ref
          .watch(firestoreProvider)
          .collection("users/${user.uid}/history") // Path shorthand
          .orderBy('date', descending: true)
          .snapshots()
          .map(
            (snap) => snap.docs.map((doc) {
              return {...doc.data(), 'id': doc.id};
            }).toList(),
          );
    });

// --- Controller & Action ---
final scoreControllerProvider = Provider.autoDispose(
  (ref) => TextEditingController(),
);

// Logic ko function ki tarah expose karein
final submitScoreProvider = Provider((ref) {
  final service = ref.read(firebaseServiceProvider);
  final controller = ref.read(scoreControllerProvider);
  final editingId = ref.watch(editingDocIdProvider); // Watch editing ID

  return (DateTime date) async {
    if (controller.text.isEmpty) return;

    final item = HistoryItem(
      score: .tryParse(controller.text)!,
      date: date.toIso8601String(),
    );

    if (editingId != null) {
      // UPDATE MODE: Agar editingId hai toh wahi document update karo
      await service.historyRef.doc(editingId).update(item.toMap());

      // Edit mode khatam, ID reset karo
      ref.read(editingDocIdProvider.notifier).state = null;
    } else {
      // ADD MODE: Naya document add karo
      await service.add(item);
    }

    controller.clear();
    // Date ko wapis aaj ki date par set kar sakte hain
    ref.read(dateProvider.notifier).state = DateTime.now();
  };
});

final trackerProvider = StreamProvider<TrackerModel>((ref) {
  final service = ref.watch(firebaseServiceProvider);

  // .map use karke List<HistoryItem> ko TrackerModel mein badlein
  return service.historyStream.map((historyList) {
    return TrackerModel.fromFirestore(historyList);
  });
});
