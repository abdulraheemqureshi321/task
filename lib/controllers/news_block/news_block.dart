import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/services/news_services.dart';

import 'news_event.dart';
import 'news_state.dart';

class NewsBloc extends Bloc<NewsEvent, NewsState> {
  final NewsService _news;
  NewsBloc(this._news) : super(NewsInitial()) {
    on<FetchByCategory>(_onCategory);
    on<FetchByDate>(_onDate);
  }

  Future<void> _onCategory(FetchByCategory e, Emitter<NewsState> emit) async {
    emit(NewsLoading());
    try {
      final articles = await _news.fetchByCategory(e.category);
      emit(NewsLoaded(articles, e.category));
    } catch (err) {
      emit(NewsError(err.toString()));
    }
  }

  Future<void> _onDate(FetchByDate e, Emitter<NewsState> emit) async {
    emit(NewsLoading());
    try {
      final articles = await _news.fetchByDate(e.category, e.date);
      emit(NewsLoaded(articles, e.category));
    } catch (err) {
      emit(NewsError(err.toString()));
    }
  }
}