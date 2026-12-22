import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/summarize_note.dart';
import 'summary_state.dart';

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote) : super(const SummaryState());

  final SummarizeNote _summarizeNote;

  void showSaved(Note note) {
    emit(
      SummaryState(
        status: note.summary == null
            ? SummaryStatus.initial
            : SummaryStatus.success,
        summary: note.summary,
        summaryUpdatedAt: note.summaryUpdatedAt,
      ),
    );
  }

  Future<void> generate(Note note) async {
    emit(const SummaryState(status: SummaryStatus.loading));
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          summaryUpdatedAt: DateTime.now(),
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }
}
