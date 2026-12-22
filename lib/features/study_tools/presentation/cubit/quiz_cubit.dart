import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;
  Note? _note;

  Future<void> generate(Note note) async {
    _note = note;
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.question, questions: questions));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        QuizState(status: QuizStatus.failure, errorMessage: failure.message),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const QuizState(
          status: QuizStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }

  void answer(int selectedIndex) {
    if (state.status != QuizStatus.question) return;
    final question = state.questions[state.currentIndex];
    final isCorrect = selectedIndex == question.correctIndex;
    emit(
      QuizState(
        status: QuizStatus.feedback,
        questions: state.questions,
        currentIndex: state.currentIndex,
        score: state.score + (isCorrect ? 1 : 0),
        selectedIndex: selectedIndex,
      ),
    );
  }

  void next() {
    if (state.status != QuizStatus.feedback) return;
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      emit(
        QuizState(
          status: QuizStatus.success,
          questions: state.questions,
          currentIndex: state.currentIndex,
          score: state.score,
        ),
      );
      return;
    }
    emit(
      QuizState(
        status: QuizStatus.question,
        questions: state.questions,
        currentIndex: nextIndex,
        score: state.score,
      ),
    );
  }

  Future<void> retrySameQuiz() async {
    final questions = state.questions;
    emit(QuizState(status: QuizStatus.question, questions: questions));
  }

  Future<void> generateNewQuiz() async {
    final note = _note;
    if (note != null) await generate(note);
  }
}
