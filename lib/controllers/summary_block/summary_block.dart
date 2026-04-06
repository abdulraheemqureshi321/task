import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/summary_model.dart';
import '../../services/gemini_service.dart';   // ← changed
import '../../services/firestore_service.dart';
import 'summary_event.dart';
import 'summary_state.dart';

class SummaryBloc extends Bloc<SummaryEvent, SummaryState> {
  final GeminiService    _gemini;              // ← changed
  final FirestoreService _firestore;

  SummaryBloc(this._gemini, this._firestore) : super(SummaryInitial()) {
    on<SummarizeArticle>(_onSummarize);
    on<LoadSummaries>(_onLoad);
  }

  Future<void> _onSummarize(SummarizeArticle e, Emitter<SummaryState> emit) async {
    emit(SummaryLoading());
    try {
      final text = await _gemini.summarize(   // ← changed
        e.article.title,
        e.article.description,
      );
      final model = SummaryModel(
        id:         '',
        title:      e.article.title,
        summary:    text,
        category:   e.article.category,
        articleUrl: e.article.url,
        createdAt:  DateTime.now(),
      );
      await _firestore.saveSummary(model, e.userId);
      emit(SummarySaved('Summary saved!'));
    } catch (err) {
      emit(SummaryError(err.toString()));
    }
  }

  Future<void> _onLoad(LoadSummaries e, Emitter<SummaryState> emit) async {
    emit(SummaryLoading());
    await emit.forEach(
      _firestore.watchSummaries(e.userId),
      onData: (List<SummaryModel> all) {
        var list = all;
        if (e.filterCategory != null && e.filterCategory != 'All') {
          list = list.where((s) => s.category == e.filterCategory).toList();
        }
        if (e.filterDate != null) {
          list = list.where((s) =>
            s.createdAt.year  == e.filterDate!.year  &&
            s.createdAt.month == e.filterDate!.month &&
            s.createdAt.day   == e.filterDate!.day
          ).toList();
        }
        return SummariesLoaded(list);
      },
      onError: (err, _) => SummaryError(err.toString()),
    );
  }
}