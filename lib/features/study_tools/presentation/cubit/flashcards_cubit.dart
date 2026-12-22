import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_flashcards.dart';
import 'flashcards_state.dart';

class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Future<void> generate(Note note) async {
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }

  void flip() {
    if (state.status == FlashcardsStatus.success) {
      emit(
        FlashcardsState(
          status: FlashcardsStatus.success,
          cards: state.cards,
          currentIndex: state.currentIndex,
          isFlipped: !state.isFlipped,
        ),
      );
    }
  }

  void previous() {
    if (state.cards.isEmpty) return;
    final index = (state.currentIndex - 1).clamp(0, state.cards.length - 1);
    emit(
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: state.cards,
        currentIndex: index,
        isFlipped: false,
      ),
    );
  }

  void next() {
    if (state.cards.isEmpty) return;
    final index = (state.currentIndex + 1).clamp(0, state.cards.length - 1);
    emit(
      FlashcardsState(
        status: FlashcardsStatus.success,
        cards: state.cards,
        currentIndex: index,
        isFlipped: false,
      ),
    );
  }
}
