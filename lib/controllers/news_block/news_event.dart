import 'package:equatable/equatable.dart';

abstract class NewsEvent extends Equatable {
  @override List<Object?> get props => [];
}

class FetchByCategory extends NewsEvent {
  final String category;
  FetchByCategory(this.category);
  @override List<Object?> get props => [category];
}

class FetchByDate extends NewsEvent {
  final String category;
  final DateTime date;
  FetchByDate(this.category, this.date);
  @override List<Object?> get props => [category, date];
}