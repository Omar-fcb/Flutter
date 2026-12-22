import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  Future<void> load({required String subjectId, required String noteId}) async {
    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(NoteEditorState(status: NoteEditorStatus.initial, note: note));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'This operation could not be completed.',
        ),
      );
    }
  }

  Future<void> save({
    required String subjectId,
    String? noteId,
    required String title,
    required String content,
  }) async {
    emit(const NoteEditorState(status: NoteEditorStatus.saving));
    try {
      if (noteId == null) {
        await _createNote(subjectId: subjectId, title: title, content: content);
      } else {
        await _updateNote(
          subjectId: subjectId,
          noteId: noteId,
          title: title,
          content: content,
        );
      }
      if (isClosed) return;
      emit(const NoteEditorState(status: NoteEditorStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'This operation could not be completed.',
        ),
      );
    }
  }

  Future<void> delete({
    required String subjectId,
    required String noteId,
  }) async {
    emit(const NoteEditorState(status: NoteEditorStatus.saving));
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(const NoteEditorState(status: NoteEditorStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
