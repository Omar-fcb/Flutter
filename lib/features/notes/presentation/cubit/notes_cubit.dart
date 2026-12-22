import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../cubit/notes_state.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/watch_notes.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this._watchNotes, this._deleteNote) : super(const NotesState());

  final WatchNotes _watchNotes;
  final DeleteNote _deleteNote;
  StreamSubscription? _subscription;

  void watch(String subjectId) {
    emit(const NotesState(status: NotesStatus.loading));
    _subscription?.cancel();
    _subscription = _watchNotes(subjectId).listen(
      (notes) {
        if (isClosed) return;
        emit(NotesState(status: NotesStatus.success, notes: notes));
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'This operation could not be completed.';
        emit(NotesState(status: NotesStatus.failure, errorMessage: message));
      },
    );
  }

  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          NotesState(
            status: NotesStatus.failure,
            notes: state.notes,
            errorMessage: failure.message,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
