import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tracker_pro/model/history_item_model.dart';

class FirestoreService {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get historyRef => FirebaseFirestore.instance
      .collection("users")
      .doc(uid)
      .collection("history");

  /// ADD / UPDATE (same date)
  Future<void> addOrUpdate(HistoryItem item) async {
    final snapshot = await historyRef.where("date", isEqualTo: item.date).get();

    if (snapshot.docs.isNotEmpty) {
      /// update
      await snapshot.docs.first.reference.update(item.toMap());
    } else {
      /// add
      await historyRef.add(item.toMap());
    }
  }

  /// DELETE
  Future<void> delete(String docId) async {
    await historyRef.doc(docId).delete();
  }

  /// GET ALL
  Future<List<Map<String, dynamic>>> getAll() async {
    final snapshot = await historyRef.get();

    return snapshot.docs
        .map((doc) => {"id": doc.id, ...doc.data() as Map<String, dynamic>})
        .toList();
  }
}
