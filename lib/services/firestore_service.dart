import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/summary_model.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  CollectionReference _col(String uid) =>
      _db.collection('users').doc(uid).collection('summaries');

  Future<void> saveSummary(SummaryModel s, String uid) async {
    await _col(uid).add(s.toMap());
  }

  Stream<List<SummaryModel>> watchSummaries(String uid) {
    return _col(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(SummaryModel.fromFirestore).toList());
  }
}