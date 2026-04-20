import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tracker_pro/model/tracker_model.dart';

class FirebaseServices {
  final String uid;

  FirebaseServices({required this.uid});

  CollectionReference get historyRef =>
      FirebaseFirestore.instance.collection("users/$uid/history");

  Stream<List<HistoryItem>> get historyStream {
    return historyRef.orderBy('date', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return HistoryItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> add(HistoryItem item) async {
    await historyRef.doc(item.date).set({
      'score': item.score,
      'date': item.date,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String docId) async {
    await historyRef.doc(docId).delete();
  }
}
