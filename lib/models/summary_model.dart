import 'package:cloud_firestore/cloud_firestore.dart';

class SummaryModel {
  final String   id;
  final String   title;
  final String   summary;
  final String   category;
  final String   articleUrl;
  final DateTime createdAt;

  SummaryModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.articleUrl,
    required this.createdAt,
  });

  factory SummaryModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return SummaryModel(
      id:         doc.id,
      title:      d['title']      ?? '',
      summary:    d['summary']    ?? '',
      category:   d['category']   ?? '',
      articleUrl: d['articleUrl'] ?? '',
      createdAt:  (d['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'title':      title,
    'summary':    summary,
    'category':   category,
    'articleUrl': articleUrl,
    'createdAt':  Timestamp.fromDate(createdAt),
  };
}