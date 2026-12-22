import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/create_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/delete_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/get_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/update_note.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  blocTest<NoteEditorCubit, NoteEditorState>(
    'save emits loading then success',
    setUp: () {
      when(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenAnswer((_) async {});
    },
    build: () => NoteEditorCubit(getNote, createNote, updateNote, deleteNote),
    act: (cubit) =>
        cubit.save(subjectId: 'subject-1', title: 'Lecture', content: 'Body'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(status: NoteEditorStatus.success),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'save emits validation failure',
    setUp: () {
      when(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenThrow(
        const ValidationFailure('Title must contain 1 to 80 characters.'),
      );
    },
    build: () => NoteEditorCubit(getNote, createNote, updateNote, deleteNote),
    act: (cubit) =>
        cubit.save(subjectId: 'subject-1', title: '', content: 'Body'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'Title must contain 1 to 80 characters.',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'save emits failure on a repository error',
    setUp: () {
      when(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ).thenThrow(const FirestoreFailure('Could not save note.'));
    },
    build: () => NoteEditorCubit(getNote, createNote, updateNote, deleteNote),
    act: (cubit) =>
        cubit.save(subjectId: 'subject-1', title: 'Lecture', content: 'Body'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'Could not save note.',
      ),
    ],
  );
}
