import 'package:equatable/equatable.dart';
import '../../models/summary_model.dart';

abstract class SummaryState extends Equatable {
  @override List<Object?> get props => [];
}

class SummaryInitial extends SummaryState {}
class SummaryLoading extends SummaryState {}

class SummarySaved extends SummaryState {
  final String message;
  SummarySaved(this.message);
  @override List<Object?> get props => [message];
}

class SummariesLoaded extends SummaryState {
  final List<SummaryModel> summaries;
  SummariesLoaded(this.summaries);
  @override List<Object?> get props => [summaries];
}

class SummaryError extends SummaryState {
  final String message;
  SummaryError(this.message);
  @override List<Object?> get props => [message];
}