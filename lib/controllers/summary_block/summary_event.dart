import 'package:equatable/equatable.dart';
import '../../models/article_model.dart';

abstract class SummaryEvent extends Equatable {
  @override List<Object?> get props => [];
}

class SummarizeArticle extends SummaryEvent {
  final ArticleModel article;
  final String userId;
  SummarizeArticle(this.article, this.userId);
  @override List<Object?> get props => [article, userId];
}

class LoadSummaries extends SummaryEvent {
  final String userId;
  final String? filterCategory;
  final DateTime? filterDate;
  LoadSummaries(this.userId, {this.filterCategory, this.filterDate});
  @override List<Object?> get props => [userId, filterCategory, filterDate];
}