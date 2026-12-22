import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/create_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/delete_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/get_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/update_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/watch_notes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late CreateNote createNote;
  late UpdateNote updateNote;
  late DeleteNote deleteNote;
  late GetNote getNote;
  late WatchNotes watchNotes;

  setUp(() {
    repository = MockNotesRepository();
    createNote = CreateNote(repository);
    updateNote = UpdateNote(repository);
    deleteNote = DeleteNote(repository);
    getNote = GetNote(repository);
    watchNotes = WatchNotes(repository);
  });

  test('create note trims title and validates content', () async {
    when(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenAnswer((_) async {});

    await createNote(subjectId: 'subject-1', title: '  Lecture  ', content: '');

    verify(
      () => repository.createNote(
        subjectId: 'subject-1',
        title: 'Lecture',
        content: '',
      ),
    ).called(1);
  });

  test('create note propagates repository failure', () async {
    when(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenThrow(const FirestoreFailure('Could not save note.'));

    await expectLater(
      createNote(subjectId: 'subject-1', title: 'Lecture', content: ''),
      throwsA(isA<FirestoreFailure>()),
    );
  });

  test('title and content validation fail before repository', () async {
    await expectLater(
      createNote(subjectId: 'subject-1', title: ' ', content: ''),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      createNote(
        subjectId: 'subject-1',
        title: 'Lecture',
        content: List.filled(20001, 'x').join(),
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('update note validates and forwards values', () async {
    when(
      () => repository.updateNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    ).thenAnswer((_) async {});

    await updateNote(
      subjectId: 'subject-1',
      noteId: 'note-1',
      title: '  Updated  ',
      content: 'Body',
    );

    verify(
      () => repository.updateNote(
        subjectId: 'subject-1',
        noteId: 'note-1',
        title: 'Updated',
        content: 'Body',
      ),
    ).called(1);
  });

  test('delete note succeeds and propagates failure', () async {
    when(
      () => repository.deleteNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    await deleteNote(subjectId: 'subject-1', noteId: 'note-1');
    verify(
      () => repository.deleteNote(subjectId: 'subject-1', noteId: 'note-1'),
    ).called(1);

    reset(repository);
    when(
      () => repository.deleteNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenThrow(const NotFoundFailure('This note was deleted'));
    await expectLater(
      deleteNote(subjectId: 'subject-1', noteId: 'note-1'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('get note and watch notes use repository', () async {
    final note = Note(
      id: 'note-1',
      subjectId: 'subject-1',
      title: 'Lecture',
      content: 'Body',
      updatedAt: DateTime(2026),
    );
    when(
      () => repository.getNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async => note);
    when(() => repository.watchNotes(any()))
        .thenAnswer((_) => Stream<List<Note>>.value([note]));

    expect(await getNote(subjectId: 'subject-1', noteId: 'note-1'), note);
    expect(watchNotes('subject-1'), emits([note]));
  });
}
